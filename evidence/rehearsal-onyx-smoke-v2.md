# Bureau 404 v2 smoke test

Answers are solved from each signer's Case Reference and `schedules.gno` as deployed (`vm/qfile`), as a player would. The grass Witness Pool held 0 offers at the start.

- Date (UTC): 20261205T161312Z
- Chain ID: `dev`
- RPC: `127.0.0.1:26657`
- Bureau: `gno.land/r/g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/bureau404/v2`
- Grass Club: `gno.land/r/g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/grassclub/v2`
- Alice: `g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj`
- Bob: `g1ehm44tqv6e8a2xwy764lvcry2ua2ul0sanzvrw`
- Charlie: `g1lx30h5xcgzta8etkhwl7uc33nyel3uxymnmzgq`
- Gas wanted / fee per tx: 50000000 / 50000ugnot

| # | Signer | Message | Call | Result | Expected | Check | Gas used | Storage delta | Height | Tx hash |
|---:|---|---|---|---|---|---|---:|---:|---:|---|
| 1 | Alice | call | `g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/bureau404/v2.Apply("grass")` | `REJECTED:PRIOR_REJECTION_REQUIRED notice=1 case=G-6017-6611 appeals_left=8` | `REJECTED:PRIOR_REJECTION_REQUIRED…` | pass | 10183272 | 13307 bytes | 32 | `N6AvwWO9zKaCjFTImfHUrgnSJsFZVdzSrQnxUxiP5+s=` |
| 2 | Bob | call | `g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/bureau404/v2.Apply("grass")` | `REJECTED:PRIOR_REJECTION_REQUIRED notice=2 case=G-7466-1605 appeals_left=8` | `REJECTED:PRIOR_REJECTION_REQUIRED…` | pass | 11165727 | 2770 bytes | 33 | `FLI394C55NV0A07E6yU9M0gZ/noix8+YGyRrGXRaQBk=` |
| 3 | (query) | qeval | `GetCaseRef(alice, grass)` | `("G-6017-6611" string)` | `G-6017-6611` | pass | - | - | - | - |
| 4 | (query) | qeval | `GetCaseRef(bob, grass)` | `("G-7466-1605" string)` | `G-7466-1605` | pass | - | - | - | - |
| 5 | Charlie | call | `g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/grassclub/v2.EnterClub()` | `DENIED:GRASS_PERMIT_REQUIRED` | `DENIED:GRASS_PERMIT_REQUIRED…` | pass | 7277579 | 0 bytes | 34 | `v5UcmGNBnB/krs0bYU/1gvgWEJTuSI0INUBh8Dn5UP4=` |
| 6 | Alice | call | `g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/bureau404/v2.Appeal("grass", "FORM-DRIZZLE…", "OUTDOORS", "POOL")` | `ERROR:POOL_EMPTY` | `ERROR:POOL_EMPTY…` | pass | 7397098 | 0 bytes | 35 | `JBNRSWqtDrUg3IM7Ro4X6Ska9232f6xdXRLx9JiKq94=` |
| 7 | (query) | qeval | `GetAppealsRemaining(alice, grass)` | `(8 int)` | `(8 int)` | pass | - | - | - | - |
| 8 | Bob | call | `g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/bureau404/v2.OfferPoolWitness("grass", "2")` | `OFFERED permit=grass count=2 active=2 pool=2` | `OFFERED permit=grass count=2 active=2…` | pass | 9602195 | 5927 bytes | 36 | `1dgGLTo/VJM0zELdAbKL0RdhT6kdm+cXiGqfadjU6ig=` |
| 9 | Charlie | call | `g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/bureau404/v2.OfferPoolWitness("grass", "1")` | `ERROR:WITNESS_NOT_REJECTED` | `ERROR:WITNESS_NOT_REJECTED…` | pass | 5748758 | 0 bytes | 37 | `t6CpY9g4zroRqbBVUJYV7lWd51fhjwhaVzGRl1BElYA=` |
| 10 | (query) | qeval | `PreviewAppeal(alice, wrong answers, POOL)` | `("READY_TO_FILE appeals_left_after=7" string)` | `READY_TO_FILE` | pass | - | - | - | - |
| 11 | Alice | call | `g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/bureau404/v2.Appeal("grass", "FORM-WRONG", "OUTDOORS", "POOL")` | `REJECTED:WRONG_FORM notice=3 appeals_left=7` | `REJECTED:WRONG_FORM…` | pass | 13408356 | 182 bytes | 38 | `ZuyGGb27iJXmwmI8usP2WMo3Ue3ncacehRT+RPSJGak=` |
| 12 | Alice | call | `g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/bureau404/v2.Appeal("grass", "FORM-E-404", "OUTDOORS", "POOL")` | `REJECTED:SUPERSEDED_FORM notice=4 appeals_left=6` | `REJECTED:SUPERSEDED_FORM…` | pass | 13249818 | 170 bytes | 39 | `cdDXxAOygyP4YjIZQ5cF/DAQqPIN1eZ7AVhy7hRatRQ=` |
| 13 | Alice | call | `g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/bureau404/v2.Appeal("grass", "FORM-FOG-8", "IN-A-FIELD", "POOL")` | `REJECTED:BORROWED_PAPERWORK notice=5 appeals_left=5` | `REJECTED:BORROWED_PAPERWORK…` | pass | 13431152 | 173 bytes | 40 | `SQ5HmusNNm9413mOJ4330a5XS5gQNodFHcBvSBJETi8=` |
| 14 | (query) | qeval | `PoolSize(grass) after wrong appeals` | `(2 int)` | `(2 int)` | pass | - | - | - | - |
| 15 | Alice | call | `g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/bureau404/v2.Appeal("grass", "FORM-DRIZZLE…", "OUTDOORS", "POOL")` | `APPROVED:B404-V2-GRASS-1 notice=6` | `APPROVED:B404-V2-GRASS-…` | pass | 15848462 | 5988 bytes | 41 | `G+j/Lf5MzyuX2wEdhmWd3K74ep+CzveuerihmYQZQAE=` |
| 16 | (query) | qeval | `PoolSize(grass) after the approval` | `(1 int)` | `(1 int)` | pass | - | - | - | - |
| 17 | Alice | call | `g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/bureau404/v2.Appeal("grass", "FORM-DRIZZLE…", "OUTDOORS", "POOL")` | `ALREADY_ISSUED:B404-V2-GRASS-1` | `ALREADY_ISSUED:B404-V2-GRASS-1…` | pass | 6396886 | 0 bytes | 42 | `iDBct000NjBmKQsrgfr7gJnWsQqk2Xyn67nqWIvOBaE=` |
| 18 | Alice | call | `g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/bureau404/v2.ReopenFile("grass")` | `ALREADY_ISSUED:B404-V2-GRASS-1` | `ALREADY_ISSUED:B404-V2-GRASS-1…` | pass | 6011088 | 0 bytes | 43 | `gEyBjmTFMeOSbG2I09yMdIBXVmzIeSUjPQ0mvjLphns=` |
| 19 | Alice | call | `g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/grassclub/v2.EnterClub()` | `WELCOME` | `WELCOME…` | pass | 9997258 | 11143 bytes | 44 | `jv80Lx0ysQJf44GQkxROF/qKI38l7V41+Ne5tl2mP0E=` |
| 20 | Bob | call | `g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/grassclub/v2.EnterClub()` | `DENIED:GRASS_PERMIT_REQUIRED` | `DENIED:GRASS_PERMIT_REQUIRED…` | pass | 7615345 | 0 bytes | 45 | `CiaDdGM7UmN5KfWZmpcm37wNrYdGaU94GiEsOiq9JYQ=` |
| 21 | Alice | call | `g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/bureau404/v2.OfferPoolWitness("grass", "1")` | `OFFERED permit=grass count=1 active=1 pool=2` | `OFFERED permit=grass count=1 active=1…` | pass | 9746958 | 828 bytes | 46 | `yC6wDlZwk9CsV/7aGCwRvaZ5RSbmjHDp5DJufi5dag0=` |
| 22 | Bob | call | `g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/bureau404/v2.Appeal("grass", "FORM-FOG-8", "IN-A-FIELD", "POOL")` | `APPROVED:B404-V2-GRASS-2 notice=7` | `APPROVED:B404-V2-GRASS-…` | pass | 16944521 | 381 bytes | 47 | `6EtHUHO160lhwNaf2jWE1WJki8DKdqod5bpckKwqyzw=` |
| 23 | Bob | call | `g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/grassclub/v2.EnterClub()` | `WELCOME` | `WELCOME…` | pass | 10864746 | 617 bytes | 48 | `fygkqnt8vn7wW1hZCH92erK8Ljr3NcUlSd6/1Nm2L3I=` |
| 24 | Bob | call | `g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/bureau404/v2.RevokePoolWitness("grass")` | `REVOKED count=1` | `REVOKED count=…` | pass | 9466255 | -5444 bytes | 49 | `lkcpETQJrbqJKV5cqpyg4BXdo+cqS7LgNFl4dG6qUys=` |
| 25 | Charlie | call | `g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/bureau404/v2.Apply("opinion")` | `REJECTED:PRIOR_REJECTION_REQUIRED notice=8 case=O-8459-7200 appeals_left=8` | `REJECTED:PRIOR_REJECTION_REQUIRED…` | pass | 11218224 | 2714 bytes | 50 | `hfK5r74YkRp4U7p8ipgW8Kq0O8oHqfJ1LszyPifykqk=` |
| 26 | Alice | call | `g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/bureau404/v2.Apply("opinion")` | `REJECTED:PRIOR_REJECTION_REQUIRED notice=9 case=O-7166-5238 appeals_left=8` | `REJECTED:PRIOR_REJECTION_REQUIRED…` | pass | 11257610 | 2720 bytes | 51 | `aShH4jnl7cHPBvwZjZfUVB0ZhVCHJbvpvI0WcOM1PMY=` |
| 27 | Alice | call | `g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/bureau404/v2.AuthorizeWitness("opinion", "g1lx30h5xcgz…")` | `AUTHORIZED permit=opinion applicant=g1lx30h5xcgzta8etkhwl7uc33nyel3uxymnmzgq slots_left=19` | `AUTHORIZED permit=opinion…` | pass | 9289574 | 871 bytes | 52 | `nSWyHKY6hoKFMz3rVRoF91u4SgeYmaryE8AXlK7wgqs=` |
| 28 | Charlie | call | `g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/bureau404/v2.Appeal("opinion", "FORM-UNPOPUL…", "HELD-STRONGL…", "g19740sj9r5v…")` | `REJECTED:UNCORRECTED_TEXT notice=10 appeals_left=7` | `REJECTED:UNCORRECTED_TEXT…` | pass | 12814863 | 211 bytes | 53 | `EBBIv7QXOdEgnYDldu0tGJmXlbNcWDLKoJrkZkKQOCA=` |
| 29 | Charlie | call | `g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/bureau404/v2.Appeal("opinion", "FORM-UNPOPUL…", "CONTRARIAN", "g19740sj9r5v…")` | `APPROVED:B404-V2-OPINION-1 notice=11` | `APPROVED:B404-V2-OPINION-…` | pass | 16120566 | 847 bytes | 54 | `gEqCA9lJO3MO2y/hR+sjBnQv8CaUfu3VfNMYlYqr3PU=` |
| 30 | Charlie | call | `g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/bureau404/v2.ReopenFile("grass")` | `ERROR:NOT_APPLIED` | `ERROR:NOT_APPLIED…` | pass | 5684716 | 0 bytes | 55 | `KTKa9rYVY3C0Q2Q+gA3IS9HlLauo+tAoj0y8IZ/9ziI=` |
| 31 | (query) | qeval | `HasPermit(alice, grass)` | `(true bool)` | `true` | pass | - | - | - | - |
| 32 | (query) | qeval | `HasPermit(bob, grass)` | `(true bool)` | `true` | pass | - | - | - | - |
| 33 | (query) | qeval | `HasPermit(charlie, grass)` | `(false bool)` | `false` | pass | - | - | - | - |
| 34 | (query) | qeval | `HasPermit(charlie, opinion)` | `(true bool)` | `true` | pass | - | - | - | - |
| 35 | (query) | qeval | `HasPermit(alice, opinion)` | `(false bool)` | `false` | pass | - | - | - | - |
| 36 | (query) | qeval | `GetCredentialHolder(B404-V2-GRASS-1)` | `("g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj" string)` | `g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj` | pass | - | - | - | - |
| 37 | (query) | qeval | `GetCredentialHolder(B404-V2-GRASS-2)` | `("g1ehm44tqv6e8a2xwy764lvcry2ua2ul0sanzvrw" string)` | `g1ehm44tqv6e8a2xwy764lvcry2ua2ul0sanzvrw` | pass | - | - | - | - |
| 38 | (query) | qeval | `GetCredentialHolder(B404-V2-OPINION-1)` | `("g1lx30h5xcgzta8etkhwl7uc33nyel3uxymnmzgq" string)` | `g1lx30h5xcgzta8etkhwl7uc33nyel3uxymnmzgq` | pass | - | - | - | - |
| 39 | (query) | qeval | `GetApplicationStatus(charlie, grass)` | `("NOT_APPLIED" string)` | `NOT_APPLIED` | pass | - | - | - | - |
| 40 | (query) | qeval | `GetApplicationStatus(alice, opinion)` | `("REJECTED" string)` | `REJECTED` | pass | - | - | - | - |
| 41 | (query) | qeval | `club.IsMember(alice)` | `(true bool)` | `true` | pass | - | - | - | - |
| 42 | (query) | qeval | `club.IsMember(bob)` | `(true bool)` | `true` | pass | - | - | - | - |
| 43 | (query) | qeval | `club.IsMember(charlie)` | `(false bool)` | `false` | pass | - | - | - | - |
| 44 | (query) | qrender | `v2:verify/B404-V2-GRASS-1` | contains | `Holder:     g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj` | pass | - | - | - | - |
| 45 | (query) | qrender | `v2:verify/B404-V2-GRASS-1` | contains | `(a stranger from the Witness Pool)` | pass | - | - | - | - |
| 46 | (query) | qrender | `v2:verify/B404-V2-GRASS-2` | contains | `Clean:      yes` | pass | - | - | - | - |
| 47 | (query) | qrender | `v2:verify/B404-V2-OPINION-1` | contains | `Witness:    g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj` | pass | - | - | - | - |
| 48 | (query) | qrender | `v2:verify/B404-V2-GRASS-999999` | contains | `Status: NOT FOUND` | pass | - | - | - | - |
| 49 | (query) | qrender | `v2:share/B404-V2-GRASS-1` | contains | `https://x.com/intent/post?text=` | pass | - | - | - | - |
| 50 | (query) | qrender | `v2:notice/1` | contains | `Your Case Reference is `G-6017-6611`` | pass | - | - | - | - |
| 51 | (query) | qrender | `v2:citizen/g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj` | contains | ``G-6017-6611`` | pass | - | - | - | - |
| 52 | (query) | qrender | `v2:laws/grass` | contains | `**Schedule B** (Forms, Winter Filing Season)` | pass | - | - | - | - |
| 53 | (query) | qrender | `v2:laws` | absent | `FORM-UNPOPULAR` | pass | - | - | - | - |
| 54 | (query) | qrender | `v2:laws` | absent | `CONTRARIAN` | pass | - | - | - | - |
| 55 | (query) | qrender | `v2:laws/opinion` | absent | `FORM-UNPOPULAR` | pass | - | - | - | - |
| 56 | (query) | qrender | `v2:laws/opinion` | absent | `CONTRARIAN` | pass | - | - | - | - |
| 57 | (query) | qrender | `v2:gazette` | absent | `FORM-UNPOPULAR` | pass | - | - | - | - |
| 58 | (query) | qrender | `v2:gazette` | absent | `CONTRARIAN` | pass | - | - | - | - |
| 59 | (query) | qrender | `v2:gazette` | contains | `definitions.gno` | pass | - | - | - | - |
| 60 | (query) | qrender | `v2:pool` | contains | `# The Witness Pool` | pass | - | - | - | - |
| 61 | (query) | qrender | `v2:records` | contains | `B404-V2-GRASS-1` | pass | - | - | - | - |
| 62 | (query) | qrender | `v2:start` | contains | `# Start here` | pass | - | - | - | - |
| 63 | (query) | qrender | `v2:` | contains | `Permission denied. Find the loophole.` | pass | - | - | - | - |
| 64 | (query) | qrender | `v2:` | contains | `\| Licensed Citizen \|` | pass | - | - | - | - |

Note: Alice: case G-6017-6611 -> `FORM-DRIZZLE-7` / `OUTDOORS`. Bob: case G-7466-1605 -> `FORM-FOG-8` / `IN-A-FIELD`.

Note: Charlie: opinion case O-8459-7200 -> `FORM-UNPOPULAR` / `CONTRARIAN` (D-2 as printed would give `HELD-STRONGLY`).

Note: MsgRun steps skipped: this chain's run_submitters param (["g1zxr3654d43jl8lu9yqnre6c9yjhv2j0uert0yd"]) does not list all three signers, so they cannot send MsgRun. The MsgRun path is covered on local chains.

**Result: all 64 checks passed.**
