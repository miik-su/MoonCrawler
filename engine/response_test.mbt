///|
struct ResponseFixture {
  requested : Array[String]
  mut sitemap_attempts : Int32
}

///|
impl @fetcher.UnsafeFetcher for ResponseFixture with fn fetch(self, url, _) {
  self.requested.push(url.path)
  let (status, body) = match url.path {
    "/partial" => (206, "<a href='/omitted'>partial</a>")
    "/empty" => (204, "")
    "/reset" => (205, "")
    "/cached" => (304, "")
    "/accepted" => (202, "<a href='/omitted'>accepted</a>")
    "/meta" =>
      (200, "<meta name=robots content=nofollowed><a href='/followed'>link</a>")
    "/blocked" =>
      (
        200, "<meta name=Robots content='index, NOFOLLOW'><meta name=robots content=follow><a href='/omitted'>link</a>",
      )
    "/none" =>
      (
        200, "<meta name=robots content='none, index'><a href='/omitted'>link</a>",
      )
    "/sitemap.xml" => {
      self.sitemap_attempts += 1
      if self.sitemap_attempts == 1 {
        (503, "")
      } else {
        (
          200, "<urlset xmlns='http://www.sitemaps.org/schemas/sitemap/0.9'><url><loc>https://example.com/followed?a=1&#38;b=2</loc></url></urlset>",
        )
      }
    }
    _ => (200, "<p>complete</p>")
  }
  { url, status, headers: { "Content-Type": "text/html" }, body, }
}

///|
async test "crawl rejects partial or nonfinal representations and respects exact page directives" {
  let fixture = ResponseFixture::{ requested: [], sitemap_attempts: 0, }
  let config = {
    ..@core.Config::default(),
    allowed_hosts: ["example.com"],
    robots: false,
    concurrency: 1,
    delay_ms: 0,
  }
  let engine = @engine.Engine::new(config, fixture, @storage.MemoryStore::new())
  for
    path in [
      "/partial", "/empty", "/reset", "/cached", "/accepted", "/meta", "/blocked",
      "/none",
    ] {
    assert_true(engine.seed("https://example.com" + path))
  }
  engine.run()
  assert_eq(engine.frontier.count(PermanentlyFailed), 4)
  assert_eq(engine.frontier.count(Succeeded), 5)
  assert_eq(engine.page_count(), 4)
  assert_true(fixture.requested.contains("/followed"))
  assert_false(fixture.requested.contains("/omitted"))
  assert_true(engine.is_incomplete())
}

///|
async test "Sitemap discovery retries a transient 503 and keeps numeric query references" {
  let fixture = ResponseFixture::{ requested: [], sitemap_attempts: 0, }
  let config = {
    ..@core.Config::default(),
    allowed_hosts: ["example.com"],
    robots: false,
    concurrency: 1,
    delay_ms: 0,
  }
  let engine = @engine.Engine::new(config, fixture, @storage.MemoryStore::new())
  assert_eq(engine.discover_sitemap("https://example.com/sitemap.xml"), 1)
  assert_eq(fixture.sitemap_attempts, 2)
  engine.run()
  assert_eq(engine.pages()[0].url, "https://example.com/followed?a=1&b=2")
}
