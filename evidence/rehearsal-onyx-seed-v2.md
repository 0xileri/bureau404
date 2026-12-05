# Bureau 404 v2 Witness Pool seeding

- Date (UTC): 20261205T161512Z
- Chain ID: `dev`
- RPC: `127.0.0.1:26657`
- Bureau: `gno.land/r/g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/bureau404/v2`
- Seeders: deployer: `g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj` bob: `g1ehm44tqv6e8a2xwy764lvcry2ua2ul0sanzvrw` charlie: `g1lx30h5xcgzta8etkhwl7uc33nyel3uxymnmzgq`
- Offers per seeder and permit: 5
- Gas wanted / fee per tx: 50000000 / 50000ugnot

| # | Signer | Message | Call | Result | Expected | Check | Gas used | Storage delta | Height | Tx hash |
|---:|---|---|---|---|---|---|---:|---:|---:|---|
| 1 | deployer | call | `g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/bureau404/v2.Apply("grass")` | `ALREADY_ISSUED:B404-V2-GRASS-1` | `REJECTED:PRIOR_REJECTION_REQUIRED… or ALREADY_APPLIED:REJECTED… or ALREADY_ISSUED:…` | pass | 6025043 | 0 bytes | 56 | `zpqmjjYtHLbSTuYIjVbfdwHZRkb05j8f/elXOYakrug=` |
| 2 | deployer | call | `g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/bureau404/v2.OfferPoolWitness("grass", "5")` | `OFFERED permit=grass count=5 active=5 pool=5` | `OFFERED permit=grass count=5…` | pass | 10158274 | 7147 bytes | 57 | `WFwGeFAoqLEAGXHJVquhJWgt7gBtxBUyLGwvXyoNuUA=` |
| 3 | deployer | call | `g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/bureau404/v2.Apply("opinion")` | `ALREADY_APPLIED:REJECTED notice=9 case=O-7166-5238 appeals_left=8` | `REJECTED:PRIOR_REJECTION_REQUIRED… or ALREADY_APPLIED:REJECTED… or ALREADY_ISSUED:…` | pass | 6572927 | 0 bytes | 58 | `IKTHIP+t3USoKRCjbkrpc4r8jM0rNSHDa/w28ngNMeE=` |
| 4 | deployer | call | `g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/bureau404/v2.OfferPoolWitness("opinion", "5")` | `OFFERED permit=opinion count=5 active=5 pool=5` | `OFFERED permit=opinion count=5…` | pass | 10384625 | 3012 bytes | 59 | `PTgGcdyn71aiAg4YAGg7vsQfGFYBurrDMMIaNDeowU0=` |
| 5 | deployer | call | `g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/bureau404/v2.Apply("busy")` | `REJECTED:PRIOR_REJECTION_REQUIRED notice=12 case=B-7653-1186 appeals_left=8` | `REJECTED:PRIOR_REJECTION_REQUIRED… or ALREADY_APPLIED:REJECTED… or ALREADY_ISSUED:…` | pass | 12067859 | 2708 bytes | 60 | `PeD3yFwuNcC01ApNryZ9jIHd4ZbXCRLAMDuUHDO6Z5w=` |
| 6 | deployer | call | `g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/bureau404/v2.OfferPoolWitness("busy", "5")` | `OFFERED permit=busy count=5 active=5 pool=5` | `OFFERED permit=busy count=5…` | pass | 10424121 | 3006 bytes | 61 | `QVnIQvmO8rUy35j+WgfCVXQSNwWv48O2blCMirqbHfg=` |
| 7 | deployer | call | `g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/bureau404/v2.Apply("forms")` | `REJECTED:PRIOR_REJECTION_REQUIRED notice=13 case=F-3684-5681 appeals_left=8` | `REJECTED:PRIOR_REJECTION_REQUIRED… or ALREADY_APPLIED:REJECTED… or ALREADY_ISSUED:…` | pass | 12082500 | 2710 bytes | 62 | `9jkcJamLy5WmFkOzty/U/IylnT/d+3XNJiVwSarIzrA=` |
| 8 | deployer | call | `g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/bureau404/v2.OfferPoolWitness("forms", "5")` | `OFFERED permit=forms count=5 active=5 pool=5` | `OFFERED permit=forms count=5…` | pass | 10479053 | 3006 bytes | 63 | `lIaYuwB0Am9cwgHHewLK6WR9KTHLWAnx6uvtxcltqKk=` |
| 9 | bob | call | `g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/bureau404/v2.Apply("grass")` | `ALREADY_ISSUED:B404-V2-GRASS-2` | `REJECTED:PRIOR_REJECTION_REQUIRED… or ALREADY_APPLIED:REJECTED… or ALREADY_ISSUED:…` | pass | 6030953 | 0 bytes | 64 | `WUs5tHABvjRA5TYA1O9ISfmUgXtdagXdz2zO/4qnl7o=` |
| 10 | bob | call | `g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/bureau404/v2.OfferPoolWitness("grass", "5")` | `OFFERED permit=grass count=5 active=5 pool=10` | `OFFERED permit=grass count=5…` | pass | 11935982 | 3078 bytes | 65 | `3Byw5az8aDTt3Z43UixpXhVwtWQP9Q1pPFJV58F3A/s=` |
| 11 | bob | call | `g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/bureau404/v2.Apply("opinion")` | `REJECTED:PRIOR_REJECTION_REQUIRED notice=14 case=O-9205-1959 appeals_left=8` | `REJECTED:PRIOR_REJECTION_REQUIRED… or ALREADY_APPLIED:REJECTED… or ALREADY_ISSUED:…` | pass | 11324533 | 2714 bytes | 66 | `/PN0Ykzi5a+pdRVEJ4huC8NQAycfZ6pG6u88KjoMGHA=` |
| 12 | bob | call | `g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/bureau404/v2.OfferPoolWitness("opinion", "5")` | `OFFERED permit=opinion count=5 active=5 pool=10` | `OFFERED permit=opinion count=5…` | pass | 11510065 | 3006 bytes | 67 | `E/VLQ1/9ao2KxcAhnt4cg+vLKjZVuBFXlyyBJ/j22YY=` |
| 13 | bob | call | `g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/bureau404/v2.Apply("busy")` | `REJECTED:PRIOR_REJECTION_REQUIRED notice=15 case=B-1180-1518 appeals_left=8` | `REJECTED:PRIOR_REJECTION_REQUIRED… or ALREADY_APPLIED:REJECTED… or ALREADY_ISSUED:…` | pass | 12619645 | 2708 bytes | 68 | `/wFyKbY7uHFjejxncwqhI2qGfY/KGlAgD2oSYRF7N7o=` |
| 14 | bob | call | `g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/bureau404/v2.OfferPoolWitness("busy", "5")` | `OFFERED permit=busy count=5 active=5 pool=10` | `OFFERED permit=busy count=5…` | pass | 14190003 | 12717 bytes | 69 | `UnmLzyDazOoQlSIaNlUYhNiTuOZ51pmnTKSgfbLCXNU=` |
| 15 | bob | call | `g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/bureau404/v2.Apply("forms")` | `REJECTED:PRIOR_REJECTION_REQUIRED notice=16 case=F-2373-2656 appeals_left=8` | `REJECTED:PRIOR_REJECTION_REQUIRED… or ALREADY_APPLIED:REJECTED… or ALREADY_ISSUED:…` | pass | 12378593 | 2710 bytes | 70 | `hP8D4lMsIOBnFBN/h6R2h3QoP3PdwHHY5rLRT4xXl/s=` |
| 16 | bob | call | `g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/bureau404/v2.OfferPoolWitness("forms", "5")` | `OFFERED permit=forms count=5 active=5 pool=10` | `OFFERED permit=forms count=5…` | pass | 11171399 | 3054 bytes | 71 | `yiDqesuUu2oQbsxE6qo/Zy5tDuMcl79Hgwm7uI6+sQE=` |
| 17 | charlie | call | `g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/bureau404/v2.Apply("grass")` | `REJECTED:PRIOR_REJECTION_REQUIRED notice=17 case=G-8322-4541 appeals_left=8` | `REJECTED:PRIOR_REJECTION_REQUIRED… or ALREADY_APPLIED:REJECTED… or ALREADY_ISSUED:…` | pass | 11917361 | 2710 bytes | 72 | `uBvt4gx2TzBzIaTmb9YmUOVXWkhH/D5zV0P7evdC340=` |
| 18 | charlie | call | `g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/bureau404/v2.OfferPoolWitness("grass", "5")` | `OFFERED permit=grass count=5 active=5 pool=15` | `OFFERED permit=grass count=5…` | pass | 11801701 | 2918 bytes | 73 | `R5bOJb3IRKAtyrmgGFQi2BpWJge3DYjZppA8bqs4JLg=` |
| 19 | charlie | call | `g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/bureau404/v2.Apply("opinion")` | `ALREADY_ISSUED:B404-V2-OPINION-1` | `REJECTED:PRIOR_REJECTION_REQUIRED… or ALREADY_APPLIED:REJECTED… or ALREADY_ISSUED:…` | pass | 6051223 | 0 bytes | 74 | `frjQ9Gpi4YbFXiUbd4vEDm22do7kvvH0WU3McDblIwc=` |
| 20 | charlie | call | `g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/bureau404/v2.OfferPoolWitness("opinion", "5")` | `OFFERED permit=opinion count=5 active=5 pool=15` | `OFFERED permit=opinion count=5…` | pass | 13178237 | 3048 bytes | 75 | `evAkWIe3Dyu2yVZHGXWN2IuFhlMUuxqOJobMPl6Cs+I=` |
| 21 | charlie | call | `g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/bureau404/v2.Apply("busy")` | `REJECTED:PRIOR_REJECTION_REQUIRED notice=18 case=B-4532-6245 appeals_left=8` | `REJECTED:PRIOR_REJECTION_REQUIRED… or ALREADY_APPLIED:REJECTED… or ALREADY_ISSUED:…` | pass | 13173115 | 2708 bytes | 76 | `Y6pU1xDMx8M1aHJfp1f29LsXcAaQRe6MJKKzfLKdhJg=` |
| 22 | charlie | call | `g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/bureau404/v2.OfferPoolWitness("busy", "5")` | `OFFERED permit=busy count=5 active=5 pool=15` | `OFFERED permit=busy count=5…` | pass | 14570044 | 8008 bytes | 77 | `z+QZMxC1eC4FA0yTx6QY/31h+zPjpTSMSy1TzaRMx/E=` |
| 23 | charlie | call | `g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/bureau404/v2.Apply("forms")` | `REJECTED:PRIOR_REJECTION_REQUIRED notice=19 case=F-2109-1318 appeals_left=8` | `REJECTED:PRIOR_REJECTION_REQUIRED… or ALREADY_APPLIED:REJECTED… or ALREADY_ISSUED:…` | pass | 12677835 | 2710 bytes | 78 | `l/7kfbQ6Q30t755S0PHeesdc9f6yueBlJSnOrU7LhZM=` |
| 24 | charlie | call | `g19740sj9r5vfs7aer67gzl5r68yrykel00xc8wj/bureau404/v2.OfferPoolWitness("forms", "5")` | `OFFERED permit=forms count=5 active=5 pool=15` | `OFFERED permit=forms count=5…` | pass | 11196239 | 3030 bytes | 79 | `JsqlbmnuSIdZAUnKhW0KRPfHZrBaqbBMqshxCHS/OrU=` |

Note: Pool for grass before seeding: 0 open offers.

Note: Pool for opinion before seeding: 0 open offers.

Note: Pool for busy before seeding: 0 open offers.

Note: Pool for forms before seeding: 0 open offers.

Note: Pool for grass after seeding: 15 open offers.

Note: Pool for opinion after seeding: 15 open offers.

Note: Pool for busy after seeding: 15 open offers.

Note: Pool for forms after seeding: 15 open offers.

**Result: all 24 checks passed.**
