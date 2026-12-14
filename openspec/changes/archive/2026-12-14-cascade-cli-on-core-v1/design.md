# Design

## Context

See `proposal.md` for the motivation. The state of `main` that shapes the design:

- `.github/scripts/cascade/wiring/lib.sh` holds the fixed maps of the cascade. Two of its places
  follow the cli's files: the copy of the cli's pin reader (`pins_cli`) and the cli's rows of the
  table of recorded files (`mirror_sources`).
- The copy prints up to five rows: library from `go.mod`, the controller release and its install
  module from `internal/controller/pin.go`, and the opm catalog and core from
  `templates/minimal/cue.mod/module.cue`. Every row has the class `shipped`. One line of the copy
  names core at major 2, in two texts: the key of the block that it searches in the module file,
  and the key of the row.
- The cli's own `pins.sh` names the core key in the same one line. Its move changes both texts to
  `opmodel.dev/core@v1`. The cli's `pins.sh` sources no other file.
- The cli's reader leaves out a pin that it does not find, and takes a version that is not
  v-prefixed as an error. So for a module file that holds no core at major 1 it prints no core row
  and exits 0. The copy does the same. The controller's reader differs: it refuses such a tree.
- The table records three files of the cli: `.tasks/cascade/pins.sh`, `classes` and `cascade.sh`.
  The plan of the cli's move changes `pins.sh` and `cascade.sh` and fixes their bytes.
- The publish step refuses a push or a recreate when a recorded file on the receiver's `main` has
  another sha256 than the table of its own commit. The daily workflow `cascade-mirror-drift.yml`
  makes the same comparison with the table of `main` of this repo.
- The wiring suite holds byte copies of the recorded files of catalog_opm, of library and of
  opm-controller. For the cli it has one mirror case, whose tree is on core 2, and three more cases
  that read the same tree. The helper that holds recorded values against copies takes the receiver
  as an argument.
- A static case of the suite fails for a file named `*.sh` under `wiring/test/receivers/`.
- Library pins this repo at `ab6d03ca`. opm-controller, cli and core pin `70abeb08`. catalog_opm
  pins `bb1a288e`. The controller's move pins `cfb13749` when it merges. Every receiver has
  `CASCADE_DRY_RUN` set to `false`.
- The owner approved the plan of the cli's move. Its first slice, which holds the cli's cascade
  files, is in build.

## Goals / Non-Goals

**Goals:**

- Publish reads and names the core pin of the cli by the key that the cli's own reader uses after
  its move.
- No push of the cli's cascade is refused after its move.
- Each recorded sha256 of the cli is proven against a file, in the suite.
- A repo that has not moved its pin keeps its behaviour.

**Non-Goals:**

- A copy that reads core at both majors, or that refuses where the cli's reader prints no row. The
  copy reports what the cli's reader reports.
- Any change of the check that refuses a stale mirror, of an allow-list, of a workflow, of the
  resolver or of the pin rule.

## The rules

### The copy of the cli's pin reader

`pins_cli` MUST search `templates/minimal/cue.mod/module.cue` for the block
`"opmodel.dev/core@v1": {` and take the version of its `v:` line. It MUST print the core row with
the key `opmodel.dev/core@v1`, the name `core`, the class `shipped`, that version and no label. It
MUST print no core row, and exit 0, for a module file with no block under that key, and for a commit
with no such module file. For a version under that key that is not a v-prefixed version it MUST
exit 1 with the message `opmodel.dev/core@v1: not a v-prefixed version: <text>`. The rows of
library, of the controller, of its install module and of the opm catalog stand before the core row,
so they are on stdout when the copy fails. Those four rows, and the code that reads them, MUST stay
as they are.

A commit of the cli from before its move holds core at major 2 only in that module file. The copy
reports no core row for such a commit, and so does the cli's own reader after the move. Publish
reads the pins at two commits: the merge base of `origin/main` and the new tip, and the new tip.
Compute builds every new tip on `origin/main`, or merges `origin/main` into it. The cli's move
carries its files and its pin in one squash commit, so both commits that publish reads on the new
pin hold the move.

### The recorded files

`mirror_sources cli` MUST print these three lines, in this order:

| Path | sha256 |
| --- | --- |
| `.tasks/cascade/pins.sh` | `ff8aa759875a05499c6fab2a583918cd962ab8efefa356d44cacce165593d99f` |
| `.tasks/cascade/classes` | `4a0a74ffea8d3415b2edcb634ab143a7d84011bc7da0eecf39f3d66536d0e528` |
| `.tasks/cascade/cascade.sh` | `c86465a7094a2623b4b320f09998dae3de1296ed4876d9074aa047095f9505af` |

The second value is the value of today. The first and the third are new.

