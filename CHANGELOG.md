# Changelog

## Unreleased

No contract code changed: `scripts/onyx.sh source v2` still finds every file
identical to the source on chain, on Onyx and on mainnet.

### Deployed to mainnet (2026-12-14)

The Gnome Tavern rules changed on 2026-12-11: builds must be on gno.land
mainnet to be judged. The v2 set was deployed to `gnoland-1` from the testnet
deployer's key with `scripts/deploy-testnet.sh` (`CHAINID=gnoland-1`), from
commit `121fdba`, whose `gno/` tree is identical to the Onyx commit `3c618ff`.
permitcheck and Bureau v2 are live; Grass Club v2 is in the approval service's
review queue. The Witness Pool was seeded from the deployer: 5 offers in each
of the five open departments (JUDGES.md row M-7, 4.89 GNOT). Record:
`evidence/mainnet-deployment.md`. Cost so far 20.31 GNOT,
the same deposits as on Onyx. First mainnet game on 2026-12-15, with the
website and Adena: `B404-V2-GRASS-1` (JUDGES.md row M-8).

### Added

- `scripts/mainnet.sh`: runs `onyx.sh`, `check-dec14.sh` or `players.sh`
  against mainnet (sets `REMOTE` and `WEB`).
- `scripts/onyx.sh live <package>`: says whether a package is live; exit 3 when
  the chain has no such package yet, which `check-judges.sh` reports as PENDING.
- `JUDGES.md`: a mainnet section first (rows M-1 to M-6) and a table of both
  deployments. `check-judges.sh` reads `M-` rows. Output:
  `evidence/judges-check-2026-12-14.txt` (32 PASS, 0 FAIL, 3 PENDING).
- Website: a network switch in the header. It plays on mainnet by default and
  on Onyx (free) when picked, remembers the choice, and accepts `?net=onyx`.
  The wording about cost, the faucet and Adena follows the network. When the
  Grass Club cannot be reached (before it is live on mainnet), a player's file
  still loads and the club step says it is not open yet.

### Changed

- `JUDGES.md` row 13 passed on 2026-12-14 (block 1854907); on mainnet too
  (row M-4).
- `scripts/onyx.sh` and `check-dec14.sh` print gnoweb links from `WEB`.
- README, `docs/submission.md` and `docs/buidl-page.md` point to mainnet first;
  `buidl-page.md` has the two lines the organizers ask for.

### Added

- `scripts/onyx.sh`: reads pages, queries, transactions and the deployed source
  over the public RPC. It needs `bash`, `curl` and `awk`, and no key or Gno
  toolchain.
- `scripts/players.sh`: lists every address that has applied, what each solved,
  permits per type and the Witness Pool. Our own wallets go in
  `evidence/own-wallets.txt`. First output:
  `evidence/players-2026-12-07.txt`.
- `scripts/check-judges.sh`: runs the commands printed in `JUDGES.md` and
  compares them with the expected output. Output:
  `evidence/judges-check-2026-12-07.txt`.
- `scripts/check-dec14.sh`: checks that a scheduled department opened by itself.
- `docs/buidl-page.md`: the DoraHacks BUIDL fields, ready to paste.

### Changed

- `JUDGES.md`: a 2-minute quickstart, a "Who has played" section, and a command,
  expected output, link and result for every row. Row 13 is now the department
  that opens on 2026-12-14, and the new row 17 is the one that opens on
  2026-12-18. Local rows L-2 to L-6 are now L-1 to L-5, and the old L-1 is
  part of row 2.
- The demo video is linked at the top of the README, on the website and in
  `docs/submission.md`.
- `scripts/test.sh` ends with the number of tests passed and failed.
- `JUDGES.md`: the player numbers of 2026-12-12 next to those of 2026-12-07
  (`evidence/players-2026-12-12.txt`).
- `scripts/players.sh` prints the time of the block it read, because a public
  node can be hours behind the chain.
