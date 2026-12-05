# Bureau 404

**Permission denied. Find the loophole.** An onchain bureaucracy on
[gno.land](https://gno.land) that rejects everyone, then lets you win by
reading its source code.

<!-- Screenshot or GIF placeholder: a rejection notice, then the approval.
     Record from the deployed v2 realm, not a local chain. -->
> *Screenshot or GIF goes here (not recorded yet).*

> **Disclaimer.** Satire. Not a real government, identity authority or
> official gno.land product. Permits confer no rights.

## Try it in 60 seconds

| | |
|---|---|
| Play v2 (solo, witness pool) | **Link: fill after deploy.** v2 is built and tested but not deployed yet. |
| Play v1 (live now, needs a friend as witness) | [Bureau v1 on Onyx](https://onyx.testnets.gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1) · [Grass Club v1](https://onyx.testnets.gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/grassclub/v1) |
| Wallet and tokens | [Adena](https://adena.app) on `onyx-1` (RPC `https://rpc.onyx.testnets.gno.land:443`), test GNOT from [faucet.gno.land](https://faucet.gno.land) |
| Read-only browse | [bureau404.up.railway.app](https://bureau404.up.railway.app): a pre-seeded v1 game on a private dev chain that resets on redeploy |

1. **Apply** for the Permit to Touch Grass. You are rejected. That is the law (G-01).
2. Open your **citizen file**: it shows your docket number.
3. Open the **Source** tab, `rules.gno`, THE CLERK'S RECKONING: your docket
   picks your form and declaration from Schedules A and B.
4. **PreviewAppeal** for free, then **Appeal** with witness `POOL`.
5. **Verify** your certificate, then **EnterClub** at the Grass Club.

Step by step, with every expected output: [`JUDGES.md`](JUDGES.md).

## Three numbers you can check

- **17 transactions on Onyx** you can open from [`JUDGES.md`](JUDGES.md):
  v1's two realm uploads and the smoke test's rejections, consents,
  approvals and club entries, each with the result the rules give.
- **65 test functions in 5 packages, all passing** (`scripts/test.sh`),
  including every `ERROR:` path checked against a full state dump.
- **0 admin keys.** No function approves anyone by hand, and none takes the
  actor's address as an argument. A conforming appeal is approved by the
  contract.

## How it works

- **Rejection is a record.** Every application is rejected first, as a real
  transaction with a numbered notice that cites a law.
- **Your answer is yours alone (v2).** Each citizen's form and declaration
  come from a docket number, a hash of their address and the permit. The
  rule that turns a docket into answers is written only in the realm's
  source. Wrong answers get a Clerk's note that cites the law and gets more
  helpful with each of your 8 appeals; `PreviewAppeal` checks for free.
- **You need a witness.** Another rejected citizen signs a consent naming
  you, or (v2) leaves a single-use public offer in the witness pool that any
  other rejected citizen claims by writing `POOL`. Consent is revocable until
  used and used up by the approval.
- **Read every law (v2).** The Department of Punctuality's law L-06
  contradicts L-03, and General provision §9 says the later law wins.
- **Credentials compose.** Other realms check a permit in the same
  transaction. The Grass Club v2 does it in one line with the pure package
  `permitcheck` ([10-line snippet](docs/integration.md)).

Everything is on chain: the rules, every notice, consent and credential, and
the pages themselves (gnoweb renders the realm's Markdown). There is no
backend, indexer, database, oracle, token or AI.

## Versions

| | Path | Status |
|---|---|---|
| Bureau v1 | `gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1` | Live on Onyx since 2026-11-29 ([evidence](evidence/testnet-deployment.md)). Immutable: fixed answers, three departments. |
| Grass Club v1 | `.../grassclub/v1` | Live on Onyx |
| Bureau v2 | `.../bureau404/v2` (`gno/bureau2`) | Not deployed yet. Witness pool, per-citizen puzzle, fourth department. |
| permitcheck | `gno.land/p/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/permitcheck` | Not deployed yet |
| Grass Club v2 | `.../grassclub/v2` (`gno/grassclub2`) | Not deployed yet |

Toolchain: Gno `v1.8.0-rc.1` (commit `fc79041f4`), the version Onyx runs.

## Honest limitations

- **v2 is not deployed.** Until it is, the solo pool, the per-citizen
  puzzle and the fourth department exist only in this repository and its
  tests; the live game is v1.
- **No demo video yet.** Script: [`docs/demo-script.md`](docs/demo-script.md).
- **Adena signing has not been tested by the authors.** The gnoweb forms and
  transaction links were checked; `gnokey` signing is tested on Onyx and on
  local chains.
- **v1 smoke test on Onyx:** every step ran with the expected result except
  Charlie's three signatures, never sent because his key's password was
  refused (32 of 41, then 19 of 21 checks; all failures trace to passwords).
- **Addresses are not people.** One person with two wallets can witness for
  themselves, and the pool makes solo play easy on purpose. Nothing of value
  depends on it.
- **Onyx restricts MsgRun** to one address, so testnet players use calls.
- The Grass Club is our own integration example, not outside adoption.

## Docs

- [`JUDGES.md`](JUDGES.md): every claim, how to check it, expected output.
- [`docs/integration.md`](docs/integration.md): gate your realm on a permit.
- [`docs/architecture.md`](docs/architecture.md) and
  [`docs/security.md`](docs/security.md): design, state layout, review.
- [`docs/lawbook.md`](docs/lawbook.md): the v1 laws.
- [`docs/deployment.md`](docs/deployment.md): deploy, seed and smoke-test.
- [`docs/demo-script.md`](docs/demo-script.md): the 75-second video.
- [`evidence/`](evidence/): test logs, end-to-end reports, gas, deployments.
- [`CHANGELOG.md`](CHANGELOG.md).

## Run it locally

Linux, macOS or WSL with the pinned toolchain ([install](docs/deployment.md)).

```sh
scripts/test.sh               # fmt, lint, unit tests for all packages
scripts/local-e2e.sh          # fresh local chain, three wallets, every flow, gnoweb pages
scripts/rehearse-onyx.sh      # deploy and smoke test on a local node with Onyx's rules
```

## License

MIT, see [`LICENSE`](LICENSE). The realms import on-chain packages from
[gnolang/gno](https://github.com/gnolang/gno) (`bptree/v0`, and `testutils/v0`
in tests), published under the GNO Network General Public License.
