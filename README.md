# Bureau 404

**Permission denied. Find the loophole.**

A government that rejects everything until you read the law. Bureau 404 is an
onchain puzzle and social game on [gno.land](https://gno.land): you apply for
an absurd permit, get rejected (on chain, with a numbered notice), read the
public law (which is the contract's source code), recruit another rejected
citizen as your witness, and appeal. The realm itself approves a conforming
appeal and issues a nontransferable, publicly verifiable fictional
credential, which other realms can check. A second realm, the Grass Club,
does exactly that.

> **Disclaimer.** Bureau 404 is a fictional, satirical bureaucracy. It is not
> a real government, identity authority, or official gno.land product. All
> permits are for entertainment and confer no legal rights.

| | |
|---|---|
| Hosted demo | **[bureau404.up.railway.app](https://bureau404.up.railway.app)**: browse a pre-seeded game (read-only; a private dev chain at the testnet's Gno version that resets on every redeploy, not the testnet). See [`deploy/demo/`](deploy/demo/README.md). |
| Testnet deployment | **Live on Onyx (`onyx-1`) since 2026-11-29:** [Bureau](https://onyx.testnets.gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1) and [Grass Club](https://onyx.testnets.gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/grassclub/v1). Transactions and costs: [`evidence/testnet-deployment.md`](evidence/testnet-deployment.md). |
| Demo video | Not recorded yet. Script: [`docs/demo-script.md`](docs/demo-script.md). |
| Toolchain | Gno `v1.8.0-rc.1` (commit `fc79041f4`), the version Onyx (`onyx-1`) runs |
| Status | Complete and tested on local chains: 26 unit tests, a 46-check three-wallet end-to-end run, and full deployment rehearsals, one of them on a local node with Onyx's submission rules. See [`evidence/`](evidence/). |

## The idea

Smart contract source is public. Usually that is a footnote; here it is the
game. Every rejection notice cites a law, every law is in the lawbook, and the
lawbook is the code. Nobody can bypass it through the UI, and nobody (not
even the deployer) can approve an application by hand: there is no admin.

## Three-minute walkthrough

Permits: `grass` (Permit to Touch Grass), `opinion` (License to Have an
Opinion), `busy` (Certificate of Being Unemployed but Busy).

1. **Alice applies.** `Apply("grass")` → `REJECTED:PRIOR_REJECTION_REQUIRED notice=1 appeals_left=8`.
   Law G-01: rejection is required before approval. Her notice is now on chain.
2. **Alice reads the law.** The lawbook (`:laws`, or the Source tab) says
   appeals need FORM-404, the declaration OUTDOORS, and a witness.
3. **Bob applies** and is rejected too. Only a fellow reject can be a witness.
4. **Bob consents.** `AuthorizeWitness("grass", <alice>)` → `AUTHORIZED`.
   Consent is explicit: Alice cannot name Bob without it, and Bob can revoke it
   until it is used.
5. **Alice checks for free.** `PreviewAppeal(<alice>, "grass", "FORM-404", "OUTDOORS", <bob>)`
   → `WOULD_APPROVE:B404-V1-GRASS-1`. No transaction, no attempt used.
6. **Alice appeals.** `Appeal("grass", "FORM-404", "OUTDOORS", <bob>)` →
   `APPROVED:B404-V1-GRASS-1`. Bob's consent is used up in the same
   transaction. A wrong answer would have recorded e.g. `REJECTED:WRONG_FORM`
   and used one of her 8 appeals.
7. **Anyone verifies.** `:verify/B404-V1-GRASS-1` shows the certificate, read
   from the register, not from a screenshot.
8. **Alice enters the Grass Club.** `EnterClub()` → `WELCOME`. Charlie, with no
   permit, gets `DENIED:GRASS_PERMIT_REQUIRED`. Alice can now witness for Bob.

Pages (gnoweb, `<realm>:<route>`): home, `departments`, `permit/<id>`,
`laws`, `citizen/<address>`, `notice/<id>`, `verify/<credential>`,
`archive/<page>`, `help`. Each permit page has links that open the signing
form with the permit prefilled.

## What is onchain, what is not

| On chain | Off chain |
|---|---|
| All rules and their evaluation | The wallet (Adena or `gnokey`) |
| Every application, notice, consent and credential | gnoweb, the standard gno.land front end, which renders the realm's Markdown |
| The pages themselves (`Render`) | Nothing else: no backend, indexer, database, oracle, token or AI |
| The Grass Club's permission check | |

## Repository

```text
gno/
  gnowork.toml          workspace, so the club resolves the bureau locally
  bureau/               the Bureau realm (gno.land/r/<ns>/bureau404/v1)
    rules.gno           fixed V1 policy, laws, pure appeal evaluator
    state.gno           records, indexes, counters
    bureau.gno          Apply, AuthorizeWitness, RevokeWitness, Appeal
    queries.gno         read-only API
    render.gno          Markdown pages
    *_test.gno          unit tests T01-T22, T24, T25
  grassclub/            the Grass Club realm (gno.land/r/<ns>/grassclub/v1), test T23
  e2eproxy/             hostile relay realm, local end-to-end test only, never deployed
scripts/                test, local chain, e2e, rehearsal, deploy, smoke test, namespace
docs/                   architecture, lawbook, integration, security, deployment, demo, submission
evidence/               test logs, e2e reports, gas and storage measurements, deployment status
```

## Run it

Requires Linux, macOS or WSL, and the pinned Gno toolchain; install steps
are in [`docs/deployment.md`](docs/deployment.md).

```sh
scripts/test.sh               # fmt, lint, unit tests
scripts/local-e2e.sh          # fresh local chain, three wallets, every flow, gnoweb pages
scripts/rehearse-deploy.sh    # real deploy script against an empty local chain, then smoke test
scripts/rehearse-onyx.sh      # the same on a local gnoland node with Onyx's rules (parked uploads, approver)
SEED=1 scripts/local.sh       # play locally at http://127.0.0.1:8888/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1
```

On Windows: `wsl -e bash scripts/test.sh` from the repository folder.

Deploying to the testnet (namespace, funding, dry run, confirmation, smoke
test, evidence) is described step by step in
[`docs/deployment.md`](docs/deployment.md).

## Public API

State-changing (crossing; the actor is always the signer, never an argument):

| Function | Result tokens |
|---|---|
| `Apply(permitID)` | `REJECTED:PRIOR_REJECTION_REQUIRED`, `ALREADY_APPLIED:REJECTED`, `ALREADY_ISSUED:<id>` |
| `AuthorizeWitness(permitID, applicant)` | `AUTHORIZED`, `AUTHORIZED:ALREADY_ACTIVE`, `AUTHORIZED:REACTIVATED` |
| `RevokeWitness(permitID, applicant)` | `REVOKED`, `REVOKED:ALREADY` |
| `Appeal(permitID, form, declaration, witness)` | `APPROVED:<id>`, `REJECTED:<reason>`, `ALREADY_ISSUED:<id>` |

Any `ERROR:<code>` result means nothing was recorded. Read-only (free through
`vm/qeval`, or callable from another realm): `HasPermit`, `GetCredentialID`,
`GetCredentialHolder`, `GetApplicationStatus`, `GetAppealsRemaining`,
`PreviewAppeal`, `GetPolicyVersion`, `GetRealmPath`, `Stats`. Details and the
integration pattern: [`docs/integration.md`](docs/integration.md).

The Grass Club's whole gate:

```go
caller := cur.Previous()
if !caller.IsUser() {
	return "DENIED:USER_SIGNATURE_REQUIRED"
}
if !bureau.HasPermit(caller.Address().String(), "grass") {
	return "DENIED:GRASS_PERMIT_REQUIRED"
}
```

## Security, privacy and bounds

- **Identity:** every action is attributed to `cur.Previous()` and must come
  from a user: a wallet's direct call or its own `run` script (Onyx currently
  lets only one address send `run` scripts, so testnet players use calls). Calls relayed
  through another realm are refused (tested with a hostile realm on a real
  chain).
- **Witness consent:** signed by the witness, for one applicant and one
  permit, revocable until used, used up by the approval it enables.
- **No admin, no fee, no token, no transfer, no revocation.** Policy V1 is
  fixed at deployment.
- **Data:** only wallet addresses and game outcomes, recorded when a player
  signs. Answers typed into appeals are compared and discarded, never stored.
- **Bounds:** 8 appeals per permit, 20 witness slots per witness per permit,
  32-byte answers, 200-byte routes, 20 rows per page; indexed lookups only.
- **Sybil:** addresses are not people. One person can run several wallets and
  witness for themselves. There is nothing of value to farm, and nothing here
  claims otherwise.
- **Cost:** every recorded act locks a small storage deposit from its signer.
  Measured: a full player journey locks about 0.42 GNOT of testnet tokens;
  deployment locks about 8.8 GNOT. See [`evidence/gas-results.md`](evidence/gas-results.md).

Full review: [`docs/security.md`](docs/security.md). Design and state layout:
[`docs/architecture.md`](docs/architecture.md).

## Known limitations and roadmap

- No demo video yet. The three-wallet smoke test on Onyx (2026-12-04) has run
  every step with the expected result except Charlie's three signatures,
  which were never sent because his key's password was refused; the reports
  count 32 of 41 and then 19 of 21 checks passed, and every failure comes
  from refused passwords, not from the realms (see
  [`evidence/testnet-deployment.md`](evidence/testnet-deployment.md)).
- Signing through the Adena wallet has not been tested by the authors (the
  gnoweb forms and transaction links were checked; `gnokey` signing is tested).
- The Grass Club is a self-authored integration example, not independent
  adoption.
- Possible next steps, after the MVP is live: an optional web front end, more
  departments in a separately versioned realm, an integration challenge for
  outside builders.

## License and credits

MIT, see [`LICENSE`](LICENSE). Before publishing, review the terms of the
dependencies: the realm imports on-chain packages from
[gnolang/gno](https://github.com/gnolang/gno) (GNO Network General Public
License), and organizer and network terms may apply.

Built with the Gno toolchain, `gnodev`, `gnokey` and gnoweb by the gno.land
contributors, and `gno.land/p/nt/bptree/v0` and `testutils/v0` from the same
repository.
