# Design

## Context

See `proposal.md` for the motivation. The state of `main` that shapes the design:

- `.github/scripts/cascade/wiring/lib.sh` holds the fixed maps of the cascade. Two of its places
  follow the controller's files: the copy of the controller's pin reader (`pins_opm_controller`) and
  the controller's rows of the table of recorded files (`mirror_sources`).
- The copy prints up to four rows: library from `go.mod`, the opm catalog from the sample Platform,
  core from `test/fixtures/modules/hello/cue.mod/module.cue` and the opm CLI from
  `.opm-cli-version`. Two texts of it name core at major 2: the key of the block that it searches in
  the module file, and the key of the row.
- The controller's own `pins.sh` names the core key in the same two places. Its move changes both
  to `opmodel.dev/core@v1` and leaves the `lib.sh` that it sources as it is.
- The controller's reader takes a version that is empty or not v-prefixed as an error. So it
  refuses a module file that holds no core at major 1, after it printed the rows before the core
  row. The copy does the same, with the same message.
- The table records four files of the controller: `.tasks/cascade/pins.sh`, `lib.sh`, `classes` and
  `cascade.sh`. The plan of the controller's move changes `pins.sh` and `cascade.sh` and fixes
  their bytes.
- The publish step refuses a push or a recreate when a recorded file on the receiver's `main` has
  another sha256 than the table of its own commit. The daily workflow `cascade-mirror-drift.yml`
  makes the same comparison with the table of `main` of this repo.
- The wiring suite holds byte copies of the recorded files of catalog_opm and of library. For the
  controller it has one mirror case, whose tree is on core 2. The helper that holds recorded values
  against copies takes the receiver as an argument.
- A static case of the suite fails for a file named `*.sh` under `wiring/test/receivers/`.
- Library pins this repo at `ab6d03ca`. opm-controller, cli and core pin `70abeb08`. catalog_opm
  pins `bb1a288e`. Every receiver has `CASCADE_DRY_RUN` set to `false`.
- The plan of the controller's move is with the owner for review. It is not approved yet.

## Goals / Non-Goals

**Goals:**

- Publish reads and names the core pin of the controller by the key that the controller's own
  reader uses after its move.
- No push of the controller's cascade is refused after its move.
- Each recorded sha256 of the controller is proven against a file, in the suite.
- A repo that has not moved its pin keeps its behaviour.

**Non-Goals:**

- The copy and the recorded files of cli. They follow the move of cli.
- A copy of the pin report of the controller's install module. This repo holds none, and that
  module moves through the controller's own workflow.
- A copy that reads core at both majors, or that prints no row where the controller's reader
  refuses. The copy reports what the controller's reader reports.
- Any change of the check that refuses a stale mirror, of an allow-list, of a workflow, of the
  resolver or of the pin rule.

## The rules

### The copy of the controller's pin reader

`pins_opm_controller` MUST search `test/fixtures/modules/hello/cue.mod/module.cue` for the block
`"opmodel.dev/core@v1": {` and take the version of its `v:` line. It MUST print the core row with
the key `opmodel.dev/core@v1`, the name `core`, the class `test`, that version and no label. It
MUST print no core row for a commit with no such module file. For a module file with no version
under that key, or with a version that is not a v-prefixed version, it MUST exit 1 with the message
`test/fixtures/modules/hello/cue.mod/module.cue: no valid version for opmodel.dev/core@v1 (read
'<text>')`. The rows of library and of the opm catalog stand before the core row, so they are on
stdout when the copy fails. The rows of library, the opm catalog and the opm CLI, and the code
that reads them, MUST stay as they are.

A commit of the controller from before its move holds core at major 2 only in that module file. The
copy refuses such a commit, and so does the controller's own reader after the move. Publish reads
the pins at two commits: the merge base of `origin/main` and the new tip, and the new tip. Compute
builds every new tip on `origin/main`, or merges `origin/main` into it. The controller's move
carries its files and its pin in one squash commit, so both commits that publish reads on the new
pin hold the move.

### The recorded files

`mirror_sources opm-controller` MUST print these four lines, in this order:

