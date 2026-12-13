# Trial: the cascade with core at major 1

Run on 2026-12-13 on a scratch clone of this repo at commit `70abeb08` (`main`), outside the
worktree of the change. Nothing was pushed. The trial settles what the plan rests on: where core at
major 2 is fixed, what the planned edit does to the suite, and that each new case fails on the
unchanged code.

## The files of the catalog after its move

The plan of the catalog's move (`move-to-core-v1` in catalog_opm, plan commit `bef7b663`) gives the
exact edit of `.tasks/cascade/pins.sh` and `.tasks/cascade/cascade.sh`, and the sha256 of the result.
The edit of its evidence file `cascade-files.diff` was applied to the two files of the catalog's
`origin/main` (commit `6023cd8`). `classes` does not change.

| File here | File of the catalog | sha256 | On the catalog's `main` today |
| --- | --- | --- | --- |
| `catalog-pins.sh.copy` | `.tasks/cascade/pins.sh` | `529767956d4a5b8a0574ee210804edeaa0be4c11bd4ef72d9b679098438c4f12` | `264c6f70...` |
| `catalog-classes.copy` | `.tasks/cascade/classes` | `83e67ce0d82150b3847a13100ef36dab818a37338a6ba6b9c9e77f30cd5e24e1` | the same |
| `catalog-cascade.sh.copy` | `.tasks/cascade/cascade.sh` | `b83f33a63d0c7c0c4ae2367d80adb7a47f32228691b1eca9dfaf9448742ff05f` | `c5605510...` |

The two new values equal the values of the catalog's plan. `catalog-files-sha256.txt` holds the
output of `sha256sum`. The three files are the bytes that the build copies into the suite.

## The edit

`trial-edit.diff` is the edit of `.github/scripts/cascade/wiring/lib.sh`: the expected pair of a core
tag, the changelog map, the key of the catalog's pin copy and the two recorded values. It is a draft
for the reader. The build writes the real code.

## The cases

`trial-cases.sh.txt` holds 19 cases as one case file of the wiring suite: the pair and the payload,
the changelog map, the pin mirror held against the copy of the catalog's own reader, the recorded
value of the reader, and three runs of compute as the catalog on the toy repo.

| Run | Result | File |
| --- | --- | --- |
| The wiring suite on the unchanged code | 923 passed, 0 failed | `suite-unchanged-code.txt` |
| The 19 cases on the unchanged code | 6 passed, 13 failed | `new-cases-unchanged-code.txt` |
| The 19 cases with the edit | 19 passed, 0 failed | `new-cases-with-change.txt` |
| The wiring suite and the 19 cases with the edit | 941 passed, 1 failed | `suite-with-change.txt` |

The six cases that pass on the unchanged code hold what must stay: the pair and the breaking check
of core at major 2, the range of the check, and a core path with no major.

The one failure with the edit is the existing case `mirror: catalog_opm` of `cases/bound.sh`. Its
fixture pins core at major 2, and the copy now reads the key of major 1. The change rewrites it.

The `suite-*` files hold the lines of the runs that are no `PASS` line.

## Facts read on GitHub, read-only

- The daily drift check of this repo was green on 2026-12-12 at commit `70abeb0`.
- Every receiver (catalog_opm, library, opm-controller, cli) has `CASCADE_DRY_RUN` set to `false`.
- catalog_opm, library, opm-controller, cli, and core on `main` and on `v1`, pin the org workflows
  at `70abeb08e168b4c091c4d50542e1c8182d7aa4ee`.
- One pull request is open in this repo: a Dependabot bump of `actions/setup-go` in
  `cascade-receive.yml` and `cite-lint.yml`. It touches no file of this change.

## Not run

- Publish as the catalog. The suite runs publish only as the sandbox repo.
- The lint with the shellcheck that CI pins (0.11.0). The machine has 0.12.0, which warns on the
  catalog's reader when the file is named `*.sh` (`SC2337`). The copies are therefore named `*.copy`.
- Anything on GitHub that writes.
