///|
test "normalization preserves queries and escaped separators" {
  let a = @url.parse("HTTPS://Example.COM:443/a/../b#x")
  assert_eq(a.key(), "https://example.com/b")
  assert_eq(
    @url.parse("https://example.com/%7e/%2f").key(),
    "https://example.com/~/%2F",
  )
  assert_eq(@url.resolve(a, "../c?x=1").key(), "https://example.com/c?x=1")
  assert_eq(@url.resolve(a, "?x=2").key(), "https://example.com/b?x=2")
  assert_eq(@url.parse("https://example.com/a//b").path, "/a/b")
  assert_eq(
    @url.resolve(a, "article?next=https://other.com").key(),
    "https://example.com/article?next=https://other.com",
  )
  assert_true(
    @url.parse("https://example.com/a?x=1").key() !=
    @url.parse("https://example.com/a?x=2").key(),
  )
}

///|
test "URL rejects credentials ambiguous hosts controls and bad escapes" {
  for
    s in [
      "file:///etc/passwd", "http://u:p@example.com", "http://[::1]/", "https://例子.com",
      "https://a/%xx", "https://a/\r\n", "http://a:0/",
    ] {
    assert_true(
      try @url.parse(s) catch {
        _ => true
      } noraise {
        _ => false
      },
    )
  }
}

///|
test "HTML references keep hierarchy and encode only data bytes" {
  let base = @url.parse("https://example.com/a/b/index?old=1")
  for
    (href, key) in [
      ("/a\tb\r\nc", "/abc"),
      ("/a%09b", "/a%09b"),
      ("next", "/a/b/next"),
      ("./next", "/a/b/next"),
      ("../next", "/a/next"),
      ("../../next", "/next"),
      ("//example.com/next", "/next"),
      ("?page=2&q=中 文", "/a/b/index?page=2&q=%E4%B8%AD%20%E6%96%87"),
      ("#章节", "/a/b/index?old=1"),
      (" 中文 page/a%2fb ", "/a/b/%E4%B8%AD%E6%96%87%20page/a%2Fb"),
    ] {
    assert_eq(@url.resolve_html(base, href).key(), base.origin() + key)
  }
  for
    href in [
      "mailto:hello@example.com", "//中文.example/path", "foo%xy", "back\\slash",
      "/a\u0001b",
    ] {
    assert_true(
      try @url.resolve_html(base, href) catch {
        _ => true
      } noraise {
        _ => false
      },
    )
  }
}

///|
test "only the first path segment can introduce a scheme" {
  let base = @url.parse("https://example.com/docs/start")
  for suffix in ["", "#section", "#section:1", "#x:y/z"] {
    assert_eq(@url.resolve(base, "chapter" + suffix).path, "/docs/chapter")
    assert_eq(@url.resolve(base, "/chapter" + suffix).path, "/chapter")
  }
  assert_eq(@url.resolve(base, "chapter?q=a:b#c:d").query, "?q=a:b")
  assert_true(
    try @url.resolve(base, "bad:chapter#s:1") catch {
      _ => true
    } noraise {
      _ => false
    },
  )
}

///|
test "collapse empty path segments without changing encoded data or queries" {
  for
    (raw, expected) in [
      ("///", "/"),
      ("/a//b///", "/a/b/"),
      ("/a//../b", "/b"),
      ("/a//%2f//b?x=//", "/a/%2F/b?x=//"),
    ] {
    assert_eq(
      @url.parse("https://example.com" + raw).key(),
      "https://example.com" + expected,
    )
  }
}
