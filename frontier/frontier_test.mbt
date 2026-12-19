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

///|
test "legacy identities reserve folded paths across restarts with the configured query policy" {
  for include_query in [true, false] {
    let config = {
      ..@core.Config::default(),
      allowed_hosts: ["example.com"],
      include_query,
    }
    let original = @frontier.Frontier::new(config)
    let request : @core.Request = {
      url: @url.parse_stored("https://example.com/a///b?q=1"),
      depth: 0,
      priority: 0,
      source: "",
    }
    assert_true(original.enqueue(request, 0L))
    let restored = @frontier.restore(config, original.snapshot(), 1L)
    let normalized = {
      ..request,
      url: @url.parse("https://example.com/a/b?q=1"),
    }
    assert_true(restored.enqueue_result(normalized, 1L) == Duplicate)
    let lease = restored.claim(1L).unwrap()
    assert_eq(lease.request.url.path, "/a///b")
    restored.complete(lease)
    let again = @frontier.restore(config, restored.snapshot(), 2L)
    assert_false(again.enqueue(normalized, 2L))
    assert_eq(
      again.enqueue(
        { ..request, url: @url.parse("https://example.com/a/b?q=2"), },
        2L,
      ),
      include_query,
    )
    assert_true(
      again.enqueue(
        { ..request, url: @url.parse("https://example.com/a%2Fb?q=1"), },
        2L,
      ),
    )
  }
}

///|
test "mixed checkpoints retain both original identities in either order" {
  let config = { ..@core.Config::default(), allowed_hosts: ["example.com"], }
  let f = @frontier.Frontier::new(config)
  let request : @core.Request = {
    url: @url.parse("https://example.com/a/b"),
    depth: 0,
    priority: 0,
    source: "",
  }
  assert_true(f.enqueue(request, 0L))
  let current = f.snapshot()[0]
  let old = {
    ..current,
    request: { ..request, url: @url.parse_stored("https://example.com/a//b"), },
  }
  for tasks in [[old, current], [current, old]] {
    let restored = @frontier.restore(config, tasks, 1L)
    assert_eq(restored.snapshot().length(), 2)
    assert_false(restored.enqueue(request, 1L))
  }
}
