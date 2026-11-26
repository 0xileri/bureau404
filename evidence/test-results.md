# Test results

All results below come from commands that were actually run; the raw logs
are in this folder. Toolchain: Gno `v1.8.0-rc.1` (commit `fc79041f4`, the
Onyx testnet version), Go 1.25.9, Ubuntu 26.04 under WSL2 (aarch64).

| Suite | Command | Result | Log |
|---|---|---|---|
| Format | `gno fmt -diff ./...` | no diff | [`test-run.log`](test-run.log) |
| Lint | `gno lint ./...` | no findings | [`test-run.log`](test-run.log) |
| Unit tests | `gno test -v ./...` | 26 passed, 0 failed | [`test-run.log`](test-run.log) |
| Local end-to-end (fresh chain, three wallets, hostile relay realm) | `scripts/local-e2e.sh` | 46 of 46 checks passed, 9 of 9 gnoweb page checks passed | [`local-e2e-report.md`](local-e2e-report.md) |
| Deployment rehearsal (empty chain, real deploy script, then smoke test) | `scripts/rehearse-deploy.sh` | both packages deployed and served; 43 of 43 checks passed | [`rehearsal-deploy.md`](rehearsal-deploy.md), [`rehearsal-smoke.md`](rehearsal-smoke.md) |
| Testnet | `scripts/deploy-testnet.sh`, `scripts/smoke-test.sh` | **not run yet** | [`testnet-deployment.md`](testnet-deployment.md) |

## Specification test matrix

| ID | Scenario | Test |
|---|---|---|
| T01 | First valid Apply | `TestT01FirstApply` |
| T02 | Repeat Apply | `TestT02RepeatApply` (full state dump unchanged) |
| T03 | Unknown permit, malformed arguments | `TestT03UnknownAndMalformed` (state dump unchanged) |
| T04 | Appeal before Apply | `TestT04AppealBeforeApply` |
| T05 | Wrong form | `TestT05WrongForm` (also case sensitivity) |
| T06 | Wrong declaration | `TestT06WrongDeclaration` |
| T07 | Missing witness consent | `TestT07MissingWitnessConsent` |
| T08 | Self witness | `TestT08SelfWitness` |
| T09 | Witness without rejection | `TestT09WitnessWithoutRejection` |
| T10 | Witness rejected for a different permit | `TestT10WitnessDifferentPermit` |
| T11 | Authorized witness and correct answers | `TestT11Approval` |
| T12 | Repeated successful appeal | `TestT12RepeatSuccessfulAppeal` |
| T13 | Revoked consent | `TestT13RevokedConsent` (and reactivation) |
| T14 | Unauthorized revocation, spoofed caller | `TestT14UnauthorizedRevocationAndSpoofing` |
| T15 | Attempt cap | `TestT15AttemptCap` (cap, no bypass, last appeal can succeed, capped citizen can still witness) |
| T16 | Consent cap, repeat consent | `TestT16ConsentCap` |
| T17 | Two citizens cross-authorize | `TestT17CrossAuthorize` |
| T18 | Permit separation | `TestT18PermitSeparation` (all three departments) |
| T19 | Verify valid and unknown IDs | `TestT19Verify` |
| T20 | Render malformed path, page, address | `TestT20RenderRoutes` (31 routes, size bound) |
| T21 | Markdown injection, oversized input | `TestT21MarkdownInjection` |
| T22 | Counters and pagination | `TestT22CountersAndPagination` |
| T23 | Grass Club denied, approved, duplicate | `TestT23GrassClub`; local e2e and rehearsal §2, §6, §7, §9 |
| T24 | Cross-realm and ephemeral callers | `TestT24CallerPolicy`, `TestT14...`, `TestT23GrassClub`; on a real chain: local e2e §7 (MsgRun) and §8 (hostile relay realm) |
| T25 | Read-only queries and render | `TestT25ReadOnly` (full state dump before and after) |
| extra | `PreviewAppeal` predicts `Appeal` exactly | `TestPreviewMatchesAppeal` |

Tests compare a full serialization of every persistent record before and
after calls that must not change anything (`dumpState` in
`gno/bureau/helpers_test.gno`).

The smoke test sections (§1 to §10) are the numbered comments in
`scripts/smoke-test.sh`.
