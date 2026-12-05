# Bureau 404 for judges

Every claim we make, how to check it yourself, and what you should see.
Nothing here asks you to trust a screenshot.

- **v1** is live on the Onyx testnet (`onyx-1`) since 2026-11-29. Its rows
  below carry real transaction hashes from [`evidence/`](evidence/).
- **v2** (witness pool, per-citizen puzzle, a fourth department, the
  `permitcheck` package and Grass Club v2) is built and tested locally but
  **not deployed yet**. Its rows say "fill after deploy" until it is.

Links used below:

- Web (gnoweb): `https://onyx.testnets.gno.land`
- RPC: `https://rpc.onyx.testnets.gno.land:443`. A transaction opens at
  `https://rpc.onyx.testnets.gno.land/tx?hash=0x<hex hash>`.
- Namespace (the deployer's address): `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6`, written `<ns>` below.
- Smoke-test wallets: Alice `g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6`
  (also the deployer), Bob `g1dth5r25z8nlskdl27yvd52gvhn6p0vczulh2lg`.

## Try it in 60 seconds with Adena (v2, fill after deploy)

The v2 links below go live only once v2 is deployed. Until then, the same
loop runs on v1 at
<https://onyx.testnets.gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1>,
with a friend as your witness instead of the pool.

1. **Wallet.** Install [Adena](https://adena.app) and create a wallet. If
   Onyx is not in its network list, add a custom network: chain ID `onyx-1`,
   RPC `https://rpc.onyx.testnets.gno.land:443`.
2. **Faucet.** Get test GNOT at <https://faucet.gno.land> (select the Onyx
   testnet). Test tokens have no value.
3. **Get rejected.** Open the Bureau v2 home page (link: fill after deploy)
   and click **Apply** next to *Permit to Touch Grass*. Adena signs; the
   result is `REJECTED:PRIOR_REJECTION_REQUIRED`. That is progress.
4. **Find your docket.** Open `:citizen/<your address>`. Your file shows a
   docket number for `grass`.
5. **Read the source.** Open the **Source** tab, file `rules.gno`, and find
   THE CLERK'S RECKONING. Your form is Schedule A entry `docket mod 8`; your
   declaration is Schedule B entry `(docket / 8) mod 8`, counting from zero.
6. **Check for free.** In the Actions tab, evaluate
   `PreviewAppeal("<your address>", "grass", "<form>", "<declaration>", "POOL")`.
   You want `WOULD_APPROVE:B404-V2-GRASS-<n> witness=g1...`.
7. **Appeal alone.** Sign `Appeal("grass", "<form>", "<declaration>", "POOL")`.
   `POOL` claims an open public witness offer, pre-seeded by
   `scripts/seed-pool.sh` (the home page shows how many are open). Result:
   `APPROVED:B404-V2-GRASS-<n> notice=<id> witness=g1...`.
8. **Verify.** Open `:verify/B404-V2-GRASS-<n>`: holder, witness, block.
9. **Grass Club.** Open Grass Club v2 (link: fill after deploy) and sign
   `EnterClub`: `WELCOME`, and your row appears in the members table.
10. **Pay it forward.** Sign `OfferPublicWitness("grass")` so the next judge
    gets through.

Wrong answers are not wasted: every rejection notice carries a Clerk's note
that cites the law and gets more helpful with each appeal (8 allowed).

## Claims: v1, live on Onyx

| # | Claim | Check (command or URL) | Expected | Evidence |
|---:|---|---|---|---|
| 1 | The Bureau v1 realm is deployed and live | <https://onyx.testnets.gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1> | Heading "BUREAU 404" and "Permission denied. Find the loophole." | Upload tx [`f5f0d6e1…cff3`](https://rpc.onyx.testnets.gno.land/tx?hash=0xf5f0d6e1fcc2148f73456c6ec6c29020638af77ee9ff9d07a71e60711d6ecff3), height 1,502,190, commit `f3f94f3` |
| 2 | The Grass Club v1 realm is deployed and live | <https://onyx.testnets.gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/grassclub/v1> | Page "The Grass Club", members table | Upload tx [`f58fe78f…912f`](https://rpc.onyx.testnets.gno.land/tx?hash=0xf58fe78fbaf75dc64baa01cb8f697123108907d03d59827c2a908bef6855912f), height 1,502,266 |
| 3 | A first application is always rejected, and the rejection is a committed record | Alice's `Apply("grass")` | `REJECTED:PRIOR_REJECTION_REQUIRED notice=1 appeals_left=8` | tx [`409708ab…8e1c`](https://rpc.onyx.testnets.gno.land/tx?hash=0x409708ab92f95f030b0366e938dd41c73b99b0ed4626b31f907be4375ca28e1c), height 1,628,657 |
| 4 | A wrong form is rejected with its own reason and law | Alice's `Appeal("grass", "FORM-1", "OUTDOORS", "")` | `REJECTED:WRONG_FORM notice=3 appeals_left=7` | tx [`9c6d1797…0804`](https://rpc.onyx.testnets.gno.land/tx?hash=0x9c6d1797e71039b99b11e099d4d9e60c363c6093a692ff4884e0955282c70804), height 1,628,997 |
| 5 | A wrong declaration is rejected with its own reason | Alice's `Appeal("grass", "FORM-404", "INDOORS", "")` | `REJECTED:WRONG_DECLARATION notice=4 appeals_left=6` | tx [`6545d4a0…b829`](https://rpc.onyx.testnets.gno.land/tx?hash=0x6545d4a0883cdcbcbf32ee92f1c126d0708f644bcba6494101a035a32bebb829), height 1,629,005 |
| 6 | Naming a witness who did not consent is not enough | Alice's appeal naming Bob before he signed | `REJECTED:NO_WITNESS_CONSENT notice=5 appeals_left=5` | tx [`88833dcc…49db`](https://rpc.onyx.testnets.gno.land/tx?hash=0x88833dcca2ce2d1a9c06b91083814f01f6fadf7044e57edbab94e5d23acb49db), height 1,629,024 |
| 7 | Consent is explicit and revocable until used | Bob's `AuthorizeWitness`, then `RevokeWitness`, then Alice's appeal | `AUTHORIZED ... slots_left=19`, `REVOKED ...`, then `REJECTED:WITNESS_CONSENT_REVOKED notice=6` | txs [`2fa8a585…ffc1`](https://rpc.onyx.testnets.gno.land/tx?hash=0x2fa8a5859671f58ed0da541aa41e24315df0545bbf708c5d6c2d3ba82243ffc1) (1,629,282), [`18746079…c40b`](https://rpc.onyx.testnets.gno.land/tx?hash=0x18746079ca457da3aea6be8c5741ed8d78d26290ac371359ab4202761e02c40b) (1,629,283), [`217722e9…a617`](https://rpc.onyx.testnets.gno.land/tx?hash=0x217722e9c869be077c18eb1bf647bdbc8f409bf43b183e2cc12427267e1aa617) (1,629,305) |
| 8 | A conforming appeal is approved by the contract itself | Alice's appeal after Bob re-authorized | `APPROVED:B404-V1-GRASS-1 notice=7` | tx [`6db3cfc4…2cbf`](https://rpc.onyx.testnets.gno.land/tx?hash=0x6db3cfc442eac21e28c9fa55876f9acaf2c6627a962a7106f49a7657db7f2cbf), height 1,629,356 |
| 9 | One credential per citizen; a used consent cannot be revoked | Alice appeals again; Bob tries to revoke | `ALREADY_ISSUED:B404-V1-GRASS-1`; `ERROR:CONSENT_ALREADY_USED` | txs [`1175b030…2b5b`](https://rpc.onyx.testnets.gno.land/tx?hash=0x1175b03081eca3585e031e01f59b70646fa7e02071de6f942682a8f7bb712b5b) (1,629,357), [`97e5d5a0…9078`](https://rpc.onyx.testnets.gno.land/tx?hash=0x97e5d5a0f3e415d5b6d8f925823f3668039d0c093aa181a576582734992c9078) (1,629,360) |
| 10 | Another realm recognizes the credential in the same transaction | Alice's `EnterClub()`; Bob's before his permit | `WELCOME`; `DENIED:GRASS_PERMIT_REQUIRED` | txs [`a0d54229…9abc`](https://rpc.onyx.testnets.gno.land/tx?hash=0xa0d5422912a3e7c8312aff8b5e09c90fe2aaeceaa4bef6dfec03ab22798d9abc) (1,629,363), [`2af5751a…64f8`](https://rpc.onyx.testnets.gno.land/tx?hash=0x2af5751aa2e897d290d8e726d1fc94ec85225280f014b476b8006e07616364f8) (1,629,469) |
| 11 | Witnessing is mutual: the approved Alice vouches for Bob | Alice's `AuthorizeWitness` for Bob, Bob's appeal, Bob's `EnterClub()` | `AUTHORIZED ...`, `APPROVED:B404-V1-GRASS-2 notice=10`, `WELCOME` | txs [`dd170b02…25b2`](https://rpc.onyx.testnets.gno.land/tx?hash=0xdd170b026ba11db9cb6e3489cbb002d0a39435d7360a3834e339ebcc17a025b2) (1,629,826), [`d6f902a8…2d74`](https://rpc.onyx.testnets.gno.land/tx?hash=0xd6f902a8db20abaa986f61675c71c8dc321a0d5f798edae934ffde819eb82d74) (1,629,829), [`153bb3f4…94f6`](https://rpc.onyx.testnets.gno.land/tx?hash=0x153bb3f46b168bc986e7c2b01d770c89ded45c5852c376814d7896108dd994f6) (1,629,832) |
| 12 | Credentials are publicly verifiable | <https://onyx.testnets.gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1:verify/B404-V1-GRASS-1> | `Status: VALID`, `Holder: g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6` | Smoke check 37 |
| 13 | Anyone can query the register for free | `gnokey query vm/qeval -remote https://rpc.onyx.testnets.gno.land:443 -data 'gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1.HasPermit("g1dth5r25z8nlskdl27yvd52gvhn6p0vczulh2lg","grass")'` | `(true bool)` | Finishing run, check 7 |
| 14 | Forged IDs are not on file | <https://onyx.testnets.gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1:verify/B404-V1-GRASS-999999> | `Status: NOT FOUND` | Smoke check 38 |
| 15 | Every rejection is in a public archive | <https://onyx.testnets.gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1:archive> | "Archive of Notices", newest first | Smoke check 40 |

Full tables: [`evidence/smoke-onyx-1-20261204T220047Z.md`](evidence/smoke-onyx-1-20261204T220047Z.md)
(32 of 41 checks passed; the notes under it trace all nine failures to
passwords refused before signing, not to the realms) and
[`evidence/smoke-finish-onyx-1-20261204T230939Z.md`](evidence/smoke-finish-onyx-1-20261204T230939Z.md)
(19 of 21; Charlie's two steps were not sent). Deployment record:
[`evidence/testnet-deployment.md`](evidence/testnet-deployment.md).

## Claims: v2, fill after deploy

| # | Claim | Check (command or URL) | Expected | Evidence |
|---:|---|---|---|---|
| 16 | Bureau v2, `permitcheck` and Grass Club v2 are deployed and live | `https://onyx.testnets.gno.land/r/<ns>/bureau404/v2`, `.../p/<ns>/permitcheck`, `.../r/<ns>/grassclub/v2` | Bureau home shows four permits and "Witness pool: N open offers" | fill after deploy |
| 17 | A solo player can be approved through the witness pool | `Appeal("grass", <form>, <declaration>, "POOL")` after `OfferPublicWitness("grass")` by another wallet | `APPROVED:B404-V2-GRASS-<n> notice=<id> witness=<offerer>` | fill after deploy |
| 18 | A pool offer is single-use and cannot be self-claimed | Appeal with `POOL` when only your own offer is open; then when the pool is empty | `REJECTED:SELF_WITNESS`; `REJECTED:WITNESS_POOL_EMPTY` | fill after deploy |
| 19 | Answers differ per citizen and are not printed on any page | `vm/qeval ... GetDocket("<address>","grass")` for two wallets; the `:laws` page | Two different dockets; the lawbook names Schedules A and B but no entry | fill after deploy |
| 20 | Rejections give escalating, law-cited clues | `:notice/<id>` for a citizen's 1st, 3rd and 5th wrong appeals | "Law G-02 requires...", then "file rules.gno ... clause R-2", then "Clerk's pity, clause R-2: your docket is ..." | fill after deploy |
| 21 | The Department of Punctuality's later law wins | Appeal `late` with the L-03 declaration, then with the L-06 one | `REJECTED:WRONG_DECLARATION`, then approval | fill after deploy |
| 22 | Grass Club v2 gates through the `permitcheck` package | `EnterClub()` with and without a v2 grass permit | `WELCOME` / `DENIED:GRASS_PERMIT_REQUIRED` | fill after deploy |

## Claims you can check without a wallet

| # | Claim | Command | Expected | Evidence |
|---:|---|---|---|---|
| 23 | Format, lint and unit tests pass for all five packages | `scripts/test.sh` (Gno `v1.8.0-rc.1`, commit `fc79041f4`) | `ok` for `bureau`, `bureau2`, `grassclub`, `grassclub2`, `permitcheck` | 25, 36, 1, 2 and 1 test functions; CI runs the same script |
| 24 | The pool rules are tested: claim, exhaustion, self-claim, revoke, bounds | `cd gno && gno test -v -run TestP ./bureau2` | `PASS` for P01 to P06 | `gno/bureau2/pool_test.gno` |
| 25 | The puzzle is tested: stable per citizen, citizens differ, right reasons, clue chain solvable from source | `cd gno && gno test -v -run TestZ ./bureau2` | `PASS` for Z01 to Z05 | `gno/bureau2/puzzle_test.gno` |
| 26 | Failed calls change nothing | Tests compare a full state dump before and after every `ERROR:` | `PASS` | `expectUnchanged` in `gno/bureau2/helpers_test.gno` |

## Timed live run (fill after deploy)

One judge-style run on Onyx with a fresh Adena wallet, timed from opening
the home page. Not run yet.

| Step | Elapsed | Result | Tx |
|---|---|---|---|
| Open the Bureau v2 home page | not run yet | | |
| Apply (`grass`) | not run yet | | |
| Read the docket and the Reckoning, PreviewAppeal | not run yet | | |
| Appeal with `POOL` | not run yet | | |
| Verify page | not run yet | | |
| Grass Club v2 `EnterClub` | not run yet | | |

## Known limitations

- v2 is not deployed yet; until it is, only the v1 rows above are live.
- Addresses are not people. One person with two wallets can witness for
  themselves, and the pool makes solo play easy on purpose. Do not use these
  permits where Sybil resistance matters.
- Onyx lets only one address send MsgRun, so on Onyx every action is a
  single call (the MsgRun path is covered on local chains).
- In the v1 smoke test, Charlie's three signatures were never sent (his key's
  password was refused); everything else ran.
- The permits are fiction and confer no rights.
