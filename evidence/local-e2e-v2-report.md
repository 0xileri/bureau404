# Bureau 404 v2 smoke test

Answers are solved from each signer's Case Reference and `schedules.gno` as deployed (`vm/qfile`), as a player would. The grass Witness Pool held 0 offers at the start.

- Date (UTC): 20261205T160752Z
- Chain ID: `dev`
- RPC: `127.0.0.1:26657`
- Bureau: `gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2`
- Grass Club: `gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/grassclub/v2`
- Alice: `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx`
- Bob: `g1uljcy8lxv63q83pxzep52467mgc943hjmrlums`
- Charlie: `g1ekg57d3letc7vs922m9u7plpyxnar93p6v7xdr`
- Gas wanted / fee per tx: 50000000 / 50000ugnot

| # | Signer | Message | Call | Result | Expected | Check | Gas used | Storage delta | Height | Tx hash |
|---:|---|---|---|---|---|---|---:|---:|---:|---|
| 1 | Alice | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2.Apply("grass")` | `REJECTED:PRIOR_REJECTION_REQUIRED notice=1 case=G-3228-8611 appeals_left=8` | `REJECTED:PRIOR_REJECTION_REQUIRED…` | pass | 10183410 | 13307 bytes | 61 | `a7d+Xt5OhKEpGJ9oG25UhKs7r2as0DvrUPOWfaLfSLU=` |
| 2 | Bob | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2.Apply("grass")` | `REJECTED:PRIOR_REJECTION_REQUIRED notice=2 case=G-2649-5766 appeals_left=8` | `REJECTED:PRIOR_REJECTION_REQUIRED…` | pass | 11166936 | 2770 bytes | 63 | `PSnjIBCRrJ2MumaMfU60ebKxHBeRnxerySLBnr3xP7M=` |
| 3 | (query) | qeval | `GetCaseRef(alice, grass)` | `("G-3228-8611" string)` | `G-3228-8611` | pass | - | - | - | - |
| 4 | (query) | qeval | `GetCaseRef(bob, grass)` | `("G-2649-5766" string)` | `G-2649-5766` | pass | - | - | - | - |
| 5 | Charlie | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/grassclub/v2.EnterClub()` | `DENIED:GRASS_PERMIT_REQUIRED` | `DENIED:GRASS_PERMIT_REQUIRED…` | pass | 7287667 | 0 bytes | 65 | `mO8eaNWgHpY/eclSqpXhoqoxnVZ7q2dQtPOS+ssq8lo=` |
| 6 | Alice | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2.Appeal("grass", "FORM-HAIL-4", "ALFRESCO", "POOL")` | `ERROR:POOL_EMPTY` | `ERROR:POOL_EMPTY…` | pass | 7379401 | 0 bytes | 67 | `HkA3sdqzPdc947zSQQ/5wOxZRy7Zo3dygixk0xQt7po=` |
| 7 | (query) | qeval | `GetAppealsRemaining(alice, grass)` | `(8 int)` | `(8 int)` | pass | - | - | - | - |
| 8 | Bob | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2.OfferPoolWitness("grass", "2")` | `OFFERED permit=grass count=2 active=2 pool=2` | `OFFERED permit=grass count=2 active=2…` | pass | 9602350 | 5927 bytes | 69 | `HJXkdBrWB5pi526MPtPU5yQ6NZUkGk8BWIDOWTxl/8k=` |
| 9 | Charlie | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2.OfferPoolWitness("grass", "1")` | `ERROR:WITNESS_NOT_REJECTED` | `ERROR:WITNESS_NOT_REJECTED…` | pass | 5753057 | 0 bytes | 71 | `lBPstlkOAFdXiIx4VonOzb868BwXFa8H7q5psWarbO4=` |
| 10 | (query) | qeval | `PreviewAppeal(alice, wrong answers, POOL)` | `("READY_TO_FILE appeals_left_after=7" string)` | `READY_TO_FILE` | pass | - | - | - | - |
| 11 | Alice | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2.Appeal("grass", "FORM-WRONG", "ALFRESCO", "POOL")` | `REJECTED:WRONG_FORM notice=3 appeals_left=7` | `REJECTED:WRONG_FORM…` | pass | 13408501 | 182 bytes | 73 | `9KQb4XTtxg7D5waxbtca3IHl6EgUHtmWel3cWCFfHPo=` |
| 12 | Alice | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2.Appeal("grass", "FORM-0", "ALFRESCO", "POOL")` | `REJECTED:SUPERSEDED_FORM notice=4 appeals_left=6` | `REJECTED:SUPERSEDED_FORM…` | pass | 13226125 | 170 bytes | 75 | `j3dPqyCkwHnbFHOWhYQd51ecc+wpzghRfKFpAkKslD8=` |
| 13 | Alice | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2.Appeal("grass", "FORM-SNOW-3", "ON-THE-LAWN", "POOL")` | `REJECTED:BORROWED_PAPERWORK notice=5 appeals_left=5` | `REJECTED:BORROWED_PAPERWORK…` | pass | 13438102 | 173 bytes | 77 | `v4+0p9IY9VAhJeZmGk+3eEir7Me6pAofA+iNbILsLfo=` |
| 14 | (query) | qeval | `PoolSize(grass) after wrong appeals` | `(2 int)` | `(2 int)` | pass | - | - | - | - |
| 15 | Alice | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2.Appeal("grass", "FORM-HAIL-4", "ALFRESCO", "POOL")` | `APPROVED:B404-V2-GRASS-1 notice=6` | `APPROVED:B404-V2-GRASS-…` | pass | 15830731 | 5988 bytes | 79 | `GzRgpXgf9sjI6WFfmVVmTYH7QYf9/BOuGBBcGHeWTHU=` |
| 16 | (query) | qeval | `PoolSize(grass) after the approval` | `(1 int)` | `(1 int)` | pass | - | - | - | - |
| 17 | Alice | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2.Appeal("grass", "FORM-HAIL-4", "ALFRESCO", "POOL")` | `ALREADY_ISSUED:B404-V2-GRASS-1` | `ALREADY_ISSUED:B404-V2-GRASS-1…` | pass | 6379189 | 0 bytes | 81 | `sT+crzuIWxn4TIWNlsswBd4od0DiI6gn5Q1DRo1HzEc=` |
| 18 | Alice | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2.ReopenFile("grass")` | `ALREADY_ISSUED:B404-V2-GRASS-1` | `ALREADY_ISSUED:B404-V2-GRASS-1…` | pass | 6011274 | 0 bytes | 83 | `+u01Vie4m8otf3RM4e9Nb/GksllAHLssQ1MwP83Vi5Y=` |
| 19 | Alice | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/grassclub/v2.EnterClub()` | `WELCOME` | `WELCOME…` | pass | 9984155 | 11143 bytes | 85 | `A9FaXC9JPmb6ZprrCR0e+IxEkf9DOJC/guV80PnTv9U=` |
| 20 | Bob | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/grassclub/v2.EnterClub()` | `DENIED:GRASS_PERMIT_REQUIRED` | `DENIED:GRASS_PERMIT_REQUIRED…` | pass | 7617425 | 0 bytes | 87 | `yINx9IYcdufbX35Z81LgcbMWmXojec/nHUftG3o1gVM=` |
| 21 | Alice | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2.OfferPoolWitness("grass", "1")` | `OFFERED permit=grass count=1 active=1 pool=2` | `OFFERED permit=grass count=1 active=1…` | pass | 9747113 | 828 bytes | 89 | `y1EDMQT7+TaKvoBRx2SdZfLDSe8N5mgN9xQlq9PUjsA=` |
| 22 | Bob | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2.Appeal("grass", "FORM-SNOW-3", "ON-THE-LAWN", "POOL")` | `APPROVED:B404-V2-GRASS-2 notice=7` | `APPROVED:B404-V2-GRASS-…` | pass | 16956600 | 381 bytes | 91 | `FNXj1jdy9A+KM+JrlYVySSyEnKCQ1EUEVHiuka9nHls=` |
| 23 | Bob | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/grassclub/v2.EnterClub()` | `WELCOME` | `WELCOME…` | pass | 10868689 | 617 bytes | 93 | `46DV4b/RU8HFp67374q9VZeKLsNoHFZjaNLvSn53EiM=` |
| 24 | Bob | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2.RevokePoolWitness("grass")` | `REVOKED count=1` | `REVOKED count=…` | pass | 9466410 | -5444 bytes | 95 | `sAiCfEeOQwlMG4apSlM96/8XHRRdCaB6942UlzWNwJY=` |
| 25 | Charlie | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2.Apply("opinion")` | `REJECTED:PRIOR_REJECTION_REQUIRED notice=8 case=O-7446-9135 appeals_left=8` | `REJECTED:PRIOR_REJECTION_REQUIRED…` | pass | 11222492 | 2714 bytes | 97 | `qxyEChDr+RtEkEeBWpAHYWCmxyUhYIB+EaUu9NyCDwM=` |
| 26 | Alice | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2.Apply("opinion")` | `REJECTED:PRIOR_REJECTION_REQUIRED notice=9 case=O-7738-4377 appeals_left=8` | `REJECTED:PRIOR_REJECTION_REQUIRED…` | pass | 11003620 | 2714 bytes | 99 | `7uQnM/WNxzSOMNupd/e8S5dL+ehO1OuvTD9gW4M7mvA=` |
| 27 | Alice | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2.AuthorizeWitness("opinion", "g1ekg57d3let…")` | `AUTHORIZED permit=opinion applicant=g1ekg57d3letc7vs922m9u7plpyxnar93p6v7xdr slots_left=19` | `AUTHORIZED permit=opinion…` | pass | 9294344 | 877 bytes | 101 | `dBzpR4AV8KepKcY5KqPgM9grJeqaxNOmPlRasQXX64c=` |
| 28 | Charlie | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2.Appeal("opinion", "FORM-ACTUALL…", "LUKEWARM", "g1g4kg8ckvp6…")` | `REJECTED:UNCORRECTED_TEXT notice=10 appeals_left=7` | `REJECTED:UNCORRECTED_TEXT…` | pass | 12791700 | 212 bytes | 103 | `kntT0y2BvTvHZKnxki4pHBND5G+WboaR+ym43Rc351g=` |
| 29 | Charlie | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2.Appeal("opinion", "FORM-ACTUALL…", "HELD-STRONGL…", "g1g4kg8ckvp6…")` | `APPROVED:B404-V2-OPINION-1 notice=11` | `APPROVED:B404-V2-OPINION-…` | pass | 16164945 | 849 bytes | 105 | `xmvMdV7n37SZJ7BFFK0xfxvKN9IAkfBtbda24aFud70=` |
| 30 | Charlie | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2.ReopenFile("grass")` | `ERROR:NOT_APPLIED` | `ERROR:NOT_APPLIED…` | pass | 5687726 | 0 bytes | 107 | `rQBHxoPBQP1aFopIZSqwWr92FTm/PTEqnftQdBfta4M=` |
| 31 | Bob | run | `run: bureau.Apply(forms)` | `REJECTED:PRIOR_REJECTION_REQUIRED notice=12 case=F-2657-9497 appeals_left=8` | `REJECTED:PRIOR_REJECTION_REQUIRED…` | pass | 16179994 | 2712 bytes | 109 | `8mKyS9ui/2fPmU02COYj2k5o8+CIj09frO0H9H3WLl8=` |
| 32 | Charlie | run | `run: club.EnterClub()` | `DENIED:GRASS_PERMIT_REQUIRED` | `DENIED:GRASS_PERMIT_REQUIRED…` | pass | 11772363 | 0 bytes | 111 | `xhSp/+4RraKehgPBG1/P4Fhuhewx2PoKsiI+DrIv/u4=` |
| 33 | Alice | run | `run: club.EnterClub()` | `WELCOME` | `WELCOME…` | pass | 12202403 | 0 bytes | 113 | `isSn4eTjjnKX++AJnLasTVD8Qp+4uCBeevUHI2HZXOY=` |
| 34 | Charlie | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/e2eproxy.ProxyApplyV2("grass")` | `ERROR:USER_SIGNATURE_REQUIRED` | `ERROR:USER_SIGNATURE_REQUIRED…` | pass | 3338130 | 0 bytes | 115 | `WQa5zFdeP4ptnXwzFR3EoILEhdvorMkn/eFGvG9Tq9Y=` |
| 35 | Bob | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/e2eproxy.ProxyOfferPoolWitnessV2("grass", "1")` | `ERROR:USER_SIGNATURE_REQUIRED` | `ERROR:USER_SIGNATURE_REQUIRED…` | pass | 3410487 | 0 bytes | 117 | `GRM9k9OsoNqMSTiYlzScuKATpVHNHwVhXwyKE36i7CM=` |
| 36 | Bob | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/e2eproxy.ProxyRevokePoolWitnessV2("grass")` | `ERROR:USER_SIGNATURE_REQUIRED` | `ERROR:USER_SIGNATURE_REQUIRED…` | pass | 3408784 | 0 bytes | 119 | `dwUY0VNi9mGi/jucwlHYAxmW0VyBcvwxcDBhxpTwL90=` |
| 37 | Bob | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/e2eproxy.ProxyReopenFileV2("opinion")` | `ERROR:USER_SIGNATURE_REQUIRED` | `ERROR:USER_SIGNATURE_REQUIRED…` | pass | 3338464 | 0 bytes | 121 | `IXxeZDTHeLKijYPpRon1uKCAt6+iA7lGdKOWifjYiqY=` |
| 38 | Charlie | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/e2eproxy.ProxyAppealPoolV2("grass", "FORM-HAIL-4", "ALFRESCO")` | `ERROR:USER_SIGNATURE_REQUIRED` | `ERROR:USER_SIGNATURE_REQUIRED…` | pass | 3343176 | 0 bytes | 123 | `dDMKUFShBwYI57qizar12Q3gwJgFmmuGIVuO645cbGY=` |
| 39 | Alice | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/e2eproxy.ProxyEnterClubV2()` | `DENIED:USER_SIGNATURE_REQUIRED` | `DENIED:USER_SIGNATURE_REQUIRED…` | pass | 1605437 | 0 bytes | 125 | `mlkJ3LRRZGUv0oiO1/H/R6uimJ4LNKwmm950YcV0Vtc=` |
| 40 | (query) | qeval | `HasPermit(alice, grass)` | `(true bool)` | `true` | pass | - | - | - | - |
| 41 | (query) | qeval | `HasPermit(bob, grass)` | `(true bool)` | `true` | pass | - | - | - | - |
| 42 | (query) | qeval | `HasPermit(charlie, grass)` | `(false bool)` | `false` | pass | - | - | - | - |
| 43 | (query) | qeval | `HasPermit(charlie, opinion)` | `(true bool)` | `true` | pass | - | - | - | - |
| 44 | (query) | qeval | `HasPermit(alice, opinion)` | `(false bool)` | `false` | pass | - | - | - | - |
| 45 | (query) | qeval | `GetCredentialHolder(B404-V2-GRASS-1)` | `("g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx" string)` | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx` | pass | - | - | - | - |
| 46 | (query) | qeval | `GetCredentialHolder(B404-V2-GRASS-2)` | `("g1uljcy8lxv63q83pxzep52467mgc943hjmrlums" string)` | `g1uljcy8lxv63q83pxzep52467mgc943hjmrlums` | pass | - | - | - | - |
| 47 | (query) | qeval | `GetCredentialHolder(B404-V2-OPINION-1)` | `("g1ekg57d3letc7vs922m9u7plpyxnar93p6v7xdr" string)` | `g1ekg57d3letc7vs922m9u7plpyxnar93p6v7xdr` | pass | - | - | - | - |
| 48 | (query) | qeval | `GetApplicationStatus(charlie, grass)` | `("NOT_APPLIED" string)` | `NOT_APPLIED` | pass | - | - | - | - |
| 49 | (query) | qeval | `GetApplicationStatus(alice, opinion)` | `("REJECTED" string)` | `REJECTED` | pass | - | - | - | - |
| 50 | (query) | qeval | `club.IsMember(alice)` | `(true bool)` | `true` | pass | - | - | - | - |
| 51 | (query) | qeval | `club.IsMember(bob)` | `(true bool)` | `true` | pass | - | - | - | - |
| 52 | (query) | qeval | `club.IsMember(charlie)` | `(false bool)` | `false` | pass | - | - | - | - |
| 53 | (query) | qrender | `v2:verify/B404-V2-GRASS-1` | contains | `Holder:     g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx` | pass | - | - | - | - |
| 54 | (query) | qrender | `v2:verify/B404-V2-GRASS-1` | contains | `(a stranger from the Witness Pool)` | pass | - | - | - | - |
| 55 | (query) | qrender | `v2:verify/B404-V2-GRASS-2` | contains | `Clean:      yes` | pass | - | - | - | - |
| 56 | (query) | qrender | `v2:verify/B404-V2-OPINION-1` | contains | `Witness:    g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx` | pass | - | - | - | - |
| 57 | (query) | qrender | `v2:verify/B404-V2-GRASS-999999` | contains | `Status: NOT FOUND` | pass | - | - | - | - |
| 58 | (query) | qrender | `v2:share/B404-V2-GRASS-1` | contains | `https://x.com/intent/post?text=` | pass | - | - | - | - |
| 59 | (query) | qrender | `v2:notice/1` | contains | `Your Case Reference is `G-3228-8611`` | pass | - | - | - | - |
| 60 | (query) | qrender | `v2:citizen/g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx` | contains | ``G-3228-8611`` | pass | - | - | - | - |
| 61 | (query) | qrender | `v2:laws/grass` | contains | `**Schedule B** (Forms, Winter Filing Season)` | pass | - | - | - | - |
| 62 | (query) | qrender | `v2:laws` | absent | `FORM-ACTUALLY` | pass | - | - | - | - |
| 63 | (query) | qrender | `v2:laws` | absent | `HELD-STRONGLY` | pass | - | - | - | - |
| 64 | (query) | qrender | `v2:laws/opinion` | absent | `FORM-ACTUALLY` | pass | - | - | - | - |
| 65 | (query) | qrender | `v2:laws/opinion` | absent | `HELD-STRONGLY` | pass | - | - | - | - |
| 66 | (query) | qrender | `v2:gazette` | absent | `FORM-ACTUALLY` | pass | - | - | - | - |
| 67 | (query) | qrender | `v2:gazette` | absent | `HELD-STRONGLY` | pass | - | - | - | - |
| 68 | (query) | qrender | `v2:gazette` | contains | `definitions.gno` | pass | - | - | - | - |
| 69 | (query) | qrender | `v2:pool` | contains | `# The Witness Pool` | pass | - | - | - | - |
| 70 | (query) | qrender | `v2:records` | contains | `B404-V2-GRASS-1` | pass | - | - | - | - |
| 71 | (query) | qrender | `v2:start` | contains | `# Start here` | pass | - | - | - | - |
| 72 | (query) | qrender | `v2:` | contains | `Permission denied. Find the loophole.` | pass | - | - | - | - |
| 73 | (query) | qrender | `v2:` | contains | `\| Licensed Citizen \|` | pass | - | - | - | - |

