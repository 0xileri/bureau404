# Bureau 404 smoke test

- Date (UTC): 20261126T120752Z
- Chain ID: `dev`
- RPC: `127.0.0.1:26657`
- Bureau: `gno.land/r/bureau404dev/bureau404/v1`
- Grass Club: `gno.land/r/bureau404dev/grassclub/v1`
- Alice: `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx`
- Bob: `g1uljcy8lxv63q83pxzep52467mgc943hjmrlums`
- Charlie: `g1ekg57d3letc7vs922m9u7plpyxnar93p6v7xdr`
- Gas wanted / fee per tx: 20000000 / 20000ugnot

| # | Signer | Message | Call | Result | Expected | Check | Gas used | Storage delta | Height | Tx hash |
|---:|---|---|---|---|---|---|---:|---:|---:|---|
| 1 | Alice | call | `bureau404dev/bureau404/v1.Apply("grass")` | `REJECTED:PRIOR_REJECTION_REQUIRED notice=1 appeals_left=8` | `REJECTED:PRIOR_REJECTION_REQUIRED…` | pass | 7709243 | 12894 bytes | 3 | `gHlyjASy7kkgKyQozQbKJyjquPeSMtUXi/reZXboDhE=` |
| 2 | Alice | call | `bureau404dev/bureau404/v1.Apply("grass")` | `ALREADY_APPLIED:REJECTED notice=1 appeals_left=8` | `ALREADY_APPLIED:REJECTED…` | pass | 4751456 | 0 bytes | 5 | `ImNwT3YAqkD8qJq+u++7IskUfvKfTYqHuwwc+0mPsxk=` |
| 3 | Bob | call | `bureau404dev/bureau404/v1.Apply("grass")` | `REJECTED:PRIOR_REJECTION_REQUIRED notice=2 appeals_left=8` | `REJECTED:PRIOR_REJECTION_REQUIRED…` | pass | 8636055 | 2411 bytes | 7 | `z9ACyJvP/S9cF/dEzj/uup7/dSIGADAEZh4b4ok7YvQ=` |
| 4 | Charlie | call | `bureau404dev/grassclub/v1.EnterClub()` | `DENIED:GRASS_PERMIT_REQUIRED` | `DENIED:GRASS_PERMIT_REQUIRED…` | pass | 5113546 | 0 bytes | 9 | `abdtyt3uQ4IWS/GaW8D/ut9Rl0Gp4AM6OQgTAIzcK0A=` |
| 5 | Alice | call | `bureau404dev/grassclub/v1.EnterClub()` | `DENIED:GRASS_PERMIT_REQUIRED` | `DENIED:GRASS_PERMIT_REQUIRED…` | pass | 5429272 | 0 bytes | 11 | `oLWRQEKv/EfGIYt+icK/F24CZgrOzUobx0hBUWX1sUg=` |
| 6 | Alice | call | `bureau404dev/bureau404/v1.Appeal("grass", "FORM-1", "OUTDOORS", "")` | `REJECTED:WRONG_FORM notice=3 appeals_left=7` | `REJECTED:WRONG_FORM…` | pass | 8656204 | 174 bytes | 13 | `s441avlgjmsgs2ZUgaFMWaxmn+mVrDT6O7/b8bSUuOs=` |
| 7 | Alice | call | `bureau404dev/bureau404/v1.Appeal("grass", "FORM-404", "INDOORS", "")` | `REJECTED:WRONG_DECLARATION notice=4 appeals_left=6` | `REJECTED:WRONG_DECLARATION…` | pass | 8669616 | 166 bytes | 15 | `2U09RsoSA2LEUU4Jz8wwQvwyPG8EI1nuBqFO6ZncNzU=` |
| 8 | Alice | call | `bureau404dev/bureau404/v1.Appeal("grass", "FORM-404", "OUTDOORS", "g1uljcy8lxv6…")` | `REJECTED:NO_WITNESS_CONSENT notice=5 appeals_left=5` | `REJECTED:NO_WITNESS_CONSENT…` | pass | 9368090 | 209 bytes | 17 | `4AcJvJOmDX2PTZe23FvG3Mu/8PChUFcUY+z9NYFFbPE=` |
| 9 | Charlie | call | `bureau404dev/bureau404/v1.AuthorizeWitness("grass", "g1g4kg8ckvp6…")` | `ERROR:WITNESS_NOT_REJECTED` | `ERROR:WITNESS_NOT_REJECTED…` | pass | 4571755 | 0 bytes | 19 | `hl1A9t04t1O1PxY9wmJ5EH0oQgxqtKG0dxa9V1B24/0=` |
| 10 | Bob | call | `bureau404dev/bureau404/v1.AuthorizeWitness("grass", "g1g4kg8ckvp6…")` | `AUTHORIZED permit=grass applicant=g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx slots_left=19` | `AUTHORIZED…` | pass | 7247566 | 867 bytes | 21 | `FzmVy9RbwJPRXpp47xiUGmnfH6qyH22foVAlNhqj6H0=` |
| 11 | Bob | call | `bureau404dev/bureau404/v1.RevokeWitness("grass", "g1g4kg8ckvp6…")` | `REVOKED permit=grass applicant=g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx` | `REVOKED…` | pass | 6633190 | 7 bytes | 23 | `1O3X3jGj23Wr/nEByoR6E4sVzq1H038Jb83rcvgo2E8=` |
| 12 | Alice | call | `bureau404dev/bureau404/v1.Appeal("grass", "FORM-404", "OUTDOORS", "g1uljcy8lxv6…")` | `REJECTED:WITNESS_CONSENT_REVOKED notice=6 appeals_left=4` | `REJECTED:WITNESS_CONSENT_REVOKED…` | pass | 9473318 | 228 bytes | 25 | `TOupTuZmUb3SYgjPD7LAzdA5PpaRWJN0rH/P4lyEaNY=` |
| 13 | Bob | call | `bureau404dev/bureau404/v1.AuthorizeWitness("grass", "g1g4kg8ckvp6…")` | `AUTHORIZED:REACTIVATED permit=grass applicant=g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx` | `AUTHORIZED:REACTIVATED…` | pass | 6551548 | 0 bytes | 27 | `U1eSUKnrNvwestEHVM0CyKUuHAwCYLe73X7VljAL+qc=` |
| 14 | (query) | qeval | `PreviewAppeal(alice)` | `("WOULD_APPROVE:B404-V1-GRASS-1" string)` | `WOULD_APPROVE:B404-V1-GRASS-` | pass | - | - | - | - |
| 15 | Alice | call | `bureau404dev/bureau404/v1.Appeal("grass", "FORM-404", "OUTDOORS", "g1uljcy8lxv6…")` | `APPROVED:B404-V1-GRASS-1 notice=7` | `APPROVED:B404-V1-GRASS-…` | pass | 10367461 | 5290 bytes | 29 | `wiSzE0nJMCzjcFI+XWvKR++NgnJ76M5M6VMZ0iF9FYU=` |
| 16 | Alice | call | `bureau404dev/bureau404/v1.Appeal("grass", "FORM-404", "OUTDOORS", "g1uljcy8lxv6…")` | `ALREADY_ISSUED:B404-V1-GRASS-1` | `ALREADY_ISSUED:B404-V1-GRASS-1…` | pass | 5084845 | 0 bytes | 31 | `WHxVx80p44FlGT9uJlAH+9XD7cyk71mGCcTH5DCXT2w=` |
| 17 | Bob | call | `bureau404dev/bureau404/v1.RevokeWitness("grass", "g1g4kg8ckvp6…")` | `ERROR:CONSENT_ALREADY_USED` | `ERROR:CONSENT_ALREADY_USED…` | pass | 5183235 | 0 bytes | 33 | `PmCGOY9jQ6p3ScD6WBniEefZK3k4qI2OtggyUCbT9sc=` |
| 18 | Alice | call | `bureau404dev/grassclub/v1.EnterClub()` | `WELCOME` | `WELCOME…` | pass | 8147408 | 11086 bytes | 35 | `4ACDAjs1TbU620qxiYX2G9C0xspkrnN+RK93tb6D4no=` |
| 19 | Alice | call | `bureau404dev/grassclub/v1.EnterClub()` | `WELCOME` | `WELCOME…` | pass | 5882751 | 0 bytes | 37 | `ca0N7Ww02GOVS/zoQGxNuOYQRrdWzaeGOZNxfmzPT6Q=` |
| 20 | Charlie | call | `bureau404dev/grassclub/v1.EnterClub()` | `DENIED:GRASS_PERMIT_REQUIRED` | `DENIED:GRASS_PERMIT_REQUIRED…` | pass | 5114780 | 0 bytes | 39 | `73fLumhnxY3PE1CJ+nEPP0Fqy9USiKM0BLUPMr7sD6I=` |
| 21 | Bob | call | `bureau404dev/grassclub/v1.EnterClub()` | `DENIED:GRASS_PERMIT_REQUIRED` | `DENIED:GRASS_PERMIT_REQUIRED…` | pass | 5437585 | 0 bytes | 41 | `iwoRtaKD5mYqKwLBtRQArkZYD3FSJdSf7UXHtRcu35o=` |
| 22 | Bob | run | `run: bureau.Apply(opinion)` | `REJECTED:PRIOR_REJECTION_REQUIRED notice=8 appeals_left=8` | `REJECTED:PRIOR_REJECTION_REQUIRED…` | pass | 11111852 | 2370 bytes | 43 | `aQ/VujHszbwg4yRnd0aNPvtoaV/bAGE7DzVH6m7XrbE=` |
| 23 | Charlie | run | `run: club.EnterClub()` | `DENIED:GRASS_PERMIT_REQUIRED` | `DENIED:GRASS_PERMIT_REQUIRED…` | pass | 7875526 | 0 bytes | 45 | `MraVnGqYguVsF+7uyx+OxBRFC2ILC8dbf8y2u4z55rM=` |
| 24 | Alice | run | `run: club.EnterClub()` | `WELCOME` | `WELCOME…` | pass | 8646053 | 0 bytes | 47 | `afoKxRFicQhv0uVupGFNK/GYYo/K2Y2vN/I8oPv5Qs0=` |
| 25 | Charlie | call | `bureau404dev/e2eproxy.ProxyApply("grass")` | `ERROR:USER_SIGNATURE_REQUIRED` | `ERROR:USER_SIGNATURE_REQUIRED…` | pass | 2217741 | 0 bytes | 49 | `QV2pNnuVQQ+EpbCM26EcD5j2V8GBclYFbRlEb0+qApk=` |
| 26 | Charlie | call | `bureau404dev/e2eproxy.ProxyAuthorize("grass", "g1g4kg8ckvp6…")` | `ERROR:USER_SIGNATURE_REQUIRED` | `ERROR:USER_SIGNATURE_REQUIRED…` | pass | 2220424 | 0 bytes | 51 | `mP+ZFvOMx15DiNkoT21el9/lXYu/rvPxuw8xb/XSJDM=` |
| 27 | Alice | call | `bureau404dev/e2eproxy.ProxyEnterClub()` | `DENIED:USER_SIGNATURE_REQUIRED` | `DENIED:USER_SIGNATURE_REQUIRED…` | pass | 1536651 | 0 bytes | 53 | `sZL6wfKC9fPvuSwM7PEdvq1vk0EwqzXx6huroaOsS9k=` |
| 28 | Alice | call | `bureau404dev/bureau404/v1.AuthorizeWitness("grass", "g1uljcy8lxv6…")` | `AUTHORIZED permit=grass applicant=g1uljcy8lxv63q83pxzep52467mgc943hjmrlums slots_left=19` | `AUTHORIZED…` | pass | 7272910 | 842 bytes | 55 | `sOCoF6FPlelieeUv5UhxdBDiMZG6zEkeHOzcABbN0ew=` |
| 29 | Bob | call | `bureau404dev/bureau404/v1.Appeal("grass", "FORM-404", "OUTDOORS", "g1g4kg8ckvp6…")` | `APPROVED:B404-V1-GRASS-2 notice=9` | `APPROVED:B404-V1-GRASS-…` | pass | 10692202 | 792 bytes | 57 | `Jfvq+GwmpG1qCIsstNIr6+dEbFY11pY+L4TCAieT2bI=` |
| 30 | Bob | call | `bureau404dev/grassclub/v1.EnterClub()` | `WELCOME` | `WELCOME…` | pass | 9035018 | 617 bytes | 59 | `H13SRVkI9KLaqlzBo09NyOVnYmUfE9N+w5TqZJ8e7cQ=` |
| 31 | (query) | qeval | `HasPermit(alice, grass)` | `(true bool)` | `true` | pass | - | - | - | - |
| 32 | (query) | qeval | `HasPermit(bob, grass)` | `(true bool)` | `true` | pass | - | - | - | - |
| 33 | (query) | qeval | `HasPermit(charlie, grass)` | `(false bool)` | `false` | pass | - | - | - | - |
| 34 | (query) | qeval | `HasPermit(alice, opinion)` | `(false bool)` | `false` | pass | - | - | - | - |
| 35 | (query) | qeval | `GetCredentialHolder(B404-V1-GRASS-1)` | `("g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx" string)` | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx` | pass | - | - | - | - |
| 36 | (query) | qeval | `GetCredentialHolder(B404-V1-GRASS-2)` | `("g1uljcy8lxv63q83pxzep52467mgc943hjmrlums" string)` | `g1uljcy8lxv63q83pxzep52467mgc943hjmrlums` | pass | - | - | - | - |
| 37 | (query) | qeval | `GetApplicationStatus(charlie, grass)` | `("NOT_APPLIED" string)` | `NOT_APPLIED` | pass | - | - | - | - |
| 38 | (query) | qeval | `GetApplicationStatus(bob, opinion)` | `("REJECTED" string)` | `REJECTED` | pass | - | - | - | - |
| 39 | (query) | qeval | `club.IsMember(alice)` | `(true bool)` | `true` | pass | - | - | - | - |
| 40 | (query) | qeval | `club.IsMember(bob)` | `(true bool)` | `true` | pass | - | - | - | - |
| 41 | (query) | qeval | `club.IsMember(charlie)` | `(false bool)` | `false` | pass | - | - | - | - |
| 42 | (query) | qrender | `:verify/B404-V1-GRASS-1` | contains | `Holder:     g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx` | pass | - | - | - | - |
| 43 | (query) | qrender | `:verify/B404-V1-GRASS-999999` | contains | `Status: NOT FOUND` | pass | - | - | - | - |
| 44 | (query) | qrender | `:citizen/g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx` | contains | `WITNESS_CONSENT_REVOKED` | pass | - | - | - | - |
| 45 | (query) | qrender | `:archive` | contains | `Archive of Notices` | pass | - | - | - | - |
| 46 | (query) | qrender | `:` | contains | `Permission denied. Find the loophole.` | pass | - | - | - | - |

**Result: all 46 checks passed.**

## gnoweb pages (http://127.0.0.1:8888)

| URL | HTTP | Contains | Check |
|---|---:|---|---|
| `/r/bureau404dev/bureau404/v1` | 200 | `BUREAU 404` | pass |
| `/r/bureau404dev/bureau404/v1:permit/grass` | 200 | `Permit to Touch Grass` | pass |
| `/r/bureau404dev/bureau404/v1:laws` | 200 | `The Lawbook` | pass |
| `/r/bureau404dev/bureau404/v1:archive` | 200 | `Archive of Notices` | pass |
| `/r/bureau404dev/bureau404/v1:verify/B404-V1-GRASS-1` | 200 | `CERTIFICATE OF ADMINISTRATIVE SURVIVAL` | pass |
| `/r/bureau404dev/bureau404/v1$source&file=rules.gno` | 200 | `FORM-404` | pass |
| `/r/bureau404dev/bureau404/v1$help&func=Apply&permitID=grass` | 200 | `Apply` | pass |
| `/r/bureau404dev/bureau404/v1$help&func=Appeal&permitID=grass` | 200 | `Appeal` | pass |
| `/r/bureau404dev/grassclub/v1` | 200 | `The Grass Club` | pass |
