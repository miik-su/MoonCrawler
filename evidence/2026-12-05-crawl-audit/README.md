# 采集完整性与检查点审查复测

源码 [`9977d89`](https://github.com/miik-su/MoonCrawler/commit/9977d89d0335a9a752533f441616870dc004db32)。
本地使用 MoonBit RC1。10 项定向测试通过，覆盖 HTML 降级、HTTP 状态与 Robots、
Sitemap 数字字符引用和 503 重试、提交前后模拟写入错误，以及 10000 个 Host 依次完成后释放空队列。

回环 CLI 在 5000 个图片标签后仍抓取并导出了全部 100 个网页目标。
受限的父页面有明确标记，`--fail-on-incomplete` 返回非零退出码。
[CLI 原始输出](cli-windows.log)

Windows 独立解析进程的 5000 与 10000 个图片标签样本均保留了后置链接，
峰值工作集分别为 9969664 与 10301440 字节。测量包含运行时和输入，
只反映合成工作负载。[峰值测量记录](parser-profile-windows.json)

[`Focused native verification`](https://github.com/miik-su/MoonCrawler/actions/runs/47531607052)

该轮 GitHub 作业中，Windows 和 Ubuntu 通过，macOS 作业在测试前取消。
后续修复的结果另见[策略与调度回归](../2026-12-10-policy-scheduling/README.md)。

本轮未运行全量测试。默认系统 DNS 仍返回选定 IPv4，路径前缀过滤的结果不能代替
服务器解码和访问授权。Sitemap 在所需文档的重试耗尽后仍整批失败。Tokenizer
和 DOM 的进程内存硬上限尚未建立。模糊提交测试使用模拟存储，实机断电仍未实测。
本轮未发布新的 Mooncakes 版本。
