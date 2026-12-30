# 0.3.2 candidate release verification

The current module, CLI and newly generated User-Agent identify 0.3.2. This is
an unpublished source candidate based on the URL identity fix at
[870a922b4214cb15bb04ab47f33e7ec2a3c76cee](https://github.com/miik-su/MoonCrawler/commit/870a922b4214cb15bb04ab47f33e7ec2a3c76cee).
It does not claim the historical 0.3.1 registry artifact contains that fix.

## Before publication

1. Use the compiler v1.0.0-rc1+3c0520448, plus native toolchain and trusted curl.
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

## Unresolved upstream bootstrap

The [previous candidate's focused workflow](https://github.com/miik-su/MoonCrawler/actions/runs/52116065795)
completed on Windows but failed the verified installer step on Ubuntu and macOS,
reporting an unexpected SHA256 for `unix.sh`. No project tests ran there.
The current composite action intentionally still checks the reviewed installer
digest before execution. The upstream [download page](https://www.moonbitlang.com/download/)
documents archive SHA256 sidecars, but on 2026-12-30 the exact compiler-version
archive checksum probes did not return verifiable expected hashes (HTTP 403 or
timeout). No new installer or archive digest was trusted or executed from that
probe. Do not replace the checksum merely to turn CI green.

A future bootstrap revision must obtain the fixed-version SDK and bundled
core archive from the official distribution service, verify their authenticated
published SHA256 values against a reviewed immutable pin, and verify the installed
compiler version. If that provenance is unavailable, fail closed. Evidence
collection does not run the compiler after a failed setup. Windows success does
not substitute for Linux/macOS verification, and previous successful releases
do not establish the candidate's three-platform result.
