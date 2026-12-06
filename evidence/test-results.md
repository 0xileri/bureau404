# Test results

All results below come from commands that were actually run; the raw logs
are in this folder. Toolchain: Gno `v1.8.0-rc.1` (commit `fc79041f4`, the
Onyx testnet version), Go 1.25.9, Ubuntu 26.04 under WSL2 (aarch64).

| Suite | Command | Result | Log |
|---|---|---|---|
| Format | `gno fmt -diff ./...` | no diff | [`test-run.log`](test-run.log) |
| Lint | `gno lint ./...` | no findings | [`test-run.log`](test-run.log) |
| Unit tests | `gno test -v ./...` | 120 passed, 0 failed (bureau 25, bureau2 84, grassclub 1, grassclub2 4, permitcheck 6) | [`test-run.log`](test-run.log) |
| Local end-to-end (fresh chain, three wallets, hostile relay realm) | `scripts/local-e2e.sh` | v1: 46 of 46 checks; v2: 73 of 73 checks; every gnoweb page check passed | [`local-e2e-report.md`](local-e2e-report.md), [`local-e2e-v2-report.md`](local-e2e-v2-report.md) |
| v2 deployment rehearsal (empty chain, real deploy script, smoke test, seeding, timed run) | `scripts/rehearse-deploy.sh` | 3 packages deployed and served; smoke 67 of 67; seeding 24 of 24; timed run 5 of 5 | [`rehearsal-deploy-v2.md`](rehearsal-deploy-v2.md), [`rehearsal-smoke-v2.md`](rehearsal-smoke-v2.md), [`rehearsal-seed-v2.md`](rehearsal-seed-v2.md), [`rehearsal-timed-run-v2.md`](rehearsal-timed-run-v2.md) |
| v2 rehearsal with every launch pool full (ten seeders) | `SEEDERS="s01 ... s10" TAG=-fullpool scripts/rehearse-deploy.sh` | smoke 67 of 67; seeding 80 of 80 (4 pools of 50); timed run 5 of 5 | [`rehearsal-seed-v2-fullpool.md`](rehearsal-seed-v2-fullpool.md), [`rehearsal-timed-run-v2-fullpool.md`](rehearsal-timed-run-v2-fullpool.md) |
| v2 rehearsal under Onyx's rules (inert policy, approver, restricted MsgRun) | `scripts/rehearse-onyx.sh` | 3 packages parked, enabled by the approver and live; the deploy script stopped, resumed and skipped as expected; smoke 64 of 64 (MsgRun skipped); seeding 24 of 24; timed run 5 of 5 | [`rehearsal-onyx-v2.md`](rehearsal-onyx-v2.md), [`rehearsal-onyx-smoke-v2.md`](rehearsal-onyx-smoke-v2.md), [`rehearsal-onyx-seed-v2.md`](rehearsal-onyx-seed-v2.md), [`rehearsal-onyx-timed-run-v2.md`](rehearsal-onyx-timed-run-v2.md) |
| v1 deployment rehearsal | `VERSION=1 scripts/rehearse-deploy.sh` | both packages deployed and served; 43 of 43 checks passed (2026-11) | [`rehearsal-deploy.md`](rehearsal-deploy.md), [`rehearsal-smoke.md`](rehearsal-smoke.md) |
| Testnet, v1 | `scripts/deploy-testnet.sh`, `scripts/smoke-test.sh` | deployed 2026-11-29; smoke test 32 of 41 and 19 of 21 (failures traced to refused passwords) | [`testnet-deployment.md`](testnet-deployment.md) |
| Testnet, v2 | `deploy-testnet.sh` | deployed 2026-12-06 from `3c618ff`: 3 packages live, every file on chain identical to the repository | [`testnet-deployment.md`](testnet-deployment.md), [`deploy-onyx-1-20261206T083213Z.md`](deploy-onyx-1-20261206T083213Z.md) |
| Testnet, v2 | `smoke-test.sh` | 2026-12-06: all 64 checks passed (24 transactions, MsgRun steps skipped as Onyx restricts MsgRun); every hash re-read from the RPC | [`smoke-v2-onyx-1-20261206T135844Z.md`](smoke-v2-onyx-1-20261206T135844Z.md) |
| Testnet, v2 | `seed-pool.sh` | 2026-12-06: all 24 checks passed; 15 offers in each of the four open pools; every hash re-read from the RPC | [`seed-onyx-1-20261206T142910Z.md`](seed-onyx-1-20261206T142910Z.md) |
| Testnet, v2 | `timed-run.sh` | 2026-12-06: all 5 checks passed; one fresh wallet, 3 transactions, 28.459 s with the password typed each time; hashes re-read from the RPC | [`timed-run-onyx-1-20261206T144145Z.md`](timed-run-onyx-1-20261206T144145Z.md) |

