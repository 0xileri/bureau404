# Testnet deployment

**Status: not deployed yet.** No package of this repository has been sent to a
shared network. No transaction hash, address or URL in this repository refers
to a testnet deployment.

What has been verified instead, on local chains built from the exact commit
Onyx runs:

- unit tests: [`test-run.log`](test-run.log), summary in [`test-results.md`](test-results.md);
- three-wallet scenario on a fresh local chain, including a hostile relay
  realm and gnoweb page checks: [`local-e2e-report.md`](local-e2e-report.md);
- the actual deployment script against an empty local chain, followed by the
  smoke test against those packages: [`rehearsal-deploy.md`](rehearsal-deploy.md),
  [`rehearsal-smoke.md`](rehearsal-smoke.md);
- the same on a local `gnoland` node with Onyx's submission rules (parked
  uploads, an approver, restricted MsgRun), including a deploy run that stops
  while parked and resumes: [`rehearsal-onyx.md`](rehearsal-onyx.md),
  [`rehearsal-onyx-smoke.md`](rehearsal-onyx-smoke.md).

Target network, as checked on 2026-11-26 (rules re-checked 2026-11-26 14:15 UTC):

| | |
|---|---|
| Chain ID | `onyx-1` (RPC `/status` reported `"network": "onyx-1"`, height 1,424,960 at 2026-11-26T11:07:51Z) |
| RPC | `https://rpc.onyx.testnets.gno.land:443` (also `https://rpc.latest.testnets.gno.land:443`) |
| Version | `v1.8.0-rc.1` since height 1,203,400 (onyx `UPGRADES.md`) |
| Gas price | 1 ugnot per 1,000 gas (`auth/gasprice`) |
| Storage price | 100 ugnot per byte (`params/vm:p:storage_price`) |
| Dependencies | `gno.land/p/nt/bptree/v0`, `avl/v0`, `ufmt/v0`, `uassert/v0`, `urequire/v0`, `testutils/v0` all present (`vm/qfile`); `bptree/v0` reported `live` by `vm/qpkgmeta_json` |
| Code submission | `params/vm:p:code_submission_policy` = `inert`: uploads are parked until one of the 7 addresses in `pkg_approvers` enables them; no `inert_submission_charge`; `default_deposit` 100 GNOT (the ceiling when no `-max-deposit` is given) |
| Approval service | <https://gpas.onyx.testnets.gno.land> ("Packages that pass the checks are enabled automatically"); at 14:15 UTC it listed a package passed at 13:24 and "enabling at" 14:24, and 25 packages "in review queue" |
| MsgRun | `params/vm:p:run_submitters` lists one address, so other wallets cannot send MsgRun |
| CLA | `r/sys/cla`: "CLA enforcement is currently DISABLED" |
| Web | <https://onyx.testnets.gno.land> (`latest.testnets.gno.land` redirects there) |

To deploy, follow [`docs/deployment.md`](../docs/deployment.md). The deploy
script writes `deploy-<chain>-<time>.md` and the smoke test writes
`smoke-<chain>-<time>.md` in this folder; copy the package paths, heights and
transaction hashes into the table below.

| Item | Value |
|---|---|
| Bureau package path | TBD |
| Bureau deploy tx / height | TBD |
| Grass Club package path | TBD |
| Grass Club deploy tx / height | TBD |
| Source commit | TBD |
| Public Bureau page | TBD |
| Public Grass Club page | TBD |
| Smoke test report | TBD |
