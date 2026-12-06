# Testnet deployment

## v2 (2026-12-06)

**Status: deployed to Onyx (`onyx-1`) on 2026-12-06; the three-wallet smoke
test passed all 64 checks, the Witness Pool was seeded (15 offers in each of
the four open pools) and the timed run passed the same day.** The three v2 packages were uploaded from
commit `3c618ff`, tests included, one after the other. Onyx parked each upload
(policy `inert`) and its approval service enabled each one about 35 seconds
after the upload's block. The deploy script's own record is
[`deploy-onyx-1-20261206T083213Z.md`](deploy-onyx-1-20261206T083213Z.md).

| Item | Value |
|---|---|
| permitcheck package path | `gno.land/p/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/permitcheck` |
| permitcheck upload | tx `OgnU3usXjJUVNALp/6qT55qz+39Y+CEta8l0AjcNJsQ=` (hex `3a09d4deeb178c95153402e9ffaa93e79ab3fb7f58f8212d6bc97402370d26c4`), height 1,662,177 (block time 08:32:25 UTC), gas used 20,400,897 of 35,000,000; live at 08:32:59 UTC |
| Bureau v2 package path | `gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2` |
| Bureau v2 upload | tx `bziNfF/rPLd4F2sfKTnGP3t8EjpakzsBVGhfnUpjzKQ=` (hex `6f388d7c5feb3cb778176b1f2939c63f7b7c123a5a933b0154685f9d4a63cca4`), height 1,662,304 (block time 08:40:15 UTC), gas used 317,481,299 of 500,000,000; live at 08:40:49 UTC |
| Grass Club v2 package path | `gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/grassclub/v2` |
| Grass Club v2 upload | tx `hMxLcLITEKwnG5Ytbm3OpOwUB3TH5xyRPMda1h+8Afk=` (hex `84cc4b70b21310ac271b962d6e6dcea4ec140774c7e71c913cc75ad61fbc01f9`), height 1,662,497 (block time 08:52:21 UTC), gas used 26,555,662 of 55,000,000; live at 08:52:56 UTC |
| Source commit | `3c618ff7990c492cc9a36b7318da5a579a982ad6` |
| Deployer | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6` |
| Storage (`vm/qstorage`) | permitcheck 13,617 bytes (deposit 1,361,700 ugnot), Bureau v2 183,622 bytes (18,362,200 ugnot), Grass Club v2 16,661 bytes (1,666,100 ugnot): exactly the local rehearsal's figures |
| Cost | 21.98 GNOT: upload fees of 0.035, 0.5 and 0.055 GNOT, and storage deposits of 21.39 GNOT taken when each package was enabled; balance 87.464 → 65.484 GNOT |
| Public Bureau v2 page | <https://onyx.testnets.gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2> |
| Public Grass Club v2 page | <https://onyx.testnets.gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/grassclub/v2> |
| Public permitcheck page | <https://onyx.testnets.gno.land/p/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/permitcheck> |
| Smoke test | [`smoke-v2-onyx-1-20261206T135844Z.md`](smoke-v2-onyx-1-20261206T135844Z.md): all 64 checks passed, 24 signed transactions at heights 1,667,495 to 1,667,648 (13:58 to 14:10 UTC), 251,873,684 gas in total; the three MsgRun steps skipped (Onyx's `run_submitters` lists one other address). Signers: Alice `b404-deployer`, Bob `b404-bob`, Charlie `b404-charlie2` (`g1uw077e0vsn3mdwkcmewutavxdw5c34es3226uh`, a new key funded with 5 GNOT from the deployer because the password of `b404-charlie` is lost) |
| Pool seeding | [`seed-onyx-1-20261206T142910Z.md`](seed-onyx-1-20261206T142910Z.md): all 24 checks passed, 24 transactions at heights 1,667,974 to 1,668,051 (14:29 to 14:34 UTC), 264,627,983 gas; seeders `b404-deployer`, `b404-bob`, `b404-charlie2`, 5 offers each per permit; `PoolSize` is 15 for grass, opinion, busy and forms (re-read with `vm/qeval` after the run) |
| Timed run | [`timed-run-onyx-1-20261206T144145Z.md`](timed-run-onyx-1-20261206T144145Z.md): all 5 checks passed; fresh wallet `b404-player` (`g1wqqluc0au09yz9l95slq9hgey6w2ezex3c9h8l`, funded with 1 GNOT from the deployer), `Apply` to `WELCOME` in 28.459 s with the password typed at each of the three signatures; heights 1,668,177 to 1,668,183 (block times 14:41:54 to 14:42:14 UTC); 44,227,520 gas and 5,266 bytes; `B404-V2-GRASS-3`, witness the deployer's pool offer; grass pool 15 then 14 |

Checked after the deployment, on 2026-12-06 between 09:55 and 10:00 UTC:

- heights, gas wanted and gas used re-read from the Onyx RPC (`/tx?hash=`),
  none with an error;
- `vm/qpkgmeta_json` reports `"status":"live"` for all three packages, creator
  the deployer;
- every file on chain (`vm/qfile`) is identical to the repository at
  `3c618ff`: 3 files for permitcheck, 20 for Bureau v2 and 3 for Grass Club
  v2, tests included. The chain adds an `[addpkg]` section (creator, height,
  `max_deposit` 100 GNOT) to each `gnomod.toml`;
- `vm/qrender` of the Bureau v2 home shows "Now serving notice #000000" (no
  transaction yet) and the Start here box; the Grass Club v2 home renders;
  `:permit/exit` shows "Opens at 2026-12-18 01:00 UTC";
- the web pages for Bureau v2, `:laws/grass`, Grass Club v2 and permitcheck
  answer HTTP 200.

Checked after the smoke test, on 2026-12-06 around 14:11 UTC: every one of
its 24 transaction hashes, re-read from the RPC (`/tx?hash=`), has the height
and gas used the report shows and no error. The balances reconcile to the
ugnot: 24 fees of 50,000 ugnot and 43,544 bytes of net storage at 100 ugnot
per byte make 5,554,400 ugnot, exactly what the three signers spent (Alice
4,145,400, Bob 728,200, Charlie 680,800). Bob's `RevokePoolWitness` (-5,444
bytes) refunded 544,400 ugnot of deposit to Bob, the signer who freed the
storage.

Checked after the seeding, the same way: all 24 hashes match the RPC, and 24
fees plus 76,788 bytes of deposit make 8,878,800 ugnot, exactly what the
seeders spent (deployer 2,560,900, Bob 3,401,700, Charlie 2,916,200).
Balances afterwards: deployer 53,775,700, Bob 94,909,000, `b404-charlie2`
1,403,000 ugnot.

Checked after the timed run: its 3 hashes match the RPC; `HasPermit`,
`club.IsMember` and `GetCredentialHolder("B404-V2-GRASS-3")` all name the
player; `:verify/B404-V2-GRASS-3` shows `VALID` and `Clean: yes`;
`PoolSize("grass")` is 14. The player spent 676,600 ugnot (3 fees and 5,266
bytes of deposit) and has 323,400 left; the deployer has 52,773,700 after
sending 1 GNOT and a 2,000 ugnot fee.

Before the deployment, the same scripts ran on local chains built from the
pin: see the v2 rows of [`test-results.md`](test-results.md).

## v1 (2026-11-29)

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

## Deploying again

To deploy again (for example after a testnet reset), follow
[`docs/deployment.md`](../docs/deployment.md). The deploy script writes
`deploy-<chain>-<time>.md` and the smoke test writes `smoke-<chain>-<time>.md`
in this folder; copy the package paths, heights and transaction hashes into
the table at the top.
