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
