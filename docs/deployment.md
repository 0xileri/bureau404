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
scripts/local-e2e.sh         # fresh local chain, three wallets, 46 checks + gnoweb pages
scripts/rehearse-deploy.sh   # fresh empty chain, real deploy script, then the smoke test
scripts/rehearse-onyx.sh     # the same on a local gnoland node with Onyx's rules (see below)
```

`rehearse-onyx.sh` needs the node binary too
(`make -C ~/src/gno/gno.land install.gnoland`). It starts a local `gnoland`
chain with the parameters Onyx runs: the `inert` code submission policy, a
package approver (played by the script, enabling each upload 30 seconds after
it appears) and a `run_submitters` list that excludes the players. It funds a
fresh deployer, Bob and Charlie with the budget below, runs the deploy script
three times (stopped while parked, resumed, nothing left) and then the smoke
test. Report: `evidence/rehearsal-onyx.md`.

`local-e2e.sh` and `rehearse-deploy.sh` create three throwaway keys
(`alice`, `bob`, `charlie`) in `~/.bureau404/local-keys` with the public
password `local-dev-only`. They exist only for local chains; never fund them
on a shared network.

## Play locally

```sh
scripts/local.sh             # gnoweb at http://127.0.0.1:8888/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1
SEED=1 scripts/local.sh      # same, pre-filled with the smoke scenario
```

The local chain is in memory and resets when stopped.

## Deploy to the testnet

Nothing here has been run against a shared network yet; see
[`evidence/testnet-deployment.md`](../evidence/testnet-deployment.md).

### 1. Keys and funds

Create keys with `gnokey add <name>` on your own machine. The mnemonic and
password never leave it: do not paste them into chat, issues, CI, recordings
or files in this repository.

- a deployer key (it may double as Alice in the smoke test);
- Bob and Charlie keys for the smoke test.

Fund them at [faucet.gno.land](https://faucet.gno.land) (select the current
testnet). From the measurements in
[`evidence/gas-results.md`](../evidence/gas-results.md), plan roughly:

| Key | Pays for | Budget |
|---|---|---:|
| Deployer (also Alice) | Bureau deposit 7.4 GNOT, Club deposit 1.4 GNOT, upload fees 0.42 GNOT, then the first-ever Apply, approval and club entry (one-time index allocation, about 3 GNOT) and about 15 smoke transactions | 15 GNOT |
| Bob | apply, authorize, appeal, club entry | 2 GNOT |
| Charlie | a few cheap or refused actions | 1 GNOT |

This budget was checked in `rehearse-onyx.sh`: the deployer had 2.47 GNOT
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
`_test.gno` files to reduce the deposit.

**Onyx parks uploads.** Onyx runs the `inert` code submission policy (checked
2026-11-26). An upload is stored but not live until an approver enables it,
and until then `vm/qfile`, `vm/qrender` and every call answer "package not
found". Onyx's approval service enables a package automatically once it
passes its checks. Its status page showed about an hour between passing and
going live, and some packages waiting in a review queue. Look up a package
by its exact path at <https://gpas.onyx.testnets.gno.land>.

So the script does this:

1. It uploads the Bureau, then checks `vm/qpkgmeta_json` every `POLL`
   seconds (default 30) until the chain reports it `live`.
2. Only then does it upload the Grass Club, which imports the Bureau, and wait
   for it the same way.
3. It waits up to `WAIT_LIVE` seconds per package (default 3 hours). If that
   runs out, it stops with exit status 3. Run the same command again later:
   - a package already live under your address is skipped;
   - one you already parked is waited for, not uploaded again (`RESUBMIT=1`
     forces a new upload, which replaces the parked source and restarts its
     review).

The storage deposit is taken from the deployer when the package is enabled,
not when it is uploaded. Keep the balance until both packages are live.

Measured on a local chain with these rules (`scripts/rehearse-onyx.sh`):

- Uploading the Bureau takes 130M gas (fee 0.21 GNOT); enabling it takes
  18M gas, paid by the approver.
- The deposits are 7.38 and 1.39 GNOT, as on a permissionless chain.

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

`gnokey` prompts for each key's password at each signature. The report goes
to `evidence/smoke-<chain>-<time>.md`. The three keys must have no earlier
Bureau records on that deployment. The script refuses to start until both
packages are live.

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

### 5. Record

Fill in `evidence/testnet-deployment.md` and the README links from the
reports (package paths, transaction hashes, heights, commit). If the
deployment needed more than one run, each run wrote its own `deploy-*.md`; the
first has the Bureau's upload hash. Check the pages in a logged-out browser at
`https://onyx.testnets.gno.land/r/<address>/bureau404/v1` (also reachable
through `latest.testnets.gno.land`, which redirects there), then tag the
release.

If the testnet is reset, redeploy (same commands) and refresh the evidence.
