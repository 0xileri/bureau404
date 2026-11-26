# Demo video script (75 to 100 seconds)

Record the real deployed testnet system, with real signatures. Do not record a
local chain for the submission video, and do not fake any screen. Cutting out
signing waits is fine. Never show a mnemonic, password, or recovery screen;
addresses are public and fine to show.

Before recording: deploy (see `deployment.md`), fund three keys, and open
these tabs (replace `<gnoweb>` with the testnet's gnoweb host and `<ns>` with
the deployer address):

1. `https://<gnoweb>/r/<ns>/bureau404/v1`
2. `https://<gnoweb>/r/<ns>/bureau404/v1:laws`
3. `https://<gnoweb>/r/<ns>/grassclub/v1`
4. A terminal with the three keys, `CHAINID`, `REMOTE`, `B=gno.land/r/<ns>/bureau404/v1`, `C=gno.land/r/<ns>/grassclub/v1`.

| Time | Screen | Narration |
|---|---|---|
| 0 to 8 s | Bureau home | "This is a government that won't let you touch grass." |
| 8 to 20 s | Alice clicks Apply on the permit page (or runs the `Apply` command); show `REJECTED:PRIOR_REJECTION_REQUIRED`, then open the notice link | "Every application is rejected. The rejection is a real, signed transaction, and the notice is on chain." |
| 20 to 35 s | Lawbook, then the Source tab on `rules.gno` showing `FORM-404` | "The laws are public. They're the contract's source. You can read exactly how to beat them." |
| 35 to 50 s | Bob applies (rejected), then signs `AuthorizeWitness grass <alice>`; show `AUTHORIZED` | "You need a witness: someone else who was rejected, who explicitly vouches for you." |
| 50 to 65 s | Alice runs `PreviewAppeal` (free), then signs `Appeal grass FORM-404 OUTDOORS <bob>`; show `APPROVED:B404-V1-GRASS-…`, then the `verify/…` page | "Correct form, correct declaration, a consenting witness: the contract approves. No clerk. Anyone can verify it." |
| 65 to 82 s | Charlie signs `EnterClub`: `DENIED:GRASS_PERMIT_REQUIRED`; Alice signs `EnterClub`: `WELCOME`; show the club page and its `HasPermit` snippet | "Other apps can trust it. The Grass Club checks the Bureau on chain, in the same transaction, for whoever signed." |
| 82 to 100 s | Home stats, archive, repository page | "Three departments, open source, live on testnet. Permission denied. Find the loophole." |

Commands for the terminal parts (they are the same calls the smoke test makes):

```sh
gnokey maketx call -pkgpath $B -func Apply -args grass -gas-fee 20000ugnot -gas-wanted 20000000 -chainid $CHAINID -remote $REMOTE alice
gnokey maketx call -pkgpath $B -func Apply -args grass -gas-fee 20000ugnot -gas-wanted 20000000 -chainid $CHAINID -remote $REMOTE bob
gnokey maketx call -pkgpath $B -func AuthorizeWitness -args grass -args <alice address> -gas-fee 20000ugnot -gas-wanted 20000000 -chainid $CHAINID -remote $REMOTE bob
gnokey query vm/qeval -remote $REMOTE -data "$B.PreviewAppeal(\"<alice address>\",\"grass\",\"FORM-404\",\"OUTDOORS\",\"<bob address>\")"
gnokey maketx call -pkgpath $B -func Appeal -args grass -args FORM-404 -args OUTDOORS -args <bob address> -gas-fee 20000ugnot -gas-wanted 20000000 -chainid $CHAINID -remote $REMOTE alice
gnokey maketx call -pkgpath $C -func EnterClub -gas-fee 20000ugnot -gas-wanted 20000000 -chainid $CHAINID -remote $REMOTE charlie
gnokey maketx call -pkgpath $C -func EnterClub -gas-fee 20000ugnot -gas-wanted 20000000 -chainid $CHAINID -remote $REMOTE alice
```

Use fresh keys for the recording (keys that ran the smoke test already have
files and would get `ALREADY_*` answers).