- Stale lines fixed: `docs/security.md` says Adena was tested with two
  wallets, `docs/buidl-page.md` no longer says "four departments are open",
  and `AGENTS.md` and `scripts/set-namespace.sh` say the repository uses the
  deployed namespace, not `bureau404dev`.

## v2.0.0 (2026-12-07): Bureau 404 v2 (DESIGN_V2), deployed to Onyx 2026-12-06

Deployed packages are immutable, so v2 is a new set of packages:
`gno.land/r/<ns>/bureau404/v2` (`gno/bureau2`, policy `V2`),
`gno.land/p/<ns>/permitcheck` (`gno/permitcheck`) and
`gno.land/r/<ns>/grassclub/v2` (`gno/grassclub2`). v1 (`gno/bureau`,
`gno/grassclub`) is byte-identical and stays live on Onyx. This replaces an
earlier v2 draft (a public witness pool of single offers, docket numbers, a
`late` department and `permitcheck.Check`), which was restarted from v1 to
follow `DESIGN_V2.md`.

### Added

- **Per-citizen puzzle.** `Apply` stores the application height; the Case
  Reference (e.g. `G-4719-8203`) is eight digits of
  `sha256(applicant|permit|height|PolicySalt)`, recomputed, never stored. The
  digits pick each citizen's rows in the schedules (`schedules.gno`), read
  through the laws, the Definitions (`definitions.gno`) and the Errata
  (`errata.gno`). Only Schedules A, B, L and R are printed on chain.
- **Six departments.** Touch Grass (conflict of laws), Have an Opinion
  (definitions and errata), Unemployed but Busy (block-height shifts and
  lunch), Fill Out Forms (a self-referential form), and two Loophole of the
  Week departments that open on fixed dates without any transaction:
  Procrastinate (2026-12-14 00:00 UTC) and Exit Visa (2026-12-18 01:00 UTC).
- **Special reasons** that teach the trick: `BORROWED_PAPERWORK`,
  `SUPERSEDED_FORM`, `UNCORRECTED_TEXT`, `PERSONAL_CHOICE`, `STALE_SHIFT`,
  `SELF_DOUBT`, `OFF_BY_ONE`; and precheck errors that record nothing:
  `OFFICE_CLOSED_FOR_LUNCH`, `TOO_EARLY`, `OFFICE_OPEN`, `NOT_YET_OPEN`,
  `PREREQUISITES_MISSING`, `POOL_EMPTY`.
- **Escalating notices** (`notices.gno`): tier 1 cites the law, tier 2 points
  to the law and the Gazette file, tier 3 names the digit and the schedule,
  never the answer. Computed at render time; no text is stored.
- **Witness Pool** (`pool.gno`): `OfferPoolWitness(permit, count)` (1 to 5
  offers, 5 open per witness and permit, 50 per pool), `RevokePoolWitness`,
  and the witness `POOL` in `Appeal` and `PreviewAppeal`. Answers are judged
  before the pool is touched; a claim scans at most 6 entries and skips the
  claimant's own offers. Credentials record the real witness and that it came
  from the pool.
- **`ReopenFile`**: an exhausted file reopens after 1,000 blocks with a new
  Case Reference.
- **Records**: First Ten per permit, Clean Appeal, a Hall of Records of 20,
  titles from Applicant to Minister Without Portfolio, badges.
- **Pages**: `start`, `laws/<id>`, `gazette`, `share/<credential>` (with an X
  share link the player clicks), `pool`, `records`, plus v1's routes. Source
  links use `<realm>$source&file=<file>`. Transaction links never prefill a
  form or a declaration.
- **`permitcheck`**: `Require`, `RequireAny`, `Count`, `Title`,
  `ParseCredentialID`, `DenialNotice`, taking `bureau.HasPermit` as a value.
- **Grass Club v2** gates through `permitcheck.Require` and shows each
  member's Bureau title.
- **Scripts**: `seed-pool.sh` (seed the Witness Pool, report in
  `evidence/seed-*.md`) and `timed-run.sh` (one fresh wallet, three
  transactions, wall time and cost). `rehearse-deploy.sh` and
  `rehearse-onyx.sh` now deploy, smoke-test, seed and time v2 (`VERSION=2`,
  the default); `rehearse-deploy.sh` takes `SEEDERS` and `TAG` to measure
  full pools.
