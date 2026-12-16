# 2026-12-16 · MoonCrawler 三平台定向回归

[首次运行 49796608761](https://github.com/miik-su/MoonCrawler/actions/runs/49796608761) 的 Windows 作业在测试前因 MoonBit 官方 PowerShell 安装脚本 SHA-256 与固定值不符而中止。后续取证步骤也因缺少 moon 失败。
[修复 ea49f12](https://github.com/miik-su/MoonCrawler/commit/ea49f12107f0cffdaf4714b38bfbf1798f1c23f4) 仅更新已审查的 Windows 安装脚本摘要及校验失败提示，保留安装前校验和安装后编译器版本检查。未改动项目代码、测试断言或 Unix 安装器摘要。
[修复后运行 49801377410](https://github.com/miik-su/MoonCrawler/actions/runs/49801377410) 三个平台均通过，使用 moonc 1.0.0-rc1+3c0520448。

| 提交 | GitHub 作业 | 定向用例 | 原始日志 | 解压后的 CI 产物 |
| --- | --- | --- | --- | --- |
| ea49f12 | [windows-2022](https://github.com/miik-su/MoonCrawler/actions/runs/49801377410/job/153434126263) | 61/61 | [作业日志](49801377410/windows-2022.log) | [检查明细](49801377410/windows-2022/README.md) · [JSON](49801377410/windows-2022/results.json) · [CLI](49801377410/windows-2022/cli.log) |
| ea49f12 | [ubuntu-24.04](https://github.com/miik-su/MoonCrawler/actions/runs/49801377410/job/153434126698) | 56/56 | [作业日志](49801377410/ubuntu-24.04.log) | [检查明细](49801377410/ubuntu-24.04/README.md) · [JSON](49801377410/ubuntu-24.04/results.json) · [CLI](49801377410/ubuntu-24.04/cli.log) |
| ea49f12 | [macos-15](https://github.com/miik-su/MoonCrawler/actions/runs/49801377410/job/153434126748) | 62/62 | [作业日志](49801377410/macos-15.log) | [检查明细](49801377410/macos-15/README.md) · [JSON](49801377410/macos-15/results.json) · [CLI](49801377410/macos-15/cli.log) |
| b4b0a02 | [ubuntu-24.04](https://github.com/miik-su/MoonCrawler/actions/runs/49796608761/job/153417609725) | 56/56 | [作业日志](49796608761/ubuntu-24.04.log) | [检查明细](49796608761/ubuntu-24.04/README.md) · [JSON](49796608761/ubuntu-24.04/results.json) · [CLI](49796608761/ubuntu-24.04/cli.log) |
| b4b0a02 | [macos-15](https://github.com/miik-su/MoonCrawler/actions/runs/49796608761/job/153417610083) | 62/62 | [作业日志](49796608761/macos-15.log) | [检查明细](49796608761/macos-15/README.md) · [JSON](49796608761/macos-15/results.json) · [CLI](49796608761/macos-15/cli.log) |
| b4b0a02 | [windows-2022](https://github.com/miik-su/MoonCrawler/actions/runs/49796608761/job/153417610170) | 安装失败，未运行测试 | [作业日志](49796608761/windows-2022.log) | 未生成 |

## 计数和边界

各平台分别统计，重复运行不合并。作业日志包含队列与策略 6 项、集成与失败处理 9 项。产物另含 Fetcher（Windows 6 项，Unix 7 项）、解析与 Robots 15 项、维护回归 19 项。Windows 和 macOS 另有 6 项恢复模型。每份成功产物的 10 个检查步骤均返回 0，步骤数不再加到测试数中。

- 三个平台都完成 Native 严格检查、构建、格式与接口检查。回环 CLI 验证暂停后续跑、种子与 Sitemap 容量、页面入队上限、降级发现、片段跳转、带引号字符集、错误状态和租约提示。重复链接样本扫描 10001 条，处理 10000 条，去重后 1 条。
- macOS 15 使用 ARM64 运行器。Windows 和 macOS 的恢复用例模拟文件状态，未做物理断电、磁盘缓存丢失或 NTFS/APFS 崩溃回放。Ubuntu 单独验证受信回环证书匹配与主机名不匹配拒绝。Windows 未运行 Unix 专用 TLS 服务端用例。
- 各平台本地归档均含 151 个文件，解包后严格检查通过，离线示例输出 2 页。未发布 Mooncakes、未重新从注册表安装、未执行全量测试或真实网站采集。本次不复测 100K 负载或 65 MiB 数据模型。

## 原始产物校验

以下为 GitHub Actions ZIP 的 SHA-256，均已与下载文件和上传日志核对。仓库保留解压内容和独立的原始作业日志。GitHub 下载链接可能过期。

| 运行 | 平台 | 产物 | SHA-256 |
| --- | --- | --- | --- |
| 49801377410 | windows-2022 | [17001138617](https://github.com/miik-su/MoonCrawler/actions/runs/49801377410/artifacts/17001138617) | `73e8b477ea5924c4656eff353875899ae957a0620ff8744aa3e48132ef221a05` |
| 49801377410 | ubuntu-24.04 | [16999239206](https://github.com/miik-su/MoonCrawler/actions/runs/49801377410/artifacts/16999239206) | `f4e898ad7b70db8e4f297b299e332a6b090521c5e3d8ec03f03d23722e1d0136` |
| 49801377410 | macos-15 | [17000903049](https://github.com/miik-su/MoonCrawler/actions/runs/49801377410/artifacts/17000903049) | `36f931790fc7bb181d6b7bf8103a8cba223eee1b3044aaaa530da6f808c32db8` |
| 49796608761 | ubuntu-24.04 | [16998384790](https://github.com/miik-su/MoonCrawler/actions/runs/49796608761/artifacts/16998384790) | `150c70b20dcd65bb2f06a33a2e697ec18f1906e6383f011c5e467ffef6d2e475` |
| 49796608761 | macos-15 | [16998652796](https://github.com/miik-su/MoonCrawler/actions/runs/49796608761/artifacts/16998652796) | `95a88ec392bcc4384b4c0c966eb70a08f3c402074f210e2e62d0e150ca7f142f` |
