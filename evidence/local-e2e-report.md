# Bureau 404 smoke test

- Date (UTC): 20261205T160738Z
- Chain ID: `dev`
- RPC: `127.0.0.1:26657`
- Bureau: `gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1`
- Grass Club: `gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/grassclub/v1`
- Alice: `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx`
- Bob: `g1uljcy8lxv63q83pxzep52467mgc943hjmrlums`
- Charlie: `g1ekg57d3letc7vs922m9u7plpyxnar93p6v7xdr`
- Gas wanted / fee per tx: 50000000 / 50000ugnot

| # | Signer | Message | Call | Result | Expected | Check | Gas used | Storage delta | Height | Tx hash |
|---:|---|---|---|---|---|---|---:|---:|---:|---|
| 1 | Alice | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1.Apply("grass")` | `REJECTED:PRIOR_REJECTION_REQUIRED notice=1 appeals_left=8` | `REJECTED:PRIOR_REJECTION_REQUIRED…` | pass | 7768826 | 13006 bytes | 3 | `KYtZlVlU+4fZT/6Buk/Zfe90loaAf/xm/NiGdnFLgj4=` |
| 2 | Alice | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1.Apply("grass")` | `ALREADY_APPLIED:REJECTED notice=1 appeals_left=8` | `ALREADY_APPLIED:REJECTED…` | pass | 4789839 | 0 bytes | 5 | `jvAvQHmoCLgCZoDLd4D8fwPSfM4NJrn1nCqOQ5JYkJM=` |
| 3 | Bob | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1.Apply("grass")` | `REJECTED:PRIOR_REJECTION_REQUIRED notice=2 appeals_left=8` | `REJECTED:PRIOR_REJECTION_REQUIRED…` | pass | 8696682 | 2467 bytes | 7 | `cKHrnG/okqTk2NrCXC/eYQXLrimJh4gb3vW5cKVBTVc=` |
| 4 | Charlie | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/grassclub/v1.EnterClub()` | `DENIED:GRASS_PERMIT_REQUIRED` | `DENIED:GRASS_PERMIT_REQUIRED…` | pass | 5159816 | 0 bytes | 9 | `Xk/+zCzdNZB5SGqt+HDD0OuKngURrRk0iD4L6SzaUHY=` |
| 5 | Alice | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/grassclub/v1.EnterClub()` | `DENIED:GRASS_PERMIT_REQUIRED` | `DENIED:GRASS_PERMIT_REQUIRED…` | pass | 5476755 | 0 bytes | 11 | `P5gL4VyeicnEkQiaftiLYwJzO1wlX03+/IOyl3ahxJY=` |
| 6 | Alice | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1.Appeal("grass", "FORM-1", "OUTDOORS", "")` | `REJECTED:WRONG_FORM notice=3 appeals_left=7` | `REJECTED:WRONG_FORM…` | pass | 8722524 | 174 bytes | 13 | `4WQopfzD+FKQlL8ARzVnH5ahmntfZsWiPIMC2tGHApc=` |
| 7 | Alice | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1.Appeal("grass", "FORM-404", "INDOORS", "")` | `REJECTED:WRONG_DECLARATION notice=4 appeals_left=6` | `REJECTED:WRONG_DECLARATION…` | pass | 8735936 | 166 bytes | 15 | `V1QNBExlNDOJmOAiA4dNxx/vdpms4LeuEoVd2gDdCA4=` |
| 8 | Alice | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1.Appeal("grass", "FORM-404", "OUTDOORS", "g1uljcy8lxv6…")` | `REJECTED:NO_WITNESS_CONSENT notice=5 appeals_left=5` | `REJECTED:NO_WITNESS_CONSENT…` | pass | 9438320 | 209 bytes | 17 | `himLEwoz+rClBSBLzz8W7dd7xuiNife1SaTcSiBeb9c=` |
| 9 | Charlie | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1.AuthorizeWitness("grass", "g1g4kg8ckvp6…")` | `ERROR:WITNESS_NOT_REJECTED` | `ERROR:WITNESS_NOT_REJECTED…` | pass | 4608915 | 0 bytes | 19 | `JC9cvKS3zPt8N7E1/AWSWe2pnGD/t//SDkr3TMHmnR0=` |
| 10 | Bob | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1.AuthorizeWitness("grass", "g1g4kg8ckvp6…")` | `AUTHORIZED permit=grass applicant=g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx slots_left=19` | `AUTHORIZED…` | pass | 7305863 | 867 bytes | 21 | `Y+a8XTXCE5viBKOwMokzUeQ65QWWcH8WL8NG3z9iIb4=` |
| 11 | Bob | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1.RevokeWitness("grass", "g1g4kg8ckvp6…")` | `REVOKED permit=grass applicant=g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx` | `REVOKED…` | pass | 6688211 | 7 bytes | 23 | `6NuXifvNLuI2yNVR6NnEMBZsZzxqqwaXf1T7g7ln2dA=` |
| 12 | Alice | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1.Appeal("grass", "FORM-404", "OUTDOORS", "g1uljcy8lxv6…")` | `REJECTED:WITNESS_CONSENT_REVOKED notice=6 appeals_left=4` | `REJECTED:WITNESS_CONSENT_REVOKED…` | pass | 9543548 | 228 bytes | 25 | `i+a55cQ0Ei+FwNbtD7PgOVRvKYYyjU2qqySUQVK91t8=` |
| 13 | Bob | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1.AuthorizeWitness("grass", "g1g4kg8ckvp6…")` | `AUTHORIZED:REACTIVATED permit=grass applicant=g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx` | `AUTHORIZED:REACTIVATED…` | pass | 6607213 | 0 bytes | 27 | `EpukZM5FpGVzYGIKBjyG9GXxR1jx9XdCFfEnlTZHCX0=` |
| 14 | (query) | qeval | `PreviewAppeal(alice)` | `("WOULD_APPROVE:B404-V1-GRASS-1" string)` | `WOULD_APPROVE:B404-V1-GRASS-` | pass | - | - | - | - |
| 15 | Alice | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1.Appeal("grass", "FORM-404", "OUTDOORS", "g1uljcy8lxv6…")` | `APPROVED:B404-V1-GRASS-1 notice=7` | `APPROVED:B404-V1-GRASS-…` | pass | 10441443 | 5290 bytes | 29 | `M+JEIj93SukhaExwgF7aWx2XkoN9SI2RtbveUWRjXlo=` |
| 16 | Alice | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1.Appeal("grass", "FORM-404", "OUTDOORS", "g1uljcy8lxv6…")` | `ALREADY_ISSUED:B404-V1-GRASS-1` | `ALREADY_ISSUED:B404-V1-GRASS-1…` | pass | 5124338 | 0 bytes | 31 | `pPTUbv8OiIALqIbKvXIXCIjzAfUFgS9cwMRlL+ItWhE=` |
| 17 | Bob | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1.RevokeWitness("grass", "g1g4kg8ckvp6…")` | `ERROR:CONSENT_ALREADY_USED` | `ERROR:CONSENT_ALREADY_USED…` | pass | 5223195 | 0 bytes | 33 | `MIdivG/sN+ZJ8Id21hmk8gxQmHk9KchSd/fUBCqOh5w=` |
| 18 | Alice | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/grassclub/v1.EnterClub()` | `WELCOME` | `WELCOME…` | pass | 8202559 | 11142 bytes | 35 | `wjiD3ctGQNHsnTp2RZ/2oWtg7MIG/3JLSrWV31QFExM=` |
| 19 | Alice | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/grassclub/v1.EnterClub()` | `WELCOME` | `WELCOME…` | pass | 5930234 | 0 bytes | 37 | `rSBpfSQ7ehCXzIyF9pWoYsy93kh86LNTZD9bBjDL284=` |
| 20 | Charlie | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/grassclub/v1.EnterClub()` | `DENIED:GRASS_PERMIT_REQUIRED` | `DENIED:GRASS_PERMIT_REQUIRED…` | pass | 5161050 | 0 bytes | 39 | `oNCj56jT3L+5lnf3YcgSwUTtOep5m4xdpqVkFxNF5Nc=` |
| 21 | Bob | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/grassclub/v1.EnterClub()` | `DENIED:GRASS_PERMIT_REQUIRED` | `DENIED:GRASS_PERMIT_REQUIRED…` | pass | 5484975 | 0 bytes | 41 | `V7d293dZc+i9MFstAjYb9IOOa1n4SlBlRia1qvlVPHQ=` |
| 22 | Bob | run | `run: bureau.Apply(opinion)` | `REJECTED:PRIOR_REJECTION_REQUIRED notice=8 appeals_left=8` | `REJECTED:PRIOR_REJECTION_REQUIRED…` | pass | 11208609 | 2426 bytes | 43 | `zR5HSi79A6DUH3rZWbPIwdzrlMwZ6u4dJ/iL4bCtG1s=` |
| 23 | Charlie | run | `run: club.EnterClub()` | `DENIED:GRASS_PERMIT_REQUIRED` | `DENIED:GRASS_PERMIT_REQUIRED…` | pass | 7959626 | 0 bytes | 45 | `jEFwnLwmL401FoqsIJcveL5k/221MScG9nvsyeFvlNk=` |
| 24 | Alice | run | `run: club.EnterClub()` | `WELCOME` | `WELCOME…` | pass | 8731366 | 0 bytes | 47 | `lpFjyZL9IXSij4yXQIx5jCi5blL5RsNgtoHRuZDB8To=` |
| 25 | Charlie | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/e2eproxy.ProxyApply("grass")` | `ERROR:USER_SIGNATURE_REQUIRED` | `ERROR:USER_SIGNATURE_REQUIRED…` | pass | 2291031 | 0 bytes | 49 | `mYPvxTPGNkmuMiugr72l0lpXgiD/1SEhwjQZ9ZCMZFQ=` |
| 26 | Charlie | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/e2eproxy.ProxyAuthorize("grass", "g1g4kg8ckvp6…")` | `ERROR:USER_SIGNATURE_REQUIRED` | `ERROR:USER_SIGNATURE_REQUIRED…` | pass | 2293704 | 0 bytes | 51 | `lR1qXQwl2RpLNr10rz/0SkkhChl6+Vf0tluikGAk3WQ=` |
| 27 | Alice | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/e2eproxy.ProxyEnterClub()` | `DENIED:USER_SIGNATURE_REQUIRED` | `DENIED:USER_SIGNATURE_REQUIRED…` | pass | 1590694 | 0 bytes | 53 | `ufNa/8ZmNxvWLOKNdRL4jeh748VNKj3GJBR+CE2uRKw=` |
| 28 | Alice | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1.AuthorizeWitness("grass", "g1uljcy8lxv6…")` | `AUTHORIZED permit=grass applicant=g1uljcy8lxv63q83pxzep52467mgc943hjmrlums slots_left=19` | `AUTHORIZED…` | pass | 7331300 | 842 bytes | 55 | `yJk4d6/0FoMJP5p56Dcs6RoZV3Aw0LlGy24Z5paA6gM=` |
| 29 | Bob | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1.Appeal("grass", "FORM-404", "OUTDOORS", "g1g4kg8ckvp6…")` | `APPROVED:B404-V1-GRASS-2 notice=9` | `APPROVED:B404-V1-GRASS-…` | pass | 10766105 | 792 bytes | 57 | `65vj3yFg2oEpYa7JxagY2TTwsyAMeok3uEhleuY2B/8=` |
| 30 | Bob | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/grassclub/v1.EnterClub()` | `WELCOME` | `WELCOME…` | pass | 9091196 | 617 bytes | 59 | `sSa9qQdnuKiuI7N45THlmiZdkO7KJPnGy21BqjC1Sek=` |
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
