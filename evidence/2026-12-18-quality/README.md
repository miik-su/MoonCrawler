# MoonCrawler 第三轮质量复验 · 2026-12-18

[GitHub Actions 50317110657](https://github.com/miik-su/MoonCrawler/actions/runs/50317110657) 在 [c164ae6](https://github.com/miik-su/MoonCrawler/commit/c164ae6f07150d9de7d55b38cc96f2f09ecd19e7) 上完成，三个作业均成功。编译器为 moonc 1.0.0-rc1+3c0520448。macOS 15 使用 ARM64 运行器。

| 平台 | 定向测试 | 归档 |
| --- | --- | --- |
| [ubuntu-24.04](https://github.com/miik-su/MoonCrawler/actions/runs/50317110657/job/155209959537) | 66/66 | [作业原始日志](ubuntu-24.04.log) · [分项记录](ubuntu-24.04/README.md) · [命令与退出码](ubuntu-24.04/results.json) · [归档清单](ubuntu-24.04/package.json) |
| [windows-2022](https://github.com/miik-su/MoonCrawler/actions/runs/50317110657/job/155209960021) | 71/71 | [作业原始日志](windows-2022.log) · [分项记录](windows-2022/README.md) · [命令与退出码](windows-2022/results.json) · [归档清单](windows-2022/package.json) |
| [macos-15](https://github.com/miik-su/MoonCrawler/actions/runs/50317110657/job/155209960059) | 72/72 | [作业原始日志](macos-15.log) · [分项记录](macos-15/README.md) · [命令与退出码](macos-15/results.json) · [归档清单](macos-15/package.json) |

每个平台的总数由作业日志中的 6 项队列与策略、9 项集成与失败处理，加上产物中的 Fetcher（Windows 6 项，其他平台 7 项）、解析及相关回归 24 项、维护回归 20 项，以及 Windows 和 macOS 各 6 项恢复模型组成。跨平台包含重复用例。每份 results.json 中 10 个检查步骤退出码均为 0，步骤数未重复计入用例。

- 三个平台都验证了路径折叠、旧任务身份、HTML 空白字符、数字后缀主机的模拟 DNS 结果、User-Agent 配置和 Robots 匹配。回环 CLI、严格编译、格式、接口和解包检查通过。每个本地归档有 153 个文件，包含 x 的补充 LICENSE 和 NOTICE.md。离线示例均生成两页。
- [Ubuntu TLS 检查](ubuntu-24.04/tls-hostname.log) 验证受信 localhost 和主机名不匹配拒绝。Windows 未运行 Unix 专用 TLS 服务端测试。
- [Windows](windows-2022/power-loss-model.log) 和 [macOS](macos-15/power-loss-model.log) 测试模拟可见文件状态。模型验证了中间日志缺失、损坏及回滚的处理，也复现了末条日志消失无法检测和清理后旧索引可能隐藏数据的限制。通过这些测试不能证明物理断电后零丢失。
- 未执行全量测试、物理断电、外部安全审计、Mooncakes 发布或重新安装。此前 [Linux/ext4 虚拟断电验证](../2026-11-26-specialized/README.md) 使用其他提交，本次没有重跑。

## 下载核验

下载的原始 ZIP 已逐一核对 GitHub 产物摘要和上传日志，以下为 ZIP 的 SHA-256。仓库保存解压文件及三个作业原始日志，GitHub 的产物链接可能过期。

| 平台 | 产物 | SHA-256 |
| --- | --- | --- |
| ubuntu-24.04 | [17234454939](https://github.com/miik-su/MoonCrawler/actions/runs/50317110657/artifacts/17234454939) | `0bb80ff9b6a1e58aee2e3d93a1eb844317f6ad95fd4917adbfecf10734651186` |
| windows-2022 | [17235986283](https://github.com/miik-su/MoonCrawler/actions/runs/50317110657/artifacts/17235986283) | `c9580d1ed4e9d9d4c7f7f68c91bd1f3a1d966d4e0ad19639f65f942025e36ff1` |
| macos-15 | [17235463258](https://github.com/miik-su/MoonCrawler/actions/runs/50317110657/artifacts/17235463258) | `8d7fcc5dd9781de6eacb52ec619107f2fd1c7d04c58408d6d06cbbd5b21c9237` |

## 仍需外部证据的项目

**物理断电尚未验证。** 当前没有专用测试设备。后续仅在隔离、可丢弃的试验设备上使用合成任务。记录被测提交、操作系统、文件系统、存储控制器、缓存及断电保护设置。在独立设备上记录已确认提交序列和实际掉电时间，分别覆盖日志写入、日志发布、索引替换和旧分片清理。重启后先保留磁盘镜像及文件哈希，再对照任务、页面、日志序列和漏采标记。逐阶段公布总次数、回滚、丢失、损坏拒绝和恢复结果，无法确认掉电时点的样本单列。

**外部安全审计尚未完成。** 需要独立审计方出具带日期、审计范围、被测提交、方法、排除项、发现分级和修复复核结论的报告。建议覆盖授权边界、重定向、DNS 与实际连接、响应预算、检查点读取和依赖来源。敏感细节走[私密报告渠道](../../SECURITY.md)，公开摘要须经授权。现有代码审查与自动化回归只证明已测试的行为。
