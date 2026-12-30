# Security policy

0.3.x is the current development series. The 0.3.2 candidate contains the
URL identity check described below; the published 0.3.1 does not. Prefer a
verified fixed revision where the public policy API accepts constructed URLs. No version is described
as having completed an external security audit or production certification.
The [December 18 verification record](https://github.com/miik-su/MoonCrawler/tree/main/evidence/2026-12-18-quality)
distinguishes automated checks from independent assessment and lists the evidence
needed for an external review.

Use GitHub's private vulnerability reporting for this repository when enabled:
[report a vulnerability](https://github.com/miik-su/MoonCrawler/security/advisories/new).
If private reporting is unavailable, open an issue asking the maintainer for a
private reporting channel, without exploit details, secrets or sensitive datasets.

Include affected commit/toolchain/curl/OS versions, minimal reproduction, expected
and observed behavior, and impact. Test only against infrastructure you control.
The maintainer will triage, reproduce, prepare a fix and coordinate disclosure;
there is no guaranteed response SLA or bug bounty. Confirmed issues may receive
GitHub security advisories after coordinated disclosure.

Triage prioritizes violations of connection policy, unauthorized data access and
unbounded resource use. Maintenance records should include the scope, a targeted
regression and the fixed revision. Discuss unpatched findings in the private channel.

The default transport checks canonical URL consistency, host scope and the
resolved IPv4 target before connecting. A publicly constructed or deserialized
`Url` must match its validated serialized representation, including legacy
stored path identities. Noncanonical values are rejected before DNS or HTTP.
System DNS coverage is limited to the addresses returned by its resolver, and
curl must be trusted. Keep the job directory and exports private.
Custom UnsafeFetcher, Parser, Processor and Storage are trusted code.
See [operational boundaries](docs/contracts.md) and [compatibility](docs/compatibility.md).
