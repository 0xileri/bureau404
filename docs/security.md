# Security review

Scope: `gno/bureau2` (Bureau v2), `gno/permitcheck` and `gno/grassclub2` at
the pinned toolchain (Gno `v1.8.0-rc.1`, commit `fc79041f4`). The v1 realms
(`gno/bureau`, `gno/grassclub`) are unchanged; their review is in this file's
history, and every v1 row below still holds for them. Reviewed against the
threat list in `DESIGN_V2.md` section 7 and the interrealm rules in the Gno
docs (`docs/resources/gno-interrealm-v2.md`, `gno-security-guide.md`).

Tests named below are in `gno/bureau2` unless marked. "e2e" means
`scripts/local-e2e.sh` on a real local chain
([`evidence/local-e2e-v2-report.md`](../evidence/local-e2e-v2-report.md)).

## Threats and handling

| Risk | Handling | Residual | Proven by |
|---|---|---|---|
| Relayed calls (a realm acting for a user) | Every write requires `cur.Previous().IsUser()` and acts for that address only. A hostile relay realm (`gno/e2eproxy`, local only) calls `Apply`, `OfferPoolWitness`, `RevokePoolWitness`, `ReopenFile`, `Appeal(POOL)` and the club's `EnterClub` and gets `ERROR:USER_SIGNATURE_REQUIRED` or `DENIED:USER_SIGNATURE_REQUIRED`. | none | T14, T24, e2e relay steps |
| Free brute force through `PreviewAppeal` | Preview runs the same `precheck` as `Appeal` and never calls `evaluateAppeal`, so it says `READY_TO_FILE` for right and wrong answers alike. | none | TestPreviewDoesNotJudgeAnswers, TestPreviewPrechecks |
| Brute force through appeals | 8 appeals per file, a 10-row table per field, and 1,000 blocks of cooling-off before a reopen. A determined guesser can sometimes win in about 8 to 16 appeals across reopens, paying gas and storage each time. | Accepted: it is a game, and credentials confer nothing | T15, TestReopenAfterCoolingOff |
| Salt and seed predictability | Salt, addresses and heights are public, so anyone can compute anyone's answers. That is the design: the puzzle is solvable from source. Copying another citizen's answer fails with `BORROWED_PAPERWORK`; a solver script is reading the source with extra steps. | Accepted, and stated in the README | TestCaseDigitsDeterministic, TestTwoCitizensDiffer, TestBorrowedPaperwork |
| Spoilers | Walkthroughs can share the method only. New departments open on fixed dates, and the First Ten and Clean Appeal reward solving early and alone. | Accepted | TestFirstTenAndCleanAppeal |
| Gazette answers leaking into the lawbook | Only Schedules A, B, L and R are printed on chain; every other schedule is a Source-tab link. Transaction links never prefill `form` or `declaration`. | none | TestRenderNeverShowsGazetteAnswers, TestRenderRoutes, e2e render checks |
| Pool griefing: filling the pool | 5 open offers per witness and permit, 50 per pool, and every offer needs a file (a paid deposit). Filling the pool with valid offers only helps players. | Accepted | TestPoolOfferBounds |
| Pool griefing: offer, then revoke | Revoking deletes the offers at once (no tombstones), and a claim scans at most 6 entries. | none | TestPoolRevoke |
| Pool griefing: offering to yourself | A claim skips the claimant's own offers. | none | TestPoolSkipsSelf |
| Pool drained by sybils | Each sybil needs a file per wallet (gas and deposit). The pool refills by paying it forward, and seeding gives 15 offers per launch permit. | Accepted for testnet; documented | TestPoolSoloApproval |
| Wrong answers consuming offers | Answers are judged before the pool is touched; an empty pool is an `ERROR` that records nothing. | none | TestPoolWrongAnswerDoesNotConsume, TestPoolEmptyIsError |
| Time-based rules | `time.Now()` is block time, deterministic for every validator. A proposer can nudge block time slightly, which matters only at a season or opening boundary. | Accepted | TestWeeklyNotYetOpen, TestGrassWinterIntegration, TestGrassSummerIntegration |
| Shift race between preview and transaction | B-06 accepts the previous Shift as well. | none | TestBusyPreviousShiftAccepted |
| Storage growth | Answers are never stored. The pool, the Hall of Records (20 rows), consents and notices per file are bounded. Deposits per action are measured. | Measured in [`evidence/gas-results.md`](../evidence/gas-results.md) | TestHallOfRecordsBounded, TestPoolOfferBounds, T16, T22 |
| Stored player text | `form` and `declaration` are never stored; `SELF_DOUBT` numbers appear only in the returned string. Rows and keys are built from validated values only. | none | T21, TestFormsSelfDoubt |
| Panics | Gameplay failures return `REJECTED:*` or `ERROR:*`; `ERROR:*` changes nothing (checked with a full state dump). The only panic is the duplicate-credential invariant, which aborts the transaction. | none | T03, T15, TestBusyLunchIsErrorAndNotCounted, TestWeeklyNotYetOpen |
| Forging a certificate | The holder is always the signer; there is no issue function; `:verify` reads the register. | none | T11, T19, TestPoolVerifyShowsViaPool |
| Duplicate approval | An approved file returns `ALREADY_ISSUED` before any write. | none | T12 |
| Privileged rule changes | No admin, no setters, no upgrade path. The two later departments open on dates fixed in the source. | none | code review; TestWeeklyNotYetOpen |
| Read paths that write | Queries and `Render` never assign to package state and never return pointers into it. | none | T25 (full state dump before and after) |
| Markdown injection | No player text is stored; route segments are reduced to `[A-Za-z0-9._-]`; addresses are validated canonical bech32. | none | T21 |
| Credential checks in other realms | `permitcheck` takes the register as a function value. A consumer that passes a function supplied by a caller, or checks an address passed as an argument, defeats its own gate; `docs/integration.md` says so. | Consumer's responsibility | permitcheck tests, TestClubV2UsesPermitcheck (grassclub2) |
| Being mistaken for a real authority | Parody disclaimer on the home page and every page footer; no seals, flags or official names. | none | TestRenderRoutes |

