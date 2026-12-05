# Bureau 404 v2 Witness Pool seeding

- Date (UTC): 20261205T161840Z
- Chain ID: `dev`
- RPC: `127.0.0.1:26657`
- Bureau: `gno.land/r/g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v2`
- Seeders: alice: `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx` bob: `g1uljcy8lxv63q83pxzep52467mgc943hjmrlums` charlie: `g1ekg57d3letc7vs922m9u7plpyxnar93p6v7xdr`
- Offers per seeder and permit: 5
- Gas wanted / fee per tx: 50000000 / 50000ugnot

| # | Signer | Message | Call | Result | Expected | Check | Gas used | Storage delta | Height | Tx hash |
|---:|---|---|---|---|---|---|---:|---:|---:|---|
| 1 | alice | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v2.Apply("grass")` | `ALREADY_ISSUED:B404-V2-GRASS-1` | `REJECTED:PRIOR_REJECTION_REQUIRED… or ALREADY_APPLIED:REJECTED… or ALREADY_ISSUED:…` | pass | 6029514 | 0 bytes | 63 | `nb2Hqhhh5U/L5NzbNhFq8q/DsWMqPda7669IItnSMUo=` |
| 2 | alice | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v2.OfferPoolWitness("grass", "5")` | `OFFERED permit=grass count=5 active=5 pool=5` | `OFFERED permit=grass count=5…` | pass | 10164958 | 7147 bytes | 65 | `7Fx5GWN+wU6PHKKv197zUP+l8Y6yNOvKolKegH7+nCc=` |
| 3 | alice | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v2.Apply("opinion")` | `ALREADY_APPLIED:REJECTED notice=9 case=O-3928-5579 appeals_left=8` | `REJECTED:PRIOR_REJECTION_REQUIRED… or ALREADY_APPLIED:REJECTED… or ALREADY_ISSUED:…` | pass | 6580423 | 0 bytes | 67 | `Ckx2ihKIAsl0VhAHSdQhsIZBWoo4BOqkrG+t4JG6bjc=` |
| 4 | alice | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v2.OfferPoolWitness("opinion", "5")` | `OFFERED permit=opinion count=5 active=5 pool=5` | `OFFERED permit=opinion count=5…` | pass | 10394334 | 3012 bytes | 69 | `/BGd/DzdjOyyz3fUmi04DfmXqKD9kZiiPL7xxw2Sqic=` |
| 5 | alice | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v2.Apply("busy")` | `REJECTED:PRIOR_REJECTION_REQUIRED notice=13 case=B-7106-4665 appeals_left=8` | `REJECTED:PRIOR_REJECTION_REQUIRED… or ALREADY_APPLIED:REJECTED… or ALREADY_ISSUED:…` | pass | 12332667 | 2714 bytes | 71 | `AgflgHTOFLfS84MSFEz52ehy1UCbaFV07eQN1f1hrms=` |
| 6 | alice | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v2.OfferPoolWitness("busy", "5")` | `OFFERED permit=busy count=5 active=5 pool=5` | `OFFERED permit=busy count=5…` | pass | 10430560 | 3006 bytes | 73 | `OjV5gR01naeF2U1kg7DGbjw+JVkOswyyX8adNKkPOC8=` |
| 7 | alice | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v2.Apply("forms")` | `REJECTED:PRIOR_REJECTION_REQUIRED notice=14 case=F-6101-1684 appeals_left=8` | `REJECTED:PRIOR_REJECTION_REQUIRED… or ALREADY_APPLIED:REJECTED… or ALREADY_ISSUED:…` | pass | 12347184 | 2710 bytes | 75 | `qUqN6ozdG/mTPl0JyXeXGkx3c9gAwAS33dN9oPHjpYI=` |
| 8 | alice | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v2.OfferPoolWitness("forms", "5")` | `OFFERED permit=forms count=5 active=5 pool=5` | `OFFERED permit=forms count=5…` | pass | 10485492 | 3006 bytes | 77 | `2y7MwZFc8+P+tczXw5ZQIeZ5he+FAgM9gxy7cVi8FoA=` |
| 9 | bob | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v2.Apply("grass")` | `ALREADY_ISSUED:B404-V2-GRASS-2` | `REJECTED:PRIOR_REJECTION_REQUIRED… or ALREADY_APPLIED:REJECTED… or ALREADY_ISSUED:…` | pass | 6034934 | 0 bytes | 79 | `p0LpQQ2d4pUiW2rfJaNnSAeg+iEBxsrXPr1fbTbd91Y=` |
| 10 | bob | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v2.OfferPoolWitness("grass", "5")` | `OFFERED permit=grass count=5 active=5 pool=10` | `OFFERED permit=grass count=5…` | pass | 11942176 | 3078 bytes | 81 | `HYMimZwXcjGJfng5yFBMiqFw9gq7FmNoDGCP3mdgQro=` |
| 11 | bob | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v2.Apply("opinion")` | `REJECTED:PRIOR_REJECTION_REQUIRED notice=15 case=O-5059-6645 appeals_left=8` | `REJECTED:PRIOR_REJECTION_REQUIRED… or ALREADY_APPLIED:REJECTED… or ALREADY_ISSUED:…` | pass | 11077645 | 2714 bytes | 83 | `gN8Lcssku5oUzhDvLQIZBuwhp7LnzSfuJO5Tnr0elWw=` |
| 12 | bob | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v2.OfferPoolWitness("opinion", "5")` | `OFFERED permit=opinion count=5 active=5 pool=10` | `OFFERED permit=opinion count=5…` | pass | 11516504 | 3006 bytes | 85 | `KVhvPfkDHCfmTg6kKuw61jcYjqgC1O3mN6dHi7PhGcc=` |
| 13 | bob | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v2.Apply("busy")` | `REJECTED:PRIOR_REJECTION_REQUIRED notice=16 case=B-9826-0335 appeals_left=8` | `REJECTED:PRIOR_REJECTION_REQUIRED… or ALREADY_APPLIED:REJECTED… or ALREADY_ISSUED:…` | pass | 12890372 | 2708 bytes | 87 | `md+6icxOtr0Xw625rcHCup7pcqXHIglCMtYWBkMSDvk=` |
| 14 | bob | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v2.OfferPoolWitness("busy", "5")` | `OFFERED permit=busy count=5 active=5 pool=10` | `OFFERED permit=busy count=5…` | pass | 14196442 | 12717 bytes | 89 | `Sd9U7K4PVhC/MQPgLE85Wsgd2HjWzAAQd1UGM7zdMTo=` |
| 15 | bob | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v2.Apply("forms")` | `ALREADY_APPLIED:REJECTED notice=12 case=F-8264-9119 appeals_left=8` | `REJECTED:PRIOR_REJECTION_REQUIRED… or ALREADY_APPLIED:REJECTED… or ALREADY_ISSUED:…` | pass | 6596346 | 0 bytes | 91 | `Ik+dkhhQC/1ToOjVFM+RfWYoL3IsNlQrbeDms71tTQg=` |
| 16 | bob | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v2.OfferPoolWitness("forms", "5")` | `OFFERED permit=forms count=5 active=5 pool=10` | `OFFERED permit=forms count=5…` | pass | 11171688 | 3048 bytes | 93 | `vrJlWGuC7HOa5y3/izqJ3y/dphva+mnx62znd4KR7Ug=` |
| 17 | charlie | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v2.Apply("grass")` | `REJECTED:PRIOR_REJECTION_REQUIRED notice=17 case=G-4107-2092 appeals_left=8` | `REJECTED:PRIOR_REJECTION_REQUIRED… or ALREADY_APPLIED:REJECTED… or ALREADY_ISSUED:…` | pass | 12425428 | 2710 bytes | 95 | `XPe4AN5vbIJR3MyC/K43vT7ttlWnV2yPIC70e+bneR4=` |
| 18 | charlie | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v2.OfferPoolWitness("grass", "5")` | `OFFERED permit=grass count=5 active=5 pool=15` | `OFFERED permit=grass count=5…` | pass | 11802101 | 2918 bytes | 97 | `4xDY/iYAok3shaS1nH+mhaviOL2J9bT0D8VNtYnFNFg=` |
| 19 | charlie | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v2.Apply("opinion")` | `ALREADY_ISSUED:B404-V2-OPINION-1` | `REJECTED:PRIOR_REJECTION_REQUIRED… or ALREADY_APPLIED:REJECTED… or ALREADY_ISSUED:…` | pass | 6054432 | 0 bytes | 99 | `dtCtZpsXwyvboZqmYo/KemTASusG1h8sWwlpdnozs2c=` |
| 20 | charlie | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v2.OfferPoolWitness("opinion", "5")` | `OFFERED permit=opinion count=5 active=5 pool=15` | `OFFERED permit=opinion count=5…` | pass | 13181415 | 3048 bytes | 101 | `ybFQ4haFshXBQgxdgs8CB6499yuBRnC51GF2fLouBz4=` |
| 21 | charlie | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v2.Apply("busy")` | `REJECTED:PRIOR_REJECTION_REQUIRED notice=18 case=B-7263-9798 appeals_left=8` | `REJECTED:PRIOR_REJECTION_REQUIRED… or ALREADY_APPLIED:REJECTED… or ALREADY_ISSUED:…` | pass | 13741868 | 2710 bytes | 103 | `9FgAUxuBw44AZ/7lKhyb4A6hb9zRJNuIdq066avdSUo=` |
| 22 | charlie | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v2.OfferPoolWitness("busy", "5")` | `OFFERED permit=busy count=5 active=5 pool=15` | `OFFERED permit=busy count=5…` | pass | 14572976 | 8008 bytes | 105 | `nWjZsGaGw6JEp+KPxZQwlcQIPK4HVnXQe6aDlItj4rA=` |
| 23 | charlie | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v2.Apply("forms")` | `REJECTED:PRIOR_REJECTION_REQUIRED notice=19 case=F-2917-3992 appeals_left=8` | `REJECTED:PRIOR_REJECTION_REQUIRED… or ALREADY_APPLIED:REJECTED… or ALREADY_ISSUED:…` | pass | 13243346 | 2712 bytes | 107 | `+jQvkY2eD7lKMzWuGRwxM71s6UVS1J8K/oSon3Y7xWI=` |
| 24 | charlie | call | `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v2.OfferPoolWitness("forms", "5")` | `OFFERED permit=forms count=5 active=5 pool=15` | `OFFERED permit=forms count=5…` | pass | 11196392 | 3030 bytes | 109 | `InQW9rz9tjVHYJZXBEFuvVm5aQij5Zo/S0zos376hlU=` |

Note: Pool for grass before seeding: 0 open offers.

Note: Pool for opinion before seeding: 0 open offers.

Note: Pool for busy before seeding: 0 open offers.

Note: Pool for forms before seeding: 0 open offers.

Note: Pool for grass after seeding: 15 open offers.

Note: Pool for opinion after seeding: 15 open offers.

Note: Pool for busy after seeding: 15 open offers.

Note: Pool for forms after seeding: 15 open offers.

**Result: all 24 checks passed.**
