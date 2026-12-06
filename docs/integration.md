# Integrating Bureau 404 credentials

Any realm can recognise a Bureau 404 permit with one read-only call. No API
key, no service, no oracle: your realm imports the Bureau and asks it, inside
the same transaction.

The working example is the Grass Club v2, `gno/grassclub2/club.gno`, which
uses the `permitcheck` package. The original v1 club,
`gno/grassclub/club.gno`, calls `HasPermit` directly.

`<ns>` is the deployer's namespace. On Onyx (`onyx-1`) it is
`g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6`, and the v1 and v2 paths below are
all live there (v2 since 2026-12-06,
[`evidence/testnet-deployment.md`](../evidence/testnet-deployment.md)).

## In 10 lines

```go
import (
	bureau "gno.land/r/<ns>/bureau404/v2"
	"gno.land/p/<ns>/permitcheck"
)

func Enter(cur realm) string {
	caller := cur.Previous()
	if !caller.IsUser() { return "DENIED:USER_SIGNATURE_REQUIRED" }
	if d := permitcheck.Require(bureau.HasPermit, caller.Address().String(), "grass"); d != "" { return d }
	return "WELCOME"
}
```

`permitcheck` is a pure package, and a pure package may not import a realm,
so you pass it the Bureau's own `HasPermit` as a function value. Calling it
runs the Bureau's code against the Bureau's register; `permitcheck` stores
nothing. This works on the pinned toolchain: `TestClubV2UsesPermitcheck` in
`gno/grassclub2` proves it across the package boundary.

Three rules make the gate real:

1. **Ask about the authenticated caller, never an argument.** Take the
   address from `cur.Previous()` inside your crossing function. If your
   function took `holder string`, anyone could pass a permit holder's
   address.
2. **Decide what callers you accept.** `IsUser()` accepts a wallet's direct
   call and the wallet's own `MsgRun` script, and refuses other realms. If
   you accept calls from other realms, `cur.Previous().Address()` is that
   realm's address, which cannot hold a Bureau permit.
3. **Pass the real register.** Pass `HasPermit` from your static import of
   the deployed Bureau, never a function value someone handed you. Imports
   are resolved when your package is deployed, so deploy after the Bureau is
   live.

## `permitcheck` API

`gno.land/p/<ns>/permitcheck`, source `gno/permitcheck/permitcheck.gno`.
Every function is pure and bounded: it reads at most `MaxPermits` (16)
permit IDs.

| Function | Returns |
|---|---|
| `type HasFn func(holder string, permitID string) bool` | The signature of `bureau.HasPermit`. |
| `Require(has HasFn, holder string, permits ...string) string` | `""` if `holder` holds every permit, else `DENIED:<PERMIT>_PERMIT_REQUIRED` for the first missing one (`DENIED:GRASS_PERMIT_REQUIRED`). |
| `RequireAny(has HasFn, holder string, permits ...string) string` | `""` if `holder` holds at least one, else `DENIED:ANY_PERMIT_REQUIRED`. |
| `Count(has HasFn, holder string, permits ...string) int` | How many of the permits `holder` holds, each ID counted once. |
| `Title(count int) string` | The Bureau rank for a count: Applicant, Licensed Citizen, Certified Nuisance, Senior Loophole Officer, Undersecretary of Technicalities, Deputy Minister of Exceptions, Minister Without Portfolio. |
| `ParseCredentialID(id string) (version, code string, seq int, ok bool)` | `"B404-V2-GRASS-12"` gives `("V2", "GRASS", 12, true)`. |
| `DenialNotice(token string) string` | A deadpan one-liner for a denial token, for your UI; `""` for `""`. |
| `RequiredToken(permitID string) string` | `DENIED:<PERMIT>_PERMIT_REQUIRED`. |
| `IsPermitID(s string) bool` | Whether `s` is shaped like a permit ID (1 to 16 lower-case letters). |

`Require` and `RequireAny` check their arguments before any lookup: a nil
register gives `DENIED:NO_REGISTER`, and no permits, more than 16, or a
malformed ID give `DENIED:UNKNOWN_PERMIT`. An empty holder is denied.

