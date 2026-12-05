# Bureau 404 v2 smoke test

Answers were worked out from `rules.gno` as deployed (`vm/qfile`): Alice grass docket 8528 -> `FORM-404` / `SUPERVISED`; Bob grass docket 3220 -> `FORM-DEW-12` / `SUPERVISED`; Charlie late docket 9281 -> `FORM-SOON` / `FASHIONABLY` (law L-03 alone would give `TOMORROW`).

- Date (UTC): 20261205T061115Z
- Chain ID: `dev`
- RPC: `127.0.0.1:26657`
- Bureau: `gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2`
- Grass Club: `gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/grassclub/v2`
- Alice: `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx`
- Bob: `g1uljcy8lxv63q83pxzep52467mgc943hjmrlums`
- Charlie: `g1ekg57d3letc7vs922m9u7plpyxnar93p6v7xdr`
- Gas wanted / fee per tx: 20000000 / 20000ugnot

| # | Signer | Message | Call | Result | Expected | Check | Gas used | Storage delta | Height | Tx hash |
|---:|---|---|---|---|---|---|---:|---:|---:|---|
| 1 | Alice | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2.Apply("grass")` | `REJECTED:PRIOR_REJECTION_REQUIRED notice=1 appeals_left=8` | `REJECTED:PRIOR_REJECTION_REQUIRED…` | pass | 8039614 | 13016 bytes | 61 | `KwBAskvekV13uDGYqU+cTrOnT/86vPvTVzmx8M3dCpw=` |
| 2 | Bob | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2.Apply("grass")` | `REJECTED:PRIOR_REJECTION_REQUIRED notice=2 appeals_left=8` | `REJECTED:PRIOR_REJECTION_REQUIRED…` | pass | 8985796 | 2486 bytes | 63 | `i2hyqAZ1PeaojpRETTndsnCt51PFTaX75R0yvjMbN5M=` |
| 3 | (query) | qeval | `GetDocket(alice, grass)` | `(8528 int)` | `(8528 int)` | pass | - | - | - | - |
| 4 | (query) | qeval | `GetDocket(bob, grass)` | `(3220 int)` | `(3220 int)` | pass | - | - | - | - |
| 5 | (query) | qeval | `GetDocket(charlie, late)` | `(9281 int)` | `(9281 int)` | pass | - | - | - | - |
| 6 | Charlie | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/grassclub/v2.EnterClub()` | `DENIED:GRASS_PERMIT_REQUIRED` | `DENIED:GRASS_PERMIT_REQUIRED…` | pass | 6183845 | 0 bytes | 65 | `1xSpBeW+ys8YBb5M23GMuKtppI7uxbeKrer7Z879lI4=` |
| 7 | Alice | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2.Appeal("grass", "FORM-404-B", "SUPERVISED", "POOL")` | `REJECTED:WRONG_FORM notice=3 appeals_left=7` | `REJECTED:WRONG_FORM…` | pass | 9630387 | 177 bytes | 67 | `TiyqDulLekUARhjec7MzhO9K6NTgSjFHIL5x84HFYMA=` |
| 8 | Alice | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2.Appeal("grass", "FORM-404", "AFTER-RAIN", "POOL")` | `REJECTED:WRONG_DECLARATION notice=4 appeals_left=6` | `REJECTED:WRONG_DECLARATION…` | pass | 9625803 | 166 bytes | 69 | `0P4O+Ay0c21w1i8z+AjIk24t2bGnE3CUiLva5Zd29W4=` |
| 9 | Alice | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2.Appeal("grass", "FORM-404", "SUPERVISED", "POOL")` | `REJECTED:WITNESS_POOL_EMPTY notice=5 appeals_left=5` | `REJECTED:WITNESS_POOL_EMPTY…` | pass | 9633912 | 167 bytes | 71 | `psLNWw5OewCSwVBfjh3xQ3alKYUy1Nsr2cMXtsg2LKo=` |
| 10 | Charlie | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2.OfferPublicWitness("grass")` | `ERROR:WITNESS_NOT_REJECTED` | `ERROR:WITNESS_NOT_REJECTED…` | pass | 4431997 | 0 bytes | 73 | `Xwv6BC87XiGjFiX5fE6zfHJQe/N1Yh8NLjPKdyUk1Ls=` |
| 11 | Bob | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2.OfferPublicWitness("grass")` | `OFFERED permit=grass pool=1` | `OFFERED permit=grass pool=1…` | pass | 6751516 | 438 bytes | 75 | `tzpErUYB4QBdkcYERYSalZJPGjrylTGU+SpYYvcYGno=` |
| 12 | Bob | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2.OfferPublicWitness("grass")` | `OFFERED:ALREADY_OPEN permit=grass pool=1` | `OFFERED:ALREADY_OPEN permit=grass pool=1…` | pass | 5390367 | 0 bytes | 77 | `rTYND36Fm9dNeSjd51uP17TZZSIPHSR9AwzQdeFyvSU=` |
| 13 | Bob | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2.RevokePublicWitness("grass")` | `WITHDRAWN permit=grass pool=0` | `WITHDRAWN permit=grass pool=0…` | pass | 4669152 | -116 bytes | 79 | `rpzRJGf7BxJek1XrLWfpTx6AzwQwdob1vW4LVvYb0ew=` |
| 14 | Bob | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2.OfferPublicWitness("grass")` | `OFFERED permit=grass pool=1` | `OFFERED permit=grass pool=1…` | pass | 6840972 | 116 bytes | 81 | `a2yFOsda5WHwx6Sm7qr3r87eeapwP7E0mYccRd8mPSU=` |
| 15 | (query) | qeval | `HasOpenOffer(bob, grass)` | `(true bool)` | `true` | pass | - | - | - | - |
| 16 | (query) | qeval | `PreviewAppeal(alice, POOL)` | `("WOULD_APPROVE:B404-V2-GRASS-1 witness=g1uljcy8lxv63q83pxzep52467mgc943hjmrlums" string)` | `WOULD_APPROVE:B404-V2-GRASS-` | pass | - | - | - | - |
| 17 | Alice | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2.Appeal("grass", "FORM-404", "SUPERVISED", "POOL")` | `APPROVED:B404-V2-GRASS-1 notice=6 witness=g1uljcy8lxv63q83pxzep52467mgc943hjmrlums` | `APPROVED:B404-V2-GRASS-…` | pass | 11430072 | 6035 bytes | 83 | `mVESL+R3nlGGuzRhg5ktaR8jWSgIwhBRTrey7h3hNqg=` |
| 18 | Alice | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2.Appeal("grass", "FORM-404", "SUPERVISED", "POOL")` | `ALREADY_ISSUED:B404-V2-GRASS-1` | `ALREADY_ISSUED:B404-V2-GRASS-1…` | pass | 5029627 | 0 bytes | 85 | `1psL8XMhZofAYe13n4ObPevB1vmDDIoTSHus8+V9P1Q=` |
| 19 | Bob | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2.RevokePublicWitness("grass")` | `ERROR:NO_OPEN_OFFER` | `ERROR:NO_OPEN_OFFER…` | pass | 2933886 | 0 bytes | 87 | `ovvA0srBfTyKi0ZmCS2TwO4sk0hrP9cfISU/Ar+LqzM=` |
| 20 | Alice | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/grassclub/v2.EnterClub()` | `WELCOME` | `WELCOME…` | pass | 8875048 | 11142 bytes | 89 | `Yy0BU8oVwNh5BYZzIGTOubbx1miYlWXidFb+JtLbRWU=` |
| 21 | Bob | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/grassclub/v2.EnterClub()` | `DENIED:GRASS_PERMIT_REQUIRED` | `DENIED:GRASS_PERMIT_REQUIRED…` | pass | 6507810 | 0 bytes | 91 | `eUf8SGcebPGZhKpPDfHHiRbY9rUF1d/2UOBiw7ySEJg=` |
| 22 | Alice | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2.OfferPublicWitness("grass")` | `OFFERED permit=grass pool=1` | `OFFERED permit=grass pool=1…` | pass | 6845734 | 116 bytes | 93 | `PLYxeu4iVqWC8MGlX5gTJB3twglJXmWlxxU8797KuyQ=` |
| 23 | Bob | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2.Appeal("grass", "FORM-DEW-12", "SUPERVISED", "POOL")` | `APPROVED:B404-V2-GRASS-2 notice=7 witness=g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx` | `APPROVED:B404-V2-GRASS-…` | pass | 11767992 | 1511 bytes | 95 | `gVN2Ybkbq/RL+JDQeFg4MTjDpNfPBNFAMQEqMFNRtlk=` |
| 24 | Bob | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/grassclub/v2.EnterClub()` | `WELCOME` | `WELCOME…` | pass | 9759678 | 617 bytes | 97 | `cllp1sSN2ngBbq5+T71ZXLmHUrj26jP40oePUKIFg6I=` |
| 25 | Charlie | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2.Apply("late")` | `REJECTED:PRIOR_REJECTION_REQUIRED notice=8 appeals_left=8` | `REJECTED:PRIOR_REJECTION_REQUIRED…` | pass | 9037041 | 2416 bytes | 99 | `qUvmFa7lbZcYyMyucMAdnbFOwaH9vzK1m6g94u83GeM=` |
| 26 | Alice | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2.Apply("late")` | `REJECTED:PRIOR_REJECTION_REQUIRED notice=9 appeals_left=8` | `REJECTED:PRIOR_REJECTION_REQUIRED…` | pass | 8898801 | 2417 bytes | 101 | `7bnZFq1Ho5ZyHQSU5hKyaZ0OTJrZuHyGYcUkw9eRO+w=` |
| 27 | Alice | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2.OfferPublicWitness("late")` | `OFFERED permit=late pool=1` | `OFFERED permit=late pool=1…` | pass | 6763563 | 436 bytes | 103 | `NNAzOCF4s+ykLFDnpJmeODoXSJEmS5Ggi7VI8YYzn7s=` |
| 28 | Charlie | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2.Appeal("late", "FORM-SOON", "TOMORROW", "POOL")` | `REJECTED:WRONG_DECLARATION notice=10 appeals_left=7` | `REJECTED:WRONG_DECLARATION…` | pass | 10085771 | 185 bytes | 105 | `VtCJYJsaW+JI2UXRUxkbNN09J0NTsvNml2b2Vno3Jq8=` |
| 29 | Charlie | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2.Appeal("late", "FORM-SOON", "FASHIONABLY", "POOL")` | `APPROVED:B404-V2-LATE-1 notice=11 witness=g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx` | `APPROVED:B404-V2-LATE-…` | pass | 11813995 | 1503 bytes | 107 | `4XIdPFOawSrSJ3fvr4aBH+l4kKXrT8bKJs2O3eCgrkY=` |
| 30 | Bob | run | `run: bureau.Apply(opinion)` | `REJECTED:PRIOR_REJECTION_REQUIRED notice=12 appeals_left=8` | `REJECTED:PRIOR_REJECTION_REQUIRED…` | pass | 11951485 | 2423 bytes | 109 | `AGaO0RDTxRajR8yP8ZTYR/Su/tKsOjS9/krXC/s1NTM=` |
| 31 | Charlie | run | `run: club.EnterClub()` | `DENIED:GRASS_PERMIT_REQUIRED` | `DENIED:GRASS_PERMIT_REQUIRED…` | pass | 9540321 | 0 bytes | 111 | `xdecTqGNd+5HuEOqSWNgRudcr2e762io+qD5LKNlvqM=` |
| 32 | Alice | run | `run: club.EnterClub()` | `WELCOME` | `WELCOME…` | pass | 9966967 | 0 bytes | 113 | `vHzi9yywse15yDBzuEc5w3ddBQ/iAHW2c2hzQ+6DoAU=` |
| 33 | Charlie | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/e2eproxy.ProxyApplyV2("grass")` | `ERROR:USER_SIGNATURE_REQUIRED` | `ERROR:USER_SIGNATURE_REQUIRED…` | pass | 2438088 | 0 bytes | 115 | `kUKBo7Ie5LfLPxFYMV7K2YCFxwT+vTRO76XxI336kz0=` |
| 34 | Charlie | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/e2eproxy.ProxyOfferV2("grass")` | `ERROR:USER_SIGNATURE_REQUIRED` | `ERROR:USER_SIGNATURE_REQUIRED…` | pass | 2438368 | 0 bytes | 117 | `1jtlMzJzyUxAk7W+3G/GEV8cTrMOIa+wLkgM+drYxuw=` |
| 35 | Alice | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/e2eproxy.ProxyEnterClubV2()` | `DENIED:USER_SIGNATURE_REQUIRED` | `DENIED:USER_SIGNATURE_REQUIRED…` | pass | 3223894 | 0 bytes | 119 | `/jsJfkzspiEiC/3mARAMyJlIB2s6mDMIyfhUZuLjCFY=` |
| 36 | (query) | qeval | `HasPermit(alice, grass)` | `(true bool)` | `true` | pass | - | - | - | - |
| 37 | (query) | qeval | `HasPermit(bob, grass)` | `(true bool)` | `true` | pass | - | - | - | - |
| 38 | (query) | qeval | `HasPermit(charlie, grass)` | `(false bool)` | `false` | pass | - | - | - | - |
| 39 | (query) | qeval | `HasPermit(charlie, late)` | `(true bool)` | `true` | pass | - | - | - | - |
| 40 | (query) | qeval | `HasPermit(alice, late)` | `(false bool)` | `false` | pass | - | - | - | - |
| 41 | (query) | qeval | `GetCredentialHolder(B404-V2-GRASS-1)` | `("g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx" string)` | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx` | pass | - | - | - | - |
| 42 | (query) | qeval | `GetCredentialHolder(B404-V2-GRASS-2)` | `("g1uljcy8lxv63q83pxzep52467mgc943hjmrlums" string)` | `g1uljcy8lxv63q83pxzep52467mgc943hjmrlums` | pass | - | - | - | - |
| 43 | (query) | qeval | `GetCredentialHolder(B404-V2-LATE-1)` | `("g1ekg57d3letc7vs922m9u7plpyxnar93p6v7xdr" string)` | `g1ekg57d3letc7vs922m9u7plpyxnar93p6v7xdr` | pass | - | - | - | - |
| 44 | (query) | qeval | `GetApplicationStatus(charlie, grass)` | `("NOT_APPLIED" string)` | `NOT_APPLIED` | pass | - | - | - | - |
| 45 | (query) | qeval | `GetApplicationStatus(bob, opinion)` | `("REJECTED" string)` | `REJECTED` | pass | - | - | - | - |
| 46 | (query) | qeval | `GetPoolSize(grass)` | `(0 int)` | `(0 int)` | pass | - | - | - | - |
| 47 | (query) | qeval | `GetPoolSize(late)` | `(0 int)` | `(0 int)` | pass | - | - | - | - |
| 48 | (query) | qeval | `HasOpenOffer(bob, grass)` | `(false bool)` | `false` | pass | - | - | - | - |
| 49 | (query) | qeval | `club.IsMember(alice)` | `(true bool)` | `true` | pass | - | - | - | - |
| 50 | (query) | qeval | `club.IsMember(bob)` | `(true bool)` | `true` | pass | - | - | - | - |
| 51 | (query) | qeval | `club.IsMember(charlie)` | `(false bool)` | `false` | pass | - | - | - | - |
| 52 | (query) | qrender | `v2:verify/B404-V2-GRASS-1` | contains | `Holder:     g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx` | pass | - | - | - | - |
| 53 | (query) | qrender | `v2:verify/B404-V2-GRASS-1` | contains | `Witness:    g1uljcy8lxv63q83pxzep52467mgc943hjmrlums` | pass | - | - | - | - |
| 54 | (query) | qrender | `v2:verify/B404-V2-LATE-1` | contains | `PERMIT TO BE FASHIONABLY LATE` | pass | - | - | - | - |
| 55 | (query) | qrender | `v2:verify/B404-V2-GRASS-999999` | contains | `Status: NOT FOUND` | pass | - | - | - | - |
| 56 | (query) | qrender | `v2:citizen/g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx` | contains | `\| Docket \|` | pass | - | - | - | - |
| 57 | (query) | qrender | `v2:notice/3` | contains | `Clerk's note (appeal 1 of 8)` | pass | - | - | - | - |
| 58 | (query) | qrender | `v2:notice/5` | contains | `WITNESS_POOL_EMPTY` | pass | - | - | - | - |
| 59 | (query) | qrender | `v2:laws` | contains | `§8 Witness pool` | pass | - | - | - | - |
| 60 | (query) | qrender | `v2:laws` | contains | `§9 Precedence` | pass | - | - | - | - |
| 61 | (query) | qrender | `v2:` | contains | `Witness pool: 0 open offers` | pass | - | - | - | - |
| 62 | (query) | qrender | `v2:` | contains | `Permission denied. Find the loophole.` | pass | - | - | - | - |

**Result: all 62 checks passed.**

## gnoweb pages (http://127.0.0.1:8888)

| URL | HTTP | Contains | Check |
|---|---:|---|---|
| `/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2` | 200 | `Witness pool:` | pass |
| `/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2:permit/late` | 200 | `Permit to Be Fashionably Late` | pass |
| `/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2:laws` | 200 | `Precedence` | pass |
| `/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2:archive` | 200 | `Archive of Notices` | pass |
| `/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2:verify/B404-V2-GRASS-1` | 200 | `CERTIFICATE OF ADMINISTRATIVE SURVIVAL` | pass |
| `/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2$source&file=rules.gno` | 200 | `B404-V2-RECKONING` | pass |
| `/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2$help&func=OfferPublicWitness&permitID=grass` | 200 | `OfferPublicWitness` | pass |
| `/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2$help&func=Appeal&permitID=grass` | 200 | `Appeal` | pass |
| `/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/grassclub/v2` | 200 | `The Grass Club` | pass |
| `/p/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/permitcheck` | 200 | `permitcheck.gno` | pass |