| Path | sha256 |
| --- | --- |
| `.tasks/cascade/pins.sh` | `02c0bc4074e6de60b66888219c1f4cf3b128e6810176a2bf9d309409ea3cda51` |
| `.tasks/cascade/lib.sh` | `d72bca993a94d836cb91959b869fdeba5a0d9043a1263af0ecef7135d0f3b7aa` |
| `.tasks/cascade/classes` | `46419df9ba39b70d869e4be0dfc5fb539d6f874fa633df0a23c3923942eeb073` |
| `.tasks/cascade/cascade.sh` | `6ca180637889ce40d88b828da6209513274b8daace8851cb22f302f39729e750` |

The second and the third value are the values of today. The first and the fourth are new.

The suite MUST hold the four files as `pins.sh.copy`, `lib.sh.copy`, `classes.copy` and
`cascade.sh.copy` under `.github/scripts/cascade/wiring/test/receivers/opm-controller/`. The build
copies them, byte for byte, from the evidence of this change: `evidence/01-controller-mirror-trial/`,
`controller-pins.sh.copy`, `controller-lib.sh.copy`, `controller-classes.copy` and
`controller-cascade.sh.copy`. A copy is data: nobody edits it, and its name does not end in `.sh`,
so the lint of this repo does not read it.

The controller's reader sources the `lib.sh` of its own folder. A case that runs the copy of the
reader MUST first lay `pins.sh.copy` and `lib.sh.copy` side by side in its fixture folder, as
`pins.sh` and `lib.sh`, and run the reader from there.

The cases of the recorded files MUST go through the helper of `cases/bound.sh` that takes the
receiver as an argument. The change adds no helper for them.

### The comments

The comment above `publish_paths` and the comment of the mirror sources name where the mirrored
files come from. Both MUST say that the files of opm-controller are the copies of the suite, the
files of its move to core 1.2.0. No comment names a commit of opm-controller any more. The commit of
cli stays.

### Command syntax, exit codes and requests

No command gains or loses an argument, an environment variable or an exit code:

- `bash .github/scripts/cascade/wiring/pins.sh WORKTREE|<git ref>`, with `CASCADE_PINS_REPO` set to
  the receiver: exit 0 with one row for each pin, 1 for an unknown ref or receiver or a malformed
  pin, 2 for a usage error.
- `bash .github/scripts/cascade/wiring/mirror-drift.sh [<receiver>...]`: exit 0 when every file
  matches, 1 for a drift or a file that it cannot read, 2 for an unknown receiver.
- `bash .github/scripts/cascade/wiring/receive-publish.sh`: as today.

The change adds no network request. No workflow trigger, job name, permission or timeout changes.

## The order of the merges

1. The owner approves the plan of the controller's move. The build of this change starts after
   that, because the bytes of two recorded files come from that plan.
2. This change merges. Its squash commit is the commit that the controller pins.
3. The controller's move merges. It carries the new `pins.sh` and `cascade.sh` and the new pin in
   one squash commit.

When a review of the controller's plan changes its `pins.sh` or its `cascade.sh` before the second
step, the two rows of the table, the two copies and their evidence files follow in this change.

What is red between the second and the third step, read from the code:

- The daily run of `cascade-mirror-drift.yml` (06:23 UTC) fails. It prints two `DRIFT` lines and two
  error annotations for opm-controller: `.tasks/cascade/pins.sh` and `.tasks/cascade/cascade.sh`.
  The other twelve files print `ok`. The workflow is no required check.
- Nothing else. Every receiver compares its `main` with the table of the commit that it pins. The
  controller pins `70abeb08` until its move, and that table holds the controller's files of today.

When both merges fall between two daily runs, no run is red.

The other order MUST NOT be used. If the controller's files merged with the old pin, its publish
step would refuse every push and recreate, and the copy of its reader would refuse every commit.

## Rollout

`references/cascade-pinning.md` is the procedure. For this change:

- The diff touches `wiring/lib.sh`, which `cascade-notify` and `cascade-publish` both read, and
  every receiver is live. `references/cascade-security.md` names the canary of a partner change:
  the repo that moves. Here it is opm-controller.