Note: Alice: case G-3228-8611 -> `FORM-HAIL-4` / `ALFRESCO`. Bob: case G-2649-5766 -> `FORM-SNOW-3` / `ON-THE-LAWN`.

Note: Charlie: opinion case O-7446-9135 -> `FORM-ACTUALLY` / `HELD-STRONGLY` (D-2 as printed would give `LUKEWARM`).

**Result: all 73 checks passed.**

## gnoweb pages (http://127.0.0.1:8888)

| URL | HTTP | Contains | Check |
|---|---:|---|---|
| `/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2` | 200 | `Permission denied. Find the loophole.` | pass |
| `/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2:start` | 200 | `Start here` | pass |
| `/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2:departments` | 200 | `Department of Deferred Matters` | pass |
| `/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2:permit/grass` | 200 | `Permit to Touch Grass` | pass |
| `/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2:laws` | 200 | `The Lawbook` | pass |
| `/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2:laws/grass` | 200 | `Winter Filing Season` | pass |
| `/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2:gazette` | 200 | `The Official Gazette` | pass |
| `/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2:pool` | 200 | `The Witness Pool` | pass |
| `/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2:records` | 200 | `Hall of Records` | pass |
| `/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2:archive` | 200 | `Archive of Notices` | pass |
| `/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2:verify/B404-V2-GRASS-1` | 200 | `CERTIFICATE OF ADMINISTRATIVE SURVIVAL` | pass |
| `/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2:share/B404-V2-GRASS-1` | 200 | `x.com/intent/post` | pass |
| `/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2$source&file=definitions.gno` | 200 | `formOfChoiceDigit` | pass |
| `/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2$source&file=errata.gno` | 200 | `erratumO1Digit` | pass |
| `/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2$source&file=schedules.gno` | 200 | `FORM-SOLSTICE-10` | pass |
| `/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2$help&func=Apply&permitID=grass` | 200 | `Apply` | pass |
| `/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2$help&func=Appeal&permitID=grass&witness=POOL` | 200 | `Appeal` | pass |
| `/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2$help&func=OfferPoolWitness&permitID=grass&count=5` | 200 | `OfferPoolWitness` | pass |
| `/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2$help&func=ReopenFile&permitID=grass` | 200 | `ReopenFile` | pass |
| `/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/grassclub/v2` | 200 | `Bureau title` | pass |
| `/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/grassclub/v2$help&func=EnterClub` | 200 | `EnterClub` | pass |
| `/p/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/permitcheck` | 200 | `permitcheck.gno` | pass |
