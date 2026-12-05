# Demo video script (75 seconds, v2)

Record the real deployed v2 realms on Onyx, with real signatures. Do not
record a local chain for the submission video and do not fake any screen.
Cutting out signing waits is fine. Never show a mnemonic, password or
recovery screen; addresses are public and fine to show.

## Before recording

1. v2 is deployed and live (`docs/deployment.md`), and the witness pool is
   seeded (`scripts/seed-pool.sh`): the Bureau home page shows at least one
   open offer for `grass`.
2. A fresh wallet in Adena (or a fresh `gnokey` key) with test GNOT. Keys
   that already played get `ALREADY_*` answers.
3. Work out the answers off camera, without signing anything, so the take
   is clean: `GetDocket("<your address>", "grass")` works before you apply,
   then apply the Clerk's Reckoning from `rules.gno`. (`PreviewAppeal` only
   answers after `Apply`, so it happens on camera.)
4. Open these tabs (`<ns>` is the deployer address):
   1. `https://onyx.testnets.gno.land/r/<ns>/bureau404/v2`
   2. `https://onyx.testnets.gno.land/r/<ns>/bureau404/v2:citizen/<your address>`
   3. the Source tab of the Bureau, file `rules.gno`, scrolled to THE CLERK'S RECKONING
   4. `https://onyx.testnets.gno.land/r/<ns>/grassclub/v2`

## Shot list

| Time | Screen | Narration |
|---|---|---|
| 0 to 10 s | Bureau home, click **Apply** on Permit to Touch Grass, sign in Adena; show `REJECTED:PRIOR_REJECTION_REQUIRED` and open the notice | "This government rejects everyone. That rejection is a real transaction, and the notice is on chain." |
| 10 to 22 s | The notice's Clerk's note, then the citizen file with the docket number | "Every citizen gets a docket number, and their own answers. The website won't tell you what they are." |
| 22 to 38 s | Source tab, `rules.gno`: THE CLERK'S RECKONING and Schedules A and B; point at `docket mod 8` | "The law is the source code. The Clerk's rule is right here: your docket picks your form from Schedule A and your declaration from Schedule B." |
| 38 to 48 s | Actions tab: `PreviewAppeal(... "POOL")` returns `WOULD_APPROVE:B404-V2-GRASS-…` | "Check it for free. No witness of your own? Write POOL: a stranger who was rejected left a signed, single-use offer." |
| 48 to 60 s | Sign `Appeal("grass", form, declaration, "POOL")`; show `APPROVED:B404-V2-GRASS-… witness=g1…`, then the `verify/…` page | "The contract approves. No clerk, no admin. Anyone can verify the certificate." |
| 60 to 70 s | Grass Club v2: sign `EnterClub`, show `WELCOME` and the members table with the `permitcheck` snippet | "Other apps trust it. The Grass Club checks the Bureau on chain, in the same transaction, in one line." |
| 70 to 75 s | Sign `OfferPublicWitness("grass")`; home page pool count goes up | "Then you pay it forward. Permission denied. Find the loophole." |

## Commands, if recording with gnokey instead of Adena

```sh
B=gno.land/r/<ns>/bureau404/v2
C=gno.land/r/<ns>/grassclub/v2
TX="-gas-fee 20000ugnot -gas-wanted 20000000 -chainid onyx-1 -remote https://rpc.onyx.testnets.gno.land:443"

gnokey maketx call -pkgpath $B -func Apply -args grass $TX <key>
gnokey query vm/qeval -remote https://rpc.onyx.testnets.gno.land:443 -data "$B.GetDocket(\"<address>\",\"grass\")"
gnokey query vm/qeval -remote https://rpc.onyx.testnets.gno.land:443 -data "$B.PreviewAppeal(\"<address>\",\"grass\",\"<form>\",\"<declaration>\",\"POOL\")"
gnokey maketx call -pkgpath $B -func Appeal -args grass -args <form> -args <declaration> -args POOL $TX <key>
gnokey maketx call -pkgpath $C -func EnterClub $TX <key>
gnokey maketx call -pkgpath $B -func OfferPublicWitness -args grass $TX <key>
```

The gas figures above are the smoke test's settings, not measurements of
these calls on Onyx; v2 gas on Onyx has not been measured yet.
