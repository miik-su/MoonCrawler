# Robots、HTML 引用和调度回归

2026-12-10，本地使用 MoonBit 1.0.0 RC1 验证源码
[`a8718de`](https://github.com/miik-su/MoonCrawler/commit/a8718dee079380c193fd4688e8395e489de5ecd2)。
Native 严格检查通过，30 项定向测试全部通过。

| 场景 | 本地结果 |
| --- | --- |
| 带版本的 Robots 产品组 | 匹配调用方产品名，同名裸组和带版本组共同生效 |
| HTML Base 与惰性内容 | 两条解析路径忽略 template 和 noscript 内的引用，base 仅影响后续链接 |
| 选择器和字段上限 | 降级时保留活动链接，约束标题和描述，超限选择器字段不阻断其他提取 |
| 暂停和调度 | 重定向续租暂停后保留尝试次数，冷却中的目标不占用页面 worker |
| 存储 | 成功写入检查点后清理崩溃残留暂存文件，原有恢复模型通过 |

[Windows 回环 CLI 原始输出](cli-windows.log)同时覆盖 Unicode 相对链接、5000 张图片的降级、
采集受限退出码、父页超限后的子任务持久化。

GitHub 的[首轮定向 CI](https://github.com/miik-su/MoonCrawler/actions/runs/48575431324)
在 Ubuntu 与 macOS 通过，Windows 在校验官方安装脚本摘要时停止。核对更新后，
[`18e965f`](https://github.com/miik-su/MoonCrawler/commit/18e965fd75e8a720ad0cf3153c158f2805624ec7)
只调整了 Windows 脚本摘要，编译器仍固定在同一 RC1。
[复跑](https://github.com/miik-su/MoonCrawler/actions/runs/48575817135)
的 Windows、Ubuntu 和 macOS 定向作业全部通过。
[虚拟断电与覆盖反馈专项](https://github.com/miik-su/MoonCrawler/actions/runs/48575431350)也通过。

路径中的连续斜杠与查询参数次序仍保留，以免合并服务端可区分的资源。
数字结尾的主机名仍按网络安全规则保守处理。没有执行全量测试或重新发布 Mooncakes。

## 截图复核补测

[`f3136c3`](https://github.com/miik-su/MoonCrawler/commit/f3136c30048fa9706d7d54c8a51a3df3afdac352)
补齐了两个边界：Robots 下载本身遇到延迟重定向时也让出 worker；短作业取得独占锁重开时即清理
遗留的普通暂存文件，无需等待压缩。测试同时确认普通文件和目录未被清理，以及
`max_attempts=1` 时跨多次暂停和恢复保持原尝试次数。Windows 本地 RC1 严格检查
及 20 项相关定向测试均通过。[补测 CI](https://github.com/miik-su/MoonCrawler/actions/runs/48577289125)

GitHub 的 Windows、Ubuntu 定向作业以及 Linux 虚拟断电与覆盖反馈专项均通过。
[Linux 专项](https://github.com/miik-su/MoonCrawler/actions/runs/48577288973)

### macOS 15 ARM64 定向复跑

2026-12-10，测试提交仍为 `f3136c3`，使用 MoonBit 1.0.0 RC1。首次作业在分配运行器前取消，
没有执行测试步骤，GitHub 日志接口返回 404。单独重跑的 macOS 作业于北京时间
23:33:56 开始，23:35:32 完成并通过。
[首次作业元数据](macos-attempt-1-job.json) ·
[复跑作业](https://github.com/miik-su/MoonCrawler/actions/runs/48577289125/job/149273854278)

| 定向检查 | 结果 |
| --- | --- |
| Native 严格检查、CLI 与离线示例构建、格式及公开接口核对 | 通过 |
| 队列与策略 | 6/6 |
| 集成与故障处理，含 Robots 重定向让出 worker | 9/9 |
| Fetcher、解析及维护回归 | 分别为 4/4、14/14、14/14 |
| 文件状态恢复模型，含遗留暂存文件清理 | 6/6 |
| CLI 回环冒烟与本地打包检查 | 通过 |

[GitHub 作业原始日志](macos-15-workflow.log)保留 CI 输出、时间戳及 ANSI 标记。
日志 SHA-256 为 `2aafd5a596a602cd0164f6b7e026f327706af295acbf2813b55e0ca048c4e0ff`。
[结构化结果](macos-15-results.json)和[恢复模型原始日志](macos-15-power-loss-model.log)
取自 [GitHub 制品](https://github.com/miik-su/MoonCrawler/actions/runs/48577289125/artifacts/16421313215)，
已核对 ZIP 的 SHA-256。

恢复测试使用合成的持久化文件状态。其中两种预期边界仍存在：最后一条 WAL 丢失且没有后续序列见证时，
旧快照可以正常打开。索引回退到初始状态且旧 WAL 已清理时，已提交数据可能不可见。
本次未切断物理设备或虚拟机的电源，未测 APFS 崩溃回放、磁盘写缓存丢失和恢复成功率。
未运行全量测试，未发布 Mooncakes，也未从 Mooncakes 安装。
[六个场景和设备验证边界](../windows-macos-power-loss-model/README.md)
