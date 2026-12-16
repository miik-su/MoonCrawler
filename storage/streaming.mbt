///|
fn Catalog::metadata(self : Catalog) -> Snapshot {
  {
    version: 1,
    config: self.config,
    tasks: self.tasks,
    pages: [],
    saved_at: self.saved_at,
  }
}

///|
/// The returned Snapshot carries task/config metadata only. A legacy monolithic
/// checkpoint is migrated through the existing bounded compatibility path.
pub async fn FileStore::load_metadata(
  self : FileStore,
) -> (Snapshot, @core.PageLedger)? {
  if !@fs.exists(self.directory + "/index.json") {
    if self.load() is None {
      return None
    }
  }
  let catalog = scan_catalog(self.directory)
  self.omissions = Some(catalog.omissions)
  self.sequence = catalog.sequence
  self.job_id = catalog.job_id
  self.job_config = Some(catalog.config)
  self.ledger = catalog.ledger
  Some((catalog.metadata(), catalog.ledger.copy()))
}

///|
/// Read the locked job's latest pages in record order. Consume pages promptly.
pub async fn FileStore::visit_pages(
  self : FileStore,
  visit : async (@core.Page) -> Unit,
) -> Unit {
  if @fs.exists(self.directory + "/index.json") {
    scan_catalog(self.directory).visit(self.directory, visit)
  }
}

///|
/// Publish a replacement index after all new shards are synchronized, retaining
/// only one decoded source record plus a bounded destination shard batch.
pub async fn FileStore::compact(self : FileStore) -> Unit {
  let catalog = scan_catalog(self.directory)
  if catalog.job_id != self.job_id || catalog.sequence != self.sequence {
    raise @core.Storage("compaction job identity changed")
  }
  self.write_checkpoint_data(catalog.config, catalog.tasks, catalog.saved_at, visit => {
    catalog.visit(self.directory, visit)
  })
  self.ledger = catalog.ledger
}

///|
/// Status read can overlap an atomic writer. Missing or replaced records retry once.
pub async fn read_job_metadata(directory : String) -> (Snapshot, Int32)? {
  if !@fs.exists(directory + "/index.json") {
    return read_snapshot(directory).map(s => {
      ({ ..s, pages: [], }, s.pages.length())
    })
  }
  let catalog = scan_catalog(directory) catch { _ => scan_catalog(directory) }
  Some((catalog.metadata(), catalog.ledger.count()))
}

///|
let discovery_limits : Array[String] = [
  "seed_capacity_limited", "sitemap_capacity_limited", "page_capacity_limited", "links_truncated",
  "content_extraction_limited",
]

///|
/// Stage cumulative discovery flags for the next journal or checkpoint publication.
pub fn FileStore::track_discovery(
  self : FileStore,
  counters : Map[String, Int64],
) -> Unit {
  let flags = self.omissions.unwrap_or(
    if self.job_config is None {
      []
    } else {
      ["history_unknown"]
    },
  )
  for key in discovery_limits {
    if counters.get(key).unwrap_or(0L) > 0L && !flags.contains(key) {
      flags.push(key)
    }
  }
  self.omissions = Some(flags)
}

///|
pub fn FileStore::job_omissions(self : FileStore) -> Array[String] {
  self.omissions.unwrap_or(["history_unknown"]).copy()
}

///|
pub fn PageReader::job_omissions(self : PageReader) -> Array[String] {
  self.catalog.omissions.copy()
}
