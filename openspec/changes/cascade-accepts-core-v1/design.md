# Design

## Context

See `proposal.md` for the motivation. The state of `main` that shapes the design:

- `.github/scripts/cascade/wiring/lib.sh` holds the fixed maps of the cascade. Four of its places
  name core at major 2 for catalog_opm's move: the expected pair of the source `core`, the changelog
  map of the breaking check, the key in the copy of catalog_opm's pin reader, and the table of
  recorded files (through the sha256 of files that hold the key).
- The expected pair is built in `validate_payload`, which the `compute` and the `publish` job of a
  receiver call. The notify job of a sender sends only `source` and `tags`. So the pair is always
  built by the code of the commit that the receiver pins.
- A receiver's own task reads the pair by the pin key that it holds. All four receivers do so.
- The breaking check maps a moved pin key to a repo and a tag prefix, and reads that repo's release
  list. It skips a key that the map does not know, with no warning.
- The publish step reads the pins of a receiver through a copy of that receiver's `pins.sh`
  (`receiver_pins`), and it refuses a push or a recreate when a recorded file on the receiver's
  `main` has another sha256 than the table (`mirror_sources`) of its own commit. The daily workflow
  `cascade-mirror-drift.yml` makes the same comparison with the table of `main` of this repo.
- The resolver's own map from a pin key to a repo (`tag_source`) reads core at any major.
- Every receiver pins this repo at `70abeb08` and has `CASCADE_DRY_RUN` set to `false`.
- The plan of catalog_opm's move fixes the bytes of its `pins.sh` and `cascade.sh` after the move.
  `classes` does not change.

## Goals / Non-Goals

**Goals:**

- A core release of major 1 reaches a receiver on core 1 with an expected version that the receiver
  finds.
- A moved core pin of major 1 gets its breaking check.
- Publish names and checks the core pin of catalog_opm after its move.
- Each recorded sha256 of catalog_opm is proven against a file, in the suite.
- A receiver that is still on core 2 keeps its behaviour.

**Non-Goals:**

- The copies and the recorded files of library, opm-controller and cli. Each follows its own move.
- A copy of a pin reader that accepts both majors. It would report a core row where the receiver's
  own reader reports none, which breaks the rule that both report the same rows. It would save no
  later change, because the recorded sha256 must follow each receiver's files anyway.
- Any change of the check that refuses a stale mirror, of an allow-list, of a workflow or of the
  resolver.

## The rules

### The expected pair

For the source `core`, `expect_pair <source> <tag>` MUST print `opmodel.dev/core@<major>=<tag>`,
where `<major>` is the text of the tag from its `v` to its first dot (`v1` for `v1.2.1`, `v2` for
`v2.0.0-beta.5`). For a core tag that does not start with `v`, one or more digits and a dot, it MUST
print nothing and return 1. Every other source keeps its pair.

`validate_payload` accepts a tag only when it has the release shape of its source, before it builds
the pair. So the return 1 cannot occur there. The pair is built from the last tag of the payload, as
today.

### The breaking check

`changelog_source <pin key>` MUST print `core ` (the repo `core` and an empty tag prefix) for a key
of the form `opmodel.dev/core@v` followed by a digit, by the same pattern as `tag_source` of the
resolver. The key `opmodel.dev/core` with no major MUST return 1, as a third-party module does.
Every other key keeps its answer.

The check compares the versions of one pin key. A core release of another major is outside the
range of a pin by its version, so the release list of `core` MAY hold both majors.

### The copy of the catalog's pin reader

`pins_catalog_opm` MUST read the core pin under the key `opmodel.dev/core@v1`. It MUST print no
core row for a commit whose module file holds no such key, and it MUST fail for a version that is
not a v-prefixed version. This is what catalog_opm's own `pins.sh` does after its move.

### The recorded files

`mirror_sources catalog_opm` MUST print these three lines, in this order:

| Path | sha256 |
| --- | --- |
| `.tasks/cascade/pins.sh` | `529767956d4a5b8a0574ee210804edeaa0be4c11bd4ef72d9b679098438c4f12` |
| `.tasks/cascade/classes` | `83e67ce0d82150b3847a13100ef36dab818a37338a6ba6b9c9e77f30cd5e24e1` |
| `.tasks/cascade/cascade.sh` | `b83f33a63d0c7c0c4ae2367d80adb7a47f32228691b1eca9dfaf9448742ff05f` |

