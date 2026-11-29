# Submission

**Name:** Bureau 404

**Tagline:** Permission denied. Find the loophole.

**One line:** An onchain bureaucracy you beat by reading its source code.

**Short description:** Bureau 404 is a fictional onchain government where
players apply for absurd permits, discover loopholes in publicly readable
laws, and recruit rejected strangers to co-sign their appeals. Gno realms
enforce the rules, record every rejection and issue verifiable,
nontransferable fictional credentials that other applications can recognize.

**Category:** Gaming / social application / composable credentials (pick the
closest category the organizers offer).

**What is original here:** the game design and copy; the Bureau realm (rules,
witness consent protocol, appeal evaluator, compact state layout, Markdown
interface); the Grass Club integration realm; the test suite; the local
end-to-end, deployment and rehearsal scripts. Built with the Gno toolchain,
and imports the on-chain packages `gno.land/p/nt/bptree/v0` and (in tests)
`gno.land/p/nt/testutils/v0` from the gnolang/gno repository, which is
published under the GNO Network General Public License (version 6 or later).
No upstream source is copied into this repository.

**Disclaimer:** Bureau 404 is satire. It is not a real government, identity
authority or official gno.land product, and its permits confer no rights.

## Links

Fill in the remaining links only after the real deployment and recording.

- Repository: https://github.com/0xileri/bureau404
- Bureau testnet deployment: https://onyx.testnets.gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/bureau404/v1
- Grass Club testnet deployment: https://onyx.testnets.gno.land/r/g15qx5d5gj0ts0ydtrhnehakfc7jvymfawlga3c6/grassclub/v1
- Demo video: TBD
- Deployment transaction hashes: see `evidence/testnet-deployment.md` (Bureau at height 1,502,190, Grass Club at 1,502,266, from commit `f3f94f3`); release tag: TBD

## Pre-submission checklist

- [ ] Organizer rules and deadline rechecked (spec: 2026-12-18 01:00 UTC).
- [ ] Testnet still serves both realms; if it was reset, redeploy and refresh evidence.
- [ ] README links point at the live realms and the tagged commit.
- [ ] Video shows the deployed system, not a local chain.
