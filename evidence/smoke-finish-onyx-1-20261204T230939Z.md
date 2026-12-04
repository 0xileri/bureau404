# Bureau 404 smoke test: finishing run

Sends the signatures an earlier smoke-test.sh run with the same keys did not send, then repeats that run's read-only checks. Alice's credential from the earlier run: `B404-V1-GRASS-1`.

- Date (UTC): 20261204T230939Z
- Chain ID: `onyx-1`
- RPC: `https://rpc.onyx.testnets.gno.land:443`
- Bureau: `gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1`
- Grass Club: `gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/grassclub/v1`
- Alice: `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6`
- Bob: `g1dth5r25z8nlskdl27yvd52gvhn6p0vczulh2lg`
- Charlie: `g1g4hd270va52wqcp8cax9nylpmaj4dhxxdxcfs8`
- Gas wanted / fee per tx: 20000000 / 20000ugnot

| # | Signer | Message | Call | Result | Expected | Check | Gas used | Storage delta | Height | Tx hash |
|---:|---|---|---|---|---|---|---:|---:|---:|---|
| 1 | Charlie | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/grassclub/v1.EnterClub()` | `NOT SENT: wrong password, 3 attempts` | `DENIED:GRASS_PERMIT_REQUIRED…` | **FAIL** | - | 0 bytes | - | `-` |
| 2 | Charlie | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1.AuthorizeWitness("grass", "g15qx5d5gj0t…")` | `NOT SENT: wrong password, 3 attempts` | `ERROR:WITNESS_NOT_REJECTED…` | **FAIL** | - | 0 bytes | - | `-` |
| 3 | Alice | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1.AuthorizeWitness("grass", "g1dth5r25z8n…")` | `AUTHORIZED permit=grass applicant=g1dth5r25z8nlskdl27yvd52gvhn6p0vczulh2lg slots_left=19` | `AUTHORIZED…` | pass | 7329406 | 842 bytes | 1629826 | `3RcLAmuhHbnLbjSJy7AC0KOUNdc2Cjg04znrzBegJbI=` |
| 4 | Bob | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1.Appeal("grass", "FORM-404", "OUTDOORS", "g15qx5d5gj0t…")` | `APPROVED:B404-V1-GRASS-2 notice=10` | `APPROVED:B404-V1-GRASS-…` | pass | 10804432 | 797 bytes | 1629829 | `1vkCqNsgq6qYb2FnXHHI3DIaDV95jtrpNP/egZ64LXQ=` |
| 5 | Bob | call | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/grassclub/v1.EnterClub()` | `WELCOME` | `WELCOME…` | pass | 9115124 | 622 bytes | 1629832 | `FTuz9GsWi8mG58KwHXcMid7UXFhSw3aBTXiWEI3ZlPY=` |
| 6 | (query) | qeval | `HasPermit(alice, grass)` | `(true bool)` | `true` | pass | - | - | - | - |
| 7 | (query) | qeval | `HasPermit(bob, grass)` | `(true bool)` | `true` | pass | - | - | - | - |
| 8 | (query) | qeval | `HasPermit(charlie, grass)` | `(false bool)` | `false` | pass | - | - | - | - |
| 9 | (query) | qeval | `HasPermit(alice, opinion)` | `(false bool)` | `false` | pass | - | - | - | - |
| 10 | (query) | qeval | `GetCredentialHolder(B404-V1-GRASS-1)` | `("g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6" string)` | `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6` | pass | - | - | - | - |
| 11 | (query) | qeval | `GetCredentialHolder(B404-V1-GRASS-2)` | `("g1dth5r25z8nlskdl27yvd52gvhn6p0vczulh2lg" string)` | `g1dth5r25z8nlskdl27yvd52gvhn6p0vczulh2lg` | pass | - | - | - | - |
| 12 | (query) | qeval | `GetApplicationStatus(charlie, grass)` | `("NOT_APPLIED" string)` | `NOT_APPLIED` | pass | - | - | - | - |
| 13 | (query) | qeval | `GetApplicationStatus(bob, opinion)` | `("REJECTED" string)` | `REJECTED` | pass | - | - | - | - |
| 14 | (query) | qeval | `club.IsMember(alice)` | `(true bool)` | `true` | pass | - | - | - | - |
| 15 | (query) | qeval | `club.IsMember(bob)` | `(true bool)` | `true` | pass | - | - | - | - |
| 16 | (query) | qeval | `club.IsMember(charlie)` | `(false bool)` | `false` | pass | - | - | - | - |
| 17 | (query) | qrender | `:verify/B404-V1-GRASS-1` | contains | `Holder:     g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6` | pass | - | - | - | - |
| 18 | (query) | qrender | `:verify/B404-V1-GRASS-999999` | contains | `Status: NOT FOUND` | pass | - | - | - | - |
| 19 | (query) | qrender | `:citizen/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6` | contains | `WITNESS_CONSENT_REVOKED` | pass | - | - | - | - |
| 20 | (query) | qrender | `:archive` | contains | `Archive of Notices` | pass | - | - | - | - |
| 21 | (query) | qrender | `:` | contains | `Permission denied. Find the loophole.` | pass | - | - | - | - |

**Result: 2 of 21 checks FAILED.**

## Notes added after the run (2026-12-05)

The table above is the script's output, unchanged.

- Steps 1 and 2 (Charlie): the password for `b404-charlie` was refused three
  times at each, so nothing was sent. After the run Charlie's account
  sequence was still 0 and his balance untouched.
- Steps 3 to 5 were re-read from the Onyx RPC (`/tx?hash=`): heights
  1,629,826, 1,629,829 and 1,629,832, the gas shown above, no error, and the
  results shown above (hex hashes
  `dd170b026ba11db9cb6e3489cbb002d0a39435d7360a3834e339ebcc17a025b2`,
  `d6f902a8db20abaa986f61675c71c8dc321a0d5f798edae934ffde819eb82d74`,
  `153bb3f46b168bc986e7c2b01d770c89ded45c5852c376814d7896108dd994f6`).
  Alice's sequence went from 13 to 14 and Bob's from 9 to 11, and each
  balance fell by exactly the fees and storage deposits listed.

Together with the first run
([`smoke-onyx-1-20261204T220047Z.md`](smoke-onyx-1-20261204T220047Z.md)),
every step of the scenario has now run on Onyx with the expected result,
except Charlie's three signatures (turned away from the club twice, refused
as a witness once), none of which was ever sent. Refusal at the club without
a permit was shown on Onyx by Alice and Bob (first run, steps 5 and 21);
the refused witness is covered by the unit tests and the local runs.
