# Deployment to dev

- Date (UTC): 20261205T160919Z
- RPC: `127.0.0.1:26657` (height 2 before deployment)
- Code submission policy: `permissionless`
- Deployer: `g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx`
- Source commit: `(not a git checkout)`
- Toolchain: gno version: v1.8.0 (pin v1.8.0-rc.1, fc79041f4cd1a7b3ed4b316dc5ac14162eb78730)
- Uploaded: full package directories, tests included
- Status before this run: g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/permitcheck absent; g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v2 absent; g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/grassclub/v2 absent; 

| Package | Result | Gas used | Storage delta | Storage fee | Height | Tx hash |
|---|---|---:|---:|---:|---:|---|
| `gno.land/p/g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/permitcheck` | upload OK | 21592804 | 13617 bytes | 1361700ugnot | 3 | `ttsnQdkB+xCXL0HmsuHjjNspivwwdKjep7hANEU8GIk=` |
| `gno.land/p/g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/permitcheck` | live (checked 16:09:20 UTC) | | | | | |
| `gno.land/r/g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v2` | upload OK | 337193363 | 183622 bytes | 18362200ugnot | 5 | `VFQZgkHMcORihNYvHzp4CRLK2HuAJu+JBd3E/D0IPGo=` |
| `gno.land/r/g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/bureau404/v2` | live (checked 16:09:21 UTC) | | | | | |
| `gno.land/r/g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/grassclub/v2` | upload OK | 36216733 | 16661 bytes | 1666100ugnot | 7 | `hLfIE2cZv//P1a83zXGFXyjRbW9J6GoS5P+aCaLhDMg=` |
| `gno.land/r/g1g4kg8ckvp6qzhmnp08chfjfyjq74n0klrcagcx/grassclub/v2` | live (checked 16:09:22 UTC) | | | | | |

Post-deployment render checks:

- Bureau home renders: yes
- Grass Club renders: yes
- Deployer balance after: 9999978020000ugnot (before: 10000000000000ugnot)
