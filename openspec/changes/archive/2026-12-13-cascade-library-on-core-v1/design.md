# Design

## Context

See `proposal.md` for the motivation. The state of `main` that shapes the design:

- `.github/scripts/cascade/wiring/lib.sh` holds the fixed maps of the cascade. Two of its places
  follow library's files: the copy of library's pin reader (`pins_library`) and library's rows of
  the table of recorded files (`mirror_sources`).
- The copy reads the Go constant `DefaultSchemaModule` of `opm/schema/loader.go` and takes the text
  behind `opmodel.dev/core@` as the version. That code fits every major. Only two texts name core at
  major 2: the key of the row and the message of the refusal.
- Library's own `pins.sh` takes the key of the core row from the variable `CORE_KEY` of the `lib.sh`
  that it sources, and the version from the constant. Its move changes `CORE_KEY` and leaves
  `pins.sh` as it is.
- The table records four files of library: `.tasks/cascade/pins.sh`, `lib.sh`, `classes` and
  `cascade.sh`. Library's approved plan changes `lib.sh` and `cascade.sh` and fixes their bytes.
- The publish step refuses a push or a recreate when a recorded file on the receiver's `main` has
  another sha256 than the table of its own commit. The daily workflow `cascade-mirror-drift.yml`
  makes the same comparison with the table of `main` of this repo.
- The wiring suite holds byte copies of the recorded files of catalog_opm only. For library it has
  one case, whose tree is on core 2.
- A static case of the suite fails for a file named `*.sh` under `wiring/test/receivers/`.
- Library, opm-controller, cli and core pin this repo at `70abeb08`. catalog_opm pins `bb1a288e`.
  Every receiver has `CASCADE_DRY_RUN` set to `false`.

## Goals / Non-Goals

**Goals:**

- Publish names the core pin of library by the key that library's own reader prints after its move.
- No push of library's cascade is refused after its move.
- Each recorded sha256 of library is proven against a file, in the suite.
- A repo that has not moved its pin keeps its behaviour.

**Non-Goals:**

- The copies and the recorded files of opm-controller and cli. Each follows its own move.
- A copy that takes the key from the major of the constant, or that refuses a constant of another
  major. Library's own reader does neither, and the copy reports what library's reader reports.
- Any change of the check that refuses a stale mirror, of an allow-list, of a workflow, of the
  resolver or of the pin rule.

## The rules

### The copy of library's pin reader

`pins_library` MUST print the core row with the key `opmodel.dev/core@v1`, the name `core`, the
class `shipped`, the version that the constant names and the label `need-human-review`. It MUST
print no core row for a commit with no `opm/schema/loader.go` or with no such constant. For a
version that is not a v-prefixed version it MUST fail with the message
`opmodel.dev/core@v1 at <ref> reads '<text>', not a v-prefixed version`. The row of the opm catalog
and the code that reads the constant MUST stay as they are.

The key is fixed text, as in library's own files after the move. So for a commit whose constant
still names a core 2 release, the copy prints that version under the key of major 1. Library's own
reader prints the same row. Publish reads the pins at two commits: the merge base of `origin/main`
and the new tip, and the new tip. Library's move carries its files and its pin in one squash commit,
so a tip that the bot builds on that `main` has a merge base that holds the move. Library has no
open cascade pull request today. A cascade branch that is older than the move and does not hold
`main` would be the one way to such a commit, and the risk list names it.

### The recorded files

`mirror_sources library` MUST print these four lines, in this order:

| Path | sha256 |
| --- | --- |
| `.tasks/cascade/pins.sh` | `4b18bf587622e5a06276e8f92d32ab5658494367f259e0ef50f5a024cfd84382` |
| `.tasks/cascade/lib.sh` | `6e8972723694ea9a0ce4417ef4df63f5575f0336bdbf034b551da4aac0659253` |
| `.tasks/cascade/classes` | `e9c3926e0f2b7324e4d9770b553ecac24df39273813eb33cf60716ef43f54c10` |
| `.tasks/cascade/cascade.sh` | `d9deadcbb77a9884335bede1523758591a8e75fbb070996df489bfdc015576eb` |

The first and the third value are the values of today. The second and the fourth are new.

