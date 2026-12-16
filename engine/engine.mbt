///|
pub struct Engine {
  config : @core.Config
  frontier : @frontier.Frontier
  priv scheduler : @scheduler.Scheduler
  priv robots : @robots.Cache
  priv robots_locks : Map[String, OriginFlight]
  priv admitted : Map[String, Int32]
  priv mut stop_requested : async () -> Bool
  priv checkpoint_mutex : @async.Mutex
  priv fetcher : &@fetcher.UnsafeFetcher
  priv parser : &@parser.Parser
  priv store : &@storage.Storage
  priv processors : Array[&@pipeline.Processor]
  priv pages : Map[String, @core.Page]
  priv changed_pages : Map[String, @core.Page]
  priv streaming : @storage.FileStore?
  priv ledger : @core.PageLedger
  priv transfers : Transfers
  priv mut previous : (@storage.PageReader, @fetcher.CurlFetcher)?
  priv mut checkpoint_count : Int32
  priv mut initialized : Bool
  priv mut stopped : Bool
  priv mut storage_failed : Bool
}

///|
pub fn Engine::new(
  config : @core.Config,
  fetcher : &@fetcher.UnsafeFetcher,
  store : &@storage.Storage,
  parser~ : &@parser.Parser = @parser.HtmlParser::{ },
  processors~ : Array[&@pipeline.Processor] = [@pipeline.CleanText::{ }],
  snapshot? : @storage.Snapshot,
) -> Engine raise @core.CrawlError {
  config.validate()
  let frontier = match snapshot {
    None => @frontier.Frontier::new(config)
    Some(s) => {
      @storage.validate(s)
      if s.config != config {
        raise @core.Invalid("resume must use the saved configuration")
      }
      @frontier.restore(config, s.tasks, @clock.epoch_ms())
    }
  }
  let pages : Map[String, @core.Page] = Map([])
  let ledger = @core.PageLedger::new()
  if snapshot is Some(s) {
    ledger.commit(config, s.pages)
    for page in s.pages {
      pages[page.url] = page
    }
  }
  {
    config,
    frontier,
    scheduler: @scheduler.Scheduler::new(config),
    robots: @robots.Cache::new(capacity=config.robots_cache_capacity),
    robots_locks: {},
    admitted: {},
    stop_requested: () => false,
    checkpoint_mutex: @async.Mutex(),
    fetcher,
    parser,
    store,
    processors,
    pages,
    changed_pages: {},
    streaming: None,
    ledger,
    transfers: Transfers::new(),
    previous: None,
    checkpoint_count: 0,
    initialized: snapshot is Some(_),
    stopped: false,
    storage_failed: false,
  }
}

///|
pub fn Engine::seed(self : Engine, url : String) -> Bool raise {
  let parsed = @url.parse(url)
  @security.check_url(parsed, self.config)
  match
    self.frontier.enqueue_result(
      { url: parsed, depth: 0, priority: 0, source: "", },
      @clock.epoch_ms(),
    ) {
    Enqueued => true
    CapacityReached => {
      self.record_discovery("seed_capacity_limited", 1)
      self.record_discovery("links_capacity_limited", 1)
      false
    }
    _ => false
  }
}

///|
/// Pages retained by the default constructor. Streaming engines should use
/// page_count() or visit_pages() after run returns.
pub fn Engine::pages(self : Engine) -> Array[@core.Page] {
  self.pages.values().to_array()
}

///|
/// A complete snapshot in retained mode, or metadata only in streaming mode.
pub fn Engine::snapshot(self : Engine) -> @storage.Snapshot {
  {
    version: 1,
    config: self.config,
    tasks: self.frontier.snapshot(),
    pages: self.pages(),
    saved_at: @clock.epoch_ms(),
  }
}

///|
async fn Engine::checkpoint(self : Engine) -> Unit {
  self.checkpoint_mutex.acquire()
  defer self.checkpoint_mutex.release()
  if self.storage_failed {
    raise @core.Storage(
      "engine requires a fresh checkpoint load after a storage failure",
    )
  }
  let tasks = self.frontier.drain_changes()
  let pages = self.changed_pages.values().to_array()
  self.changed_pages.clear()
  if tasks.is_empty() && pages.is_empty() {
    return
  }
  // Worker updates can arrive during I/O. Preserve them over the failed batch.
  {
    errdefer {
      self.storage_failed = true
      self.stopped = true
      self.frontier.restore_changes(tasks)
      for page in pages {
        if !self.changed_pages.contains(page.url) {
          self.changed_pages[page.url] = page
        }
      }
    }
    if self.streaming is Some(store) {
      store.track_discovery(self.transfers.discovery)
    }
    self.store.commit_batch(self.config, tasks, pages, @clock.epoch_ms())
  }
  self.checkpoint_count += 1
  if self.checkpoint_count % 100 == 0 {
    errdefer {
      self.storage_failed = true
      self.stopped = true
    }
    self.scheduler.prune(@async.now())
    if self.streaming is Some(store) {
      store.compact()
    } else {
      self.store.save(self.snapshot())
    }
  }
}

