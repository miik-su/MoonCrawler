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
      "<base href='/docs/'><a href='next?q=1&amp;n=2'>next</a>",
    })
    assert_eq(page.links, ["https://example.com/docs/next?q=1&n=2"])
    assert_eq(
      page.metadata.get("crawl.discovery.links_discovery_completed"),
      Some("true"),
    )
    assert_true(page.images.is_empty())
  }
}

///|
test "DOM and tokenizer ignore inert bases and apply a new base only to later links" {
  let html = "<template><base href='/ignored/'><a href='hidden'>hidden</a></template>" +
    "<noscript><a href='inactive'>inactive</a></noscript>" +
    "<a href='e\tar&#9;l\r\ny'>first</a><base href='/later/'><a href='next'>next</a>"
  let base = @url.parse("https://example.com/original/page")
  let replies = [
    "https://example.com/original/early", "https://example.com/later/next",
  ]
  for prefix in ["", "<img src='/img.png'>".repeat(5000)] {
    let response : @core.Response = {
      url: base,
      status: 200,
      headers: { "content-type": "text/html" },
      body: prefix + html,
    }
    assert_eq(@parser.extract(response).links, replies)
    let selector = @parser.SelectorParser::new([
      { name: "a", selector: "a", attribute: None, },
    ])
    assert_eq(selector.parse(response).links, replies)
    if prefix.is_empty() {
      assert_eq(
        selector.parse(response).metadata.get("extract.a"),
        Some("first"),
      )
    }
  }
}

///|
test "oversized title and description do not prevent extraction of links" {
  let page = @parser.extract({
    url: @url.parse("https://example.com/"),
    status: 200,
    headers: { "content-type": "text/html" },
    body: "<title>" +
    "a".repeat(4095) +
    "\u{1f600}</title><meta name=description content='" +
    "z".repeat(17000) +
    "'><a href='/next'>next</a>",
  })
  assert_eq(page.title.length(), 4095)
  assert_eq(page.description.length(), 16384)
  assert_eq(page.metadata["description"].length(), 4096)
  assert_eq(page.links, ["https://example.com/next"])
}

///|
test "literal tab and line endings inside href are stripped on both paths" {
  for prefix in ["", "<img>".repeat(5000)] {
    let page = @parser.extract({
      url: @url.parse("https://example.com/"),
      status: 200,
      headers: { "content-type": "text/html" },
      body: prefix +
      "<a href='/a\tb'>tab</a><a href='/c\r\nd'>line</a><a href='/a%09b'>encoded</a>",
    })
    assert_eq(page.links, [
      "https://example.com/ab", "https://example.com/cd", "https://example.com/a%09b",
    ])
  }
}
