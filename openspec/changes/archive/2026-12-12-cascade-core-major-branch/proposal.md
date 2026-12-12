# Proposal

## Why

The release cascade trusts a release tag only when its commit is on `main` of its repo. Core keeps
its v1 line on the protected branch `v1`, so no tag of that line is on `main`: the real tag `v1.1.0`
of core is on `v1` only, and the resolver skips it today. The tools of the V1 release pin core v1
versions, so without this change no release of the v1 line of core can become a cascade pull request
in a receiver.

The owner decided the rule on 2026-12-11, in the plan of the V1 release: the cascade accepts a core
tag on the branch named after its major, for core only. The tracker of that plan is
open-platform-model/.github#38.

## What Changes

- For the repo `core` only, the resolver accepts a release tag whose commit is not on `main` when it
  is on the branch named `v` and the major of the tag: the tag `v1.2.0` on the branch `v1`.
- `main` is tried first, for every repo. A core tag on `main` is accepted as today, with no fetch of
  a second branch.
- A major branch that core does not hold means that the tag is not accepted.
- Every other repo keeps the main-only rule. A tag of library on a branch named `v1` is refused as
  today.
- `newest` and `tag-on-main` both answer by the one rule, so the publish step, which runs
  `tag-on-main`, accepts and refuses the same tags as `newest`. Their arguments, exit codes, warning
  and refusal texts do not change.
- The reference `references/cascade-resolver.md` states the new rule.

### In scope

- `.github/scripts/cascade/lib/release.sh`: the one function that holds the rule.
- `.github/scripts/cascade/cascade-resolve.sh`: the header comment that words the rule.
- `.github/scripts/cascade/test/`: new cases in the resolver suite, and a fixture for a second
  branch in its `git` stand-in.
- `references/cascade-resolver.md`.

### Out of scope

- The core major that the wiring scripts and the live check name by hand (`opmodel.dev/core@v2` in
  `.github/scripts/cascade/wiring/lib.sh` and in `.github/workflows/cascade-resolver-live.yml`). A
  later change of the V1 plan moves them, together with the pins of the receivers.
- Release branches (`release/*`) of any repo. The release-branch automation extends the check when
  it lands.
- Any change of a ruleset, a branch protection or an Environment. Those are owner steps (below).
- The workspace `RELEASING.md`, which also words the main-only rule. It is not a file of this repo.

### Callers

Every repo that runs the cascade calls the resolver at a pinned commit of this repo: `catalog_opm`,
`library`, `opm-controller` and `cli`, each through its `task deps:cascade` and through the receive
workflow (`.github/workflows/cascade-receive.yml`), whose publish script runs `tag-on-main`. Only
`catalog_opm` and `library` take core as a source. No caller changes: the new rule reaches a
receiver when its pin of this repo moves, by the rollout procedure.

### Owner steps

The trust in a tag on a major branch of core rests on a precondition that only the owner can set and
keep. No task of this change makes it:

- Each branch of core named `v` and a number is protected like `main`: changes land by reviewed pull
  request only, and nobody can create such a branch by a plain push.
- That branch is admitted to the release Environment of core, so only the release App makes a tag on
  it.

### Dependencies

- Depends on: no other change of this repo.
- Depended on by: the later change of the V1 plan that moves the core pin of the wiring maps and of
  the receivers to the v1 line. Until that change, no receiver asks for a core v1 version, so this
  change alters no cascade pull request.

### Task sections

The work is cut into three sections of `tasks.md`, and each one ends with every validation gate
green:

1. `tag-on-main` accepts a core tag on its major branch.
2. A failed fetch of the major branch is retried, and a lasting failure is exit 1.
3. Tests only: the limits of the rule, and `newest`.

## User stories

- As a maintainer of a repo that pins core v1, I want a release of the v1 line of core to become a
  cascade pull request, so that the pin moves without a hand edit.
- As the owner of the org, I want a tag on any other branch of any repo to stay refused, so that a
  forged tag never becomes a cascade pull request.
- As a maintainer of the cascade, I want one function to decide which tags are trusted, so that
  `newest` and the publish step can never disagree.

## Enhancement

None.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `cascade-resolver`: a core tag is also accepted on the branch named after its major. The
  requirements on `newest`, on `tag-on-main` and on the git-only check say so.
- `cascade-receive`: the publish step refuses a moved pin when `tag-on-main` answers that the tag is
  not accepted, in place of the words that name `main` alone.

## Impact

- Security: the rule decides which release tags the cascade trusts. The design marks it as critical
  and names what its tests catch and miss.
- Code: one function of `.github/scripts/cascade/lib/release.sh`, and one header comment.
- Tests: `.github/scripts/cascade/test/cases/newest.sh` and `.github/scripts/cascade/test/shim/git`.
  The wiring suite does not change.
- Network: for a core tag that is not on `main`, one more anonymous `git fetch` of one branch from
  `github.com`, at most once per run. No request to `api.github.com`, and no token.
- The canonical stub does not know `tag-on-main`, so its checksum and the copies in the repos do not
  change.
- Docs: `references/cascade-resolver.md`.
