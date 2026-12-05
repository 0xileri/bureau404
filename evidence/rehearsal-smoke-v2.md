# Bureau 404 v2 smoke test

Answers are solved from each signer's Case Reference and `schedules.gno` as deployed (`vm/qfile`), as a player would. The grass Witness Pool held 0 offers at the start.

- Date (UTC): 20261205T161817Z
- Chain ID: `dev`
- RPC: `127.0.0.1:26657`
- Bureau: `gno.land/r/g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v2`
- Grass Club: `gno.land/r/g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/grassclub/v2`
- Alice: `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx`
- Bob: `g1uljcy8lxv63q83pxzep52467mgc943hjmrlums`
- Charlie: `g1ekg57d3letc7vs922m9u7plpyxnar93p6v7xdr`
- Gas wanted / fee per tx: 50000000 / 50000ugnot

| # | Signer | Message | Call | Result | Expected | Check | Gas used | Storage delta | Height | Tx hash |
|---:|---|---|---|---|---|---|---:|---:|---:|---|
| 1 | Alice | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v2.Apply("grass")` | `REJECTED:PRIOR_REJECTION_REQUIRED notice=1 case=G-3143-3575 appeals_left=8` | `REJECTED:PRIOR_REJECTION_REQUIRED…` | pass | 10181929 | 13305 bytes | 9 | `AA/+aXd68InbdEWGPvoaqRuMn04+7PIC3b29D2KpV/4=` |
| 2 | Bob | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v2.Apply("grass")` | `REJECTED:PRIOR_REJECTION_REQUIRED notice=2 case=G-9730-0606 appeals_left=8` | `REJECTED:PRIOR_REJECTION_REQUIRED…` | pass | 11165808 | 2770 bytes | 11 | `zCc24hDoj5DwaAGkaxuFvy3kFOkDyXGNln1IJR5QMwA=` |
| 3 | (query) | qeval | `GetCaseRef(alice, grass)` | `("G-3143-3575" string)` | `G-3143-3575` | pass | - | - | - | - |
| 4 | (query) | qeval | `GetCaseRef(bob, grass)` | `("G-9730-0606" string)` | `G-9730-0606` | pass | - | - | - | - |
| 5 | Charlie | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/grassclub/v2.EnterClub()` | `DENIED:GRASS_PERMIT_REQUIRED` | `DENIED:GRASS_PERMIT_REQUIRED…` | pass | 7286613 | 0 bytes | 13 | `e6favYMM9ifv8OqMUbbegMygwuX1vQfN8lmcA6exCwI=` |
| 6 | Alice | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v2.Appeal("grass", "FORM-HAIL-4", "OUTSIDE", "POOL")` | `ERROR:POOL_EMPTY` | `ERROR:POOL_EMPTY…` | pass | 7372952 | 0 bytes | 15 | `HaQEgL/37+Yz6GtSSDV/70I2B0tjPqawDV/3thKmLoc=` |
| 7 | (query) | qeval | `GetAppealsRemaining(alice, grass)` | `(8 int)` | `(8 int)` | pass | - | - | - | - |
| 8 | Bob | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v2.OfferPoolWitness("grass", "2")` | `OFFERED permit=grass count=2 active=2 pool=2` | `OFFERED permit=grass count=2 active=2…` | pass | 9602350 | 5927 bytes | 17 | `/jAAy8CtrklASCaLqOyEjsDr9LvUQWXxuJawcHlYCLY=` |
| 9 | Charlie | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v2.OfferPoolWitness("grass", "1")` | `ERROR:WITNESS_NOT_REJECTED` | `ERROR:WITNESS_NOT_REJECTED…` | pass | 5753057 | 0 bytes | 19 | `fXJzPL0+uLyL1PxPGeZIrs4vfmzQXusNkyRzf6iF8Ng=` |
| 10 | (query) | qeval | `PreviewAppeal(alice, wrong answers, POOL)` | `("READY_TO_FILE appeals_left_after=7" string)` | `READY_TO_FILE` | pass | - | - | - | - |
| 11 | Alice | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v2.Appeal("grass", "FORM-WRONG", "OUTSIDE", "POOL")` | `REJECTED:WRONG_FORM notice=3 appeals_left=7` | `REJECTED:WRONG_FORM…` | pass | 13401481 | 181 bytes | 21 | `cm1XVORVPrFcgUyMsd0s0kk9BewoQrq9qabsAyvizEc=` |
| 12 | Alice | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v2.Appeal("grass", "FORM-0", "OUTSIDE", "POOL")` | `REJECTED:SUPERSEDED_FORM notice=4 appeals_left=6` | `REJECTED:SUPERSEDED_FORM…` | pass | 13219069 | 169 bytes | 23 | `1cfQzOc42b2HK6pG948AZBybP4hZO6syGW7BUVOjoLE=` |
| 13 | Alice | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v2.Appeal("grass", "FORM-SOLSTIC…", "OFF-SCREEN", "POOL")` | `REJECTED:BORROWED_PAPERWORK notice=5 appeals_left=5` | `REJECTED:BORROWED_PAPERWORK…` | pass | 13468010 | 172 bytes | 25 | `SL59CRgWsiulyFvxVeIAmOmvu5OVAT9dDIi+ye9RkJo=` |
| 14 | (query) | qeval | `PoolSize(grass) after wrong appeals` | `(2 int)` | `(2 int)` | pass | - | - | - | - |
| 15 | Alice | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v2.Appeal("grass", "FORM-HAIL-4", "OUTSIDE", "POOL")` | `APPROVED:B404-V2-GRASS-1 notice=6` | `APPROVED:B404-V2-GRASS-…` | pass | 15823599 | 5987 bytes | 27 | `M0ZKFwDvdeo9A+vwyNn4FkLqYH1ZldtO33rAgKI16SY=` |
| 16 | (query) | qeval | `PoolSize(grass) after the approval` | `(1 int)` | `(1 int)` | pass | - | - | - | - |
| 17 | Alice | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v2.Appeal("grass", "FORM-HAIL-4", "OUTSIDE", "POOL")` | `ALREADY_ISSUED:B404-V2-GRASS-1` | `ALREADY_ISSUED:B404-V2-GRASS-1…` | pass | 6373228 | 0 bytes | 29 | `m2ESpKq5KvtVL3AEALvG+EaEQk6voJvGX3XBJhRUF90=` |
| 18 | Alice | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v2.ReopenFile("grass")` | `ALREADY_ISSUED:B404-V2-GRASS-1` | `ALREADY_ISSUED:B404-V2-GRASS-1…` | pass | 6011274 | 0 bytes | 31 | `UtAjA2hFb/L+iV2hd6vY+NVLFt/JDqpZ4hZritYDVEM=` |
| 19 | Alice | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/grassclub/v2.EnterClub()` | `WELCOME` | `WELCOME…` | pass | 9984155 | 11143 bytes | 33 | `SxR/LZwWuZ0q1AhD5E3QRe2yoV8b5PSE5fPkTr2fxFM=` |
| 20 | Bob | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/grassclub/v2.EnterClub()` | `DENIED:GRASS_PERMIT_REQUIRED` | `DENIED:GRASS_PERMIT_REQUIRED…` | pass | 7617425 | 0 bytes | 35 | `fwZmHssl85j72yGSrTucmaYbZrZx7Clo5NAZcy6+ciw=` |
| 21 | Alice | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v2.OfferPoolWitness("grass", "1")` | `OFFERED permit=grass count=1 active=1 pool=2` | `OFFERED permit=grass count=1 active=1…` | pass | 9747113 | 828 bytes | 37 | `0YlEC1rPNDezZJJTiiVBdFJbMqB8KAa+pmHvdfAxdOE=` |
| 22 | Bob | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v2.Appeal("grass", "FORM-SOLSTIC…", "OFF-SCREEN", "POOL")` | `APPROVED:B404-V2-GRASS-2 notice=7` | `APPROVED:B404-V2-GRASS-…` | pass | 16980226 | 381 bytes | 39 | `8cJRoumrrodfX0NFyzznkJRVyrdv/ivVCuJoMCD6cnk=` |
| 23 | Bob | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/grassclub/v2.EnterClub()` | `WELCOME` | `WELCOME…` | pass | 10868689 | 617 bytes | 41 | `MwVx9eGEdJbdCaDFwF4Dg7uy72Ti3Tes6t/jEFaXhco=` |
| 24 | Bob | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v2.RevokePoolWitness("grass")` | `REVOKED count=1` | `REVOKED count=…` | pass | 9466410 | -5444 bytes | 43 | `UdIxdozalEkxjZySIycDutuzcU3Fv37bovQyWfyqtiY=` |
| 25 | Charlie | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v2.Apply("opinion")` | `REJECTED:PRIOR_REJECTION_REQUIRED notice=8 case=O-5692-9049 appeals_left=8` | `REJECTED:PRIOR_REJECTION_REQUIRED…` | pass | 11222270 | 2714 bytes | 45 | `j+P5Nir4hlOclujW+GxFQsMHqwvb2qI5pjPoqn0ax7M=` |
| 26 | Alice | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v2.Apply("opinion")` | `REJECTED:PRIOR_REJECTION_REQUIRED notice=9 case=O-3928-5579 appeals_left=8` | `REJECTED:PRIOR_REJECTION_REQUIRED…` | pass | 11003398 | 2714 bytes | 47 | `PbXp7WVlNNTSPdFUAyeEgni6I+72rmsi+c8G6XCnTRk=` |
| 27 | Alice | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v2.AuthorizeWitness("opinion", "g1ekg57d3let…")` | `AUTHORIZED permit=opinion applicant=g1ekg57d3letc7vs922m9u7plpyxnar93p6v7xdr slots_left=19` | `AUTHORIZED permit=opinion…` | pass | 9294344 | 877 bytes | 49 | `n9ps6sn9xZ17IHiFgPOUedgQNheEG4n13nhVf5Z0cFA=` |
| 28 | Charlie | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v2.Appeal("opinion", "FORM-RATIO", "ARGUABLE", "g1g4kg8ckvp6…")` | `REJECTED:UNCORRECTED_TEXT notice=10 appeals_left=7` | `REJECTED:UNCORRECTED_TEXT…` | pass | 12754509 | 211 bytes | 51 | `Rt+1NeJ+Q9OMNsXmQme3MKmBygcDJfen5H2Ny1n36LQ=` |
| 29 | Charlie | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v2.Appeal("opinion", "FORM-RATIO", "HELD-STRONGL…", "g1g4kg8ckvp6…")` | `APPROVED:B404-V2-OPINION-1 notice=11` | `APPROVED:B404-V2-OPINION-…` | pass | 16110730 | 847 bytes | 53 | `AIKWo5G5ow5XrFJW/ZnVCd+iJrrRfv6pLgb0bNmSJvE=` |
| 30 | Charlie | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v2.ReopenFile("grass")` | `ERROR:NOT_APPLIED` | `ERROR:NOT_APPLIED…` | pass | 5687726 | 0 bytes | 55 | `IDSrc6qXCrs+4BbBoNXA4wFk9t5BYm45GI6Rgr9AP8E=` |
| 31 | Bob | run | `run: bureau.Apply(forms)` | `REJECTED:PRIOR_REJECTION_REQUIRED notice=12 case=F-8264-9119 appeals_left=8` | `REJECTED:PRIOR_REJECTION_REQUIRED…` | pass | 16126908 | 2710 bytes | 57 | `mJR470Yaj5evX3vB6b51mBoKw7ctHJK8ri0neF9CO5o=` |
| 32 | Charlie | run | `run: club.EnterClub()` | `DENIED:GRASS_PERMIT_REQUIRED` | `DENIED:GRASS_PERMIT_REQUIRED…` | pass | 11773143 | 0 bytes | 59 | `HL1rxidD16XTTNTy/40ImFsUVhZTsh0nAbIb86YeGEY=` |
| 33 | Alice | run | `run: club.EnterClub()` | `WELCOME` | `WELCOME…` | pass | 12203183 | 0 bytes | 61 | `Wyu5VlpvF2wW8xN7uVv+QVrU3kpGNnZ8vYQnejci/hY=` |
| 34 | (query) | qeval | `HasPermit(alice, grass)` | `(true bool)` | `true` | pass | - | - | - | - |
| 35 | (query) | qeval | `HasPermit(bob, grass)` | `(true bool)` | `true` | pass | - | - | - | - |
| 36 | (query) | qeval | `HasPermit(charlie, grass)` | `(false bool)` | `false` | pass | - | - | - | - |
| 37 | (query) | qeval | `HasPermit(charlie, opinion)` | `(true bool)` | `true` | pass | - | - | - | - |
| 38 | (query) | qeval | `HasPermit(alice, opinion)` | `(false bool)` | `false` | pass | - | - | - | - |
| 39 | (query) | qeval | `GetCredentialHolder(B404-V2-GRASS-1)` | `("g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx" string)` | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx` | pass | - | - | - | - |
| 40 | (query) | qeval | `GetCredentialHolder(B404-V2-GRASS-2)` | `("g1uljcy8lxv63q83pxzep52467mgc943hjmrlums" string)` | `g1uljcy8lxv63q83pxzep52467mgc943hjmrlums` | pass | - | - | - | - |
| 41 | (query) | qeval | `GetCredentialHolder(B404-V2-OPINION-1)` | `("g1ekg57d3letc7vs922m9u7plpyxnar93p6v7xdr" string)` | `g1ekg57d3letc7vs922m9u7plpyxnar93p6v7xdr` | pass | - | - | - | - |
| 42 | (query) | qeval | `GetApplicationStatus(charlie, grass)` | `("NOT_APPLIED" string)` | `NOT_APPLIED` | pass | - | - | - | - |
| 43 | (query) | qeval | `GetApplicationStatus(alice, opinion)` | `("REJECTED" string)` | `REJECTED` | pass | - | - | - | - |
| 44 | (query) | qeval | `club.IsMember(alice)` | `(true bool)` | `true` | pass | - | - | - | - |
| 45 | (query) | qeval | `club.IsMember(bob)` | `(true bool)` | `true` | pass | - | - | - | - |
| 46 | (query) | qeval | `club.IsMember(charlie)` | `(false bool)` | `false` | pass | - | - | - | - |
| 47 | (query) | qrender | `v2:verify/B404-V2-GRASS-1` | contains | `Holder:     g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx` | pass | - | - | - | - |
| 48 | (query) | qrender | `v2:verify/B404-V2-GRASS-1` | contains | `(a stranger from the Witness Pool)` | pass | - | - | - | - |
| 49 | (query) | qrender | `v2:verify/B404-V2-GRASS-2` | contains | `Clean:      yes` | pass | - | - | - | - |
| 50 | (query) | qrender | `v2:verify/B404-V2-OPINION-1` | contains | `Witness:    g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx` | pass | - | - | - | - |
| 51 | (query) | qrender | `v2:verify/B404-V2-GRASS-999999` | contains | `Status: NOT FOUND` | pass | - | - | - | - |
| 52 | (query) | qrender | `v2:share/B404-V2-GRASS-1` | contains | `https://x.com/intent/post?text=` | pass | - | - | - | - |
| 53 | (query) | qrender | `v2:notice/1` | contains | `Your Case Reference is `G-3143-3575`` | pass | - | - | - | - |
| 54 | (query) | qrender | `v2:citizen/g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx` | contains | ``G-3143-3575`` | pass | - | - | - | - |
| 55 | (query) | qrender | `v2:laws/grass` | contains | `**Schedule B** (Forms, Winter Filing Season)` | pass | - | - | - | - |
| 56 | (query) | qrender | `v2:laws` | absent | `FORM-RATIO` | pass | - | - | - | - |
| 57 | (query) | qrender | `v2:laws` | absent | `HELD-STRONGLY` | pass | - | - | - | - |
| 58 | (query) | qrender | `v2:laws/opinion` | absent | `FORM-RATIO` | pass | - | - | - | - |
| 59 | (query) | qrender | `v2:laws/opinion` | absent | `HELD-STRONGLY` | pass | - | - | - | - |
| 60 | (query) | qrender | `v2:gazette` | absent | `FORM-RATIO` | pass | - | - | - | - |
| 61 | (query) | qrender | `v2:gazette` | absent | `HELD-STRONGLY` | pass | - | - | - | - |
| 62 | (query) | qrender | `v2:gazette` | contains | `definitions.gno` | pass | - | - | - | - |
| 63 | (query) | qrender | `v2:pool` | contains | `# The Witness Pool` | pass | - | - | - | - |
| 64 | (query) | qrender | `v2:records` | contains | `B404-V2-GRASS-1` | pass | - | - | - | - |
| 65 | (query) | qrender | `v2:start` | contains | `# Start here` | pass | - | - | - | - |
| 66 | (query) | qrender | `v2:` | contains | `Permission denied. Find the loophole.` | pass | - | - | - | - |
| 67 | (query) | qrender | `v2:` | contains | `\| Licensed Citizen \|` | pass | - | - | - | - |

Note: Alice: case G-3143-3575 -> `FORM-HAIL-4` / `OUTSIDE`. Bob: case G-9730-0606 -> `FORM-SOLSTICE-10` / `OFF-SCREEN`.

Note: Charlie: opinion case O-5692-9049 -> `FORM-RATIO` / `HELD-STRONGLY` (D-2 as printed would give `ARGUABLE`).

**Result: all 67 checks passed.**