///|
priv suberror SlotDeferred {
  SlotDeferred(Int64)
}

///|
async fn Engine::send(
  self : Engine,
  url : @url.Url,
  body_limit? : Int32,
  validators? : (@fetcher.CurlFetcher, Map[String, String]),
  defer_if_busy~ : Bool = false,
) -> @core.Response {
  @security.check_url(url, self.config)
  if (self.stop_requested)() {
    raise @core.Paused
  }
  while !self.scheduler.acquire(url.host, @async.now()) {
    if (self.stop_requested)() {
      raise @core.Paused
    }
    if defer_if_busy {
      raise SlotDeferred(self.scheduler.wait_ms(url.host, @async.now()))
    }
    @async.sleep(25)
  }
  defer self.scheduler.release(url.host)
  let started = @clock.tick_ms()
  self.transfers.started += 1
  self.transfers.active += 1
  errdefer {
    self.transfers.failed += 1
  }
  defer {
    self.transfers.active -= 1
    self.transfers.elapsed_ms += (@clock.tick_ms() - started).max(0L)
  }
  // Even custom transports must satisfy the complete-hop timeout contract.
  let response = @async.with_timeout(self.config.timeout_ms, () => {
    let config = match body_limit {
      Some(n) => { ..self.config, max_body_bytes: n, }
      None => self.config
    }
    let response = match validators {
      Some((curl, headers)) => curl.request(url, config, headers~)
      None => self.fetcher.fetch(url, config)
    }
    if response.url != url {
      raise @core.Protocol("adapter violated single-hop response URL contract")
    }
    let headers : Map[String, String] = Map([])
    for name, value in response.headers {
      let key = name.to_lower()
      if headers.contains(key) {
        raise @core.Protocol(
          "adapter returned duplicate case-insensitive response header",
        )
      }
      headers[key] = value
    }
    { ..response, headers, }
  })
  if response.status >= 400 {
    self.transfers.failed += 1
  }
  response
}

///|
async fn Engine::allowed_by_robots(
  self : Engine,
  url : @url.Url,
  park_deferred~ : Bool = false,
) -> Bool {
  if !self.config.robots {
    return true
  }
  let flight = self.robots_locks.get_or_init(url.origin(), () => OriginFlight::{
    lock: @async.Mutex(),
    waiters: 0,
    redirect: None,
  })
  flight.waiters += 1
  defer {
    flight.waiters -= 1
    if flight.waiters == 0 && flight.redirect is None {
      self.robots_locks.remove(url.origin()) |> ignore
    }
  }
  flight.lock.acquire()
  defer flight.lock.release()
  let rules = match self.robots.get(url.origin(), @async.now()) {
    Some(rules) => rules
    None => {
      let (initial, start) = match flight.redirect {
        Some(cursor) => cursor
        None => (@url.parse(url.origin() + "/robots.txt"), 0)
      }
      let mut target = initial
      let response : @core.Response? = try {
        for hops = start; ; hops = hops + 1 {
          let response = @async.with_timeout(self.config.timeout_ms, () => {
            self.send(
              target,
              body_limit=self.config.max_robots_bytes,
              defer_if_busy=park_deferred,
            )
          })
          if [301, 302, 303, 307, 308].contains(response.status) &&
            hops < self.config.max_robots_redirects {
            guard response.headers.get("location") is Some(location) else {
              raise @core.Protocol("robots redirect lacks Location")
            }
            let next = @url.resolve(target, location)
            if target.scheme == "https" && next.scheme != "https" {
              raise @core.Security("TLS downgrade")
            }
            target = next
            self.defer_response(response, target.host)
            if park_deferred {
              flight.redirect = Some((target, hops + 1))
            }
          } else {
            break Some(response)
          }
        }
      } catch {
        @core.Paused => raise @core.Paused
        SlotDeferred(delay) => raise SlotDeferred(delay)
        _ => None
      }
      flight.redirect = None
      match response {
        Some(r) => {
          if r.status == 429 || r.status == 503 {
            self.defer_response(r, target.host)
          }
          let floor = r.headers
            .get("retry-after")
            .map(v => {
              @retry.retry_after(v, now_ms=@clock.epoch_ms()).unwrap_or(0)
            })
            .unwrap_or(0)
          self.robots.update(
            url.origin(),
            r.status,
            r.body,
            @async.now(),
            retry_after_ms=floor,
          )
        }
        None => self.robots.update(url.origin(), 503, "", @async.now())
      }
    }
  }
  if self.robots.retry_in(url.origin(), @async.now()) is Some(delay) {
    raise @core.RobotsTemporarilyUnavailable(delay)
  }
  rules.allows(self.config.user_agent, url.path + url.query)
}

