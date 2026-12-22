# Proposal

## Why

Library, the cli, opm-controller and catalog_opm release an older major from a branch once `main` has
moved to the next major: `v1` in the first three, `v4` in the catalog. A tag made there is not on
`main`, so the resolver skips it, and no fix of the older major reaches a repo that pins it. Core has
the same shape, and its rule exists since 2026-12-12.

## What Changes

- A release tag of `core`, `library`, `cli`, `opm-controller` and `catalog_opm` is accepted when its
  commit is on the branch named `v` and the major of the tag. `main` is still tried first.
- The major is read after the tag's prefix, so `opm-v4.9.1` asks for `v4` and `opm_controller-v1.0.1`
  asks for `v1`.
- Every other repo keeps the main-only rule.
- Arguments, exit codes, warnings and refusal texts do not change.

### Callers

`catalog_opm`, `library`, `opm-controller` and `cli` call the resolver at a pinned commit. The rule
reaches a receiver when its pin of this repo moves. No caller changes.

### Owner steps

A branch `v<major>` of these repos is protected like `main` before the release Environment of its repo
admits it. A repo that has no such branch behaves as before.

## Enhancement

None.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `cascade-resolver`: the major branch counts for five repos in place of core alone.

## Impact

- Security: the rule decides which release tags the cascade trusts. Only the release App can make a
  tag, and only on a branch that the release Environment admits.
- Code: `on_main` and one new predicate in `.github/scripts/cascade/lib/release.sh`, and the header of
  `cascade-resolve.sh`.
- Network: at most one more anonymous branch fetch for each repo and major in a run, only for a tag
  that is not on `main`.
- Docs: `references/cascade-resolver.md`.
