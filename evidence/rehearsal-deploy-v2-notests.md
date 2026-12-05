# Deployment to dev

- Date (UTC): 20261205T160143Z
- RPC: `127.0.0.1:26657` (height 2 before deployment)
- Code submission policy: `permissionless`
- Deployer: `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx`
- Source commit: `(not a git checkout)`
- Toolchain: gno version: v1.8.0 (pin v1.8.0-rc.1, fc79041f4cd1a7b3ed4b316dc5ac14162eb78730)
- Uploaded: package directories without *_test.gno files
- Status before this run: g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/permitcheck absent; g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v2 absent; g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/grassclub/v2 absent; 

| Package | Result | Gas used | Storage delta | Storage fee | Height | Tx hash |
|---|---|---:|---:|---:|---:|---|
| `gno.land/p/g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/permitcheck` | upload OK | 12598815 | 13617 bytes | 1361700ugnot | 3 | `JY5mvfZKvoCKYMTAChcVFd1B31aMDp2Y9kDJULg3Fi4=` |
| `gno.land/p/g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/permitcheck` | live (checked 16:01:44 UTC) | | | | | |
| `gno.land/r/g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v2` | upload OK | 195707608 | 183622 bytes | 18362200ugnot | 5 | `zepZQQDsLYEx4g57fA0M3C0/lwqaN07gghGsEWRnLhA=` |
| `gno.land/r/g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v2` | live (checked 16:01:46 UTC) | | | | | |
| `gno.land/r/g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/grassclub/v2` | upload OK | 22163429 | 16661 bytes | 1666100ugnot | 7 | `tH3WlzKPd5YlIZzNobI/467CujO7ARssOzNcm05odmQ=` |
| `gno.land/r/g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/grassclub/v2` | live (checked 16:01:47 UTC) | | | | | |

Post-deployment render checks:

- Bureau home renders: yes
- Grass Club renders: yes
- Deployer balance after: 9999978020000ugnot (before: 10000000000000ugnot)