///|
async fn Engine::execute(self : Engine, lease : @core.Task) -> Unit {
  let mut target = if lease.redirect_url.is_empty() {
    lease.request.url
  } else {
    @url.parse(lease.redirect_url)
  }
  let visited : Map[String, Bool] = Map([])
  let (response, cached) = for hops = lease.redirect_hops; ; hops = hops + 1 {
    if !self.config.accepts({ ..lease.request, url: target, }) {
      raise @core.Policy("redirect target rejected by crawl policy")
    }
    @security.check_url(target, self.config)
    if visited.contains(target.key()) {
      raise @core.Protocol("redirect loop")
    }
    visited[target.key()] = true
    if !self.allowed_by_robots(target, park_deferred=true) {
      raise @core.RobotsDenied
    }
    let (response, cached) = self.fetch_page(target)
    if [301, 302, 303, 307, 308].contains(response.status) {
      if hops >= self.config.max_redirects {
        raise @core.Protocol("redirect limit exceeded")
      }
      guard response.headers.get("location") is Some(location) else {
        raise @core.Protocol("redirect lacks Location")
      }
      let next = @url.resolve(target, location)
      if target.scheme == "https" && next.scheme != "https" {
        raise @core.Security("TLS downgrade")
      }
      target = next
      if !self.config.accepts({ ..lease.request, url: target, }) {
        raise @core.Policy("redirect target rejected by crawl policy")
      }
      @security.check_url(target, self.config)
      let delay = match response.headers.get("retry-after") {
        Some(v) => @retry.retry_after(v, now_ms=@clock.epoch_ms()).unwrap_or(0)
        None => 0
      }
      self.frontier.follow(
        lease,
        target,
        hops + 1,
        @clock.epoch_ms() + delay.to_int64(),
      )
      return
    } else {
      break (response, cached)
    }
  }
  if @retry.retryable(response.status) {
    let floor = match response.headers.get("retry-after") {
      Some(v) => @retry.retry_after(v, now_ms=@clock.epoch_ms())
      None => None
    }
    let delay = @retry.delay(
      lease.attempts,
      @async.now().to_int().reinterpret_as_uint(),
      retry_after_ms?=floor,
    )
    self.scheduler.defer_host(target.host, @async.now() + delay.to_int64())
    self.frontier.fail(
      lease,
      @clock.epoch_ms(),
      "HTTP \{response.status}",
      retry_delay=delay,
    )
    return
  }
  if response.status == 304 && cached is None {
    raise @core.Protocol("unsolicited 304: Engine sent no conditional request")
  }
  if response.status == 204 {
    self.frontier.complete(lease)
    return
  }
  if response.status != 304 && response.status != 200 {
    self.frontier.fail(lease, @clock.epoch_ms(), "HTTP \{response.status}")
    return
  }
  let processed = if response.status == 304 {
    self.transfers.revalidated += 1
    cached
  } else {
    self.transfers.fetched += 1
    @pipeline.run(self.parser.parse(response), self.processors)
  }
  // Pipeline rejection still suppresses discovery. An accepted page's child
  // tasks are checkpointed even if its payload exceeds the storage budget.
  if processed is Some(page) {
    if page.url != response.url.key() {
      raise @core.Protocol("processor changed page identity")
    }
    if response.status != 304 {
      save_validators(page, response)
      if cached is Some(old) &&
        page.metadata.get(fingerprint_key) is Some(hash) &&
        old.metadata.get(fingerprint_key) == Some(hash) {
        self.transfers.identical += 1
      }
    }
    let page = self.discover_page(page, lease)
    let page = try {
      self.ledger.commit(self.config, [page])
      page
    } catch {
      @core.Capacity(_) if !page.images.is_empty() => {
        let page = { ..page, images: [], }
        page.metadata["crawl.discovery.images_retained"] = "0"
        page.metadata["crawl.discovery.images_truncated"] = "true"
        self.ledger.commit(self.config, [page])
        page
      }
      err => raise err
    }
    if self.streaming is None {
      self.pages[page.url] = page
    }
    self.changed_pages[page.url] = page
  }
  self.frontier.complete(lease)
}