The suite MUST hold the three files as `pins.sh.copy`, `classes.copy` and `cascade.sh.copy` under
`.github/scripts/cascade/wiring/test/receivers/cli/`. A copy is data: nobody edits it, and its name
does not end in `.sh`, so the lint of this repo does not read it.

The build takes the three copies from the built branch of the cli's move, byte for byte:
`.tasks/cascade/pins.sh`, `.tasks/cascade/classes` and `.tasks/cascade/cascade.sh`. Before it copies
them, it MUST compare the sha256 of the three built files with the three values of the table above.
When one differs, the build MUST stop: the rows, the evidence files and this table follow first.
The evidence of this change holds the planned bytes of the three files, in
`evidence/01-cli-mirror-trial/`: `cli-pins.sh.copy`, `cli-classes.copy` and `cli-cascade.sh.copy`.

The cli's reader sources no other file. A case that runs the copy of the reader runs
`pins.sh.copy` from where it lies, as the cases of catalog_opm do.

The cases of the recorded files MUST go through the helper of `cases/bound.sh` that takes the
receiver as an argument. The change adds no helper for them.

### The comments

The comment above `publish_paths` and the comment of the mirror sources name where the mirrored
files come from. Both MUST say that the files of cli are the copies of the suite, the files of its
move to core 1.2.0. No comment names a commit of a receiver any more.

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

1. The first slice of the cli's move is built. The build of this change starts then, because the
   bytes of two recorded files come from that slice.
2. This change merges. Its squash commit is the commit that the cli pins.
3. The third slice of the cli's move pins that commit, and the cli's move merges. It carries the new
   `pins.sh` and `cascade.sh` and the new pin in one squash commit.

The cli's move also waits for the controller's release and for its install module on core 1. This
change does not wait for them: it can merge as soon as it is built and reviewed.

When a fix round of the cli's build changes its `pins.sh` or its `cascade.sh` before the second
step, the two rows of the table, the two copies and their evidence files follow in this change.

What is red between the second and the third step, read from the code:

- The daily run of `cascade-mirror-drift.yml` (06:23 UTC) fails. It prints two `DRIFT` lines and two
  error annotations for cli: `.tasks/cascade/pins.sh` and `.tasks/cascade/cascade.sh`. This change
  makes no file of another receiver red. The workflow is no required check. The cli's move waits
  for the controller, so this time can be longer than for the three partner changes before this
  one.
- Nothing else. Every receiver compares its `main` with the table of the commit that it pins. The
  cli pins `70abeb08` until its move, and that table holds the cli's files of today.

The other order MUST NOT be used. If the cli's files merged with the old pin, its publish step would
refuse every push and recreate, and the copy of its reader would report no core pin.

## Rollout

`references/cascade-pinning.md` is the procedure. For this change:

- The diff touches `wiring/lib.sh`, which `cascade-notify` and `cascade-publish` both read, and
  every receiver is live. `references/cascade-security.md` names the canary of a partner change:
  the repo that moves. Here it is cli.
- The dry-run checks: `CASCADE_DRY_RUN` of cli is set to `true` before its move merges. After the
  merge, `gh workflow run deps-cascade.yml -R open-platform-model/cli` succeeds, its `Compute` log
  shows `scripts from open-platform-model/.github <SHA>`, `Publish` is skipped, the mode and the
  action of the summary match `task -x deps:cascade` on the cli's `main`, the next pull request of
  the cli shows `cascade/freshness` and `cascade/settled`, and its cascade-task workflow passes at
  `<SHA>`. Then the variable goes back to `false`.
- The first live notify on the new pin is the cli's next release, which its move makes. That
  release wakes catalog_opm and opm-controller. Both hold a pin of the opm CLI, so both plan a
  `push`: the first live publish of catalog_opm on `bb1a288e` and of opm-controller on `cfb13749`.
  So three first live runs fall together at the cli's release, on three commits of this repo.
- The first live publish of the cli on the new pin that reads the table and the pin copy is the
  cli's next run whose action is `push` or `recreate`: the next release of library, of the
  controller, of its install module, of the opm catalog or of core. The road names one more library
  beta after the cli's release.
- The cli has one open pull request of the cascade today, made on the old pin for library's release
  1.0.0-beta.11. The cli's move carries the same library pin.
- Three earlier canaries are open. catalog_opm, library and opm-controller have each had no live
  publish on their pin. The pin rule holds every other repo on its old pin until both runs of a
  canary have succeeded. The owner decided this point for library and for the controller: each
  pinned as a further trial repo, with each first live run watched. This plan takes that answer for
  the cli, and the proposal names the point under the owner steps. This change moves no pin, so its
  merge breaks no rule.

## Research & Decisions

The decisions stand in `decisions.md`. This section holds what the research found.

