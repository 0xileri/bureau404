# Rehearsal on a local chain configured like Onyx

- Date (UTC): 2026-12-05T16:17:26Z
- Node: `gnoland` gnoland version: v1.8.0 built from the pin (v1.8.0-rc.1, fc79041f4cd1a7b3ed4b316dc5ac14162eb78730)
- VM params: code_submission_policy `inert`, pkg_approvers `[test1]`, run_submitters `[an unrelated key]`
- Approver: this script, enabling each parked package 30s after it appears
- Packages: `gno.land/p/g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/permitcheck` `gno.land/r/g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/bureau404/v2` `gno.land/r/g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/grassclub/v2` 
- Deployer (also Alice): `g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj`, funded with 32 GNOT; Bob 5 GNOT; Charlie 5 GNOT; the timed-run player 1 GNOT
- Deployer balance: 32000000ugnot before, 10020000ugnot after deployment, 5881800ugnot after the smoke test, 3322900ugnot after seeding
- Balance of bob at the end: 876200ugnot
- Balance of charlie at the end: 1409600ugnot
- Balance of player at the end: 326500ugnot

## Results

- pass: run 1 stops while the first package is parked (exit 3)
- pass: run 2 finishes with all 3 packages live (exit 0)
- pass: run 3 skips every live package (exit 0)
- pass: smoke test on the inert chain (exit 0)
- pass: seed-pool on the inert chain (exit 0)
- pass: timed run on the inert chain (exit 0)

## Enable transactions (signed by the approver; the deposit is the deployer's)

| Package | Result | Gas used | Storage delta | Storage fee | Height |
|---|---|---:|---:|---:|---:|
| `gno.land/p/g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/permitcheck` | OK | 6072451 | 13617 bytes | 1361700ugnot | 15 |
| `gno.land/r/g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/bureau404/v2` | OK | 33211747 | 183622 bytes | 18362200ugnot | 23 |
| `gno.land/r/g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/grassclub/v2` | OK | 14719767 | 16661 bytes | 1666100ugnot | 31 |

## Deploy script runs

### Deployment to dev

- Date (UTC): 20261205T161114Z
- RPC: `127.0.0.1:26657` (height 5 before deployment)
- Code submission policy: `inert`
- Deployer: `g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj`
- Source commit: `(not a git checkout)`
- Toolchain: gno version: v1.8.0 (pin v1.8.0-rc.1, fc79041f4cd1a7b3ed4b316dc5ac14162eb78730)
- Uploaded: full package directories, tests included
- Status before this run: g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/permitcheck absent; g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/bureau404/v2 absent; g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/grassclub/v2 absent; 

| Package | Result | Gas used | Storage delta | Storage fee | Height | Tx hash |
|---|---|---:|---:|---:|---:|---|
| `gno.land/p/g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/permitcheck` | upload OK | 20389096 |  |  | 8 | `CnJQBHwBvLj/nQsFfYrwEWE2o0PKwgdjfcAf84Ybycw=` |
| `gno.land/p/g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/permitcheck` | parked, not live after 5s | | | | | |

### Deployment to dev

- Date (UTC): 20261205T161122Z
- RPC: `127.0.0.1:26657` (height 9 before deployment)
- Code submission policy: `inert`
- Deployer: `g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj`
- Source commit: `(not a git checkout)`
- Toolchain: gno version: v1.8.0 (pin v1.8.0-rc.1, fc79041f4cd1a7b3ed4b316dc5ac14162eb78730)
- Uploaded: full package directories, tests included
- Status before this run: g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/permitcheck inert; g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/bureau404/v2 absent; g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/grassclub/v2 absent; 

| Package | Result | Gas used | Storage delta | Storage fee | Height | Tx hash |
|---|---|---:|---:|---:|---:|---|
| `gno.land/p/g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/permitcheck` | live (checked 16:11:52 UTC) | | | | | |
| `gno.land/r/g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/bureau404/v2` | upload OK | 317470631 |  |  | 16 | `flXohFableK6tNFFpjACKF75xrdWFMDwhCsXSQo8LyM=` |
| `gno.land/r/g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/bureau404/v2` | live (checked 16:12:32 UTC) | | | | | |
| `gno.land/r/g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/grassclub/v2` | upload OK | 26544994 |  |  | 24 | `QLtnByebm3YRukhN4jEOu2nKP1nJ8IWNfw99eirFCPw=` |
| `gno.land/r/g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/grassclub/v2` | live (checked 16:13:12 UTC) | | | | | |

Post-deployment render checks:

- Bureau home renders: yes
- Grass Club renders: yes
- Deployer balance after: 10020000ugnot (before: 31965000ugnot)

### Deployment to dev

- Date (UTC): 20261205T161312Z
- RPC: `127.0.0.1:26657` (height 31 before deployment)
- Code submission policy: `inert`
- Deployer: `g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj`
- Source commit: `(not a git checkout)`
- Toolchain: gno version: v1.8.0 (pin v1.8.0-rc.1, fc79041f4cd1a7b3ed4b316dc5ac14162eb78730)
- Uploaded: full package directories, tests included
- Status before this run: g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/permitcheck live; g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/bureau404/v2 live; g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/grassclub/v2 live; 

| Package | Result | Gas used | Storage delta | Storage fee | Height | Tx hash |
|---|---|---:|---:|---:|---:|---|
| `gno.land/p/g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/permitcheck` | already live | | | | | |
| `gno.land/r/g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/bureau404/v2` | already live | | | | | |
| `gno.land/r/g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/grassclub/v2` | already live | | | | | |

Post-deployment render checks:

- Bureau home renders: yes
- Grass Club renders: yes
- Deployer balance after: 10020000ugnot (before: 10020000ugnot)

## Smoke test, seeding and timed run

See [rehearsal-onyx-smoke-v2.md](rehearsal-onyx-smoke-v2.md), [rehearsal-onyx-seed-v2.md](rehearsal-onyx-seed-v2.md) and [rehearsal-onyx-timed-run-v2.md](rehearsal-onyx-timed-run-v2.md).
