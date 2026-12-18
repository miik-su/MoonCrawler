# Focused maintenance verification

Source: `c164ae6f07150d9de7d55b38cc96f2f09ecd19e7`.
Scope: build, interfaces, transport, parser, Sitemap, storage, loopback CLI, and local package.
Mooncakes publication: **not attempted**. Full suite: **not run**.

| Check | Exit | Elapsed ms | Raw output |
| --- | ---: | ---: | --- |
| check | 0 | 846 | [log](check.log) |
| format | 0 | 12 | [log](format.log) |
| interfaces | 0 | 755 | [log](interfaces.log) |
| interface-diff | 0 | 16 | [log](interface-diff.log) |
| fetcher | 0 | 2082 | [log](fetcher.log) |
| parser | 0 | 2137 | [log](parser.log) |
| maintenance | 0 | 4306 | [log](maintenance.log) |
| cli | 0 | 14250 | [log](cli.log) |
| package | 0 | 7922 | [log](package.log) |
| power-loss-model | 0 | 96 | [log](power-loss-model.log) |

[Structured results](results.json) · [Package file manifest and extracted checks](package.json).
The extracted package is checked with deny-warn and its offline example produces two JSONL pages. This is a local archive check, not a registry installation or publication test. Windows excludes the Unix TLS-server case; Unix CI runs it. Compiler warn denial does not suppress unrelated C compiler diagnostics from upstream dependencies.

The 0.2.3 performance and three-platform runtime evidence remain in their original dated directory and source revision. This run does not repeat the 65 MiB/100K models or certify all tests, all security boundaries or power-loss durability.
