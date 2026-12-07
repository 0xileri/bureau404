# Architecture

```text
Player wallet (Adena or gnokey)
        |  signed MsgCall, or the player's own MsgRun script
        v
gno.land/r/<ns>/bureau404/v1  ----------------  the authority
  rules.gno    fixed V1 policy, laws, pure evaluator
  state.gno    files, credentials, archive (B+trees), counters
  bureau.gno   Apply, AuthorizeWitness, RevokeWitness, Appeal
  queries.gno  HasPermit, GetCredentialID, PreviewAppeal, ...
  render.gno   Render(path) -> Markdown -> gnoweb
        ^
        |  static import, non-crossing read-only calls
        |
gno.land/r/<ns>/grassclub/v1  ----------------  integration example
  EnterClub: admits the signer iff bureau.HasPermit(signer, "grass")

No backend, indexer, database, oracle, token or AI. gnoweb renders the
Markdown; its Actions tab and transaction links produce the signing forms.
```

Everything that matters is on chain: validation, state, and the pages. The
only off-chain pieces are the wallet and the gnoweb front end every gno.land
realm already has.

## Packages

| Path | Package | Role |
|---|---|---|
| `gno.land/r/<ns>/bureau404/v1` | `bureau404` | The Bureau. All rules, all state, all pages. |
| `gno.land/r/<ns>/grassclub/v1` | `grassclub` | Companion realm gating entry on a Bureau credential. |
| `gno.land/r/<ns>/e2eproxy` | `e2eproxy` | Local test fixture only, never deployed. A hostile relay used to prove relayed calls are refused on a real chain. |

`<ns>` is the deployer's address: gno.land only accepts packages under the
signer's own address namespace. The repository uses the address that deployed
v1 and v2, and `scripts/set-namespace.sh` changes it (see
[deployment.md](deployment.md)).

