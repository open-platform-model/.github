# The trial of the cli's mirror, 2026-12-14

A trial on a scratch clone of this repo at `cfb13749` (its `main`). Nothing was committed, pushed
or published. Tools: `shellcheck` 0.11.0, the tools of the wiring suite.

## The three files of the cli

| File here | From | sha256 |
| --- | --- | --- |
| `cli-pins.sh.copy` | the planned `.tasks/cascade/pins.sh` of the cli's move | `ff8aa759875a05499c6fab2a583918cd962ab8efefa356d44cacce165593d99f` |
| `cli-classes.copy` | the `.tasks/cascade/classes` that the plan of the cli's move keeps | `4a0a74ffea8d3415b2edcb634ab143a7d84011bc7da0eecf39f3d66536d0e528` |
| `cli-cascade.sh.copy` | the planned `.tasks/cascade/cascade.sh` of the cli's move | `c86465a7094a2623b4b320f09998dae3de1296ed4876d9074aa047095f9505af` |

`cli-files-sha256.txt` holds the output of `sha256sum` on the three files.

- The three files come from the approved plan of the cli's move, the change `move-to-core-v1` of
  cli, at its plan commit `ac94d498`: its evidence files `pins.sh.planned`, `classes.unchanged` and
  `cascade.sh.planned`. The first slice of that move, which builds the files, was in build when
  this trial ran. So these are the planned bytes, not yet the built bytes.
- Their sha256 equal the values that the cli's plan names for the partner change.
- The sha256 of `classes` on the cli's `main` at `659500a4` equals the value that
  `mirror_sources cli` records today, and equals the sha256 of `cli-classes.copy`. The values that
  the table records today for `pins.sh` and `cascade.sh` (`3f2479db...` and `c7f4667d...`) are the
  sha256 of those two files on the cli's `main`.
- The planned `pins.sh` differs from the file of `main` in one line: the key that it searches in
  `templates/minimal/cue.mod/module.cue` and the key of the row that it prints, both
  `opmodel.dev/core@v1`.
- The planned `cascade.sh` differs from the file of `main` in one line: `CORE=opmodel.dev/core@v1`.
  It writes the same paths as before, so the allow-list of the cli and its classes stay.
- The cli has no `lib.sh` among its cascade files: `mirror_sources cli` records three files, and the
  cli's `pins.sh` sources no other file.
- The planned patch of the cli's move also changes `.tasks/cascade/test.sh` and two files under
  `.tasks/cascade/testdata/`. This repo records none of them.

## What the cli's own reader prints

Read in `cli-pins.sh.copy`, and run in the trial:

- The reader prints up to five rows, in this order: library (from `go.mod`), the controller release
  and the opm-controller module (both from `internal/controller/pin.go`), the opm catalog and core
  (both from `templates/minimal/cue.mod/module.cue`). Every row has the class `shipped` and no
  label. A pin that the reader does not find is left out.
- After the move the reader searches the block `"opmodel.dev/core@v1": {` of the module file and
  names the row `opmodel.dev/core@v1`.
- So a module file that pins `opmodel.dev/core@v2` and no core at major 1 gives no core row, and
  exit 0. The controller's reader differs here: it refuses such a tree.
- A version that is not a v-prefixed version is an error: `pins.sh: <key>: not a v-prefixed
  version: <text>`, exit 1. The rows before the failed row are already printed.
- With no module file of the minimal template there is no row of the opm catalog and no core row,
  and the other three rows stay.

## The edit and the cases

`trial-edit.diff` is the edit of `wiring/lib.sh`: the one line of `pins_cli` that names core, and
two values in `mirror_sources cli`. `trial-cases.sh.txt` holds 14 draft cases: 13 stood in
`cases/bound.sh` before the part on the other receivers' pin mirrors, and one in `cases/static.sh`.
The one existing case of the cli ("mirror: cli") kept its place and its name; the core pin of its
tree became `opmodel.dev/core@v1` at `v1.2.0`. The three copies stood under
`wiring/test/receivers/cli/`. The copy of the reader ran from where it lay.

| Run | Result | File |
| --- | --- | --- |
| The wiring suite on the unchanged clone | 973 passed, 0 failed | `suite-unchanged-code.txt` |
| The edit alone, with the cases of today | 972 passed, 1 failed: the case of the cli whose tree is on core 2 | `suite-edit-only.txt` |
| The edit, the copies and the draft cases | 987 passed, 0 failed | `suite-with-change.txt` |
| The copies and the draft cases on the unchanged `lib.sh` | 977 passed, 10 failed: 9 of the 14 draft cases, and the existing case with its new tree | `new-cases-unchanged-code.txt` |

The four output files hold the lines of the cli's mirror cases, each failed case and the total
line. The five draft cases that pass on the unchanged code hold what must stay: no row of the
catalog and of core with no module file (two cases), the recorded value of `classes`, the count of
three recorded files, and the folder of the copies.

The three other cases of today that read the tree of the existing case (the move of the module pin,
the read from git and not from the disk, and the unknown ref) pass in every run.

`shellcheck -x` 0.11.0 on the edited `lib.sh` and on `cases/bound.sh` and `cases/static.sh` with the
draft cases: exit 0.

The resolver suite was not run in the trial: the edit touches no file that it reads.

## The pins and the trial repos, read on 2026-12-14

- The org workflow pin on each repo's `main`: library `ab6d03ca`, opm-controller, cli and core
  `70abeb08`, catalog_opm `bb1a288e` (read with `git grep` in each repo's `.github/workflows` at
  `origin/main`). The controller's move, which is in build, pins `cfb13749`.
- `gh variable get CASCADE_DRY_RUN` prints `false` for catalog_opm, library, opm-controller and cli.
- `notify_targets cli` in `wiring/lib.sh` prints `catalog_opm opm-controller`. Both repos hold the
  release-tool pin of the opm CLI (`.opm-cli-version`), which their allow-lists name.
- catalog_opm: of its last eight runs of the cascade workflow, one ran the job `Publish`, on
  2026-12-13 at 12:00 UTC. Its log says `scripts from open-platform-model/.github 70abeb08`: the old
  pin. Every run after it skipped `Publish`. So it has had no live publish on `bb1a288e`.
- library: its last five runs of the cascade workflow skipped `Publish`, among them the two runs on
  `ab6d03ca` after its move. The job `Notify downstream` of its release 1.0.0-beta.11 succeeded on
  that pin. So it has had a live notify and no live publish on that pin.
- opm-controller pins `cfb13749` only when its move merges. It has had no run on that pin.
- cli has one open pull request of the cascade, open-platform-model/cli#419, made on the old pin
  for library's release 1.0.0-beta.11. The cli's move carries the same library pin.
- Compute builds every new tip on `origin/main`, or merges `origin/main` into it. Publish reads the
  pins at the merge base of `origin/main` and the new tip, and at the new tip (`receive-publish.sh`,
  `mirror_pins`). So after the cli's move is on its `main`, both commits hold the move.
