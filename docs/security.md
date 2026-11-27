# Security review

Scope: `gno/bureau` and `gno/grassclub` at the pinned toolchain (Gno
`v1.8.0-rc.1`, commit `fc79041f4`). Reviewed against the threat list in the
build specification and the interrealm rules in the Gno docs
(`docs/resources/gno-interrealm-v2.md`, `gno-security-guide.md`).

## Threats and mitigations

| Threat | Mitigation | Proven by |
|---|---|---|
| Forging someone else's certificate | Holder is always `cur.Previous().Address()` of a user caller; there is no issue function; certificates are only read from the realm's register. | T11, T19, T23, smoke §5, §10 |
| Fake witness | Witness must have signed `AuthorizeWitness` naming the applicant, be a different address, and have a file (a recorded rejection) for the same permit. | T07 to T10, T13, smoke §3, §4 |
| Duplicate approval | Approved files return `ALREADY_ISSUED` before any write; an invariant check aborts the transaction if a credential ID or holder slot is already taken. | T12, smoke §5 |
| Consent race or revocation | The consent is read from the witness's file at appeal time and marked used in the same transaction as the issuance. Transaction order decides. | T13, T14, smoke §4, §5 |
| A rejection disappearing | Rejections are normal successful transactions that record a notice; no gameplay path panics. | T01, T05 to T09, citizen and archive pages |
| Gas exhaustion or spam | Fixed rule complexity; 8 appeals per file; 20 witness slots per witness per permit; bounded pages; indexed lookups only; no callbacks. | T15, T16, T20, T22 |
| Caller spoofing through another realm | `IsUser()` required on every action, in both realms. Verified in unit tests and with a hostile relay realm on a real chain. | T14, T24, T23, smoke §7 (MsgRun) and §8 (hostile relay realm, local) |
| Markdown injection | No player text is stored; route segments are reduced to `[A-Za-z0-9._-]` before being echoed; addresses are validated canonical bech32. | T21 |
| Oversized or malformed input | Answers limited to 32 printable ASCII bytes, routes to 200 bytes, addresses validated; failures return `ERROR:*` with no change. | T03, T20, T21 |
| Unwanted disclosure | Only wallet addresses and game outcomes are recorded, and only when the player signs. | design |
| Sybil abuse | Not prevented, and not claimed. Addresses are not people; there is nothing of value to farm. | documented |
| Privileged rule changes | No admin, no setters, no upgrade path. Policy V1 is constants. | code review |
| Read paths that write | Queries and `Render` never assign to package state. | T25 (full state dump before and after) |
| Testnet reset | Reproducible deployment script and rehearsal; evidence records chain, height, commit and tx hashes. | `scripts/rehearse-deploy.sh`, `scripts/rehearse-onyx.sh` |
| Being mistaken for a real authority | Parody disclaimer on the home, permit, citizen, verification, departments and lawbook pages and on every page footer; no seals, flags or official names. | T20 (home disclaimer) |

## Exported function review

| Function | Kind | Who can call | Writes | Notes |
|---|---|---|---|---|
| `Apply` | crossing | user only | new file + notice, or nothing | Idempotent. |
| `AuthorizeWitness` | crossing | user only | witness's `Given`, applicant's `Received` | Requires both files; no self; 20 slots; used consents cannot be reissued. |
| `RevokeWitness` | crossing | user only (the witness) | witness's `Given` entry | Looks only in the caller's own file, so nobody can revoke someone else's consent. |
| `Appeal` | crossing | user only | applicant's file, a notice, and on approval the witness's consent and the credential index | Validation precedence in `architecture.md`. |
| `HasPermit`, `GetCredentialID`, `GetCredentialHolder`, `GetApplicationStatus`, `GetAppealsRemaining`, `PreviewAppeal`, `GetPolicyVersion`, `GetRealmPath`, `Stats` | non-crossing | anyone (`qeval`, `MsgRun`, imports) | nothing | Return strings, bools and ints only; never pointers into state. `MsgCall` refuses non-crossing functions. |
| `Render` | non-crossing | gnoweb, `qrender` | nothing | Bounded reads. |
| `grassclub.EnterClub` | crossing | user only | membership, only for permit holders | Takes no arguments. |
| `grassclub.IsMember`, `MemberCount`, `Render` | non-crossing | anyone | nothing | |

Exported types are not exposed through any function, and the realm exports no
variables, so another realm cannot obtain or construct a pointer into Bureau
state (Gno also refuses construction of another realm's types).

## Interrealm notes

- Identity comes from `cur.Previous()`, never `unsafe.OriginCaller()`. An
  intermediary realm therefore cannot act for the user who signed.
- `cur` is never stored (the runtime forbids persisting realm values anyway).
- The Club calls the Bureau's non-crossing functions; by Gno's borrow rule the
  Bureau code runs with the Bureau's own storage context and only reads.
- `chain/runtime/unsafe.CurrentRealm()` is used once, in `init`, to learn the
  realm's own package path for links.

## Known limitations

- **Sybil.** One person with two wallets can witness for themselves. This is
  accepted: the game has no rewards, and the docs say addresses are not people.
- **Public answers.** By design. The puzzle is reading the law.
- **No recovery from the appeal limit.** A citizen who burns 8 appeals cannot
  get that permit under V1. `PreviewAppeal` exists to prevent accidents.
- **No revocation or transfer of credentials.** By design.
- **Storage deposit.** Every recorded act locks a small storage deposit from
  the signer (measured in `evidence/gas-results.md`). The deposit is a chain
  mechanism, not a Bureau fee.
- **Wallet UX not tested with Adena.** The gnoweb Actions form and transaction
  links were verified to render with the right function and prefilled
  argument on the pinned gnoweb; signing through Adena has not been tested by
  the authors. `gnokey` signing is tested.
- **Archive pages.** Gas for one archive page is bounded by the page size,
  but `Render` cost for `citizen/<address>` grows with the citizen's own
  bounded lists (at most 3 x 9 notices and 3 x 40 witness entries).