///|
fn request_host(task : @core.Task) -> String {
  if task.redirect_url.is_empty() {
    return task.request.url.host
  }
  let target = @url.parse(task.redirect_url) catch {
    _ => return task.request.url.host
  }
  target.host
}

///|
async fn Engine::worker(self : Engine, should_stop : async () -> Bool) -> Unit {
  while !self.stopped && self.frontier.has_work() {
    if should_stop() {
      self.stopped = true
      break
    }
    match
      self.frontier.claim(@clock.epoch_ms(), eligible_task=task => {
        let host = request_host(task)
        self.admitted.get(host).unwrap_or(0) < self.config.per_host &&
        self.scheduler.eligible(host, @async.now())
      }) {
      None => @async.sleep(20)
      Some(lease) => {
        let host = request_host(lease)
        self.admitted[host] = self.admitted.get(host).unwrap_or(0) + 1
        defer {
          let remaining = self.admitted[host] - 1
          if remaining == 0 {
            self.admitted.remove(host) |> ignore
          } else {
            self.admitted[host] = remaining
          }
        }
        self.checkpoint()
        self.execute(lease) catch {
          @core.DnsUnknown =>
            if lease.attempts == 1 {
              self.frontier.fail(
                lease,
                @clock.epoch_ms(),
                "unclassified DNS failure",
                retry_delay=1000,
              )
            } else {
              self.frontier.fail(
                lease,
                @clock.epoch_ms(),
                "unclassified DNS failure",
              )
            }
          @core.Protocol("unsupported charset; install a decoding adapter") =>
            self.frontier.fail(
              lease,
              @clock.epoch_ms(),
              "protocol: unsupported_charset",
            )
          @core.Paused => {
            self.frontier.requeue(lease, @clock.epoch_ms())
            self.stopped = true
          }
          SlotDeferred(delay) =>
            self.frontier.requeue(lease, @clock.epoch_ms() + delay)
          @core.RobotsDenied =>
            self.frontier.skip(lease, BlockedByRobots, "robots denied")
          @core.RobotsTemporarilyUnavailable(delay) =>
            self.frontier.fail(
              lease,
              @clock.epoch_ms(),
              "robots temporarily unavailable",
              retry_delay=delay,
            )
          @core.Policy(message) =>
            self.frontier.skip(lease, SkippedByPolicy, message)
          @core.Capacity(message) =>
            self.frontier.fail(lease, @clock.epoch_ms(), "capacity: " + message)
          @core.Network(_) | @async.TimeoutError =>
            self.frontier.fail(
              lease,
              @clock.epoch_ms(),
              "transient network failure",
              retry_delay=@retry.delay(
                lease.attempts,
                @async.now().to_int().reinterpret_as_uint(),
              ),
            )
          e => self.frontier.fail(lease, @clock.epoch_ms(), e.to_string())
        }
        self.checkpoint()
      }
    }
  }
}

///|
/// Cooperative pause stops new claims, drains in-flight tasks and persists a final checkpoint.
pub async fn Engine::run(
  self : Engine,
  should_stop~ : async () -> Bool = () => false,
) -> Unit {
  if self.storage_failed {
    raise @core.Storage(
      "engine requires a fresh checkpoint load after a storage failure",
    )
  }
  self.stopped = false
  self.stop_requested = should_stop
  if !self.initialized {
    let existing = match self.streaming {
      Some(store) => store.load_metadata() is Some(_)
      None => self.store.load() is Some(_)
    }
    if existing {
      raise @core.Storage("existing job requires an explicitly loaded snapshot")
    }
    if self.streaming is Some(store) {
      store.track_discovery(self.transfers.discovery)
    }
    self.store.save(self.snapshot())
    self.frontier.drain_changes() |> ignore
    self.initialized = true
  }
  self.checkpoint()
  @async.with_task_group(group => {
    for _ in 0..<self.config.concurrency {
      group.spawn_bg(() => self.worker(should_stop))
    }
  })
  self.checkpoint()
}