The suite MUST hold the four files as `pins.sh.copy`, `lib.sh.copy`, `classes.copy` and
`cascade.sh.copy` under `.github/scripts/cascade/wiring/test/receivers/library/`. The build copies
them, byte for byte, from the evidence of this change: `evidence/01-library-mirror-trial/`,
`library-pins.sh.copy`, `library-lib.sh.copy`, `library-classes.copy` and `library-cascade.sh.copy`.
A copy is data: nobody edits it, and its name does not end in `.sh`, so the lint of this repo does
not read it.

Library's reader sources the `lib.sh` of its own folder. A case that runs the copy of the reader
MUST first lay `pins.sh.copy` and `lib.sh.copy` side by side in its fixture folder, as `pins.sh` and
`lib.sh`, and run the reader from there.

### The helper of the recorded files

The helper of `cases/bound.sh` that prints each recorded path whose sha256 differs from its copy
MUST take the receiver as an argument and read the copies of that receiver's folder under
`wiring/test/receivers/`. The three cases of catalog_opm MUST pass through it as they do today.

### The comments

The comment above `publish_paths` and the comment of the mirror sources name where the mirrored
files come from. Both MUST say that the files of library are the copies of the suite, the files of
its move to core 1.2.0. No comment names a commit of library any more.

### Command syntax, exit codes and requests

No command gains or loses an argument, an environment variable or an exit code:

- `bash .github/scripts/cascade/wiring/pins.sh WORKTREE|<git ref>`, with `CASCADE_PINS_REPO` set to
  the receiver: exit 0 with one row for each pin, 1 for an unknown ref or receiver or a malformed
  pin, 2 for a usage error.
- `bash .github/scripts/cascade/wiring/mirror-drift.sh [<receiver>...]`: exit 0 when every file
  matches, 1 for a drift or a file that it cannot read, 2 for an unknown receiver.
- `bash .github/scripts/cascade/wiring/receive-publish.sh`: as today.

The change adds no network request. No workflow trigger, job name, permission or timeout changes.

## The order of the two merges

1. This change merges. Its squash commit is the commit that library pins.
2. Library's move merges. It carries the new `lib.sh` and `cascade.sh` and the new pin in one squash
   commit.

What is red between the two merges, read from the code:

- The daily run of `cascade-mirror-drift.yml` (06:23 UTC) fails. It prints two `DRIFT` lines and two
  error annotations for library: `.tasks/cascade/lib.sh` and `.tasks/cascade/cascade.sh`. The other
  twelve files print `ok`. The workflow is no required check.
- Nothing else. Every receiver compares its `main` with the table of the commit that it pins. Library
  pins `70abeb08` until its move, and that table holds library's files of today.

When both merges fall between two daily runs, no run is red.

The other order MUST NOT be used. If library's files merged with the old pin, its publish step would
refuse every push and recreate.

## Rollout

`references/cascade-pinning.md` is the procedure. For this change:

- The diff touches `wiring/lib.sh`, which `cascade-notify` and `cascade-publish` both read, and
  every receiver is live. `references/cascade-security.md` names the canary of a partner change:
  the repo that moves. Here it is library.
- The dry-run checks: `CASCADE_DRY_RUN` of library is set to `true` before its move merges. After
  the merge, `gh workflow run deps-cascade.yml -R open-platform-model/library` succeeds, its
  `Compute` log shows `scripts from open-platform-model/.github <SHA>`, `Publish` is skipped, the
  mode and the action of the summary match `task -x deps:cascade` on library's `main`, the next pull
  request of library shows `cascade/freshness` and `cascade/settled`, and its cascade-task workflow
  passes at `<SHA>`. Then the variable goes back to `false`.
- The first live notify on the new pin is library's next release, which its move makes.
- The first live publish on the new pin is library's next run whose action is `push` or `recreate`.
  A run with nothing to move skips `Publish`.
- The canary of the last change is catalog_opm, and it has had no live publish on its pin. The pin
  rule holds every other repo on its old pin until that run has succeeded. The proposal puts this
  point to the owner under the owner steps. This change moves no pin, so its merge breaks no rule.

## Research & Decisions

The decisions stand in `decisions.md`. This section holds what the research found.

### What library's own reader prints

