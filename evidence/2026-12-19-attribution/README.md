# 2026-12-19 · MoonCrawler 第四轮定向复验

[GitHub Actions 50468271849](https://github.com/miik-su/MoonCrawler/actions/runs/50468271849) 对 [67393c9](https://github.com/miik-su/MoonCrawler/commit/67393c9ed696e369958c6fc9dd31b083e4b771a8) 执行三平台 Native 检查。三份 results.json 均记录同一提交、干净工作区和 10 个成功步骤。

| 平台 | 定向用例 | 证据 |
| --- | --- | --- |
| [macos-15](https://github.com/miik-su/MoonCrawler/actions/runs/50468271849/job/155723230000) | 75/75 | [作业原始日志](macos-15.log) · [分项记录](macos-15/README.md) · [命令与退出码](macos-15/results.json) · [归档清单](macos-15/package.json) |
| [windows-2022](https://github.com/miik-su/MoonCrawler/actions/runs/50468271849/job/155723230187) | 74/74 | [作业原始日志](windows-2022.log) · [分项记录](windows-2022/README.md) · [命令与退出码](windows-2022/results.json) · [归档清单](windows-2022/package.json) |
| [ubuntu-24.04](https://github.com/miik-su/MoonCrawler/actions/runs/50468271849/job/155723230205) | 69/69 | [作业原始日志](ubuntu-24.04.log) · [分项记录](ubuntu-24.04/README.md) · [命令与退出码](ubuntu-24.04/results.json) · [归档清单](ubuntu-24.04/package.json) |

每个平台的作业日志包含队列与策略 6 项、集成与失败处理 9 项。产物另含 Fetcher（Windows 6 项，其他平台 7 项）、解析及相关回归 27 项、维护回归 20 项，以及 Windows 和 macOS 各 6 项文件状态恢复模型。不同平台有重复用例，检查步骤、CLI 与打包不另计入测试数。

- 验证旧路径恢复去重、混合检查点保留、查询参数策略及 HTML 链接中的制表符和换行。三个平台均通过回环 CLI、格式、严格检查、构建和接口一致性检查。各自的本地归档有 153 个文件，解包后离线示例输出两页。
- macOS 15 使用 ARM64。Windows 未运行 Unix 专用 TLS 服务端测试。[Ubuntu TLS 检查](ubuntu-24.04/tls-hostname.log) 验证受信 localhost 和主机名不匹配拒绝。
- 恢复模型模拟文件状态，无法证明实际掉电时零丢失。未运行全量测试、物理断电、外部安全审计、注册表重装或 Mooncakes 发布。

## 原始产物

ZIP 的 SHA-256 已与上传日志和 GitHub 产物记录核对。保留解压后的文件和完整作业日志，GitHub 产物链接可能过期。

| 平台 | 产物 | ZIP SHA-256 |
| --- | --- | --- |
| macos-15 | [17302046291](https://github.com/miik-su/MoonCrawler/actions/runs/50468271849/artifacts/17302046291) | `d120b58cca45036b50e395dc27ea869eb44fe61293d3c5ca061cdc504b7b1a00` |
| windows-2022 | [17300999672](https://github.com/miik-su/MoonCrawler/actions/runs/50468271849/artifacts/17300999672) | `575e682a0e581f58b39be5eb36ca375ff90a4864f21cf9ea17b45eea44c02d7d` |
| ubuntu-24.04 | [17301658269](https://github.com/miik-su/MoonCrawler/actions/runs/50468271849/artifacts/17301658269) | `eb61c879955953ef3f2d3ffba254bff131676145ce1c0639d243cbe3146cfa20` |
