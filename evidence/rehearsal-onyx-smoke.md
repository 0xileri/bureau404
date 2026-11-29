# Bureau 404 smoke test

- Date (UTC): 20261129T145914Z
- Chain ID: `dev`
- RPC: `127.0.0.1:26657`
- Bureau: `gno.land/r/g1u03j09w9flfk2lghw27najxqg4ak2m2q53skum/bureau404/v1`
- Grass Club: `gno.land/r/g1u03j09w9flfk2lghw27najxqg4ak2m2q53skum/grassclub/v1`
- Alice: `g1u03j09w9flfk2lghw27najxqg4ak2m2q53skum`
- Bob: `g1n3jzwy50j866ca8xcd44x2yfxdl9avqvupzu2d`
- Charlie: `g1snlkgmwskexrpsfqy2322zlkwr729cv6e8x7tp`
- Gas wanted / fee per tx: 20000000 / 20000ugnot

| # | Signer | Message | Call | Result | Expected | Check | Gas used | Storage delta | Height | Tx hash |
|---:|---|---|---|---|---|---|---:|---:|---:|---|
| 1 | Alice | call | `g1u03j09w9flfk2lghw27najxqg4ak2m2q53skum/bureau404/v1.Apply("grass")` | `REJECTED:PRIOR_REJECTION_REQUIRED notice=1 appeals_left=8` | `REJECTED:PRIOR_REJECTION_REQUIRED…` | pass | 7770221 | 13007 bytes | 21 | `5OhTswB2/Ry+rX53i0GrsmkBe9ZemeLp1lCpto4Dt9w=` |
| 2 | Alice | call | `g1u03j09w9flfk2lghw27najxqg4ak2m2q53skum/bureau404/v1.Apply("grass")` | `ALREADY_APPLIED:REJECTED notice=1 appeals_left=8` | `ALREADY_APPLIED:REJECTED…` | pass | 4789653 | 0 bytes | 22 | `KLE8cunuPYbpVJjIUE7EQHl5pQMXALZiaWYCiRzLkFo=` |
| 3 | Bob | call | `g1u03j09w9flfk2lghw27najxqg4ak2m2q53skum/bureau404/v1.Apply("grass")` | `REJECTED:PRIOR_REJECTION_REQUIRED notice=2 appeals_left=8` | `REJECTED:PRIOR_REJECTION_REQUIRED…` | pass | 8946421 | 2473 bytes | 23 | `uv0CQ4fUnpPfvYJKNKWloA2t69i2t7XzwO/Y967Jg3c=` |
| 4 | Charlie | call | `g1u03j09w9flfk2lghw27najxqg4ak2m2q53skum/grassclub/v1.EnterClub()` | `DENIED:GRASS_PERMIT_REQUIRED` | `DENIED:GRASS_PERMIT_REQUIRED…` | pass | 5157020 | 0 bytes | 24 | `JjZS7SOQFaQ1rppSeSnMP1bJfQ86YhQH/r/zmbxA2Ow=` |
| 5 | Alice | call | `g1u03j09w9flfk2lghw27najxqg4ak2m2q53skum/grassclub/v1.EnterClub()` | `DENIED:GRASS_PERMIT_REQUIRED` | `DENIED:GRASS_PERMIT_REQUIRED…` | pass | 5481649 | 0 bytes | 25 | `uHBNCZdRfQvQ2cgk3AucWSe/JA8hRDj2o+beCCHIDUU=` |
| 6 | Alice | call | `g1u03j09w9flfk2lghw27najxqg4ak2m2q53skum/bureau404/v1.Appeal("grass", "FORM-1", "OUTDOORS", "")` | `REJECTED:WRONG_FORM notice=3 appeals_left=7` | `REJECTED:WRONG_FORM…` | pass | 8722788 | 169 bytes | 26 | `Y5aRAxyiRZrE17B3ZngT99Bqpj4tQfvdPRLO/JF6Wxs=` |
| 7 | Alice | call | `g1u03j09w9flfk2lghw27najxqg4ak2m2q53skum/bureau404/v1.Appeal("grass", "FORM-404", "INDOORS", "")` | `REJECTED:WRONG_DECLARATION notice=4 appeals_left=6` | `REJECTED:WRONG_DECLARATION…` | pass | 8736100 | 166 bytes | 27 | `FrI5vW+TlKCor8I9PDV7xPIppVLOqK2QsiYRLf0HcKY=` |
| 8 | Alice | call | `g1u03j09w9flfk2lghw27najxqg4ak2m2q53skum/bureau404/v1.Appeal("grass", "FORM-404", "OUTDOORS", "g1n3jzwy50j8…")` | `REJECTED:NO_WITNESS_CONSENT notice=5 appeals_left=5` | `REJECTED:NO_WITNESS_CONSENT…` | pass | 9437292 | 209 bytes | 28 | `38bJoj9uceU05lR+7+mYwQxzc+l1aWnJqt56cyc3Zt8=` |
| 9 | Charlie | call | `g1u03j09w9flfk2lghw27najxqg4ak2m2q53skum/bureau404/v1.AuthorizeWitness("grass", "g1u03j09w9fl…")` | `ERROR:WITNESS_NOT_REJECTED` | `ERROR:WITNESS_NOT_REJECTED…` | pass | 4613678 | 0 bytes | 29 | `qKOqLkWm7CB8uBjrBIXOgm3j3lx/By/HFtZNu5yFwys=` |
| 10 | Bob | call | `g1u03j09w9flfk2lghw27najxqg4ak2m2q53skum/bureau404/v1.AuthorizeWitness("grass", "g1u03j09w9fl…")` | `AUTHORIZED permit=grass applicant=g1u03j09w9flfk2lghw27najxqg4ak2m2q53skum slots_left=19` | `AUTHORIZED…` | pass | 7310443 | 867 bytes | 30 | `XEhCxItMJL87v6s1C8OA8ch3dRVQOnTdibJDb7i5j1Q=` |
| 11 | Bob | call | `g1u03j09w9flfk2lghw27najxqg4ak2m2q53skum/bureau404/v1.RevokeWitness("grass", "g1u03j09w9fl…")` | `REVOKED permit=grass applicant=g1u03j09w9flfk2lghw27najxqg4ak2m2q53skum` | `REVOKED…` | pass | 6692546 | 7 bytes | 31 | `6h2kA4RAe5DmKA5PKmoj4QgRTZYRTSoxPe6UjUljLtM=` |
| 12 | Alice | call | `g1u03j09w9flfk2lghw27najxqg4ak2m2q53skum/bureau404/v1.Appeal("grass", "FORM-404", "OUTDOORS", "g1n3jzwy50j8…")` | `REJECTED:WITNESS_CONSENT_REVOKED notice=6 appeals_left=4` | `REJECTED:WITNESS_CONSENT_REVOKED…` | pass | 9542520 | 228 bytes | 32 | `4WIhQ2kNuQi54vN5MWlxjip1lzTNuKOCk5sAldXq16M=` |
| 13 | Bob | call | `g1u03j09w9flfk2lghw27najxqg4ak2m2q53skum/bureau404/v1.AuthorizeWitness("grass", "g1u03j09w9fl…")` | `AUTHORIZED:REACTIVATED permit=grass applicant=g1u03j09w9flfk2lghw27najxqg4ak2m2q53skum` | `AUTHORIZED:REACTIVATED…` | pass | 6611762 | 0 bytes | 33 | `2iJ4gW0lUmiy21zfTXkqc0ZWaUVy8V7jAaXochM8400=` |
| 14 | (query) | qeval | `PreviewAppeal(alice)` | `("WOULD_APPROVE:B404-V1-GRASS-1" string)` | `WOULD_APPROVE:B404-V1-GRASS-` | pass | - | - | - | - |
| 15 | Alice | call | `g1u03j09w9flfk2lghw27najxqg4ak2m2q53skum/bureau404/v1.Appeal("grass", "FORM-404", "OUTDOORS", "g1n3jzwy50j8…")` | `APPROVED:B404-V1-GRASS-1 notice=7` | `APPROVED:B404-V1-GRASS-…` | pass | 10440415 | 5290 bytes | 34 | `Im6w/nEcVSKx5KU85K9Vt3yxqZcLZz6bqJd+BEsrJeI=` |
| 16 | Alice | call | `g1u03j09w9flfk2lghw27najxqg4ak2m2q53skum/bureau404/v1.Appeal("grass", "FORM-404", "OUTDOORS", "g1n3jzwy50j8…")` | `ALREADY_ISSUED:B404-V1-GRASS-1` | `ALREADY_ISSUED:B404-V1-GRASS-1…` | pass | 5123450 | 0 bytes | 35 | `RCRPc0k8i/cjnhhpm34iuBKomy3qXuaTZJ2LIthcWtE=` |
| 17 | Bob | call | `g1u03j09w9flfk2lghw27najxqg4ak2m2q53skum/bureau404/v1.RevokeWitness("grass", "g1u03j09w9fl…")` | `ERROR:CONSENT_ALREADY_USED` | `ERROR:CONSENT_ALREADY_USED…` | pass | 5227499 | 0 bytes | 36 | `ZPSLrmNoWP6GpuUXtCpUwV4i9NY2T+MVZGuxsjNeUMI=` |
| 18 | Alice | call | `g1u03j09w9flfk2lghw27najxqg4ak2m2q53skum/grassclub/v1.EnterClub()` | `WELCOME` | `WELCOME…` | pass | 8212364 | 11142 bytes | 37 | `/KDnW6hNLZgwtOoFDH5hjCun6zCwhyQTCGwQM91w1+o=` |
| 19 | Alice | call | `g1u03j09w9flfk2lghw27najxqg4ak2m2q53skum/grassclub/v1.EnterClub()` | `WELCOME` | `WELCOME…` | pass | 5935028 | 0 bytes | 38 | `Cn7ACcT3nHL5STvGTh4DHRLeVmdY50dXJ+XlKvNIO20=` |
| 20 | Charlie | call | `g1u03j09w9flfk2lghw27najxqg4ak2m2q53skum/grassclub/v1.EnterClub()` | `DENIED:GRASS_PERMIT_REQUIRED` | `DENIED:GRASS_PERMIT_REQUIRED…` | pass | 5158237 | 0 bytes | 39 | `jkt6HMNpMEUqS07FtZJL7YZnBY3qYhBr5EHRumg5gQc=` |
| 21 | Bob | call | `g1u03j09w9flfk2lghw27najxqg4ak2m2q53skum/grassclub/v1.EnterClub()` | `DENIED:GRASS_PERMIT_REQUIRED` | `DENIED:GRASS_PERMIT_REQUIRED…` | pass | 5483597 | 0 bytes | 40 | `d572HpvpO5IrNmIAS7My+rgSN8En6fY5QVKjbc8iSNs=` |
| 22 | Bob | call | `g1u03j09w9flfk2lghw27najxqg4ak2m2q53skum/bureau404/v1.Apply("opinion")` | `REJECTED:PRIOR_REJECTION_REQUIRED notice=8 appeals_left=8` | `REJECTED:PRIOR_REJECTION_REQUIRED…` | pass | 8599948 | 2426 bytes | 41 | `JIyJ826YbL+Fn0tew+nNtwvGA5KpsPQQik6/xWNsWmc=` |
| 23 | Alice | call | `g1u03j09w9flfk2lghw27najxqg4ak2m2q53skum/bureau404/v1.AuthorizeWitness("grass", "g1n3jzwy50j8…")` | `AUTHORIZED permit=grass applicant=g1n3jzwy50j866ca8xcd44x2yfxdl9avqvupzu2d slots_left=19` | `AUTHORIZED…` | pass | 7330198 | 842 bytes | 42 | `KKknGzLKwOm/+ymE0M3x79JtPI16t8S0hviloExXWSA=` |
| 24 | Bob | call | `g1u03j09w9flfk2lghw27najxqg4ak2m2q53skum/bureau404/v1.Appeal("grass", "FORM-404", "OUTDOORS", "g1u03j09w9fl…")` | `APPROVED:B404-V1-GRASS-2 notice=9` | `APPROVED:B404-V1-GRASS-…` | pass | 10770759 | 792 bytes | 43 | `IxQyUO5pt5TOCTG4w+FcPlguo6RITbp2SpOtZaYWOoU=` |
| 25 | Bob | call | `g1u03j09w9flfk2lghw27najxqg4ak2m2q53skum/grassclub/v1.EnterClub()` | `WELCOME` | `WELCOME…` | pass | 9183638 | 622 bytes | 44 | `XLN7jPcvos7iPHdVkZfWK+Ihg5x6p9KQWJzUNL0uVXk=` |
| 26 | (query) | qeval | `HasPermit(alice, grass)` | `(true bool)` | `true` | pass | - | - | - | - |
| 27 | (query) | qeval | `HasPermit(bob, grass)` | `(true bool)` | `true` | pass | - | - | - | - |
| 28 | (query) | qeval | `HasPermit(charlie, grass)` | `(false bool)` | `false` | pass | - | - | - | - |
| 29 | (query) | qeval | `HasPermit(alice, opinion)` | `(false bool)` | `false` | pass | - | - | - | - |
| 30 | (query) | qeval | `GetCredentialHolder(B404-V1-GRASS-1)` | `("g1u03j09w9flfk2lghw27najxqg4ak2m2q53skum" string)` | `g1u03j09w9flfk2lghw27najxqg4ak2m2q53skum` | pass | - | - | - | - |
| 31 | (query) | qeval | `GetCredentialHolder(B404-V1-GRASS-2)` | `("g1n3jzwy50j866ca8xcd44x2yfxdl9avqvupzu2d" string)` | `g1n3jzwy50j866ca8xcd44x2yfxdl9avqvupzu2d` | pass | - | - | - | - |
| 32 | (query) | qeval | `GetApplicationStatus(charlie, grass)` | `("NOT_APPLIED" string)` | `NOT_APPLIED` | pass | - | - | - | - |
| 33 | (query) | qeval | `GetApplicationStatus(bob, opinion)` | `("REJECTED" string)` | `REJECTED` | pass | - | - | - | - |
| 34 | (query) | qeval | `club.IsMember(alice)` | `(true bool)` | `true` | pass | - | - | - | - |
| 35 | (query) | qeval | `club.IsMember(bob)` | `(true bool)` | `true` | pass | - | - | - | - |
| 36 | (query) | qeval | `club.IsMember(charlie)` | `(false bool)` | `false` | pass | - | - | - | - |
| 37 | (query) | qrender | `:verify/B404-V1-GRASS-1` | contains | `Holder:     g1u03j09w9flfk2lghw27najxqg4ak2m2q53skum` | pass | - | - | - | - |
| 38 | (query) | qrender | `:verify/B404-V1-GRASS-999999` | contains | `Status: NOT FOUND` | pass | - | - | - | - |
| 39 | (query) | qrender | `:citizen/g1u03j09w9flfk2lghw27najxqg4ak2m2q53skum` | contains | `WITNESS_CONSENT_REVOKED` | pass | - | - | - | - |
| 40 | (query) | qrender | `:archive` | contains | `Archive of Notices` | pass | - | - | - | - |
| 41 | (query) | qrender | `:` | contains | `Permission denied. Find the loophole.` | pass | - | - | - | - |

Note: MsgRun steps skipped: this chain's run_submitters param (["g1l69tcguu8qr9p0zkwa4fknu7y7sfjayhlr2vvg"]) does not list all three signers, so they cannot send MsgRun. Bob's opinion application was sent as a call instead. The MsgRun path is covered on local chains.

**Result: all 41 checks passed.**
