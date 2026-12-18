///|
struct AnswerSet {
  values : Array[String]
}

///|
impl @security.Resolver for AnswerSet with fn resolve(_self, _host, _port) {
  raise @security.Unknown
}

///|
impl @security.Resolver for AnswerSet with fn resolve_all(self, _host, port) {
  self.values.map(ip => {
    @socket.Addr::parse("\{ip}:\{port}") catch {
      _ => raise @security.Unknown
    }
  })
}

///|
async test "mixed DNS answers fail closed regardless of ordering" {
  let config = { ..@core.Config::default(), allowed_hosts: ["example.com"], }
  let url = @url.parse("https://example.com/")
  for values in [["8.8.8.8", "10.0.0.1"], ["10.0.0.1", "8.8.8.8"], []] {
    assert_true(
      try
        @security.resolve_checked(url, config, resolver=AnswerSet::{ values, })
      catch {
        @core.Security(_) => true
        _ => false
      } noraise {
        _ => false
      },
    )
  }
  assert_eq(
    @security.resolve_checked(url, config, resolver=AnswerSet::{
      values: ["8.8.8.8", "1.1.1.1"],
    }),
    "8.8.8.8",
  )
}

///|
test "persisted page validation is not connection authorization" {
  let config = { ..@core.Config::default(), allowed_hosts: ["10.0.0.1"], }
  let page : @core.Page = {
    url: "http://10.0.0.1/",
    title: "",
    text: "archived",
    description: "",
    canonical: "",
    metadata: {},
    links: [],
    images: [],
  }
  @core.validate_page(config, page) |> ignore
  assert_true(
    try @security.check_url(@url.parse(page.url), config) catch {
      @core.Security(_) => true
      _ => false
    } noraise {
      _ => false
    },
  )
}

///|
async test "numeric DNS suffixes still require public resolution and numeric literals stay strict" {
  let config = { ..@core.Config::default(), allow_any_public_host: true, }
  let target = @url.parse("https://example.123/")
  assert_eq(
    @security.resolve_checked(target, config, resolver=AnswerSet::{
      values: ["8.8.8.8"],
    }),
    "8.8.8.8",
  )
  assert_true(
    try
      @security.resolve_checked(target, config, resolver=AnswerSet::{
        values: ["10.0.0.1"],
      })
    catch {
      @core.Security(_) => true
      _ => false
    } noraise {
      _ => false
    },
  )
  for
    name in [
      "127.1", "0177.0.0.1", "0x7f.1", "127.0x0.0.1", "127.0.0.0x1", "169.254.169.254",
    ] {
    assert_true(
      try @security.check_url(@url.parse("https://" + name), config) catch {
        @core.Security(_) => true
        _ => false
      } noraise {
        _ => false
      },
    )
  }
}