**Context**: The copy must print what library's reader prints after the move.
**Explored**: Library's `pins.sh` on its `main` and its planned `lib.sh`, run in the trial beside
the edited copy: `evidence/01-library-mirror-trial/README.md`.
**Finding**: The reader takes the key from `CORE_KEY` and the version from the constant. It prints
no core row with no loader file. It refuses only a version that is not v-prefixed. For a constant
of core 2 it prints that version under the key of major 1. The edited copy prints the same rows and
the same refusal on all four trees.

### The bytes of library's files

**Context**: The recorded values must be the sha256 of files that library's move will hold.
**Explored**: Library's approved plan and its `main` at `cefa0d12`.
**Finding**: The planned `lib.sh` and `cascade.sh` are the result of library's planned patch on its
`main`, and their sha256 equal the two values of library's plan. `pins.sh` and `classes` on `main`
have the values that the table records today.

### What a merge here makes red

**Context**: The security text says that only the daily drift run is red between the two merges.
**Explored**: The mirror check of publish, the drift script and the pins of every repo.
**Finding**: Publish reads the table of the commit that the receiver pins, and the drift check reads
the table of `main`. No repo pins a commit with the new rows before library's move. Only the daily
drift check is red, for two files of library.

### The trial

**Context**: The design rests on the form of the edit and on cases that the suite can hold.
**Explored**: The edit and 13 draft cases on a scratch clone at `bb1a288e`:
`evidence/01-library-mirror-trial/README.md`.
**Finding**: The suite passes with the edit, the four copies and the draft cases: 958 cases. With
the edit alone, one existing case fails: the case of library whose tree is on core 2. The draft
cases take its place. `shellcheck` 0.11.0 is clean on the edited files.

### The canary of the last change

**Context**: The pin rule holds every repo on its old pin while a canary is open.
**Explored**: The publish job of catalog_opm's cascade workflow and the pin rule.
**Finding**: The publish job runs only for the actions `push`, `recreate`, `close`, `conflict` and
`too_long`. The catalog's daily run has nothing to move, so it makes no live publish. The next one
comes with a release of the cli or of core.

## Decisions

The decisions of this change stand in `decisions.md`.

## Risks / Trade-offs

- A fix round of library's build that changes one byte of its `lib.sh` or `cascade.sh` after this
  change merged makes a recorded value and its copy wrong. A second change here must then merge
  before library can pin.
- A reader of the red drift run who does not know the order can take it for a fault. The reference
  text says what is red, and for how long.
- The suite never runs publish as library. The text and the tag check of publish for library's core
  pin at major 1 first meet real code at library's first live publish on the new pin.
- For a commit of library before its move, the copy and library's reader both print a core 2 version
  under the key of major 1. Publish on the new pin reads such a commit only as the merge base of a
  cascade branch that is older than the move and does not hold `main`. Library has no open cascade
  pull request today.
- The helper of the recorded files changes its arguments, so the three cases of catalog_opm change
  their calls.

## Seam map

Settled at Architecture design.

| Part | Its tests go through | Catches | Misses | Outside systems |
| --- | --- | --- | --- | --- |
| Library's pin mirror | `wiring/pins.sh` with `CASCADE_PINS_REPO=library`, and the copies of library's own `pins.sh` and `lib.sh`, both run on the same small git repos, in `cases/bound.sh` of `bash .github/scripts/cascade/wiring/test/run.sh` | The core row under the key of major 1, no core row with no loader file, a version that is not v-prefixed, any row or refusal on which the mirror and library's reader differ | That the copies in the suite are the files on library's `main` | Git: a local repo made by the case |
| The recorded files of library | `mirror_sources library` of `wiring/lib.sh`, held against the sha256 of the four copies, in `cases/bound.sh`, and the list of the lint in `cases/static.sh` | A recorded value that is not the sha256 of its copy, a check that cannot fail, a copy that the lint would read | That the copies are the files on library's `main`: library's own build holds its files against the values of its plan, and the drift check shows it after both merges | None |
| Publish for a plan of library | Not proven by a test | Nothing | The suite runs publish only as the sandbox repo. Publish judges every path by the receiver's allow-list, so a run as library needs a toy repo with library's layout. The one input of publish that this change alters, the pin report, is proven through the row Library's pin mirror | The first live publish of library on the new pin |
| What GitHub runs | Not proven by a test | Nothing | No sandbox proves a change of the cascade. The rollout proves it: the dry-run checks, the first live notify and the first live publish of the canary | GitHub Actions |