## v2 test matrix (DESIGN_V2 section 8)

All in `gno/bureau2` unless marked. The v1 tests T01 to T25 that still apply
were ported to v2 names and rules and keep their IDs.

| Area | Design test | Test |
|---|---|---|
| Case reference | deterministic; format; two citizens differ; borrowed paperwork | `TestCaseDigitsDeterministic`, `TestCaseRefFormat`, `TestTwoCitizensDiffer`, `TestBorrowedPaperwork`; the lawbook example: `TestLawbookWalkthrough` |
| Grass | winter uses B, summer uses A, superseded form, wrong declaration | `TestGrassWinterUsesScheduleB`, `TestGrassSummerUsesScheduleA` (block time injected through `caseCtx`), `TestGrassWinterIntegration`, `TestGrassSummerIntegration`, `TestGrassSupersededFormRule`, `TestGrassWrongDeclarationRule` |
| Opinion | definition form, erratum applied, personal choice | `TestOpinionDefinitionForm`, `TestOpinionErratumApplied`, `TestOpinionPersonalChoice` |
| Busy | current shift, previous shift, stale shift, lunch is an error and not counted | `TestBusyCurrentShiftAccepted`, `TestBusyPreviousShiftAccepted`, `TestBusyStaleShift`, `TestBusyLunchIsErrorAndNotCounted` (state dump unchanged), `TestBusyShiftRules`, `TestShiftArithmetic` |
| Forms | fixed point for all rows, self doubt, declaration counts this appeal | `TestFormsFixedPointAllRows`, `TestFormsSelfDoubt`, `TestFormsDeclarationCountsThisAppeal`, `TestFormsRules`, `TestFormsDeclarationRule` |
| Weekly | not yet open; procrastinate too early, only at lunch, erratum; exit prerequisites, form from the grass credential, mood digit sum | `TestWeeklyNotYetOpen` (state unchanged), `TestProcrastinateTooEarly`, `TestProcrastinateOnlyAtLunch`, `TestProcrastinateErratum`, `TestProcrastinateRules`, `TestExitPrerequisites`, `TestExitFormFromGrassCredential`, `TestExitMoodDigitSum`, `TestExitRules` |
| Pool | offer requires a file, bounds, solo approval, wrong answer does not consume, skips self, empty is an error, revoke, verify shows the pool | `TestPoolOfferRequiresFile`, `TestPoolOfferBounds`, `TestPoolSoloApproval`, `TestPoolWrongAnswerDoesNotConsume`, `TestPoolSkipsSelf`, `TestPoolEmptyIsError`, `TestPoolRevoke`, `TestPoolApprovedWitnessMayOffer`, `TestPoolVerifyShowsViaPool` |
| Preview, reopen | preview does not judge answers; prechecks; reopen after cooling-off | `TestPreviewDoesNotJudgeAnswers`, `TestPreviewPrechecks`, `TestReopenAfterCoolingOff` |
| Records | first ten and clean appeal; hall of records bounded; titles | `TestFirstTenAndCleanAppeal`, `TestCleanAppealAndBadges`, `TestHallOfRecordsBounded`, `TestTitles` |
| Render | every route; no gazette answers; notice tiers | `TestRenderRoutes`, `TestRenderNeverShowsGazetteAnswers`, `TestRenderNoticeTiers`, `TestNoticeTiers`, `TestNoticeCluesEscalate`, `TestCluesNeverStateAnAnswer`, `TestNoticeBodyCaseRef` |
| Relayed calls | refused | local e2e: the hostile relay realm `gno/e2eproxy` calls Apply, OfferPoolWitness, RevokePoolWitness, ReopenFile, Appeal(POOL) and EnterClub and gets `*:USER_SIGNATURE_REQUIRED`; unit: `TestT14UnauthorizedRevocationAndSpoofing`, `TestT24CallerPolicy` |
| permitcheck | require, require any, count, title, parse | `TestRequire`, `TestRequireAny`, `TestCount`, `TestTitle`, `TestParseCredentialID`, `TestDenialNotice` (`gno/permitcheck`) |
| Grass Club v2 | welcome with permit, denied without, uses permitcheck | `TestClubV2WelcomeWithPermit`, `TestClubV2DeniedWithout`, `TestClubV2UsesPermitcheck`, `TestT23GrassClub` (`gno/grassclub2`) |

## v1 specification test matrix (`gno/bureau`)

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

The v1 smoke test sections (§1 to §10) are the numbered comments in
`scripts/smoke-v1.sh`; the v2 steps (1 to 13) are in `scripts/smoke-v2.sh`.
