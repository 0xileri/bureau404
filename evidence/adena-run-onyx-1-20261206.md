# Adena run on Onyx, 2026-12-06

One fresh wallet, signed with the Adena browser wallet by a person, on
`onyx-1`, against Bureau v2 and Grass Club v2. Read back from the public RPC
afterwards (`block`, `block_results`).

- Wallet: `g183m9sx0emw9nxj40z70hmdcr8uqhp7r9f3jthz`
- Case Reference: `G-0802-2321`

| # | Call | Height | Block time (UTC) | Gas used | Reply | Tx hash |
|---:|---|---:|---|---:|---|---|
| 1 | `Apply("grass")` | 1,674,908 | 21:41:14 | 12,962,118 | `REJECTED:PRIOR_REJECTION_REQUIRED notice=22 case=G-0802-2321 appeals_left=8` | `U2df6Mf1H1qbv0sVwE4zhsrnCZeku6U86Z6PejuzGGI=` |
| 2 | `Appeal("grass", ..., "POOL")` | 1,675,240 | 22:01:42 | 21,773,166 | `APPROVED:B404-V2-GRASS-4 notice=23` | `nx+xI307yynICwTZyjvE27rDDG2W4UujYKaXBOevSH0=` |
| 3 | `EnterClub()` | 1,675,244 | 22:01:55 | 11,173,715 | `WELCOME` | `NLq9Ucz8+lcNffpH/fyhtEHX8f+zJaSE5scSePDbYI0=` |

After it, `IsMember` is true and the grass pool went from 14 to 13 offers.

What this run does not show:

- **Not a timed run.** The website was built between steps 1 and 2.
- **Not an unaided solve.** The player was given the two answers before step 2.
- **Which page sent each request** is not recorded on chain. Step 1 was sent
  from the gnoweb page. Before step 2 the wallet was connected to the website.