- The dry-run checks: `CASCADE_DRY_RUN` of opm-controller is set to `true` before its move merges.
  After the merge, `gh workflow run deps-cascade.yml -R open-platform-model/opm-controller`
  succeeds, its `Compute` log shows `scripts from open-platform-model/.github <SHA>`, `Publish` is
  skipped, the mode and the action of the summary match `task -x deps:cascade` on the controller's
  `main`, the next pull request of the controller shows `cascade/freshness` and `cascade/settled`,
  and its cascade-task workflow passes at `<SHA>`. Then the variable goes back to `false`.
- The first live notify on the new pin is the controller's next release, which its move makes.
- The first live publish on the new pin that reads the table and the pin copy is the controller's
  next run whose action is `push` or `recreate`. A run with nothing to move skips `Publish`. A run
  whose action is `close`, `conflict` or `too_long` runs `Publish` live, and the table does not
  hold it. The controller has one open pull request of the cascade today, made on the old pin for
  library's release 1.0.0-beta.11. The controller's move carries the same library pin.
- Two earlier canaries are open. catalog_opm, on `bb1a288e`, and library, on `ab6d03ca`, have each
  had a live notify and no live publish. The pin rule holds every other repo on its old pin until
  both runs of a canary have succeeded. The proposal puts this point to the owner under the owner
  steps. This change moves no pin, so its merge breaks no rule.

## Research & Decisions

The decisions stand in `decisions.md`. This section holds what the research found.

### What the controller's own reader prints

**Context**: The copy must print what the controller's reader prints after the move.
**Explored**: The controller's planned `pins.sh` and the `lib.sh` of its `main`, run in the trial
beside the edited copy: `evidence/01-controller-mirror-trial/README.md`.
**Finding**: The reader searches the module file of the hello fixture for the block of
`opmodel.dev/core@v1`. With no such file it prints no core row. A version that is empty or not
v-prefixed is an error, after the rows before the core row. So the reader refuses a tree that is
still on core 2, where library's reader prints a row. The edited copy prints the same rows and the
same refusals on all four trees.

### The bytes of the controller's files

**Context**: The recorded values must be the sha256 of files that the controller's move will hold.
**Explored**: The plan of the controller's move and its `main` at `377f3a22`.
**Finding**: The planned `pins.sh` and `cascade.sh` are the result of the controller's planned patch
on its `main`, and their sha256 equal the two values of the controller's plan. `lib.sh` and
`classes` on `main` have the values that the table records today. The planned `cascade.sh` differs
from the file of `main` in the core key only, so the allow-list stays.

### The install module of the controller

**Context**: The controller's move also changes the pin report of its install module.
**Explored**: The table of recorded files, the deny-list and the security reference.
**Finding**: This repo holds no copy of that report and no row for it. The install module moves
through the controller's own workflow, and publish refuses every path under `modules/` of the
controller. So the partner change holds nothing for it.

### What a merge here makes red

**Context**: The security text says that only the daily drift run is red between the two merges.
**Explored**: The mirror check of publish, the drift script and the pins of every repo.
**Finding**: Publish reads the table of the commit that the receiver pins, and the drift check reads
the table of `main`. No repo pins a commit with the new rows before the controller's move. Only the
daily drift check is red, for two files of the controller.

### The commits that publish reads

**Context**: Both readers refuse a commit of the controller from before its move.
**Explored**: The prepare step of compute and the pin read of publish.
**Finding**: Compute builds every new tip on `origin/main` or merges `origin/main` into it. Publish
reads the merge base of `origin/main` and that tip, and the tip. After the move is on the
controller's `main`, both hold the move.

### The trial

**Context**: The design rests on the form of the edit and on cases that the suite can hold.
**Explored**: The edit and 15 draft cases on a scratch clone at `ab6d03ca`:
`evidence/01-controller-mirror-trial/README.md`.
**Finding**: The suite passes with the edit, the four copies and the draft cases: 973 cases. With
the edit alone, one existing case fails: the case of the controller whose tree is on core 2. The
draft cases take its place. `shellcheck` 0.11.0 is clean on the edited files.

### The earlier canaries

