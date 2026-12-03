# Bureau 404 smoke test

- Date (UTC): 20261203T143557Z
- Chain ID: `dev`
- RPC: `127.0.0.1:26657`
- Bureau: `gno.land/r/g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v1`
- Grass Club: `gno.land/r/g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/grassclub/v1`
- Alice: `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx`
- Bob: `g1uljcy8lxv63q83pxzep52467mgc943hjmrlums`
- Charlie: `g1ekg57d3letc7vs922m9u7plpyxnar93p6v7xdr`
- Gas wanted / fee per tx: 20000000 / 20000ugnot

| # | Signer | Message | Call | Result | Expected | Check | Gas used | Storage delta | Height | Tx hash |
|---:|---|---|---|---|---|---|---:|---:|---:|---|
| 1 | Alice | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v1.Apply("grass")` | `REJECTED:PRIOR_REJECTION_REQUIRED notice=1 appeals_left=8` | `REJECTED:PRIOR_REJECTION_REQUIRED…` | pass | 7769787 | 13006 bytes | 7 | `+MyPaMSxnxTlkalsNl2zsJ+8ud7Ztf5bNgPctNeyClc=` |
| 2 | Alice | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v1.Apply("grass")` | `ALREADY_APPLIED:REJECTED notice=1 appeals_left=8` | `ALREADY_APPLIED:REJECTED…` | pass | 4789746 | 0 bytes | 9 | `z8+YGJ3ss/2LnzRGiymqNdTlcWK309mY7jl2DoYwgyM=` |
| 3 | Bob | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v1.Apply("grass")` | `REJECTED:PRIOR_REJECTION_REQUIRED notice=2 appeals_left=8` | `REJECTED:PRIOR_REJECTION_REQUIRED…` | pass | 8697178 | 2468 bytes | 11 | `6Eoh2imW+q+mVPgAVSjplFyRjbEx9dF+MFB6SYDurbQ=` |
| 4 | Charlie | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/grassclub/v1.EnterClub()` | `DENIED:GRASS_PERMIT_REQUIRED` | `DENIED:GRASS_PERMIT_REQUIRED…` | pass | 5159816 | 0 bytes | 13 | `E4XHxx9MGw6a9ZXJg1afn4zmVSiJcqZpFBtB/t0FVmA=` |
| 5 | Alice | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/grassclub/v1.EnterClub()` | `DENIED:GRASS_PERMIT_REQUIRED` | `DENIED:GRASS_PERMIT_REQUIRED…` | pass | 5476662 | 0 bytes | 15 | `ECcXpf1eILO8EufmqpVSV8e+8QNr5toqF7+wv9a1w50=` |
| 6 | Alice | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v1.Appeal("grass", "FORM-1", "OUTDOORS", "")` | `REJECTED:WRONG_FORM notice=3 appeals_left=7` | `REJECTED:WRONG_FORM…` | pass | 8722468 | 174 bytes | 17 | `Kc6OJ81nLgy+JHZeKirrtHLD8Q3yid4G1POZDhACVqg=` |
| 7 | Alice | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v1.Appeal("grass", "FORM-404", "INDOORS", "")` | `REJECTED:WRONG_DECLARATION notice=4 appeals_left=6` | `REJECTED:WRONG_DECLARATION…` | pass | 8735880 | 166 bytes | 19 | `F+zfOpzEyXk6A4AE5tib9qhWW45lbz+kdNfiLrZehfY=` |
| 8 | Alice | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v1.Appeal("grass", "FORM-404", "OUTDOORS", "g1uljcy8lxv6…")` | `REJECTED:NO_WITNESS_CONSENT notice=5 appeals_left=5` | `REJECTED:NO_WITNESS_CONSENT…` | pass | 9438264 | 209 bytes | 21 | `2AFwy6fwJlBM5zicpv7J7WiTFTStYiVqYGU4omtQ/XM=` |
| 9 | Charlie | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v1.AuthorizeWitness("grass", "g1g4kg8ckvp6…")` | `ERROR:WITNESS_NOT_REJECTED` | `ERROR:WITNESS_NOT_REJECTED…` | pass | 4608915 | 0 bytes | 23 | `Nx350iushaB5av853X0y2CUjjMtyDeQhdrysLUs0IAo=` |
| 10 | Bob | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v1.AuthorizeWitness("grass", "g1g4kg8ckvp6…")` | `AUTHORIZED permit=grass applicant=g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx slots_left=19` | `AUTHORIZED…` | pass | 7305863 | 867 bytes | 25 | `85+CU3jyFPMTC9mORFnrimWmS2fSjynPC7a42BTHGkE=` |
| 11 | Bob | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v1.RevokeWitness("grass", "g1g4kg8ckvp6…")` | `REVOKED permit=grass applicant=g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx` | `REVOKED…` | pass | 6688211 | 7 bytes | 27 | `GJShfXbTuQ0dsGNsZxbd4BsH9h3yNXZmfuAle720f+E=` |
| 12 | Alice | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v1.Appeal("grass", "FORM-404", "OUTDOORS", "g1uljcy8lxv6…")` | `REJECTED:WITNESS_CONSENT_REVOKED notice=6 appeals_left=4` | `REJECTED:WITNESS_CONSENT_REVOKED…` | pass | 9543492 | 228 bytes | 29 | `GY8CsywnWOWSL3BZ8qoGcUaduKHbVoB/yRUFoJBZ9nI=` |
| 13 | Bob | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v1.AuthorizeWitness("grass", "g1g4kg8ckvp6…")` | `AUTHORIZED:REACTIVATED permit=grass applicant=g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx` | `AUTHORIZED:REACTIVATED…` | pass | 6607213 | 0 bytes | 31 | `zAYx766k5+1zFTznDZVG6ISNhhVP8wMa3xc9pQfINd0=` |
| 14 | (query) | qeval | `PreviewAppeal(alice)` | `("WOULD_APPROVE:B404-V1-GRASS-1" string)` | `WOULD_APPROVE:B404-V1-GRASS-` | pass | - | - | - | - |
| 15 | Alice | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v1.Appeal("grass", "FORM-404", "OUTDOORS", "g1uljcy8lxv6…")` | `APPROVED:B404-V1-GRASS-1 notice=7` | `APPROVED:B404-V1-GRASS-…` | pass | 10441387 | 5290 bytes | 33 | `r2mQKVEumQ1bN+fkG06O+oPvKiCKiMgVI5h/iv1KGOg=` |
| 16 | Alice | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v1.Appeal("grass", "FORM-404", "OUTDOORS", "g1uljcy8lxv6…")` | `ALREADY_ISSUED:B404-V1-GRASS-1` | `ALREADY_ISSUED:B404-V1-GRASS-1…` | pass | 5124245 | 0 bytes | 35 | `F7aj42+FriohPt580BfJMooffcZBgdwC3nOnbvOxCA4=` |
| 17 | Bob | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v1.RevokeWitness("grass", "g1g4kg8ckvp6…")` | `ERROR:CONSENT_ALREADY_USED` | `ERROR:CONSENT_ALREADY_USED…` | pass | 5223195 | 0 bytes | 37 | `9f1W7hA/j/lwwNDtSdCjj23Fp10xDbWeJDjhUwqoXB8=` |
| 18 | Alice | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/grassclub/v1.EnterClub()` | `WELCOME` | `WELCOME…` | pass | 8202466 | 11142 bytes | 39 | `qZjIj9snoCly8w1YRj/EVwTDlah2WDGu6uA4B9vfZ2Y=` |
| 19 | Alice | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/grassclub/v1.EnterClub()` | `WELCOME` | `WELCOME…` | pass | 5930141 | 0 bytes | 41 | `e6ISkWMToilREMT8oc3OkK2Dfw2ICt6NU8PtKYEEgDo=` |
| 20 | Charlie | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/grassclub/v1.EnterClub()` | `DENIED:GRASS_PERMIT_REQUIRED` | `DENIED:GRASS_PERMIT_REQUIRED…` | pass | 5161050 | 0 bytes | 43 | `N0IxnzrHRWsF2WBshWsEtp/JAvgHCODEnxXZ0Xe5F8Y=` |
| 21 | Bob | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/grassclub/v1.EnterClub()` | `DENIED:GRASS_PERMIT_REQUIRED` | `DENIED:GRASS_PERMIT_REQUIRED…` | pass | 5484975 | 0 bytes | 45 | `yY3FnltfqjtfytZsPujFnqVfFlOPOYdUYmdkIDY+UC4=` |
| 22 | Bob | run | `run: bureau.Apply(opinion)` | `REJECTED:PRIOR_REJECTION_REQUIRED notice=8 appeals_left=8` | `REJECTED:PRIOR_REJECTION_REQUIRED…` | pass | 11208906 | 2426 bytes | 47 | `GihNohGxg3Zlnfhvc/Fu9RozI47xQrkIRaShOCL34Cw=` |
| 23 | Charlie | run | `run: club.EnterClub()` | `DENIED:GRASS_PERMIT_REQUIRED` | `DENIED:GRASS_PERMIT_REQUIRED…` | pass | 7960146 | 0 bytes | 49 | `LpbwJLPJ21ao627luzWvu8Q+ts+fcvCbMmgx3AibpV4=` |
| 24 | Alice | run | `run: club.EnterClub()` | `WELCOME` | `WELCOME…` | pass | 8731793 | 0 bytes | 51 | `IHd8ssbpxhxWoTLW5WjGbLB+GkDfLzt3hPNwlOD2znM=` |
| 25 | Alice | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v1.AuthorizeWitness("grass", "g1uljcy8lxv6…")` | `AUTHORIZED permit=grass applicant=g1uljcy8lxv63q83pxzep52467mgc943hjmrlums slots_left=19` | `AUTHORIZED…` | pass | 7331207 | 842 bytes | 53 | `PxOMyyhWnmlwKNyJs5dMjgvsHZ8ywgbpipZhyRfOZe8=` |
| 26 | Bob | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v1.Appeal("grass", "FORM-404", "OUTDOORS", "g1g4kg8ckvp6…")` | `APPROVED:B404-V1-GRASS-2 notice=9` | `APPROVED:B404-V1-GRASS-…` | pass | 10766142 | 792 bytes | 55 | `XND2iEXt02G3R1+PZH7hhmAeTrozEB2C5R0LSfR6WLs=` |
| 27 | Bob | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/grassclub/v1.EnterClub()` | `WELCOME` | `WELCOME…` | pass | 9091196 | 617 bytes | 57 | `qOGV1VvwXsTYrqx+btwynvLDZKQoFmmv3RJhoDDNge0=` |
| 28 | (query) | qeval | `HasPermit(alice, grass)` | `(true bool)` | `true` | pass | - | - | - | - |
| 29 | (query) | qeval | `HasPermit(bob, grass)` | `(true bool)` | `true` | pass | - | - | - | - |
| 30 | (query) | qeval | `HasPermit(charlie, grass)` | `(false bool)` | `false` | pass | - | - | - | - |
| 31 | (query) | qeval | `HasPermit(alice, opinion)` | `(false bool)` | `false` | pass | - | - | - | - |
| 32 | (query) | qeval | `GetCredentialHolder(B404-V1-GRASS-1)` | `("g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx" string)` | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx` | pass | - | - | - | - |
| 33 | (query) | qeval | `GetCredentialHolder(B404-V1-GRASS-2)` | `("g1uljcy8lxv63q83pxzep52467mgc943hjmrlums" string)` | `g1uljcy8lxv63q83pxzep52467mgc943hjmrlums` | pass | - | - | - | - |
| 34 | (query) | qeval | `GetApplicationStatus(charlie, grass)` | `("NOT_APPLIED" string)` | `NOT_APPLIED` | pass | - | - | - | - |
| 35 | (query) | qeval | `GetApplicationStatus(bob, opinion)` | `("REJECTED" string)` | `REJECTED` | pass | - | - | - | - |
| 36 | (query) | qeval | `club.IsMember(alice)` | `(true bool)` | `true` | pass | - | - | - | - |
| 37 | (query) | qeval | `club.IsMember(bob)` | `(true bool)` | `true` | pass | - | - | - | - |
| 38 | (query) | qeval | `club.IsMember(charlie)` | `(false bool)` | `false` | pass | - | - | - | - |
| 39 | (query) | qrender | `:verify/B404-V1-GRASS-1` | contains | `Holder:     g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx` | pass | - | - | - | - |
| 40 | (query) | qrender | `:verify/B404-V1-GRASS-999999` | contains | `Status: NOT FOUND` | pass | - | - | - | - |
| 41 | (query) | qrender | `:citizen/g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx` | contains | `WITNESS_CONSENT_REVOKED` | pass | - | - | - | - |
| 42 | (query) | qrender | `:archive` | contains | `Archive of Notices` | pass | - | - | - | - |
| 43 | (query) | qrender | `:` | contains | `Permission denied. Find the loophole.` | pass | - | - | - | - |

**Result: all 43 checks passed.**
