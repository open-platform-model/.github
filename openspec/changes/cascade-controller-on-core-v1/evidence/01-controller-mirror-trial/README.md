# The trial of the controller's mirror, 2026-12-14

A trial on a scratch clone of this repo at `ab6d03ca` (its `main`). Nothing was committed, pushed
or published. Tools: `shellcheck` 0.11.0, the tools of the wiring suite.

## The four files of the controller

| File here | From | sha256 |
| --- | --- | --- |
| `controller-pins.sh.copy` | the planned `.tasks/cascade/pins.sh` of the controller's move | `02c0bc4074e6de60b66888219c1f4cf3b128e6810176a2bf9d309409ea3cda51` |
| `controller-lib.sh.copy` | opm-controller `main` at `377f3a22`, `.tasks/cascade/lib.sh` | `d72bca993a94d836cb91959b869fdeba5a0d9043a1263af0ecef7135d0f3b7aa` |
| `controller-classes.copy` | opm-controller `main` at `377f3a22`, `.tasks/cascade/classes` | `46419df9ba39b70d869e4be0dfc5fb539d6f874fa633df0a23c3923942eeb073` |
| `controller-cascade.sh.copy` | the planned `.tasks/cascade/cascade.sh` of the controller's move | `6ca180637889ce40d88b828da6209513274b8daace8851cb22f302f39729e750` |

`controller-files-sha256.txt` holds the output of `sha256sum` on the four files.

- The two planned files come from the plan of the controller's move, the change `move-to-core-v1`
  of opm-controller: its evidence files `pins.sh.planned` and `cascade.sh.planned`. That plan was
  with the owner for review, and not pushed, when this trial ran.
- Their sha256 equal the two values that the controller's plan names.
- The controller's planned patch (`cascade-files.patch` of the same evidence), applied with
  `git apply` to the files of the controller's `main` at `377f3a22`, gives a `pins.sh` and a
  `cascade.sh` with the same two sha256, and leaves `lib.sh` and `classes` as they are.
- The sha256 of `lib.sh` and `classes` on the controller's `main` equal the values that
  `mirror_sources opm-controller` records today. The values that it records today for `pins.sh` and
  `cascade.sh` (`8f4d1851...` and `46be4181...`) are the sha256 of those two files on the
  controller's `main`.
- The planned `cascade.sh` differs from the file of `main` in one line: the core key,
  `COREKEY=opmodel.dev/core@v1`. It writes the same paths as before, so the allow-list of the
  controller and its classes stay.
- The planned patch also changes `.tasks/cascade/module-pins.sh`, the pin report of the controller's
  install module. This repo holds no copy of that report and no row for it: `mirror_sources
  opm-controller` records four files, and publish refuses every path under `modules/` of the
  controller.

## What the controller's own reader prints

Read in `controller-pins.sh.copy` and `controller-lib.sh.copy`, and run in the trial:

- The reader prints up to four rows, in this order: library (from `go.mod`), the opm catalog (from
  the sample Platform), core (from `test/fixtures/modules/hello/cue.mod/module.cue`) and the opm CLI
  (from `.opm-cli-version`). Each row is there only when its file is there.
- After the move the reader searches the block `"opmodel.dev/core@v1": {` of the module file and
  names the row `opmodel.dev/core@v1`, with the class `test` and no label.
- A version that is empty or not a v-prefixed version is an error: `pins.sh: <file>: no valid
  version for <key> (read '<text>')`, exit 1. The rows before the failed row are already printed.
- So a module file that pins `opmodel.dev/core@v2` and no core at major 1 is refused:
  `pins.sh: test/fixtures/modules/hello/cue.mod/module.cue: no valid version for opmodel.dev/core@v1
  (read '')`, exit 1, with the rows of library and of the opm catalog on stdout. Library's reader
  differs here: it prints a row for a constant of another major.
- With no module file of the hello fixture there is no core row, and the other three rows stay.

## The edit and the cases

`trial-edit.diff` is the edit of `wiring/lib.sh`: two texts in `pins_opm_controller` and two values
in `mirror_sources opm-controller`. `trial-cases.sh.txt` holds 15 draft cases: 14 stood in
`cases/bound.sh` in place of the one existing case of the controller, and one in `cases/static.sh`.
The four copies stood under `wiring/test/receivers/opm-controller/`. The copy of the reader ran from
a fixture folder that held `pins.sh.copy` as `pins.sh` and `lib.sh.copy` as `lib.sh`.

| Run | Result | File |
| --- | --- | --- |
| The wiring suite on the unchanged clone | 959 passed, 0 failed | `suite-unchanged-code.txt` |
| The edit alone, with the cases of today | 958 passed, 1 failed: the case of the controller whose tree is on core 2 | `suite-edit-only.txt` |
| The edit, the copies and the draft cases | 973 passed, 0 failed | `suite-with-change.txt` |
| The copies and the draft cases on the unchanged `lib.sh` | 964 passed, 9 failed: 9 of the 15 draft cases | `new-cases-unchanged-code.txt` |
| The resolver suite | 385 passed, 0 failed | not kept |

The four output files hold the lines of the controller's mirror cases, each failed case and the
total line. The six draft cases that pass on the unchanged code hold what must stay: no core row
with no module file (two cases), the recorded values of `lib.sh` and `classes`, the count of four
recorded files, and the folder of the copies.

`shellcheck -x` 0.11.0 on the edited `lib.sh` and on `cases/bound.sh` and `cases/static.sh` with the
draft cases: exit 0.

## The pins and the trial repos, read on 2026-12-14

- The org workflow pin on each repo's `main`: library `ab6d03ca`, opm-controller, cli and core
  `70abeb08`, catalog_opm `bb1a288e` (read with `git grep` in each repo's `.github/workflows` at
  `origin/main`).
- `gh variable get CASCADE_DRY_RUN` prints `false` for catalog_opm, library, opm-controller and cli.
- The publish job of the controller's `deps-cascade.yml` on its `main` runs only when the planned
  action is `push`, `recreate`, `close`, `conflict` or `too_long`. A run with nothing to move skips
  it.
- catalog_opm on `bb1a288e`: its first live notify ran with its release 4.9.0. Each run of its
  cascade workflow after its move skipped the job `Publish` (six runs, read with `gh run view`). So
  it has had no live publish on that pin.
- library on `ab6d03ca`: its dry run after the move passed, and the job `Notify downstream` of its
  release 1.0.0-beta.11 succeeded on 2026-12-14. The bots of opm-controller and cli opened their
  pull requests for that release (open-platform-model/opm-controller#361 and
  open-platform-model/cli#419). Its two runs of the cascade workflow on that pin skipped `Publish`.
  So it has had a live notify and no live publish on that pin.
- Compute builds every new tip on `origin/main`, or merges `origin/main` into it
  (`receive-compute.sh`, the prepare step). Publish reads the pins at the merge base of
  `origin/main` and the new tip, and at the new tip (`receive-publish.sh`, `mirror_pins`). So after
  the controller's move is on its `main`, both commits hold the move.
- opm-controller has one open pull request of the cascade,
  open-platform-model/opm-controller#361, made on the old pin before the move. The controller's move
  carries the same library pin.