The suite MUST hold the three files as `pins.sh.copy`, `classes.copy` and `cascade.sh.copy` under
`.github/scripts/cascade/wiring/test/receivers/catalog_opm/`. The build copies them, byte for byte,
from the evidence of this change: `evidence/01-core-major-trial/catalog-pins.sh.copy`,
`catalog-classes.copy` and `catalog-cascade.sh.copy`. A copy is data: nobody edits it, and its name
does not end in `.sh`, so the lint of this repo does not read it.

The comment above `publish_paths` names the commits that the lists were read from. It MUST say that
the files of catalog_opm are the copies of the suite, the files of its move to core 1.2.0.

### Command syntax, exit codes and requests

No command gains or loses an argument, an environment variable or an exit code:

- `bash .github/scripts/cascade/wiring/pins.sh WORKTREE|<git ref>`, with `CASCADE_PINS_REPO` set to
  the receiver: exit 0 with one row for each pin, 1 for an unknown ref or receiver or a malformed
  pin, 2 for a usage error.
- `bash .github/scripts/cascade/wiring/mirror-drift.sh [<receiver>...]`: exit 0 when every file
  matches, 1 for a drift or a file that it cannot read, 2 for an unknown receiver.
- `bash .github/scripts/cascade/wiring/receive-compute.sh <step>` and `receive-publish.sh`: as
  today.

The change adds no network request. The breaking check reads the release list of `core` that
`compute` and `publish` fetch today for catalog_opm, library, opm-controller and cli. No workflow
trigger, job name, permission or timeout changes.

## The order of the two merges

1. This change merges. Its squash commit is the commit that catalog_opm pins.
2. catalog_opm's move merges. It carries the new `pins.sh` and `cascade.sh` and the new pin in one
   squash commit.

What is red between the two merges, read from the code:

- The daily run of `cascade-mirror-drift.yml` (06:23 UTC) fails. It prints two `DRIFT` lines and two
  error annotations for catalog_opm: `.tasks/cascade/pins.sh` and `.tasks/cascade/cascade.sh`. The
  other ten files print `ok`. The workflow is no required check.
- Nothing else. Every receiver compares its `main` with the table of the commit that it pins, and
  all four pin `70abeb08` until they move. No push and no recreate is refused.

When both merges fall between two daily runs, no run is red.

The other order MUST NOT be used. If catalog_opm's files merged with the old pin, its publish step
would refuse every push and recreate, and its pin copy would name no core pin.

## A later partner change

When library, opm-controller or cli moves to core 1, it changes the key of core in its own cascade
files. Its partner change in this repo holds, and nothing more:

- The copy of that repo's pin reader in `wiring/lib.sh` (`pins_library`, `pins_opm_controller` or
  `pins_cli`), edited to print what the repo's own reader prints after the move.
- The rows of `mirror_sources` for each recorded file of that repo whose bytes change.
- The mirror case of that repo in `cases/bound.sh`. A byte copy of the repo's recorded files in the
  suite, in the form of this change, is the way to prove the rows and the values.
- No change of the pair and of the changelog map: both hold for every major after this change.

The partner change merges first, and the repo's move carries its new files and its new pin in one
squash commit. Each such change touches `wiring/lib.sh`, so the pin rule asks for a canary: the repo
that moves.

## Rollout

`references/cascade-pinning.md` is the procedure. For this change:

- The diff touches `wiring/lib.sh`, which `cascade-notify` and `cascade-publish` both read, and
  every receiver is live. So the canary is one live receiver: catalog_opm.
- The dry-run checks: `CASCADE_DRY_RUN` of catalog_opm is set to `true` before its move merges.
  After the merge, `gh workflow run deps-cascade.yml -R open-platform-model/catalog_opm` succeeds,
  its `Compute` log shows `scripts from open-platform-model/.github <SHA>`, `Publish` is skipped,
  the mode and the action of the summary match `task -x deps:cascade` on catalog_opm's `main`, the
  next pull request of catalog_opm shows `cascade/freshness` and `cascade/settled`, and its
  cascade-task workflow passes at `<SHA>`. Then the variable goes back to `false`.
