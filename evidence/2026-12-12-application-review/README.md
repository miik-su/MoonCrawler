# MoonCrawler 申报承诺核对

2026-12-12 依据申报书核对。申报书引用的 [0245e3f](https://github.com/miik-su/MoonCrawler/commit/0245e3f9f9606a20eb39044c39986bc8da2ad496) 是链接发现回归的归档提交。以下同时列出当时的证据和本轮 HEAD 整改。赛后变更和证据按各自提交记录。

| 申报承诺 | 实现与验证 |
| --- | --- |
| URL 规范化、去重、范围与深度控制，Host 分组调度 | [URL](../../url/url.mbt)、[Frontier](../../frontier/frontier.mbt)和[配置边界](../../docs/configuration.md)均已落地。回环用例覆盖中文、空格和相对链接，100K 合成队列与公平调度已复测。 |
| HTTP(S)、GET/HEAD、受限重试和条件重抓 | [curl 适配器](../../fetcher/fetcher.mbt)提供 GET/HEAD，引擎与 CLI 使用 GET。[条件重抓说明](../../docs/user-guide.md#条件重抓)记录 ETag、Last-Modified 和对应 304 语义。本轮修复 HEAD 被 GET 正文大小限制误拦截的问题。 |
| 域名白名单、IP 和 DNS 检查、连接固定、TLS 与逐跳策略 | 实现见 [Security](../../security)及[兼容矩阵](../../docs/compatibility.md)。保留了 [Linux DNS](../linux-system-boundaries/README.md)与[TLS 主机名](../linux-tls-hostname/README.md)专项证据。系统解析器验证当前返回的 IPv4，未遍历公共 DNS 的所有地址及缓存行为。 |
| Robots 规则、重定向、缓存、并发与请求间隔 | [Robots](../../robots)和[调度](../../scheduler)已有实现。策略受配置限制，记录了版本组、延迟、重定向和缓存边界。[回归证据](../2026-12-10-policy-scheduling/README.md) |
| HTML5 提取、Pipeline、链接与图片独立限额 | [Parser](../../parser)及 [Pipeline](../../pipeline)已实现，对过大 DOM 使用有界链接发现。1000 个图片引用与 100 个相对目标的三平台结果、限额和原始输出均可核对。[链接发现验证](../2026-12-05-link-discovery/README.md) |
| MemoryStore、FileStore、增量日志、分片检查点与流式恢复 | [Storage](../../storage)和 [Engine](../../engine)已实现。65 MiB 聚合页样本及父页超预算后子任务保留均复测。恢复允许重新发出中断的请求，文件状态模型覆盖已记录的故障组合。[恢复模型](../windows-macos-power-loss-model/README.md) |
| 资源上限、CLI、示例和四个扩展点 | [快速开始](../../README.md)、[配置](../../docs/configuration.md)和[架构](../../docs/architecture.md)提供示例与说明。CLI 包含初始化、校验、抓取、暂停、恢复、状态、发现统计、Prometheus 文本及 JSONL 导出。UnsafeFetcher 由调用方信任并承担网络约束，Parser、Processor 和 Storage 可独立替换。 |
| Native、静态页面、IPv4、UTF-8/ASCII 与 Sitemap 边界 | [兼容矩阵](../../docs/compatibility.md)列出启用条件和限制。Sitemap 受同源和目录范围约束；Engine 使用单进程恢复。 |
| 项目许可、来源、使用边界和模型说明 | [Apache-2.0](../../LICENSE)、[NOTICE](../../NOTICE)、[第三方声明](../../THIRD_PARTY_NOTICES.md)、[贡献](../../CONTRIBUTING.md)、[安全报告](../../SECURITY.md)及[合理使用](../../docs/acceptable-use.md)均在仓库。Scrapy 为设计参考；合成队列和页面夹具无第三方 AI 权重。依赖 x 0.5.7 的包根完整许可证文本缺口已记录。[依赖清单](../../docs/dependency-licenses.md) |
| 定向测试、CI、公开发布与交付 | [11 月 10 日五组结果](../2026-11-10/README.md)、[RC1 验收 CI](../2026-11-29-rc1-acceptance/README.md)和 [12 月 10 日三平台回归](../2026-12-10-policy-scheduling/README.md)分别对应各自提交。[Mooncakes 0.3.0](https://mooncakes.io/docs/miik-su/mooncrawler) 已公开发布，并有[独立安装记录](../2026-11-28-mooncakes/README.md)。 |

## 本轮定向复测

HEAD 修复提交为 `54ba446`。Windows 使用 `moonc v1.0.0-rc1+3c0520448`。
新增回环用例在修复前返回 Protocol 错误。修复后，服务端确认收到 HEAD，响应保留
`Content-Length: 20` 和 ETag，实际正文为空；GET 的 4 字节限额仍由原回归用例验证。

- Native 严格检查、格式检查、公开接口生成通过，公开接口无变化。
- Fetcher、100K 队列、65 MiB 检查点、故障恢复、调度与相对链接，共 12 项定向测试通过。
- 回环 CLI 冒烟覆盖抓取、恢复、导出、条件 GET、Robots Sitemap、100 个相对目标与 1000 个图片引用、5000 张图片时的后续链接发现，以及超预算父页的子任务恢复。

GitHub 首轮的 Ubuntu 24.04 和 macOS 15 ARM64 通过。Windows 2022 因官方安装脚本摘要变更在安装阶段停止，未执行测试。
核对脚本后以 `d822870` 更新 Windows 摘要，仍使用同一 RC1；随后三个平台的 Native 检查、构建和核心定向作业均通过。
[首轮结果](https://github.com/miik-su/MoonCrawler/actions/runs/48928844845) ·
[三平台复测及原始作业日志](https://github.com/miik-su/MoonCrawler/actions/runs/48929149886)

100K 结果来自合成任务，65 MiB 结果来自合成页面聚合往返。历史三平台结果对应各自记录的源码，
本轮定向复测不包含全量测试、公开站点吞吐量、全面安全审计或设备掉电验证。
本轮 GitHub 修复尚未重新发布至 Mooncakes。

### 条件重抓补测

Windows 本地 RC1 运行 `moon run tools/cli_smoke.mbtx` 成功。除同时提供两个验证器的原有场景外，
回环服务还分别核对了两个 URL 的请求头。只有 Last-Modified 的页面仅发送 If-Modified-Since，
收到 304 后导出保留原页。只有 ETag 的页面仅发送 If-None-Match，收到更新的 200 后导出新内容。
两个场景各收到一次条件请求。测试使用独立的前后两轮文件作业和合成页面。

`moon test engine/contracts_test.mbt engine/engine_test.mbt storage/page_validation_test.mbt pipeline/pipeline_test.mbt --target native --deny-warn`
通过 6 项，涉及页面身份、范围过滤、抓取及暂停恢复、存储预算和内容清洗。

### 条件重抓三平台定向 CI

[提交 308c603 的运行记录](https://github.com/miik-su/MoonCrawler/actions/runs/48929942161)中，
Windows 2022、Ubuntu 24.04 和 macOS 15 ARM64 均通过。每个平台的队列与策略测试为 6/6，
集成与故障处理为 9/9，Native 检查、构建、格式、接口对照、回环 CLI 及本地打包验证均成功。
日志保留 GitHub 返回的时间戳、控制符和换行。此轮仅验证选定路径，未执行全量测试或注册表发布。

[Windows 原始日志](48929942161/windows-2022.log) · [Ubuntu 原始日志](48929942161/ubuntu-24.04.log) · [macOS 原始日志](48929942161/macos-15.log)

### 0.3.1 发布前验证

[源码 b3f0c2e](https://github.com/miik-su/MoonCrawler/commit/b3f0c2e84f06be7fa88c2b32f9785dcad25bf2b4)
同步了模块版本、CLI 帮助和默认 User-Agent。[定向 CI](https://github.com/miik-su/MoonCrawler/actions/runs/48930407388)
在三个平台均通过，包括 Native 检查、构建、格式、接口、回环 CLI 和本地打包检查。

| 平台 | 队列与策略 | 集成与故障处理 | GitHub 原始作业日志 |
| --- | --- | --- | --- |
| Windows 2022 | 6/6 | 9/9 | [日志](48930407388/windows-2022.log) |
| Ubuntu 24.04 | 6/6 | 9/9 | [日志](48930407388/ubuntu-24.04.log) |
| macOS 15 ARM64 | 6/6 | 9/9 | [日志](48930407388/macos-15.log) |

Windows 本地运行 `moon run tools/package_check.mbtx`，归档含 151 个文件，必需条目与排除项检查通过。
解包后 Native 严格检查通过，CLI 版本匹配，离线示例输出两条 JSONL 记录。
本节仅记录定向测试和本地包验证。未运行全量测试，注册表发布和独立安装需另行核验。