**Context**: The pin rule holds every repo on its old pin while a canary is open.
**Explored**: The runs of the cascade workflows of catalog_opm and library, and library's release.
**Finding**: Each run of catalog_opm on `bb1a288e` skipped `Publish`. Library's release
1.0.0-beta.11 ran `Notify downstream` with success on `ab6d03ca`, and its two runs of the cascade
workflow on that pin skipped `Publish`. A live publish of either needs a release of core, of the
catalog or of the cli.

## Decisions

The decisions of this change stand in `decisions.md`.

## Risks / Trade-offs

- A review of the controller's plan, or a fix round of its build, that changes one byte of its
  `pins.sh` or `cascade.sh` makes a recorded value and its copy wrong. Before this change merges,
  they follow here. After it, a second change here must merge before the controller can pin.
- A reader of the red drift run who does not know the order can take it for a fault. The reference
  text says what is red, and for how long.
- The suite never runs publish as opm-controller. The text and the tag check of publish for the
  controller's core pin at major 1 first meet real code at the controller's first live publish on
  the new pin.
- Both readers refuse a commit of the controller from before its move. Publish on the new pin reads
  no such commit, because every new tip holds `main`. If it ever did, it would refuse the plan with
  `the pin mirror failed at the merge base`, and name no wrong pin.
- The controller pins the new commit while two earlier canaries have had no live publish. The owner
  decides that point before the controller's move merges.

## Seam map

Settled at Architecture design.

| Part | Its tests go through | Catches | Misses | Outside systems |
| --- | --- | --- | --- | --- |
| The controller's pin mirror | `wiring/pins.sh` with `CASCADE_PINS_REPO=opm-controller`, and the copies of the controller's own `pins.sh` and `lib.sh`, both run on the same small git repos, in `cases/bound.sh` of `bash .github/scripts/cascade/wiring/test/run.sh` | The core row under the key of major 1, no core row with no module file of the hello fixture, a tree that is still on core 2, a version that is not v-prefixed, any row or refusal on which the mirror and the controller's reader differ | That the copies in the suite are the files on the controller's `main` | Git: a local repo made by the case |
| The recorded files of the controller | `mirror_sources opm-controller` of `wiring/lib.sh`, held against the sha256 of the four copies, in `cases/bound.sh`, and the list of the lint in `cases/static.sh` | A recorded value that is not the sha256 of its copy, a check that cannot fail, a copy that the lint would read | That the copies are the files on the controller's `main`: the controller's own build holds its files against the values of its plan, and the drift check shows it after both merges | None |
| Publish for a plan of the controller | Not proven by a test | Nothing | The suite runs publish only as the sandbox repo. Publish judges every path by the receiver's allow-list, so a run as opm-controller needs a toy repo with the controller's layout. The one input of publish that this change alters, the pin report, is proven through the row The controller's pin mirror | The first live publish of the controller on the new pin |
| What GitHub runs | Not proven by a test | Nothing | No sandbox proves a change of the cascade. The rollout proves it: the dry-run checks, the first live notify and the first live publish of the canary | GitHub Actions |

The three critical behaviours of the change each have a row that catches them: the pin report of
the mirror and its refusal by The controller's pin mirror, and the recorded values by The recorded
files of the controller. No behaviour of the change is left without a row.

## Interface sheet

Settled at Program design.

### The controller's pin mirror

Names that a caller uses:

- `bash .github/scripts/cascade/wiring/pins.sh WORKTREE|<git ref>`, with the environment variable
  `CASCADE_PINS_REPO=opm-controller`
- The copy of the controller's reader: `bash <folder>/pins.sh WORKTREE|<git ref>`, where `<folder>`
  holds `pins.sh.copy` as `pins.sh` and `lib.sh.copy` as `lib.sh`

What a caller must know:

- Both print one row for each pin, with tabs between the five fields: the pin key, the display name,
  the class, the version and the labels. No row of the controller has a label.
- The rows come in this order, each only when its file is there: library from `go.mod` (class
  `shipped`), the opm catalog from `config/samples/opmodel.dev_v1alpha1_platform.yaml` (class
  `test`), core, and the opm CLI from `.opm-cli-version` (class `release-tool`).
