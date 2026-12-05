# Changelog

## Unreleased (2026-12-05): Bureau 404 v2, not deployed

Deployed packages are immutable, so v2 is a new realm,
`bureau404/v2` (`gno/bureau2`, policy `V2`). v1 is unchanged and stays live.

### Added

- Witness pool (solo play). `OfferPublicWitness(permitID)` leaves one open,
  single-use consent in the permit's pool; any other rejected citizen claims
  the oldest one by appealing with the witness `POOL`. One open offer per
  citizen per permit, at most 20 per permit, withdrawable with
  `RevokePublicWitness` until used. An open offer holds one of the witness's
  20 slots, and the claim is recorded as a used consent in the witness's file.
  A pool with no offer from someone else gives `REJECTED:WITNESS_POOL_EMPTY`
  (law X-04), or `SELF_WITNESS` when only the appellant's own offer is open.
  `PreviewAppeal` resolves `POOL` the same way. New queries `GetPoolSize` and
  `HasOpenOffer`. Home, permit, citizen, lawbook (§8) and help pages show
  the pool. Tests P01-P06 in `gno/bureau2/pool_test.gno`.
- A real loophole puzzle. The lawbook and hints no longer print any answer.
  Each citizen's form and declaration come from their docket number
  (sha256 of salt, permit and address, mod 10000) through Schedules A and B,
  eight entries each per department. The rule, the Clerk's Reckoning, is
  written only in `rules.gno`; the lawbook points there (General provision
  §10). Docket numbers are printed on citizen files and notices, and
  `GetDocket` returns them. Wrong-form and wrong-declaration notices carry a
  Clerk's note that escalates with the appeal number: the law, then where the
  Reckoning is kept, then the arithmetic. `PreviewAppeal` stays free and the
  limit stays at 8 appeals.
- A fourth department, the Department of Punctuality, issuing the Permit to
  Be Fashionably Late (`late`). Its law L-06 contradicts L-03 (declare the
  next Schedule B entry), and General provision §9 says the later-numbered
  law prevails. Tests Z01-Z05 in `gno/bureau2/puzzle_test.gno`.
- `gno.land/p/<ns>/permitcheck` (`gno/permitcheck`), a pure package with
  `Check(lookup, isUser, holder, permitID)`. A `/p/` package cannot import a
  realm, so the caller passes the Bureau's own `HasPermit`. Unit tests in
  `permitcheck_test.gno`.
- Grass Club v2 (`grassclub/v2`, `gno/grassclub2`) gates on Bureau v2
  through `permitcheck`; its tests solve the puzzle from the copied schedules.
  `docs/integration.md` opens with the 10-line snippet.
- `JUDGES.md`: every claim with the command or URL to check it, the
  expected output and the evidence. v1 rows link the real Onyx transactions
  (hex hashes converted from `evidence/`, two re-checked against the RPC);
  v2 rows and the timed live run say "fill after deploy" / "not run yet".
- README rewritten for a two-minute read: pitch, screenshot placeholder,
  "Try it in 60 seconds", three checkable numbers, how it works, versions,
  honest limitations (the "Complete" status line is gone).
  `docs/demo-script.md` is now a 75-second v2 video script.

### Changed

- `scripts/set-namespace.sh` also rewrites `/p/<ns>/` paths and `JUDGES.md`.

## Unreleased (2026-11-27): testnet preparation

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
