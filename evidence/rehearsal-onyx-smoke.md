# Bureau 404 smoke test

- Date (UTC): 20261203T143812Z
- Chain ID: `dev`
- RPC: `127.0.0.1:26657`
- Bureau: `gno.land/r/g1paucustyw02cp0e8npws8fj9ant8n5de7y5s0m/bureau404/v1`
- Grass Club: `gno.land/r/g1paucustyw02cp0e8npws8fj9ant8n5de7y5s0m/grassclub/v1`
- Alice: `g1paucustyw02cp0e8npws8fj9ant8n5de7y5s0m`
- Bob: `g12aye9uv8fmrya83g8excmk6ty5v370ct8l552x`
- Charlie: `g1n22qfkzyqve3jhq655t48vc2karu4rvfdtfzv2`
- Gas wanted / fee per tx: 20000000 / 20000ugnot

| # | Signer | Message | Call | Result | Expected | Check | Gas used | Storage delta | Height | Tx hash |
|---:|---|---|---|---|---|---|---:|---:|---:|---|
| 1 | Alice | call | `g1paucustyw02cp0e8npws8fj9ant8n5de7y5s0m/bureau404/v1.Apply("grass")` | `REJECTED:PRIOR_REJECTION_REQUIRED notice=1 appeals_left=8` | `REJECTED:PRIOR_REJECTION_REQUIRED…` | pass | 7770221 | 13007 bytes | 21 | `wZwsMoQfAko3/W/e5C4sRbyboX8rJgKicoBdBaPJNsE=` |
| 2 | Alice | call | `g1paucustyw02cp0e8npws8fj9ant8n5de7y5s0m/bureau404/v1.Apply("grass")` | `ALREADY_APPLIED:REJECTED notice=1 appeals_left=8` | `ALREADY_APPLIED:REJECTED…` | pass | 4789653 | 0 bytes | 22 | `TopG7o7DJoii+ML6OhaxTAU+ky15HNyPtnCT/fp0g/I=` |
| 3 | Bob | call | `g1paucustyw02cp0e8npws8fj9ant8n5de7y5s0m/bureau404/v1.Apply("grass")` | `REJECTED:PRIOR_REJECTION_REQUIRED notice=2 appeals_left=8` | `REJECTED:PRIOR_REJECTION_REQUIRED…` | pass | 8946421 | 2473 bytes | 23 | `fAXCFT1SoA7bSm8J4SY/PEur16XAeJp2Wm2PxK0j1Wk=` |
| 4 | Charlie | call | `g1paucustyw02cp0e8npws8fj9ant8n5de7y5s0m/grassclub/v1.EnterClub()` | `DENIED:GRASS_PERMIT_REQUIRED` | `DENIED:GRASS_PERMIT_REQUIRED…` | pass | 5157967 | 0 bytes | 24 | `sv5WX2Sidq1b+x+5m/H9mn7/SGYqeczZqMLsiMu1a8A=` |
| 5 | Alice | call | `g1paucustyw02cp0e8npws8fj9ant8n5de7y5s0m/grassclub/v1.EnterClub()` | `DENIED:GRASS_PERMIT_REQUIRED` | `DENIED:GRASS_PERMIT_REQUIRED…` | pass | 5479755 | 0 bytes | 25 | `zffsOLUEF98fvfouBHXBgnQri2l6Un1Ych4QbW6Fz6w=` |
| 6 | Alice | call | `g1paucustyw02cp0e8npws8fj9ant8n5de7y5s0m/bureau404/v1.Appeal("grass", "FORM-1", "OUTDOORS", "")` | `REJECTED:WRONG_FORM notice=3 appeals_left=7` | `REJECTED:WRONG_FORM…` | pass | 8722788 | 169 bytes | 26 | `ddDyNfg2VR5pWQXG76B/Bg+o5fiD0/Y052EMGT8/k0Q=` |
| 7 | Alice | call | `g1paucustyw02cp0e8npws8fj9ant8n5de7y5s0m/bureau404/v1.Appeal("grass", "FORM-404", "INDOORS", "")` | `REJECTED:WRONG_DECLARATION notice=4 appeals_left=6` | `REJECTED:WRONG_DECLARATION…` | pass | 8736100 | 166 bytes | 27 | `mrQKRZsssUInznxMAuFn4BUXQxQKAmQVvMJsk2mVir8=` |
| 8 | Alice | call | `g1paucustyw02cp0e8npws8fj9ant8n5de7y5s0m/bureau404/v1.Appeal("grass", "FORM-404", "OUTDOORS", "g12aye9uv8fm…")` | `REJECTED:NO_WITNESS_CONSENT notice=5 appeals_left=5` | `REJECTED:NO_WITNESS_CONSENT…` | pass | 9440133 | 209 bytes | 28 | `XYtBCWOV/HW/+6BLyoKzmzvUMmhSOfhcKkMjVAfLj5Q=` |
| 9 | Charlie | call | `g1paucustyw02cp0e8npws8fj9ant8n5de7y5s0m/bureau404/v1.AuthorizeWitness("grass", "g1paucustyw0…")` | `ERROR:WITNESS_NOT_REJECTED` | `ERROR:WITNESS_NOT_REJECTED…` | pass | 4611784 | 0 bytes | 29 | `AA0c/JHn/DA25H65Ud8jM1p/VrsSsulVVAJBuAXV4h8=` |
| 10 | Bob | call | `g1paucustyw02cp0e8npws8fj9ant8n5de7y5s0m/bureau404/v1.AuthorizeWitness("grass", "g1paucustyw0…")` | `AUTHORIZED permit=grass applicant=g1paucustyw02cp0e8npws8fj9ant8n5de7y5s0m slots_left=19` | `AUTHORIZED…` | pass | 7308549 | 867 bytes | 30 | `KQ0DVq3EVGGv+OdgfDKgKThvK/6k3FeU2U4+6yXhI7w=` |
| 11 | Bob | call | `g1paucustyw02cp0e8npws8fj9ant8n5de7y5s0m/bureau404/v1.RevokeWitness("grass", "g1paucustyw0…")` | `REVOKED permit=grass applicant=g1paucustyw02cp0e8npws8fj9ant8n5de7y5s0m` | `REVOKED…` | pass | 6690652 | 7 bytes | 31 | `L4pwUxgU5FBziZ2hG/AM0VGxiclQ9aaHOtX0jFqW6pM=` |
| 12 | Alice | call | `g1paucustyw02cp0e8npws8fj9ant8n5de7y5s0m/bureau404/v1.Appeal("grass", "FORM-404", "OUTDOORS", "g12aye9uv8fm…")` | `REJECTED:WITNESS_CONSENT_REVOKED notice=6 appeals_left=4` | `REJECTED:WITNESS_CONSENT_REVOKED…` | pass | 9545361 | 228 bytes | 32 | `OT0DkkDF3EdiP94B8FT33AfjAduGXv+pSiETpGM+EtA=` |
| 13 | Bob | call | `g1paucustyw02cp0e8npws8fj9ant8n5de7y5s0m/bureau404/v1.AuthorizeWitness("grass", "g1paucustyw0…")` | `AUTHORIZED:REACTIVATED permit=grass applicant=g1paucustyw02cp0e8npws8fj9ant8n5de7y5s0m` | `AUTHORIZED:REACTIVATED…` | pass | 6609868 | 0 bytes | 33 | `mNyOfS4O5IVju7RmFtZXb8ArhcFEEGSP87Al5SaMSzw=` |
| 14 | (query) | qeval | `PreviewAppeal(alice)` | `("WOULD_APPROVE:B404-V1-GRASS-1" string)` | `WOULD_APPROVE:B404-V1-GRASS-` | pass | - | - | - | - |
| 15 | Alice | call | `g1paucustyw02cp0e8npws8fj9ant8n5de7y5s0m/bureau404/v1.Appeal("grass", "FORM-404", "OUTDOORS", "g12aye9uv8fm…")` | `APPROVED:B404-V1-GRASS-1 notice=7` | `APPROVED:B404-V1-GRASS-…` | pass | 10443256 | 5290 bytes | 34 | `lEDWh1GzbFkVm611DNHkNzrvwZsRr6GR/iJh91Ct2nY=` |
| 16 | Alice | call | `g1paucustyw02cp0e8npws8fj9ant8n5de7y5s0m/bureau404/v1.Appeal("grass", "FORM-404", "OUTDOORS", "g12aye9uv8fm…")` | `ALREADY_ISSUED:B404-V1-GRASS-1` | `ALREADY_ISSUED:B404-V1-GRASS-1…` | pass | 5126291 | 0 bytes | 35 | `jcpIsZzvSFmjo/ThWcq6U1rAJsiluYOII7N+t9jpCE8=` |
| 17 | Bob | call | `g1paucustyw02cp0e8npws8fj9ant8n5de7y5s0m/bureau404/v1.RevokeWitness("grass", "g1paucustyw0…")` | `ERROR:CONSENT_ALREADY_USED` | `ERROR:CONSENT_ALREADY_USED…` | pass | 5225605 | 0 bytes | 36 | `0gN0sCcKnNg4ynk6O2HFu6nEOkN1a5c41a5SDur4SdI=` |
| 18 | Alice | call | `g1paucustyw02cp0e8npws8fj9ant8n5de7y5s0m/grassclub/v1.EnterClub()` | `WELCOME` | `WELCOME…` | pass | 8208576 | 11142 bytes | 37 | `M+/I2/TlsHviBHNBnmSqugzzqEWXVs7K00+hskAk+vU=` |
| 19 | Alice | call | `g1paucustyw02cp0e8npws8fj9ant8n5de7y5s0m/grassclub/v1.EnterClub()` | `WELCOME` | `WELCOME…` | pass | 5933134 | 0 bytes | 38 | `rVP8uijLnSR3vP9dPR5I8yWrmankdRZJbbmANL8bG2I=` |
| 20 | Charlie | call | `g1paucustyw02cp0e8npws8fj9ant8n5de7y5s0m/grassclub/v1.EnterClub()` | `DENIED:GRASS_PERMIT_REQUIRED` | `DENIED:GRASS_PERMIT_REQUIRED…` | pass | 5159184 | 0 bytes | 39 | `zb56TyrgEjEjsTzWrMwXa0DyKL9XQHq4KDad+BvPon0=` |
| 21 | Bob | call | `g1paucustyw02cp0e8npws8fj9ant8n5de7y5s0m/grassclub/v1.EnterClub()` | `DENIED:GRASS_PERMIT_REQUIRED` | `DENIED:GRASS_PERMIT_REQUIRED…` | pass | 5486438 | 0 bytes | 40 | `kftefhZnxf9XIzDe6syHecERWTFssU1VVAHJ6ooLBoI=` |
| 22 | Bob | call | `g1paucustyw02cp0e8npws8fj9ant8n5de7y5s0m/bureau404/v1.Apply("opinion")` | `REJECTED:PRIOR_REJECTION_REQUIRED notice=8 appeals_left=8` | `REJECTED:PRIOR_REJECTION_REQUIRED…` | pass | 8599948 | 2426 bytes | 41 | `be8n/yN6mdOlfTigXNeX9y6wfhG0S8FIiM2PJ2s3Zn0=` |
| 23 | Alice | call | `g1paucustyw02cp0e8npws8fj9ant8n5de7y5s0m/bureau404/v1.AuthorizeWitness("grass", "g12aye9uv8fm…")` | `AUTHORIZED permit=grass applicant=g12aye9uv8fmrya83g8excmk6ty5v370ct8l552x slots_left=19` | `AUTHORIZED…` | pass | 7333039 | 842 bytes | 42 | `Kj3XEV5YWhPExAbA8YTk6Ra7UMEV4iQQjT3bQngAdNs=` |
| 24 | Bob | call | `g1paucustyw02cp0e8npws8fj9ant8n5de7y5s0m/bureau404/v1.Appeal("grass", "FORM-404", "OUTDOORS", "g1paucustyw0…")` | `APPROVED:B404-V1-GRASS-2 notice=9` | `APPROVED:B404-V1-GRASS-…` | pass | 10768865 | 792 bytes | 43 | `dttvYlfkLpnEaic3wHdSR9kE+skRyje+b2Im6AT0NqE=` |
| 25 | Bob | call | `g1paucustyw02cp0e8npws8fj9ant8n5de7y5s0m/grassclub/v1.EnterClub()` | `WELCOME` | `WELCOME…` | pass | 9189320 | 622 bytes | 44 | `BwZQ/gCRi/IfAU+4ZaMPvm4Gwa+LwbGzG5Pa0bCATqs=` |
| 26 | (query) | qeval | `HasPermit(alice, grass)` | `(true bool)` | `true` | pass | - | - | - | - |
| 27 | (query) | qeval | `HasPermit(bob, grass)` | `(true bool)` | `true` | pass | - | - | - | - |
| 28 | (query) | qeval | `HasPermit(charlie, grass)` | `(false bool)` | `false` | pass | - | - | - | - |
| 29 | (query) | qeval | `HasPermit(alice, opinion)` | `(false bool)` | `false` | pass | - | - | - | - |
| 30 | (query) | qeval | `GetCredentialHolder(B404-V1-GRASS-1)` | `("g1paucustyw02cp0e8npws8fj9ant8n5de7y5s0m" string)` | `g1paucustyw02cp0e8npws8fj9ant8n5de7y5s0m` | pass | - | - | - | - |
| 31 | (query) | qeval | `GetCredentialHolder(B404-V1-GRASS-2)` | `("g12aye9uv8fmrya83g8excmk6ty5v370ct8l552x" string)` | `g12aye9uv8fmrya83g8excmk6ty5v370ct8l552x` | pass | - | - | - | - |
| 32 | (query) | qeval | `GetApplicationStatus(charlie, grass)` | `("NOT_APPLIED" string)` | `NOT_APPLIED` | pass | - | - | - | - |
| 33 | (query) | qeval | `GetApplicationStatus(bob, opinion)` | `("REJECTED" string)` | `REJECTED` | pass | - | - | - | - |
| 34 | (query) | qeval | `club.IsMember(alice)` | `(true bool)` | `true` | pass | - | - | - | - |
| 35 | (query) | qeval | `club.IsMember(bob)` | `(true bool)` | `true` | pass | - | - | - | - |
| 36 | (query) | qeval | `club.IsMember(charlie)` | `(false bool)` | `false` | pass | - | - | - | - |
| 37 | (query) | qrender | `:verify/B404-V1-GRASS-1` | contains | `Holder:     g1paucustyw02cp0e8npws8fj9ant8n5de7y5s0m` | pass | - | - | - | - |
| 38 | (query) | qrender | `:verify/B404-V1-GRASS-999999` | contains | `Status: NOT FOUND` | pass | - | - | - | - |
| 39 | (query) | qrender | `:citizen/g1paucustyw02cp0e8npws8fj9ant8n5de7y5s0m` | contains | `WITNESS_CONSENT_REVOKED` | pass | - | - | - | - |
| 40 | (query) | qrender | `:archive` | contains | `Archive of Notices` | pass | - | - | - | - |
| 41 | (query) | qrender | `:` | contains | `Permission denied. Find the loophole.` | pass | - | - | - | - |

Note: MsgRun steps skipped: this chain's run_submitters param (["g1tst9cem685ylmm2jlv7hthys97f58exwwsvsc6"]) does not list all three signers, so they cannot send MsgRun. Bob's opinion application was sent as a call instead. The MsgRun path is covered on local chains.

**Result: all 41 checks passed.**