- The core row has the key `opmodel.dev/core@v1`, the name `core` and the class `test`. Its version
  is the `v:` of the block `"opmodel.dev/core@v1": {` in
  `test/fixtures/modules/hello/cue.mod/module.cue`. The row is there only when that file is there.
- Both exit 1 with the message `pins.sh: test/fixtures/modules/hello/cue.mod/module.cue: no valid
  version for opmodel.dev/core@v1 (read '<text>')` when that file holds no version under the key
  (`<text>` is empty) or a version that is not a v-prefixed version. The rows before the core row
  are on stdout then.
- The mirror reads commits only: `WORKTREE` means `HEAD`. The controller's reader reads the disk for
  `WORKTREE`. On a clean tree both read the same files.
- The controller's reader must run from a folder that holds its `lib.sh`.

What the part hides: how each reader finds the version in `go.mod`, in the sample Platform and in
the module file.

### The recorded files of the controller

Names that a caller uses:

- `mirror_sources opm-controller`
- The four files under `.github/scripts/cascade/wiring/test/receivers/opm-controller/`:
  `pins.sh.copy`, `lib.sh.copy`, `classes.copy` and `cascade.sh.copy`

What a caller must know:

- `mirror_sources` prints one line for each recorded file: the path in the receiver, a space, and
  the sha256. The controller has four lines.
- The copy of a path is the file with the last part of that path and `.copy` behind it.
- A recorded value is true when it is the sha256 of its copy. The suite fails, and names the path,
  when one differs.

What the part hides: nothing more. The copies are data.

## Libraries

Settled at Program design.

none

## Docs

Settled at Slices and tests.

### New

- That the wiring suite holds byte copies of the controller's four recorded files, proves the table
  against them and runs the copy of the controller's reader beside the mirror:
  `references/cascade-security.md`, in the part on keeping the mirrors in step.

### Changed

- How a mirror is checked: the suite does it for catalog_opm, for library and for opm-controller.
  Search the docs for "To check a mirror".
- Which copies the suite holds: three files of catalog_opm, four of library and four of
  opm-controller. Search the docs for "The wiring suite holds a byte copy".

### Retired

none

### Removed

none

## Slices

### S1: the controller's mirror follows its move to core 1

Delivers: The controller on core 1; A controller tree with no module file of the hello fixture; A controller tree that is still on core 2; A malformed core version of the controller; Each recorded value of the controller is the sha256 of its copy; A recorded value of the controller that no copy has; The folder of the controller's copies holds no script name; The copy and the mirror agree on the controller on core 1; The copy and the mirror agree on a tree with no module file of the hello fixture; The copy and the mirror both refuse a controller tree on core 2; The copy and the mirror both refuse a malformed version of the controller
Seam: The controller's pin mirror; The recorded files of the controller
May affect: .github/scripts/cascade/wiring/test/cases/bound.sh; .github/scripts/cascade/wiring/test/cases/static.sh
Depends on: none
Done when: the wiring suite passes with a case in which the copy of the controller's reader and the mirror print the same rows for a commit whose hello fixture pins `opmodel.dev/core@v1` at `v1.2.0`, and with one case for each of the four recorded files of the controller whose sha256 equals the sha256 of its copy.
Evidence: evidence/01-controller-mirror-trial/README.md (the trial of the edit and of the cases on a scratch clone, and the reads of the controller's files); evidence/01-controller-mirror-trial/controller-pins.sh.copy (the bytes of the controller's pin reader after its move); evidence/01-controller-mirror-trial/controller-lib.sh.copy (the bytes of its lib.sh); evidence/01-controller-mirror-trial/controller-classes.copy (the bytes of its classes file); evidence/01-controller-mirror-trial/controller-cascade.sh.copy (the bytes of its cascade task after its move); evidence/01-controller-mirror-trial/controller-files-sha256.txt (the sha256 of the four files); evidence/01-controller-mirror-trial/trial-edit.diff (a draft of the edit); evidence/01-controller-mirror-trial/trial-cases.sh.txt (drafts of the cases)
