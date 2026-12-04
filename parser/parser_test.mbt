///|
test "HTML5 malformed multilingual DOM extraction base and nofollow" {
  let response : @core.Response = {
    url: @url.parse("https://example.com/start"),
    status: 200,
    headers: { "content-type": "text/html; charset=utf-8" },
    body: "<title>中文 &amp; Moon</title><base href='/docs/'><meta name='description' content='demo'><link rel=canonical href='article'><body><p>Hello <b>世界</p><a href='../next#x'>Next</a><a href='javascript:alert(1)'>bad</a><a rel=nofollow href='/ignored'>skip</a><img src='pic.png'><script>secret()</script>",
  }
  let page = @parser.extract(response)
  assert_eq(page.title, "中文 & Moon")
  assert_eq(page.description, "demo")
  assert_eq(page.links, ["https://example.com/next"])
  assert_eq(page.images, ["https://example.com/docs/pic.png"])
  assert_eq(page.canonical, "https://example.com/docs/article")
  assert_false(page.text.contains("secret"))
  assert_true(page.text.contains("世界"))
}

///|
test "HTML parser requires an exact supported media type" {
  let response : @core.Response = {
    url: @url.parse("https://example.com/"),
    status: 200,
    headers: { "content-type": "Application/XHTML+XML ; charset=UTF-8" },
    body: "<title>Document</title>",
  }
  assert_eq(@parser.extract(response).title, "Document")
  for media in ["text/html-other", "application/xhtml+xml-other", ""] {
    let rejected = { ..response, headers: { "content-type": media }, }
    assert_true(
      try @parser.extract(rejected) catch {
        @core.Protocol(_) => true
        _ => false
      } noraise {
        _ => false
      },
    )
  }
}

///|
test "image counts and interleaving do not change discovered HTML links" {
  for picture_count in [0, 1, 100, 1000] {
    let html = StringBuilder()
    html.write_string("<base href='/docs/'>")
    for i in 0..<picture_count {
      html.write_string("<img src='image-\{i}.png'>")
    }
    html.write_string(
      "<a href='../first'>first</a><img src='bad%xx'><a href='后 页'>second</a><a href='mailto:user@example.com'>mail</a>",
    )
    let page = @parser.extract({
      url: @url.parse("https://example.com/root"),
      status: 200,
      headers: { "content-type": "text/html" },
      body: html.to_string(),
    })
    assert_eq(page.links, [
      "https://example.com/first", "https://example.com/docs/%E5%90%8E%20%E9%A1%B5",
    ])
    assert_eq(page.images.length(), picture_count)
    assert_eq(page.metadata.get("crawl.discovery.links_invalid"), Some("1"))
  }
}
