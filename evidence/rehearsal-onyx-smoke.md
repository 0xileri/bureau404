# Bureau 404 smoke test

- Date (UTC): 20261204T231007Z
- Chain ID: `dev`
- RPC: `127.0.0.1:26657`
- Bureau: `gno.land/r/g1rw69jsp4j9hj4d459lcw9us7ana4dk7z4ql72v/bureau404/v1`
- Grass Club: `gno.land/r/g1rw69jsp4j9hj4d459lcw9us7ana4dk7z4ql72v/grassclub/v1`
- Alice: `g1rw69jsp4j9hj4d459lcw9us7ana4dk7z4ql72v`
- Bob: `g1j3qvv0y40dc0ufhz48zweskfnutdpgpacp02cz`
- Charlie: `g1gmxzzzthefraunx04krhdsqx62xzspjylet0hp`
- Gas wanted / fee per tx: 20000000 / 20000ugnot

| # | Signer | Message | Call | Result | Expected | Check | Gas used | Storage delta | Height | Tx hash |
|---:|---|---|---|---|---|---|---:|---:|---:|---|
| 1 | Alice | call | `g1rw69jsp4j9hj4d459lcw9us7ana4dk7z4ql72v/bureau404/v1.Apply("grass")` | `REJECTED:PRIOR_REJECTION_REQUIRED notice=1 appeals_left=8` | `REJECTED:PRIOR_REJECTION_REQUIRED…` | pass | 7770221 | 13007 bytes | 21 | `iUYrdMHtG3qpGLYtzsbLDn0qpyaiDTFNCNWt0HUZMo0=` |
| 2 | Alice | call | `g1rw69jsp4j9hj4d459lcw9us7ana4dk7z4ql72v/bureau404/v1.Apply("grass")` | `ALREADY_APPLIED:REJECTED notice=1 appeals_left=8` | `ALREADY_APPLIED:REJECTED…` | pass | 4789653 | 0 bytes | 22 | `PdH7ZU5fjh2dLocQfyvXlGvsSKOeqMPVu6k7BEwPT6M=` |
| 3 | Bob | call | `g1rw69jsp4j9hj4d459lcw9us7ana4dk7z4ql72v/bureau404/v1.Apply("grass")` | `REJECTED:PRIOR_REJECTION_REQUIRED notice=2 appeals_left=8` | `REJECTED:PRIOR_REJECTION_REQUIRED…` | pass | 8946421 | 2473 bytes | 23 | `Vhar+byaTtxDjZXjJ8DGE1tVDAoXZ+NsatgOqK4duxA=` |
| 4 | Charlie | call | `g1rw69jsp4j9hj4d459lcw9us7ana4dk7z4ql72v/grassclub/v1.EnterClub()` | `DENIED:GRASS_PERMIT_REQUIRED` | `DENIED:GRASS_PERMIT_REQUIRED…` | pass | 5152040 | 0 bytes | 24 | `nulSTGE/hCnVwiVElTLu9w0fhNJmh1OrxyuLHpRS00I=` |
| 5 | Alice | call | `g1rw69jsp4j9hj4d459lcw9us7ana4dk7z4ql72v/grassclub/v1.EnterClub()` | `DENIED:GRASS_PERMIT_REQUIRED` | `DENIED:GRASS_PERMIT_REQUIRED…` | pass | 5483543 | 0 bytes | 25 | `lkubLQH1BfsmHEtPKTFFrRn9h1qtG4BZm8ZnwdEzQL4=` |
| 6 | Alice | call | `g1rw69jsp4j9hj4d459lcw9us7ana4dk7z4ql72v/bureau404/v1.Appeal("grass", "FORM-1", "OUTDOORS", "")` | `REJECTED:WRONG_FORM notice=3 appeals_left=7` | `REJECTED:WRONG_FORM…` | pass | 8722788 | 169 bytes | 26 | `pm/C1itE5yduJwyJgFKo3WZpwTiVQlDP8J2ZxqK9XZM=` |
| 7 | Alice | call | `g1rw69jsp4j9hj4d459lcw9us7ana4dk7z4ql72v/bureau404/v1.Appeal("grass", "FORM-404", "INDOORS", "")` | `REJECTED:WRONG_DECLARATION notice=4 appeals_left=6` | `REJECTED:WRONG_DECLARATION…` | pass | 8736100 | 166 bytes | 27 | `WcZ/71bYUJAnBB980B7ZgDxhqUVFmR35qXzlk7nQgl0=` |
| 8 | Alice | call | `g1rw69jsp4j9hj4d459lcw9us7ana4dk7z4ql72v/bureau404/v1.Appeal("grass", "FORM-404", "OUTDOORS", "g1j3qvv0y40d…")` | `REJECTED:NO_WITNESS_CONSENT notice=5 appeals_left=5` | `REJECTED:NO_WITNESS_CONSENT…` | pass | 9434451 | 209 bytes | 28 | `Pn0ssjSTXMAQIdMXF95YoIJQVYIX2NcO4SaM2dDuYdg=` |
| 9 | Charlie | call | `g1rw69jsp4j9hj4d459lcw9us7ana4dk7z4ql72v/bureau404/v1.AuthorizeWitness("grass", "g1rw69jsp4j9…")` | `ERROR:WITNESS_NOT_REJECTED` | `ERROR:WITNESS_NOT_REJECTED…` | pass | 4615327 | 0 bytes | 29 | `Z9S2qj+Iec4Gkajdcr3aeH8i4jhcsdQ8/GulbrPEna0=` |
| 10 | Bob | call | `g1rw69jsp4j9hj4d459lcw9us7ana4dk7z4ql72v/bureau404/v1.AuthorizeWitness("grass", "g1rw69jsp4j9…")` | `AUTHORIZED permit=grass applicant=g1rw69jsp4j9hj4d459lcw9us7ana4dk7z4ql72v slots_left=19` | `AUTHORIZED…` | pass | 7312337 | 867 bytes | 30 | `lc3nXVJWpndxJm3D/rHTCdaC9l2EqSx0pkdj5SAdFdU=` |
| 11 | Bob | call | `g1rw69jsp4j9hj4d459lcw9us7ana4dk7z4ql72v/bureau404/v1.RevokeWitness("grass", "g1rw69jsp4j9…")` | `REVOKED permit=grass applicant=g1rw69jsp4j9hj4d459lcw9us7ana4dk7z4ql72v` | `REVOKED…` | pass | 6694440 | 7 bytes | 31 | `eAgLn07W855ciL7l6d+jtM9ubsoIQSwJ4lTuq6mqg1Y=` |
| 12 | Alice | call | `g1rw69jsp4j9hj4d459lcw9us7ana4dk7z4ql72v/bureau404/v1.Appeal("grass", "FORM-404", "OUTDOORS", "g1j3qvv0y40d…")` | `REJECTED:WITNESS_CONSENT_REVOKED notice=6 appeals_left=4` | `REJECTED:WITNESS_CONSENT_REVOKED…` | pass | 9539679 | 228 bytes | 32 | `lOl1wvY/RD6hoMEwtwxrZPi1xGm9+Tsr0BOq+vlaIx4=` |
| 13 | Bob | call | `g1rw69jsp4j9hj4d459lcw9us7ana4dk7z4ql72v/bureau404/v1.AuthorizeWitness("grass", "g1rw69jsp4j9…")` | `AUTHORIZED:REACTIVATED permit=grass applicant=g1rw69jsp4j9hj4d459lcw9us7ana4dk7z4ql72v` | `AUTHORIZED:REACTIVATED…` | pass | 6613656 | 0 bytes | 33 | `Ma4/964gNc7aL4j5L1cuF9dMrzkoO78xIM1loELeTuE=` |
| 14 | (query) | qeval | `PreviewAppeal(alice)` | `("WOULD_APPROVE:B404-V1-GRASS-1" string)` | `WOULD_APPROVE:B404-V1-GRASS-` | pass | - | - | - | - |
| 15 | Alice | call | `g1rw69jsp4j9hj4d459lcw9us7ana4dk7z4ql72v/bureau404/v1.Appeal("grass", "FORM-404", "OUTDOORS", "g1j3qvv0y40d…")` | `APPROVED:B404-V1-GRASS-1 notice=7` | `APPROVED:B404-V1-GRASS-…` | pass | 10437574 | 5290 bytes | 34 | `XNnNicJkniBkFOYpDuMYImKWGElpVaRanrIp0Mp8jOw=` |
| 16 | Alice | call | `g1rw69jsp4j9hj4d459lcw9us7ana4dk7z4ql72v/bureau404/v1.Appeal("grass", "FORM-404", "OUTDOORS", "g1j3qvv0y40d…")` | `ALREADY_ISSUED:B404-V1-GRASS-1` | `ALREADY_ISSUED:B404-V1-GRASS-1…` | pass | 5120609 | 0 bytes | 35 | `HoO68C3D1nAC8VKvszjXFMHrmlvW/8fJ1c/vJeVdddg=` |
| 17 | Bob | call | `g1rw69jsp4j9hj4d459lcw9us7ana4dk7z4ql72v/bureau404/v1.RevokeWitness("grass", "g1rw69jsp4j9…")` | `ERROR:CONSENT_ALREADY_USED` | `ERROR:CONSENT_ALREADY_USED…` | pass | 5229393 | 0 bytes | 36 | `NOTWOfrPPYM66XoXHxyKUyAgV3fIix31M9TX/dK9grM=` |
| 18 | Alice | call | `g1rw69jsp4j9hj4d459lcw9us7ana4dk7z4ql72v/grassclub/v1.EnterClub()` | `WELCOME` | `WELCOME…` | pass | 8216152 | 11142 bytes | 37 | `ouKynW6r9aPxxfkX+OoIIevi4LYRgtbmEVtBg+N2Trc=` |
| 19 | Alice | call | `g1rw69jsp4j9hj4d459lcw9us7ana4dk7z4ql72v/grassclub/v1.EnterClub()` | `WELCOME` | `WELCOME…` | pass | 5936922 | 0 bytes | 38 | `K87xYUwf2fQwLxZ0fmE3+zBI1m5mpVBuBkVkR2RyJNk=` |
| 20 | Charlie | call | `g1rw69jsp4j9hj4d459lcw9us7ana4dk7z4ql72v/grassclub/v1.EnterClub()` | `DENIED:GRASS_PERMIT_REQUIRED` | `DENIED:GRASS_PERMIT_REQUIRED…` | pass | 5153257 | 0 bytes | 39 | `s0dHOEFyBC8MICck4GYEOv+0ncCLwYk/+gv4UFzPvUs=` |
| 21 | Bob | call | `g1rw69jsp4j9hj4d459lcw9us7ana4dk7z4ql72v/grassclub/v1.EnterClub()` | `DENIED:GRASS_PERMIT_REQUIRED` | `DENIED:GRASS_PERMIT_REQUIRED…` | pass | 5480756 | 0 bytes | 40 | `37vhCUF5HcJI4wOdTR+OiwKu+cirMYInhlr3V3URBPM=` |
| 22 | Bob | call | `g1rw69jsp4j9hj4d459lcw9us7ana4dk7z4ql72v/bureau404/v1.Apply("opinion")` | `REJECTED:PRIOR_REJECTION_REQUIRED notice=8 appeals_left=8` | `REJECTED:PRIOR_REJECTION_REQUIRED…` | pass | 8599948 | 2426 bytes | 41 | `6bRaiQcCq8jnhpYbCjokH7km798o7mlARHzxctU2/GA=` |
| 23 | Alice | call | `g1rw69jsp4j9hj4d459lcw9us7ana4dk7z4ql72v/bureau404/v1.AuthorizeWitness("grass", "g1j3qvv0y40d…")` | `AUTHORIZED permit=grass applicant=g1j3qvv0y40dc0ufhz48zweskfnutdpgpacp02cz slots_left=19` | `AUTHORIZED…` | pass | 7327357 | 842 bytes | 42 | `+z+ux/qzCN0E2oZOLLOf24uHH/jAC20Wil/xxcnXwsc=` |
| 24 | Bob | call | `g1rw69jsp4j9hj4d459lcw9us7ana4dk7z4ql72v/bureau404/v1.Appeal("grass", "FORM-404", "OUTDOORS", "g1rw69jsp4j9…")` | `APPROVED:B404-V1-GRASS-2 notice=9` | `APPROVED:B404-V1-GRASS-…` | pass | 10772653 | 792 bytes | 43 | `DKlrVU3Ty6E2305sg+dIAKCB+VCTluw2KyQfFvG5HBU=` |
| 25 | Bob | call | `g1rw69jsp4j9hj4d459lcw9us7ana4dk7z4ql72v/grassclub/v1.EnterClub()` | `WELCOME` | `WELCOME…` | pass | 9177956 | 622 bytes | 44 | `PEXTtLTYwkaaH7rjtH5ZY/s+c51z7lLFcIJif/hgh3E=` |
| 26 | (query) | qeval | `HasPermit(alice, grass)` | `(true bool)` | `true` | pass | - | - | - | - |
| 27 | (query) | qeval | `HasPermit(bob, grass)` | `(true bool)` | `true` | pass | - | - | - | - |
| 28 | (query) | qeval | `HasPermit(charlie, grass)` | `(false bool)` | `false` | pass | - | - | - | - |
| 29 | (query) | qeval | `HasPermit(alice, opinion)` | `(false bool)` | `false` | pass | - | - | - | - |
| 30 | (query) | qeval | `GetCredentialHolder(B404-V1-GRASS-1)` | `("g1rw69jsp4j9hj4d459lcw9us7ana4dk7z4ql72v" string)` | `g1rw69jsp4j9hj4d459lcw9us7ana4dk7z4ql72v` | pass | - | - | - | - |
| 31 | (query) | qeval | `GetCredentialHolder(B404-V1-GRASS-2)` | `("g1j3qvv0y40dc0ufhz48zweskfnutdpgpacp02cz" string)` | `g1j3qvv0y40dc0ufhz48zweskfnutdpgpacp02cz` | pass | - | - | - | - |
| 32 | (query) | qeval | `GetApplicationStatus(charlie, grass)` | `("NOT_APPLIED" string)` | `NOT_APPLIED` | pass | - | - | - | - |
| 33 | (query) | qeval | `GetApplicationStatus(bob, opinion)` | `("REJECTED" string)` | `REJECTED` | pass | - | - | - | - |
| 34 | (query) | qeval | `club.IsMember(alice)` | `(true bool)` | `true` | pass | - | - | - | - |
| 35 | (query) | qeval | `club.IsMember(bob)` | `(true bool)` | `true` | pass | - | - | - | - |
| 36 | (query) | qeval | `club.IsMember(charlie)` | `(false bool)` | `false` | pass | - | - | - | - |
| 37 | (query) | qrender | `:verify/B404-V1-GRASS-1` | contains | `Holder:     g1rw69jsp4j9hj4d459lcw9us7ana4dk7z4ql72v` | pass | - | - | - | - |
| 38 | (query) | qrender | `:verify/B404-V1-GRASS-999999` | contains | `Status: NOT FOUND` | pass | - | - | - | - |
| 39 | (query) | qrender | `:citizen/g1rw69jsp4j9hj4d459lcw9us7ana4dk7z4ql72v` | contains | `WITNESS_CONSENT_REVOKED` | pass | - | - | - | - |
| 40 | (query) | qrender | `:archive` | contains | `Archive of Notices` | pass | - | - | - | - |
| 41 | (query) | qrender | `:` | contains | `Permission denied. Find the loophole.` | pass | - | - | - | - |

Note: MsgRun steps skipped: this chain's run_submitters param (["g1yg6xh70pqt5azvzu0xqrwq54fu2ykz5dta7m4f"]) does not list all three signers, so they cannot send MsgRun. Bob's opinion application was sent as a call instead. The MsgRun path is covered on local chains.

**Result: all 41 checks passed.**
