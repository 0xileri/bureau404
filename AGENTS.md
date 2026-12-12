# Agent instructions

The build specification (`BUREAU_404_BUILD_SPEC.md`, kept outside this
repository) is the source of truth. These instructions apply to any agent or
person changing this repository.

## Operating rules (from the specification, section 21)

- Read the pinned official Gno documentation and inspect current examples
  before writing imports, module manifests, crossing signatures or caller
  APIs. Never assume Go compatibility or invent Gno APIs.
- Work in ordered milestones. Prove assumptions with a local compile and test
  before building on them; if one fails, adapt and document why.
- Core contract before any custom UI. No new features unless P0 requires them.
  Prefer clear functions and bounded state access over abstractions.
- Write tests alongside each transition, run them, record real results, fix
  failures. Use separate caller contexts for witness tests.
- Review every exported function for authorization and mutation. Keep the
  exact rules, explicit consent and deterministic failure handling. No admin
  bypass, no custody of funds, no claims of real identity.
- Do not deploy to mainnet, spend real funds, push credentials, publish a
  repository, or take irreversible external actions without the owner's
  explicit approval. Testnet signatures, deployment and publication also need
  explicit approval. Never claim an action that was not completed.
- A milestone is complete when its behaviour is verified, not when files
  exist. If tools or wallet access are missing, state the blocker and give the
  exact remaining commands. Never invent outputs, addresses, URLs, test
  results, gas figures or transaction hashes.
- Report at the end: files changed, commands run, tests passed or failed,
  measured gas, deployed links and commit (only if actually deployed),
  security limitations, outstanding tasks. Keep `CHANGELOG.md` current.

## Invariants of this code base

- Every state-changing function is crossing (`cur realm` first) and attributes
  the action to `cur.Previous()`, which must satisfy `IsUser()`. Never accept
  the actor's address as an argument. Never use `unsafe.OriginCaller()` for
  authorization.
- Expected gameplay failures return tokens (`REJECTED:*`, `ERROR:*`); they
  never panic. `ERROR:*` means nothing changed, and tests must prove it with
  `dumpState`.
- `Appeal` and `PreviewAppeal` share `precheck`, and only `Appeal` calls
  `evaluateAppeal`, so a preview never judges answers. (In v1, `gno/bureau`,
  both share `evaluateAppeal`.) Do not duplicate rule logic anywhere.
- Never store text a player typed. Keys and rows are built only from validated
  values that cannot contain `/`, `|` or `:`.
- Every list rendered or scanned is bounded (see `rules.gno` constants). No
  operation iterates over all citizens.
- Read-only functions and `Render` never assign to package state and never
  return pointers into it.
- Storage matters: measure before adding indexes or per-record structs
  (`evidence/gas-results.md` explains the current layout).
- The local fixture `gno/e2eproxy` must never be deployed.

## Workflow

```sh
scripts/test.sh             # must pass before any commit
scripts/local-e2e.sh        # after changing behaviour or pages
scripts/rehearse-deploy.sh  # after changing deployment or package layout
scripts/rehearse-onyx.sh    # same, on a local gnoland node with Onyx's rules
```

Toolchain: Gno `v1.8.0-rc.1` (commit `fc79041f4`), Go 1.25.9. On Windows, run
scripts in WSL. The repository uses the namespace of the address that deployed
v1 and v2 on Onyx; `scripts/set-namespace.sh` changes it (the read-only demo
image sets `bureau404dev`).