### What the cli's own reader prints

**Context**: The copy must print what the cli's reader prints after the move.
**Explored**: The cli's planned `pins.sh`, run in the trial beside the edited copy:
`evidence/01-cli-mirror-trial/README.md`.
**Finding**: The reader searches the module file of the minimal template for the block of
`opmodel.dev/core@v1`. With no such block, or no such file, it prints no core row and exits 0. A
version that is not v-prefixed is an error, after the rows before the core row. The edited copy
prints the same rows and the same refusal on all four trees.

### The bytes of the cli's files

**Context**: The recorded values must be the sha256 of files that the cli's move will hold.
**Explored**: The approved plan of the cli's move and its `main` at `659500a4`.
**Finding**: The planned `pins.sh` and `cascade.sh` have the two sha256 that the cli's plan names.
Each differs from the file of `main` in one line: the core key. `classes` on `main` has the value
that the table records today, and the values that the table records today for `pins.sh` and
`cascade.sh` are the sha256 of those files on `main`. The planned `cascade.sh` writes the same paths
as before, so the allow-list stays.

### What a merge here makes red

**Context**: The security text says that only the daily drift run is red between the two merges.
**Explored**: The mirror check of publish, the drift script and the pins of every repo.
**Finding**: Publish reads the table of the commit that the receiver pins, and the drift check reads
the table of `main`. No repo pins a commit with the new rows before the cli's move. Only the daily
drift check is red, for two files of the cli.

### Who the cli's release wakes

**Context**: The pin rule asks for a live publish and a live notify of a canary.
**Explored**: The map of notify targets in `wiring/lib.sh`, and the runs of the three earlier
canaries.
**Finding**: A release of the cli wakes catalog_opm and opm-controller, and no other repo. Both hold
the release-tool pin of the opm CLI, so each plans a `push` for a new cli release. No run of
catalog_opm on `bb1a288e` and no run of library on `ab6d03ca` has run `Publish` live.

### The trial

**Context**: The design rests on the form of the edit and on cases that the suite can hold.
**Explored**: The edit and 14 draft cases on a scratch clone at `cfb13749`:
`evidence/01-cli-mirror-trial/README.md`.
**Finding**: The suite passes with the edit, the three copies and the draft cases: 987 cases. With
the edit alone, one existing case fails: the case of the cli whose tree is on core 2. That case
keeps its place with a tree on core 1. `shellcheck` 0.11.0 is clean on the edited files.

## Decisions

The decisions of this change stand in `decisions.md`.

## Risks / Trade-offs

- A fix round of the cli's build that changes one byte of its `pins.sh` or `cascade.sh` makes a
  recorded value and its copy wrong. The first task of this change catches it before the build. After
  the merge, a second change here must merge before the cli can pin.
- The drift run is red for longer than for the earlier partner changes when this change merges
  early, because the cli's move waits for the controller's release. The reference text says what is
  red.
- The suite never runs publish as cli. The text and the tag check of publish for the cli's core pin
  at major 1 first meet real code at the cli's first live publish on the new pin.
- Both readers report no core row for a commit of the cli from before its move. Publish on the new
  pin reads no such commit, because every new tip holds `main`. If it ever did, it would take core
  for a new pin of the plan, and name no wrong version.
- The cli pins the new commit while three earlier canaries have had no live publish, and its release
  starts the first live publish of two of them. A fault of publish then shows in catalog_opm and in
  opm-controller at once. Each fails closed: a refused publish pushes nothing.

## Seam map

Settled at Architecture design.

| Part | Its tests go through | Catches | Misses | Outside systems |
| --- | --- | --- | --- | --- |
| The cli's pin mirror | `wiring/pins.sh` with `CASCADE_PINS_REPO=cli`, and the copy of the cli's own `pins.sh`, both run on the same small git repos, in `cases/bound.sh` of `bash .github/scripts/cascade/wiring/test/run.sh` | The core row under the key of major 1, no core row for a tree that is still on core 2 or that has no module file of the minimal template, a version that is not v-prefixed, any row or refusal on which the mirror and the cli's reader differ | That the copy in the suite is the file on the cli's `main` | Git: a local repo made by the case |
| The recorded files of the cli | `mirror_sources cli` of `wiring/lib.sh`, held against the sha256 of the three copies, in `cases/bound.sh`, and the list of the lint in `cases/static.sh` | A recorded value that is not the sha256 of its copy, a check that cannot fail, a copy that the lint would read | That the copies are the files on the cli's `main`: the first task holds the built files against the values of this plan, and the drift check shows it after both merges | None |
| Publish for a plan of the cli | Not proven by a test | Nothing | The suite runs publish only as the sandbox repo. Publish judges every path by the receiver's allow-list, so a run as cli needs a toy repo with the cli's layout. The one input of publish that this change alters, the pin report, is proven through the row The cli's pin mirror | The first live publish of the cli on the new pin |
| What GitHub runs | Not proven by a test | Nothing | No sandbox proves a change of the cascade. The rollout proves it: the dry-run checks, the first live notify and the first live publish of the canary | GitHub Actions |