Permit IDs in v2: `grass`, `opinion`, `busy`, `forms`, `procrastinate`
(opens 2026-12-14 00:00 UTC) and `exit` (opens 2026-12-18 01:00 UTC).

## Bureau v2 read-only API

All of these are non-crossing, never write state, and return zero values for
unknown or malformed input. Holder addresses must be canonical lower-case
`g1` addresses.

| Function | Returns |
|---|---|
| `HasPermit(holder, permitID string) bool` | Whether `holder` holds the permit. |
| `GetCredentialID(holder, permitID string) string` | e.g. `B404-V2-GRASS-1`, or `""`. |
| `GetCredentialHolder(credentialID string) string` | Holder address, or `""`. |
| `GetApplicationStatus(holder, permitID string) string` | `NOT_APPLIED`, `REJECTED` or `APPROVED`. |
| `GetAppealsRemaining(holder, permitID string) int` | Appeals left on the current file (0 once approved or exhausted). |
| `GetCaseRef(holder, permitID string) string` | The file's Case Reference, e.g. `G-4719-8203`, or `""`. |
| `PoolSize(permitID string) int` | Open offers in the permit's Witness Pool. |
| `PreviewAppeal(applicant, permitID, form, declaration, witness string) string` | `READY_TO_FILE appeals_left_after=<n>` (plus ` witness=<REASON>` for a named witness who would be refused), or the `ERROR:*` / `ALREADY_ISSUED:*` an appeal would return. It does not judge the answers. |
| `GetPolicyVersion() string` | `V2`. |
| `GetRealmPath() string` | The Bureau's package path. |
| `Stats() (applications, citizens, outcomes, rejections, issued, consents int)` | Aggregate counters. |
| `PoolStats() (open, claimed, reopened int)` | Witness Pool and reopening counters. |

The Grass Club v2 adds `IsMember(addr string) bool`, `MemberCount() int` and
`RankOf(addr string) string` (the Bureau title of an address).

From outside the chain, the same functions are free through `vm/qeval`:

```sh
gnokey query vm/qeval -remote https://rpc.onyx.testnets.gno.land:443 \
  -data 'gno.land/r/<ns>/bureau404/v2.HasPermit("g1...","grass")'
```

## Idea for builders: The Opinion Column

No prize is promised by the Bureau; this is an invitation.

**The Opinion Column** is a one-file realm where only holders of the License
to Have an Opinion may post one line per day, and holders of all four base
permits (`grass`, `opinion`, `busy`, `forms`) get a "Minister" byline. It is
about 60 lines: `permitcheck.RequireAny` (or `Require`) at the door,
`permitcheck.Title(permitcheck.Count(...))` for the byline, and a bounded
list of posts. Follow the three rules above, and bound everything you store.

Ship it, or any other gate, and open a pull request that adds your realm to
the list below and to the `:help` page of the next Bureau release.

## Realms that recognise Bureau papers

| Realm | Checks | Author |
|---|---|---|
| Grass Club v1, `gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/grassclub/v1` | v1 Permit to Touch Grass | Bureau 404 (our own example) |
| Grass Club v2, `gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/grassclub/v2` | v2 Permit to Touch Grass, via `permitcheck` | Bureau 404 (our own example) |

The Grass Clubs were written by the same team as the Bureau. They demonstrate
the integration; they are not evidence of independent adoption.

## Things to know

- **Addresses are not people.** One person can hold several wallets, and the
  Witness Pool makes solo play easy on purpose. Do not use a Bureau permit for
  anything where Sybil resistance matters.
- **Credentials are permanent.** There is no revocation, so you do not need
  to re-check later, but you also cannot rely on the Bureau to take one away.
- **Fiction.** The permits mean nothing outside the game. Gate jokes, badges
  and lawns with them, not anything of value.
- **v1 and v2 are separate registers.** A v1 credential does not satisfy
  `bureau404/v2.HasPermit`. Import the version you mean.

## Local development

Put your realm next to the Bureau in a `gnowork.toml` workspace (as `gno/`
is here), so `gno test` and `gnodev` resolve the imports locally. The
repository's packages use the deployer's namespace,
`g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6`; `scripts/set-namespace.sh`
rewrites it.