- **Docs**: `docs/lawbook.md` (v2 laws with a worked example pinned by
  `TestLawbookWalkthrough`), `docs/integration.md` (10-line snippet,
  `permitcheck` API, The Opinion Column idea, realms that recognise Bureau
  papers), `docs/security.md` (v2 threats), `JUDGES.md` from the design's
  skeleton, README rewrite.
- **Website** (`web/`): a static front page in black, ash and white, with a
  logo (the 0 of 404 as an official seal with a gap, and a dot leaving through
  it). It explains the game in three steps and lets a player apply, appeal,
  enter the Grass Club and offer to be a witness with Adena. Laws, lists,
  notices and results are read from the v2 realm on Onyx; no game logic is
  copied and no answer is preselected. Checked in a browser at desktop, tablet
  and phone sizes with a stand-in for Adena, and connected to a real Adena
  wallet. It is hosted on Railway at
  https://playbureau404.up.railway.app, from `web/` on `main`
  (first published with GitHub Pages by `.github/workflows/pages.yml`).
- **Adena run on Onyx** (`evidence/adena-run-onyx-1-20261206.md`): one wallet signed
  `Apply`, `Appeal` and `EnterClub` with Adena, ending in `WELCOME`. The docs
  no longer say Adena is untested, and they say where to read the contract's
  reply, which Adena's result screen does not show.
- The website's advice for `BORROWED_PAPERWORK`, the reply to a form from the
  wrong row, now says what to check.
