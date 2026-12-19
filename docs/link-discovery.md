# 网页链接发现

静态 HTML 的 `href` 默认使用响应的最终 URL。首个活动的 `<base href>`
只影响其后的引用。DOM 路径和 Tokenizer 路径均忽略模板与 `noscript` 中的引用。
支持父目录、根路径、单独查询、协议相对引用和片段。路径及查询中的空格和
Unicode 按 UTF-8 百分号编码。规范化保留 `%2F` 等已转义的分隔符，移除片段。
HTML 引用中的 ASCII 制表符和换行会被去除。新解析的路径会把连续斜杠折叠为一个，保留末尾目录斜杠、查询参数次序、查询中的斜杠和 `%2F`。这会合并某些服务器区分的路径。旧检查点按原始路径校验。恢复后，已有的 `/a//b` 会阻止新发现的 `/a/b` 重复入队，查询参数仍遵循 `include_query`。若检查点已同时保存两种路径，则保留两条任务及其原始状态。
仅接受 HTTP(S)，国际化主机名需使用 Punycode。反斜杠、控制字符和非法百分号转义
会被拒绝。种子和网络重定向仍按严格 URL 契约处理。

Engine 在应用 Processor 后先发现合格子链接，再保存页面。入队仍执行授权范围、
网络安全、深度、去重和任务总容量检查。Robots 对子任务仍生效。遇到页面存储预算
限制时，先尝试省去可选图片引用。若页面仍无法保存，作业会记录该任务的容量错误，
并在同一提交中持久化已入队的子任务。保存失败的页面不会出现在 JSONL。

| 配置 | 默认值 | 达到限制后的行为 |
| --- | ---: | --- |
| `max_links_per_page` | 10000 | 保留前 N 个去重链接，报告链接截断 |
| `max_image_previews` | 100 | 保留前 N 个图片 URL 引用；设置为 0 可省去图片引用 |
| `max_page_record_bytes` | 4194304 | 限制保存的单页 JSON 字节数 |

图片引用输出不发起图片下载。总任务数、深度、响应与 DOM 输入上限仍适用。
默认 HTML 解析器超过 DOM 结构预算时，在同一输入上限内改用 HTML Tokenizer，
继续发现链接，并以 `crawl.discovery.content_extraction_limited` 标记该页面。
降级结果省略正文、标题、图片引用和选择器提取字段，保留活动链接。单个选择器字段超限时
只省略该字段，并记录内容提取受限。标题与描述按各自的保存上限截断。
HTML Robots Meta 的 `nofollow` 和 `none` 按完整词匹配，多条声明任一限制即阻止发现。
`X-Robots-Tag` 尚未实现。
已有配置和检查点缺少这些字段时加载默认值；使用完整 `Config` 结构字面量的
MoonBit 调用方需补上新字段，或基于 `Config::default()` 构造。

`stats JOBDIR --discovery` 在作业停止后扫描最新保存的页面并汇总诊断。
每页的 `links_seen` 是扫描到的候选 href 数，`links_processed` 是实际尝试解析的数量。
降级扫描遇到 10001 条相同的有效引用时，能看到 10001 条，只解析前 10000 条。
`scan_incomplete` 汇总扫描未到达输入末尾的页面数，扫描到末尾仍可能超过解析预算。
`links_resolved` 可包含重复引用，
`links_unique` 是解析后去重的候选，`links_enqueued` 是实际入队数。
解析无效、授权范围、安全拒绝、重复、深度和任务容量可分别查看；
`links_truncated` 和 `images_truncated` 是发生截断的保存页面数。
旧页面及未能保存的页面不计入这份汇总；失败任务可通过 `status` 查看。
设置 `MOONCRAWLER_JSON_METRICS=1` 可在抓取结束时查看本次进程的入队结果，
其中包含在保存失败页面上已处理的候选。

任务失败、仍有未完成工作、本次运行达到链接或任务容量，或使用了仅发现链接的降级模式时，
CLI 会显示 `completed_with_limits`。在抓取或恢复命令中加 `--fail-on-incomplete`
可让这些已知缺口返回非零退出码。作业状态仍先提交到持久化存储。

## 跨续跑检查（源码版，尚未发布到 Mooncakes 0.3.1）

抓取或恢复时使用 `--fail-on-incomplete-job`，例如
`moon run cmd/mooncrawler --target native -- resume JOBDIR --fail-on-incomplete-job`。
两个严格开关均可放在子命令前、子命令后、位置参数之间或末尾。重复指定同一开关不改变结果，同时指定时按作业级检查。子命令后的 `--` 结束选项解析，后续参数按原样传入，例如 `resume -- --fail-on-incomplete` 会把最后一项当作目录名。
该作业级开关包含运行级检查。即使队列已清空，只要历史存在以下任一标记，仍返回非零。
用 `stats JOBDIR --discovery` 查看顶层 `job_omissions`，它记录发生过的原因，逐页统计在 `discovery` 中。

- `seed_capacity_limited`、`sitemap_capacity_limited`、`page_capacity_limited` 分别表示种子、Sitemap 或页面发现入队时达到任务容量。
- `links_truncated` 表示链接截断，`content_extraction_limited` 表示内容提取受限。
- `history_unknown` 表示旧检查点或日志缺少历史，无法证明全程完整。旧页面缺少的新统计字段不补算。

CLI 无需预先开启严格模式。标记随任务批次写入日志并在压缩时保留。
暂停本身不会永久标记漏采。已丢弃的候选不会因续跑自动补回，需调整预算后使用新作业目录。
成功仅表示未发现以上缺口及未完成、失败或取消的任务。授权范围、深度、Robots 和图片预览限制仍适用。

用 `moon run tools/cli_smoke.mbtx` 运行回环递归回归。用例覆盖 Unicode
路径、空格、查询和图片引用限制，并核对导出、作业重开和任务边界。
[三平台回归结果和原始日志](https://github.com/miik-su/MoonCrawler/blob/79d0f948e16f6e4a4a106b14a169801b31a5d3ff/evidence/2026-12-05-link-discovery/README.md)（历史版本，未覆盖新开关）
