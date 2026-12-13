# Proposal

## Why

Library moves from `opmodel.dev/core@v2` to `opmodel.dev/core@v1` at core 1.2.0. The plan of that
move is approved, and its build runs. The move changes the key of core in library's own cascade
files, and two things in this repo then no longer fit:

- The publish step reads the pins of a repo through a copy of that repo's pin reader. The copy for
  library names its core row `opmodel.dev/core@v2`. After the move, library's own reader names the
  same row `opmodel.dev/core@v1`. The publish step would then name another pin than library's task
  moved.
- The publish step refuses to push for a repo whose cascade files differ from the sha256 that this
  repo records. Library's move changes two of its four recorded files: `.tasks/cascade/lib.sh` and
  `.tasks/cascade/cascade.sh`.

The owner decided the step in the approved road to version 1 of the tools: "After each move, the
cascade mirror of that repo is refreshed in the org workflow repo." `references/cascade-security.md`
says what such a partner change holds and that it merges first. The tracker of the road is
open-platform-model/.github#38.

## What Changes

- The copy of library's pin reader names the core row `opmodel.dev/core@v1`, as library's own
  reader does after its move. The refusal of a version that is not v-prefixed names the same key.
- The table of recorded files holds the sha256 of library's `lib.sh` and `cascade.sh` after its
  move. The values of `pins.sh` and `classes` stay.
- The wiring suite holds a byte copy of library's four recorded files. It proves each recorded
  value against its copy, and it runs the copy of library's reader beside the mirror on the same
  commits.
- The helper of the suite that holds recorded values against copies takes the repo as an argument,
  so the later moves of opm-controller and cli add copies and cases, and no new helper.
- `references/cascade-security.md` names library beside catalog_opm as a repo whose files the suite
  holds.

### In scope

- `.github/scripts/cascade/wiring/lib.sh`: the two texts of `pins_library` that name core, library's
  two rows of `mirror_sources`, and the two comments that name where the mirrored files come from.
- `.github/scripts/cascade/wiring/test/`: cases in `cases/bound.sh` and `cases/static.sh`, and the
  four copies under `receivers/library/`.
- `references/cascade-security.md`.

### Out of scope

- The copies of the pin readers of opm-controller and cli, and their rows of the table. Each changes
  with that repo's own move. Their plans do not exist yet, so the bytes of their files are not
  fixed.
- The allow-list of library. Its task writes the same paths after the move.
- The expected pair of a core release and the breaking check. Both hold for every major since the
  partner change of the catalog's move.
- Every workflow file, both action files and the resolver.
- A move of any pin of the org workflows in another repo. Library's own move carries its pin.
- A change of the pin rule in `references/cascade-pinning.md`.
- The setting of a repo variable, a ruleset or an Environment.

### Callers

Each of catalog_opm, library, opm-controller and cli runs the wiring code at the commit of this repo
that it pins, through `cascade-receive.yml`, `cascade-gates.yml` and the two actions `cascade-notify`
and `cascade-publish`. Core calls `cascade-notify` only. A merge here changes nothing in a repo
until that repo moves its pin. The first repo to pin this change is library, in the last slice of
its own move to core 1.2.0.

Today library, opm-controller, cli and core pin `70abeb08`, and catalog_opm pins `bb1a288e`.

### Owner steps

No task of this change makes these. The session that runs the road makes them, on the owner's word:

- The rollout by `references/cascade-pinning.md`. The diff touches `wiring/lib.sh`, which both
  actions read, and every receiver runs live. The canary of this change is library, the repo that
  moves, as `references/cascade-security.md` says.
- The dry-run checks of the canary need the repo variable `CASCADE_DRY_RUN` of library set to `true`
  before its move merges, and set back to `false` after the checks.
- **An open point for the owner.** The canary of the last change (`bb1a288e`) is catalog_opm, and
  that canary is still open. The pin rule says that no other repo moves its pin until the canary's
  first live publish run and its first live notify run on the new pin have succeeded. The catalog's
  first live notify comes with its release of 4.9.0, which is before library's move merges. Its
  first live publish comes only when a pin of the catalog moves, and that is the next cli or core
  release, which is after library's move. Library's move pins a commit that holds the last change
  too. So the owner decides one of two things before library's move merges: library pins while the
  catalog's canary is open, as a second canary, or a release that moves a pin of the catalog comes
  first.

### Dependencies

- Depends on: no other change of this repo. The bytes of library's files come from the approved plan
  of its move (`move-to-core-v1` in library), and they stand in the evidence of this change.
- Depended on by: the move of library, whose last slice pins the squash commit of this change. This
  change merges first, as `references/cascade-security.md` asks.
- Between the two merges, the daily run of `cascade-mirror-drift.yml` is red for two files of
  library. No publish is refused in that time: each repo compares its `main` with the table of the
  commit that it pins, and library's move carries its new files and its new pin in one squash
  commit.
- A fix round of library's build that changes one byte of its `lib.sh` or `cascade.sh` needs a
  second change here before library can pin.

### Task sections

The work is one section of `tasks.md`, which ends with every validation gate green:

1. Library's mirror follows its move to core 1.

## User stories

- As a maintainer of library on core 1, I want publish to name my core pin by the key that my own
  pin reader prints, so that the pull request of the cascade names the pin that my task moved.
- As a maintainer of library, I want my cascade pull requests pushed after my move, so that no run
  is refused for a stale mirror.
- As a maintainer of the cascade, I want each recorded sha256 of library proven against a file in
  the suite, so that a wrong value fails a test and not a publish.
- As a maintainer of a repo that has not moved its pin, I want my cascade to behave as it does
  today.

## Enhancement

None.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `cascade-receive`: the mirror of library names its core pin `opmodel.dev/core@v1`.
- `cascade-resolver-checks`: the wiring suite holds a byte copy of library's four recorded files,
  proves the recorded values against them, and runs the copy of library's reader beside the mirror.

## Impact

- Security: the pin copy decides which pins publish names and checks, and the recorded sha256
  decide when publish refuses to push. The design marks two behaviours as critical and names what
  their tests catch and miss. The hash check and the allow-list get no weaker: no path is added to
  an allow-list, and the check that refuses a stale mirror does not change.
- Code: two places of `.github/scripts/cascade/wiring/lib.sh`, and two comments there.
- Tests: the wiring suite gains cases in two case files and four data files. One existing case of
  library gets a tree on core 1. The resolver suite does not change.
- A repo that has not moved its pin: nothing changes.
- Network: none.
- Docs: `references/cascade-security.md`.
