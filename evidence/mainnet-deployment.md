# Mainnet deployment

## v2 (2026-12-14)

**Status: Bureau v2 and permitcheck are live on gno.land mainnet
(`gnoland-1`). Grass Club v2 is uploaded and waiting in the approval
service's review queue.** The Gnome Tavern rules changed on 2026-12-11
(builds must be on mainnet to be judged), so the same v2 set that runs on Onyx
was deployed to mainnet from the same key. Mainnet runs the `inert` code
submission policy, like Onyx: each upload is parked until the approval service
([gpas.gno.land](https://gpas.gno.land)) enables it, and the storage deposit is
taken then. permitcheck and Bureau v2 were enabled automatically one hour after
their upload; Grass Club v2, a realm that imports another user's realm, went
to the review queue.

The deploy script's own records are
[`deploy-gnoland-1-20261214T163852Z.md`](deploy-gnoland-1-20261214T163852Z.md)
(permitcheck; the Bureau v2 upload in that run was not sent, because its key
password prompt was missed) and
[`deploy-gnoland-1-20261214T174505Z.md`](deploy-gnoland-1-20261214T174505Z.md)
(Bureau v2 and Grass Club v2).

| Item | Value |
|---|---|
| Chain | `gnoland-1`, RPC `https://rpc.gno.land:443`, code submission policy `inert`, storage price 100 ugnot per byte, minimum gas price 1 ugnot per 1,000 gas |
| Deployer | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6`, the address that deployed on Onyx; it received 50 GNOT from the organizers to cover the deployment |
| Source commit | `121fdba005318a8e6e69577f37cab38769596f43`. Its `gno/` tree is identical to `3c618ff`, the Onyx v2 commit |
| Toolchain | gno v1.8.0 (pin `v1.8.0-rc.1`, commit `fc79041f4`), in WSL; `scripts/test.sh`: 120 passed, 0 failed |
| permitcheck upload | tx `bctbotoui6sdsfOEEF7CVeXtmo5tSIxZuiAbkYIbVTQ=` (hex `6dcb5ba2da2e8bab1db1f384105ec255e5ed9a8e6d488c59ba201b91821b5534`), height 2,283,779 (block time 16:39:04 UTC), gas used 20,399,967 of 35,000,000; enabled at 17:39:10 UTC |
| Bureau v2 upload | tx `l3SiAF/4+YZ1mFxL+oN/RxfXB+OLgIbqXB2FYtxpAX8=` (hex `9774a2005ff8f98675985c4bfa837f4717d707e38b8086ea5c1d8562dc69017f`), height 2,284,908 (block time 17:45:12 UTC), gas used 317,481,423 of 500,000,000; enabled at 18:45:19 UTC |
| Grass Club v2 upload | tx `QA3u8Iwhu3+ZgQ8IrytD5M4WJtL1u8n4/W44LPXzVyM=` (hex `400deef08c21bb7f99810f08af2b43e4ce1626d2f5bbc9f8fd6e382cf5f35723`), height 2,287,637 (block time 20:25:05 UTC), gas used 26,555,786 of 55,000,000; "in review queue" on gpas.gno.land at 21:25 UTC and still at the time of writing |
| Storage (`vm/qstorage`) | permitcheck 13,617 bytes (deposit 1,361,700 ugnot), Bureau v2 183,622 bytes (18,362,200 ugnot): exactly the Onyx figures. Grass Club v2: not taken yet (expected 16,661 bytes, 1,666,100 ugnot) |
| Cost so far | 20.31 GNOT: upload fees of 0.035, 0.5 and 0.055 GNOT and deposits of 19.72 GNOT; balance 50 → 29.686 GNOT |
| Source check | `scripts/mainnet.sh onyx.sh source v2`: 19 files on chain, 19 identical to `gno/bureau2`; `source permitcheck`: 2 of 2 identical |
| Public pages | <https://gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v2>, <https://gno.land/p/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/permitcheck>, <https://gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/grassclub/v2> (once enabled) |

Gas differs from the Onyx uploads by at most 124 per package (permitcheck
20,399,967 against 20,400,897; Bureau v2 317,481,423 against 317,481,299;
Grass Club v2 26,555,786 against 26,555,662).

Witness Pool, 2026-12-14 (22:45 UTC): seeded from the deployer with
`scripts/seed-pool.sh` (`SEEDERS=deployer`, `PERMITS="grass opinion busy forms procrastinate"`,
`COUNT=5`). All 10 checks passed: one `Apply` (a first rejection) and one
`OfferPoolWitness` per department; `PoolSize` is 5 for each of the five open
departments. Report: [`seed-gnoland-1-20261214T224530Z.md`](seed-gnoland-1-20261214T224530Z.md).
It cost 4.89 GNOT (fees and about 2.7 to 3 KB of storage per transaction);
balance 29.686 → 24.801 GNOT.

First game on mainnet, 2026-12-15: our wallet `g183m9sx0emw9nxj40z70hmdcr8uqhp7r9f3jthz` (funded with 3 GNOT from
the deployer) played the Permit to Touch Grass on the website with Adena:
`Apply` (notice 6, case `G-5050-2852`), two appeals rejected for
`BORROWED_PAPERWORK` (notices 7 and 8: a winter form from the wrong row), then
approved with `FORM-SLUSH-6`, `OUTDOORS` and a pool witness (notice 9, block
2,290,812): `B404-V2-GRASS-1`, the first permit issued on mainnet. Four
transactions, 0.99 GNOT. The grass pool went from 5 to 4 offers.
