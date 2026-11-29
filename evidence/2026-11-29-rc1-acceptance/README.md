# MoonBit RC1 验收验证

2026-11-29，GitHub Actions 在 Windows 2022、Ubuntu 24.04 和 macOS 15 ARM64
验证了同一源码提交
[`ad2e514`](https://github.com/miik-su/MoonCrawler/commit/ad2e51471e848452a59870f59b3faba4edd59275)。
三个作业均确认安装 `moonc v1.0.0-rc1+3c0520448`。
[完整定向运行](https://github.com/miik-su/MoonCrawler/actions/runs/46267587862)

| 平台 | Native 严格检查与显式构建 | 队列与策略 | 集成与失败处理 | 定向回归、CLI 和包校验 | 日志 |
| --- | --- | --- | --- | --- | --- |
| Windows 2022 | 通过 | 6/6 | 6/6 | 通过 | [原始步骤](windows-2022.log) · [作业](https://github.com/miik-su/MoonCrawler/actions/runs/46267587862/job/141360956838) |
| Ubuntu 24.04 | 通过 | 6/6 | 6/6 | 通过 | [原始步骤](ubuntu-24.04.log) · [作业](https://github.com/miik-su/MoonCrawler/actions/runs/46267587862/job/141360956869) |
| macOS 15 ARM64 | 通过 | 6/6 | 6/6 | 通过 | [原始步骤](macos-15.log) · [作业](https://github.com/miik-su/MoonCrawler/actions/runs/46267587862/job/141360956662) |

检查使用 `moon check --target native --deny-warn`。构建使用
`moon build cmd/mooncrawler examples/offline --target native --deny-warn`。
三个作业还通过了格式与生成接口差异检查。定向回归和本地包详情见运行制品。
步骤日志保留 GitHub 原始时间戳，移除了终端颜色及行尾空格。

Windows 本地另跑了配置范围、HTML 选择器、流式存储、目录读取和 Sitemap
的 8 项定向测试，以及回环 CLI 冒烟，均通过。GitHub 上随源码变更触发的
两个 Linux 专项工作流也成功完成。
[覆盖引导与虚拟断电](https://github.com/miik-su/MoonCrawler/actions/runs/46267587858) ·
[系统 DNS 与写满导出](https://github.com/miik-su/MoonCrawler/actions/runs/46267587967)

本轮验证仓库源码在 RC1 下的检查、构建和核心功能。未运行全量测试，
未重新发布 Mooncakes。注册表上的 0.3.0 仍对应
[11 月 28 日的发布与独立安装记录](../2026-11-28-mooncakes/README.md)。
