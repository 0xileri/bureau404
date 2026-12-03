# Changelog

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

### Deployed

- 2026-11-29: both packages are live on Onyx (`onyx-1`) from commit
  `f3f94f3`: the Bureau at height 1,502,190 and the Grass Club at 1,502,266,
  each enabled by the approval service within minutes. They cost the deployer
  9.1866 GNOT (fees and storage deposits). Details in
  `evidence/testnet-deployment.md`. The smoke test on Onyx is still to run.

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
