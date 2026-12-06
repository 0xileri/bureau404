# Gas and storage measurements

All numbers below were **measured**, not estimated, on a local single-node chain
(`gnodev`, chain ID `dev`) built from the same commit the Onyx testnet runs
(Gno `v1.8.0-rc.1`, commit `fc79041f4`), unless marked "On Onyx itself".
They are the `GAS USED` and `STORAGE DELTA` fields of real transaction
receipts. Testnet values for the same code path should be the same or very
close, because gas is deterministic for the same code and state; the Onyx
deployments of v1 and v2 confirmed this (storage identical, upload gas about
11,000 above), and are recorded in `testnet-deployment.md`.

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

## Bureau v2

Measured on 2026-12-05 with `scripts/rehearse-deploy.sh` (fresh `gnodev`
chain at the pin; reports
[`rehearsal-deploy-v2.md`](rehearsal-deploy-v2.md),
[`rehearsal-smoke-v2.md`](rehearsal-smoke-v2.md),
[`rehearsal-seed-v2.md`](rehearsal-seed-v2.md),
[`rehearsal-timed-run-v2.md`](rehearsal-timed-run-v2.md)), and once more with
ten seeders filling every launch pool to its limit of 50
([`rehearsal-seed-v2-fullpool.md`](rehearsal-seed-v2-fullpool.md),
[`rehearsal-timed-run-v2-fullpool.md`](rehearsal-timed-run-v2-fullpool.md)).
Storage price 100 ugnot per byte.

### Deployment (v2)

| Package | Upload gas, tests included | Upload gas, `EXCLUDE_TESTS=1` | Storage | Deposit |
|---|---:|---:|---:|---:|
| `permitcheck` | 21,592,804 | 12,598,815 | 13,617 B | 1.36 GNOT |
| `bureau404/v2` | 337,193,363 | 195,707,608 | 183,622 B | 18.36 GNOT |
| `grassclub/v2` | 36,216,733 | 22,163,429 | 16,661 B | 1.67 GNOT |
| Total | | | 213,900 B | 21.39 GNOT |

The deposit was the same with and without the test files
([`rehearsal-deploy-v2-notests.md`](rehearsal-deploy-v2-notests.md), an
`EXCLUDE_TESTS=1` run of the same production files). The deploy script
offers 35M, 500M and 55M gas (about 1.5x) at 1 ugnot per 1,000 gas, 0.59 GNOT
of fees in total, and its balance check uses the deposits plus about 3%.

### Under the "inert" code submission policy (v2)

Measured on 2026-12-05 with `scripts/rehearse-onyx.sh` (local `gnoland` at
the pin with Onyx's policy, a local approver and a restricted MsgRun list;
[`rehearsal-onyx-v2.md`](rehearsal-onyx-v2.md)):

| Package | Upload gas (deployer) | Enable gas (approver) | Deposit, taken from the deployer at enable |
|---|---:|---:|---:|
| `permitcheck` (tests included) | 20,389,096 | 6,072,451 | 13,617 bytes, 1.36 GNOT |
| `bureau404/v2` (tests included) | 317,470,631 | 33,211,747 | 183,622 bytes, 18.36 GNOT |
| `grassclub/v2` (tests included) | 26,544,994 | 14,719,767 | 16,661 bytes, 1.67 GNOT |

With the budget of `docs/deployment.md` (deployer 32 GNOT, Bob 5, Charlie 5,
player 1), the deployer had 10.02 GNOT left after the deployment, 5.88 after
the smoke test and 3.32 after seeding; at the end Bob had 0.88, Charlie 1.41
and the player 0.33 GNOT. The smoke test passed 64 of 64 checks (its three
MsgRun steps skipped, as on Onyx), seeding 24 of 24, and the timed run 5 of
5 in 14.602 s of wall time with scripted signing, using 44,049,552 gas and
5,235 bytes.

On Onyx itself (2026-12-06, [`testnet-deployment.md`](testnet-deployment.md)):
upload gas 20,400,897 (permitcheck), 317,481,299 (Bureau v2) and 26,555,662
(Grass Club v2), between 10,668 and 11,801 gas above the rehearsal; storage
13,617, 183,622 and 16,661 bytes (`vm/qstorage`), exactly the rehearsal's,
for deposits of 21.39 GNOT. With 0.59 GNOT of upload fees the deployment cost
the deployer 21.98 GNOT.

Player actions on Onyx, from the smoke test of 2026-12-06
([`smoke-v2-onyx-1-20261206T135844Z.md`](smoke-v2-onyx-1-20261206T135844Z.md),
nearly empty state, pools of at most 2 offers): first `Apply` 10,262,334 gas
and 13,317 bytes (the first record of the realm), later ones 11,246,230 to
11,339,759 gas and about 2,700 bytes; wrong appeals 12.8M to 13.5M gas and
180 to 221 bytes; approvals with `POOL` 15,943,141 and 17,142,800 gas;
`EnterClub` with a permit 10,011,871 gas and 11,148 bytes (the club's first
member), 10,892,617 gas and 622 bytes (the second); `ERROR:` results 5.7M to
7.4M gas and 0 bytes. 24 transactions used 251,873,684 gas and added 43,544
bytes net.