## Exported function review (v2)

| Function | Kind | Who can call | Writes | Notes |
|---|---|---|---|---|
| `Apply` | crossing | user only | new file and notice, or nothing | Idempotent; stores the apply height. |
| `AuthorizeWitness` | crossing | user only | witness's `Given`, applicant's `Received` | Both need a file; no self; 20 slots; a used consent cannot be reissued. |
| `RevokeWitness` | crossing | user only (the witness) | the witness's own `Given` entry | Nobody can revoke someone else's consent. |
| `Appeal` | crossing | user only | applicant's file and a notice; on approval the consent or pool offer used, the credential index and the Hall of Records | Same `precheck` as preview; `ERROR:*` returns before any write. |
| `OfferPoolWitness` | crossing | user only, with a file for the permit | the pool and the caller's `PoolOffers` | 1 to 5 per call, 5 open per witness and permit, 50 per pool. |
| `RevokePoolWitness` | crossing | user only | removes the caller's own offers | `REVOKED:NONE` when there are none. |
| `ReopenFile` | crossing | user only | the caller's own file and a notice | Only after 8 appeals and 1,000 blocks; never on an approved file. |
| `HasPermit`, `GetCredentialID`, `GetCredentialHolder`, `GetApplicationStatus`, `GetAppealsRemaining`, `GetCaseRef`, `PoolSize`, `PreviewAppeal`, `GetPolicyVersion`, `GetRealmPath`, `Stats`, `PoolStats` | non-crossing | anyone (`qeval`, `MsgRun`, imports) | nothing | Return strings, bools and ints only. `MsgCall` refuses non-crossing functions. |
| `Render` | non-crossing | gnoweb, `qrender` | nothing | Bounded reads. |
| `grassclub/v2.EnterClub` | crossing | user only | membership, only for permit holders | Takes no arguments; checks through `permitcheck.Require`. |
| `grassclub/v2.IsMember`, `MemberCount`, `RankOf`, `Render` | non-crossing | anyone | nothing | `RankOf` reads at most 6 permits. |
| `permitcheck.*` | pure | anyone | nothing (a pure package has no state) | Bounded to 16 permit IDs per call. |

The realms export no variables and expose no exported type through a
function, so another realm cannot obtain or construct a pointer into Bureau
state.

## Interrealm notes

- Identity comes from `cur.Previous()`, never `unsafe.OriginCaller()`. An
  intermediary realm cannot act for the user who signed.
- `cur` is never stored.
- The Grass Club calls the Bureau's non-crossing `HasPermit` (through
  `permitcheck`); by Gno's borrow rule the Bureau code runs against the
  Bureau's own storage and only reads.
- `chain/runtime/unsafe.CurrentRealm()` is used once, in `init`, to learn the
  realm's own package path for links.

## Known limitations

- **Sybil.** One person with two wallets can witness for themselves, and the
  Witness Pool makes solo play easy on purpose. Nothing of value depends on
  it.
- **Answers are computable by anyone.** By design (see above).
- **Clean Appeal after a reopen.** The flag is set when a file is approved
  on its first appeal counted since the last application or reopening, so a
  citizen who reopens and then wins at once gets it. `DESIGN_V2.md` defines
  the flag by the appeal number; whether a reopened file should be excluded
  is an open question for the owner.
- **No revocation or transfer of credentials.** By design.
- **Storage deposit.** Every recorded act locks a storage deposit from the
  signer (measured in `evidence/gas-results.md`). It is a chain mechanism,
  not a Bureau fee.
- **Adena tested with two wallets only, both ours.** They signed `Apply`,
  `Appeal` and `EnterClub` with Adena on Onyx on 2026-12-06 and 2026-12-07
  ([first run](../evidence/adena-run-onyx-1-20261206.md), row 16 of
  [`JUDGES.md`](../JUDGES.md)). Adena's result screen
  does not show the contract's reply, so an `ERROR:*` or `REJECTED:*` looks
  like a success there: players must read the result on the Bureau's pages or
  the website. `gnokey` signing is tested.
- **The grass season follows block time in UTC.** Winter is December,
  January and February (Definition D-5), whatever the player's hemisphere.
