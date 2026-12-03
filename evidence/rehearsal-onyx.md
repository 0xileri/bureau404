# Rehearsal on a local chain configured like Onyx

- Date (UTC): 2026-12-03T14:40:11Z
- Node: `gnoland` gnoland version: v1.8.0 built from the pin (v1.8.0-rc.1, fc79041f4cd1a7b3ed4b316dc5ac14162eb78730)
- VM params: code_submission_policy `inert`, pkg_approvers `[test1]`, run_submitters `[an unrelated key]`
- Approver: this script, enabling each parked package 30s after it appears
- Deployer (also Alice): `g1paucustyw02cp0e8npws8fj9ant8n5de7y5s0m`, funded with 15 GNOT; Bob 2 GNOT; Charlie 1 GNOT
- Deployer balance: 15000000ugnot before, 5813400ugnot after deployment, 2468100ugnot after the smoke test

## Results

- pass: run 1 stops while the Bureau is parked (exit 3)
- pass: run 2 finishes with both packages live (exit 0)
- pass: run 3 skips both live packages (exit 0)
- pass: smoke test on the inert chain (exit 0)

## Enable transactions (signed by the approver; the deposit is the deployer's)

| Package | Result | Gas used | Storage delta | Storage fee | Height |
|---|---|---:|---:|---:|---:|
| `gno.land/r/g1paucustyw02cp0e8npws8fj9ant8n5de7y5s0m/bureau404/v1` | OK | 18409267 | 73796 bytes | 7379600ugnot | 12 |
| `gno.land/r/g1paucustyw02cp0e8npws8fj9ant8n5de7y5s0m/grassclub/v1` | OK | 11174655 | 13870 bytes | 1387000ugnot | 20 |

## Deploy script runs

### Deployment to dev

- Date (UTC): 20261203T143653Z
- RPC: `127.0.0.1:26657` (height 4 before deployment)
- Code submission policy: `inert`
- Deployer: `g1paucustyw02cp0e8npws8fj9ant8n5de7y5s0m`
- Source commit: `(not a git checkout)`
- Toolchain: gno version: v1.8.0 (pin v1.8.0-rc.1, fc79041f4cd1a7b3ed4b316dc5ac14162eb78730)
- Uploaded: full package directories, tests included
- Status before this run: Bureau absent, Grass Club absent

| Package | Result | Gas used | Storage delta | Storage fee | Height | Tx hash |
|---|---|---:|---:|---:|---:|---|
| `gno.land/r/g1paucustyw02cp0e8npws8fj9ant8n5de7y5s0m/bureau404/v1` | upload OK | 129864286 |  |  | 5 | `kKk7Vg1Vf0uZAkfVMH7MCH41K0FJJ4VqCLRjKarxSTg=` |
| `gno.land/r/g1paucustyw02cp0e8npws8fj9ant8n5de7y5s0m/bureau404/v1` | parked, not live after 5s | | | | | |

### Deployment to dev

- Date (UTC): 20261203T143701Z
- RPC: `127.0.0.1:26657` (height 6 before deployment)
- Code submission policy: `inert`
- Deployer: `g1paucustyw02cp0e8npws8fj9ant8n5de7y5s0m`
- Source commit: `(not a git checkout)`
- Toolchain: gno version: v1.8.0 (pin v1.8.0-rc.1, fc79041f4cd1a7b3ed4b316dc5ac14162eb78730)
- Uploaded: full package directories, tests included
- Status before this run: Bureau inert, Grass Club absent

| Package | Result | Gas used | Storage delta | Storage fee | Height | Tx hash |
|---|---|---:|---:|---:|---:|---|
| `gno.land/r/g1paucustyw02cp0e8npws8fj9ant8n5de7y5s0m/bureau404/v1` | live (checked 14:37:32 UTC) | | | | | |
| `gno.land/r/g1paucustyw02cp0e8npws8fj9ant8n5de7y5s0m/grassclub/v1` | upload OK | 16311075 |  |  | 13 | `NKaSIx3e7XiJnLdSBbiHTQ0RZKDDpdFFw5jtlPnjFl0=` |
| `gno.land/r/g1paucustyw02cp0e8npws8fj9ant8n5de7y5s0m/grassclub/v1` | live (checked 14:38:11 UTC) | | | | | |

Post-deployment render checks:

- Bureau home renders: yes
- Grass Club renders: yes
- Deployer balance after: 5813400ugnot (before: 14790000ugnot)

### Deployment to dev

- Date (UTC): 20261203T143812Z
- RPC: `127.0.0.1:26657` (height 20 before deployment)
- Code submission policy: `inert`
- Deployer: `g1paucustyw02cp0e8npws8fj9ant8n5de7y5s0m`
- Source commit: `(not a git checkout)`
- Toolchain: gno version: v1.8.0 (pin v1.8.0-rc.1, fc79041f4cd1a7b3ed4b316dc5ac14162eb78730)
- Uploaded: full package directories, tests included
- Status before this run: Bureau live, Grass Club live

| Package | Result | Gas used | Storage delta | Storage fee | Height | Tx hash |
|---|---|---:|---:|---:|---:|---|
| `gno.land/r/g1paucustyw02cp0e8npws8fj9ant8n5de7y5s0m/bureau404/v1` | already live | | | | | |
| `gno.land/r/g1paucustyw02cp0e8npws8fj9ant8n5de7y5s0m/grassclub/v1` | already live | | | | | |

Post-deployment render checks:

- Bureau home renders: yes
- Grass Club renders: yes
- Deployer balance after: 5813400ugnot (before: 5813400ugnot)

## Smoke test

See [rehearsal-onyx-smoke.md](rehearsal-onyx-smoke.md).
