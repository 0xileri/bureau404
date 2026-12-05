# Bureau 404 v2 timed run (one wallet, three signatures)

- Date (UTC): 20261205T161011Z
- Chain ID: `dev`
- RPC: `127.0.0.1:26657`
- Bureau: `gno.land/r/g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v2`
- Grass Club: `gno.land/r/g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/grassclub/v2`
- Player: `g1dzkeaswpch4mv5ddashlm3u3emq68zeqs5nr0a`
- Grass Witness Pool at the start: 50 open offers
- Gas wanted / fee per tx: 50000000 / 50000ugnot
- Storage price (params/vm:p:storage_price): 100ugnot
- Signing: scripted (no typing)

| # | Signer | Message | Call | Result | Expected | Check | Gas used | Storage delta | Height | Tx hash |
|---:|---|---|---|---|---|---|---:|---:|---:|---|
| 1 | Player | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v2.Apply("grass")` | `REJECTED:PRIOR_REJECTION_REQUIRED notice=53 case=G-5083-2857 appeals_left=8` | `REJECTED:PRIOR_REJECTION_REQUIRED…` | pass | 17624780 | 2712 bytes | 223 | `+hGScJdUoD4Ab1aMqluh0JtbTqNi+Cq72LhMEPFHs/8=` |
| 2 | Player | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v2.Appeal("grass", "FORM-SLUSH-6", "OUTDOORS", "POOL")` | `APPROVED:B404-V2-GRASS-3 notice=54` | `APPROVED:B404-V2-GRASS-…` | pass | 25294149 | -4868 bytes | 225 | `//XpJPzQfgFu1/0apOWRhX9MCH/Lisa9wUFxjoCKIq0=` |
| 3 | Player | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/grassclub/v2.EnterClub()` | `WELCOME` | `WELCOME…` | pass | 11513815 | 578 bytes | 227 | `KZ0JTLSxixswFYMu8Q+AUtoE80hMmhX7H8S2sbY2aVw=` |
| 4 | (query) | qeval | `HasPermit(player, grass)` | `(true bool)` | `true` | pass | - | - | - | - |
| 5 | (query) | qrender | `v2:share/B404-V2-GRASS-3` | contains | `https://x.com/intent/post?text=` | pass | - | - | - | - |

Note: Case Reference G-5083-2857; solved form `FORM-SLUSH-6`, declaration `OUTDOORS` (grass, from schedules.gno and the UTC month).

Note: Wall time: Apply 0.404 s, solving 0.137 s, Appeal 0.422 s, EnterClub 0.412 s; **total 1.375 s** from the first signature to WELCOME.

Note: Cost of the three transactions: 54432744 gas used in total, -1578 bytes of storage added (the deposit locked is this times the storage price above), plus the fee offered per transaction (50000ugnot each).

**Result: all 5 checks passed.**
