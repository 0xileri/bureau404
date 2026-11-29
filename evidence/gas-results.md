# Gas and storage measurements

All numbers below were **measured**, not estimated, on a local single-node chain
(`gnodev`, chain ID `dev`) built from the same commit the Onyx testnet runs
(Gno `v1.8.0-rc.1`, commit `fc79041f4`). They are the `GAS USED` and
`STORAGE DELTA` fields of real transaction receipts. Testnet values for the
same code path should be the same or very close, because gas is
deterministic for the same code and state; they will be recorded in
`testnet-deployment.md` after deployment.

Sources: [`rehearsal-deploy.md`](rehearsal-deploy.md) (deployment through
`scripts/deploy-testnet.sh`) and [`rehearsal-smoke.md`](rehearsal-smoke.md)
(the three-wallet scenario against those deployed packages).

Pricing on Onyx at the time of writing (queried with `gnokey query
auth/gasprice` and `params/vm:p:storage_price`): gas 1 ugnot per 1,000 gas at
the floor; storage deposit 100 ugnot per byte. 1 GNOT = 1,000,000 ugnot.

## Deployment

| Package | Gas used | Storage | Deposit at 100 ugnot/byte |
|---|---:|---:|---:|
| `bureau404/v1` (tests included) | 140,228,701 | 73,796 bytes | 7.38 GNOT |
| `grassclub/v1` (tests included) | 22,734,869 | 13,870 bytes | 1.39 GNOT |

`scripts/deploy-testnet.sh` uses `-gas-wanted 210000000` (1.5x the measured
Bureau deployment). `EXCLUDE_TESTS=1` uploads without the `_test.gno` files.

### Under the "inert" code submission policy (what Onyx runs)

Measured on 2026-11-27 with `scripts/rehearse-onyx.sh`: a local `gnoland` node
at the pin with Onyx's policy, a local approver and a restricted MsgRun list.
Details: [`rehearsal-onyx.md`](rehearsal-onyx.md).

| Package | Upload gas (deployer) | Enable gas (approver) | Deposit, taken from the deployer at enable |
|---|---:|---:|---:|
| `bureau404/v1` (tests included) | 129,864,286 | 18,409,267 | 73,796 bytes, 7.38 GNOT |
| `grassclub/v1` (tests included) | 16,311,075 | 11,174,655 | 13,870 bytes, 1.39 GNOT |

The upload pays for the type check and preprocessing in advance, so it costs
most of the gas; the enable is cheap, well under the 100M-gas approval budget
in the default configuration of gno's approver daemon (`contribs/gpao`). The
deposit is the same as on a permissionless chain, but it leaves the deployer's
balance only when the package is enabled. With the recommended budget
(deployer 15 GNOT, Bob 2, Charlie 1) the deployer had 5.81 GNOT left after
both deployments and 2.47 GNOT after the full smoke test.

On Onyx itself (2026-11-29, [`testnet-deployment.md`](testnet-deployment.md)):
upload gas 129,875,005 (Bureau) and 16,321,743 (Grass Club), about 10,700
gas above the rehearsal for each; deposits
7.3796 GNOT and 1.387 GNOT, exactly the rehearsal's 73,796 and 13,870 bytes.
The deployment cost the deployer 9.1866 GNOT in total.

## Player actions

Gas used per transaction, and storage added (the deposit the signer locks).
"First" rows are the first entry into an empty index; they include a one-time
B+tree leaf allocation and are paid once per deployment.

