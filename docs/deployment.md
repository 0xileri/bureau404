# Build, test and deploy

## Toolchain pin

| Item | Value |
|---|---|
| Gno | `v1.8.0-rc.1`, commit `fc79041f4cd1a7b3ed4b316dc5ac14162eb78730` (`gno version` prints `v1.8.0`) |
| Why this version | It is what the Onyx testnet (`onyx-1`) runs: see `misc/deployments/onyx.gno.land/UPGRADES.md` on the `chain/mainnet` branch of gnolang/gno (checked 2026-11-26). |
| Go | 1.25.9 (the version in gno's `go.mod` at that commit) |
| Shell | Linux, macOS, or WSL on Windows (scripts are bash) |

Recheck the Onyx upgrades file before deploying; if the testnet has moved to a
newer release, update `GNO_PIN_*` in `scripts/env.sh`, the CI workflow and
this table, rebuild, and rerun everything below.

## Install (what was used to build and test this repository)

```sh
# Go, from the official tarball (use linux-amd64 on x86 machines)
curl -LO https://go.dev/dl/go1.25.9.linux-arm64.tar.gz
sha256sum go1.25.9.linux-arm64.tar.gz   # compare with https://go.dev/dl/?mode=json&include=all
mkdir -p ~/sdk && tar -C ~/sdk -xzf go1.25.9.linux-arm64.tar.gz
export PATH="$HOME/sdk/go/bin:$HOME/go/bin:$PATH"

# Gno toolchain at the pinned commit
git clone --depth 1 --branch v1.8.0-rc.1 https://github.com/gnolang/gno.git ~/src/gno
git -C ~/src/gno rev-parse HEAD          # fc79041f4cd1a7b3ed4b316dc5ac14162eb78730
make -C ~/src/gno install                # installs gno, gnokey, gnodev into ~/go/bin
```

`scripts/env.sh` puts `~/sdk/go/bin`, `~/go/bin` and `~/.gno/bin` on `PATH`
and sets `GNOROOT=~/src/gno` when that checkout exists. The upstream one-line
installer (`misc/install.sh`, documented with a `--version <tag>` option) is
an alternative that was not used here.

On Windows, run every script inside WSL, for example from PowerShell in the
repository folder:

```powershell
wsl -e bash scripts/test.sh
```

## Test

```sh
scripts/test.sh              # gno fmt -diff, gno lint, gno test -v
scripts/test.sh --record     # same, and writes evidence/test-run.log
scripts/local-e2e.sh         # fresh local chain, v1 (46 checks) and v2 (73 checks) + gnoweb pages
scripts/rehearse-deploy.sh   # fresh empty chain: real deploy script, smoke test, seed-pool, timed-run
scripts/rehearse-onyx.sh     # the same on a local gnoland node with Onyx's rules (see below)
```

`rehearse-onyx.sh` needs the node binary too
(`make -C ~/src/gno/gno.land install.gnoland`). It starts a local `gnoland`
chain with the parameters Onyx runs: the `inert` code submission policy, a
package approver (played by the script, enabling each upload 30 seconds after
it appears) and a `run_submitters` list that excludes the players. It funds a
fresh deployer, Bob, Charlie and (v2) a player with the budget below, runs
the deploy script three times (stopped while parked, resumed, nothing left),
then the smoke test, and for v2 `seed-pool.sh` and `timed-run.sh`. Reports:
`evidence/rehearsal-onyx-v2.md` and `rehearsal-onyx-{smoke,seed,timed-run}-v2.md`
(`VERSION=1`: `evidence/rehearsal-onyx.md`).

Both rehearsals default to `VERSION=2`. `rehearse-deploy.sh` also takes
`SEEDERS` (default `"alice bob charlie"`) and `TAG` (a report-name suffix);
ten seeders fill every launch pool to its limit of 50:

```sh
SEEDERS="s01 s02 s03 s04 s05 s06 s07 s08 s09 s10" TAG=-fullpool scripts/rehearse-deploy.sh
```

`local-e2e.sh` and `rehearse-deploy.sh` create throwaway keys (`alice`,
`bob`, `charlie`, `dave`, and any `SEEDERS`) in `~/.bureau404/local-keys`
with the public password `local-dev-only`. They exist only for local chains; never fund them
on a shared network.

## Play locally

```sh
scripts/local.sh             # gnoweb at http://127.0.0.1:8888/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1
SEED=1 scripts/local.sh      # same, pre-filled with the smoke scenario
```

The local chain is in memory and resets when stopped.

## Deploy to the testnet

v1 was deployed to Onyx on 2026-11-29
([`evidence/testnet-deployment.md`](../evidence/testnet-deployment.md)). v2
has not been deployed. The scripts default to v2 (`VERSION=2`): three
packages, uploaded in this order because each imports the one before:
`gno.land/p/<ns>/permitcheck`, `gno.land/r/<ns>/bureau404/v2`,
`gno.land/r/<ns>/grassclub/v2`. `VERSION=1` handles the v1 pair.

### 1. Keys and funds

Create keys with `gnokey add <name>` on your own machine. The mnemonic and
password never leave it: do not paste them into chat, issues, CI, recordings
or files in this repository.

- a deployer key (it may double as Alice in the smoke test);
- Bob and Charlie keys for the smoke test.

For v2, also a fresh key for the timed run (a player with no Bureau v2
records).

Fund them at [faucet.gno.land](https://faucet.gno.land) (select the current
testnet). From the measurements in
[`evidence/gas-results.md`](../evidence/gas-results.md), plan roughly, for
v2 (script default fee 0.05 GNOT per transaction):

| Key | Pays for | Budget |
|---|---|---:|
| Deployer (also Alice) | deposits: permitcheck 1.36, Bureau v2 18.36, Club v2 1.67 GNOT; upload fees 0.59 GNOT; 12 smoke transactions and their storage (the first-ever entries of each index, about 3.5 GNOT); 8 seeding transactions (about 2.7 GNOT of storage) | 32 GNOT |
| Bob | 6 smoke transactions, 8 seeding transactions and their storage | 5 GNOT |
| Charlie | 6 smoke transactions, 8 seeding transactions and their storage | 5 GNOT |
| Timed-run player | 3 transactions, about 0.53 GNOT of storage | 1 GNOT |

For v1 (deployed 2026-11-29):

| Key | Pays for | Budget |
|---|---|---:|
| Deployer (also Alice) | Bureau deposit 7.4 GNOT, Club deposit 1.4 GNOT, upload fees 0.42 GNOT, then the first-ever Apply, approval and club entry (one-time index allocation, about 3 GNOT) and about 15 smoke transactions | 15 GNOT |
| Bob | apply, authorize, appeal, club entry | 2 GNOT |
| Charlie | a few cheap or refused actions | 1 GNOT |

Both budgets are the defaults of `rehearse-onyx.sh`, which checks them
(balances at the end are in its report). With v1 the deployer had 2.47 GNOT
left after deploying and running the whole smoke test.

Check balances: `gnokey query bank/balances/<address> -remote https://rpc.onyx.testnets.gno.land:443`.

### 2. Namespace

gno.land accepts packages only under the deployer's own address. Set it, test,
and commit, so the deployed source is exactly a commit:

```sh
scripts/set-namespace.sh <deployer g1 address>
scripts/test.sh
git commit -am "Set namespace for deployment"
```

The hosted demo (`deploy/demo/`) is not affected: its image always serves the
packages under `bureau404dev`.

### 3. Dry run, then deploy

```sh
export CHAINID=onyx-1 REMOTE=https://rpc.onyx.testnets.gno.land:443 DEPLOY_KEY=<deployer key name>
scripts/deploy-testnet.sh            # checks and prints the exact commands; sends nothing
scripts/deploy-testnet.sh --execute  # asks you to type the chain ID, then deploys
```

The script refuses to run if:

- the RPC reports a different chain ID;
- the namespace is not the deployer's address;
- either path is taken by another address;
- a dependency is not live;
- there are uncommitted changes under `gno/` or `scripts/`;
- the tests fail;
- the balance is below its estimate of what is left to pay.

It writes `evidence/deploy-<chain>-<time>.md` with gas, storage and
transaction hashes on every `--execute` run. `EXCLUDE_TESTS=1` uploads without
`_test.gno` files: for v2 that cut the Bureau's upload gas from about 337M to
196M in the local rehearsal, and the deposit was the same either way.

**Onyx parks uploads.** Onyx runs the `inert` code submission policy (checked
2026-11-26). An upload is stored but not live until an approver enables it,
and until then `vm/qfile`, `vm/qrender` and every call answer "package not
found". Onyx's approval service enables a package automatically once it
passes its checks. Its status page showed about an hour between passing and
going live, and some packages waiting in a review queue. Look up a package
by its exact path at <https://gpas.onyx.testnets.gno.land>.

So the script does this:

1. It uploads the first package (v2: `permitcheck`; v1: the Bureau), then
   checks `vm/qpkgmeta_json` every `POLL` seconds (default 30) until the
   chain reports it `live`.
2. Only then does it upload the next one, which imports it, and wait for it
   the same way, and so on.
3. It waits up to `WAIT_LIVE` seconds per package (default 3 hours). If that
   runs out, it stops with exit status 3. Run the same command again later:
   - a package already live under your address is skipped;
   - one you already parked is waited for, not uploaded again (`RESUBMIT=1`
     forces a new upload, which replaces the parked source and restarts its
     review).

The storage deposit is taken from the deployer when the package is enabled,
not when it is uploaded. Keep the balance until every package is live.

Measured on a local chain with these rules (`scripts/rehearse-onyx.sh`):

- v1: uploading the Bureau takes 130M gas (fee 0.21 GNOT); enabling it takes
  18M gas, paid by the approver. The deposits are 7.38 and 1.39 GNOT, as on a
  permissionless chain.
- v2: see [`evidence/rehearsal-onyx-v2.md`](../evidence/rehearsal-onyx-v2.md)
  and [`evidence/gas-results.md`](../evidence/gas-results.md). The script
  offers 35M, 500M and 55M gas for the three uploads (about 1.5x the
  measured 22M, 337M and 36M), at 1 ugnot per 1,000 gas.

If the status page shows a package refused, or nothing changes for a few
hours, ask on [Discord](https://discord.com/invite/gnoland).

The Contributor License Agreement realm (`r/sys/cla`) reported enforcement
disabled on 2026-11-26. If an upload ever fails with `has not signed the
required CLA`, sign it there once and retry.

### 4. Smoke test on the testnet

```sh
REMOTE=$REMOTE CHAINID=$CHAINID ALICE=<deployer key> BOB=<bob key> CHARLIE=<charlie key> \
  scripts/smoke-test.sh
```

`VERSION=2` is the default (about 27 signatures on Onyx); `VERSION=1` runs
the v1 scenario. `gnokey` prompts for each key's password at each signature.
The report goes to `evidence/smoke-v2-<chain>-<time>.md`
(`evidence/smoke-<chain>-<time>.md` for v1). The three keys must have no
earlier records in the Bureau under test (v1 and v2 keep separate records),
so for v2 run the smoke test before seeding the pool. The script refuses to
start until every package is live.

Onyx also restricts MsgRun: its `run_submitters` param lists a single address
(checked 2026-11-26), so ordinary wallets cannot send MsgRun there. The smoke
test reads that param. If it does not allow all three signers, it skips the
MsgRun steps, sends Bob's `opinion` application as a call instead, and says
so in the report (41 checks instead of 43). The MsgRun path stays covered by
the local runs.

If a run stops short, for example because a password was refused three
times (nothing is sent for that step), the same keys cannot run the scenario
again: Alice and Bob already have records. Finish it instead:

```sh
REMOTE=$REMOTE CHAINID=$CHAINID ALICE=<deployer key> BOB=<bob key> CHARLIE=<charlie key> \
  scripts/smoke-finish.sh
```

It refuses to start unless the chain is in the state such a run leaves (Alice
approved and a member, Bob rejected with appeals left, Charlie never
applied). It then sends five signatures (Charlie turned away from the club
and refused as a witness, Alice's consent for Bob, Bob's approval and club
entry), repeats the read-only checks and writes
`evidence/smoke-finish-<chain>-<time>.md`. An error that is not a refused
password (a timeout, say) does not prove a transaction was dropped: compare
the signer's account sequence (`gnokey query auth/accounts/<address>`) before
deciding.

### 5. Seed the Witness Pool (v2)

```sh
REMOTE=$REMOTE CHAINID=$CHAINID SEEDERS="<deployer key> <bob key> <charlie key>"   scripts/seed-pool.sh
```

For each seeder and each permit open at launch (`grass`, `opinion`, `busy`,
`forms`): `Apply` (a first rejection, or `ALREADY_*` for a seeder who
already has a file) and `OfferPoolWitness(permit, 5)`. Three seeders give 24
signatures and 15 offers per pool. Report: `evidence/seed-<chain>-<time>.md`,
with each pool's size before and after.

### 6. Timed run (v2)

```sh
REMOTE=$REMOTE CHAINID=$CHAINID PLAYER=<fresh key> scripts/timed-run.sh
```

One fresh wallet, three signatures: `Apply("grass")`, `Appeal` with the
answers solved from its Case Reference and `schedules.gno` and the witness
`POOL`, then `EnterClub`. It refuses a key that already has a grass file, or
an empty pool. Report: `evidence/timed-run-<chain>-<time>.md`, with the wall
time of each step and in total (including typing passwords, unless
`LOCAL_PASSWORD` is set) and the gas and storage of each transaction.

### 7. Record

Fill in `evidence/testnet-deployment.md`, the README links and the "fill
after deploy" cells of `JUDGES.md` from the reports (package paths,
transaction hashes, heights, commit). If the
deployment needed more than one run, each run wrote its own `deploy-*.md`; the
first has the Bureau's upload hash. Check the pages in a logged-out browser at
`https://onyx.testnets.gno.land/r/<address>/bureau404/v2` (also reachable
through `latest.testnets.gno.land`, which redirects there), then tag the
release.

If the testnet is reset, redeploy (same commands) and refresh the evidence.
