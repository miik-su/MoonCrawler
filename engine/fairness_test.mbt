///|
struct ParallelSite {
  counts : Map[String, Int32]
  mut robots_active : Int32
  mut robots_peak : Int32
}

///|
impl @fetcher.UnsafeFetcher for ParallelSite with fn fetch(self, url, _config) {
  let key = url.origin() + url.path
  self.counts[key] = self.counts.get(key).unwrap_or(0) + 1
  if url.path == "/robots.txt" {
    self.robots_active += 1
    self.robots_peak = self.robots_peak.max(self.robots_active)
    @async.sleep(30)
    self.robots_active -= 1
    { url, status: 200, headers: {}, body: "User-agent: *\nAllow: /", }
  } else {
    {
      url,
      status: 200,
      headers: { "content-type": "text/html" },
      body: "<p>ok",
    }
  }
}

///|
async test "host admission leaves workers for other origins and robots flights overlap" {
  let site = ParallelSite::{ counts: {}, robots_active: 0, robots_peak: 0, }
  let config = {
    ..@core.Config::default(),
    allowed_hosts: ["a.example", "b.example"],
    delay_ms: 0,
  }
  let e = @engine.Engine::new(config, site, @storage.MemoryStore::new())
  for
    u in [
      "https://a.example/1", "https://a.example/2", "https://a.example/3", "https://b.example/1",
    ] {
    assert_true(e.seed(u))
  }
  e.run()
  assert_eq(site.robots_peak, 2)
  assert_eq(site.counts["https://a.example/robots.txt"], 1)
  assert_eq(e.frontier.count(Succeeded), 4)
}

///|
struct DeferredSite {
  paths : Array[String]
}

///|
impl @fetcher.UnsafeFetcher for DeferredSite with fn fetch(self, url, _) {
  self.paths.push(url.path)
  if url.path == "/limited" {
    return { url, status: 503, headers: { "retry-after": "60" }, body: "", }
  }
  if url.path == "/redirect" {
    return {
      url,
      status: 302,
      headers: { "location": "https://b.example/destination" },
      body: "",
    }
  }
  { url, status: 200, headers: { "content-type": "text/html" }, body: "<p>ok", }
}

///|
async test "a deferred redirect target leaves a worker available for another host" {
  let site = DeferredSite::{ paths: [], }
  let config = {
    ..@core.Config::default(),
    allowed_hosts: ["a.example", "b.example", "c.example"],
    robots: false,
    concurrency: 1,
    delay_ms: 0,
  }
  let e = @engine.Engine::new(config, site, @storage.MemoryStore::new())
  assert_true(e.seed("https://b.example/limited"))
  let mut redirect_seeded = false
  let mut added = false
  @async.with_timeout(2000, () => {
    e.run(should_stop=() => {
      if !redirect_seeded && site.paths.contains("/limited") {
        assert_true(e.seed("https://a.example/redirect"))
        redirect_seeded = true
      }
      if !added && site.paths.contains("/redirect") {
        assert_true(e.seed("https://c.example/unrelated"))
        added = true
      }
      site.paths.contains("/unrelated")
    })
  })
  assert_eq(site.paths, ["/limited", "/redirect", "/unrelated"])
  assert_eq(e.frontier.count(Succeeded), 1)
}

///|
struct RobotsRedirectSite {
  requests : Array[String]
}

///|
impl @fetcher.UnsafeFetcher for RobotsRedirectSite with fn fetch(self, url, _) {
  self.requests.push(url.key())
  match (url.host, url.path) {
    ("a.example", "/robots.txt") =>
      {
        url,
        status: 302,
        body: "",
        headers: { "location": "https://b.example/rules", "retry-after": "1" },
      }
    (_, "/robots.txt") | (_, "/rules") =>
      { url, status: 200, headers: {}, body: "User-agent: *\nAllow: /", }
    _ =>
      {
        url,
        status: 200,
        headers: { "content-type": "text/html" },
        body: "<p>ok",
      }
  }
}

///|
async test "a delayed Robots redirect does not block unrelated page tasks or restart the redirect" {
  let site = RobotsRedirectSite::{ requests: [], }
  let config = {
    ..@core.Config::default(),
    allowed_hosts: ["a.example", "b.example", "c.example"],
    concurrency: 1,
    delay_ms: 0,
  }
  let engine = @engine.Engine::new(config, site, @storage.MemoryStore::new())
  assert_true(engine.seed("https://a.example/page"))
  let mut other_seeded = false
  @async.with_timeout(5000, () => {
    engine.run(should_stop=() => {
      if !other_seeded && site.requests.contains("https://a.example/robots.txt") {
        assert_true(engine.seed("https://c.example/page"))
        other_seeded = true
      }
      false
    })
  })
  assert_eq(site.requests, [
    "https://a.example/robots.txt", "https://c.example/robots.txt", "https://c.example/page",
    "https://b.example/rules", "https://a.example/page",
  ])
  assert_eq(engine.frontier.count(Succeeded), 2)
}
