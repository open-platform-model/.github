# Proposal

## Why

The cli moves from `opmodel.dev/core@v2` to `opmodel.dev/core@v1` at core 1.2.0. The owner approved
the plan of that move, and its first slice is in build. The move changes the key of core in the
cli's own cascade files, and two things in this repo then no longer fit:

- The publish step reads the pins of a repo through a copy of that repo's pin reader. The copy for
  the cli searches the module file of the minimal template for `opmodel.dev/core@v2` and names its
  core row by that key. After the move, that module file holds core at major 1 only. The copy would
  then report no core pin for the cli.
- The publish step refuses to push for a repo whose cascade files differ from the sha256 that this
  repo records. The cli's move changes two of its three recorded files: `.tasks/cascade/pins.sh`
  and `.tasks/cascade/cascade.sh`.

The owner decided the step in the approved road to version 1 of the tools: "After each move, the
cascade mirror of that repo is refreshed in the org workflow repo." `references/cascade-security.md`
says what such a partner change holds and that it merges first. The tracker of the road is
open-platform-model/.github#38. This is the last of the four partner changes of the road.

## What Changes

- The copy of the cli's pin reader reads the core pin of the minimal template under the key
  `opmodel.dev/core@v1` and names the core row by that key, as the cli's own reader does after its
  move.
- The table of recorded files holds the sha256 of the cli's `pins.sh` and `cascade.sh` after its
  move. The value of `classes` stays.
- The wiring suite holds a byte copy of the cli's three recorded files. It proves each recorded
  value against its copy, and it runs the copy of the cli's reader beside the mirror on the same
  commits.
- `references/cascade-security.md` names cli beside catalog_opm, library and opm-controller as a
  repo whose files the suite holds.

### In scope

- `.github/scripts/cascade/wiring/lib.sh`: the one line of `pins_cli` that names core, the cli's two
  changed rows of `mirror_sources`, and the two comments that name where the mirrored files come
  from.
- `.github/scripts/cascade/wiring/test/`: cases in `cases/bound.sh` and `cases/static.sh`, and the
  three copies under `receivers/cli/`.
- `references/cascade-security.md`.

### Out of scope

- The allow-list and the classes of the cli. Its task writes the same paths after the move, and its
  classes file keeps its bytes.
- The rows of the copy for library, for the controller, for its install module and for the opm
  catalog. The cli's move changes their versions, not the way they are read.
- The expected pair of a core release and the breaking check. Both hold for every major since the
  partner change of the catalog's move.
- Every workflow file, both action files and the resolver.
- A move of any pin of the org workflows in another repo. The cli's own move carries its pin.
- A change of the pin rule in `references/cascade-pinning.md`.
- The setting of a repo variable, a ruleset or an Environment.

### Callers

Each of catalog_opm, library, opm-controller and cli runs the wiring code at the commit of this repo
that it pins, through `cascade-receive.yml`, `cascade-gates.yml` and the two actions `cascade-notify`
and `cascade-publish`. Core calls `cascade-notify` only. A merge here changes nothing in a repo
until that repo moves its pin. The first repo to pin this change is cli, in the third slice of its
own move to core 1.2.0.

Today library pins `ab6d03ca`, opm-controller, cli and core pin `70abeb08`, and catalog_opm pins
`bb1a288e`. The controller's move pins `cfb13749` when it merges.

### Owner steps

No task of this change makes these. The session that runs the road makes them, on the owner's word:

- The rollout by `references/cascade-pinning.md`. The diff touches `wiring/lib.sh`, which both
  actions read, and every receiver runs live. The canary of this change is cli, the repo that moves,
  as `references/cascade-security.md` says.
- The dry-run checks of the canary need the repo variable `CASCADE_DRY_RUN` of cli set to `true`
  before its move merges, and set back to `false` after the checks.
- **A point for the owner.** The pin rule says that no other repo moves its pin until the canary's
  first live publish run and its first live notify run on the new pin have succeeded. Three
  canaries are open: catalog_opm on `bb1a288e`, library on `ab6d03ca`, and opm-controller on
  `cfb13749` after its move. None has had a live publish. The owner decided the same point for
  library and for the controller: each pinned as a further trial repo, with each first live run
  watched. This plan takes that answer for the cli. One fact is new: a release of the cli wakes
  catalog_opm and opm-controller, and both then move their pin of the opm CLI. So the cli's release
  after its move starts the first live publish of both, each on its own trial commit, together with
  the cli's own first live notify on the new pin. The cli's own first live publish comes with the
  next release of one of its upstreams, which the road names: one more library beta.

### Dependencies

- Depends on: the built first slice of the cli's move (`move-to-core-v1` in cli). The bytes of the
  cli's two changed files come from the plan of that move, and its first slice builds them. The
  build of this change starts when that slice is built, and takes its three byte copies from that
  built branch.
- Depends on: no other change of this repo.
- Depended on by: the move of the cli, whose third slice pins the squash commit of this change. This
  change merges first, as `references/cascade-security.md` asks.
- Between the two merges, the daily run of `cascade-mirror-drift.yml` is red for two files of the
  cli. No publish is refused in that time: each repo compares its `main` with the table of the
  commit that it pins, and the cli's move carries its new files and its new pin in one squash
  commit.
- A fix round of the cli's build that changes one byte of its `pins.sh` or `cascade.sh` changes two
  rows and two copies here. Before this change merges, they follow in this change. After it, a
  second change here must merge before the cli can pin.

### Task sections

The work is one section of `tasks.md`, which ends with every validation gate green:

1. The cli's mirror follows its move to core 1.

## User stories

- As a maintainer of the cli on core 1, I want publish to read my core pin under the key that my own
  pin reader uses, so that the pull request of the cascade names the pin that my task moved.
- As a maintainer of the cli, I want my cascade pull requests pushed after my move, so that no run
  is refused for a stale mirror.
- As a maintainer of the cascade, I want each recorded sha256 of the cli proven against a file in
  the suite, so that a wrong value fails a test and not a publish.
- As a maintainer of a repo that has not moved its pin, I want my cascade to behave as it does
  today.

## Enhancement

None.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `cascade-receive`: the mirror of cli reads and names its core pin as `opmodel.dev/core@v1`,
  reports no core row for a tree with no core at major 1, and refuses a version under that key that
  is not v-prefixed.
- `cascade-resolver-checks`: the wiring suite holds a byte copy of the cli's three recorded files,
  proves the recorded values against them, and runs the copy of the cli's reader beside the mirror.

## Impact

- Security: the pin copy decides which pins publish names and checks, and the recorded sha256
  decide when publish refuses to push. The design marks three behaviours as critical and names what
  their tests catch and miss. The hash check and the allow-list get no weaker: no path is added to
  an allow-list, and the check that refuses a stale mirror does not change.
- Code: two places of `.github/scripts/cascade/wiring/lib.sh`, and two comments there.
- Tests: the wiring suite gains cases in two case files and three data files. The one existing case
  of the cli gets a tree on core 1. The resolver suite does not change.
- A repo that has not moved its pin: nothing changes.
- Network: none.
- Docs: `references/cascade-security.md`.
