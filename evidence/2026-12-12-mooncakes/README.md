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
上表为 Windows 本地结果。三个平台均使用 `moonc v1.0.0-rc1+3c0520448`。

## Ubuntu 与 macOS ARM64 独立安装

2026-12-12，[定向安装作业](https://github.com/miik-su/MoonCrawler/actions/runs/48969379394)在两个全新运行器上分别创建仓库外的 Native 项目。
两份日志均记录了从 Mooncakes 下载 `miik-su/mooncrawler@0.3.1`、核对依赖声明与已安装清单、
通过 `moon check --target native --deny-warn` 并运行下方四项断言的过程。

| 运行器 | 实测架构 | 安装、严格编译、运行 | 原始日志 |
| --- | --- | --- | --- |
| [Ubuntu 24.04](https://github.com/miik-su/MoonCrawler/actions/runs/48969379394/job/150616448864) | Linux x86_64 | 均通过 | [Ubuntu 日志](ubuntu-24.04-x86_64.log) |
| [macOS 15](https://github.com/miik-su/MoonCrawler/actions/runs/48969379394/job/150616448656) | Darwin arm64 | 均通过 | [macOS 日志](macos-15-arm64.log) |

日志保留 GitHub 返回的时间戳、控制符和换行。SHA-256 如下。

```text
e5a5ec77f93eb226de5b493b815750e424be171cebe662e8523771a473302e7f  ubuntu-24.04-x86_64.log
48e9acc7e84659e0734692a7917966a91273d0f1f2292e52d3ca023f84e1682d  macos-15-arm64.log
```

[验证工作流](../../.github/workflows/registry-031.yml)和[独立项目样例](../../.github/registry-consumer/)
只验证注册表安装、Native 编译、默认 User-Agent 和合成 HTML 的标题、正文及链接提取。
此次安装验证未访问真实站点，未覆盖其他架构或全量测试。仓库源码的验证见[定向 CI 日志](../2026-12-12-application-review/README.md)。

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
