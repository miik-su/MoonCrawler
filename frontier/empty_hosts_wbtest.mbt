///|
test "retire drained host queues before claiming a later task" {
  let queue = Frontier::new({
    ..@core.Config::default(),
    allow_any_public_host: true,
    max_pages: 10001,
  })
  for i in 0..<10000 {
    let url = @url.parse("https://host-\{i}.example/")
    assert_true(queue.enqueue({ url, depth: 0, priority: 0, source: "", }, 0L))
    queue.complete(queue.claim(0L).unwrap())
  }
  assert_true(queue.ready.is_empty())
  let url = @url.parse("https://last.example/")
  assert_true(queue.enqueue({ url, depth: 0, priority: 0, source: "", }, 10L))
  assert_true(queue.claim(9L) is None)
  let checks = queue.candidate_checks()
  assert_eq(queue.claim(10L).unwrap().request.url, url)
  assert_eq(queue.candidate_checks() - checks, 1)
}
