# The trial of library's mirror, 2026-12-13

A trial on a scratch clone of this repo at `bb1a288e` (its `main`). Nothing was committed, pushed
or published. Tools: `shellcheck` 0.11.0, the tools of the wiring suite.

## The four files of library

| File here | From | sha256 |
| --- | --- | --- |
| `library-pins.sh.copy` | library `main` at `cefa0d12`, `.tasks/cascade/pins.sh` | `4b18bf587622e5a06276e8f92d32ab5658494367f259e0ef50f5a024cfd84382` |
| `library-lib.sh.copy` | the planned `.tasks/cascade/lib.sh` of library's move | `6e8972723694ea9a0ce4417ef4df63f5575f0336bdbf034b551da4aac0659253` |
| `library-classes.copy` | library `main` at `cefa0d12`, `.tasks/cascade/classes` | `e9c3926e0f2b7324e4d9770b553ecac24df39273813eb33cf60716ef43f54c10` |
| `library-cascade.sh.copy` | the planned `.tasks/cascade/cascade.sh` of library's move | `d9deadcbb77a9884335bede1523758591a8e75fbb070996df489bfdc015576eb` |

`library-files-sha256.txt` holds the output of `sha256sum` on the four files.

- The two planned files come from the approved plan of library's move, the change
  `move-to-core-v1` of library at its plan commit `78746c54`: its evidence files `lib.sh.planned`
  and `cascade.sh.planned`.
- Their sha256 equal the two values that library's plan names.
- Library's planned patch (`cascade-files.patch` of the same evidence), applied with `git apply` to
  the two files of library's `main` at `cefa0d12`, gives files with the same two sha256.
- The sha256 of `pins.sh` and `classes` on library's `main` equal the values that `mirror_sources
  library` records today. The values that it records today for `lib.sh` and `cascade.sh`
  (`83cb4592...` and `4f0f4e44...`) are the sha256 of those two files on library's `main`.
- The planned `cascade.sh` changes the loop that keeps the test trees. It writes the same files as
  before: `testdata/cue.mod/module.cue` and each `cue.mod/module.cue` under `testdata/render`. The
  allow-list of library holds `cue.mod/module.cue` at any depth.

## What library's own reader prints

Read in `library-pins.sh.copy` and `library-lib.sh.copy`, and run in the trial:

- The key of the core row is the variable `CORE_KEY` of `lib.sh`: `opmodel.dev/core@v1` after the
  move.
- The version is the text behind `opmodel.dev/core@` in the constant `DefaultSchemaModule` of
  `opm/schema/loader.go`.
- With no loader file, or no such constant, there is no core row.
- A version that is not v-prefixed is refused: `pins.sh: opmodel.dev/core@v1 at <ref> reads
  '<text>', not a v-prefixed version`, exit 1.
- A constant of another major is not refused. For `opmodel.dev/core@v2.0.0-beta.4` the reader prints
  the row `opmodel.dev/core@v1`, `core`, `shipped`, `v2.0.0-beta.4`, `need-human-review`.

## The edit and the cases

`trial-edit.diff` is the edit of `wiring/lib.sh`: two texts in `pins_library` and two values in
`mirror_sources library`. `trial-cases.sh.txt` holds 13 draft cases. They stood in `cases/bound.sh`
in place of the one existing case of library. The four copies stood under
`wiring/test/receivers/library/`. The copy of the reader ran from a fixture folder that held
`pins.sh.copy` as `pins.sh` and `lib.sh.copy` as `lib.sh`.

| Run | Result | File |
| --- | --- | --- |
| The wiring suite on the unchanged clone | 946 passed, 0 failed | `suite-unchanged-code.txt` |
| The edit alone, with the cases of today | 945 passed, 1 failed: the case of library whose tree is on core 2 | `suite-edit-only.txt` |
| The edit, the copies and the draft cases | 958 passed, 0 failed | `suite-with-change.txt` |
| The copies and the draft cases on the unchanged `lib.sh` | 950 passed, 8 failed: 8 of the 13 draft cases | `new-cases-unchanged-code.txt` |
| The resolver suite | 385 passed, 0 failed | not kept |

The four output files hold the lines of library's mirror cases, each failed case and the total
line. The five draft cases that pass on the unchanged code hold what must stay: no core row with no
loader file (two cases), the recorded values of `pins.sh` and `classes`, and the count of four
recorded files.

`shellcheck -x` 0.11.0 on the edited `lib.sh` and on `cases/bound.sh` with the draft cases: exit 0.

## The pins and the canary, read on 2026-12-13

- The org workflow pin on each repo's `main`: library, opm-controller, cli and core `70abeb08`,
  catalog_opm `bb1a288e` (read with `git grep` in each repo's `.github/workflows` at `origin/main`).
- `gh variable get CASCADE_DRY_RUN` prints `false` for catalog_opm, library, opm-controller and cli.
- The publish job of catalog_opm's `deps-cascade.yml` on its `main` runs only when the planned
  action is `push`, `recreate`, `close`, `conflict` or `too_long`. A run with nothing to move skips
  it.
- The three runs of that workflow on catalog_opm's `main` after its move (read with `gh run view`)
  each skipped the job `Publish`. So catalog_opm has had no live publish on the pin `bb1a288e`.
- The publish step reads the pins of a receiver at two commits: the merge base of `origin/main` and
  the new tip, and the new tip (`receive-publish.sh`, `mirror_pins`).
- Library has no open pull request of the cascade.
