# Changelog

## Unreleased (2026-11-26)

Initial implementation of the hackathon MVP. Not yet deployed to a shared
network.

### Added

- Bureau realm `gno.land/r/<ns>/bureau404/v1`: three departments and permits
  (`grass`, `opinion`, `busy`), fixed V1 laws, `Apply`, `AuthorizeWitness`,
  `RevokeWitness`, `Appeal`, read-only queries including the free
  `PreviewAppeal`, and Markdown pages (home, departments, permits, lawbook,
  citizen files, notices, certificate verification, archive, help, 404).
- Grass Club realm `gno.land/r/<ns>/grassclub/v1`: entry gated by
  `bureau.HasPermit` for the signer, idempotent membership, paged roster.
- Unit tests T01 to T25 plus `PreviewAppeal` parity (26 tests).
- Scripts: `test.sh`, `local.sh`, `local-e2e.sh` (three wallets, hostile relay
  realm, gnoweb checks), `smoke-test.sh`, `deploy-testnet.sh` (dry run by
  default, explicit chain-ID confirmation), `rehearse-deploy.sh`,
  `set-namespace.sh`.
- CI workflow building the pinned toolchain and running all of the above.
- Documentation and measured evidence.

### Changed during development

- Replaced the first state layout (one AVL tree per index, one struct per
  record) with B+tree indexes, paged outcome rows, consents stored in the
  witness's file and credentials folded into the application, after measuring
  2.8 to 9.2 KB of storage per action. Typical costs are now 0.2 KB per
  rejected appeal, 0.8 KB per approval, 2.5 KB per new application.
- Removed the Department column from the home table so it fits gnoweb's
  content width.
