# Demo video script (75 seconds, v2)

Record the real deployed v2 realms on Onyx, with real signatures. Do not
record a local chain for the submission video and do not fake any screen.
Cutting out signing waits is fine. Never show a mnemonic, password or
recovery screen; addresses are public and fine to show.

The flow is the 60-second judge flow of `DESIGN_V2.md` section 6.1, with a
pay-it-forward ending.

## Before recording

1. v2 is deployed and live (`docs/deployment.md`) and the Witness Pool is
   seeded (`scripts/seed-pool.sh`): the Bureau home page shows open offers
   for `grass`.
2. A fresh wallet in Adena (or a fresh `gnokey` key) with test GNOT from
   <https://faucet.gno.land>. Keys that already played get `ALREADY_*`
   answers.
3. Know the month: from December to February the grass form comes from
   Schedule B (G-06), otherwise from Schedule A (G-02).
4. Open these tabs (`<ns>` is the deployer address):
   1. `https://onyx.testnets.gno.land/r/<ns>/bureau404/v2`
   2. `https://onyx.testnets.gno.land/r/<ns>/bureau404/v2:laws/grass`
   3. `https://onyx.testnets.gno.land/r/<ns>/grassclub/v2`

Adena's result screen does not show the contract's reply. After each signature,
show it on the `:citizen/<address>` page, or record the website
(<https://0xileri.github.io/bureau404/>), which shows it.

The answers depend on the block height of your `Apply`, so they can only be
worked out on camera, after step one. That is the point of the video.

## Shot list

| Time | Screen | Narration |
|---|---|---|
| 0 to 8 s | Bureau home, the Start here box; click **Apply: Permit to Touch Grass**, sign in Adena; show `REJECTED:PRIOR_REJECTION_REQUIRED notice=<n> case=G-xxxx-xxxx` | "This government rejects everyone. That rejection is a real transaction, with a numbered notice." |
| 8 to 18 s | Open the notice: it cites G-01 and prints the Case Reference | "Every citizen gets a Case Reference, and their own answers. The Bureau will not tell you what they are." |
| 18 to 38 s | `:laws/grass`: G-02 (Schedule A, first digit), scroll to G-06 (Winter Filing Season, Schedule B), then §4 Lex Posterior; point at the row for the first digit, then Schedule L for the second | "The law is the source code. G-02 says Schedule A. Read on: G-06 says in winter, Schedule B. And §4 says the later law wins. My first digit picks the form; my second picks the place." |
| 38 to 52 s | Click **Appeal via the Witness Pool**, type the form and the declaration (the link fills neither), sign; show `APPROVED:B404-V2-GRASS-<k> notice=<m>` | "No friend to vouch for me? A stranger in the Witness Pool left a signed, single-use offer. The contract approves. No clerk, no admin." |
| 52 to 62 s | Grass Club v2: sign **EnterClub**, show `WELCOME` and the roster with the Bureau title column | "Other apps trust it. The Grass Club checks the Bureau on chain, in the same transaction, in one line." |
| 62 to 70 s | `:share/B404-V2-GRASS-<k>`: the certificate and the X link | "Anyone can verify it. Copy my answers and you get BORROWED_PAPERWORK." |
| 70 to 75 s | On `:permit/grass`, click **offer 5 witnesses to the pool**, sign; the pool count goes up | "Then you pay it forward. Permission denied. Find the loophole." |

## Commands, if recording with gnokey instead of Adena

```sh
B=gno.land/r/<ns>/bureau404/v2
C=gno.land/r/<ns>/grassclub/v2
R=https://rpc.onyx.testnets.gno.land:443
TX="-gas-fee 50000ugnot -gas-wanted 50000000 -broadcast -chainid onyx-1 -remote $R"

gnokey maketx call -pkgpath $B -func Apply -args grass $TX <key>
gnokey query vm/qeval -remote $R -data "$B.GetCaseRef(\"<address>\",\"grass\")"
gnokey query vm/qeval -remote $R -data "$B.PreviewAppeal(\"<address>\",\"grass\",\"<form>\",\"<declaration>\",\"POOL\")"
gnokey maketx call -pkgpath $B -func Appeal -args grass -args <form> -args <declaration> -args POOL $TX <key>
gnokey maketx call -pkgpath $C -func EnterClub $TX <key>
gnokey maketx call -pkgpath $B -func OfferPoolWitness -args grass -args 5 $TX <key>
```

`-gas-wanted 50000000` is the scripts' default: about twice the most any
player action used in the local rehearsals (25,294,149 gas, an `Appeal` with
`POOL` against full pools; [`evidence/gas-results.md`](../evidence/gas-results.md)).
On Onyx the timed run's three transactions used 12,267,599, 20,998,725 and
10,961,196 gas ([`evidence/timed-run-onyx-1-20261206T144145Z.md`](../evidence/timed-run-onyx-1-20261206T144145Z.md)).
