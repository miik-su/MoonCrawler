# Supported scope and remaining work

This describes the unreleased 0.3.2 candidate, not the published 0.3.1 archive.
Candidate release gates and the upstream Unix installer blocker are recorded in
[release verification](release-candidate.md).
P0/P1 modules have executable implementations; broader acceptance, portability
and performance verification remain release gates.

| Area | Implemented profile / limit |
| --- | --- |
| Runtime | Native; 0.3.0 focused verification passed on Windows 2022, Ubuntu 24.04 and macOS 15 at the recorded source revision |
| URL | Strict ASCII HTTP(S) input, punycode IDNs and IPv4/DNS; HTML references encode spaces and Unicode path/query bytes before URL validation |
| Normalization | host/scheme case, default ports, fragments, dot segments, unreserved escapes; folds repeated path slashes for new URLs, preserves query order and reserved escapes. Existing checkpoint identities retain their original paths and reserve the folded key against new discoveries |
| Network | public IPv4, ports 80/443; private, metadata, loopback, special-use and ambiguous numeric forms blocked. Numeric suffixes on DNS names are allowed subject to the same host and resolved IP checks. Entirely numeric or hex address forms require canonical IPv4. |
| Development | explicit `allow_loopback` permits loopback and nonstandard localhost/127.0.0.1 ports; private LAN stays blocked |
| HTTP | CurlFetcher offers GET and HEAD. GET limits downloaded and decoded bodies; HEAD uses the header budget and accepts a Content-Length larger than the GET body budget. Engine and CLI crawls use GET, safe optional headers, TLS verification and explicit redirects. Ordinary HTML uses 200, 204 is empty success, 206 is rejected. Conditional recrawl accepts 304 only after sending validators for the exact cached URL. |
| Encoding | UTF-8/ASCII; declared GBK or unsupported charset fails explicitly; no lossy decoding |
| Robots | product-token groups, including versioned declarations, blank User-agent values ignored without splitting groups, merged groups, Allow/Disallow, wildcard/end anchor, UTF-8 octets, Sitemap declarations, origin TTL cache |
| Sitemap | opt-in URL set and index; unprefixed XML with standard namespace, predefined entities and numeric character references; same-origin URLs, directory-scoped pages and bounded transient retry. Discovery fails as a unit if a required document cannot be retrieved. |
| Robots failures | 4xx except 429 allow; network/429/5xx fail closed with bounded task retries; cooldown >=5 minutes and honors Retry-After up to 24h; valid rule denies are terminal |
| Robots extensions | Crawl-delay ignored; configure host delay. Percent-encoded wildcard matching is conservative |
| HTML | Exact `text/html` or `application/xhtml+xml` (case-insensitive, parameters excluded); default parser falls back to bounded link-only tokenization when the DOM budget is exceeded. Optional selectors require a DOM. |
| Resource bounds | body default 2 MiB; parser 512K UTF-16 units, 4096 '<' preflight, 100K nodes after construction; Engine defaults to 10K links, 100 image references and 4 MiB JSON per page; retained page/metadata serialized defaults 128/16 MiB |
| Frontier | default 1000 discovered tasks total, including terminal states; rejects excess discovery as backpressure |
| Scheduler | worker and host slots, request-start spacing including Robots/redirects; deferred page and Robots redirect requests release their worker. Page redirect continuations preserve attempt counts. Robots redirect progress is in memory. |
| Storage | locked trusted directory; incremental batches and segmented checkpoints. Stale staging files are removed on open under the exclusive lock and after compaction; 16 MiB per record; aggregate above 64 MiB tested. |
| Export | CLI scans bounded records into a latest-page catalog, then writes one record at a time under a job lock; failed output may be partial |
| Streaming jobs | CLI uses `Engine::new_streaming`; checkpoint validation, restore and compaction retain records/bounded shard batches rather than every page. Older monolithic jobs migrate through the existing bounded load |
| Resume | successes retained, interrupted workers retry; a checkpoint error requires a new Engine loaded from storage. Host cooldown and Robots cache restart from configuration. |
| Cookie/proxy | disabled by default; custom adapters can implement explicit sessions with equivalent safety |
| Monitoring | persisted states, attempts, errors and save time; Prometheus text snapshots via `stats --prometheus`; in-process request and page budget metrics via API and optional CLI JSON. Crawl and resume support `--fail-on-incomplete` per run and `--fail-on-incomplete-job` across restarts (source only). |

The upstream HTML parser has no preallocation/node budget or cancellation hook.
Input is bounded. Body, title and selector text extraction use iterative traversal.
A short coverage-guided campaign covers selected HTML input
mutations. It does not establish an upstream DOM memory bound or complete coverage.
Task metadata remains in memory during execution and recovery; the default
library constructor also retains pages. The 100K task ceiling is a bound,
not a measured throughput or memory guarantee. See [audit status](https://github.com/miik-su/MoonCrawler/blob/main/docs/audit-upgrade.md).
The 10K distinct-host model confirms O(nonempty hosts) candidate scanning per claim;
it does not establish 100K real-page throughput. Resolver adapters can return complete
address sets; SystemResolver still exposes only the native selected IPv4 address.
The [Linux boundary evidence](https://github.com/miik-su/MoonCrawler/tree/main/evidence/linux-system-boundaries)
covers one terminal IPv4 per CNAME through the system resolver and a real tmpfs
write-space error through the JSONL CLI. The failed export can leave a partial file.

## Deferred release gates

- Complete platform/TLS certification, system-resolver/public-DNS cache coverage.
- GBK decoder, optional cookie sessions and proxy adapters.
- Live metric export, structured logging adapters, broader parser fuzzing and real-page throughput.
- Physical power interruption and other filesystem/platform crash fixtures.
  [Linux/ext4 virtual power-cut evidence](https://github.com/miik-su/MoonCrawler/tree/main/evidence/2026-11-26-specialized)
  covers five specific write/publication stages.
- Signed release artifacts.

See [0.2.3 evidence](https://github.com/miik-su/MoonCrawler/blob/main/evidence/2026-11-13-0.2.3/README.md) for selected tests,
eleven forced-termination stages, UDP DNS fixtures and per-process memory comparisons.

Future scope includes PDF, external browser execution and distributed workers.
The current profile excludes JS execution, CSS combinators and XPath, full
XML schema validation, shared HTTP caching, CSV, and binary release attestation.
