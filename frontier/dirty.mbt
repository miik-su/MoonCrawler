///|
pub fn Frontier::drain_changes(self : Frontier) -> Array[@core.Task] {
  let changes = self.dirty.values().to_array()
  self.dirty.clear()
  changes
}

///|
/// Restore an unacknowledged batch without overwriting a newer task update.
pub fn Frontier::restore_changes(
  self : Frontier,
  changes : Array[@core.Task],
) -> Unit {
  for task in changes {
    let key = task.request.url.key(include_query=self.config.include_query)
    if !self.dirty.contains(key) {
      self.dirty[key] = task
    }
  }
}