The three critical behaviours of the change each have a row that catches them: the pin report of
the mirror and its refusal by The cli's pin mirror, and the recorded values by The recorded files
of the cli. No behaviour of the change is left without a row.

## Interface sheet

Settled at Program design.

### The cli's pin mirror

Names that a caller uses:

- `bash .github/scripts/cascade/wiring/pins.sh WORKTREE|<git ref>`, with the environment variable
  `CASCADE_PINS_REPO=cli`
- The copy of the cli's reader: `bash <folder>/pins.sh.copy WORKTREE|<git ref>`, run inside the
  checkout that it reads

What a caller must know:

- Both print one row for each pin, with tabs between the five fields: the pin key, the display name,
  the class, the version and the labels. Every row of the cli has the class `shipped` and no label.
- The rows come in this order, each only when its file holds the pin: library from `go.mod`, the
  controller release and the opm-controller module from `internal/controller/pin.go`, the opm
  catalog and core from `templates/minimal/cue.mod/module.cue`.
- The core row has the key `opmodel.dev/core@v1` and the name `core`. Its version is the `v:` of the
  block `"opmodel.dev/core@v1": {` in `templates/minimal/cue.mod/module.cue`. The row is there only
  when that block is there. A module file that pins core at another major only gives no core row,
  and exit 0.
- Both exit 1 with the message `pins.sh: opmodel.dev/core@v1: not a v-prefixed version: <text>` when
  the version under the key is not a v-prefixed version. The rows before the core row are on stdout
  then.
- The mirror reads commits only: `WORKTREE` means `HEAD`. The cli's reader reads the disk for
  `WORKTREE`. On a clean tree both read the same files.

What the part hides: how each reader finds the version in `go.mod`, in the pin file and in the
module file.

### The recorded files of the cli

Names that a caller uses:

- `mirror_sources cli`
- The three files under `.github/scripts/cascade/wiring/test/receivers/cli/`: `pins.sh.copy`,
  `classes.copy` and `cascade.sh.copy`

What a caller must know:

- `mirror_sources` prints one line for each recorded file: the path in the receiver, a space, and
  the sha256. The cli has three lines.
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

- That the wiring suite holds byte copies of the cli's three recorded files, proves the table
  against them and runs the copy of the cli's reader beside the mirror:
  `references/cascade-security.md`, in the part on keeping the mirrors in step.

### Changed

- How a mirror is checked: the suite does it for all four receivers. Search the docs for "To check a
  mirror".
- Which copies the suite holds: three files of catalog_opm, four of library, four of opm-controller
  and three of cli. Search the docs for "The wiring suite holds a byte copy".

### Retired

none

### Removed

none

## Slices

### S1: the cli's mirror follows its move to core 1

Delivers: The cli on core 1; A cli tree that is still on core 2; A cli tree with no module file of the minimal template; A malformed core version of the cli; Each recorded value of the cli is the sha256 of its copy; A recorded value of the cli that no copy has; The folder of the cli's copies holds no script name; The copy and the mirror agree on the cli on core 1; The copy and the mirror agree on a cli tree on core 2; The copy and the mirror agree on a tree with no module file of the minimal template; The copy and the mirror both refuse a malformed version of the cli
Seam: The cli's pin mirror; The recorded files of the cli
May affect: .github/scripts/cascade/wiring/test/cases/bound.sh; .github/scripts/cascade/wiring/test/cases/static.sh
Depends on: none
Done when: the wiring suite passes with a case in which the copy of the cli's reader and the mirror print the same rows for a commit whose minimal template pins `opmodel.dev/core@v1` at `v1.2.0`, and with one case for each of the three recorded files of the cli whose sha256 equals the sha256 of its copy.
Evidence: evidence/01-cli-mirror-trial/README.md (the trial of the edit and of the cases on a scratch clone, and the reads of the cli's files); evidence/01-cli-mirror-trial/cli-pins.sh.copy (the planned bytes of the cli's pin reader after its move); evidence/01-cli-mirror-trial/cli-classes.copy (the bytes of its classes file); evidence/01-cli-mirror-trial/cli-cascade.sh.copy (the planned bytes of its cascade task after its move); evidence/01-cli-mirror-trial/cli-files-sha256.txt (the sha256 of the three files); evidence/01-cli-mirror-trial/trial-edit.diff (a draft of the edit); evidence/01-cli-mirror-trial/trial-cases.sh.txt (drafts of the cases)
