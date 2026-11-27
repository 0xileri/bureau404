# Bureau 404 smoke test

- Date (UTC): 20261127T131720Z
- Chain ID: `dev`
- RPC: `127.0.0.1:26657`
- Bureau: `gno.land/r/g1vk4gmgchhjtgh44f4z2z6u309xr39m6y0eujr5/bureau404/v1`
- Grass Club: `gno.land/r/g1vk4gmgchhjtgh44f4z2z6u309xr39m6y0eujr5/grassclub/v1`
- Alice: `g1vk4gmgchhjtgh44f4z2z6u309xr39m6y0eujr5`
- Bob: `g13hezflqeq7u5s8yk438ykvve4fxe7khfqq3p9s`
- Charlie: `g19qgp3944l8erf3kr77pxqcvqf5g69xu4rqupel`
- Gas wanted / fee per tx: 20000000 / 20000ugnot

| # | Signer | Message | Call | Result | Expected | Check | Gas used | Storage delta | Height | Tx hash |
|---:|---|---|---|---|---|---|---:|---:|---:|---|
| 1 | Alice | call | `g1vk4gmgchhjtgh44f4z2z6u309xr39m6y0eujr5/bureau404/v1.Apply("grass")` | `REJECTED:PRIOR_REJECTION_REQUIRED notice=1 appeals_left=8` | `REJECTED:PRIOR_REJECTION_REQUIRED…` | pass | 7770221 | 13007 bytes | 21 | `aJeAednGxTRUa5NLQY0tOy6t2Uit9DcpLWqp9HPOHHc=` |
| 2 | Alice | call | `g1vk4gmgchhjtgh44f4z2z6u309xr39m6y0eujr5/bureau404/v1.Apply("grass")` | `ALREADY_APPLIED:REJECTED notice=1 appeals_left=8` | `ALREADY_APPLIED:REJECTED…` | pass | 4789653 | 0 bytes | 22 | `hibRtvLhqARmwQjfAdbWzsdGsA0Qf9qIym03ptkfgDU=` |
| 3 | Bob | call | `g1vk4gmgchhjtgh44f4z2z6u309xr39m6y0eujr5/bureau404/v1.Apply("grass")` | `REJECTED:PRIOR_REJECTION_REQUIRED notice=2 appeals_left=8` | `REJECTED:PRIOR_REJECTION_REQUIRED…` | pass | 8946421 | 2473 bytes | 23 | `iVYo1Cdx2JD7hP9fbyrFXqZ9OYFlEjeRAEwZuPmlZ60=` |
| 4 | Charlie | call | `g1vk4gmgchhjtgh44f4z2z6u309xr39m6y0eujr5/grassclub/v1.EnterClub()` | `DENIED:GRASS_PERMIT_REQUIRED` | `DENIED:GRASS_PERMIT_REQUIRED…` | pass | 5159861 | 0 bytes | 24 | `ptbAE5SUXABCtpaeW5jMiv8oeViu+J5UWNLTegc4LDA=` |
| 5 | Alice | call | `g1vk4gmgchhjtgh44f4z2z6u309xr39m6y0eujr5/grassclub/v1.EnterClub()` | `DENIED:GRASS_PERMIT_REQUIRED` | `DENIED:GRASS_PERMIT_REQUIRED…` | pass | 5482596 | 0 bytes | 25 | `3wNNJ4PYvH0GUjpWdjoADWbEKYVh/u7/zisHsgW+0wc=` |
| 6 | Alice | call | `g1vk4gmgchhjtgh44f4z2z6u309xr39m6y0eujr5/bureau404/v1.Appeal("grass", "FORM-1", "OUTDOORS", "")` | `REJECTED:WRONG_FORM notice=3 appeals_left=7` | `REJECTED:WRONG_FORM…` | pass | 8722788 | 169 bytes | 26 | `9/y+FmbVBeeM33CDbDD+uhJvFiMTErUnJXabU214edM=` |
| 7 | Alice | call | `g1vk4gmgchhjtgh44f4z2z6u309xr39m6y0eujr5/bureau404/v1.Appeal("grass", "FORM-404", "INDOORS", "")` | `REJECTED:WRONG_DECLARATION notice=4 appeals_left=6` | `REJECTED:WRONG_DECLARATION…` | pass | 8736100 | 166 bytes | 27 | `iSTnKJri2eHD5Xt2eu6a69E30UnTXhRnO98U8q40MII=` |
| 8 | Alice | call | `g1vk4gmgchhjtgh44f4z2z6u309xr39m6y0eujr5/bureau404/v1.Appeal("grass", "FORM-404", "OUTDOORS", "g13hezflqeq7…")` | `REJECTED:NO_WITNESS_CONSENT notice=5 appeals_left=5` | `REJECTED:NO_WITNESS_CONSENT…` | pass | 9436345 | 209 bytes | 28 | `uCmnU8EsK8kp7+ixYBa+fRJkPZkp+IPDmwmjFYx2PAY=` |
| 9 | Charlie | call | `g1vk4gmgchhjtgh44f4z2z6u309xr39m6y0eujr5/bureau404/v1.AuthorizeWitness("grass", "g1vk4gmgchhj…")` | `ERROR:WITNESS_NOT_REJECTED` | `ERROR:WITNESS_NOT_REJECTED…` | pass | 4614625 | 0 bytes | 29 | `ypv+NaXPwYWizA8LSPzCqe7OwftRtTy0hYzbPHzls3Q=` |
| 10 | Bob | call | `g1vk4gmgchhjtgh44f4z2z6u309xr39m6y0eujr5/bureau404/v1.AuthorizeWitness("grass", "g1vk4gmgchhj…")` | `AUTHORIZED permit=grass applicant=g1vk4gmgchhjtgh44f4z2z6u309xr39m6y0eujr5 slots_left=19` | `AUTHORIZED…` | pass | 7311390 | 867 bytes | 30 | `88FgtK66yXeVPXzwRRIaI3et+n3j5qf1POI1GMMIznY=` |
| 11 | Bob | call | `g1vk4gmgchhjtgh44f4z2z6u309xr39m6y0eujr5/bureau404/v1.RevokeWitness("grass", "g1vk4gmgchhj…")` | `REVOKED permit=grass applicant=g1vk4gmgchhjtgh44f4z2z6u309xr39m6y0eujr5` | `REVOKED…` | pass | 6693493 | 7 bytes | 31 | `/FsRlJDTrmFODv8LFQ2pLOPM56ngpqbx9HQLApUOxoU=` |
| 12 | Alice | call | `g1vk4gmgchhjtgh44f4z2z6u309xr39m6y0eujr5/bureau404/v1.Appeal("grass", "FORM-404", "OUTDOORS", "g13hezflqeq7…")` | `REJECTED:WITNESS_CONSENT_REVOKED notice=6 appeals_left=4` | `REJECTED:WITNESS_CONSENT_REVOKED…` | pass | 9541573 | 228 bytes | 32 | `ktFjsekbwgkjN1DWFGKge3be+5mGaiJKN8OMLtPH+YE=` |
| 13 | Bob | call | `g1vk4gmgchhjtgh44f4z2z6u309xr39m6y0eujr5/bureau404/v1.AuthorizeWitness("grass", "g1vk4gmgchhj…")` | `AUTHORIZED:REACTIVATED permit=grass applicant=g1vk4gmgchhjtgh44f4z2z6u309xr39m6y0eujr5` | `AUTHORIZED:REACTIVATED…` | pass | 6612709 | 0 bytes | 33 | `rEZcSx53+vnpaVyWHAmF/7AkC5yVqVjAJsUDAwkXSUA=` |
| 14 | (query) | qeval | `PreviewAppeal(alice)` | `("WOULD_APPROVE:B404-V1-GRASS-1" string)` | `WOULD_APPROVE:B404-V1-GRASS-` | pass | - | - | - | - |
| 15 | Alice | call | `g1vk4gmgchhjtgh44f4z2z6u309xr39m6y0eujr5/bureau404/v1.Appeal("grass", "FORM-404", "OUTDOORS", "g13hezflqeq7…")` | `APPROVED:B404-V1-GRASS-1 notice=7` | `APPROVED:B404-V1-GRASS-…` | pass | 10439468 | 5290 bytes | 34 | `gFYTDGBDPGQWPyVNDGGCB3ZooSKVjGAMqbvY0cu4t10=` |
| 16 | Alice | call | `g1vk4gmgchhjtgh44f4z2z6u309xr39m6y0eujr5/bureau404/v1.Appeal("grass", "FORM-404", "OUTDOORS", "g13hezflqeq7…")` | `ALREADY_ISSUED:B404-V1-GRASS-1` | `ALREADY_ISSUED:B404-V1-GRASS-1…` | pass | 5122503 | 0 bytes | 35 | `H8MNz/SyoZUnSCGrqLK2mJmxiMkOByTQ5iMpBRnOzyI=` |
| 17 | Bob | call | `g1vk4gmgchhjtgh44f4z2z6u309xr39m6y0eujr5/bureau404/v1.RevokeWitness("grass", "g1vk4gmgchhj…")` | `ERROR:CONSENT_ALREADY_USED` | `ERROR:CONSENT_ALREADY_USED…` | pass | 5228446 | 0 bytes | 36 | `kIsnxc5HUV5q55oDf+pFEBn8gC9a2jKEMFWu1lA6sEU=` |
| 18 | Alice | call | `g1vk4gmgchhjtgh44f4z2z6u309xr39m6y0eujr5/grassclub/v1.EnterClub()` | `WELCOME` | `WELCOME…` | pass | 8214258 | 11142 bytes | 37 | `w/AyfFOHJcUON1HKEGhyu7ts+BHdxRKlQMKs6Na5+rc=` |
| 19 | Alice | call | `g1vk4gmgchhjtgh44f4z2z6u309xr39m6y0eujr5/grassclub/v1.EnterClub()` | `WELCOME` | `WELCOME…` | pass | 5935975 | 0 bytes | 38 | `dthQDYCscTzyKMLUQQuV+/vbVJm7a8P/zleXeCQqOhY=` |
| 20 | Charlie | call | `g1vk4gmgchhjtgh44f4z2z6u309xr39m6y0eujr5/grassclub/v1.EnterClub()` | `DENIED:GRASS_PERMIT_REQUIRED` | `DENIED:GRASS_PERMIT_REQUIRED…` | pass | 5161078 | 0 bytes | 39 | `0f3o/yb4AT3PgO1PdSQvAcgtMlj7rmXADiq+8uNVu9A=` |
| 21 | Bob | call | `g1vk4gmgchhjtgh44f4z2z6u309xr39m6y0eujr5/grassclub/v1.EnterClub()` | `DENIED:GRASS_PERMIT_REQUIRED` | `DENIED:GRASS_PERMIT_REQUIRED…` | pass | 5482650 | 0 bytes | 40 | `CPgB+evBa21MUZpByeiAuLkLZlMPxnABraMvMfCOxy8=` |
| 22 | Bob | call | `g1vk4gmgchhjtgh44f4z2z6u309xr39m6y0eujr5/bureau404/v1.Apply("opinion")` | `REJECTED:PRIOR_REJECTION_REQUIRED notice=8 appeals_left=8` | `REJECTED:PRIOR_REJECTION_REQUIRED…` | pass | 8599948 | 2426 bytes | 41 | `OBtu2AqomMhlV45zqg4yBax0+i3TZB18g5HusquqrOQ=` |
| 23 | Alice | call | `g1vk4gmgchhjtgh44f4z2z6u309xr39m6y0eujr5/bureau404/v1.AuthorizeWitness("grass", "g13hezflqeq7…")` | `AUTHORIZED permit=grass applicant=g13hezflqeq7u5s8yk438ykvve4fxe7khfqq3p9s slots_left=19` | `AUTHORIZED…` | pass | 7329251 | 842 bytes | 42 | `aGfDICLCT0JmDRmhMD4pyMEbqOL4BBlUs6NZjXr179Y=` |
| 24 | Bob | call | `g1vk4gmgchhjtgh44f4z2z6u309xr39m6y0eujr5/bureau404/v1.Appeal("grass", "FORM-404", "OUTDOORS", "g1vk4gmgchhj…")` | `APPROVED:B404-V1-GRASS-2 notice=9` | `APPROVED:B404-V1-GRASS-…` | pass | 10771706 | 792 bytes | 43 | `AMnoYqlj55lXXhnnYiSc2SmzxN4BtKlqQONLuXu4gGs=` |
| 25 | Bob | call | `g1vk4gmgchhjtgh44f4z2z6u309xr39m6y0eujr5/grassclub/v1.EnterClub()` | `WELCOME` | `WELCOME…` | pass | 9181744 | 622 bytes | 44 | `R3gb8XXJKqP6EqutPTZWzoPiMzST6lbJRfAmgv5CgeQ=` |
| 26 | (query) | qeval | `HasPermit(alice, grass)` | `(true bool)` | `true` | pass | - | - | - | - |
| 27 | (query) | qeval | `HasPermit(bob, grass)` | `(true bool)` | `true` | pass | - | - | - | - |
| 28 | (query) | qeval | `HasPermit(charlie, grass)` | `(false bool)` | `false` | pass | - | - | - | - |
| 29 | (query) | qeval | `HasPermit(alice, opinion)` | `(false bool)` | `false` | pass | - | - | - | - |
| 30 | (query) | qeval | `GetCredentialHolder(B404-V1-GRASS-1)` | `("g1vk4gmgchhjtgh44f4z2z6u309xr39m6y0eujr5" string)` | `g1vk4gmgchhjtgh44f4z2z6u309xr39m6y0eujr5` | pass | - | - | - | - |
| 31 | (query) | qeval | `GetCredentialHolder(B404-V1-GRASS-2)` | `("g13hezflqeq7u5s8yk438ykvve4fxe7khfqq3p9s" string)` | `g13hezflqeq7u5s8yk438ykvve4fxe7khfqq3p9s` | pass | - | - | - | - |
| 32 | (query) | qeval | `GetApplicationStatus(charlie, grass)` | `("NOT_APPLIED" string)` | `NOT_APPLIED` | pass | - | - | - | - |
| 33 | (query) | qeval | `GetApplicationStatus(bob, opinion)` | `("REJECTED" string)` | `REJECTED` | pass | - | - | - | - |
| 34 | (query) | qeval | `club.IsMember(alice)` | `(true bool)` | `true` | pass | - | - | - | - |
| 35 | (query) | qeval | `club.IsMember(bob)` | `(true bool)` | `true` | pass | - | - | - | - |
| 36 | (query) | qeval | `club.IsMember(charlie)` | `(false bool)` | `false` | pass | - | - | - | - |
| 37 | (query) | qrender | `:verify/B404-V1-GRASS-1` | contains | `Holder:     g1vk4gmgchhjtgh44f4z2z6u309xr39m6y0eujr5` | pass | - | - | - | - |
| 38 | (query) | qrender | `:verify/B404-V1-GRASS-999999` | contains | `Status: NOT FOUND` | pass | - | - | - | - |
| 39 | (query) | qrender | `:citizen/g1vk4gmgchhjtgh44f4z2z6u309xr39m6y0eujr5` | contains | `WITNESS_CONSENT_REVOKED` | pass | - | - | - | - |
| 40 | (query) | qrender | `:archive` | contains | `Archive of Notices` | pass | - | - | - | - |
| 41 | (query) | qrender | `:` | contains | `Permission denied. Find the loophole.` | pass | - | - | - | - |

Note: MsgRun steps skipped: this chain's run_submitters param (["g109w6e3jf6sv7xpvj8f55esk6fr403neujue3hy"]) does not list all three signers, so they cannot send MsgRun. Bob's opinion application was sent as a call instead. The MsgRun path is covered on local chains.

**Result: all 41 checks passed.**