- The first live notify on the new pin is catalog_opm's next release.
- The first live publish on the new pin is catalog_opm's next run whose action is `push` or
  `recreate`. A run with nothing to move skips `Publish`, so this run comes when an upstream of
  catalog_opm releases.
- No other repo pins this commit. Each later partner change gives a new commit with its own canary.

## Research & Decisions

The decisions stand in `decisions.md`. This section holds what the research found.

### Who builds the expected pair

**Context**: The plan of catalog_opm's move found the fixed pair, and the question was whether core
must move its pin of this repo for a new pair.
**Explored**: The notify script, the payload check and their callers.
**Finding**: The notify job sends only the source and the tags. The pair is built in
`validate_payload`, which runs in the receiver's `compute` and `publish` jobs at the commit that the
receiver pins. Core needs no new pin. A receiver gets the new pair when it pins this change.

### What a merge here makes red

**Context**: The security text says that publish refuses a receiver until both changes have landed.
**Explored**: The mirror check of publish, the drift script and the pins of every repo.
**Finding**: Publish reads the table of the commit that the receiver pins, and the drift check reads
the table of `main`. With catalog_opm's move carrying its files and its pin in one squash commit, no
publish is ever refused. Only the daily drift check is red between the two merges.

### The trial

**Context**: The design rests on the form of the edit and on cases that the suite can hold.
**Explored**: The edit and 19 cases on a scratch clone at `70abeb08`:
`evidence/01-core-major-trial/README.md`.
**Finding**: The 19 cases pass with the edit, and 13 of them fail on the unchanged code. The six
others hold what must stay. With the edit, one existing case of the suite fails: the catalog row of
the mirror cases, whose fixture pins core at major 2. Compute runs as catalog_opm on the toy repo of
the suite, with a pin reader that reports core. The catalog's own reader runs offline beside the
mirror. The sha256 of catalog_opm's two files after the planned edit equal the values of its plan.

### The lint and a copy of a receiver's script

**Context**: The lint of this repo reads every file named `*.sh` under `.github/scripts/`.
**Explored**: `shellcheck` 0.12.0 on the catalog's reader under its own name.
**Finding**: It warns (`SC2337`). The bytes of a copy are fixed by its recorded sha256, so the copy
gets a name that the lint does not match.

## Decisions

The decisions of this change stand in `decisions.md`.

## Risks / Trade-offs

- A fix round of catalog_opm's move that changes one byte of its `pins.sh`, `classes` or
  `cascade.sh` after this change merged makes a recorded value and its copy wrong. A second change
  here must then merge before catalog_opm can pin. The plan of the move fixes the bytes for that
  reason.
- A reader of the red drift run who does not know the order can take it for a fault. The reference
  text says what is red, and for how long.
- The suite never runs publish as catalog_opm. The label and the tag check of publish for a core 1
  pin first meet real code at catalog_opm's first live publish on the new pin.
- The changelog map answers for a core major that does not exist. The check then reads the release
  list of `core` for it and finds no version in range.
- Only catalog_opm has byte copies in the suite. For the other three receivers, the rule that the
  mirror and the reader report the same rows stays a check by hand until their partner changes.

## Seam map

Settled at Architecture design.

