# 0.3.2 release verification

The current module, CLI and newly generated User-Agent identify 0.3.2. The published library is based on the URL identity fix at
[870a922b4214cb15bb04ab47f33e7ec2a3c76cee](https://github.com/miik-su/MoonCrawler/commit/870a922b4214cb15bb04ab47f33e7ec2a3c76cee).
It does not claim the historical 0.3.1 registry artifact contains that fix.

## Published result

**0.3.2 发布核对（2026-12-31）：** [Mooncakes 0.3.2](https://mooncakes.io/docs/miik-su/mooncrawler%400.3.2) 对应 [源码提交 663414c](https://github.com/miik-su/MoonCrawler/commit/663414ceb870bacf9983ace13ba469d4f19d15c7)，两套三平台 CI [运行一](https://github.com/miik-su/MoonCrawler/actions/runs/52927847745) / [运行二](https://github.com/miik-su/MoonCrawler/actions/runs/52927847623) 均通过。本次发布后在未登录的 Linux RC3 工具链独立安装并运行公开 API 示例（User-Agent、HTML 提取、Unicode URL、URL 一致性拒绝）通过，注册表 SHA-256 与发布 ZIP 一致：`c77a68aaea837ba400f27b43891a55d4060d296c7ebc3e5301c0ad1a8a9a5ca3`。该发布后验证是 Linux 消费者实测，不等同于三平台注册表验证；本段为发布后的仓库说明。

## Before publication (procedure retained)

1. Use the compiler v1.0.0-rc3+59b6157b9, plus native toolchain and trusted curl.
   Run the focused CI and manual cross-platform release-verification workflows
   at the same candidate commit on Ubuntu, Windows and macOS.
2. Run the full native project test suite with warning denial. Include the
   canonical URL policy and curl entry-point rejection tests.
3. Run `moon run tools/package_check.mbtx` from the source checkout. The tool
   checks the candidate source archive contents, notice/Apache texts, packaged
   documentation links, extracted strict build, CLI version, offline example
   and an independent consumer of the extracted package. This is not a
   Mooncakes install or publication.
4. Inspect the actual distribution inventory: only the source package is in
   scope here. A compiled distribution requires linked/runtime component and
   license/notice review, including applicable SDK and TLS components. No
   vendored SDK, curl or native binary is included.
5. Publish only after verification and maintainer approval. Then run the manual
   `registry-032.yml` workflow on the exact published version, which verifies
   independent registry installation and the fixed public URL policy API on
   all three OSes. Keep original CI logs and source SHA; do not overwrite
   historical 0.3.1 evidence.

## RC3 bootstrap migration (2026-12-31)

The old RC1 installer-digest gate intentionally failed closed when upstream
changed the mutable script. The new CI setup does not execute that script.
The fixed-version official SDK and Core archives are verified against the
reviewed Linux, Windows and macOS SHA-256 pins before extraction, then the
installed compiler identity is checked. The archive file hashes are recorded
in the composite setup action. A checksum mismatch blocks all subsequent
project tests. Historical RC1 evidence is not RC3 evidence; the new candidate
must be checked at its own commit.
