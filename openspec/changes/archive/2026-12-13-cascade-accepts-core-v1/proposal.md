# Proposal

## Why

The repos move from `opmodel.dev/core@v2` to `opmodel.dev/core@v1` at core 1.2.0, one after the
other: catalog_opm first, then library, opm-controller and cli. The wiring code of the release
cascade names core at major 2 in fixed places. For a repo that has moved, three things then go
wrong:

- A core release reaches the repo with an expected version under the key of major 2. The repo looks
  the expected version up by the key that it pins, finds none, and does not wait for the registry.
- The breaking check knows core only at major 2. A core pin of major 1 that moves gets no
  `deps-cascade:breaking` label, whatever core's release notes say.
- The publish step reads the pins of a repo through a copy of that repo's pin reader. The copy for
  catalog_opm reads the key of major 2, so it reports no core pin for a catalog on core 1. Publish
  then names no core pin in the pull request text, and checks no core tag.

The publish step also refuses to push for a repo whose cascade files differ from the sha256 that
this repo records. The move of catalog_opm changes two of its three recorded files.

The owner decided the step in the approved road to version 1 of the tools (stage 3): "The cascade
wiring accepts core version 1", and "After each move, the cascade mirror of that repo is refreshed
in the org workflow repo." The tracker of that road is open-platform-model/.github#38.

## What Changes

- The expected pair of a core release names core at the module major of the tag's own version: the
  tag `v1.2.1` gives `opmodel.dev/core@v1=v1.2.1`, and a tag of major 2 gives the pair of today.
- The breaking check reads the releases of `core` for a pin of `opmodel.dev/core` at any module
  major.
- The copy of catalog_opm's pin reader reads the core pin under `opmodel.dev/core@v1`, as
  catalog_opm's own reader does after its move.
- The table of recorded files holds the sha256 of catalog_opm's `pins.sh` and `cascade.sh` after
  its move. The value of `classes` stays.
- The wiring suite holds a byte copy of those three files. It proves each recorded value against
  its copy, and it runs the copy of the catalog's reader beside the mirror on the same commits.
- `references/cascade-security.md` says what the partner change of a later move holds, the order of
  the two merges, and what is red in between.

### In scope

- `.github/scripts/cascade/wiring/lib.sh`: the pair, the changelog map, the catalog's pin copy, the
  catalog's rows of the table, and the comment that names the commits the copies were read from.
- `.github/scripts/cascade/wiring/test/`: new cases in `cases/lib.sh`, `cases/compute.sh`,
  `cases/bound.sh` and `cases/static.sh`, and the three copies under `receivers/catalog_opm/`.
- `references/cascade-security.md`.

### Out of scope

- The copies of the pin readers of library, opm-controller and cli, and their rows of the table.
  Each changes with that repo's own move, as a small partner change of the same form. Their plans
  do not exist yet, so the bytes of their files are not fixed.
- The resolver. It reads core at any major already, and it accepts a core tag on the branch of its
  major since the change `cascade-core-major-branch`.
- `.github/workflows/cascade-resolver-live.yml`, which asks the real registry for core at major 2.
  Core 2 is still released, so the check stays true.
- Every workflow file and both action files.
- A move of any pin of the org workflows in another repo. catalog_opm's own move carries its pin.
- The setting of a repo variable, a ruleset or an Environment.

### Callers

Each of catalog_opm, library, opm-controller and cli runs the wiring code at the commit of this
repo that it pins, through `cascade-receive.yml`, `cascade-gates.yml` and the two actions
`cascade-notify` and `cascade-publish`. Core calls `cascade-notify` only. A merge here changes
nothing in a repo until that repo moves its pin. The first repo to pin this change is catalog_opm,
in its own move to core 1.2.0.

The expected pair is built by the repo that receives a release, in the payload check of its
`compute` and `publish` jobs. The notify job of a sender sends only the source and the tags. So core
needs no new pin for this change, on `main` or on `v1`.

### Owner steps

No task of this change makes these. The session that runs the road makes them, on the owner's word:

- The rollout by `references/cascade-pinning.md`. The diff touches `wiring/lib.sh`, which both
  actions read, and every receiver runs live, so one live receiver is the canary. It is catalog_opm,
  which pins the squash commit of this change in its own move.
- The dry-run checks of the canary need the repo variable `CASCADE_DRY_RUN` of catalog_opm set to
  `true` before its move merges, and set back to `false` after the checks.

### Dependencies

- Depends on: no other change of this repo. The bytes of catalog_opm's files come from the plan of
  its move (`move-to-core-v1` in catalog_opm), and they stand in the evidence of this change.
- Depended on by: the move of catalog_opm, whose last slice pins the squash commit of this change.
  This change merges first, as `references/cascade-security.md` asks.
- Between the two merges, the daily run of `cascade-mirror-drift.yml` is red for two files of
  catalog_opm. No publish is refused in that time: each repo compares its `main` with the table of
  the commit that it pins, and catalog_opm's move carries its new files and its new pin in one
  squash commit.

### Task sections

The work is cut into two sections of `tasks.md`, and each one ends with every validation gate
green:

1. A core release names its own major.
2. The catalog's mirror follows its move to core 1.

## User stories

- As a maintainer of a repo on core 1, I want a core 1 release to reach my repo with its expected
  version, so that the cascade waits for the registry and moves my pin in the same run.
- As a maintainer of a repo on core 1, I want a breaking core release to label my cascade pull
  request, so that I retitle it before the merge.
- As the owner of the org, I want publish to name and check the core pin of a moved repo, so that no
  core tag reaches a pull request without the tag check.
- As a maintainer of the cascade, I want each recorded sha256 proven against a file in the suite, so
  that a wrong value fails a test and not a publish.
- As a maintainer of a repo that is still on core 2, I want my cascade to behave as it does today.

## Enhancement

None.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `cascade-receive`: the expected pair of a core tag names the major of the tag; the breaking check
  reads core's releases for a core pin at any major; the mirror of catalog_opm reads core at
  major 1.
- `cascade-resolver-checks`: the wiring suite holds a byte copy of catalog_opm's three recorded
  files, proves the recorded values against them, and runs the copy of the reader beside the mirror.

## Impact

- Security: the pin copy decides which pins publish names and checks, and the recorded sha256
  decide when publish refuses to push. The design marks three behaviours as critical and names what
  their tests catch and miss. The hash check and the allow-list get no weaker: no path is added to
  an allow-list, and the check that refuses a stale mirror does not change.
- Code: four places of `.github/scripts/cascade/wiring/lib.sh`.
- Tests: the wiring suite gains cases in four case files and three data files. The resolver suite
  does not change.
- A repo that is still on core 2: nothing changes until it moves its pin. After that, a core 2 tag
  gives the same pair as today. A core 1 tag gives a pair that the repo does not look up, so its
  task passes no expected version, where today it passes one that the resolver ignores with a note.
- Network: none. The check reads the release list of `core` that `compute` and `publish` fetch
  today.
- Docs: `references/cascade-security.md`.
