# JUDGES.md - every claim, checkable

**Bureau 404 runs on gno.land mainnet** (chain ID `gnoland-1`), deployed from
the same key and the same commit as on the Onyx test network. Judged version:
[`gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2`](https://gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2).

## Judge quickstart (2 minutes)

1. Install [Adena](https://adena.app), the gno.land browser wallet, and create
   a wallet.
2. Open **[playbureau404.up.railway.app](https://playbureau404.up.railway.app)**.
   It plays on mainnet by default, where a whole game costs about 1 GNOT in
   network fees and storage. **No GNOT?** Pick **Onyx (free)** at the top of
   the page and get free test tokens at [faucet.gno.land](https://faucet.gno.land)
   (pick **Onyx Faucet**). The game is the same code on both networks.
3. Press **Connect wallet**. The site asks Adena to switch to the network you
   picked.
4. Press **Apply for the permit** and approve it in Adena. **You are
   rejected**, and you get a case number.
5. Read the rules next to it. Two of them disagree: work out which one wins.
   Pick your form and your place, press **Send my appeal** and approve.
   **You are approved. That was the loophole.**

That is all. There is no sign-up, no friend needed and nothing to build.

No wallet? Watch the [80-second demo](https://x.com/0xileri/status/2129921085680304186)
(also on [YouTube](https://youtu.be/bFsBUmqyXok)), then check the claims below,
which need no wallet.

Prefer the contract's own pages?
[Start here](https://gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2:start)
has the same steps ([Onyx copy](https://onyx.testnets.gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2:start)).
On those pages Adena only says that a transaction succeeded, so read the
Bureau's answer on your `:citizen/<address>` page.

The contract's pages say it runs "on a test network". That sentence is part of
the deployed code, which nobody can change (there is no admin), and it was
written before the move to mainnet. The code on mainnet is byte for byte the
code on Onyx (rows M-2 and 9).

## How to check the claims

Clone the repository and run any command in the tables from its root. Nothing
signs or sends a transaction. Most commands only read the public chain and need
just `bash`, `curl` and `awk`. `scripts/mainnet.sh` runs the same read-only
scripts against mainnet instead of Onyx. Rows 2, 10, 12 and L-1 to L-5 run
local tests, which need the Gno toolchain.

```sh
git clone https://github.com/0xileri/bureau404 && cd bureau404
scripts/check-judges.sh        # every row that reads mainnet or Onyx, PASS, FAIL or PENDING
scripts/check-judges.sh --all  # also the local test rows (needs Gno, see docs/deployment.md)
```

`check-judges.sh` reads the tables in this file, runs each command, and looks
for every text in the "Expected" column (spaces are not compared). A row is
PENDING when its command says the thing is scheduled but not there yet. The last
run is saved in [`evidence/judges-check-2026-12-14.txt`](evidence/judges-check-2026-12-14.txt).

`scripts/onyx.sh tx <hash>` prints what a transaction did on Onyx, and
`scripts/mainnet.sh onyx.sh tx <hash>` on mainnet. The links in the tables open
the same transaction as raw JSON on the public RPC.

| | Mainnet (judged) | Onyx (test network) |
|---|---|---|
| Chain ID | `gnoland-1` | `onyx-1` |
| Bureau v2 | [`gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2`](https://gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2) | [same path](https://onyx.testnets.gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2) |
| Grass Club v2 | [`gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/grassclub/v2`](https://gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/grassclub/v2) (in review, row M-6) | [same path](https://onyx.testnets.gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/grassclub/v2) |
| permitcheck | [`gno.land/p/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/permitcheck`](https://gno.land/p/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/permitcheck) | [same path](https://onyx.testnets.gno.land/p/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/permitcheck) |
| Deployed | 2026-12-14 from commit [`121fdba`](https://github.com/0xileri/bureau404/commit/121fdba005318a8e6e69577f37cab38769596f43) ([record](evidence/mainnet-deployment.md)) | 2026-12-06 from commit [`3c618ff`](https://github.com/0xileri/bureau404/commit/3c618ff7990c492cc9a36b7318da5a579a982ad6) ([record](evidence/testnet-deployment.md)) |
| Deployer | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6` | the same address |

Commits `3c618ff` and `121fdba` have the same contract code: everything
between them changed only docs, scripts and the website (`git diff 3c618ff 121fdba -- gno`
prints nothing).

## Claims: mainnet

| # | Claim | Command | Expected in the output | Transaction or page | Checked |
|---|---|---|---|---|---|
| M-1 | Bureau v2, Grass Club v2 and permitcheck were uploaded to mainnet by the testnet deployer's key | `scripts/mainnet.sh onyx.sh tx 6dcb5ba2da2e8bab1db1f384105ec255e5ed9a8e6d488c59ba201b91821b5534 9774a2005ff8f98675985c4bfa837f4717d707e38b8086ea5c1d8562dc69017f 400deef08c21bb7f99810f08af2b43e4ce1626d2f5bbc9f8fd6e382cf5f35723` | `signer:  g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6`<br>`upload:  gno.land/p/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/permitcheck`<br>`upload:  gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2`<br>`upload:  gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/grassclub/v2` | [6dcb5ba2...5534](https://rpc.gno.land/tx?hash=0x6dcb5ba2da2e8bab1db1f384105ec255e5ed9a8e6d488c59ba201b91821b5534), [9774a200...017f](https://rpc.gno.land/tx?hash=0x9774a2005ff8f98675985c4bfa837f4717d707e38b8086ea5c1d8562dc69017f), [400deef0...5723](https://rpc.gno.land/tx?hash=0x400deef08c21bb7f99810f08af2b43e4ce1626d2f5bbc9f8fd6e382cf5f35723) | PASS 2026-12-14 |
| M-2 | The code on mainnet is this repository's code, file for file | `scripts/mainnet.sh onyx.sh source v2`<br>`scripts/mainnet.sh onyx.sh source permitcheck` | `19 identical to gno/bureau2, 0 different`<br>`2 identical to gno/permitcheck, 0 different` | [source on mainnet](https://gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2$source&file=bureau.gno) | PASS 2026-12-14 |
| M-3 | The Bureau is live on mainnet and serving | `scripts/mainnet.sh onyx.sh status`<br>`scripts/mainnet.sh onyx.sh page v2` | `gnoland-1, block`<br>`Now serving notice #` | [Bureau v2 on mainnet](https://gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2) | PASS 2026-12-14 |
| M-4 | On mainnet too, the Licence to Procrastinate opened by itself on 2026-12-14 00:00 UTC | `scripts/mainnet.sh check-dec14.sh` | `Page status:     open`<br>`PASS: open, and nobody sent a transaction to open it.` | [permit page on mainnet](https://gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2:permit/procrastinate) | PASS 2026-12-14 |
| M-5 | On mainnet, the Exit Visa opens on 2026-12-18 01:00 UTC, the minute submissions close | `scripts/mainnet.sh check-dec14.sh exit` | `PASS: open, and nobody sent a transaction to open it.` | [permit page on mainnet](https://gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2:permit/exit) | pending on purpose - opens 2026-12-18 01:00 UTC |
| M-6 | The Grass Club v2 is live on mainnet | `scripts/mainnet.sh onyx.sh live club2` | `live: gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/grassclub/v2` | upload [400deef0...5723](https://rpc.gno.land/tx?hash=0x400deef08c21bb7f99810f08af2b43e4ce1626d2f5bbc9f8fd6e382cf5f35723); status on [gpas.gno.land](https://gpas.gno.land/?path=gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/grassclub/v2) | pending - uploaded 2026-12-14, in the approval service's review queue |
| M-7 | Solo play works on mainnet: the Witness Pool was seeded with 5 offers in each of the five open departments | `scripts/mainnet.sh onyx.sh tx 10e11639935932b47e18ece0cf7fc4db14ac03939ef75d79c46c1a4fe673d7d6 748f75a62a39b3c9660bba3da3f06961dfe911caa26dcd339b90bc2f7d9b047d 7147cd73b1010c8f7739ff47a5e4b35f589fdb71f6777c095a8754b9339d0a77 98b111a1c676a289d26e904f7e10ec05830ea50248299b84c3c14e07eaf82f12 8dd2549eefed43364606f7614442c08d852c27aaaa9a88aab92af4a1d4e94eed` | `OFFERED permit=grass count=5 active=5 pool=5`<br>`OFFERED permit=opinion count=5 active=5 pool=5`<br>`OFFERED permit=busy count=5 active=5 pool=5`<br>`OFFERED permit=forms count=5 active=5 pool=5`<br>`OFFERED permit=procrastinate count=5 active=5 pool=5` | [10e11639...d7d6](https://rpc.gno.land/tx?hash=0x10e11639935932b47e18ece0cf7fc4db14ac03939ef75d79c46c1a4fe673d7d6), [748f75a6...047d](https://rpc.gno.land/tx?hash=0x748f75a62a39b3c9660bba3da3f06961dfe911caa26dcd339b90bc2f7d9b047d), [7147cd73...0a77](https://rpc.gno.land/tx?hash=0x7147cd73b1010c8f7739ff47a5e4b35f589fdb71f6777c095a8754b9339d0a77), [98b111a1...2f12](https://rpc.gno.land/tx?hash=0x98b111a1c676a289d26e904f7e10ec05830ea50248299b84c3c14e07eaf82f12), [8dd2549e...4eed](https://rpc.gno.land/tx?hash=0x8dd2549eefed43364606f7614442c08d852c27aaaa9a88aab92af4a1d4e94eed); [report](evidence/seed-gnoland-1-20261214T224530Z.md); [the pool](https://gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2:pool) | PASS 2026-12-14 |
| M-8 | A wallet won alone on mainnet with the website and Adena: first rejection, two wrong appeals, then approved with a pool witness | `scripts/mainnet.sh onyx.sh page v2 verify/B404-V2-GRASS-1`<br>`scripts/mainnet.sh onyx.sh page v2 citizen/g183m9sx0emw9nxj40z70hmdcr8uqhp7r9f3jthz` | `Holder:     g183m9sx0emw9nxj40z70hmdcr8uqhp7r9f3jthz`<br>`Status:     VALID`<br>`(a stranger from the Witness Pool)`<br>`BORROWED_PAPERWORK`<br>`APPROVED` | [certificate](https://gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2:verify/B404-V2-GRASS-1), [notice 9](https://gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2:notice/9), [citizen page](https://gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2:citizen/g183m9sx0emw9nxj40z70hmdcr8uqhp7r9f3jthz). Our own wallet (the one in row 16), played on 2026-12-15; 4 transactions, 0.99 GNOT | PASS 2026-12-15 |

The game itself was played and measured on Onyx: rows 3 to 16 below are real
transactions there, with the same code. On mainnet, row M-2 shows that the code
is the same. The Bureau's own counters on mainnet started at zero. So far two
mainnet wallets are ours: the deployer, which applied once per department to
seed the pool, and the row M-8 player. **We do not claim any outside player on
mainnet yet** (`scripts/mainnet.sh players.sh`).

## Who has played (Onyx)

From [`evidence/players-2026-12-07.txt`](evidence/players-2026-12-07.txt) and
[`evidence/players-2026-12-12.txt`](evidence/players-2026-12-12.txt):

| | 2026-12-07 | 2026-12-12 |
|---|---:|---:|
| Wallets that have applied | 7 | 9 |
| Wallets that solved at least one loophole | 7 | 8 |
| Permits to Touch Grass issued | 6 | 7 |
| Licenses to Have an Opinion issued | 1 | 1 |
| Certificates of Being Unemployed but Busy issued | 0 | 0 |
| Permits to Fill Out Forms issued | 0 | 0 |
| Witness Pool: open offers | 66 | 65 |
| Witness Pool: offers used by approvals | 6 | 7 |

At least six of the nine wallets are ours: three from the
[smoke test](evidence/smoke-v2-onyx-1-20261206T135844Z.md), one from the
[timed run](evidence/timed-run-onyx-1-20261206T144145Z.md), one from the
[Adena run](evidence/adena-run-onyx-1-20261206.md) and one from the demo video.
Two wallets played for the first time after 2026-12-07: one solved Grass, and
one has applied. **We do not claim any outside player yet.** The script
counts outside players once [`evidence/own-wallets.txt`](evidence/own-wallets.txt)
lists our wallets.

For the numbers now, run:

```sh
scripts/players.sh
```

It reads every page of the on-chain archive, lists each address and what it
solved, and fails if its counts differ from the contract's own.

## Claims: v2 on Onyx, the game played

| # | Claim | Command | Expected in the output | Transaction or page | Checked |
|---|---|---|---|---|---|
| 1 | Bureau v2, Grass Club v2 and permitcheck are deployed and live on Onyx | `scripts/onyx.sh tx 3a09d4deeb178c95153402e9ffaa93e79ab3fb7f58f8212d6bc97402370d26c4 6f388d7c5feb3cb778176b1f2939c63f7b7c123a5a933b0154685f9d4a63cca4 84cc4b70b21310ac271b962d6e6dcea4ec140774c7e71c913cc75ad61fbc01f9`<br>`scripts/onyx.sh page v2` | `upload: gno.land/p/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/permitcheck`<br>`upload: gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2`<br>`upload: gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/grassclub/v2`<br>`Now serving notice #` | [Bureau v2](https://onyx.testnets.gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2), [Grass Club v2](https://onyx.testnets.gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/grassclub/v2), [permitcheck](https://onyx.testnets.gno.land/p/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/permitcheck); uploads [3a09d4de...26c4](https://rpc.onyx.testnets.gno.land/tx?hash=0x3a09d4deeb178c95153402e9ffaa93e79ab3fb7f58f8212d6bc97402370d26c4), [6f388d7c...cca4](https://rpc.onyx.testnets.gno.land/tx?hash=0x6f388d7c5feb3cb778176b1f2939c63f7b7c123a5a933b0154685f9d4a63cca4), [84cc4b70...01f9](https://rpc.onyx.testnets.gno.land/tx?hash=0x84cc4b70b21310ac271b962d6e6dcea4ec140774c7e71c913cc75ad61fbc01f9) | PASS 2026-12-07 |
| 2 | The code is public and tested: 120 tests in 5 packages | `scripts/test.sh` | `120 passed, 0 failed` | [source on chain](https://onyx.testnets.gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2$source); [CI runs](https://github.com/0xileri/bureau404/actions/workflows/ci.yml); [`test-run.log`](evidence/test-run.log) | PASS 2026-12-07 |
| 3 | Every player gets different answers: the same permit gives two wallets two Case References | `scripts/onyx.sh eval v2 'GetCaseRef("g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6","grass")'`<br>`scripts/onyx.sh eval v2 'GetCaseRef("g1dth5r25z8nlskdl27yvd52gvhn6p0vczulh2lg","grass")'` | `("G-1244-4800" string)`<br>`("G-4911-1763" string)` | [notice 1](https://onyx.testnets.gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2:notice/1) ([0d2c9f70...2c4c](https://rpc.onyx.testnets.gno.land/tx?hash=0x0d2c9f70dc53cab398e9a14b4cea65940bc503d0241a56e0c1676fcfd7ac2c4c)), [notice 2](https://onyx.testnets.gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2:notice/2) ([cf414892...84fd](https://rpc.onyx.testnets.gno.land/tx?hash=0xcf4148927730006290e405d55da447dbc3e6be70f2b858fda55ee375e21984fd)) | PASS 2026-12-07 |
| 4 | Copying another player's answer fails: Alice files Bob's form | `scripts/onyx.sh tx a08fa3629fc0c225a9cbfa3a344d695fbc59709a6687eb5663f1bb5ca97718d5` | `call: Appeal("grass", "FORM-THAW-0", "NOT-INDOORS", "POOL")`<br>`result: REJECTED:BORROWED_PAPERWORK notice=5` | [a08fa362...18d5](https://rpc.onyx.testnets.gno.land/tx?hash=0xa08fa3629fc0c225a9cbfa3a344d695fbc59709a6687eb5663f1bb5ca97718d5), [notice 5](https://onyx.testnets.gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2:notice/5) | PASS 2026-12-07 |
| 5 | It can be solved from the published laws alone: two laws conflict, and a third says which wins | `scripts/onyx.sh page v2 laws/grass`<br>`scripts/onyx.sh page v2 laws` | `form listed in Schedule A against the first digit`<br>`form listed in Schedule B against the first digit`<br>`the law bearing the higher number prevails` | [laws of grass](https://onyx.testnets.gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2:laws/grass), [general provisions](https://onyx.testnets.gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2:laws); solved that way by a script: [78d1d288...45bf](https://rpc.onyx.testnets.gno.land/tx?hash=0x78d1d288b2e2205981c6df6045d3306071f21e5f2999eedf1754870dfc8445bf); [worked example](docs/lawbook.md#worked-example-the-permit-to-touch-grass) | PASS 2026-12-07 |
| 6 | You can win alone: a stranger from the Witness Pool is your witness | `scripts/onyx.sh tx 1cd4d580b5e68517635f338b6ee6984ea6d92707c6886a8292869c2f0f4c13a2 78d1d288b2e2205981c6df6045d3306071f21e5f2999eedf1754870dfc8445bf` | `"POOL")`<br>`result: APPROVED:B404-V2-GRASS-1`<br>`result: APPROVED:B404-V2-GRASS-3` | [1cd4d580...13a2](https://rpc.onyx.testnets.gno.land/tx?hash=0x1cd4d580b5e68517635f338b6ee6984ea6d92707c6886a8292869c2f0f4c13a2), [78d1d288...45bf](https://rpc.onyx.testnets.gno.land/tx?hash=0x78d1d288b2e2205981c6df6045d3306071f21e5f2999eedf1754870dfc8445bf), [the pool](https://onyx.testnets.gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2:pool) | PASS 2026-12-07 |
| 7 | A wrong answer never uses up a pool offer: 2 offers, 3 wrong appeals, 1 approval, 1 new offer, and the pool holds 2 | `scripts/onyx.sh tx 3eb682d2584383d369c65e13f494f46c1463bd24ca124b49a5ce423e56ad7f3e 9bb0bb6b2f9a9e2af65e6ae28917a1845195965f038c6d69c8c9e7f92d6416ba 6dd0380dde1d38f6c544820b6ba5ac6c5eca7f61d779d92a75dfff7d13ef0320 a08fa3629fc0c225a9cbfa3a344d695fbc59709a6687eb5663f1bb5ca97718d5 1cd4d580b5e68517635f338b6ee6984ea6d92707c6886a8292869c2f0f4c13a2 968e4da0c00eb60f78290ad25e8ac818ab18af24d7b1d4ba426a37a44be2df1f` | `OFFERED permit=grass count=2 active=2 pool=2`<br>`REJECTED:WRONG_FORM`<br>`REJECTED:SUPERSEDED_FORM`<br>`REJECTED:BORROWED_PAPERWORK`<br>`APPROVED:B404-V2-GRASS-1`<br>`OFFERED permit=grass count=1 active=1 pool=2` | [3eb682d2...7f3e](https://rpc.onyx.testnets.gno.land/tx?hash=0x3eb682d2584383d369c65e13f494f46c1463bd24ca124b49a5ce423e56ad7f3e), [9bb0bb6b...16ba](https://rpc.onyx.testnets.gno.land/tx?hash=0x9bb0bb6b2f9a9e2af65e6ae28917a1845195965f038c6d69c8c9e7f92d6416ba), [6dd0380d...0320](https://rpc.onyx.testnets.gno.land/tx?hash=0x6dd0380dde1d38f6c544820b6ba5ac6c5eca7f61d779d92a75dfff7d13ef0320), [a08fa362...18d5](https://rpc.onyx.testnets.gno.land/tx?hash=0xa08fa3629fc0c225a9cbfa3a344d695fbc59709a6687eb5663f1bb5ca97718d5), [1cd4d580...13a2](https://rpc.onyx.testnets.gno.land/tx?hash=0x1cd4d580b5e68517635f338b6ee6984ea6d92707c6886a8292869c2f0f4c13a2), [968e4da0...df1f](https://rpc.onyx.testnets.gno.land/tx?hash=0x968e4da0c00eb60f78290ad25e8ac818ab18af24d7b1d4ba426a37a44be2df1f) | PASS 2026-12-07 |
| 8 | The free preview does not give the answer away: it accepts nonsense answers too | `scripts/onyx.sh eval v2 'PreviewAppeal("g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6","opinion","FORM-WRONG","NOWHERE","POOL")'` | `READY_TO_FILE appeals_left_after=` | the open file it checks: [178db7c5...a603](https://rpc.onyx.testnets.gno.land/tx?hash=0x178db7c52ae89fe54252a81de4b794127231a7a694df801820dfa04b2b5fa603), [notice 9](https://onyx.testnets.gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2:notice/9) | PASS 2026-12-07 |
| 9 | There is no admin: these 7 functions are every way to change the Bureau, none of them sets a rule or approves someone else, and the code on chain is this code | `grep -rhE --exclude=*_test.gno '^func [A-Z][A-Za-z]*\(cur realm' gno/bureau2`<br>`scripts/onyx.sh source v2` | `func Apply(`<br>`func AuthorizeWitness(`<br>`func RevokeWitness(`<br>`func Appeal(`<br>`func ReopenFile(`<br>`func OfferPoolWitness(`<br>`func RevokePoolWitness(`<br>`19 identical to gno/bureau2, 0 different` | [source on chain](https://onyx.testnets.gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2$source&file=bureau.gno); upload [6f388d7c...cca4](https://rpc.onyx.testnets.gno.land/tx?hash=0x6f388d7c5feb3cb778176b1f2939c63f7b7c123a5a933b0154685f9d4a63cca4) | PASS 2026-12-07 |
| 10 | Another contract cannot act for you: relayed calls are refused | `scripts/local-e2e.sh` | `ERROR:USER_SIGNATURE_REQUIRED`<br>`all 73 checks passed` | local chain only, because the hostile test contract is never deployed. The guard on chain: [bureau.gno](https://onyx.testnets.gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2$source&file=bureau.gno). [CI runs](https://github.com/0xileri/bureau404/actions/workflows/ci.yml); [report](evidence/local-e2e-v2-report.md) | PASS 2026-12-07 |
| 11 | Another contract checks the permit in the same transaction: the Grass Club lets in holders only | `scripts/onyx.sh tx 5fc89d209c9f21f3c88fbf434eae67da73631e5b6ae9de41cf2873f0844825cb 48aad279427b5422e96f4176acd9232c30372ea0391f7a474054c651df9772ba` | `call: EnterClub()`<br>`result: WELCOME`<br>`result: DENIED:GRASS_PERMIT_REQUIRED` | [5fc89d20...25cb](https://rpc.onyx.testnets.gno.land/tx?hash=0x5fc89d209c9f21f3c88fbf434eae67da73631e5b6ae9de41cf2873f0844825cb), [48aad279...72ba](https://rpc.onyx.testnets.gno.land/tx?hash=0x48aad279427b5422e96f4176acd9232c30372ea0391f7a474054c651df9772ba), [members](https://onyx.testnets.gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/grassclub/v2) | PASS 2026-12-07 |
| 12 | Any realm can do the same with the permitcheck package | `cd gno && gno test ./permitcheck`<br>`scripts/onyx.sh source permitcheck` | `ok ./permitcheck`<br>`2 identical to gno/permitcheck, 0 different` | [permitcheck](https://onyx.testnets.gno.land/p/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/permitcheck); upload [3a09d4de...26c4](https://rpc.onyx.testnets.gno.land/tx?hash=0x3a09d4deeb178c95153402e9ffaa93e79ab3fb7f58f8212d6bc97402370d26c4); [10-line example](docs/integration.md) | PASS 2026-12-07 |
| 13 | A new department opens by itself on 2026-12-14 00:00 UTC (`OpensAt` 1797206400): the Licence to Procrastinate | `scripts/check-dec14.sh` | `PASS: open, and nobody sent a transaction to open it.` | [permit page](https://onyx.testnets.gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2:permit/procrastinate); `rules.gno` line 286 [on chain](https://onyx.testnets.gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2$source&file=rules.gno); upload [6f388d7c...cca4](https://rpc.onyx.testnets.gno.land/tx?hash=0x6f388d7c5feb3cb778176b1f2939c63f7b7c123a5a933b0154685f9d4a63cca4) | PASS 2026-12-14 |
| 14 | One fresh wallet went from its first rejection to `WELCOME` in three transactions, inside 7 blocks | `scripts/onyx.sh tx 909dab51d20bea7845da4b48801b5059a0c17217e81bf282601d74975175c148 78d1d288b2e2205981c6df6045d3306071f21e5f2999eedf1754870dfc8445bf 9117de34fca43804d2680031756c90beb4e40c814314837aac22cd1f00ad392d` | `height: 1668177`<br>`result: REJECTED:PRIOR_REJECTION_REQUIRED notice=20`<br>`result: APPROVED:B404-V2-GRASS-3`<br>`height: 1668183`<br>`result: WELCOME` | [909dab51...c148](https://rpc.onyx.testnets.gno.land/tx?hash=0x909dab51d20bea7845da4b48801b5059a0c17217e81bf282601d74975175c148), [78d1d288...45bf](https://rpc.onyx.testnets.gno.land/tx?hash=0x78d1d288b2e2205981c6df6045d3306071f21e5f2999eedf1754870dfc8445bf), [9117de34...392d](https://rpc.onyx.testnets.gno.land/tx?hash=0x9117de34fca43804d2680031756c90beb4e40c814314837aac22cd1f00ad392d). Our script measured 28.459 s of wall time; that figure is [our own log](evidence/timed-run-onyx-1-20261206T144145Z.md), not on chain | PASS 2026-12-07 |
| 15 | Those three transactions cost 44,227,520 gas and 5,266 bytes of storage | `scripts/onyx.sh tx 909dab51d20bea7845da4b48801b5059a0c17217e81bf282601d74975175c148 78d1d288b2e2205981c6df6045d3306071f21e5f2999eedf1754870dfc8445bf 9117de34fca43804d2680031756c90beb4e40c814314837aac22cd1f00ad392d` | `total: 3 transactions, 44227520 gas, 5266 bytes` | [909dab51...c148](https://rpc.onyx.testnets.gno.land/tx?hash=0x909dab51d20bea7845da4b48801b5059a0c17217e81bf282601d74975175c148), [78d1d288...45bf](https://rpc.onyx.testnets.gno.land/tx?hash=0x78d1d288b2e2205981c6df6045d3306071f21e5f2999eedf1754870dfc8445bf), [9117de34...392d](https://rpc.onyx.testnets.gno.land/tx?hash=0x9117de34fca43804d2680031756c90beb4e40c814314837aac22cd1f00ad392d); [more gas figures](evidence/gas-results.md) | PASS 2026-12-07 |
| 16 | It plays with a browser wallet: two wallets used Adena, the second one in the demo video | `scripts/onyx.sh tx 53675fe8c7f51f5a9bbf4b15c04e3386cae70997a4bba53ce99e8f7a3bb31862 9f1fb1237d3bcb29c80b04d9ca3bc4dbbac30c6d96e14ba360a69704e7af487d 34babd51ccfcfa570d7dfa47fdfca1b441d7f1ffb325a484e6c71278f0db608d`<br>`scripts/onyx.sh tx 9f8295f1c9d17942dd6502c7416bb022c50a8186de5f3cf8027a9cd633efc72c c902f3318199f0c947256e3e5c64a922bdd49275654cb7d7e31039cd807f6f88 b43c413b64f6f186f512caed2865a3219cd70029312858438715ce845d236491` | `signer: g183m9sx0emw9nxj40z70hmdcr8uqhp7r9f3jthz`<br>`result: APPROVED:B404-V2-GRASS-4`<br>`signer: g1x3cc9l0jlhvgmqr83ys97azers5djty34329kn`<br>`result: APPROVED:B404-V2-GRASS-6`<br>`result: WELCOME` | [53675fe8...1862](https://rpc.onyx.testnets.gno.land/tx?hash=0x53675fe8c7f51f5a9bbf4b15c04e3386cae70997a4bba53ce99e8f7a3bb31862), [9f1fb123...487d](https://rpc.onyx.testnets.gno.land/tx?hash=0x9f1fb1237d3bcb29c80b04d9ca3bc4dbbac30c6d96e14ba360a69704e7af487d), [34babd51...608d](https://rpc.onyx.testnets.gno.land/tx?hash=0x34babd51ccfcfa570d7dfa47fdfca1b441d7f1ffb325a484e6c71278f0db608d) ([notes](evidence/adena-run-onyx-1-20261206.md)); [9f8295f1...c72c](https://rpc.onyx.testnets.gno.land/tx?hash=0x9f8295f1c9d17942dd6502c7416bb022c50a8186de5f3cf8027a9cd633efc72c), [c902f331...6f88](https://rpc.onyx.testnets.gno.land/tx?hash=0xc902f3318199f0c947256e3e5c64a922bdd49275654cb7d7e31039cd807f6f88), [b43c413b...6491](https://rpc.onyx.testnets.gno.land/tx?hash=0xb43c413b64f6f186f512caed2865a3219cd70029312858438715ce845d236491) ([video](https://x.com/0xileri/status/2129921085680304186)). Which wallet app signed is not recorded on chain | PASS 2026-12-07 |
| 17 | The last department, the Exit Visa, opens on 2026-12-18 01:00 UTC (`OpensAt` 1797555600), the minute submissions close, on purpose | `scripts/check-dec14.sh exit` | `PASS: open, and nobody sent a transaction to open it.` | [permit page](https://onyx.testnets.gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2:permit/exit); `rules.gno` line 316 [on chain](https://onyx.testnets.gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2$source&file=rules.gno); upload [6f388d7c...cca4](https://rpc.onyx.testnets.gno.land/tx?hash=0x6f388d7c5feb3cb778176b1f2939c63f7b7c123a5a933b0154685f9d4a63cca4) | pending on purpose - opens 2026-12-18 01:00 UTC |

### Row 13: the department that opens on 2026-12-14

Nobody had to send a transaction:
the opening time is a constant in the deployed source, and the contract
compares it with the block time. Run
`scripts/check-dec14.sh`, or this query, which needs only `gnokey`:

```sh
gnokey query vm/qrender -remote https://rpc.onyx.testnets.gno.land:443 \
  -data 'gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2:permit/procrastinate'
```

Before 2026-12-14 00:00 UTC the page said `| Status | opens 2026-12-14 00:00 UTC |`. Now it says
`| Status | open |` and shows an Apply link. The source line:

```go
OpensAt:    1797206400, // 2026-12-14 00:00 UTC
```

Result on 2026-12-14 (block 1854907, 12:48 UTC): `Page status:     open`,
`Apply link:      shown`, `PASS: open, and nobody sent a transaction to open it.`
On mainnet the same check passes too (row M-4).

### Row 17: the department that opens when submissions close

This one opens after the deadline on purpose: 2026-12-18 01:00 UTC is the
minute submissions close. It shows that the Bureau keeps to its own schedule
when nobody is there to run it. The proof that it is scheduled is this line of
[`rules.gno`](gno/bureau2/rules.gno#L316), which `scripts/check-dec14.sh exit`
reads from the source on chain:

```go
OpensAt:    1797555600, // 2026-12-18 01:00 UTC
```

## Claims: v1, the first version, still live

| # | Claim | Command | Expected in the output | Transaction or page | Checked |
|---|---|---|---|---|---|
| V1-1 | Bureau v1 is deployed and live | `scripts/onyx.sh tx f5f0d6e1fcc2148f73456c6ec6c29020638af77ee9ff9d07a71e60711d6ecff3`<br>`scripts/onyx.sh page v1` | `upload: gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1`<br>`Permission denied. Find the loophole.` | [f5f0d6e1...cff3](https://rpc.onyx.testnets.gno.land/tx?hash=0xf5f0d6e1fcc2148f73456c6ec6c29020638af77ee9ff9d07a71e60711d6ecff3), [Bureau v1](https://onyx.testnets.gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1) | PASS 2026-12-07 |
| V1-2 | Grass Club v1 is deployed and live | `scripts/onyx.sh tx f58fe78fbaf75dc64baa01cb8f697123108907d03d59827c2a908bef6855912f`<br>`scripts/onyx.sh page club1` | `upload: gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/grassclub/v1`<br>`# The Grass Club` | [f58fe78f...912f](https://rpc.onyx.testnets.gno.land/tx?hash=0xf58fe78fbaf75dc64baa01cb8f697123108907d03d59827c2a908bef6855912f), [Grass Club v1](https://onyx.testnets.gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/grassclub/v1) | PASS 2026-12-07 |
| V1-3 | A first application is always rejected, and the rejection is recorded | `scripts/onyx.sh tx 409708ab92f95f030b0366e938dd41c73b99b0ed4626b31f907be4375ca28e1c` | `call: Apply("grass")`<br>`REJECTED:PRIOR_REJECTION_REQUIRED notice=1 appeals_left=8` | [409708ab...8e1c](https://rpc.onyx.testnets.gno.land/tx?hash=0x409708ab92f95f030b0366e938dd41c73b99b0ed4626b31f907be4375ca28e1c) | PASS 2026-12-07 |
| V1-4 | A wrong form is rejected with its own reason | `scripts/onyx.sh tx 9c6d1797e71039b99b11e099d4d9e60c363c6093a692ff4884e0955282c70804` | `call: Appeal("grass", "FORM-1", "OUTDOORS", "")`<br>`REJECTED:WRONG_FORM notice=3 appeals_left=7` | [9c6d1797...0804](https://rpc.onyx.testnets.gno.land/tx?hash=0x9c6d1797e71039b99b11e099d4d9e60c363c6093a692ff4884e0955282c70804) | PASS 2026-12-07 |
| V1-5 | A wrong declaration is rejected with its own reason | `scripts/onyx.sh tx 6545d4a0883cdcbcbf32ee92f1c126d0708f644bcba6494101a035a32bebb829` | `call: Appeal("grass", "FORM-404", "INDOORS", "")`<br>`REJECTED:WRONG_DECLARATION notice=4 appeals_left=6` | [6545d4a0...b829](https://rpc.onyx.testnets.gno.land/tx?hash=0x6545d4a0883cdcbcbf32ee92f1c126d0708f644bcba6494101a035a32bebb829) | PASS 2026-12-07 |
| V1-6 | Naming a witness who did not consent is not enough | `scripts/onyx.sh tx 88833dcca2ce2d1a9c06b91083814f01f6fadf7044e57edbab94e5d23acb49db` | `REJECTED:NO_WITNESS_CONSENT notice=5 appeals_left=5` | [88833dcc...49db](https://rpc.onyx.testnets.gno.land/tx?hash=0x88833dcca2ce2d1a9c06b91083814f01f6fadf7044e57edbab94e5d23acb49db) | PASS 2026-12-07 |
| V1-7 | Consent is explicit and can be revoked until it is used: Bob agrees, revokes, and Alice is rejected | `scripts/onyx.sh tx 2fa8a5859671f58ed0da541aa41e24315df0545bbf708c5d6c2d3ba82243ffc1 18746079ca457da3aea6be8c5741ed8d78d26290ac371359ab4202761e02c40b 217722e9c869be077c18eb1bf647bdbc8f409bf43b183e2cc12427267e1aa617` | `result: AUTHORIZED`<br>`slots_left=19`<br>`result: REVOKED`<br>`REJECTED:WITNESS_CONSENT_REVOKED notice=6` | [2fa8a585...ffc1](https://rpc.onyx.testnets.gno.land/tx?hash=0x2fa8a5859671f58ed0da541aa41e24315df0545bbf708c5d6c2d3ba82243ffc1), [18746079...c40b](https://rpc.onyx.testnets.gno.land/tx?hash=0x18746079ca457da3aea6be8c5741ed8d78d26290ac371359ab4202761e02c40b), [217722e9...a617](https://rpc.onyx.testnets.gno.land/tx?hash=0x217722e9c869be077c18eb1bf647bdbc8f409bf43b183e2cc12427267e1aa617) | PASS 2026-12-07 |
| V1-8 | A correct appeal is approved by the contract itself | `scripts/onyx.sh tx 6db3cfc442eac21e28c9fa55876f9acaf2c6627a962a7106f49a7657db7f2cbf` | `APPROVED:B404-V1-GRASS-1 notice=7` | [6db3cfc4...2cbf](https://rpc.onyx.testnets.gno.land/tx?hash=0x6db3cfc442eac21e28c9fa55876f9acaf2c6627a962a7106f49a7657db7f2cbf) | PASS 2026-12-07 |
| V1-9 | One permit per citizen, and a used consent cannot be revoked | `scripts/onyx.sh tx 1175b03081eca3585e031e01f59b70646fa7e02071de6f942682a8f7bb712b5b 97e5d5a0f3e415d5b6d8f925823f3668039d0c093aa181a576582734992c9078` | `ALREADY_ISSUED:B404-V1-GRASS-1`<br>`ERROR:CONSENT_ALREADY_USED` | [1175b030...2b5b](https://rpc.onyx.testnets.gno.land/tx?hash=0x1175b03081eca3585e031e01f59b70646fa7e02071de6f942682a8f7bb712b5b), [97e5d5a0...9078](https://rpc.onyx.testnets.gno.land/tx?hash=0x97e5d5a0f3e415d5b6d8f925823f3668039d0c093aa181a576582734992c9078) | PASS 2026-12-07 |
| V1-10 | Another contract checks the permit in the same transaction | `scripts/onyx.sh tx a0d5422912a3e7c8312aff8b5e09c90fe2aaeceaa4bef6dfec03ab22798d9abc 2af5751aa2e897d290d8e726d1fc94ec85225280f014b476b8006e07616364f8` | `result: WELCOME`<br>`result: DENIED:GRASS_PERMIT_REQUIRED` | [a0d54229...9abc](https://rpc.onyx.testnets.gno.land/tx?hash=0xa0d5422912a3e7c8312aff8b5e09c90fe2aaeceaa4bef6dfec03ab22798d9abc), [2af5751a...64f8](https://rpc.onyx.testnets.gno.land/tx?hash=0x2af5751aa2e897d290d8e726d1fc94ec85225280f014b476b8006e07616364f8) | PASS 2026-12-07 |
| V1-11 | Witnessing goes both ways: Alice, now approved, vouches for Bob | `scripts/onyx.sh tx dd170b026ba11db9cb6e3489cbb002d0a39435d7360a3834e339ebcc17a025b2 d6f902a8db20abaa986f61675c71c8dc321a0d5f798edae934ffde819eb82d74 153bb3f46b168bc986e7c2b01d770c89ded45c5852c376814d7896108dd994f6` | `result: AUTHORIZED`<br>`APPROVED:B404-V1-GRASS-2 notice=10`<br>`result: WELCOME` | [dd170b02...25b2](https://rpc.onyx.testnets.gno.land/tx?hash=0xdd170b026ba11db9cb6e3489cbb002d0a39435d7360a3834e339ebcc17a025b2), [d6f902a8...2d74](https://rpc.onyx.testnets.gno.land/tx?hash=0xd6f902a8db20abaa986f61675c71c8dc321a0d5f798edae934ffde819eb82d74), [153bb3f4...94f6](https://rpc.onyx.testnets.gno.land/tx?hash=0x153bb3f46b168bc986e7c2b01d770c89ded45c5852c376814d7896108dd994f6) | PASS 2026-12-07 |
| V1-12 | Anyone can verify a permit | `scripts/onyx.sh page v1 verify/B404-V1-GRASS-1` | `Status: VALID`<br>`Holder: g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6` | [verify page](https://onyx.testnets.gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1:verify/B404-V1-GRASS-1); issued by [6db3cfc4...2cbf](https://rpc.onyx.testnets.gno.land/tx?hash=0x6db3cfc442eac21e28c9fa55876f9acaf2c6627a962a7106f49a7657db7f2cbf) | PASS 2026-12-07 |
| V1-13 | Anyone can query the register for free | `scripts/onyx.sh eval v1 'HasPermit("g1dth5r25z8nlskdl27yvd52gvhn6p0vczulh2lg","grass")'` | `(true bool)` | [citizen page](https://onyx.testnets.gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1:citizen/g1dth5r25z8nlskdl27yvd52gvhn6p0vczulh2lg); issued by [d6f902a8...2d74](https://rpc.onyx.testnets.gno.land/tx?hash=0xd6f902a8db20abaa986f61675c71c8dc321a0d5f798edae934ffde819eb82d74) | PASS 2026-12-07 |
| V1-14 | A made-up permit number is not on file | `scripts/onyx.sh page v1 verify/B404-V1-GRASS-999999` | `Status: NOT FOUND` | [verify page](https://onyx.testnets.gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1:verify/B404-V1-GRASS-999999) | PASS 2026-12-07 |
| V1-15 | Every rejection is in a public archive | `scripts/onyx.sh page v1 archive` | `Archive of Notices`<br>`PRIOR_REJECTION_REQUIRED` | [archive](https://onyx.testnets.gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1:archive) | PASS 2026-12-07 |

Full tables: [`evidence/smoke-onyx-1-20261204T220047Z.md`](evidence/smoke-onyx-1-20261204T220047Z.md)
(32 of 41 checks passed; the notes under it trace all nine failures to
passwords refused before signing, not to the contracts) and
[`evidence/smoke-finish-onyx-1-20261204T230939Z.md`](evidence/smoke-finish-onyx-1-20261204T230939Z.md)
(19 of 21; Charlie's two steps were not sent).

## Claims: local tests

These need the Gno toolchain (`v1.8.0-rc.1`, commit `fc79041f4`,
[install](docs/deployment.md)). CI runs the same scripts on every push.

| # | Claim | Command | Expected in the output | Transaction or page | Checked |
|---|---|---|---|---|---|
| L-1 | The pool rules are tested: limits, solo approval, skipping your own offers, an empty pool, withdrawing | `cd gno && gno test -v ./bureau2` | `--- PASS: TestPoolOfferBounds`<br>`--- PASS: TestPoolSoloApproval`<br>`--- PASS: TestPoolSkipsSelf`<br>`--- PASS: TestPoolEmptyIsError`<br>`--- PASS: TestPoolRevoke` | [pool.gno on chain](https://onyx.testnets.gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2$source&file=pool.gno) | PASS 2026-12-07 |
| L-2 | The puzzles are tested: each department's rule, and each near miss | `cd gno && gno test -v ./bureau2` | `--- PASS: TestTwoCitizensDiffer`<br>`--- PASS: TestBusyStaleShift`<br>`--- PASS: TestFormsSelfDoubt`<br>`--- PASS: TestProcrastinateErratum`<br>`--- PASS: TestExitMoodDigitSum` | [rules.gno on chain](https://onyx.testnets.gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2$source&file=rules.gno) | PASS 2026-12-07 |
| L-3 | A call that answers `ERROR:` changes nothing: the tests compare the whole state before and after | `cd gno && gno test -v ./bureau2` | `--- PASS: TestBusyLunchIsErrorAndNotCounted`<br>`--- PASS: TestWeeklyNotYetOpen` | [helpers_test.gno on chain](https://onyx.testnets.gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2$source&file=helpers_test.gno) | PASS 2026-12-07 |
| L-4 | The whole game runs on a fresh local chain, v1 and v2 | `scripts/local-e2e.sh` | `all 46 checks passed`<br>`all 73 checks passed` | [CI runs](https://github.com/0xileri/bureau404/actions/workflows/ci.yml); reports for [v1](evidence/local-e2e-report.md) and [v2](evidence/local-e2e-v2-report.md) | PASS 2026-12-07 |
| L-5 | Deploying, testing, seeding and timing work under Onyx's own rules | `scripts/rehearse-onyx.sh` | `all 64 checks passed` | [CI runs](https://github.com/0xileri/bureau404/actions/workflows/ci.yml); [report](evidence/rehearsal-onyx-v2.md) | PASS 2026-12-07 |

## Known limitations

- Each approval with `POOL` uses one offer. Once a pool is empty,
  `Appeal(..., "POOL")` answers `ERROR:POOL_EMPTY`, which records nothing,
  until approved citizens offer more.
- Addresses are not people. One person with two wallets can witness for
  themselves, and the pool makes solo play easy on purpose. Do not use these
  permits where one person must count once.
- Anyone can compute anyone's answers: the salt, addresses and heights are
  public. Copying someone else's answer still fails (`BORROWED_PAPERWORK`).
- Onyx and mainnet let only a few listed addresses send MsgRun, so every action
  there is a single call. The MsgRun path is covered on local chains.
- The contract's pages say it runs "on a test network". That text is in the
  deployed code, which cannot be changed, and predates the move to mainnet.
- Until the Grass Club v2 is approved on mainnet (row M-6), a mainnet player can
  win the permit but not yet enter the club; the website says so.
- In the v1 smoke test, Charlie's three signatures were never sent (his key's
  password was refused). Everything else ran.
- The permits are fiction and confer no rights.