The timed run on Onyx (2026-12-06, [`timed-run-onyx-1-20261206T144145Z.md`](timed-run-onyx-1-20261206T144145Z.md),
grass pool of 15): `Apply` 12,267,599 gas and 2,720 bytes, `Appeal` with
`POOL` 20,998,725 gas and 1,974 bytes, `EnterClub` 10,961,196 gas and 572
bytes; 44,227,520 gas and 5,266 bytes in total, against 44,870,293 gas and
5,251 bytes in the local rehearsal with pools of 15.

### Player actions (v2)

| Action | Result | Gas used | Storage |
|---|---|---:|---:|
| `Apply` (first ever, empty Bureau) | `REJECTED:PRIOR_REJECTION_REQUIRED` | 10,181,929 | 13,305 B |
| `Apply` (2nd to 20th file) | `REJECTED:PRIOR_REJECTION_REQUIRED` | 11,077,645 to 13,741,868 | 2,708 to 2,770 B |
| `Apply` (about 60 files and full pools) | `REJECTED:PRIOR_REJECTION_REQUIRED` | 17,262,928 to 18,243,410 | 2,690 to 12,367 B |
| `Apply` via MsgRun | `REJECTED:PRIOR_REJECTION_REQUIRED` | 16,126,908 | 2,710 B |
| `Apply` again | `ALREADY_APPLIED:REJECTED` / `ALREADY_ISSUED:...` | 6,029,514 to 6,596,346 | 0 |
| `Appeal`, rejected (`WRONG_FORM`, `SUPERSEDED_FORM`, `BORROWED_PAPERWORK`, `UNCORRECTED_TEXT`) | `REJECTED:...` | 12,754,509 to 13,468,010 | 169 to 211 B |
| `Appeal` with `POOL`, empty pool | `ERROR:POOL_EMPTY` | 7,372,952 | 0 |
| `Appeal` with `POOL`, approved (first ever, 2 offers open) | `APPROVED:B404-V2-GRASS-1` | 15,823,599 | 5,987 B |
| `Appeal` with `POOL`, approved (3 offers open) | `APPROVED:...` | 16,980,226 | 381 B |
| `Appeal` with `POOL`, approved (15 offers in each launch pool) | `APPROVED:...` | 20,730,138 | 1,961 B |
| `Appeal` with `POOL`, approved (50 offers in each launch pool) | `APPROVED:...` | 25,294,149 | -4,868 B |
| `Appeal`, approved with a named witness | `APPROVED:B404-V2-OPINION-1` | 16,110,730 | 847 B |
| `Appeal` after approval | `ALREADY_ISSUED:...` | 6,373,228 | 0 |
| `AuthorizeWitness` | `AUTHORIZED` | 9,294,344 | 877 B |
| `OfferPoolWitness` (first ever, 2 offers) | `OFFERED` | 9,602,350 | 5,927 B |
| `OfferPoolWitness` (1 offer) | `OFFERED` | 9,747,113 | 828 B |
| `OfferPoolWitness` (5 offers) | `OFFERED` | 10,077,151 to 16,245,980 | 2,918 to 12,717 B |
| `OfferPoolWitness` without a file | `ERROR:WITNESS_NOT_REJECTED` | 5,753,057 | 0 |
| `RevokePoolWitness` (1 offer) | `REVOKED count=1` | 9,466,410 | -5,444 B |
| `ReopenFile` on an issued file / no file | `ALREADY_ISSUED:...` / `ERROR:NOT_APPLIED` | 6,011,274 / 5,687,726 | 0 |
| `grassclub/v2.EnterClub` (first ever) | `WELCOME` | 9,984,155 | 11,143 B |
| `grassclub/v2.EnterClub` (typical) | `WELCOME` | 10,868,689 to 11,513,815 | 578 to 617 B |
| `grassclub/v2.EnterClub` without a permit | `DENIED:GRASS_PERMIT_REQUIRED` | 7,286,613 to 7,617,425 | 0 |
| `grassclub/v2.EnterClub` via MsgRun | `WELCOME` / `DENIED:...` | 11,773,143 to 12,203,183 | 0 |

The larger storage figures in a range are the first entry that allocates a
new B+tree leaf; they are paid once per leaf. A successful `ReopenFile` was
not measured on a chain: it needs eight appeals and 1,000 blocks of
cooling-off; `TestReopenAfterCoolingOff` covers it.

Gas grows with the number of records in the B+trees the action touches:
`Apply` went from about 11M to 13M gas over the first 20 files and to about
18M with about 60 files, and the `POOL` approval from about 17M (3 offers) to
21M (60 offers in the pool tree) and 25M (200 offers). The B+trees have
nodes of 32 entries, and a pool claim scans at most 6 offers, so each action
touches a bounded number of nodes. The scripts offer 50,000,000 gas and a
50,000 ugnot fee per transaction, about twice the highest measured
(25,294,149).

A negative storage delta means the transaction released more bytes than it
added: revoking or claiming a pool offer deletes it.

**One player, three transactions** (`scripts/timed-run.sh`: `Apply`,
`Appeal` with `POOL`, `EnterClub`): 44,870,293 gas and 5,251 bytes (0.53 GNOT
of deposit) against pools of 15; 54,432,744 gas and -1,578 bytes against
full pools. The fees are what the wallet offers: 0.15 GNOT at the scripts'
default.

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
