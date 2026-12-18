///|
test "dedup priority fenced lease and bounded recovery" {
  let f = @frontier.Frontier::new({
    ..@core.Config::default(),
    allow_any_public_host: true,
  })
  let a : @core.Request = {
    url: @url.parse("https://example.com"),
    depth: 0,
    priority: 0,
    source: "",
  }
  assert_true(f.enqueue(a, 0L))
  assert_false(f.enqueue(a, 0L))
  let b = { ..a, url: @url.parse("https://example.com/b"), priority: 9, }
  assert_true(f.enqueue(b, 0L))
  let lease = f.claim(0L).unwrap()
  assert_eq(lease.request.url.path, "/b")
  assert_eq(f.recover_expired(120000L), 1)
  let next = f.claim(120000L).unwrap()
  assert_true(
    try f.complete(lease) catch {
      _ => true
    } noraise {
      _ => false
    },
  )
  f.complete(next)
  assert_eq(f.count(Succeeded), 1)
  let restored = @frontier.restore(
    { ..@core.Config::default(), allow_any_public_host: true, },
    f.snapshot(),
    120001L,
  )
  assert_eq(restored.count(Succeeded), 1)
  assert_false(restored.enqueue(b, 120001L))
}

///|
test "repeated slashes do not consume a second frontier slot" {
  let config = { ..@core.Config::default(), allowed_hosts: ["example.com"], }
  let f = @frontier.Frontier::new(config)
  let a : @core.Request = {
    url: @url.parse("https://example.com/a//b"),
    depth: 0,
    priority: 0,
    source: "",
  }
  assert_true(f.enqueue(a, 0L))
  let reopened = @frontier.restore(config, f.snapshot(), 1L)
  assert_false(
    reopened.enqueue({ ..a, url: @url.parse("https://example.com/a/b"), }, 1L),
  )
}

///|
test "legacy checkpoint preserves the original task identity" {
  let config = { ..@core.Config::default(), allowed_hosts: ["example.com"], }
  let f = @frontier.Frontier::new(config)
  let old = @url.parse_stored("https://example.com/a//b")
  assert_true(f.enqueue({ url: old, depth: 0, priority: 0, source: "", }, 0L))
  let restored = @frontier.restore(config, f.snapshot(), 1L)
  assert_eq(restored.claim(1L).unwrap().request.url.path, "/a//b")
}