The two critical behaviours of the change each have a row that catches them: the pin report of the
mirror by Library's pin mirror, and the recorded values by The recorded files of library. No
behaviour of the change is left without a row.

## Interface sheet

Settled at Program design.

### Library's pin mirror

Names that a caller uses:

- `bash .github/scripts/cascade/wiring/pins.sh WORKTREE|<git ref>`, with the environment variable
  `CASCADE_PINS_REPO=library`
- The copy of library's reader: `bash <folder>/pins.sh WORKTREE|<git ref>`, where `<folder>` holds
  `pins.sh.copy` as `pins.sh` and `lib.sh.copy` as `lib.sh`

What a caller must know:

- Both print one row for each pin, with tabs between the five fields: the pin key, the display name,
  the class, the version and the labels.
- The core row has the key `opmodel.dev/core@v1`, the name `core`, the class `shipped` and the label
  `need-human-review`. Its version is the text behind `opmodel.dev/core@` in the constant
  `DefaultSchemaModule` of `opm/schema/loader.go`. The row is there only when that file and that
  constant are there.
- The row of the opm catalog follows, with the class `test` and no label.
- Both exit 1 with the message `pins.sh: opmodel.dev/core@v1 at <ref> reads '<text>', not a
  v-prefixed version` when the version of the constant is not a v-prefixed version.
- The mirror reads commits only: `WORKTREE` means `HEAD`. Library's reader reads the disk for
  `WORKTREE`. On a clean tree both read the same files.
- Library's reader must run from a folder that holds its `lib.sh`.

What the part hides: how each reader finds the version in the Go file and in the module file.

### The recorded files of library

Names that a caller uses:

- `mirror_sources library`
- The four files under `.github/scripts/cascade/wiring/test/receivers/library/`: `pins.sh.copy`,
  `lib.sh.copy`, `classes.copy` and `cascade.sh.copy`

What a caller must know:

- `mirror_sources` prints one line for each recorded file: the path in the receiver, a space, and
  the sha256. Library has four lines.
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

- That the wiring suite holds byte copies of library's four recorded files, proves the table against
  them and runs the copy of library's reader beside the mirror: `references/cascade-security.md`, in
  the part on keeping the mirrors in step.

### Changed

- How a mirror is checked: the suite does it for catalog_opm and for library. Search the docs for
  "To check a mirror".
- Which copies the suite holds: three files of catalog_opm and four of library. Search the docs for
  "The wiring suite holds a byte copy".

### Retired

none

### Removed

none

## Slices

### S1: library's mirror follows its move to core 1

Delivers: Library on core 1; A library tree with no loader file; A malformed core version of library; Each recorded value of library is the sha256 of its copy; A recorded value of library that no copy has; The folder of library's copies holds no script name; The copy and the mirror agree on library on core 1; The copy and the mirror agree on a constant that names core 2; The copy and the mirror agree on a tree with no loader file; The copy and the mirror both refuse a malformed version of library
Seam: Library's pin mirror; The recorded files of library
May affect: .github/scripts/cascade/wiring/test/cases/bound.sh; .github/scripts/cascade/wiring/test/cases/static.sh
Depends on: none
Done when: the wiring suite passes with a case in which the copy of library's reader and the mirror print the same rows for a commit whose constant is `opmodel.dev/core@v1.2.0`, and with one case for each of the four recorded files of library whose sha256 equals the sha256 of its copy.
Evidence: evidence/01-library-mirror-trial/README.md (the trial of the edit and of the cases on a scratch clone, and the reads of library's files); evidence/01-library-mirror-trial/library-pins.sh.copy (the bytes of library's pin reader); evidence/01-library-mirror-trial/library-lib.sh.copy (the bytes of its lib.sh after its move); evidence/01-library-mirror-trial/library-classes.copy (the bytes of its classes file); evidence/01-library-mirror-trial/library-cascade.sh.copy (the bytes of its cascade task after its move); evidence/01-library-mirror-trial/library-files-sha256.txt (the sha256 of the four files); evidence/01-library-mirror-trial/trial-edit.diff (a draft of the edit); evidence/01-library-mirror-trial/trial-cases.sh.txt (drafts of the cases)
