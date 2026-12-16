///|
fn Engine::discover_page(
  self : Engine,
  page : @core.Page,
  lease : @core.Task,
) -> @core.Page {
  let links = page.links[:page.links
  .length()
  .min(self.config.max_links_per_page)].to_owned()
  let images = page.images[:page.images
  .length()
  .min(self.config.max_image_previews)].to_owned()
  let metadata = page.metadata.copy()
  for
    reason in [
      "links_enqueued", "links_duplicate", "links_invalid_candidate", "links_out_of_scope",
      "links_security_rejected", "links_depth_limited", "links_capacity_limited",
    ] {
    metadata.remove("crawl.discovery." + reason) |> ignore
  }
  if links.length() != page.links.length() {
    metadata["crawl.discovery.links_truncated"] = "true"
  }
  for key in ["links_truncated", "content_extraction_limited"] {
    if metadata.get("crawl.discovery." + key) == Some("true") {
      self.record_discovery(key, 1)
    }
  }
  if !page.images.is_empty() {
    metadata["crawl.discovery.images_retained"] = images.length().to_string()
    if images.length() != page.images.length() {
      metadata["crawl.discovery.images_truncated"] = "true"
    }
  }
  if !@core.blocks_link_discovery(metadata.get("robots").unwrap_or("")) {
    let counts : Map[String, Int32] = Map([])
    for link in links {
      let reason = self.admit_discovered(link, page.url, lease)
      counts[reason] = counts.get(reason).unwrap_or(0) + 1
    }
    for reason, count in counts {
      metadata["crawl.discovery." + reason] = count.to_string()
      if reason == "links_capacity_limited" {
        self.record_discovery("page_capacity_limited", count)
      }
      self.record_discovery(reason, count)
    }
  }
  { ..page, links, images, metadata, }
}

///|
fn Engine::admit_discovered(
  self : Engine,
  candidate : String,
  source : String,
  lease : @core.Task,
) -> String {
  let url = @url.parse(candidate) catch {
    _ => return "links_invalid_candidate"
  }
  if !self.config.host_allowed(url.host) {
    return "links_out_of_scope"
  }
  @security.check_url(url, self.config) catch {
    _ => return "links_security_rejected"
  }
  let request : @core.Request = {
    url,
    depth: lease.request.depth + 1,
    priority: lease.request.priority,
    source,
  }
  match self.frontier.enqueue_result(request, @clock.epoch_ms()) {
    Enqueued => "links_enqueued"
    Duplicate => "links_duplicate"
    OutOfScope => "links_out_of_scope"
    DepthExceeded => "links_depth_limited"
    CapacityReached => "links_capacity_limited"
  }
}