- **Demo video** (https://youtu.be/bFsBUmqyXok) and a GIF
  (`docs/demo.gif`) in the README, both recorded on Onyx with Adena.

### Changed

- `docs/demo-script.md` is no longer part of the repository.
- `PreviewAppeal` no longer judges answers: it runs the shared `precheck` and
  returns `READY_TO_FILE appeals_left_after=<n>` or the `ERROR`. The AGENTS.md
  invariant now says so.
- `scripts/deploy-testnet.sh` deploys the v2 set by default (permitcheck,
  then the Bureau, then the Club; `VERSION=1` for the v1 pair) with measured
  deposits and per-package gas.
- Script transactions offer 50,000,000 gas and a 50,000 ugnot fee by default
  (was 20,000,000 and 20,000 ugnot): an `Appeal` with `POOL` against full pools
  used 25,294,149 gas in the local rehearsal.
- `scripts/smoke-test.sh` (v2) solves each signer's answers from their Case
  Reference and `schedules.gno` as deployed, and checks that no Gazette-only
  answer appears on the lawbook or gazette pages.

### Measured (local, see `evidence/gas-results.md`)

- Uploads: permitcheck 13,617 bytes, Bureau v2 183,622 bytes, Grass Club v2
  16,661 bytes (21.39 GNOT of deposit at 100 ugnot/byte), the same with or
  without test files.
- One player, three transactions (Apply, Appeal with `POOL`, EnterClub):
  44,870,293 gas and 5,251 bytes against a seeded pool.

### Fixed

- The hosted demo (`deploy/demo/entrypoint.sh`) loads the v1 pair but called
  `smoke-test.sh` without `VERSION`, which now defaults to v2, so its seeding
  would have failed. It now passes `VERSION=1`; run locally, it seeded with
  all 43 checks.
- `docs/submission.md` still described and linked v1. It now has the v2 text,
  links, deployment transactions and checklist. The README now says that a
  script worked out the answers in the timed run, and that `gnokey` signing on
  Onyx is tested for v2 too.
- `scripts/seed-pool.sh` and `scripts/timed-run.sh` were committed without the
  executable bit, so `rehearse-deploy.sh` failed in CI ("Permission denied").
  Runs from a Windows drive in WSL ignore that bit and did not show it.

### Deployed

- 2026-12-06: permitcheck, Bureau v2 and Grass Club v2 are live on Onyx
  (`onyx-1`) from commit `3c618ff`, tests included: uploads at heights
  1,662,177, 1,662,304 and 1,662,497, each enabled by the approval service
  about 35 seconds after its block. Upload gas 20,400,897, 317,481,299 and
  26,555,662; storage exactly as measured locally (213,900 bytes). They cost
  the deployer 21.98 GNOT. Every file on chain is identical to the
  repository. Details in `evidence/testnet-deployment.md`.
- 2026-12-06: the three-wallet smoke test passed all 64 checks on Onyx
  (`evidence/smoke-v2-onyx-1-20261206T135844Z.md`): 24 transactions at
  heights 1,667,495 to 1,667,648, 251,873,684 gas, every hash re-read from
  the RPC. Charlie signed with a new key, `b404-charlie2`, because the
  password of `b404-charlie` is lost.
- 2026-12-06: the Witness Pool was seeded on Onyx
  (`evidence/seed-onyx-1-20261206T142910Z.md`): 24 of 24 checks, 15 offers
  in each of the four open pools, 264,627,983 gas.
- 2026-12-06: timed run on Onyx (`evidence/timed-run-onyx-1-20261206T144145Z.md`): a
  fresh wallet went from `Apply` to `WELCOME` in 28.459 s, typing its
  password three times; 44,227,520 gas and 5,266 bytes; the player spent
  0.6766 GNOT. Every v2 step of `docs/deployment.md` has now run on Onyx.

## 2026-11-27: testnet preparation

Onyx turned out to run the `inert` code submission policy (uploads are parked
until an approver enables them) and to restrict MsgRun to one address. The
deploy and smoke-test scripts would have failed there; this fixes them and
rehearses the real path locally. Still not deployed to a shared network.

### Added

- `scripts/rehearse-onyx.sh`: a local `gnoland` node with Onyx's VM params
  (inert policy, an approver played by the script, restricted
  `run_submitters`), funded with the documented budget; runs the deploy script
  three times (stopped while parked, resumed, nothing left) and the smoke
  test. Report in `evidence/rehearsal-onyx.md`; it measured the enable gas
  (Bureau 18.4M, Club 11.2M) and the deployer's remaining balance.
- CI builds `gnoland` and runs the Onyx rehearsal.

### Changed

- `scripts/deploy-testnet.sh` reads package status with `vm/qpkgmeta_json`,
  uploads the Grass Club only once the Bureau is live, waits up to
  `WAIT_LIVE` per package, exits 3 if still parked, and can be re-run to
  continue (live packages are skipped, parked ones waited for). It refuses
  paths owned by another address and checks the balance against what is left
  to pay, since the deposit is taken at enable time.
- `scripts/smoke-test.sh` refuses to start until both packages are live and
  skips its MsgRun steps (sending Bob's `opinion` application as a call) when
  the chain's `run_submitters` does not allow the signers.
- The hosted demo image always serves the packages under `bureau404dev`, so
  setting the repository's namespace for deployment does not change the
  demo's paths or its Railway healthcheck.
- Deployment docs and testnet evidence describe the parked-upload flow and
  the Onyx parameters checked on 2026-11-26.
- 2026-11-29: the namespace is now the deployer's address,
  `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6`, ready for the Onyx upload
  (`scripts/set-namespace.sh`). Unit tests (26) and the local end-to-end run
  (46 checks) pass under it. The hosted demo keeps `bureau404dev`.
- `scripts/smoke-test.sh`, when signing interactively, names the key before
  each password prompt (gnokey's own prompt was captured with the output, so
  the script looked frozen) and asks again, up to three times, after a wrong
  password, which sends nothing. Checked locally through a pseudo-terminal
  with a deliberately wrong first password: all 43 checks passed.
- `scripts/smoke-test.sh` retries its read-only queries (package status,
  `run_submitters`, `qeval`, `qrender`) up to three times. On 2026-11-30 about
  one Onyx status query in ten came back without data, which made the script
  stop with "unreadable … not live" and could have put a false FAIL in a
  report that the same keys cannot produce again. Transactions are not
  retried. If `run_submitters` stays unreadable the script stops before
  signing, instead of taking it for an open list. Tested through a local
  proxy that fails every other read query (20 failures injected, all 46
  checks passed; the previous script stopped at the first one) and one that
  refuses the param (stopped, no transaction sent).
- 2026-12-05: the smoke test's helpers moved to `scripts/smoke-lib.sh`,
  shared with `scripts/smoke-finish.sh`. A step whose password was refused
  three times is now reported as `NOT SENT: wrong password, 3 attempts`, and
  other client errors show gnokey's cause instead of `--= Error =--`.
- Added `scripts/smoke-finish.sh`, which completes a smoke test that stopped
  short on a shared chain (the same keys cannot run the scenario twice). It
  checks the chain is in the state such a run leaves, sends the five missing
  signatures and repeats the read-only checks. Rehearsed locally: replaying
  the 2026-12-04 Onyx run's password mistakes gave the same nine failures,
  the finishing run then passed all 21 checks, and a second attempt stopped
  before signing anything.

### Deployed

- 2026-11-29: both packages are live on Onyx (`onyx-1`) from commit
  `f3f94f3`: the Bureau at height 1,502,190 and the Grass Club at 1,502,266,
  each enabled by the approval service within minutes. They cost the deployer
  9.1866 GNOT (fees and storage deposits). Details in
  `evidence/testnet-deployment.md`.
- 2026-12-04: the three-wallet smoke test ran on Onyx and passed 32 of 41
  checks (`evidence/smoke-onyx-1-20261204T220047Z.md`). The nine failures
  come from passwords refused three times (four steps never sent) and checks
  that depended on them; every transaction that reached the chain returned
  the expected answer for the state it found, including one (Bob's club
  entry, height 1,629,497) whose reply was lost and which the script logged
  as an error.
- 2026-12-04: `scripts/smoke-finish.sh` on Onyx passed 19 of 21 checks
  (`evidence/smoke-finish-onyx-1-20261204T230939Z.md`): Alice's consent,
  Bob's approval (`B404-V1-GRASS-2`) and club entry at heights 1,629,826 to
  1,629,832, and all 16 read-only checks. Charlie's two steps were not sent
  (password refused). Every step of the scenario has now run on Onyx except
  Charlie's three signatures.

## 2026-11-26

Initial implementation of the hackathon MVP. Not yet deployed to a shared
network.

### Added

- Bureau realm `gno.land/r/<ns>/bureau404/v1`: three departments and permits
  (`grass`, `opinion`, `busy`), fixed V1 laws, `Apply`, `AuthorizeWitness`,
  `RevokeWitness`, `Appeal`, read-only queries including the free
  `PreviewAppeal`, and Markdown pages (home, departments, permits, lawbook,
  citizen files, notices, certificate verification, archive, help, 404).
- Grass Club realm `gno.land/r/<ns>/grassclub/v1`: entry gated by
  `bureau.HasPermit` for the signer, idempotent membership, paged roster.
- Unit tests T01 to T25 plus `PreviewAppeal` parity (26 tests).
- Scripts: `test.sh`, `local.sh`, `local-e2e.sh` (three wallets, hostile relay
  realm, gnoweb checks), `smoke-test.sh`, `deploy-testnet.sh` (dry run by
  default, explicit chain-ID confirmation), `rehearse-deploy.sh`,
  `set-namespace.sh`.
- CI workflow building the pinned toolchain and running all of the above.
- Documentation and measured evidence.

### Changed during development

- Replaced the first state layout (one AVL tree per index, one struct per
  record) with B+tree indexes, paged outcome rows, consents stored in the
  witness's file and credentials folded into the application, after measuring
  2.8 to 9.2 KB of storage per action. Typical costs are now 0.2 KB per
  rejected appeal, 0.8 KB per approval, 2.5 KB per new application.
- Removed the Department column from the home table so it fits gnoweb's
  content width.
