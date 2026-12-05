///|
struct FailingStore {
  memory : @storage.MemoryStore
  mut writes : Int32
  mut fail_at : Int32
  publish_then_fail : Bool
}

///|
impl @storage.Storage for FailingStore with fn save(self, value) {
  self.writes += 1
  if self.writes == self.fail_at {
    if self.publish_then_fail {
      (self.memory as &@storage.Storage).save(value)
    }
    raise @core.Storage("injected disk write failure")
  }
  (self.memory as &@storage.Storage).save(value)
}

///|
impl @storage.Storage for FailingStore with fn load(self) {
  (self.memory as &@storage.Storage).load()
}

///|
struct OnePage {}

///|
impl @fetcher.UnsafeFetcher for OnePage with fn fetch(_self, url, _config) {
  {
    url,
    status: 200,
    headers: { "content-type": "text/html" },
    body: "<title>one</title><p>stable",
  }
}

///|
async test "checkpoint write failure propagates and previous lease safely replays" {
  let config = {
    ..{ ..@core.Config::default(), allow_any_public_host: true, },
    concurrency: 1,
    per_host: 1,
    max_pages: 1,
    robots: false,
    delay_ms: 0,
  }
  let store = FailingStore::{
    memory: @storage.MemoryStore::new(),
    writes: 0,
    fail_at: 3,
    publish_then_fail: false,
  }
  let e = @engine.Engine::new(config, OnePage::{ }, store)
  assert_true(e.seed("https://example.com"))
  assert_true(
    try e.run() catch {
      _ => true
    } noraise {
      _ => false
    },
  )
  let saved = (store as &@storage.Storage).load().unwrap()
  assert_eq(saved.tasks[0].state, Running)
  store.fail_at = -1
  assert_true(
    try e.run() catch {
      @core.Storage(_) => true
      _ => false
    } noraise {
      _ => false
    },
  )
  let restored = @engine.Engine::new(
    config,
    OnePage::{ },
    store,
    snapshot=saved,
  )
  restored.run()
  assert_eq(restored.frontier.count(Succeeded), 1)
  assert_eq(restored.pages().length(), 1)
}

///|
async test "ambiguous save failure requires reloading the committed checkpoint" {
  let config = {
    ..@core.Config::default(),
    allowed_hosts: ["example.com"],
    robots: false,
    concurrency: 1,
    delay_ms: 0,
  }
  let store = FailingStore::{
    memory: @storage.MemoryStore::new(),
    writes: 0,
    fail_at: 3,
    publish_then_fail: true,
  }
  let engine = @engine.Engine::new(config, OnePage::{ }, store)
  assert_true(engine.seed("https://example.com/"))
  assert_true(
    try engine.run() catch {
      @core.Storage(_) => true
      _ => false
    } noraise {
      _ => false
    },
  )
  let snapshot = (store as &@storage.Storage).load().unwrap()
  assert_eq(snapshot.tasks[0].state, Succeeded)
  assert_eq(snapshot.pages.length(), 1)
  let recovered = @engine.Engine::new(config, OnePage::{ }, store, snapshot~)
  recovered.run()
  assert_eq(store.writes, 3)
}
