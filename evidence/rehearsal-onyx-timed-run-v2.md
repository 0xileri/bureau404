# Bureau 404 v2 timed run (one wallet, three signatures)

- Date (UTC): 20261205T161711Z
- Chain ID: `dev`
- RPC: `127.0.0.1:26657`
- Bureau: `gno.land/r/g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/bureau404/v2`
- Grass Club: `gno.land/r/g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/grassclub/v2`
- Player: `g1lereczg7a89xhuexp48vpu499jsnlazfe5hmvm`
- Grass Witness Pool at the start: 15 open offers
- Gas wanted / fee per tx: 50000000 / 50000ugnot
- Storage price (params/vm:p:storage_price): 100ugnot
- Signing: scripted (no typing)

| # | Signer | Message | Call | Result | Expected | Check | Gas used | Storage delta | Height | Tx hash |
|---:|---|---|---|---|---|---|---:|---:|---:|---|
| 1 | Player | call | `g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/bureau404/v2.Apply("grass")` | `REJECTED:PRIOR_REJECTION_REQUIRED notice=20 case=G-4729-9491 appeals_left=8` | `REJECTED:PRIOR_REJECTION_REQUIRED…` | pass | 12452726 | 2710 bytes | 80 | `nwPh7AGZ+ROm/sSzIWIB5AR3aqqwKlbLRArDpaflctc=` |
| 2 | Player | call | `g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/bureau404/v2.Appeal("grass", "FORM-THAW-0", "OFF-SCREEN", "POOL")` | `APPROVED:B404-V2-GRASS-3 notice=21` | `APPROVED:B404-V2-GRASS-…` | pass | 20669152 | 1958 bytes | 81 | `7eGwShLZb9ZK7C+kOw1UjgxQiq+2/VUdPxb8azDdr9w=` |
| 3 | Player | call | `g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/grassclub/v2.EnterClub()` | `WELCOME` | `WELCOME…` | pass | 10927674 | 567 bytes | 82 | `2bxrGbobuhxT4FTaZ5JwTtSHtUyPrqmf7MhYy8BJO6g=` |
| 4 | (query) | qeval | `HasPermit(player, grass)` | `(true bool)` | `true` | pass | - | - | - | - |
| 5 | (query) | qrender | `v2:share/B404-V2-GRASS-3` | contains | `https://x.com/intent/post?text=` | pass | - | - | - | - |

Note: Case Reference G-4729-9491; solved form `FORM-THAW-0`, declaration `OFF-SCREEN` (grass, from schedules.gno and the UTC month).

Note: Wall time: Apply 4.599 s, solving 0.131 s, Appeal 4.892 s, EnterClub 4.980 s; **total 14.602 s** from the first signature to WELCOME.

Note: Cost of the three transactions: 44049552 gas used in total, 5235 bytes of storage added (the deposit locked is this times the storage price above), plus the fee offered per transaction (50000ugnot each).

**Result: all 5 checks passed.**
