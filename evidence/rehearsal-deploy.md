# Deployment to dev

- Date (UTC): 20261203T143555Z
- RPC: `127.0.0.1:26657` (height 2 before deployment)
- Code submission policy: `permissionless`
- Deployer: `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx`
- Source commit: `(not a git checkout)`
- Toolchain: gno version: v1.8.0 (pin v1.8.0-rc.1, fc79041f4cd1a7b3ed4b316dc5ac14162eb78730)
- Uploaded: full package directories, tests included
- Status before this run: Bureau absent, Grass Club absent

| Package | Result | Gas used | Storage delta | Storage fee | Height | Tx hash |
|---|---|---:|---:|---:|---:|---|
| `gno.land/r/g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v1` | upload OK | 140228701 | 73796 bytes | 7379600ugnot | 3 | `8eqLUn9Tw7oU7Rq4RtvRUcHTxV/HTokMoSWIIyPdUtE=` |
| `gno.land/r/g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v1` | live (checked 14:35:56 UTC) | | | | | |
| `gno.land/r/g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/grassclub/v1` | upload OK | 22734869 | 13870 bytes | 1387000ugnot | 5 | `RUpW8ihTStyAS27ToK8FPqfSvnCeIbDLsoI4DfaOE0A=` |
| `gno.land/r/g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/grassclub/v1` | live (checked 14:35:56 UTC) | | | | | |

Post-deployment render checks:

- Bureau home renders: yes
- Grass Club renders: yes
- Deployer balance after: 9999990813400ugnot (before: 10000000000000ugnot)
