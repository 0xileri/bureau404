# Deployment to dev

- Date (UTC): 20261126T120809Z
- RPC: `127.0.0.1:26657` (height 2 before deployment)
- Deployer: `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx`
- Source commit: `(not a git checkout)`
- Toolchain: gno version: v1.8.0 (pin v1.8.0-rc.1, fc79041f4cd1a7b3ed4b316dc5ac14162eb78730)
- Uploaded: full package directories, tests included

| Package | Result | Gas used | Storage delta | Storage fee | Height | Tx hash |
|---|---|---:|---:|---:|---:|---|
| `gno.land/r/g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v1` | OK | 140228701 | 73796 bytes | 7379600ugnot | 3 | `8eqLUn9Tw7oU7Rq4RtvRUcHTxV/HTokMoSWIIyPdUtE=` |
| `gno.land/r/g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/grassclub/v1` | OK | 22734869 | 13870 bytes | 1387000ugnot | 5 | `RUpW8ihTStyAS27ToK8FPqfSvnCeIbDLsoI4DfaOE0A=` |

Post-deployment render checks:

- Bureau home renders: yes
- Grass Club renders: yes
