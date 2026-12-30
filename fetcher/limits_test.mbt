///|
async test "real transport rejects oversized responses and times out stalled servers" {
  @async.with_timeout(20000, () => {
    let server = @http.Server(@socket.Addr::parse("127.0.0.1:0"))
    defer server.close()
    let mut oversized_seen = false
    @async.with_task_group(group => {
      group.spawn_bg(() => {
        let (conn, _) = server.accept()
        defer conn.close()
        ignore(conn.read_request())
        oversized_seen = true
        conn.skip_request_body()
        conn.send_response(200, "OK", extra_headers={
          "Content-Type": "text/html",
          "Content-Length": "20",
        })
        conn.write("01234567890123456789")
        conn.end_response()
      })
      let c = {
        ..{ ..@core.Config::default(), allow_any_public_host: true, },
        allow_loopback: true,
        max_body_bytes: 4,
      }
      let fetcher : @fetcher.CurlFetcher = { program: "curl", }
      assert_true(
        try
          fetcher.request(
            @url.parse("http://127.0.0.1:\{server.addr.port()}/"),
            c,
          )
        catch {
          @core.Capacity(_) => true
          @core.Protocol(detail) => detail == "curl transport exit 63"
          _ => false
        } noraise {
          _ => false
        },
      )
    })
    assert_true(oversized_seen)
    let mut stalled_seen = false
    @async.with_task_group(group => {
      group.spawn_bg(() => {
        let (conn, _) = server.accept()
        defer conn.close()
        ignore(conn.read_request())
        stalled_seen = true
        // Stall substantially longer than the request timeout. Give process
        // startup adequate time on a loaded runner before requiring a request.
        @async.sleep(6000)
      })
      let c = {
        ..{ ..@core.Config::default(), allow_any_public_host: true, },
        allow_loopback: true,
        timeout_ms: 2000,
      }
      let fetcher : @fetcher.CurlFetcher = { program: "curl", }
      assert_true(
        try
          fetcher.request(
            @url.parse("http://127.0.0.1:\{server.addr.port()}/"),
            c,
          )
        catch {
          @async.TimeoutError => true
          @core.Network(detail) => detail == "curl transport exit 28"
          _ => false
        } noraise {
          _ => false
        },
      )
    })
    assert_true(stalled_seen)
  })
}
