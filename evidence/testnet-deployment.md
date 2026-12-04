# Testnet deployment

**Status: deployed to Onyx (`onyx-1`) on 2026-11-29.** Both packages were
uploaded from commit `f3f94f3`, enabled by Onyx's approval service within a
few minutes, and render on the public web. The deploy script's own record is
[`deploy-onyx-1-20261129T144455Z.md`](deploy-onyx-1-20261129T144455Z.md).

The three-wallet smoke test ran on Onyx on 2026-12-04 in two parts. The
first run passed 32 of 41 checks: all nine failures trace back to passwords
refused three times (four steps never sent, five checks depending on them).
The same keys cannot run the scenario twice, so `scripts/smoke-finish.sh`
then sent what was missing and passed 19 of 21 checks: Alice's consent,
Bob's approval (`B404-V1-GRASS-2`) and club entry, and every read-only
check. Every step of the scenario has now run on Onyx with the expected
result except Charlie's three signatures, never sent because the password
for `b404-charlie` was refused each time. Every transaction that reached the
chain returned the answer the rules give.

| Item | Value |
|---|---|
| Bureau package path | `gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1` |
| Bureau upload | tx `9fDW4fzCFI9zRWxuxsKQIGOK937p/50Hpx5gcR1uz/M=` (hex `f5f0d6e1fcc2148f73456c6ec6c29020638af77ee9ff9d07a71e60711d6ecff3`), height 1,502,190, gas used 129,875,005; live at 14:48:16 UTC |
| Grass Club package path | `gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/grassclub/v1` |
| Grass Club upload | tx `9Y/nj7r3XcZLqgHLj2lxIxCJB9A9WYJ8KpCL72hVkS8=` (hex `f58fe78fbaf75dc64baa01cb8f697123108907d03d59827c2a908bef6855912f`), height 1,502,266, gas used 16,321,743; live at 14:52:53 UTC |
| Source commit | `f3f94f30a9bf6972471b157c748647f7d04684f9` |
| Deployer | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6` |
| Cost | 9.1866 GNOT: two upload fees of 0.21 GNOT, and storage deposits of 7.3796 GNOT (Bureau) and 1.387 GNOT (Grass Club) taken when each was enabled; balance 100 → 90.8134 GNOT |
| Public Bureau page | <https://onyx.testnets.gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1> |
| Public Grass Club page | <https://onyx.testnets.gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/grassclub/v1> |
| Smoke test report | [`smoke-onyx-1-20261204T220047Z.md`](smoke-onyx-1-20261204T220047Z.md): 32 of 41 checks passed (heights 1,628,657 to 1,629,497); the notes under its table explain each failure. Finishing run [`smoke-finish-onyx-1-20261204T230939Z.md`](smoke-finish-onyx-1-20261204T230939Z.md): 19 of 21 checks passed (heights 1,629,826 to 1,629,832); Charlie's two steps were not sent |

The heights and gas figures were re-read from the Onyx RPC (`/tx?hash=`), and
the package status from `vm/qpkgmeta_json` (`"status":"live"` for both).

Verified before the deployment, on local chains built from the exact commit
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

To deploy again (for example after a testnet reset), follow
[`docs/deployment.md`](../docs/deployment.md). The deploy script writes
`deploy-<chain>-<time>.md` and the smoke test writes `smoke-<chain>-<time>.md`
in this folder; copy the package paths, heights and transaction hashes into
the table at the top.
