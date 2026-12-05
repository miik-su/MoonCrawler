///|
test "Sitemap keeps direct locations and decodes XML escaping" {
  let ns = " xmlns='http://www.sitemaps.org/schemas/sitemap/0.9'"
  let document = @sitemap.parse(
    "<?xml version='1.0'?><urlset" +
    ns +
    "><url><loc>https://example.com/a?x=1&amp;y=2</loc><image:image><image:loc>https://example.com/image</image:loc></image:image></url></urlset>",
  )
  assert_true(document.kind is @sitemap.UrlSet)
  assert_eq(document.locations, ["https://example.com/a?x=1&y=2"])
  assert_true(
    @sitemap.parse("<sitemapindex" + ns + "/>").kind is @sitemap.Index,
  )
}

///|
test "Sitemap decodes numeric XML references and rejects invalid scalars" {
  let root = "<urlset xmlns='http://www.sitemaps.org/schemas/sitemap/0.9'><url><loc>"
  let end = "</loc></url></urlset>"
  let doc = @sitemap.parse(
    root + "https://example.com/?a=1&#38;b=2&#x26;c=3" + end,
  )
  assert_eq(doc.locations, ["https://example.com/?a=1&b=2&c=3"])
  for
    value in [
      "&#0;", "&#xD800;", "&#x110000;", "&#99999999999;", "&#x;", "&#xgg;",
    ] {
    assert_true(
      try @sitemap.parse(root + "https://example.com/" + value + end) catch {
        @core.Protocol(_) => true
        _ => false
      } noraise {
        _ => false
      },
    )
  }
}

///|
test "Sitemap rejects unsupported declarations and invalid structure" {
  let root = "<urlset xmlns='http://www.sitemaps.org/schemas/sitemap/0.9'>"
  for
    value in [
      root + "<url/></urlset>",
      root + "<url><loc>https://example.com/&unknown;</loc></url></urlset>",
      root + "<url><loc>https://example.com/</loc></urlset>",
      "<!DOCTYPE urlset>" + root + "</urlset>",
    ] {
    assert_true(
      try @sitemap.parse(value) catch {
        @core.Protocol(_) => true
        _ => false
      } noraise {
        _ => false
      },
    )
  }
}
