///|
test "configuration bounds fail before execution" {
  let c = { ..@core.Config::default(), allow_any_public_host: true, }
  c.validate()
  let bad1 = { ..c, concurrency: 0, }
  let bad2 = { ..c, user_agent: "bot\r\nX: y", }
  let bad3 = { ..c, max_attempts: 0, }
  assert_true(
    try bad1.validate() catch {
      _ => true
    } noraise {
      _ => false
    },
  )
  assert_true(
    try bad2.validate() catch {
      _ => true
    } noraise {
      _ => false
    },
  )
  assert_true(
    try bad3.validate() catch {
      _ => true
    } noraise {
      _ => false
    },
  )
}

///|
test "lease must strictly exceed twice timeout" {
  let c = {
    ..@core.Config::default(),
    allow_any_public_host: true,
    timeout_ms: 60000,
  }
  { ..c, timeout_ms: 59999, }.validate()
  { ..c, lease_ms: 120001, }.validate()
  assert_true(
    try c.validate() catch {
      @core.Invalid(msg) =>
        msg.contains("lease_ms=120000") && msg.contains("timeout_ms=60000")
      _ => false
    } noraise {
      _ => false
    },
  )
}

///|
test "agent must begin with a product" {
  for ua in [" MoonCrawler", "\tMoonCrawler", "   ", "/0.3", "(comment)"] {
    let config = {
      ..@core.Config::default(),
      allowed_hosts: ["example.com"],
      user_agent: ua,
    }
    assert_true(
      try config.validate() catch {
        @core.Invalid(_) => true
        _ => false
      } noraise {
        _ => false
      },
    )
  }
}
