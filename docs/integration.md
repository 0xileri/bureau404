# Integrating Bureau 404 credentials

Any realm can recognize a Bureau 404 permit with one read-only call. No API
key, no service, no oracle: your realm imports the Bureau and asks it, inside
the same transaction.

The working example is the Grass Club, `gno/grassclub/club.gno`.

## The pattern

```go
package myrealm

import bureau "gno.land/r/<ns>/bureau404/v1"

func DoTheThing(cur realm) string {
	caller := cur.Previous()
	if !caller.IsUser() {
		return "DENIED:USER_SIGNATURE_REQUIRED"
	}
	if !bureau.HasPermit(caller.Address().String(), "grass") {
		return "DENIED:GRASS_PERMIT_REQUIRED"
	}
	// ... the gated action ...
	return "OK"
}
```

Three rules make the gate real:

1. **Ask about the authenticated caller, never an argument.** Take the address
   from `cur.Previous()` inside your crossing function. If your function took
   `holder string` and checked `HasPermit(holder, ...)`, anyone could pass a
   permit holder's address.
2. **Decide what callers you accept.** `IsUser()` accepts a wallet's direct
   call and the wallet's own `MsgRun` script, and refuses other realms. If you
   accept calls from other realms, `cur.Previous().Address()` is that realm's
   address, which cannot hold a Bureau permit.
3. **Use the deployed path.** Import the exact path the Bureau is deployed at
   (see the README). Imports are static and resolved when your package is
   deployed, so deploy after the Bureau is live.

## Read-only API

All of these are non-crossing, never write state, and return zero values for
unknown or malformed input.

| Function | Returns |
|---|---|
| `HasPermit(holder, permitID string) bool` | Whether `holder` holds the permit. |
| `GetCredentialID(holder, permitID string) string` | e.g. `B404-V1-GRASS-1`, or `""`. |
| `GetCredentialHolder(credentialID string) string` | Holder address, or `""`. |
| `GetApplicationStatus(holder, permitID string) string` | `NOT_APPLIED`, `REJECTED` or `APPROVED`. |
| `GetAppealsRemaining(holder, permitID string) int` | Appeals left (0 once approved or exhausted). |
| `PreviewAppeal(applicant, permitID, form, declaration, witness string) string` | What `Appeal` would return now: `WOULD_APPROVE:<id>`, `WOULD_REJECT:<reason> ...`, `ALREADY_ISSUED:<id>` or `ERROR:<code>`. |
| `GetPolicyVersion() string` | `V1`. |
| `GetRealmPath() string` | The Bureau's package path. |
| `Stats() (applications, citizens, outcomes, rejections, issued, consents int)` | Aggregate counters. |

Permit IDs: `grass`, `opinion`, `busy`. Holder addresses must be canonical
lowercase `g1` addresses.

From outside the chain, the same functions are available for free through
`vm/qeval`:

```sh
gnokey query vm/qeval -remote <rpc> \
  -data 'gno.land/r/<ns>/bureau404/v1.HasPermit("g1...","grass")'
```

## Things to know

- **Addresses are not people.** One person can hold several wallets, and the
  witness rule does not prove distinct humans. Do not use a Bureau permit for
  anything where Sybil resistance matters.
- **Credentials are permanent.** There is no revocation, so you do not need to
  re-check later, but you also cannot rely on the Bureau to take one away.
- **Fiction.** The permits mean nothing outside the game. Gate jokes, badges,
  and lawns with them, not anything of value.
- **Self-authored example.** The Grass Club was written by the same team as the
  Bureau. It demonstrates the integration; it is not evidence of independent
  adoption.

## Local development

Put your realm next to the Bureau in a `gnowork.toml` workspace (as
`gno/` is here) so `gno test` and `gnodev` resolve the import locally, and
use the placeholder path `gno.land/r/bureau404dev/bureau404/v1`. Before
deploying, switch the import to the live path.
