# JUDGES.md - every claim, checkable

Network: Onyx (`onyx-1`), RPC `https://rpc.onyx.testnets.gno.land:443`, web
`https://onyx.testnets.gno.land`. A transaction opens at
`https://rpc.onyx.testnets.gno.land/tx?hash=0x<hex hash>`.

Bureau v2: <https://onyx.testnets.gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2>
Grass Club v2: <https://onyx.testnets.gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/grassclub/v2>
permitcheck: <https://onyx.testnets.gno.land/p/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/permitcheck>
Source commit: `3c618ff7990c492cc9a36b7318da5a579a982ad6`

v2 is live on Onyx since 2026-12-06 ([`evidence/testnet-deployment.md`](evidence/testnet-deployment.md)).
The three-wallet smoke test passed all 64 checks on Onyx on 2026-12-06
([`evidence/smoke-v2-onyx-1-20261206T135844Z.md`](evidence/smoke-v2-onyx-1-20261206T135844Z.md), step numbers below), and the Witness Pool was
seeded with 15 offers for each open permit
([`evidence/seed-onyx-1-20261206T142910Z.md`](evidence/seed-onyx-1-20261206T142910Z.md)), and a fresh wallet
went from its first rejection to `WELCOME` in 28.459 s
([`evidence/timed-run-onyx-1-20261206T144145Z.md`](evidence/timed-run-onyx-1-20261206T144145Z.md)).
v1 is live on Onyx since 2026-11-29, and its rows carry real transaction
hashes from [`evidence/`](evidence/). Namespace (the deployer's address),
written `<ns>` below: `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6`. The v2
paths are `gno.land/r/<ns>/bureau404/v2`, `gno.land/r/<ns>/grassclub/v2` and
`gno.land/p/<ns>/permitcheck`.

## Try it in 60 seconds (one wallet)

1. Install [Adena](https://adena.app), switch to `onyx-1` (if it is not
   listed, add a custom network: chain ID `onyx-1`, RPC
   `https://rpc.onyx.testnets.gno.land:443`), and get test GNOT at
   <https://faucet.gno.land>.
2. Open [`bureau404/v2:start`](https://onyx.testnets.gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2:start)
   and follow the three links. Or play the same steps on the website:
   <https://0xileri.github.io/bureau404/>.

Adena's own result screen says only whether the transaction succeeded, not
what the contract answered. Read the answer on your `:citizen/<address>` page
(the website shows it for you).

What you should see (the flow of `DESIGN_V2.md` section 6.1):

| t | You | Expected |
|---|---|---|
| 0 s | Open the Bureau v2 home page | The Start here box |
| 5 s | Click **Apply: Permit to Touch Grass** and sign | `REJECTED:PRIOR_REJECTION_REQUIRED notice=<n> case=G-xxxx-xxxx appeals_left=8` |
| 15 s | Open the linked `:notice/<n>` | Cites G-01, prints your Case Reference, points to G-02 and G-03 |
| 25 s | Open `:laws/grass` | G-02 says Schedule A; G-06 (Winter Filing Season) says Schedule B; §4 says the higher law wins |
| 40 s | Click **Appeal via the Witness Pool**, type Schedule B against your first digit and Schedule L against your second, sign | `APPROVED:B404-V2-GRASS-<k> notice=<m>` |
| 50 s | Click **Enter the Grass Club** and sign | `WELCOME` |
| 55 s | Open `:share/B404-V2-GRASS-<k>` | A certificate and an X share link |

The links never fill in the form or the declaration: you type those.
`PreviewAppeal` (free, through `vm/qeval`) tells you whether an appeal can be
filed right now, not whether your answers are right. A worked example for a
fixed test address is in [`docs/lawbook.md`](docs/lawbook.md).

## Claims: v2

| # | Claim | How to check (command or URL) | Expected | Evidence (tx / link) |
|---:|---|---|---|---|
| 1 | Deployed and live on Onyx | open `<v2 realm>` | home renders, "Now serving notice #" | uploads `OgnU3usXjJUVNALp/6qT55qz+39Y+CEta8l0AjcNJsQ=` (permitcheck, height 1,662,177), `bziNfF/rPLd4F2sfKTnGP3t8EjpakzsBVGhfnUpjzKQ=` (Bureau v2, 1,662,304), `hMxLcLITEKwnG5Ytbm3OpOwUB3TH5xyRPMda1h+8Afk=` (Grass Club v2, 1,662,497); all `live` ([`evidence/testnet-deployment.md`](evidence/testnet-deployment.md)) |
| 2 | Code is public and tested | `scripts/test.sh` | fmt ok, lint ok, 120 passed 0 failed | [`evidence/test-run.log`](evidence/test-run.log) |
| 3 | Every player gets different answers | open `:citizen/<addr A>` and `:citizen/<addr B>` after both apply | different Case References | Onyx: Alice `G-1244-4800` (notice 1), Bob `G-4911-1763` (notice 2), smoke steps 1 to 4; locally `TestTwoCitizensDiffer` |
| 4 | Copying another player's answer fails | Appeal with B's form from A | `REJECTED:BORROWED_PAPERWORK` | Onyx: Alice filed Bob's answers, tx `oI+jYp/AwiWpy/o6NE1pX7xZcJpmh+tWY/G7XKl3GNU=` (height 1,667,582, smoke step 13); locally `TestBorrowedPaperwork` |
| 5 | Solvable from source alone | read `:laws/grass` and the Source tab | answers derivable; see the [`docs/lawbook.md`](docs/lawbook.md) walkthrough | `TestLawbookWalkthrough` pins the walkthrough |
| 6 | Solo play with one wallet | `Apply`, then `Appeal(..., "POOL")` | `APPROVED:B404-V2-GRASS-<k>` | Onyx: Alice `APPROVED:B404-V2-GRASS-1` with a stranger's pool offer, tx `HNTVgLXmhRdjXzOLbuaYTqbZJwfGiGqCkoacLw9ME6I=` (height 1,667,586, smoke step 15); a fresh wallet in the timed run: `APPROVED:B404-V2-GRASS-3`, tx `eNHSiLLiIFmBxt9gRdMwYHHyHl8pme7fF1SHDfyERb8=` (height 1,668,181, [`evidence/timed-run-onyx-1-20261206T144145Z.md`](evidence/timed-run-onyx-1-20261206T144145Z.md)) |
| 7 | Wrong answers never use a pool offer | `gnokey query vm/qeval -remote https://rpc.onyx.testnets.gno.land:443 -data '<path>.PoolSize("grass")'` before and after a wrong appeal | same number | Onyx: pool 2 before and after three wrong appeals (smoke steps 8 to 14, heights 1,667,577 to 1,667,582), 1 after the approval (step 16); locally `TestPoolWrongAnswerDoesNotConsume` |
| 8 | Preview is not an oracle | `qeval` `PreviewAppeal` with a wrong answer | `READY_TO_FILE appeals_left_after=<n>` | Onyx: smoke step 10 (`READY_TO_FILE appeals_left_after=7` for wrong answers); `TestPreviewDoesNotJudgeAnswers` |
| 9 | No admin | search the source for owner or admin checks | none exist | `gno/bureau2/`, identical to the [source on chain](https://onyx.testnets.gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2$source) |
| 10 | Relayed calls refused | `scripts/local-e2e.sh` (hostile realm) | `ERROR:USER_SIGNATURE_REQUIRED` | [`evidence/local-e2e-v2-report.md`](evidence/local-e2e-v2-report.md) |
| 11 | Another realm checks credentials | `EnterClub` on `grassclub/v2` with and without a permit | `WELCOME` / `DENIED:GRASS_PERMIT_REQUIRED` | Onyx: `WELCOME` tx `X8idIJyfIfPIj79DTq5n2nNjHltq6d5Bzyhz8IRIJcs=` (height 1,667,596, step 19); `DENIED:GRASS_PERMIT_REQUIRED` tx `SKrSeUJ7VCLpb0F2rNkjLDA3LqA5H3pHQFTGUd+Xcro=` (height 1,667,509, step 5); locally `TestClubV2WelcomeWithPermit`, `TestClubV2DeniedWithout` |
| 12 | permitcheck is reusable | `cd gno && gno test ./permitcheck` | `ok` | [`evidence/test-run.log`](evidence/test-run.log) |
| 13 | A new department opens without an admin | open `:permit/exit` before and after 2026-12-18 01:00 UTC | countdown, then open | before: on 2026-12-06 the Onyx page shows "Opens at 2026-12-18 01:00 UTC"; after: fill after 2026-12-18; locally `TestWeeklyNotYetOpen` |
| 14 | Timed live run | `scripts/timed-run.sh` (one fresh wallet, three transactions) | wall time from the first signature to `WELCOME` | Onyx, 2026-12-06: **28.459 s**, typing the password at each signature (Apply 8.456 s, solving 3.132 s, Appeal 10.280 s, EnterClub 6.591 s); txs `kJ2rUdIL6nhF2ktIgBtQWaDBchfoG/KCYB10l1F1wUg=`, `eNHSiLLiIFmBxt9gRdMwYHHyHl8pme7fF1SHDfyERb8=` (`APPROVED:B404-V2-GRASS-3`), `kRfeNPykOATSaAAxdWyQvrTkDIFDFIN6rCLNHwCtOS0=` (`WELCOME`), heights 1,668,177 to 1,668,183 ([`evidence/timed-run-onyx-1-20261206T144145Z.md`](evidence/timed-run-onyx-1-20261206T144145Z.md)). Local rehearsals, scripted signing: 1.968 s on gnodev ([`evidence/rehearsal-timed-run-v2.md`](evidence/rehearsal-timed-run-v2.md)), 14.602 s on a gnoland node with Onyx's rules ([`evidence/rehearsal-onyx-timed-run-v2.md`](evidence/rehearsal-onyx-timed-run-v2.md)) |
| 15 | Cost per player | [`evidence/gas-results.md`](evidence/gas-results.md) | Onyx: 44,227,520 gas and 5,266 bytes (0.5266 GNOT of deposit) plus 3 fees of 0.05 GNOT: the player spent 0.6766 GNOT | Local: the three transactions used 44,870,293 gas and added 5,251 bytes (0.53 GNOT of deposit at 100 ugnot/byte), plus the fee offered per transaction |
| 16 | Playable with a browser wallet | play the three steps with Adena | `REJECTED:...`, `APPROVED:...`, `WELCOME` | Onyx, 2026-12-06: `U2df6Mf1H1qbv0sVwE4zhsrnCZeku6U86Z6PejuzGGI=` (height 1,674,908), `nx+xI307yynICwTZyjvE27rDDG2W4UujYKaXBOevSH0=` (`APPROVED:B404-V2-GRASS-4`, 1,675,240), `NLq9Ucz8+lcNffpH/fyhtEHX8f+zJaSE5scSePDbYI0=` (`WELCOME`, 1,675,244) ([`evidence/adena-run-onyx-1-20261206.md`](evidence/adena-run-onyx-1-20261206.md)) |

## Claims: v1, live on Onyx

| # | Claim | Check (command or URL) | Expected | Evidence |
|---:|---|---|---|---|
| V1-1 | The Bureau v1 realm is deployed and live | <https://onyx.testnets.gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1> | Heading "BUREAU 404" and "Permission denied. Find the loophole." | Upload tx [`f5f0d6e1…cff3`](https://rpc.onyx.testnets.gno.land/tx?hash=0xf5f0d6e1fcc2148f73456c6ec6c29020638af77ee9ff9d07a71e60711d6ecff3), height 1,502,190, commit `f3f94f3` |
| V1-2 | The Grass Club v1 realm is deployed and live | <https://onyx.testnets.gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/grassclub/v1> | Page "The Grass Club", members table | Upload tx [`f58fe78f…912f`](https://rpc.onyx.testnets.gno.land/tx?hash=0xf58fe78fbaf75dc64baa01cb8f697123108907d03d59827c2a908bef6855912f), height 1,502,266 |
| V1-3 | A first application is always rejected, and the rejection is a committed record | Alice's `Apply("grass")` | `REJECTED:PRIOR_REJECTION_REQUIRED notice=1 appeals_left=8` | tx [`409708ab…8e1c`](https://rpc.onyx.testnets.gno.land/tx?hash=0x409708ab92f95f030b0366e938dd41c73b99b0ed4626b31f907be4375ca28e1c), height 1,628,657 |
| V1-4 | A wrong form is rejected with its own reason and law | Alice's `Appeal("grass", "FORM-1", "OUTDOORS", "")` | `REJECTED:WRONG_FORM notice=3 appeals_left=7` | tx [`9c6d1797…0804`](https://rpc.onyx.testnets.gno.land/tx?hash=0x9c6d1797e71039b99b11e099d4d9e60c363c6093a692ff4884e0955282c70804), height 1,628,997 |
| V1-5 | A wrong declaration is rejected with its own reason | Alice's `Appeal("grass", "FORM-404", "INDOORS", "")` | `REJECTED:WRONG_DECLARATION notice=4 appeals_left=6` | tx [`6545d4a0…b829`](https://rpc.onyx.testnets.gno.land/tx?hash=0x6545d4a0883cdcbcbf32ee92f1c126d0708f644bcba6494101a035a32bebb829), height 1,629,005 |
| V1-6 | Naming a witness who did not consent is not enough | Alice's appeal naming Bob before he signed | `REJECTED:NO_WITNESS_CONSENT notice=5 appeals_left=5` | tx [`88833dcc…49db`](https://rpc.onyx.testnets.gno.land/tx?hash=0x88833dcca2ce2d1a9c06b91083814f01f6fadf7044e57edbab94e5d23acb49db), height 1,629,024 |
| V1-7 | Consent is explicit and revocable until used | Bob's `AuthorizeWitness`, then `RevokeWitness`, then Alice's appeal | `AUTHORIZED ... slots_left=19`, `REVOKED ...`, then `REJECTED:WITNESS_CONSENT_REVOKED notice=6` | txs [`2fa8a585…ffc1`](https://rpc.onyx.testnets.gno.land/tx?hash=0x2fa8a5859671f58ed0da541aa41e24315df0545bbf708c5d6c2d3ba82243ffc1) (1,629,282), [`18746079…c40b`](https://rpc.onyx.testnets.gno.land/tx?hash=0x18746079ca457da3aea6be8c5741ed8d78d26290ac371359ab4202761e02c40b) (1,629,283), [`217722e9…a617`](https://rpc.onyx.testnets.gno.land/tx?hash=0x217722e9c869be077c18eb1bf647bdbc8f409bf43b183e2cc12427267e1aa617) (1,629,305) |
| V1-8 | A conforming appeal is approved by the contract itself | Alice's appeal after Bob re-authorized | `APPROVED:B404-V1-GRASS-1 notice=7` | tx [`6db3cfc4…2cbf`](https://rpc.onyx.testnets.gno.land/tx?hash=0x6db3cfc442eac21e28c9fa55876f9acaf2c6627a962a7106f49a7657db7f2cbf), height 1,629,356 |
| V1-9 | One credential per citizen; a used consent cannot be revoked | Alice appeals again; Bob tries to revoke | `ALREADY_ISSUED:B404-V1-GRASS-1`; `ERROR:CONSENT_ALREADY_USED` | txs [`1175b030…2b5b`](https://rpc.onyx.testnets.gno.land/tx?hash=0x1175b03081eca3585e031e01f59b70646fa7e02071de6f942682a8f7bb712b5b) (1,629,357), [`97e5d5a0…9078`](https://rpc.onyx.testnets.gno.land/tx?hash=0x97e5d5a0f3e415d5b6d8f925823f3668039d0c093aa181a576582734992c9078) (1,629,360) |
| V1-10 | Another realm recognizes the credential in the same transaction | Alice's `EnterClub()`; Bob's before his permit | `WELCOME`; `DENIED:GRASS_PERMIT_REQUIRED` | txs [`a0d54229…9abc`](https://rpc.onyx.testnets.gno.land/tx?hash=0xa0d5422912a3e7c8312aff8b5e09c90fe2aaeceaa4bef6dfec03ab22798d9abc) (1,629,363), [`2af5751a…64f8`](https://rpc.onyx.testnets.gno.land/tx?hash=0x2af5751aa2e897d290d8e726d1fc94ec85225280f014b476b8006e07616364f8) (1,629,469) |
| V1-11 | Witnessing is mutual: the approved Alice vouches for Bob | Alice's `AuthorizeWitness` for Bob, Bob's appeal, Bob's `EnterClub()` | `AUTHORIZED ...`, `APPROVED:B404-V1-GRASS-2 notice=10`, `WELCOME` | txs [`dd170b02…25b2`](https://rpc.onyx.testnets.gno.land/tx?hash=0xdd170b026ba11db9cb6e3489cbb002d0a39435d7360a3834e339ebcc17a025b2) (1,629,826), [`d6f902a8…2d74`](https://rpc.onyx.testnets.gno.land/tx?hash=0xd6f902a8db20abaa986f61675c71c8dc321a0d5f798edae934ffde819eb82d74) (1,629,829), [`153bb3f4…94f6`](https://rpc.onyx.testnets.gno.land/tx?hash=0x153bb3f46b168bc986e7c2b01d770c89ded45c5852c376814d7896108dd994f6) (1,629,832) |
| V1-12 | Credentials are publicly verifiable | <https://onyx.testnets.gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1:verify/B404-V1-GRASS-1> | `Status: VALID`, `Holder: g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6` | Smoke check 37 |
| V1-13 | Anyone can query the register for free | `gnokey query vm/qeval -remote https://rpc.onyx.testnets.gno.land:443 -data 'gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1.HasPermit("g1dth5r25z8nlskdl27yvd52gvhn6p0vczulh2lg","grass")'` | `(true bool)` | Finishing run, check 7 |
| V1-14 | Forged IDs are not on file | <https://onyx.testnets.gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1:verify/B404-V1-GRASS-999999> | `Status: NOT FOUND` | Smoke check 38 |
| V1-15 | Every rejection is in a public archive | <https://onyx.testnets.gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1:archive> | "Archive of Notices", newest first | Smoke check 40 |

Full tables: [`evidence/smoke-onyx-1-20261204T220047Z.md`](evidence/smoke-onyx-1-20261204T220047Z.md)
(32 of 41 checks passed; the notes under it trace all nine failures to
passwords refused before signing, not to the realms) and
[`evidence/smoke-finish-onyx-1-20261204T230939Z.md`](evidence/smoke-finish-onyx-1-20261204T230939Z.md)
(19 of 21; Charlie's two steps were not sent). Deployment record:
[`evidence/testnet-deployment.md`](evidence/testnet-deployment.md).

## Claims you can check without a wallet

| # | Claim | Command | Expected | Evidence |
|---:|---|---|---|---|
| L-1 | Format, lint and unit tests pass for all five packages | `scripts/test.sh` (Gno `v1.8.0-rc.1`, commit `fc79041f4`) | `ok` for `bureau`, `bureau2`, `grassclub`, `grassclub2`, `permitcheck` | 25, 84, 1, 4 and 6 test functions; CI runs the same script |
| L-2 | The pool rules are tested: bounds, solo approval, skipping your own offers, an empty pool, revoking | `cd gno && gno test -v -run TestPool ./bureau2` | `PASS` | `gno/bureau2/pool_test.gno` |
| L-3 | The puzzle is tested: per-citizen digits, every department's rule and detector, the fixed points of Schedule W | `cd gno && gno test -v -run 'TestCase|TestGrass|TestOpinion|TestBusy|TestForms|TestProcrastinate|TestExit' ./bureau2` | `PASS` | `gno/bureau2/case_test.gno`, `rules_test.gno`, `actions_test.gno` |
| L-4 | Failed calls change nothing | Tests compare a full state dump before and after every `ERROR:` | `PASS` | `expectUnchanged` in `gno/bureau2/helpers_test.gno` |
| L-5 | The whole game runs on a real chain | `scripts/local-e2e.sh` | v1: all 46 checks; v2: all 73 checks | [`evidence/local-e2e-v2-report.md`](evidence/local-e2e-v2-report.md) |
| L-6 | Deployment, smoke test, seeding and the timed run work under Onyx's rules (parked uploads, an approver, restricted MsgRun) | `scripts/rehearse-onyx.sh` | every step passes | [`evidence/rehearsal-onyx-v2.md`](evidence/rehearsal-onyx-v2.md) |

## Known limitations

- Each approval with `POOL` uses one offer; once a pool is empty,
  `Appeal(..., "POOL")` answers `ERROR:POOL_EMPTY` (which records nothing)
  until approved citizens offer more.
- Addresses are not people. One person with two wallets can witness for
  themselves, and the pool makes solo play easy on purpose. Do not use these
  permits where Sybil resistance matters.
- Anyone can compute anyone's answers: the salt, addresses and heights are
  public. Copying someone else's answer still fails (`BORROWED_PAPERWORK`).
- Onyx lets only one address send MsgRun, so on Onyx every action is a single
  call (the MsgRun path is covered on local chains).
- In the v1 smoke test, Charlie's three signatures were never sent (his key's
  password was refused); everything else ran.
- The permits are fiction and confer no rights.
