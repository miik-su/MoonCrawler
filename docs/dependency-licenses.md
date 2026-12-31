# Dependency inventory — observed 2026-11-13

This records the installed source inputs used for 0.2.2–0.2.3 native development,
rechecked for documentation on 2026-11-14. It is not
a certification of future binary distributions or every transitive system library.
No AI models, pretrained weights or training datasets are distributed. Synthetic
queue/HTML fixtures in evidence/ are authored tests.

| Component | Exact observed version | Source / local evidence | License evidence |
| --- | --- | --- | --- |
| moonbitlang/core | 0.10.17+d971670cd | toolchain lib/core/moon.mod, [upstream](https://github.com/moonbitlang/core) | toolchain lib/core/LICENSE, Apache-2.0 |
| moonbitlang/async | 0.22.5 | moon.mod and .mooncakes/moonbitlang/async/moon.mod, [upstream](https://github.com/moonbitlang/async) | installed LICENSE, Apache-2.0 |
| moonbit-community/html | 0.2.4 | moon.mod and installed moon.mod, [upstream](https://github.com/moonbit-community/html5-mbt) | installed LICENSE, Apache-2.0 |
| moonbitlang/x | 0.5.7 | direct and HTML dependency agree in installed moon.mod, [upstream](https://github.com/moonbitlang/x) | metadata and licenserc.toml/source headers declare Apache-2.0; package lacks root LICENSE in this installation |
| curl | 8.21.0 Windows (runtime, not pinned dependency) | curl --version: Schannel, zlib/1.3.2 | [curl license](https://curl.se/docs/copyright.html); executable not redistributed |

SHA-256 of locally installed license evidence (bytes as installed):

| File | SHA-256 |
| --- | --- |
| core/LICENSE | 86460C45017FFACB9AA9E18850FA9FDB036339DC8851125465F4A3F3442FC894 |
| async/LICENSE | CFC7749B96F63BD31C3C42B5C471BF756814053E847C10F3EB003417BC523D30 |
| html/LICENSE | CFC7749B96F63BD31C3C42B5C471BF756814053E847C10F3EB003417BC523D30 |
| x/licenserc.toml (notice/config, not full license text) | 35B85EEB8C4B565C04EC540DFD166B257EFE22D6E37132C77C28258A2AF831F4 |

On 2026-11-29, the acceptance toolchain was updated to `1.0.0-rc1+3c0520448`.
Its bundled `moonbitlang/core` manifest declares Apache-2.0, and its installed
`core/LICENSE` has the same SHA-256 as the earlier copy above. The module's
direct dependency versions remain recorded in `moon.mod`.

Before distributing binaries, review the actual artifact's linked/runtime libraries,
retain applicable license texts/notices and modification notices, including the
[supplement for x 0.5.7](../licenses/moonbitlang-x-0.5.7/NOTICE.md). A future bundled curl or OpenSSL
distribution requires its own inventory; today's external executable arrangement
does not cover that future artifact. Preserve project LICENSE, NOTICE and contribution
terms. No new copyright holder is inferred from a GitHub account name.

The x package is experimental; versions remain fixed and upgrades require focused
API/protocol regression checks. Installer and Action pins are documented separately
in the setup workflow; they do not certify all transitive supply-chain inputs.

The source package now includes the full Apache-2.0 text for x 0.5.7 under
`licenses/moonbitlang-x-0.5.7/`. The installed x package and its upstream tag still lack a root
license file. See the supplement for the pinned upstream revision, comparison scope
and checksum. No x implementation or binary is vendored.

## 2026-12-18 follow-up

The root Git trees of [v0.5.7](https://github.com/moonbitlang/x/tree/84a7f29277b7aa9b42fa10fa4ba4e5c12fbf9e5f),
[v0.5.8](https://github.com/moonbitlang/x/tree/f6cdfcac951270479db8f8e71dfaab242733e696),
[v0.5.9](https://github.com/moonbitlang/x/tree/8e8002b601ed55c149d52df88eb915beebcae3e0)
and [v0.5.10](https://github.com/moonbitlang/x/tree/657fa0396bcdb697f96196a363ff9afc6c05fd5e)
contained no LICENSE, COPYING or NOTICE file under those names or with file
extensions. This comparison examined source tags only for the three newer versions.
MoonCrawler retains 0.5.7, also required by HTML 0.2.4. The
[three-platform package checks](https://github.com/miik-su/MoonCrawler/tree/main/evidence/2026-12-18-quality)
verified that each extracted local archive included the supplemental terms
and attribution and that the license text matched the project Apache-2.0 text.
These checks do not change the upstream package or the published 0.3.1 archive.
The 0.3.2 candidate retains the same dependency versions and Apache text
supplement; the candidate package test checks inclusion and equality, not a
new upstream license grant. The source-only distribution contains no SDK, curl
or native executable; any future compiled distribution requires an artifact-specific
linked/runtime inventory (including the actual TLS backend and SDK components),
license texts and notices before release. See [release gates](release-candidate.md).

## 2026-12-31 RC3 candidate

The reviewed official RC3 Linux SDK and Core archive digests are
`578dae6dfa7abb5d2a3e7c5072457daeacfeb0ae025623a987a576d43cc10e74`
and `29b5deb23d0deee17dfac59f71a68e74df41d5c6fc3a94a8029a50404c88c5e8`.
The extracted Core manifest declares `1.0.0-rc3+59b6157b9` and Apache-2.0.
Core LICENSE SHA-256 remains `86460c45017ffacb9aa9e18850fa9fdb036339dc8851125465f4a3f3442fc894`;
Core NOTICE SHA-256 is `463e73022973b5209cbcd260b9b593abc7f326a39f05dd25f6adbef2e45b3956`.
For a future compiled distribution, preserve the actual Core notices,
including the Go and fdlibm/V8 attribution and applicable SDK/runtime terms.
Source only is the current release scope, not native binary distribution.
The CI archive-based bootstrap was adapted from Apache-2.0 MoonHarness
[dd92f5b](https://github.com/mik1e80/moonharness/commit/dd92f5b1f81ead2ecd492a95289d8baf015462c0).
