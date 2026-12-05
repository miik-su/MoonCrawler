///|
pub(open) trait Parser {
  fn parse(Self, @core.Response) -> @core.Page raise
}

///|
pub(all) struct HtmlParser {}

///|
pub extend HtmlParser with Parser::{parse}

///|
pub impl Parser for HtmlParser with fn parse(_self, response) {
  extract(response)
}

///|
fn link(base : @url.Url, value : String) -> String? {
  try @url.resolve_html(base, value).key() catch {
    _ => None
  } noraise {
    s => Some(s)
  }
}

///|
fn add_unique(
  output : Array[String],
  seen : Map[String, Bool],
  value : String?,
) -> Unit {
  if value is Some(s) && !seen.contains(s) && output.length() < 10000 {
    seen[s] = true
    output.push(s)
  }
}

///|
/// HTML space-separated tokens use exactly the five ASCII whitespace characters.
fn has_rel(value : String, token : String) -> Bool {
  let normalized = value
    .to_lower()
    .replace_all(old="\t", new=" ")
    .replace_all(old="\n", new=" ")
    .replace_all(old="\r", new=" ")
    .replace_all(old="\u000c", new=" ")
  normalized.split(" ").any(part => part == token)
}

///|
/// HTML5 DOM supplied by moonbit-community/html. Iterative traversal avoids recursive extraction.
pub fn extract(response : @core.Response) -> @core.Page raise @core.CrawlError {
  let (doc, ct) = parse_document(response) catch {
    @core.Capacity(_) if response.body.length() <= 524288 =>
      return extract_links_only(response)
    err => raise err
  }
  extract_document(doc, response, ct)
}

///|
fn parse_document(
  response : @core.Response,
) -> (@html.Document, String) raise @core.CrawlError {
  let ct = response.headers.get("content-type").unwrap_or("").to_lower()
  let media = ct.split(";").next().unwrap_or("").trim()
  if media != "text/html" && media != "application/xhtml+xml" {
    raise @core.Protocol("unsupported page content type")
  }
  // The upstream tree builder has no node budget. Bound input before DOM construction.
  if response.body.length() > 524288 {
    raise @core.Capacity("HTML parser input exceeds 512K code units")
  }
  let mut openings = 0
  for c in response.body {
    if c == '<' {
      openings += 1
      if openings > 4096 {
        raise @core.Capacity("HTML structural preflight budget exceeded")
      }
    }
  }
  let doc = @html.parse(response.body)
  if doc.nodes.length() > 100000 {
    raise @core.Capacity("HTML node budget exceeded")
  }
  (doc, ct)
}

///|
// Match the DOM's text-content order without a recursive call per child.
fn descendant_text(doc : @html.Document, node : Int32) -> String {
  let out = StringBuilder()
  let stack = [node]
  while stack.pop() is Some(id) {
    let children = match doc.get_node(id) {
      Some(TextNode(text)) => {
        out.write_string(text)
        continue
      }
      Some(ElementNode(element)) => element.children
      Some(DocumentNode(children~)) | Some(DocumentFragmentNode(children~)) =>
        children
      _ => continue
    }
    for i = children.length() - 1; i >= 0; i = i - 1 {
      stack.push(children[i])
    }
  }
  out.to_string()
}

///|
fn extract_document(
  doc : @html.Document,
  response : @core.Response,
  ct : String,
) -> @core.Page {
  let mut base = response.url
  for i in 0..<doc.nodes.length() {
    if doc.get_tag_name(i) == Some("base") {
      if doc.get_attribute(i, "href") is Some(href) {
        base = @url.resolve_html(response.url, href) catch { _ => response.url }
        break
      }
    }
  }
  let links : Array[String] = []
  let images : Array[String] = []
  let seen_links : Map[String, Bool] = Map([])
  let seen_images : Map[String, Bool] = Map([])
  let mut title = ""
  let mut description = ""
  let mut canonical = ""
  let mut links_seen = 0
  let mut links_invalid = 0
  let mut images_found = 0
  let metadata : Map[String, String] = { "content_type": ct }
  for i in 0..<doc.nodes.length() {
    match doc.get_tag_name(i) {
      Some("title") =>
        if title.is_empty() {
          title = descendant_text(doc, i).trim().to_owned()
        }
      Some("a") | Some("area") => {
        let rel = doc.get_attribute(i, "rel").unwrap_or("").to_lower()
        if !has_rel(rel, "nofollow") {
          if doc.get_attribute(i, "href") is Some(href) {
            links_seen += 1
            let candidate = link(base, href)
            if candidate is None {
              links_invalid += 1
            }
            add_unique(links, seen_links, candidate)
          }
        }
      }
      Some("img") =>
        if doc.get_attribute(i, "src") is Some(src) {
          images_found += 1
          add_unique(images, seen_images, link(base, src))
        }
      Some("meta") =>
        if doc.get_attribute(i, "name") is Some(name) &&
          doc.get_attribute(i, "content") is Some(content) {
          if !name.to_lower().has_prefix("crawl.discovery.") {
            let key = name.to_lower()
            if key == "robots" &&
              (
                @core.blocks_link_discovery(content) ||
                @core.blocks_link_discovery(metadata.get(key).unwrap_or(""))
              ) {
              metadata[key] = "nofollow"
            } else {
              metadata[key] = content
            }
          }
          if name.to_lower() == "description" {
            description = content
          }
        }
      Some("link") =>
        if has_rel(doc.get_attribute(i, "rel").unwrap_or(""), "canonical") {
          if doc.get_attribute(i, "href") is Some(href) {
            canonical = link(base, href).unwrap_or("")
          }
        }
      _ => ()
    }
  }
  if links_seen > 0 {
    metadata["crawl.discovery.links_seen"] = links_seen.to_string()
    metadata["crawl.discovery.links_resolved"] = (links_seen - links_invalid).to_string()
    metadata["crawl.discovery.links_invalid"] = links_invalid.to_string()
    metadata["crawl.discovery.links_unique"] = links.length().to_string()
  }
  if images_found > 0 {
    metadata["crawl.discovery.images_found"] = images_found.to_string()
  }
  let text = StringBuilder()
  let stack : Array[Int32] = [doc.body_element]
  while !stack.is_empty() {
    let i = stack.pop().unwrap()
    match doc.get_node(i) {
      Some(TextNode(s)) => {
        text.write_string(s)
        text.write_string(" ")
      }
      Some(ElementNode(e)) =>
        if e.tag_name != "script" &&
          e.tag_name != "style" &&
          e.tag_name != "noscript" &&
          e.tag_name != "template" {
          for j = e.children.length() - 1; j >= 0; j = j - 1 {
            stack.push(e.children[j])
          }
        }
      _ => ()
    }
  }
  {
    url: response.url.key(),
    title,
    description,
    text: text.to_string().trim().to_owned(),
    links,
    images,
    canonical,
    metadata,
  }
}