Dependencies (all part of the chain's standard package set, checked present
on Onyx before deployment): `gno.land/p/nt/bptree/v0`, and in tests
`gno.land/p/nt/testutils/v0`. Standard library: `chain`, `chain/runtime`,
`chain/runtime/unsafe` (only `CurrentRealm()` during `init`, to learn the
realm's own path), `strconv`, `strings`.

An optional separate `/p/` rules package was considered and not split out: it
would have no independent consumer today, and the spec asks not to maintain
duplicate rule implementations. The evaluator is a pure function in
`rules.gno` used by both `Appeal` and `PreviewAppeal`.

## Identity

Every action is attributed to `cur.Previous()`, the realm that crossed into
the Bureau, and it must satisfy `IsUser()`. In this Gno version (verified in
`gnovm/pkg/gnolang/uverse.go` and on a real chain):

- a direct `MsgCall` from a wallet: `Previous()` has an empty package path,
  `IsUser()` is true, the address is the signer;
- the signer's own `MsgRun` script: `Previous()` is
  `gno.land/e/<signer>/run`, whose address is the signer's, `IsUser()` is
  true;
- any code realm in between (`gno.land/r/...`): `IsUser()` is false and the
  action returns `ERROR:USER_SIGNATURE_REQUIRED` without changing anything.

No function takes the actor's address as an argument. The Grass Club applies
the same rule, then passes the authenticated address to the Bureau's
read-only `HasPermit`. Read-only functions are non-crossing, so `MsgCall`
refuses them; they are reached through `vm/qeval`, `MsgRun`, or a static
import.

## State machine

```text
NotApplied --Apply--> Rejected --Appeal (conforming)--> Approved
                      Rejected --Appeal (defect)------> Rejected (+1 appeal, notice recorded)
                      Approved --Apply/Appeal---------> Approved (no change)
```

`ATTEMPT_LIMIT` is derived: a rejected file with `MaxAppeals` (8) appeals used
accepts no further appeals. Its owner can still act as a witness.

## Validation precedence (Appeal)

1. Caller is a user; `form` and `declaration` are at most 32 bytes of
   printable ASCII; `witness` is empty or a canonical lowercase `g1` address.
   Otherwise `ERROR:*`, nothing changes.
2. Known permit, existing file. Otherwise `ERROR:UNKNOWN_PERMIT` /
   `ERROR:NOT_APPLIED`.
3. Already approved: `ALREADY_ISSUED:<id>`, nothing changes.
4. Appeals exhausted: `ERROR:ATTEMPT_LIMIT`, nothing changes.
5. to 7. Pure evaluation, first defect wins: form, declaration, witness named,
   not self, witness rejected for this permit, consent exists, consent active.
   A defect records `REJECTED:<reason>` and uses one appeal.
8. Approval: issue the credential, mark the consent used, record the outcome,
   update counters, in the same transaction.

Expected gameplay failures return tokens; they never panic, so a rejection is
a committed transaction with a real notice. The one deliberate panic is an
invariant check (a duplicate credential) that cannot be reached through the
public API; it aborts the transaction.

## State layout

```text
files        B+tree  "<permit>/<address>"  -> *application
credentials  B+tree  "<credential ID>"     -> "<permit>/<address>"
archive      B+tree  "<page number>"       -> *page{Rows []string}   20 rows per page
counters     ints: outcomes, files, citizens, rejections, issued, consents,
             and per permit: applicants, rejections, issued (= last sequence)
```

`application` holds the file status, appeal count, its notice IDs (at most 9),
the consents this citizen signed as a witness (`Given`, at most 20, each
`"<applicant>:<A|R|U>"`), up to 20 witnesses who authorized them (`Received`,
display only), and the credential fields once approved.

Why this shape: the first implementation used one AVL tree per index and a
struct per record; measured storage was 2.8 to 9.2 KB per action. Calibration
showed about 2 KB per AVL entry and about 120 bytes per struct field. The
current layout needs at most one B+tree entry per new citizen file and per
credential; outcomes are append-only rows on pages that double as archive
pages; consent checks are a bounded scan (20) of the witness's own file. See
[`evidence/gas-results.md`](../evidence/gas-results.md) for before and after.

Keys and rows only contain values that cannot contain the separators: permit
IDs are three fixed lowercase words, addresses are validated lowercase bech32,
reasons are constants, numbers are decimal. Nothing a player types is stored;
form and declaration answers are compared and discarded.

Bounds: 3 permits; 8 appeals per file (9 notices); 20 witness slots per
witness per permit (revoked and used slots count); 20 received entries shown;
32-byte answers; 200-byte routes; 20 rows per archive page. Global state grows
with genuine activity (one file per citizen and permit, one row per notice,
one credential index entry per approval). No operation scans all citizens.

## Rendering

`Render(path)` routes: `""`, `departments`, `permit/<id>`, `laws`,
`citizen/<address>`, `notice/<id>`, `verify/<credential ID>`,
`archive[/<page>]`, `help`, anything else is a themed 404. Render never writes
state, reads a bounded number of records per page, and only echoes route text
after reducing it to `[A-Za-z0-9._-]`, so no route can inject Markdown.

Action links use gnoweb transaction links (`<realm>$help&func=Apply&permitID=grass`),
verified on the pinned gnoweb to open the Actions form with the argument
prefilled, with an Execute button for a connected wallet and the equivalent
`gnokey` command.

## Bureau v2

v1 is immutable, so v2 is a new set of packages next to it. The identity
rule, the token semantics and the storage approach above are unchanged.

```text
gno.land/r/<ns>/bureau404/v2   (gno/bureau2, package bureau404, policy V2)
  rules.gno        general provisions, 6 permits and their laws, reasons,
                   caseDigits and the pure evaluator evaluateAppeal
  schedules.gno    the word tables (A, B, L, C, T, D, R, W, P, X)
  definitions.gno  Definitions D-1 to D-6 (constants and doc comments)
  errata.gno       Errata O-1 and P-1, referenced by the evaluator
  notices.gno      escalating notice tiers and clue texts
  bureau.gno       Apply, AuthorizeWitness, RevokeWitness, Appeal, ReopenFile,
                   and precheck, shared by Appeal and PreviewAppeal
  pool.gno         OfferPoolWitness, RevokePoolWitness, the pool claim
  records.gno      Hall of Records, titles and badges
  queries.gno      HasPermit, GetCaseRef, PoolSize, PreviewAppeal, ...
  render.gno       Render(path)
        ^
        |  bureau.HasPermit passed as a value
gno.land/p/<ns>/permitcheck    (gno/permitcheck, pure)
        ^
gno.land/r/<ns>/grassclub/v2   (gno/grassclub2): EnterClub via permitcheck.Require
```

**Case Reference.** `Apply` and `ReopenFile` store `ApplyHeight`. The eight
digits are `sha256(applicant|permitID|applyHeight|PolicySalt)[i] % 10`,
recomputed whenever needed and never stored.

**Appeal.** `precheck` checks the caller, the shapes, the permit and its
opening date, the file, the appeal limit, the department's hours (busy lunch,
procrastinate's delay and hours), exit's prerequisites, and, for `POOL`, that
a usable offer exists. Any failure is an `ERROR:*` and nothing changes.
`PreviewAppeal` stops there and returns `READY_TO_FILE`. `Appeal` then calls
`evaluateAppeal`, which checks the form, then the declaration, then the
witness, and returns one reason. A rejection records a notice and uses an
appeal; an approval issues the credential and, in the same transaction, marks
the named consent used or removes the claimed pool offer.

**State added to v1's layout.**

```text
pool         B+tree  "<permit idx>/<seq>"  -> witness address   at most 50 per permit
hall         []string, at most 20 rows "<address>|<held>|<height>"
application  + ApplyHeight, LastAppealHeight, Reopened, PoolOffers (at most 5),
               PoolUsed, CredViaPool, CleanAppeal
counters     + reopened files, pool sequence, pool offers claimed, open
               offers per permit; per-permit arrays sized NumPermits (6)
```

A pool claim scans at most 6 entries from the head of the permit's key
range, skipping the claimant's own offers (at most 5), so it is bounded
whatever the pool holds. Notices keep the file's `ApplyHeight` in the row, so
a notice prints the Case Reference it was judged under, even after a reopen.

**Bounds.** 6 permits; 8 appeals per file; at most 18 notice IDs kept per
file (older ones stay in the archive); 20 witness slots; 5 open pool offers
per witness and permit, 50 per pool; 20 Hall of Records rows; 32-byte
answers; 200-byte routes.

**Routes.** `""`, `start`, `departments`, `permit/<id>`, `laws`,
`laws/<id>`, `gazette`, `citizen/<address>`, `notice/<id>`,
`verify/<credential>`, `share/<credential>`, `pool`, `records`,
`archive[/<page>]`, `help`. Only Schedules A, B, L and R are printed;
other schedules are linked in the Source tab
(`<realm>$source&file=<file>`). Transaction links prefill only permit IDs,
addresses, small integers and `POOL`, never a form or a declaration.

## What is deliberately not here

No admin, no upgrade, no revocation, no transfer, no fee, no token, no
off-chain service. Each policy (V1, V2) is fixed at deployment; a new policy
is a new realm at a new path. v2's two later departments were written into
its source before deployment and open on fixed dates.
