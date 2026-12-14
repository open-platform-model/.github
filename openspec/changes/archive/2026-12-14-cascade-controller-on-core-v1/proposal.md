# Proposal

## Why

The controller, opm-controller, moves from `opmodel.dev/core@v2` to `opmodel.dev/core@v1` at core
1.2.0. The plan of that move is written, and the owner reviews it. The move changes the key of core
in the controller's own cascade files, and two things in this repo then no longer fit:

- The publish step reads the pins of a repo through a copy of that repo's pin reader. The copy for
  the controller searches the module file of the hello fixture for `opmodel.dev/core@v2` and names
  its core row by that key. After the move, that module file holds core at major 1 only. The copy
  would then find no version, and it would refuse every commit of the controller.
- The publish step refuses to push for a repo whose cascade files differ from the sha256 that this
  repo records. The controller's move changes two of its four recorded files:
  `.tasks/cascade/pins.sh` and `.tasks/cascade/cascade.sh`.

The owner decided the step in the approved road to version 1 of the tools: "After each move, the
cascade mirror of that repo is refreshed in the org workflow repo." `references/cascade-security.md`
says what such a partner change holds and that it merges first. The tracker of the road is
open-platform-model/.github#38.

## What Changes

- The copy of the controller's pin reader reads the core pin of the hello fixture under the key
  `opmodel.dev/core@v1` and names the core row by that key, as the controller's own reader does
  after its move.
- The table of recorded files holds the sha256 of the controller's `pins.sh` and `cascade.sh` after
  its move. The values of `lib.sh` and `classes` stay.
- The wiring suite holds a byte copy of the controller's four recorded files. It proves each
  recorded value against its copy, and it runs the copy of the controller's reader beside the mirror
  on the same commits.
- `references/cascade-security.md` names opm-controller beside catalog_opm and library as a repo
  whose files the suite holds.

### In scope

- `.github/scripts/cascade/wiring/lib.sh`: the two texts of `pins_opm_controller` that name core,
  the controller's two rows of `mirror_sources`, and the two comments that name where the mirrored
  files come from.
- `.github/scripts/cascade/wiring/test/`: cases in `cases/bound.sh` and `cases/static.sh`, and the
  four copies under `receivers/opm-controller/`.
- `references/cascade-security.md`.

### Out of scope

- The copy of the pin reader of cli, and its rows of the table. They change with the move of cli.
  Its plan does not exist yet, so the bytes of its files are not fixed.
- The pin report of the controller's install module. This repo holds no copy of it and no row for
  it: that module moves through the controller's own workflow, and publish refuses every path under
  `modules/` of the controller.
- The allow-list and the classes of the controller. Its task writes the same paths after the move.
- The expected pair of a core release and the breaking check. Both hold for every major since the
  partner change of the catalog's move.
- Every workflow file, both action files and the resolver.
- A move of any pin of the org workflows in another repo. The controller's own move carries its pin.
- A change of the pin rule in `references/cascade-pinning.md`.
- The setting of a repo variable, a ruleset or an Environment.

### Callers

Each of catalog_opm, library, opm-controller and cli runs the wiring code at the commit of this repo
that it pins, through `cascade-receive.yml`, `cascade-gates.yml` and the two actions `cascade-notify`
and `cascade-publish`. Core calls `cascade-notify` only. A merge here changes nothing in a repo
until that repo moves its pin. The first repo to pin this change is opm-controller, in the last
slice of its own move to core 1.2.0.

Today library pins `ab6d03ca`, opm-controller, cli and core pin `70abeb08`, and catalog_opm pins
`bb1a288e`.

### Owner steps

No task of this change makes these. The session that runs the road makes them, on the owner's word:

- The rollout by `references/cascade-pinning.md`. The diff touches `wiring/lib.sh`, which both
  actions read, and every receiver runs live. The canary of this change is opm-controller, the repo
  that moves, as `references/cascade-security.md` says.
- The dry-run checks of the canary need the repo variable `CASCADE_DRY_RUN` of opm-controller set to
  `true` before its move merges, and set back to `false` after the checks.
- **An open point for the owner.** The pin rule says that no other repo moves its pin until the
  canary's first live publish run and its first live notify run on the new pin have succeeded. Two
  canaries are open. catalog_opm, on `bb1a288e`, has had a live notify and no live publish. library,
  on `ab6d03ca`, has had a live notify, with its release 1.0.0-beta.11, and no live publish. A live
  publish of either comes only when one of its pins moves, and that is a release of core, of the
  catalog or of the cli. None of them stands before the controller's move on the road. The owner
  decided the same point for library: it pinned as a second trial repo, and each first live run is
  watched. So the owner decides one of two things before the controller's move merges: the
  controller pins while the two canaries are open, as a third trial repo, or a release that moves a
  pin of catalog_opm or of library comes first.

### Dependencies

- Depends on: the approval of the plan of the controller's move (`move-to-core-v1` in
  opm-controller). The bytes of the controller's two changed files come from that plan, and they
  stand in the evidence of this change. The build of this change starts after that approval.
- Depends on: no other change of this repo.
- Depended on by: the move of the controller, whose last slice pins the squash commit of this
  change. This change merges first, as `references/cascade-security.md` asks.
- Between the two merges, the daily run of `cascade-mirror-drift.yml` is red for two files of the
  controller. No publish is refused in that time: each repo compares its `main` with the table of
  the commit that it pins, and the controller's move carries its new files and its new pin in one
  squash commit.
- A review of the controller's plan, or a fix round of its build, that changes one byte of its
  `pins.sh` or `cascade.sh` changes two rows and two copies here. Before this change merges, they
  follow in this change. After it, a second change here must merge before the controller can pin.

### Task sections

The work is one section of `tasks.md`, which ends with every validation gate green:

1. The controller's mirror follows its move to core 1.

## User stories

- As a maintainer of the controller on core 1, I want publish to read my core pin under the key
  that my own pin reader uses, so that the pull request of the cascade names the pin that my task
  moved.
- As a maintainer of the controller, I want my cascade pull requests pushed after my move, so that
  no run is refused for a stale mirror.
- As a maintainer of the cascade, I want each recorded sha256 of the controller proven against a
  file in the suite, so that a wrong value fails a test and not a publish.
- As a maintainer of a repo that has not moved its pin, I want my cascade to behave as it does
  today.

## Enhancement

None.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `cascade-receive`: the mirror of opm-controller reads and names its core pin as
  `opmodel.dev/core@v1`, and refuses a module file with no valid version under that key.
- `cascade-resolver-checks`: the wiring suite holds a byte copy of the controller's four recorded
  files, proves the recorded values against them, and runs the copy of the controller's reader
  beside the mirror.

## Impact

- Security: the pin copy decides which pins publish names and checks, and the recorded sha256
  decide when publish refuses to push. The design marks three behaviours as critical and names what
  their tests catch and miss. The hash check and the allow-list get no weaker: no path is added to
  an allow-list, and the check that refuses a stale mirror does not change.
- Code: two places of `.github/scripts/cascade/wiring/lib.sh`, and two comments there.
- Tests: the wiring suite gains cases in two case files and four data files. The one existing case
  of the controller gets a tree on core 1. The resolver suite does not change.
- A repo that has not moved its pin: nothing changes.
- Network: none.
- Docs: `references/cascade-security.md`.
