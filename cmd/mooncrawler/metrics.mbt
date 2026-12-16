///|
// Saved job statistics are gauges because a restored job may roll back.
fn print_job_metrics(
  counts : Map[String, Int32],
  pages : Int32,
  attempts : Int32,
  retries : Int32,
) -> Unit {
  println("# TYPE mooncrawler_job_tasks gauge")
  for
    (state, label) in [
      (@core.Pending, "pending"),
      (@core.Running, "running"),
      (@core.RetryPending, "retry_pending"),
      (@core.Succeeded, "succeeded"),
      (@core.PermanentlyFailed, "permanently_failed"),
      (@core.Cancelled, "cancelled"),
      (@core.SkippedByPolicy, "skipped_by_policy"),
      (@core.BlockedByRobots, "blocked_by_robots"),
    ] {
    let value = counts.get(@json.to_json(state).stringify()).unwrap_or(0)
    println("mooncrawler_job_tasks{state=\"\{label}\"} \{value}")
  }
  for
    (name, value) in [
      ("mooncrawler_job_pages", pages),
      ("mooncrawler_job_task_attempts", attempts),
      ("mooncrawler_job_task_retries", retries),
    ] {
    println("# TYPE \{name} gauge")
    println("\{name} \{value}")
  }
}

///|
async fn print_discovery_stats(directory : String) -> Unit {
  let reader = @storage.PageReader::open(directory)
  defer reader.close()
  let fields = [
    "links_seen", "links_processed", "links_resolved", "links_invalid", "links_unique",
    "links_enqueued", "links_duplicate", "links_invalid_candidate", "links_out_of_scope",
    "links_security_rejected", "links_depth_limited", "links_capacity_limited", "links_truncated",
    "images_found", "images_retained", "images_truncated", "scan_incomplete", "content_extraction_limited",
  ]
  let totals = Map::from_array(fields.map(field => (field, 0L)))
  let mut with_diagnostics = 0
  reader.visit_pages(page => {
    let mut observed = false
    for field in fields {
      if page.metadata.get("crawl.discovery." + field) is Some(value) {
        observed = true
        let count = if field.has_suffix("_truncated") ||
          field == "scan_incomplete" ||
          field == "content_extraction_limited" {
          if value == "true" {
            1L
          } else {
            0L
          }
        } else {
          @string.parse_int64(value).clamp(min=0L, max=1048576L) catch {
            _ => 0L
          }
        }
        totals[field] = totals[field] + count
      }
    }
    if observed {
      with_diagnostics += 1
    }
  })
  println(
    Json::object({
      "job_omissions": @json.to_json(reader.job_omissions()),
      "saved_pages": @json.to_json(reader.page_count()),
      "pages_with_discovery": @json.to_json(with_diagnostics),
      "discovery": Json::object(
        totals.map((_, count) => Json::number(count.to_double())),
      ),
    }).stringify(indent=2),
  )
}
