///|
test "structural amplification uses link-only extraction" {
  let response : @core.Response = {
    url: @url.parse("https://example.com/"),
    status: 200,
    headers: { "content-type": "text/html" },
    body: "<div>".repeat(5000) + "<a href='/next'>next</a>",
  }
  let page = @parser.extract(response)
  assert_eq(
    page.metadata.get("crawl.discovery.content_extraction_limited"),
    Some("true"),
  )
  assert_eq(page.links, ["https://example.com/next"])
}

///|
test "bounded tokenizer keeps late links and ignores inert markup" {
  for count in [5000, 10000] {
    let page = @parser.extract({
      url: @url.parse("https://example.com/source"),
      status: 200,
      headers: { "content-type": "text/html" },
      body: "<img src='/asset.png'>".repeat(count) +
      "<!-- <a href='/comment'> --><script><a href='/script'></script>" +
      "<template><a href='/template'></a></template>" +
      "<a href='next?q=1&amp;n=2'>next</a><base href='/docs/'>",
    })
    assert_eq(page.links, ["https://example.com/docs/next?q=1&n=2"])
    assert_eq(
      page.metadata.get("crawl.discovery.links_discovery_completed"),
      Some("true"),
    )
    assert_true(page.images.is_empty())
  }
}
