# Focused verification

## 2026-12-19 · Fourth review CI

[Run 50468271849, job logs, extracted artifacts and checksums](../evidence/2026-12-19-attribution/README.md)
verified 67393c9 on Ubuntu 24.04 (69/69), Windows Server 2022 (74/74) and
macOS 15 ARM64 (75/75). Counts are per platform. No full suite or physical
power interruption was performed.

## Fourth review · baseline db28510

Windows Native passed 18/18 selected cases after the restore fix. The baseline
allowed a newly folded URL to be enqueued after restoring its legacy spelling.
Regression coverage includes both query policies, repeat restores and mixed
checkpoint order. Existing tasks are never deleted by this migration.
The literal HTML tab and CR/LF fixture passed on both DOM and fallback paths
before and after the fix. Encoded %09 remains encoded.

```sh
moon test frontier/frontier_test.mbt frontier/redirect_test.mbt storage/journal_test.mbt storage/streaming_test.mbt parser/extreme_test.mbt url/url_test.mbt --target native --deny-warn
```

Strict Native check and formatting passed. These are local results only.
The [0.3.1 tag](https://github.com/miik-su/MoonCrawler/tree/0.3.1) resolves to
the archived publication revision 11c7939. The changes above postdate that tag.

## 2026-12-18 · Third review CI

[Run 50317110657, raw logs, package manifests and limits](../evidence/2026-12-18-quality/README.md)
verified 31139a0 on Ubuntu 24.04 (66/66), Windows Server 2022 (71/71) and
macOS 15 ARM64 (72/72). These are per-platform focused counts. The Windows
and macOS recovery cases simulate filesystem states. No physical power-cut
or independent audit result is inferred.

## Third quality review · baseline d17d959

Windows Native, moonc 1.0.0-rc1+3c0520448. Six failures in the 23-case
pre-fix selection covered repeated slashes, numeric DNS suffixes and leading
User-Agent whitespace. The HTML parser already stripped literal tab/CR/LF in
both DOM and fallback extraction. Expanded post-fix selection passed 28/28,
including legacy checkpoint path identity, address boundaries and journal recovery.

```sh
moon test url/url_test.mbt frontier/frontier_test.mbt security/answers_test.mbt core/config_test.mbt robots/robots_test.mbt parser/extreme_test.mbt security/security_test.mbt security/boundary_test.mbt storage/journal_test.mbt retry/date_formats_test.mbt --target native --deny-warn
moon run tools/package_check.mbtx
```

Strict Native check and formatting passed. The local archive contained 153 files
including the x license supplement. Extracted Native check, CLI version and
two offline pages passed. Numeric-suffix DNS tests use injected answers, with
no live domain registration or public DNS assertion. This is a source regression
run only. No full suite, physical power cut, external security audit, registry
publication or cross-platform rerun is claimed here.

## 2026-12-16 · Three-platform quality regression

[CI results, job logs, extracted artifacts and SHA-256 digests](../evidence/2026-12-16-quality/README.md)
cover the Windows installer digest failure on 49b14e2 and the successful run on 4f8fe8e.
Ubuntu 24.04 passed 56/56, Windows Server 2022 passed 61/61 and macOS 15 ARM64
passed 62/62 selected cases. CLI and archive checks are separate. No Mooncakes publication.

## 2026-12-16 · Windows Native quality regression

Local Windows run with moonc 1.0.0-rc1+3c0520448, implementation and tests through
[049dccf](https://github.com/miik-su/MoonCrawler/commit/049dccf) and the documentation changes in this revision.
Native check with warning denial and formatting check passed. The selected files passed 20/20.

```sh
moon test url/url_test.mbt core/config_test.mbt fetcher/fetcher_test.mbt storage/catalog_wbtest.mbt storage/journal_test.mbt parser/extreme_test.mbt engine/response_test.mbt storage/streaming_test.mbt fetcher/headers_test.mbt --target native --deny-warn
moon run tools/cli_smoke.mbtx
moon run tools/package_check.mbtx
```

| Loopback or local fixture | Observed result |
| --- | --- |
| Three links, single worker, pause after first child, limit 2 | 2 saved, 1 pending. Resume saved 3, pending 0, job strict returned nonzero with links_truncated. Subsequent run-only strict returned zero. |
| Same fixture, limit 3 | 2 saved, 2 pending. Resume saved 4, pending 0, job strict returned zero. |
| Seed, Sitemap and page capacity, tokenizer fallback | Each reopened job retained its respective reason and returned nonzero under job strict. |
| 10001 duplicate hrefs | Export and stats both recorded 10001 seen. Stats reported 10000 processed, 10000 resolved, 1 unique, 0 incomplete scans. |
| Relative redirect and quoted ASCII | Requested /chapter and saved one page. Separate failures showed HTTP 404 and unsupported_charset without the fixture body. |
| Local archive | 151 files, evidence link checked in extracted guide, Native strict check passed, CLI version matched, two offline JSONL pages. |

This run used synthetic inputs and loopback HTTP. It did not run the full suite, test live websites,
repeat other platforms, publish a package or retest the registry installation.

## Mooncakes 0.3.1

[Release and consumer verification](../evidence/2026-12-12-mooncakes/README.md)
records the registry response, independent Native installations on Windows,
Ubuntu 24.04 x86_64 and macOS 15 ARM64, raw Linux and macOS job logs and
checks for the default User-Agent, HTML extraction and Unicode links.

## Robots, HTML references and scheduling

[Targeted regression evidence](../evidence/2026-12-10-policy-scheduling/README.md)
covers versioned product groups, source-order base handling, paused redirect
attempts, deferred workers and stale staging cleanup.

## Crawl completeness and checkpoint audit

[Targeted test evidence](../evidence/2026-12-05-crawl-audit/README.md) covers the
link-only HTML fallback, protocol decisions, checkpoint errors, and empty
Host queue retirement. The Windows parser probe reports peak working set.

## Link discovery remediation

[Three-platform regression results and raw output](../evidence/2026-12-05-link-discovery/README.md)
cover HTML relative references, image budgets, recursive crawling and persisted
child tasks when a parent page exceeds its record budget.

## November acceptance on MoonBit RC1

[Three-platform results and original step output](../evidence/2026-11-29-rc1-acceptance/README.md)
record the compiler version, strict Native checks, explicit CLI and example
builds, and selected core tests.

## macOS 15 ARM64 focused rerun

The [macOS rerun and raw output](../evidence/2026-11-28-macos-focused/README.md)
record the successful native CI rerun, the tested source revision and the
limits of the persisted-file recovery model.

## Mooncakes 0.3.0

The [registry release evidence](../evidence/2026-11-28-mooncakes/README.md)
records package validation, publication, and a native parser smoke test in a
separate project installed from Mooncakes.

## Saved-job metrics and HTML text extraction

The [Windows result and original output](../evidence/2026-11-27-metrics-parser/README.md)
cover the Prometheus text snapshot and five focused HTML tests, including
text extraction from 1,500 nested HTML elements.

## Linux system DNS and export write exhaustion

The [Linux system boundary workflow](https://github.com/miik-su/MoonCrawler/actions/workflows/platform-boundary.yml)
runs two checks on disposable Ubuntu runners:

- `moon run tools/platform_boundary.mbtx -- cname` uses the native system resolver
  against a loopback DNS fixture in private network and mount namespaces. The
  crawler checks the final IPv4 address returned through each CNAME. The fixture
  opens no HTTP connection and tests one terminal A record per alias.
- `moon run tools/platform_boundary.mbtx -- export-enospc` makes the real CLI
  export to a private 64 KiB Linux tmpfs. The kernel write error must propagate
  to a nonzero exit. The check repeats the export to normal storage and verifies
  both complete records against the original synthetic job.

See the [results, raw output and validation limits](../evidence/linux-system-boundaries/README.md).

## TLS certificate hostname

On Linux, `moon run tools/tls_hostname_check.mbtx` uses the real crawler CLI
against one local OpenSSL endpoint. A temporary certificate is trusted only by
the test child. Access by its DNS name should succeed; access by the loopback
IP absent from its SAN should fail with a CLI protocol error and no saved page.
The matching request controls for certificate trust and startup errors. A separate
curl probe to the same IP using the same trust input verifies exit code 60.
[curl CA bundle behavior](https://curl.se/docs/manpage.html#CURLCABUNDLE)
[Linux result and original output](../evidence/linux-tls-hostname/README.md)

## Windows and macOS persisted-state recovery model

`moon test storage/power_loss_model_test.mbt --target native --deny-warn`
reopens synthetic FileStore jobs on the target OS after changing only fixture
files with the writer closed. It covers uncommitted staging, a lost WAL tail,
a sequence gap, a truncated record and index rollback before and after cleanup.
The test deliberately distinguishes safe replay, explicit rejection and quiet
rollback to an older valid state.

The results cover recovery from the specified file states. No dedicated test hardware
was available for physical power interruption on Windows/NTFS or macOS/APFS,
so physical recovery and device write-cache loss remain untested.
See [archived results](../evidence/windows-macos-power-loss-model/README.md).

## Coverage feedback and virtual power cut

`moon run tools/coverage_guided.mbtx` builds an instrumented native child and
runs a small offline campaign against URL, Robots, HTTP decoding, HTML and
Sitemap. Only new nonzero compiler counter slots promote mutations into the
parent corpus. It reports counts before and after mutation, successful reuse
of retained inputs, and unexpected subprocess failures. Malformed inputs
rejected by a parser are normal outcomes. Counter totals are not a percentage
of branch coverage, and ASCII mutations do not cover all encodings or DOM inputs.

`moon run tools/power_cut.mbtx` runs in an isolated Linux QEMU environment
with a fresh raw ext4 disk image for each stage. The writer signals the host over
serial. The host kills the whole VM process, then boots a new VM on the same disk
and checks task/page recovery. The guest has no network or host-mounted directories.
Compilation and tests run only on the configured targets; no full suite or
registry publication is invoked by this workflow.
[Specialized CI](https://github.com/miik-su/MoonCrawler/actions/workflows/specialized.yml)
· [Archived results and boundary](../evidence/2026-11-26-specialized/README.md)

A successful virtual test concerns the guest kernel, ext4 and the selected QEMU
block options. It does not reproduce power removal from physical disks, controller
cache loss, dishonest flush acknowledgments, Windows/macOS or other filesystems.
The fixture creates and flushes an initial job on an existing mounted directory.

## Current maintenance checks

The [0.3.0 maintenance model and focused evidence](https://github.com/miik-su/MoonCrawler/tree/main/evidence/2026-11-26-0.3.0)
cover the Sitemap and selector profile, conditional CLI round trip, streamed
compaction interruption, HTML fixtures and separate-process restore comparison.
See the [2026-11-20 historical maintenance evidence](../evidence/2026-11-20-maintenance/README.md).
The [focused workflow](https://github.com/miik-su/MoonCrawler/actions/workflows/focused.yml)
records source SHA and target platform in artifacts under `_build/readiness`.
Run `moon run tools/readiness_evidence.mbtx` from the checkout to reproduce
the compiler, formatting, API, transport, parser and archive checks. The
workflow additionally checks selected queue, policy, storage and CLI paths.
The parser group includes media types and structure budgets; the deterministic
mutation group covers URL, Robots, response headers, Sitemap and HTML.

Model commands (local processes and synthetic data):

```sh
moon run tools/storage_profile.mbtx -- restore
moon run tools/parser_profile.mbtx
moon run tools/crash_probe.mbtx
```

The saved 65 MiB storage and 100K-task models use synthetic inputs. Their
reports retain the measured source, workload, platform and limits. A current
focused pass validates selected behavior and does not remeasure their capacity.

## Current preparation checks (2026-11-14)

See [readiness results](../evidence/2026-11-14-readiness/README.md).
Reproduce with `moon run tools/readiness_evidence.mbtx`: Native warning-denial,
format/interface checks, the affected fetcher files and local package extraction
with an offline example. It never publishes or changes registry authentication.
Automatic focused CI records these checks independently on its three platforms;
historical performance evidence is retained below without relabelling its source.
The manual release workflow still supports explicitly requested broader validation.
The Unix certificate fixture uses an openssl subprocess and requires curl exit 60;
it no longer calls an upstream TLS-server API marked internal. Initial strict CI
at `bf74db0` exposed that fixture dependency. The corrected `899b218` passed on
all three platforms; [raw results and artifact hashes](../evidence/2026-11-14-readiness/platforms/README.md)
preserve the exact source revision. Windows has no TLS-server fixture claim.

## Runtime baseline: 0.2.3 (2026-11-13)

See [new evidence](../evidence/2026-11-13-0.2.3/README.md) for ten focused groups,
actual UDP DNS A records with TTL=0 and a real curl/HTTP redirect, eleven forced
process-kill stages and a 65 MiB full-restore versus catalog-export comparison.
Reproduce from the historical source recorded in that report using
`moon run tools/publish_evidence.mbtx 2026-11-13-0.2.3`.
The automatic focused workflow now targets all three operating systems. Its
platform results/artifacts are authoritative for what actually ran; no full suite
was requested or invoked. macOS memory values are sampled RSS rather than peaks.
The [completed matrix run](https://github.com/miik-su/MoonCrawler/actions/runs/43421224981)
passed on Windows 2022, Ubuntu 24.04 and macOS 15 at source `26be7be`.
[Permanent platform logs and JSON](../evidence/2026-11-13-0.2.3/platforms/README.md)
include the original artifact ZIP digests, source identity and measured results.

## Historical: 0.2.2 (2026-11-13)

See [recorded results and raw logs](../evidence/2026-11-13/README.md) and
[remediation boundaries](review-0.2.2.md). New selected fixtures cover Robots
temporary failures/restart, ASCII rel tokens, unsolicited cached 304 rejection,
streaming JSONL, injected DNS answers with actual loopback curl, 10K hosts,
forced process termination and fresh-process parser working-set profiles.
Reproduce using `moon run tools/publish_evidence.mbtx 2026-11-13`.
Full suite and three-platform workflow remain manual and were not invoked for
this run, following the requested focused-test scope.

## Historical: 2026-11-08

MoonBit `0.10.17+d971670cd`, moon `0.1.20261023`, Windows native, curl `8.21.0`.
Only selected tests ran; no unfiltered `moon test` or full dependency suite.

## 0.2 audit regressions

See [remediation evidence](audit-upgrade.md). The final selected regression run
passed 18 tests across affected scope, migration, queue, retry, engine, HTTP,
journal and deterministic mutation files. Separate capacity, identity/gap,
filesystem, cache and gzip tests also passed. The 65 MiB segmented checkpoint
round-trip passed; it is not a throughput benchmark. CLI smoke passed with the
new default-deny configuration and journal recovery.

Full suite and three-platform checks are available only through the manual release
workflow. They were not invoked. The TLS server fixture is Unix-only and remains
a CI verification gate. The bounded mutation corpus is not a coverage-guided fuzz campaign.

| Selected file | Evidence |
| --- | --- |
| url/url_test.mbt | normalization, escaped separators, relative links and rejection |
| core/config_test.mbt | bounds and injection rejection |
| frontier/frontier_test.mbt | priority, dedup, stale lease fencing and recovery |
| frontier/scale_test.mbt | 10,000 tasks, duplicates, ordering and cancellation |
| retry/retry_test.mbt | transient policy, jitter and delta/date Retry-After |
| scheduler/scheduler_test.mbt | capacity, delay, cooldown and pause |
| robots/robots_test.mbt | groups, precedence, wildcards, expiry, UTF-8 and escapes |
| security/security_test.mbt | private/special IPs, metadata, numeric forms and ports |
| fetcher/fetcher_test.mbt | interim responses, headers, bounds and charset rejection |
| fetcher/network_test.mbt | real loopback curl and no automatic redirect |
| fetcher/limits_test.mbt | actual oversized response and stalled-server timeout |
| parser/parser_test.mbt | malformed multilingual HTML, base/canonical and links |
| pipeline/pipeline_test.mbt | multilingual whitespace cleanup |
| storage/storage_test.mbt | exclusion lock, atomic round-trip, temp write and corruption |
| engine/engine_test.mbt | discovery, retry, Robots, redirect safety, stop and resume |
| engine/failure_test.mbt | injected storage failure propagates; old lease safely replays |
| tools/cli_smoke.mbtx | init/validate/crawl/resume/status/export, real local HTTP, 2 pages, no repeated request |

Select files appropriate to a change:

```sh
moon test frontier/scale_test.mbt --target native
moon test engine/engine_test.mbt engine/failure_test.mbt --target native
moon test fetcher/network_test.mbt fetcher/limits_test.mbt --target native
moon run tools/cli_smoke.mbtx
moon check --target native
moon fmt --check
moon info --target native
```

This demonstrates selected behavior, not complete RFC compliance, platform
certification or production throughput. CI runs a selected subset as requested.