| Part | Its tests go through | Catches | Misses | Outside systems |
| --- | --- | --- | --- | --- |
| The expected pair | `expect_pair` and `validate_payload` of `wiring/lib.sh`, called in a shell that sources it, in `cases/lib.sh` of `bash .github/scripts/cascade/wiring/test/run.sh` | The major of the tag in the pair of a core release, the last tag of a payload, the unchanged pair of a core 2 tag, a core tag with no major | That a receiver's own task looks the pair up by the key it pins, and the dispatch of GitHub | None: the functions read their arguments only |
| The breaking check of a core pin | `changelog_source` in a shell that sources `wiring/lib.sh`, in `cases/lib.sh`, and the steps of `receive-compute.sh` run as catalog_opm on the toy repo, in `cases/compute.sh` | The label for a breaking core release inside major 1, no label for a release outside the range or of the other major, the unchanged check of a pin of major 2, a core path with no major | The label that publish derives again for a plan of catalog_opm | GitHub: the `gh` stand-in of the suite answers the pull request list and the release lists from fixtures. Git: bare repos through `file://` |
| The catalog's pin mirror | `wiring/pins.sh` with `CASCADE_PINS_REPO=catalog_opm`, and the copy of the catalog's own `pins.sh`, both run on the same small git repos, in `cases/bound.sh` | The core row on core 1, no core row on a core 2 tree, a malformed version, any row on which the mirror and the catalog's reader differ | That the copy in the suite is the file on catalog_opm's `main` | Git: a local repo made by the case |
| The recorded files of the catalog | `mirror_sources catalog_opm` of `wiring/lib.sh`, held against the sha256 of the three copies, in `cases/bound.sh`, and the list of the lint in `cases/static.sh` | A recorded value that is not the sha256 of its copy, a check that cannot fail, a copy that the lint would read | That the copies are the files on catalog_opm's `main`: catalog_opm's own build holds its files against the table of the commit it pins, and the drift check shows it after both merges | None |
| Publish for a plan of the catalog | Not proven by a test | Nothing | The suite runs publish only as the sandbox repo. Publish judges every path by the receiver's allow-list, so a run as catalog_opm needs a second toy repo with the catalog's layout. The two inputs of the label, the changelog map and the pin mirror, are proven through the rows The breaking check of a core pin and The catalog's pin mirror | The first live publish of catalog_opm on the new pin |
| What GitHub runs | Not proven by a test | Nothing | No sandbox proves a change of the cascade. The rollout proves it: the dry-run checks, the first live notify and the first live publish of the canary | GitHub Actions |

The three critical behaviours of the change each have a row that catches them: the pair is caught by
The expected pair, the pin report of the mirror by The catalog's pin mirror, and the recorded values
by The recorded files of the catalog. No behaviour of the change is left without a row.

## Interface sheet

Settled at Program design.

### The expected pair

Names that a caller uses:

- `expect_pair <source> <tag>`
- `validate_payload <receiver> <json>`, which sets `P_SOURCE`, `P_TAGS`, `P_EXPECT` and `P_REASON`
- The environment variable `CASCADE_EXPECT` that a receiver's task gets, in the form
  `<pin key>=<version>`

What a caller must know:

- For the source `core`, the key of the pair is `opmodel.dev/core@` and the major of the tag: `v1`
  for `v1.2.1`, `v2` for `v2.0.0-beta.5`.
- `expect_pair` returns 1 and prints nothing for a core tag that does not start with `v`, digits and
  a dot.
- `validate_payload` puts the pair of the last tag in `P_EXPECT` for a payload that it accepts. What
  it drops, and with which reason, does not change. It accepts only tags of the release shape, so a
  core tag in an accepted payload always has a major.
- A receiver finds the expected version only under the pin key that it holds. A pair of another
  major gives it no expected version.

What the part hides: how the major is cut out of the tag.

### The breaking check of a core pin

Names that a caller uses:

- `changelog_source <pin key>`
- `bash .github/scripts/cascade/wiring/receive-compute.sh <step>`, whose plan file holds `labels`

What a caller must know:

- `changelog_source` prints `<repo> <tag prefix>` and returns 0 for a pin of a cascade repo, and
  returns 1 with no output for any other key. A key `opmodel.dev/core@v` and a digit is a pin of the
  repo `core` with an empty prefix. `opmodel.dev/core` with no major is no cascade pin.
- The plan holds `deps-cascade:breaking` when a release of the pin's repo with a version above the
  old pin and not above the new pin has `BREAKING CHANGES` in its body. A release of another major
  of core counts only by its version.
- An API error of the release read adds no label and writes a summary warning, as today.

What the part hides: where the release lists are stored between the steps, and how versions are
compared.

### The catalog's pin mirror

Names that a caller uses:

- `bash .github/scripts/cascade/wiring/pins.sh WORKTREE|<git ref>`, with the environment variable
  `CASCADE_PINS_REPO=catalog_opm`
- The copy of the catalog's reader:
  `bash .github/scripts/cascade/wiring/test/receivers/catalog_opm/pins.sh.copy WORKTREE|<git ref>`

