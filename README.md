# MoonCrawler

项目作者：[miik-su](https://github.com/miik-su)

[![Focused native verification](https://github.com/miik-su/MoonCrawler/actions/workflows/focused.yml/badge.svg)](https://github.com/miik-su/MoonCrawler/actions/workflows/focused.yml)

面向安全访问、可靠恢复与受限资源导出的 MoonBit 静态网页抓取引擎。

工作流程：URL 规范化 → Host 分组队列 → 默认 curl 安全传输 → Robots / 域名调度 → HTML 提取 → Pipeline → 增量持久化与重启恢复。

当前源码为 **0.3.2 已发布库版本**，面向有明确站点授权范围的静态网页采集和离线内容处理。
0.3.2 包含公开构造 URL 的一致性安全检查；旧版 0.3.1 不含该修复。

**0.3.2 发布核对（2026-12-31）：** [Mooncakes 0.3.2](https://mooncakes.io/docs/miik-su/mooncrawler%400.3.2) 对应 [源码提交 663414c](https://github.com/miik-su/MoonCrawler/commit/663414ceb870bacf9983ace13ba469d4f19d15c7)，两套三平台 CI [运行一](https://github.com/miik-su/MoonCrawler/actions/runs/52927847745) / [运行二](https://github.com/miik-su/MoonCrawler/actions/runs/52927847623) 均通过。本次发布后在未登录的 Linux RC3 工具链独立安装并运行公开 API 示例（User-Agent、HTML 提取、Unicode URL、URL 一致性拒绝）通过，注册表 SHA-256 与发布 ZIP 一致：`c77a68aaea837ba400f27b43891a55d4060d296c7ebc3e5301c0ad1a8a9a5ca3`。该发布后验证是 Linux 消费者实测，不等同于三平台注册表验证；本段为发布后的仓库说明。
[0.3.1 历史 GitHub Release](https://github.com/miik-su/MoonCrawler/releases/tag/0.3.1) · [Mooncakes 安装页](https://mooncakes.io/docs/miik-su/mooncrawler%400.3.2) · [三个使用场景](docs/user-guide.md#三个使用场景) · [申报功能与验证记录](https://github.com/miik-su/MoonCrawler/blob/53f9c318d1040c258e9eb599dff9aafbc0811d76/evidence/2026-12-12-application-review/README.md)

支持范围见[兼容矩阵](docs/compatibility.md)。各批验证按被测提交索引，包含三平台
定向运行及历史合成负载数据。[0.3.0 三平台结果及模型](https://github.com/miik-su/MoonCrawler/tree/main/evidence/2026-11-26-0.3.0) ·
[第四轮三平台回归与验证边界](https://github.com/miik-su/MoonCrawler/tree/main/evidence/2026-12-19-attribution) · [历次验证记录](https://github.com/miik-su/MoonCrawler/blob/main/docs/verification.md)

[覆盖引导与 Linux/ext4 虚拟断电结果](https://github.com/miik-su/MoonCrawler/tree/main/evidence/2026-11-26-specialized)
记录了测量数据、修复前后的结果及适用范围。
[Windows 与 macOS 恢复模型](https://github.com/miik-su/MoonCrawler/tree/main/evidence/windows-macos-power-loss-model)
记录了 Windows 与 macOS ARM 各六项持久化文件状态测试的结果。受设备条件限制，
Windows/NTFS 和 macOS/APFS 的实机断电恢复及设备写缓存丢失尚未实测。
[Linux 系统 DNS 与导出写满实测](https://github.com/miik-su/MoonCrawler/tree/main/evidence/linux-system-boundaries)
记录了 CNAME 最终地址检查、内核写满错误和同一作业的重新导出结果。

## 快速开始

要求 MoonBit 编译器 `1.0.0-rc3` 或更新版本、Native 工具链和 curl。
CI 固定使用 `moonc v1.0.0-rc3+59b6157b9`，检查、构建 CLI 与离线示例并运行完整 Native 测试。SDK 与 Core 归档的 SHA-256 在[仓库 CI 安装步骤](https://github.com/miik-su/MoonCrawler/tree/main/.github/actions/setup)校验后才解包。
需要 Native C 工具链。Windows 使用 MSVC 和系统 curl，Ubuntu 另需 OpenSSL 开发库，
macOS 使用 Xcode Command Line Tools。先运行 `moon version --all` 和 `curl --version`。

无需联网即可运行离线示例（依赖下载完成后），它会向标准输出写出两条 JSONL 页面记录：

```sh
moon update
moon run examples/offline --target native
```

实际抓取需要授权站点。下面使用 `example.com` 作为域名占位，运行前将配置和种子替换为你获准访问的站点。

```sh
moon run cmd/mooncrawler --target native -- init config.json
```

编辑 `config.json`，将 `allowed_hosts` 设置为准备抓取的授权站点域名。
默认开启 Robots、单域名并发 1、请求间隔 1000ms、总任务上限 1000。

```sh
moon run cmd/mooncrawler --target native -- validate config.json
moon run cmd/mooncrawler --target native -- crawl config.json data/job https://example.com/
moon run cmd/mooncrawler --target native -- status data/job
moon run cmd/mooncrawler --target native -- stats data/job
moon run cmd/mooncrawler --target native -- stats data/job --discovery
moon run cmd/mooncrawler --target native -- stats data/job --prometheus
moon run cmd/mooncrawler --target native -- export data/job pages.jsonl
```

运行时可在另一终端执行 `moon run cmd/mooncrawler --target native -- pause data/job`，
等待原进程退出并保存状态后，用 `moon run cmd/mooncrawler --target native -- resume data/job`
按保存的配置继续。`status` 显示保存的错误详情，`stats` 默认输出 JSON。
加上 `--prometheus` 可将保存的任务状态、页面数、尝试和重试计数输出为 Prometheus 文本。
作业结束后用 `stats JOBDIR --discovery` 查看已保存页面的链接发现、任务拒绝和图片截断计数。
HTML 相对链接支持 Unicode 路径和空格，图片引用上限独立于网页发现。
默认 HTML 解析器超过 DOM 结构预算时仍可在输入限额内发现链接，并报告内容提取受限。
`--fail-on-incomplete` 检查当前任务状态及本次运行的漏采。跨续跑验收请使用 `--fail-on-incomplete-job`，旧作业历史未知时返回非零。当前源码允许两个开关放在抓取或恢复子命令前、参数之间或末尾，例如 `resume --fail-on-incomplete-job JOBDIR`。已发布的 0.3.1 仅支持末尾的运行级开关。
[发现规则与回归方法](docs/link-discovery.md)
导出持有作业锁并拒绝覆盖已有文件，使用按需读取器逐条输出正文。

在源码仓库可运行真实 HTTP CLI 冒烟检查（使用本机回环服务）：

```sh
moon run tools/cli_smoke.mbtx
```

## 模块

项目与已有爬虫框架共享 URL、Robots、调度和 HTML 提取等基础能力。
本项目的独立成果集中在默认网络边界、增量持久化、故障恢复验证和按需页面导出；
详见[同类项目对照](https://github.com/miik-su/MoonCrawler/blob/main/docs/peer-comparison.md)。
可选择从 Sitemap XML（含索引或 Robots 声明）发现页面，对上一轮作业执行条件重抓，
或通过 MoonBit API 使用单元素选择器提取字段。范围和命令见[使用指南](docs/user-guide.md)。
CLI 文件作业按记录恢复、压缩与导出，运行后可选输出 JSON 指标。

| 包 | 能力 |
| --- | --- |
| `url` / `core` | URL 规范化、相对链接、过滤、模型与配置 |
| `frontier` / `retry` | 优先级堆、延迟堆、去重、租约、状态与退避 |
| `scheduler` / `robots` / `sitemap` | 域名/全局限流、暂停、规则与缓存、有界 XML 发现 |
| `security` / `fetcher` | SSRF 策略、DNS 检查与固定连接 IP、受限 HTTP(S) |
| `parser` / `pipeline` | HTML5 DOM、有限单元素选择器、内容清洗和过滤 |
| `storage` / `engine` | 内存/文件适配器、JSONL、原子检查点、完整生命周期 |

UnsafeFetcher、Parser、Processor、Storage 开放给外部 MoonBit 包实现。
UnsafeFetcher 是可信代码扩展，不是安全沙箱。Engine 使用单进程重启恢复；
Frontier 的独立 fencing API 不表示 Engine 提供运行时抢占、续租或分布式执行。
项目源码、CLI、验证脚本均为 MoonBit；默认传输适配器调用 curl。
`MOONCRAWLER_CURL` 可指定可信的 curl 可执行文件路径。

## 文档

- [架构与扩展接口](docs/architecture.md)
- [配置字段](docs/configuration.md)
- [使用指南与故障排查](docs/user-guide.md)
- [软件许可、协议与数据边界](docs/contracts.md)
- [安全报告渠道](SECURITY.md)
- [兼容性与后续计划](docs/compatibility.md)
- [关键验证记录](https://github.com/miik-su/MoonCrawler/blob/main/docs/verification.md)
- [依赖、Scrapy 与 RFC 参考来源](THIRD_PARTY_NOTICES.md)
- [代码与验证材料来源](docs/source-provenance.md)
- [本期实质贡献索引](https://github.com/miik-su/MoonCrawler/blob/main/docs/monthly-contributions.md)
- [持续维护基线](https://github.com/miik-su/MoonCrawler/blob/main/docs/maintenance-baseline.md)
- [工程与材料准备状态](https://github.com/miik-su/MoonCrawler/blob/main/docs/participation-readiness.md)
- [申报承诺逐项核对](https://github.com/miik-su/MoonCrawler/tree/main/evidence/2026-12-12-application-review)

测试范围、命令和原始结果见[验证记录](https://github.com/miik-su/MoonCrawler/blob/main/docs/verification.md)。API 精确签名见各包的 `pkg.generated.mbti`。
包名为 `miik-su/mooncrawler`，公开版本见 [Mooncakes 包页面](https://mooncakes.io/docs/miik-su/mooncrawler)。
在其他 MoonBit 项目中可用 `moon add miik-su/mooncrawler@0.3.2` 安装已发布的 0.3.2，构建时选择 Native 目标。
[0.3.1 发布源码](https://github.com/miik-su/MoonCrawler/tree/0.3.1) · [0.3.1 发布与独立安装验证](https://github.com/miik-su/MoonCrawler/tree/main/evidence/2026-12-12-mooncakes)
如需复现 2026-11-28 的发行版，可指定 `miik-su/mooncrawler@0.3.0`。各版本修复见[变更日志](CHANGELOG.md)。
历史证据、验证脚本及探针保存在 GitHub，发布包将它们排除。打包后源码检查和离线示例可用
`moon run tools/package_check.mbtx` 验证。
0.3.2 已发布至 Mooncakes，发布流程与独立消费者验证见[发布流程与门槛](docs/release-candidate.md)。历史 0.3.1 证据保留原版本。
项目源代码采用 [Apache-2.0](LICENSE)。[NOTICE](NOTICE) 和
[第三方声明](THIRD_PARTY_NOTICES.md) 记录归属和依赖许可证。
