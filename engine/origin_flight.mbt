///|
priv struct OriginFlight {
  lock : @async.Mutex
  mut waiters : Int32
  mut redirect : (@url.Url, Int32)?
}
