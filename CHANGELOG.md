# Changelog

## 0.3.2 (unreleased candidate)

- Reject publicly constructed or deserialized URLs that disagree with their validated serialized identity before DNS/HTTP, preserving legacy stored path identities.
- Restore packaged documentation links, check the extracted source archive with an independent public API consumer, and require the canonical URL regression in native CI.
- Keep the installer digest gate fail-closed; the current Unix digest mismatch still blocks remote verification until the upstream toolchain can be authenticated.

- Reserve folded URL keys when restoring legacy tasks. Previously persisted variants keep their original identities and states. New discoveries cannot enqueue a second task for the folded path.

- Fold repeated path slashes on new URLs. Hosts with a numeric DNS suffix still undergo scope and DNS checks. Reject leading whitespace in configured crawler identities and trim it for direct Robots lookups.
- Include a supplemental Apache-2.0 text and provenance for moonbitlang/x 0.5.7.

- Ignore empty Robots User-agent directives without ending the current group. Accept strict crawl flags before the subcommand or among its arguments, with `--` for literal positional arguments.

- Persist discovery limits in streaming checkpoints and journal events. Add `--fail-on-incomplete-job` and expose historical reasons in discovery stats.
- Distinguish scanned, processed and unique links. Preserve counts above the tokenizer resolution budget.
- Resolve relative redirects containing fragment colons and parse quoted charset parameters. Report HTTP status and unsupported charset errors without response bodies. Omit queries from CLI error URLs.
- Explain the strict lease/timeout constraint and link packaged documentation to archived evidence.

## 0.3.1

### Crawl policy and scheduling fixes

- Allow HEAD metadata for representations larger than the GET download budget while retaining response header limits.
- Match versioned Robots product groups and apply HTML base URLs in source order, excluding inert markup.
- Park deferred page and Robots redirect requests without tying up workers or reducing an existing page redirect attempt.
- Keep selector link discovery when extraction is limited, and cap oversized title and description fields.
- Remove abandoned staging files on exclusive job reopen and after checkpoint compaction.

### Completeness and recovery fixes

- Keep bounded link discovery available when the default HTML parser reaches its DOM budget.
- Reject partial and other unsupported HTTP success representations and match Robots meta directives by token.
- Decode numeric Sitemap references and retry temporary Sitemap retrieval failures within the existing deadline.
- Require a fresh checkpoint load after ambiguous storage failure and remove drained Host queues.
- Report `completed_with_limits` and support `--fail-on-incomplete` on crawl and resume commands.

### Link discovery remediation

- Resolve static HTML references with UTF-8 percent encoding for Unicode and spaces.
- Configure link, image-reference and page-record limits independently.
- Preserve discovered child tasks when a parent page exceeds its storage budget.
- Report discovery and queue outcomes through saved page metadata and CLI statistics.

## 0.3.0

- Synchronize the Linux job directory at record publication. Add bounded compiler coverage feedback and isolated virtual power-cut checks.

- Add bounded, same-origin Sitemap discovery from explicit XML or Robots declarations.
- Add opt-in conditional recrawl and a first-match HTML field extraction adapter.
- Stream CLI job recovery and checkpoint compaction through the page catalog.
- Expose opt-in JSON request, task and serialized-page metrics.
- Export saved job statistics as Prometheus text with `stats --prometheus`.
- Traverse deeply nested title and selector text iteratively.
- Cover the new paths with targeted parser, loopback HTTP and interrupted-write checks.

## Unreleased — maintenance

- Require exact HTML media types and stop structural preflight at its first over-budget character.
- Keep focused CI output separate from historical evidence and derive the local archive path from module metadata.
- Document CLI use, license, HTTP and Robots scope, data rights and synthetic validation models.

## Unreleased — 2026-11-14 preparation

- Document dated peer comparison, independent contributions, source/fixture provenance and remaining gates.
- Record Scrapy BSD-3-Clause reference scope and clarify dependency license evidence.
- Add explicit README metadata and filter non-library artifacts from local packages.
- Verify extracted package source and offline example without registry publication.
- Handle intentionally retained Unix fixture imports on Windows without disabling warning checks.
- Capture focused readiness evidence for the November 14 source snapshot.

## 0.2.3

- Add a locked PageReader with validated bounded catalog scans and latest-page locations.
- Use catalog-based streaming CLI export without restoring all page bodies; share recovery validation.
- Reject duplicate checkpoint identities, noncanonical journal names and reserved export filenames.
- Test TTL-zero UDP DNS answer changes across a real HTTP redirect, mixed answers and invalid responses.
- Extend forced-termination coverage to eleven partial-write/publication/cleanup stages.
- Measure full recovery versus catalog export on the same 65 MiB synthetic checkpoint.
- Run automatic focused checks on Windows, Ubuntu and macOS with separate evidence artifacts.

## 0.2.2

- Retry temporary Robots outages with persisted bounded cooldowns, separately from rule denies.
- Match HTML rel tokens using ASCII whitespace and reject unsolicited 304 even with saved pages.
- Stream JSONL records to exclusive output files; retain current in-memory recovery scope.
- Validate complete injected resolver answer sets and exercise actual curl IP pinning locally.
- Record 10K-host scan counts, four parser working-set profiles and five forced-kill recovery stages.
- Publish dated evidence and cross-platform artifacts; update version and dependency inventory.

## 0.2.1

- Validate page identity and aggregate budgets before journal writes; enforce adapter contracts.
- Group Frontier heaps by host and publish a reproducible 100K blocked-host model.
- Bound Robots rule/matching/cache resources and explicitly maintain FIFO order.
- Pack page checkpoint shards by byte budget and support obsolete HTTP date formats.
- Add typed resolver errors, safe missing-job CLI behavior and HTML structural preflight.
- Publish machine-readable test results/raw logs and pin CI Actions/bootstrap digests.

## 0.2.0

- Default-deny crawl scope, explicit UnsafeFetcher trust boundary and actual peer checks.
- Per-hop policy enforcement, persistent Retry-After continuations and uncached 304 rejection.
- Bounded Robots cache, per-origin flights, independent limits and host admission.
- Epoch persistence, versioned config migration and separate skipped/blocked states.
- Incremental checksummed journal, segmented compaction and bounded filesystem reads.
- Security/contribution/use policies and focused adversarial regression fixtures.
- See docs/audit-upgrade.md for evidence and remaining release-certification gates.

## 0.1.0 — 2026-11-08

Initial staged implementation from the MoonCrawler design conversation:

- Modular MoonBit core, URL normalization and bounded configuration.
- Deduplicated priority/delay heaps, fenced leases, attempts and crash recovery.
- Domain/global concurrency, cooldown, Retry-After and Robots caching/rules.
- DNS-pinned curl transport with SSRF, redirect, timeout and resource policy.
- MoonBit HTML5 extraction, pluggable processors and adapters.
- Atomic locked file snapshots, in-memory storage and JSONL export.
- crawl/resume/pause/status/stats/init/validate/export CLI and offline example.
- Focused unit, real HTTP, storage failure and 10K-task verification; selected CI.

See [compatibility](docs/compatibility.md) for remaining 1.0 release gates.
