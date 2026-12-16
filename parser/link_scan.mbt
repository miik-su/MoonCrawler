///|
fn attribute(attrs : Array[@html.Attribute], name : String) -> String? {
  for attr in attrs {
    if attr.name == name {
      return Some(attr.value)
    }
  }
  None
}

///|
// Use the HTML tokenizer without building a DOM. The caller enforces the
// normal input bound. Apply base changes only to later references.
fn extract_links_only(response : @core.Response) -> @core.Page {
  let scanner = @html.Tokenizer::new(response.body)
  let links : Array[String] = []
  let seen : Map[String, Bool] = Map([])
  let mut base = response.url
  let mut have_base = false
  let mut template_depth = 0
  let mut blocked = false
  let mut links_seen = 0
  let mut invalid = 0
  let mut completed = false
  for _ in 0..<1048576 {
    match scanner.next_token() {
      EOF => {
        completed = true
        break
      }
      StartTag(name~, attrs~, ..) => {
        match name {
          "script" => scanner.switch_to_script_data()
          "style" | "iframe" | "noembed" | "noframes" | "xmp" | "noscript" =>
            scanner.switch_to_rawtext()
          "title" | "textarea" => scanner.switch_to_rcdata()
          "plaintext" => scanner.switch_to_plaintext()
          "template" => template_depth += 1
          _ => ()
        }
        if template_depth != 0 {
          continue
        }
        match name {
          "base" =>
            if !have_base && attribute(attrs, "href") is Some(href) {
              have_base = true
              base = @url.resolve_html(response.url, href) catch {
                _ => response.url
              }
            }
          "meta" =>
            if attribute(attrs, "name").unwrap_or("").to_lower() == "robots" &&
              @core.blocks_link_discovery(
                attribute(attrs, "content").unwrap_or(""),
              ) {
              blocked = true
            }
          "a" | "area" =>
            if !has_rel(attribute(attrs, "rel").unwrap_or(""), "nofollow") &&
              attribute(attrs, "href") is Some(href) {
              links_seen += 1
              if links_seen <= 10000 {
                let candidate = link(base, href)
                if candidate is None {
                  invalid += 1
                }
                add_unique(links, seen, candidate)
              }
            }
          _ => ()
        }
      }
      EndTag(name="template") => template_depth = (template_depth - 1).max(0)
      _ => ()
    }
  }
  let truncated = !completed || links_seen > 10000
  let metadata : Map[String, String] = {
    "content_type": response.headers.get("content-type").unwrap_or(""),
    "crawl.discovery.content_extraction_limited": "true",
    "crawl.discovery.links_discovery_completed": (!truncated).to_string(),
    "crawl.discovery.scan_incomplete": (!completed).to_string(),
    "crawl.discovery.links_processed": links_seen.min(10000).to_string(),
    "crawl.discovery.links_seen": links_seen.to_string(),
    "crawl.discovery.links_resolved": (links_seen.min(10000) - invalid).to_string(),
    "crawl.discovery.links_invalid": invalid.to_string(),
    "crawl.discovery.links_unique": links.length().to_string(),
  }
  if truncated {
    metadata["crawl.discovery.links_truncated"] = "true"
  }
  if blocked {
    metadata["robots"] = "nofollow"
  }
  {
    url: response.url.key(),
    title: "",
    description: "",
    text: "",
    links,
    images: [],
    canonical: "",
    metadata,
  }
}
