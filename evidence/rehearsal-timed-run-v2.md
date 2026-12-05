# Bureau 404 v2 timed run (one wallet, three signatures)

- Date (UTC): 20261205T161855Z
- Chain ID: `dev`
- RPC: `127.0.0.1:26657`
- Bureau: `gno.land/r/g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v2`
- Grass Club: `gno.land/r/g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/grassclub/v2`
- Player: `g1dzkeaswpch4mv5ddashlm3u3emq68zeqs5nr0a`
- Grass Witness Pool at the start: 15 open offers
- Gas wanted / fee per tx: 50000000 / 50000ugnot
- Storage price (params/vm:p:storage_price): 100ugnot
- Signing: scripted (no typing)

| # | Signer | Message | Call | Result | Expected | Check | Gas used | Storage delta | Height | Tx hash |
|---:|---|---|---|---|---|---|---:|---:|---:|---|
| 1 | Player | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v2.Apply("grass")` | `REJECTED:PRIOR_REJECTION_REQUIRED notice=20 case=G-1020-3736 appeals_left=8` | `REJECTED:PRIOR_REJECTION_REQUIRED…` | pass | 13007325 | 2712 bytes | 111 | `+hGScJdUoD4Ab1aMqluh0JtbTqNi+Cq72LhMEPFHs/8=` |
| 2 | Player | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v2.Appeal("grass", "FORM-SLEET-2", "OUTDOORS", "POOL")` | `APPROVED:B404-V2-GRASS-3 notice=21` | `APPROVED:B404-V2-GRASS-…` | pass | 20730138 | 1961 bytes | 113 | `l2RYowdosiZbtBi+up9ivJN0/lopjP5zIYDBpnqQ/n0=` |
| 3 | Player | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/grassclub/v2.EnterClub()` | `WELCOME` | `WELCOME…` | pass | 11132830 | 578 bytes | 115 | `KZ0JTLSxixswFYMu8Q+AUtoE80hMmhX7H8S2sbY2aVw=` |
| 4 | (query) | qeval | `HasPermit(player, grass)` | `(true bool)` | `true` | pass | - | - | - | - |
| 5 | (query) | qrender | `v2:share/B404-V2-GRASS-3` | contains | `https://x.com/intent/post?text=` | pass | - | - | - | - |

Note: Case Reference G-1020-3736; solved form `FORM-SLEET-2`, declaration `OUTDOORS` (grass, from schedules.gno and the UTC month).

Note: Wall time: Apply 0.480 s, solving 0.135 s, Appeal 0.723 s, EnterClub 0.630 s; **total 1.968 s** from the first signature to WELCOME.

Note: Cost of the three transactions: 44870293 gas used in total, 5251 bytes of storage added (the deposit locked is this times the storage price above), plus the fee offered per transaction (50000ugnot each).

**Result: all 5 checks passed.**
