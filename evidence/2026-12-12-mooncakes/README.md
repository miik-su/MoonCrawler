# Mooncakes 0.3.1 发布与独立安装验证

2026-12-12，`miik-su` 已将 [miik-su/mooncrawler@0.3.1](https://mooncakes.io/docs/miik-su/mooncrawler@0.3.1)
发布到 Mooncakes。发布工作区对应 [886a93d](https://github.com/miik-su/MoonCrawler/commit/886a93dad1bd1b3bb105c84495e2693185b1b3e0)。
该提交在[三平台定向 CI](https://github.com/miik-su/MoonCrawler/actions/runs/48930407388)通过的版本上仅增加验证记录。

| 步骤 | 实测结果 |
| --- | --- |
| `moon publish --dry-run` | 源码与解包检查通过，服务端返回 202 Accepted |
| `moon publish` | 服务端返回 200 OK，退出码 0 |
| 独立项目执行 `moon update` 和 `moon add miik-su/mooncrawler@0.3.1` | 注册表下载成功，项目依赖与已安装模块清单均为 0.3.1 |
| `moon check --target native --deny-warn` | 退出码 0 |
| `moon run cmd/main --target native` | 退出码 0，默认 User-Agent、标题、正文及中文和空格相对链接编码断言通过 |

发布后本地 ZIP 的 SHA-256 为 `f8e9d456150cb9761e9720cb18909a285e3fd53f6620ca9746db5d163b6c9b03`。
独立安装使用 Windows 与 `moonc v1.0.0-rc1+3c0520448`。验证程序通过注册表依赖调用公开 API，
使用合成 HTML，未运行全量测试。其他平台的源码验证范围见[定向 CI 日志](../2026-12-12-application-review/README.md)。

## 关键输出摘录

```text
Server status: 202 Accepted
Server status: 200 OK
Downloading miik-su/mooncrawler@0.3.1
Mooncakes miik-su/mooncrawler@0.3.1: native consumer passed
```

## 复现独立项目检查

在独立的 Native 模块中添加上述版本，在 `cmd/main/moon.pkg` 导入
`miik-su/mooncrawler/core`、`miik-su/mooncrawler/parser`、`miik-su/mooncrawler/url`，
并设置 `pkgtype(kind: "executable")`。以下为使用的 `cmd/main/main.mbt`。

```moonbit
fn main raise {
  assert_eq(@core.Config::default().user_agent, "MoonCrawler/0.3.1")
  let input : @core.Response = {
    url: @url.parse("https://example.com/"),
    status: 200,
    headers: { "content-type": "text/html" },
    body: "<title>Registry check</title><p>Offline test</p><a href='中文 page'></a>",
  }
  let page = @parser.extract(input)
  assert_eq(page.title, "Registry check")
  assert_eq(page.text, "Offline test")
  assert_eq(page.links, ["https://example.com/%E4%B8%AD%E6%96%87%20page"])
  println("Mooncakes miik-su/mooncrawler@0.3.1: native consumer passed")
}
```