| Action | Result | Gas used | Storage | Deposit |
|---|---|---:|---:|---:|
| `Apply` (first ever) | `REJECTED:PRIOR_REJECTION_REQUIRED` | 7,769,787 | 13,006 B | 1.30 GNOT |
| `Apply` (typical) | `REJECTED:PRIOR_REJECTION_REQUIRED` | 8,697,178 | 2,468 B | 0.25 GNOT |
| `Apply` via MsgRun | `REJECTED:PRIOR_REJECTION_REQUIRED` | 11,208,906 | 2,426 B | 0.24 GNOT |
| `Apply` again | `ALREADY_APPLIED:REJECTED` | 4,789,746 | 0 | 0 |
| `Appeal`, wrong form | `REJECTED:WRONG_FORM` | 8,722,468 | 174 B | 0.017 GNOT |
| `Appeal`, wrong declaration | `REJECTED:WRONG_DECLARATION` | 8,735,880 | 166 B | 0.017 GNOT |
| `Appeal`, no consent | `REJECTED:NO_WITNESS_CONSENT` | 9,438,264 | 209 B | 0.021 GNOT |
| `Appeal`, revoked consent | `REJECTED:WITNESS_CONSENT_REVOKED` | 9,543,492 | 228 B | 0.023 GNOT |
| `Appeal`, approved (first ever) | `APPROVED:B404-V1-GRASS-1` | 10,441,387 | 5,290 B | 0.53 GNOT |
| `Appeal`, approved (typical) | `APPROVED:B404-V1-GRASS-2` | 10,766,142 | 792 B | 0.08 GNOT |
| `Appeal` after approval | `ALREADY_ISSUED:...` | 5,124,245 | 0 | 0 |
| `AuthorizeWitness` | `AUTHORIZED` | 7,305,863 | 867 B | 0.09 GNOT |
| `RevokeWitness` | `REVOKED` | 6,688,211 | 7 B | ~0 |
| `AuthorizeWitness` again | `AUTHORIZED:REACTIVATED` | 6,607,213 | 0 | 0 |
| `AuthorizeWitness`, not eligible | `ERROR:WITNESS_NOT_REJECTED` | 4,608,915 | 0 | 0 |
| `RevokeWitness`, used consent | `ERROR:CONSENT_ALREADY_USED` | 5,223,195 | 0 | 0 |
| `EnterClub` (first ever) | `WELCOME` | 8,202,466 | 11,142 B | 1.11 GNOT |
| `EnterClub` (typical) | `WELCOME` | 9,091,196 | 617 B | 0.06 GNOT |
| `EnterClub` again | `WELCOME` | 5,930,141 | 0 | 0 |
| `EnterClub` without permit | `DENIED:GRASS_PERMIT_REQUIRED` | 5,159,816 | 0 | 0 |
| `EnterClub` via MsgRun | `WELCOME` / `DENIED:...` | 7,960,146 to 8,731,793 | 0 | 0 |

Highest gas observed for a player action: 11.2M (MsgRun `Apply`). The smoke
test uses `-gas-wanted 20000000 -gas-fee 20000ugnot` (1.8x margin, 0.02 GNOT
per transaction at the floor price).

**Typical cost of one complete player journey** (apply, two wrong appeals,
approval, club entry), steady state: about 4.2 KB of storage (0.42 GNOT
deposit) plus about 0.05 GNOT of gas fees. A witness (apply plus one
authorization) locks about 0.33 GNOT.

## Why the state layout looks the way it does

The first implementation used one AVL tree per index (applications,
consents, credentials by holder, credentials by ID, outcomes, citizens). The
local end-to-end run showed that every action was expensive in storage:

| Action (first implementation) | Storage |
|---|---:|
| `Apply` | 6,242 to 9,223 B |
| `Appeal`, rejected | 3,465 to 3,516 B |
| `AuthorizeWitness` | 2,780 B |
| `Appeal`, approved | 7,116 B |
| `EnterClub` | 3,115 B |

A calibration filetest (20 then 40 inserts, marginal cost per insert)
explained why:

| Storage shape | Bytes per entry | Gas per entry |
|---|---:|---:|
| AVL tree, 11-field struct pointer value | 3,424 | ~353K |
| AVL tree, short string value | 2,066 | ~347K |
| B+tree (fanout 32), 11-field struct pointer value | 2,293 | ~170K |
| B+tree (fanout 32), short string value | 929 | ~162K |
| append to a slice of 4-field structs | 613 | ~87K |

An AVL entry costs about 2 KB by itself (two node objects), and every struct
object costs roughly 120 bytes per field. The redesign
([`docs/architecture.md`](../docs/architecture.md)) therefore uses one B+tree
entry per citizen file, stores immutable outcomes as compact rows in pages of
20, keeps witness consents inside the witness's own file, and folds the
credential into the application. Result, same scenario: a rejected appeal
went from ~3.5 KB to ~0.2 KB, an authorization from 2.8 KB to 0.87 KB, a
typical approval from 7.1 KB to 0.8 KB, and a club entry from 3.1 KB to
0.6 KB.

## Render (read-only)

`Render` and the query functions run through `vm/qrender` / `vm/qeval`, which
do not cost the reader anything. In the unit tests, `TestT20RenderRoutes`
(its setup transactions plus 31 rendered routes) used 85.6M gas in total, so
under 2.8M per page on average. Every page is bounded: at most 20 archive
rows, 9 notices per permit file, and 20 witness entries given and received
per permit.