What a caller must know:

- Both print one row for each pin, with tabs between the five fields: the pin key, the display name,
  the class, the version and the labels.
- The core row has the key `opmodel.dev/core@v1`, the name `core`, the class `shipped` and no label.
  It is there only when the module file of that commit holds that key.
- Both exit 1 with a message that names a malformed version when the version of the core pin is not
  a v-prefixed version.
- The mirror reads commits only: `WORKTREE` means `HEAD`. The catalog's reader reads the disk for
  `WORKTREE`. On a clean tree both read the same files.

What the part hides: how each reader finds the version in the module file.

### The recorded files of the catalog

Names that a caller uses:

- `mirror_sources catalog_opm`
- The three files under `.github/scripts/cascade/wiring/test/receivers/catalog_opm/`:
  `pins.sh.copy`, `classes.copy` and `cascade.sh.copy`

What a caller must know:

- `mirror_sources` prints one line for each recorded file: the path in the receiver, a space, and
  the sha256.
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

- What the partner change of a receiver's move across a core major holds (the copy of its pin
  reader, its rows of the table, the copies of the suite), that it merges first, that the receiver's
  move carries its files and its pin in one squash commit, and that only the daily drift check is
  red in between: `references/cascade-security.md`, in the part on keeping the mirrors in step.
- That the wiring suite holds byte copies of catalog_opm's three recorded files and proves the
  table against them: `references/cascade-security.md`, in the same part.

### Changed

- How a mirror is checked: for catalog_opm the suite runs the copy of its reader beside the mirror.
  Search the docs for "To check a mirror".
- When publish refuses a receiver whose files changed: it compares with the table of the commit
  that the receiver pins. Search the docs for "Until both have".

### Retired

none

### Removed

none

## Slices

### S1: a core release names its own major

Delivers: A core tag of major 1 names core at major 1; A core tag of major 2 keeps its pair; The last tag gives the major; A core tag with no major gives no pair; A breaking core release inside major 1; A core release of another major is outside the range; A pin of core at major 2 keeps its check; A core path with no major is no cascade pin
Seam: The expected pair; The breaking check of a core pin
May affect: .github/scripts/cascade/wiring/test/cases/lib.sh; .github/scripts/cascade/wiring/test/cases/compute.sh
Depends on: none
Done when: the wiring suite passes with a case that gets `opmodel.dev/core@v1=v1.2.1` in `P_EXPECT` for the payload `{"source":"core","tags":["v1.2.1"]}` at catalog_opm, and a compute case run as catalog_opm whose plan holds `deps-cascade:breaking` for a pin `opmodel.dev/core@v1` that moves from `v1.2.0` to `v1.2.2` over a breaking `v1.2.1`.
Evidence: evidence/01-core-major-trial/README.md (the trial of the edit and of the cases on a scratch clone); evidence/01-core-major-trial/trial-edit.diff (a draft of the edit); evidence/01-core-major-trial/trial-cases.sh.txt (drafts of the cases)

### S2: the catalog's mirror follows its move to core 1

Delivers: The catalog on core 1; A catalog tree that is still on core 2; A malformed core version; Each recorded value is the sha256 of its copy; A recorded value that no copy has; The copy and the mirror agree on a tree on core 1; The copy and the mirror agree on a tree on core 2; The copy and the mirror both refuse a malformed version; The lint leaves the copies alone
Seam: The catalog's pin mirror; The recorded files of the catalog
May affect: .github/scripts/cascade/wiring/test/cases/bound.sh
Depends on: none
Done when: the wiring suite passes with a case in which the copy of the catalog's reader and the mirror print the same rows for a commit that pins `opmodel.dev/core@v1` at `v1.2.0`, and with one case for each of the three recorded files of catalog_opm whose sha256 equals the sha256 of its copy.
Evidence: evidence/01-core-major-trial/catalog-pins.sh.copy (the bytes of the catalog's pin reader after its move); evidence/01-core-major-trial/catalog-classes.copy (the bytes of its classes file); evidence/01-core-major-trial/catalog-cascade.sh.copy (the bytes of its cascade task after its move); evidence/01-core-major-trial/catalog-files-sha256.txt (the sha256 of the three files)
