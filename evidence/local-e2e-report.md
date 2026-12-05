# Bureau 404 smoke test

- Date (UTC): 20261205T061104Z
- Chain ID: `dev`
- RPC: `127.0.0.1:26657`
- Bureau: `gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1`
- Grass Club: `gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/grassclub/v1`
- Alice: `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx`
- Bob: `g1uljcy8lxv63q83pxzep52467mgc943hjmrlums`
- Charlie: `g1ekg57d3letc7vs922m9u7plpyxnar93p6v7xdr`
- Gas wanted / fee per tx: 20000000 / 20000ugnot

| # | Signer | Message | Call | Result | Expected | Check | Gas used | Storage delta | Height | Tx hash |
|---:|---|---|---|---|---|---|---:|---:|---:|---|
| 1 | Alice | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1.Apply("grass")` | `REJECTED:PRIOR_REJECTION_REQUIRED notice=1 appeals_left=8` | `REJECTED:PRIOR_REJECTION_REQUIRED…` | pass | 7768750 | 13006 bytes | 3 | `uLQXBjcE4veerRHqngzbo47QWdOsFPEECPby41nvWok=` |
| 2 | Alice | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1.Apply("grass")` | `ALREADY_APPLIED:REJECTED notice=1 appeals_left=8` | `ALREADY_APPLIED:REJECTED…` | pass | 4789746 | 0 bytes | 5 | `Z3r2JPFlEao440jD1MfHjHklIYWOoyPFM8MUD8GCHMM=` |
| 3 | Bob | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1.Apply("grass")` | `REJECTED:PRIOR_REJECTION_REQUIRED notice=2 appeals_left=8` | `REJECTED:PRIOR_REJECTION_REQUIRED…` | pass | 8696682 | 2467 bytes | 7 | `pQFyqbq81gnEhR4rTkFs2vmrZ5T57fJTK8Hvr6a+WaY=` |
| 4 | Charlie | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/grassclub/v1.EnterClub()` | `DENIED:GRASS_PERMIT_REQUIRED` | `DENIED:GRASS_PERMIT_REQUIRED…` | pass | 5159816 | 0 bytes | 9 | `0Yh9hqrXJZMG/2gGWfCDAJoLAMeAWh1dZ4w/zLLQQYk=` |
| 5 | Alice | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/grassclub/v1.EnterClub()` | `DENIED:GRASS_PERMIT_REQUIRED` | `DENIED:GRASS_PERMIT_REQUIRED…` | pass | 5476662 | 0 bytes | 11 | `VyiRr6DEwQeRPJFnV1myuzi570oKjk+thx4YUjwgKV0=` |
| 6 | Alice | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1.Appeal("grass", "FORM-1", "OUTDOORS", "")` | `REJECTED:WRONG_FORM notice=3 appeals_left=7` | `REJECTED:WRONG_FORM…` | pass | 8722431 | 174 bytes | 13 | `ixYLCoNv7/YD/vgk8eMcuV0Ju7YDTGKTjvNXzFOjIsU=` |
| 7 | Alice | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1.Appeal("grass", "FORM-404", "INDOORS", "")` | `REJECTED:WRONG_DECLARATION notice=4 appeals_left=6` | `REJECTED:WRONG_DECLARATION…` | pass | 8735843 | 166 bytes | 15 | `aeMFUsphqIN+f5jKigQFwLckgBoJ/z08tsmFMCuDqu8=` |
| 8 | Alice | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1.Appeal("grass", "FORM-404", "OUTDOORS", "g1uljcy8lxv6…")` | `REJECTED:NO_WITNESS_CONSENT notice=5 appeals_left=5` | `REJECTED:NO_WITNESS_CONSENT…` | pass | 9438227 | 209 bytes | 17 | `46HPhj71ictFVkq0y4Y3s1Fdu7KciK+OSSZk3uX2sgw=` |
| 9 | Charlie | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1.AuthorizeWitness("grass", "g1g4kg8ckvp6…")` | `ERROR:WITNESS_NOT_REJECTED` | `ERROR:WITNESS_NOT_REJECTED…` | pass | 4608915 | 0 bytes | 19 | `Yl5fNQz7wrBMOixaI+ygbLJ5HRgyyaHCUb6cNPIHtiU=` |
| 10 | Bob | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1.AuthorizeWitness("grass", "g1g4kg8ckvp6…")` | `AUTHORIZED permit=grass applicant=g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx slots_left=19` | `AUTHORIZED…` | pass | 7305863 | 867 bytes | 21 | `7Hmixjq+ISvN0YfnevKMPp/Ic+TmmyF4UH8VVbIbM3s=` |
| 11 | Bob | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1.RevokeWitness("grass", "g1g4kg8ckvp6…")` | `REVOKED permit=grass applicant=g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx` | `REVOKED…` | pass | 6688211 | 7 bytes | 23 | `wePUtW4lPslrQ7KBS2GWKQ8wzcSaRiNH6oLi6vfP7Ak=` |
| 12 | Alice | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1.Appeal("grass", "FORM-404", "OUTDOORS", "g1uljcy8lxv6…")` | `REJECTED:WITNESS_CONSENT_REVOKED notice=6 appeals_left=4` | `REJECTED:WITNESS_CONSENT_REVOKED…` | pass | 9543455 | 228 bytes | 25 | `nTWvR9Dspp5c39lEoSu5UQxWa8Yhy8rBdXt4diFWoTc=` |
| 13 | Bob | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1.AuthorizeWitness("grass", "g1g4kg8ckvp6…")` | `AUTHORIZED:REACTIVATED permit=grass applicant=g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx` | `AUTHORIZED:REACTIVATED…` | pass | 6607213 | 0 bytes | 27 | `lBS9ekAjG4OU03HMvYaKnuEY+dYniiEb6ziNo3B7XyY=` |
| 14 | (query) | qeval | `PreviewAppeal(alice)` | `("WOULD_APPROVE:B404-V1-GRASS-1" string)` | `WOULD_APPROVE:B404-V1-GRASS-` | pass | - | - | - | - |
| 15 | Alice | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1.Appeal("grass", "FORM-404", "OUTDOORS", "g1uljcy8lxv6…")` | `APPROVED:B404-V1-GRASS-1 notice=7` | `APPROVED:B404-V1-GRASS-…` | pass | 10441350 | 5290 bytes | 29 | `7YTtNpZSneUC1lA6fKKNQmk+KFfhu1uwVm6mJHOR9MM=` |
| 16 | Alice | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1.Appeal("grass", "FORM-404", "OUTDOORS", "g1uljcy8lxv6…")` | `ALREADY_ISSUED:B404-V1-GRASS-1` | `ALREADY_ISSUED:B404-V1-GRASS-1…` | pass | 5124245 | 0 bytes | 31 | `sfdGFELiHvjGajvIj7n5MGnZsLpJPQVQLkFusjn7JZY=` |
| 17 | Bob | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1.RevokeWitness("grass", "g1g4kg8ckvp6…")` | `ERROR:CONSENT_ALREADY_USED` | `ERROR:CONSENT_ALREADY_USED…` | pass | 5223195 | 0 bytes | 33 | `/h2XK38TJG4PXFDVMk05CNQW+jyeH0w++q3Tfo42/AU=` |
| 18 | Alice | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/grassclub/v1.EnterClub()` | `WELCOME` | `WELCOME…` | pass | 8202466 | 11142 bytes | 35 | `lYLtbSbNLyxgVTviWdORSuoe/PiR413MNF27J3kC8Hg=` |
| 19 | Alice | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/grassclub/v1.EnterClub()` | `WELCOME` | `WELCOME…` | pass | 5930141 | 0 bytes | 37 | `rbofRs897oXeRF27NEvoltu0PAr/kA64GdItb9LjJVA=` |
| 20 | Charlie | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/grassclub/v1.EnterClub()` | `DENIED:GRASS_PERMIT_REQUIRED` | `DENIED:GRASS_PERMIT_REQUIRED…` | pass | 5161050 | 0 bytes | 39 | `5fmt9fq68C/VizixsDnKhovv3g1kfUamEghmxreAHrs=` |
| 21 | Bob | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/grassclub/v1.EnterClub()` | `DENIED:GRASS_PERMIT_REQUIRED` | `DENIED:GRASS_PERMIT_REQUIRED…` | pass | 5484975 | 0 bytes | 41 | `P8n7sPUpdIrhEiWM5Anu9iG6sY7gsAi3q1BLZ2r29HU=` |
| 22 | Bob | run | `run: bureau.Apply(opinion)` | `REJECTED:PRIOR_REJECTION_REQUIRED notice=8 appeals_left=8` | `REJECTED:PRIOR_REJECTION_REQUIRED…` | pass | 11208609 | 2426 bytes | 43 | `o88YXD5zml6S3kwSkSNnqXUm+UsmOFWGOuxSBxcxdTg=` |
| 23 | Charlie | run | `run: club.EnterClub()` | `DENIED:GRASS_PERMIT_REQUIRED` | `DENIED:GRASS_PERMIT_REQUIRED…` | pass | 7959626 | 0 bytes | 45 | `g5+nGzqqnGYoGOFcmGNGK3LtrcvdEgcedSdIc2roVaA=` |
| 24 | Alice | run | `run: club.EnterClub()` | `WELCOME` | `WELCOME…` | pass | 8731273 | 0 bytes | 47 | `R053bW7Hii7Le21WPNx+d4l1w0TZQvNIimMVCXFIU0w=` |
| 25 | Charlie | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/e2eproxy.ProxyApply("grass")` | `ERROR:USER_SIGNATURE_REQUIRED` | `ERROR:USER_SIGNATURE_REQUIRED…` | pass | 2273591 | 0 bytes | 49 | `TzX4FamsKnieUVICiEyeygL632v4wlVGi7QN7jSC7Vg=` |
| 26 | Charlie | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/e2eproxy.ProxyAuthorize("grass", "g1g4kg8ckvp6…")` | `ERROR:USER_SIGNATURE_REQUIRED` | `ERROR:USER_SIGNATURE_REQUIRED…` | pass | 2276264 | 0 bytes | 51 | `ZWTQWA12vxyTnR5GFULiPh1PaJqWGVWISEuJRuNQOu8=` |
| 27 | Alice | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/e2eproxy.ProxyEnterClub()` | `DENIED:USER_SIGNATURE_REQUIRED` | `DENIED:USER_SIGNATURE_REQUIRED…` | pass | 1573161 | 0 bytes | 53 | `Mg9x1AlFMY1iNr8LbjqTNOz+cxOvPJoNSqvDhW5x7/k=` |
| 28 | Alice | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1.AuthorizeWitness("grass", "g1uljcy8lxv6…")` | `AUTHORIZED permit=grass applicant=g1uljcy8lxv63q83pxzep52467mgc943hjmrlums slots_left=19` | `AUTHORIZED…` | pass | 7331207 | 842 bytes | 55 | `C2fqoixrsqSsN69RzAHTp6MWS3zwi1VPPAHJ4PRPgsE=` |
| 29 | Bob | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1.Appeal("grass", "FORM-404", "OUTDOORS", "g1g4kg8ckvp6…")` | `APPROVED:B404-V1-GRASS-2 notice=9` | `APPROVED:B404-V1-GRASS-…` | pass | 10766105 | 792 bytes | 57 | `hB2bCEwZv3J0Z2F6WL7demvk4molTa9UAHeEQht1vEc=` |
| 30 | Bob | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/grassclub/v1.EnterClub()` | `WELCOME` | `WELCOME…` | pass | 9091196 | 617 bytes | 59 | `afQOQWHJ4SSoXX8YZldsXVkSTqE8j5nljtyKX5Oha3Y=` |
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
| 42 | (query) | qrender | `v1:verify/B404-V1-GRASS-1` | contains | `Holder:     g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx` | pass | - | - | - | - |
| 43 | (query) | qrender | `v1:verify/B404-V1-GRASS-999999` | contains | `Status: NOT FOUND` | pass | - | - | - | - |
| 44 | (query) | qrender | `v1:citizen/g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx` | contains | `WITNESS_CONSENT_REVOKED` | pass | - | - | - | - |
| 45 | (query) | qrender | `v1:archive` | contains | `Archive of Notices` | pass | - | - | - | - |
| 46 | (query) | qrender | `v1:` | contains | `Permission denied. Find the loophole.` | pass | - | - | - | - |

**Result: all 46 checks passed.**

## gnoweb pages (http://127.0.0.1:8888)

| URL | HTTP | Contains | Check |
|---|---:|---|---|
| `/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1` | 200 | `BUREAU 404` | pass |
| `/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1:permit/grass` | 200 | `Permit to Touch Grass` | pass |
| `/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1:laws` | 200 | `The Lawbook` | pass |
| `/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1:archive` | 200 | `Archive of Notices` | pass |
| `/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1:verify/B404-V1-GRASS-1` | 200 | `CERTIFICATE OF ADMINISTRATIVE SURVIVAL` | pass |
| `/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1$source&file=rules.gno` | 200 | `FORM-404` | pass |
| `/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1$help&func=Apply&permitID=grass` | 200 | `Apply` | pass |
| `/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1$help&func=Appeal&permitID=grass` | 200 | `Appeal` | pass |
| `/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/grassclub/v1` | 200 | `The Grass Club` | pass |
