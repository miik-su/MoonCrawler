# 2026 年 11 月实质贡献索引

整理日期：2026-11-14。基线为默认分支 `main` 的 `e4f2a76`（0.2.3）。
该基线有 44 条提交，最早记录为 2026-11-08；这只是开发历史统计，
不表示每条都被赛事认定为有效工作。这里按成果归并，不以提交条数替代工程价值。

## 已完成能力、提交与验证

| 成果 | 代表性提交 | 对应验证 |
| --- | --- | --- |
| URL、配置、队列、重试、调度基础 | [1907459](https://github.com/miik-su/MoonCrawler/commit/1907459)、[0cd9f4d](https://github.com/miik-su/MoonCrawler/commit/0cd9f4d)、[12e626d](https://github.com/miik-su/MoonCrawler/commit/12e626d) | url/url、core/config、frontier/frontier、retry/retry、scheduler/scheduler 测试 |
| 默认 curl 安全传输与可运行 Engine/CLI | [f505d55](https://github.com/miik-su/MoonCrawler/commit/f505d55)、[96c81c9](https://github.com/miik-su/MoonCrawler/commit/96c81c9)、[43b078d](https://github.com/miik-su/MoonCrawler/commit/43b078d) | fetcher/network、limits；engine/engine；本地真实 HTTP CLI 冒烟 |
| 默认拒绝空范围、逐跳过滤、日志型持久化 | [1ef744a](https://github.com/miik-su/MoonCrawler/commit/1ef744a)、[5df74ec](https://github.com/miik-su/MoonCrawler/commit/5df74ec) | core/scope、engine/policy、storage/journal、identity 测试 |
| 页面身份/预算、Host 分组及协议边界 | [7137df7](https://github.com/miik-su/MoonCrawler/commit/7137df7) | [0.2.1 记录](../evidence/2026-11-10/README.md)及 contracts、资源、队列、协议组 |
| 临时 Robots 故障与 304 语义 | [6d30434](https://github.com/miik-su/MoonCrawler/commit/6d30434) | engine/review：有界重试、重启恢复、已有 Page 下拒绝无条件 304 |
| rel Token、Resolver 答案集合与真实连接固定 | [27c45a6](https://github.com/miik-su/MoonCrawler/commit/27c45a6)、[b0bbc43](https://github.com/miik-su/MoonCrawler/commit/b0bbc43) | parser/rel、security/answers、fetcher/pinning 测试 |
| 页面目录式恢复验证与按需导出 | [b737465](https://github.com/miik-su/MoonCrawler/commit/b737465) | storage/reader、catalog；[65 MiB 对照](../evidence/2026-11-13-0.2.3/storage-profile.json) |
| DNS 报文与中断恢复夹具 | [5c7c750](https://github.com/miik-su/MoonCrawler/commit/5c7c750)、[7d63ea6](https://github.com/miik-su/MoonCrawler/commit/7d63ea6) | 实际 UDP TTL=0、HTTP 重定向；11 阶段 SIGKILL/TerminateProcess 恢复 |
| 可复现的三平台验证与原始产物归档 | [777aeac](https://github.com/miik-su/MoonCrawler/commit/777aeac)、[26be7be](https://github.com/miik-su/MoonCrawler/commit/26be7be)、[e4f2a76](https://github.com/miik-su/MoonCrawler/commit/e4f2a76) | [Windows / Ubuntu / macOS 结果](../evidence/2026-11-13-0.2.3/platforms/README.md)，原始 ZIP 摘要及日志 |

实际运行过哪些测试，应以各报告的源码 SHA、命令、退出码和日志为准；
仓库里存在测试文件不代表它已在全部环境执行。

## 已有基础与后续工作

0.3.0 的维护增量包含选择器、Sitemap、条件重抓、流式文件作业和 JSON 指标。
本地合成模型和三平台定向运行使用独立证据目录。[实现与验证](../evidence/2026-11-26-0.3.0/README.md)

11 月 20 日新增精确 HTML 媒体类型校验及预检提前返回，补充软件、站点数据和协议契约，
并将每次 CI 产物与历史测量隔离。代码、各平台状态和本地结果见
[维护验证记录](../evidence/2026-11-20-maintenance/README.md)。

0.2.3 的上述能力是已有基础。此次 11 月整理新增同类项目对照、来源清单、
贡献索引、打包检查及警告修正，不把这些文档改动描述成新增抓取引擎。

仍未完成：全量测试认证、DOM 构建硬预算、
物理断电/磁盘缓存丢失实验以及更大真实任务的长期验证。
[覆盖引导与虚拟断电专项](../evidence/2026-11-26-specialized/README.md)已记录。
2026-11-28 已发布 `miik-su/mooncrawler@0.3.0`，并验证独立项目能够从注册表安装。
[发布验证](../evidence/2026-11-28-mooncakes/README.md)

报名时间、有效工作计算及既往参赛关系由维护者据实填报，并以本期官方规则为准。
这份索引是工程证据导航，不是申报书或审核通过证明。
