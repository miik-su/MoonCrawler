///|
async test "real curl transport sends headers and leaves redirects to engine" {
  @async.with_timeout(10000, () => {
    let server = @http.Server(@socket.Addr::parse("127.0.0.1:0"))
    defer server.close()
    @async.with_task_group(group => {
      group.spawn_bg(() => {
        let (conn, _) = server.accept()
        defer conn.close()
        let request = conn.read_request()
        assert_eq(
          request.headers.get("User-Agent"),
          Some(@core.Config::default().user_agent),
        )
        assert_eq(request.path, "/start?x=1")
        conn.skip_request_body()
        conn.send_response(302, "Found", extra_headers={
          "Location": "/next",
          "Content-Type": "text/html",
        })
        conn.write("<p>redirect")
        conn.end_response()
      })
      let config = {
        ..{ ..@core.Config::default(), allow_any_public_host: true, },
        allow_loopback: true,
      }
      let fetcher : @fetcher.CurlFetcher = { program: "curl", }
      let response = fetcher.request(
        @url.parse("http://127.0.0.1:\{server.addr.port()}/start?x=1"),
        config,
      )
      assert_eq(response.status, 302)
      assert_eq(response.headers["location"], "/next")
      assert_eq(response.body, "<p>redirect")
    })
  })
}

///|
async test "HEAD returns metadata without downloading a representation body" {
  @async.with_timeout(10000, () => {
    let server = @http.Server(@socket.Addr::parse("127.0.0.1:0"))
    defer server.close()
    @async.with_task_group(group => {
      group.spawn_bg(() => {
        let (conn, _) = server.accept()
        defer conn.close()
        let request = conn.read_request()
        assert_eq(request.meth, @http.Head)
        conn.skip_request_body()
        conn.send_response(200, "OK", extra_headers={
          "Content-Type": "text/html",
          "Content-Length": "20",
          "ETag": "head-fixture",
        })
        conn.end_response()
      })
      let config = {
        ..@core.Config::default(),
        allowed_hosts: ["127.0.0.1"],
        allow_loopback: true,
        max_body_bytes: 4,
      }
      let fetcher : @fetcher.CurlFetcher = { program: "curl", }
      let response = fetcher.request(
        @url.parse("http://127.0.0.1:\{server.addr.port()}/"),
        config,
        verb="HEAD",
      )
      assert_eq(response.status, 200)
      assert_eq(response.headers["content-length"], "20")
      assert_eq(response.headers["etag"], "head-fixture")
      assert_eq(response.body, "")
    })
  })
}
