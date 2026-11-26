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
```

`local-e2e.sh` and `rehearse-deploy.sh` create three throwaway keys
(`alice`, `bob`, `charlie`) in `~/.bureau404/local-keys` with the public
password `local-dev-only`. They exist only for local chains; never fund them
on a shared network.

## Play locally

```sh
scripts/local.sh             # gnoweb at http://127.0.0.1:8888/r/bureau404dev/bureau404/v1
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
| Deployer (also Alice) | Bureau deposit 7.4 GNOT, Club deposit 1.4 GNOT, deploy gas 0.42 GNOT, then the first-ever Apply, approval and club entry (one-time index allocation, about 3 GNOT) and about 15 smoke transactions | 15 GNOT |
| Bob | apply, authorize, appeal, club entry, run script | 2 GNOT |
| Charlie | a few cheap or refused actions | 1 GNOT |

Check balances: `gnokey query bank/balances/<address> -remote https://rpc.onyx.testnets.gno.land:443`.

### 2. Namespace

gno.land accepts packages only under the deployer's own address. Set it, test,
and commit, so the deployed source is exactly a commit:

```sh
scripts/set-namespace.sh <deployer g1 address>
scripts/test.sh
git commit -am "Set namespace for deployment"
```

### 3. Dry run, then deploy

```sh
export CHAINID=onyx-1 REMOTE=https://rpc.onyx.testnets.gno.land:443 DEPLOY_KEY=<deployer key name>
scripts/deploy-testnet.sh            # checks and prints the exact commands; sends nothing
scripts/deploy-testnet.sh --execute  # asks you to type the chain ID, then deploys
```

The script refuses to run if the RPC reports a different chain ID, if the
namespace is not the deployer's address, if either path already exists, if a
dependency is missing, if there are uncommitted changes under `gno/` or
`scripts/`, or if the tests fail. It deploys the Bureau, waits until it is
served, then deploys the Club, and writes
`evidence/deploy-<chain>-<time>.md` with gas, storage and transaction hashes.
`EXCLUDE_TESTS=1` uploads without `_test.gno` files to reduce the deposit.

If a call fails right after deployment, the testnet may still be enabling the
package; `https://gpas.latest.testnets.gno.land` explains refusals.

### 4. Smoke test on the testnet

```sh
REMOTE=$REMOTE CHAINID=$CHAINID ALICE=<deployer key> BOB=<bob key> CHARLIE=<charlie key> \
  scripts/smoke-test.sh
```

`gnokey` prompts for each key's password at each signature. The report goes
to `evidence/smoke-<chain>-<time>.md`. The three keys must have no earlier
Bureau records on that deployment.

### 5. Record

Fill in `evidence/testnet-deployment.md` and the README links from the two
reports (package paths, transaction hashes, heights, commit), check the pages
in a logged-out browser at `https://<testnet gnoweb host>/r/<address>/bureau404/v1`,
then tag the release.

If the testnet is reset, redeploy (same commands) and refresh the evidence.
