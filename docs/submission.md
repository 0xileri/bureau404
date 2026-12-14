# Submission

Text and links for the DoraHacks form (Gnome Tavern). The entry is v2; v1
stays live on Onyx as the first version. The fields to paste into the BUIDL
page are in [`buidl-page.md`](buidl-page.md).

**Name:** Bureau 404

**Tagline:** Permission denied. Find the loophole.

**One line:** An on-chain government that rejects everything, and the only
way to get approved is to read its source code, because on gno.land the
source code is the law.

**Short description:** Bureau 404 is a satirical on-chain bureaucracy. You
apply for an absurd permit, such as the Permit to Touch Grass, and you are
always rejected first, in a real transaction with a numbered notice. The notice
cites a law, the laws are published by the realm, and they contradict each
other in ways you can use. Each citizen gets a Case Reference that picks
their own answers, so copying a neighbour's paperwork is rejected as
`BORROWED_PAPERWORK`. A stranger's signed offer from the Witness Pool
vouches for you, the contract approves you with no clerk and no admin, and
other realms can check your nontransferable permit in the same transaction.

**Try it (one wallet, three signatures):** apply, appeal through the Witness
Pool, enter the Grass Club. On Onyx a fresh wallet went from its first
rejection to `WELCOME` in 28.5 seconds, signing with `gnokey` from a script
that worked out the answers
([timed run](../evidence/timed-run-onyx-1-20261206T144145Z.md)). The
design target for a person reading the laws is under a minute; that has not
been timed.

**Why gno.land:**

- The puzzle is the source. The laws and some schedules are on the realm's
  pages; other schedules are only in its source files, which gnoweb shows to
  everyone.
- The pages are the realm's own Markdown. There is no backend, indexer,
  database, oracle or token.
- Credentials compose. The Grass Club gates entry on a Bureau permit with
  one call to the pure package `permitcheck`, and any realm can do the same
  ([`docs/integration.md`](integration.md)).
- Nobody runs it. There are no admin keys, and the last two of the six
  departments open on dates fixed in the source: 2026-12-14 00:00 UTC and
  2026-12-18 01:00 UTC, the minute submissions close.

**Numbers, all checkable from [`JUDGES.md`](../JUDGES.md):**

- 120 test functions in 5 packages, all passing (`scripts/test.sh`).
- On Onyx, the three-wallet smoke test passed all 64 checks with 24 signed
  transactions
  ([report](../evidence/smoke-v2-onyx-1-20261206T135844Z.md)).
- Three transactions from rejection to `WELCOME`: 44,227,520 gas and 5,266
  bytes of storage.

**Category:** Gaming / social application / composable credentials (pick the
closest category the organizers offer).

**What is original here:** the game design and copy; the Bureau realms (laws
and schedules, per-citizen Case References, the witness consent protocol and
Witness Pool, the appeal evaluator, the compact state layout, the Markdown
interface); the `permitcheck` package; the Grass Club integration realms; the
test suite; the local end-to-end, deployment, rehearsal, seeding and timing
scripts. Built with the Gno toolchain, and imports the on-chain packages
`gno.land/p/nt/bptree/v0` and (in tests) `gno.land/p/nt/testutils/v0` from the
gnolang/gno repository, which is published under the GNO Network General
Public License (version 6 or later). No upstream source is copied into this
repository.

**Known limits:** the Witness Pool can run dry (15 offers per open permit
were seeded on 2026-12-06, and each solo approval uses one); anyone can
compute anyone's answers from public data, which is the design; addresses are
not people; signing with Adena is tested with two wallets only, both ours; the
Grass Club is our own example, not outside adoption. The full list is in the
[README](../README.md#honest-limitations).

**Disclaimer:** Bureau 404 is satire. It is not a real government, identity
authority or official gno.land product, and its permits confer no rights.

## Links

Everything here is live.

- Website: https://playbureau404.up.railway.app
- Mainnet (judged): https://gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2 (start: https://gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2:start). Deployment record: ../evidence/mainnet-deployment.md
- Start here on Onyx (free): https://onyx.testnets.gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2:start
- Bureau v2: https://onyx.testnets.gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2
- Grass Club v2: https://onyx.testnets.gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/grassclub/v2
- permitcheck: https://onyx.testnets.gno.land/p/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/permitcheck
- Repository: https://github.com/0xileri/bureau404
- Judges' guide: https://github.com/0xileri/bureau404/blob/main/JUDGES.md
- Demo video (80 seconds): https://x.com/0xileri/status/2129921085680304186
- The same video on YouTube: https://youtu.be/bFsBUmqyXok
- Website mirror (GitHub Pages): https://0xileri.github.io/bureau404/
- Release tag: https://github.com/0xileri/bureau404/tree/v2.0.0
- v1 (first version, needs a friend as witness): https://onyx.testnets.gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1
  and https://onyx.testnets.gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/grassclub/v1
- Read-only browse of a v1 game on a private dev chain (not the testnet):
  https://bureau404.up.railway.app

## v2 deployment transactions

Network `onyx-1`, 2026-12-06, from commit
`3c618ff7990c492cc9a36b7318da5a579a982ad6`. A transaction opens at
`https://rpc.onyx.testnets.gno.land/tx?hash=0x<hex hash>`.

| Package | Height | Hex hash |
|---|---:|---|
| permitcheck | 1,662,177 | `3a09d4deeb178c95153402e9ffaa93e79ab3fb7f58f8212d6bc97402370d26c4` |
| Bureau v2 | 1,662,304 | `6f388d7c5feb3cb778176b1f2939c63f7b7c123a5a933b0154685f9d4a63cca4` |
| Grass Club v2 | 1,662,497 | `84cc4b70b21310ac271b962d6e6dcea4ec140774c7e71c913cc75ad61fbc01f9` |

The v1 transactions and everything else about both deployments are in
[`evidence/testnet-deployment.md`](../evidence/testnet-deployment.md).

## Pre-submission checklist

Submissions close 2026-12-18 01:00 UTC. Plan to submit by 2026-12-16.

- [ ] Organizer rules, deadline and categories rechecked on DoraHacks,
      including any rule about disclosing AI assistance.
- [x] Deployed to mainnet from the testnet key (rule of 2026-12-11): Bureau v2
      and permitcheck live, Grass Club v2 in review
      ([record](../evidence/mainnet-deployment.md)).
- [ ] The two mainnet lines pasted at the top of the BUIDL Details
      ([fields](buidl-page.md)).
- [ ] The mainnet Witness Pool seeded (`scripts/seed-pool.sh`), so solo
      players can win on mainnet.
- [ ] Grass Club v2 enabled on mainnet (JUDGES.md row M-6).
- [ ] Onyx still serves Bureau v2, Grass Club v2 and permitcheck; if it was
      reset, redeploy and refresh the evidence.
- [ ] The `grass` Witness Pool still has offers (`bureau404/v2:pool`); top it
      up with `OfferPoolWitness` if it is low.
- [x] Video recorded from the live v2 realms on Onyx, not a local chain, and
      its link added above and in the README.
- [x] GIF added to the README.
- [x] Release tag pushed and its link added above.
- [ ] Every link above opened in a private window.
- [ ] Screenshot of the DoraHacks confirmation kept.
