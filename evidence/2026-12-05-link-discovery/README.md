# 网页链接发现整改验证

被测源码为 [`144ec44`](https://github.com/miik-su/MoonCrawler/commit/144ec44176a770b92c3f11c885af358772556795)，
晚于 11 月 30 日验收快照。以下为整改后的工程复测结果，赛事复审结论尚未确认。

| 场景 | 实测结果 |
| --- | --- |
| 合法相对链接 | 回环站点使用 `<base>`、父目录、根路径、查询、片段、中文、空格和已转义的分隔符。10 个直接目标及 1 个递归子页面均出现在 JSONL 中。 |
| 图片引用限额 | 输入 1000 个图片引用，限额分别为 0、1、10、100、1000。五次均保存入口与 11 个子页面，保留的图片引用数量匹配各自限额，回环服务没有收到图片请求。 |
| 链接和任务限额 | 链接限额为 2 时报告 1 个页面发生截断。给定测试站点，任务容量达到限制时报告 9 个候选，深度为 0 时报告 10 个候选。 |
| 页面记录预算 | 预算 1200 字节时，图片引用过大的父页面省去图片后与子页面一同保存。正文过大的父页面记录容量错误，合格子页面仍可导出，重开作业后不会再次请求该子页面。 |

Windows 本地的 RC1 定向测试运行了 URL、配置迁移、HTML 解析、Engine 和流式存储共 10 项，均通过。
GitHub 上的 Windows 2022 和 Ubuntu 24.04 首轮通过。macOS 首轮作业取消，
12 月 5 日仅重跑未成功的 macOS 作业，最终 macOS 15 ARM64 通过。
三平台均验证 Native 检查、构建、定向测试和回环 CLI。
[GitHub Actions 复跑](https://github.com/miik-su/MoonCrawler/actions/runs/47343650730/attempts/2)

| 平台 | 原始 CLI 输出 | 工作流测试步骤与制品 |
| --- | --- | --- |
| Windows 2022 | [CLI 日志](windows-2022-cli.log) | [步骤日志](windows-2022-workflow.log) · [制品](https://github.com/miik-su/MoonCrawler/actions/runs/47343650730/artifacts/15847008189) |
| Ubuntu 24.04 | [CLI 日志](ubuntu-24.04-cli.log) | [步骤日志](ubuntu-24.04-workflow.log) · [制品](https://github.com/miik-su/MoonCrawler/actions/runs/47343650730/artifacts/15846522049) |
| macOS 15 ARM64 | [CLI 日志](macos-15-cli.log) | [步骤日志](macos-15-workflow.log) · [制品](https://github.com/miik-su/MoonCrawler/actions/runs/47343650730/artifacts/15921592747) |

CLI 输出取自核验过 SHA-256 的 CI 制品。步骤日志保留原始时间戳，移除了 ANSI 颜色码和行尾空白。
本次只跑定向测试，站点与输入均为合成夹具，未覆盖浏览器动态链接、公共站点负载或实机掉电。
Mooncakes 上的 0.3.0 未重新发布。

## 补测：1000 个图片引用和 100 个直接链接

Windows 本地用同一 RC1 编译器运行扩展后的 `moon run tools/cli_smoke.mbtx`，
命令退出码为 0。入口页先放置 1000 个图片引用，再放置 100 个相对链接。
回环服务实际收到了全部 100 个页面请求，JSONL 包含入口和 100 个目标，
统计报告保留了 1000 个图片引用，服务未收到图片请求。
[补测原始输出](wide-matrix-windows-local.log)

扩展后的用例也在 Windows 2022、Ubuntu 24.04、macOS 15 ARM64 的 RC1
定向 CI 中全部通过。被测提交为 [`98f8367`](https://github.com/miik-su/MoonCrawler/commit/98f8367291d611979ecc246784fab90fd7c66f87)。
[补测 CI](https://github.com/miik-su/MoonCrawler/actions/runs/47494013326)

| 平台 | 原始 CLI 输出 | CI 制品 |
| --- | --- | --- |
+| windows-2022 | [CLI 日志](wide-matrix-windows-2022-ci.log) | [制品](https://github.com/miik-su/MoonCrawler/actions/runs/47494013326/artifacts/15921768468) |
| ubuntu-24.04 | [CLI 日志](wide-matrix-ubuntu-24.04-ci.log) | [制品](https://github.com/miik-su/MoonCrawler/actions/runs/47494013326/artifacts/15921663584) |
| macos-15 | [CLI 日志](wide-matrix-macos-15-ci.log) | [制品](https://github.com/miik-su/MoonCrawler/actions/runs/47494013326/artifacts/15921523990) |
