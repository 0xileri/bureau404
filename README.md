<picture>
  <source media="(prefers-color-scheme: dark)" srcset="web/brand/logo-white.svg">
  <img src="web/brand/logo-black.svg" alt="Bureau 404" height="64">
</picture>

# Bureau 404

## [Play now](https://playbureau404.up.railway.app) · [Watch the 80-second demo](https://x.com/0xileri/status/2129921085680304186)

**Permission denied. Find the loophole.** Bureau 404 is an on-chain
government on [gno.land](https://gno.land) that rejects everything, and the
only way to get approved is to read its source code, because on gno.land the
source code is the law.

**Live on gno.land mainnet** (`gnoland-1`) at
[`gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2`](https://gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2),
with a free copy of the same code on the Onyx test network. Every claim is
checkable in [JUDGES.md](JUDGES.md).

[![The website: a rejected application, the rules, the right form and place, and an approved permit](docs/demo.gif)](https://x.com/0xileri/status/2129921085680304186)

The demo is also on [YouTube](https://youtu.be/bFsBUmqyXok). Both it and the
GIF were recorded with Adena on Onyx, with the waiting shortened. The voice
is synthetic.

> **Disclaimer.** Satire. Not a real government, identity authority or
> official gno.land product. Permits confer no rights.

## Try it in 60 seconds

One wallet, three signatures. You need [Adena](https://adena.app) and either
about 1 GNOT on mainnet (`gnoland-1`), or free test GNOT on Onyx (`onyx-1`,
RPC `https://rpc.onyx.testnets.gno.land:443`) from
[faucet.gno.land](https://faucet.gno.land). The website has a switch at the
top for the network.

| | |
|---|---|
| Website (the first permit, v2) | [playbureau404.up.railway.app](https://playbureau404.up.railway.app): mainnet by default, Onyx for free |
| Play v2 on mainnet | [Bureau v2 on mainnet](https://gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2:start) · [Grass Club v2](https://gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/grassclub/v2) (in review on mainnet, see JUDGES.md row M-6) |
| Play v2 on Onyx (free) | [Bureau v2 on Onyx](https://onyx.testnets.gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2:start) · [Grass Club v2](https://onyx.testnets.gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/grassclub/v2) |
| Play v1 (live now, needs a friend as witness) | [Bureau v1 on Onyx](https://onyx.testnets.gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1) · [Grass Club v1](https://onyx.testnets.gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/grassclub/v1) |
| Read-only browse | [bureau404.up.railway.app](https://bureau404.up.railway.app): a pre-seeded v1 game on a private dev chain that resets on redeploy |

1. **Apply** for the Permit to Touch Grass and sign. You are rejected, with a
   numbered notice and your personal Case Reference, e.g. `G-4719-8203`.
2. **Read the law** at `:laws/grass`. G-02 says Schedule A. G-06, further
   down, says in winter use Schedule B. General Provision §4 says the
   higher-numbered law wins. Your first digit picks the form, your second
   the location.
3. **Appeal via the Witness Pool**: type your two answers (the link never
   fills them in) and sign. A stranger's signed, single-use offer is your
   witness: `APPROVED:B404-V2-GRASS-<k>`.
4. **Enter the Grass Club** and sign: `WELCOME`. Then share your certificate.

Every claim, step and expected output: [`JUDGES.md`](JUDGES.md).

## Three numbers you can check

- **120 test functions in 5 packages, all passing** (`scripts/test.sh`),
  including every `ERROR:` path checked against a full state dump.
- **3 transactions, 1 wallet** from first rejection to `WELCOME`. On Onyx
  a fresh wallet did it in 28.5 seconds, with the password typed three
  times and a script working out the answers, for 44,227,520 gas and 5,266
  bytes of storage (0.53 GNOT of deposit plus three fees;
  [timed run](evidence/timed-run-onyx-1-20261206T144145Z.md)).
- **0 admin keys.** No function approves anyone by hand, changes a rule or
  takes the actor's address as an argument. New departments open on dates
  fixed in the source.

## How it works

- **Rejection is a record.** Every application is rejected first, as a real
  transaction with a numbered notice that cites a law.
- **Your answers are yours alone.** Your Case Reference is a hash of your
  address, the permit, the block height of your application and a public
  salt. Its digits pick your rows in the department's schedules, as the laws
  say. A neighbour's correct answer gets `REJECTED:BORROWED_PAPERWORK`.
- **Six departments, six tricks.** Conflicting laws, defined terms and
  errata, a block-height window with a lunch break, a self-referential form,
  and two "Loophole of the Week" departments that open on 2026-12-14 and
  2026-12-18 without any transaction. Some schedules are printed in the
  lawbook; others are only in the Official Gazette, the realm's source files.
- **The Clerk helps, slowly.** Wrong answers get notices that cite the law,
  then point to the Gazette file, then name the digit and the schedule. They
  never state the answer. `PreviewAppeal` is free but never judges answers,
  so it is not an oracle.
- **Solo play.** Write the witness `POOL` to use a stranger's offer from the
  Witness Pool. Wrong answers never use an offer. Approved citizens pay it
  forward with `OfferPoolWitness`.
- **Credentials compose.** Other realms check a permit in the same
  transaction. The Grass Club v2 does it in one line with the pure package
  `permitcheck` ([10-line snippet](docs/integration.md)).

Everything is on chain: the rules, every notice, consent and credential, and
the pages themselves (gnoweb renders the realm's Markdown). There is no
backend, indexer, database, oracle, token or AI.

## The website

[`web/`](web/) is a simple front page for the first permit. It is plain HTML,
CSS and JavaScript, with no build step, dependencies or server of its own. It
reads the official laws, the lists, the notices and the numbers from the v2
realm on Onyx, adds a short summary of each law in plain words, and asks Adena
to sign. It never works out or preselects an answer: only the contract judges.

It is live at [playbureau404.up.railway.app](https://playbureau404.up.railway.app).
Railway serves the files in `web/` as they are and updates when they change on
`main`. To open it locally:

```sh
python3 -m http.server 4404 --directory web    # then http://localhost:4404
```

## Honest limitations

- **The Witness Pool can run dry.** It was seeded with 15 offers for each
  open permit on 2026-12-06; each solo approval uses one. When a pool is
  empty, `POOL` appeals answer `ERROR:POOL_EMPTY` (nothing recorded) until
  approved citizens offer more.
- **Anyone can compute anyone's answers.** The salt, addresses and heights
  are public, so a script can solve any file. That is the design: the game is
  solvable from the source alone. What it prevents is copying: your answers
  fail for everyone else.
- **Addresses are not people.** One person with two wallets can witness for
  themselves, and the pool makes solo play easy on purpose. Nothing of value
  depends on it.
- **Adena is tested with two wallets only, both ours.** They signed `Apply`,
  `Appeal` and `EnterClub` with it on Onyx on 2026-12-06 and 2026-12-07 (row 16
  of [`JUDGES.md`](JUDGES.md)). Other wallets, versions and browsers are
  untested. `gnokey` signing is tested on local chains and on Onyx, for v1 and
  v2.
- **Onyx and mainnet restrict MsgRun** to a few listed addresses, so players use calls.
- **The contract's pages say "test network".** That sentence is in the deployed
  code, which nobody can change, and predates the move to mainnet.
- The Grass Club is our own integration example, not outside adoption.

## Versions

| | Path | Status |
|---|---|---|
| Bureau v1 | `gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1` | Live on Onyx since 2026-11-29 ([evidence](evidence/testnet-deployment.md)). Immutable. |
| Grass Club v1 | `.../grassclub/v1` | Live on Onyx |
| Bureau v2 | `.../bureau404/v2` (`gno/bureau2`) | Live on **mainnet** since 2026-12-14 ([evidence](evidence/mainnet-deployment.md)) and on Onyx since 2026-12-06 ([evidence](evidence/testnet-deployment.md)). Immutable. |
| permitcheck | `gno.land/p/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/permitcheck` (`gno/permitcheck`) | Live on mainnet since 2026-12-14 and on Onyx since 2026-12-06 |
| Grass Club v2 | `.../grassclub/v2` (`gno/grassclub2`) | Uploaded to mainnet 2026-12-14, in the approval review queue; live on Onyx since 2026-12-06 |

Toolchain: Gno `v1.8.0-rc.1` (commit `fc79041f4`), the version Onyx runs; the same code deployed to mainnet unchanged.

## Docs

- [`JUDGES.md`](JUDGES.md): a 2-minute quickstart, then every claim with its
  command, expected output and transaction. `scripts/check-judges.sh` runs them.
- [`docs/lawbook.md`](docs/lawbook.md): the v2 laws in plain language, with
  a worked example.
- [`docs/integration.md`](docs/integration.md): gate your realm on a permit.
- [`docs/architecture.md`](docs/architecture.md) and
  [`docs/security.md`](docs/security.md): design, state layout, review.
- [`docs/deployment.md`](docs/deployment.md): deploy, smoke-test, seed and
  time a run.
- [`evidence/`](evidence/): test logs, end-to-end reports, gas, deployments, and
  who has played (`scripts/players.sh`).
- [`CHANGELOG.md`](CHANGELOG.md).

## Run it locally

Linux, macOS or WSL with the pinned toolchain ([install](docs/deployment.md)).

```sh
scripts/test.sh               # fmt, lint, unit tests for all packages
scripts/local-e2e.sh          # fresh local chain, every flow, gnoweb pages
scripts/rehearse-deploy.sh    # deploy, smoke test, seed the pool, timed run
scripts/rehearse-onyx.sh      # the same on a local node with Onyx's rules
```

## License

MIT, see [`LICENSE`](LICENSE). The realms import on-chain packages from
[gnolang/gno](https://github.com/gnolang/gno) (`bptree/v0`, and `testutils/v0`
in tests), published under the GNO Network General Public License.
