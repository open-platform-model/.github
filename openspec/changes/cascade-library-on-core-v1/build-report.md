# Build report

Base: main

The local branch `main` of this clone is behind the remote. Every comparison of the build used
`origin/main` at `bb1a288e`, the commit that the working branch starts from.

The build started at the first slice and ran in one session, with no stop.

## Slices

### S1: library's mirror follows its move to core 1

- Tests commit: `b5aa7c9ccdd1bb2513cf2be2b3d90cc65d93c0f2`,
  `test(cascade): cover library's mirror on core 1 and its recorded files`
- Code commit: `5d75261400aabca51046c4b58d45ea1ec753c6c1`,
  `feat(cascade): name library's core pin at major 1 and record its files`

The tests commit holds tasks 1.1, 1.2 and 1.3: the four copies under
`.github/scripts/cascade/wiring/test/receivers/library/` and the cases in `cases/bound.sh` and
`cases/static.sh`. The code commit holds tasks 1.4 and 1.5 and the ticked boxes. Task 1.6 is the run
of the four gates at the code commit.

The sha256 of the four copies, as committed:

| Copy | sha256 |
| --- | --- |
| `pins.sh.copy` | `4b18bf587622e5a06276e8f92d32ab5658494367f259e0ef50f5a024cfd84382` |
| `lib.sh.copy` | `6e8972723694ea9a0ce4417ef4df63f5575f0336bdbf034b551da4aac0659253` |
| `classes.copy` | `e9c3926e0f2b7324e4d9770b553ecac24df39273813eb33cf60716ef43f54c10` |
| `cascade.sh.copy` | `d9deadcbb77a9884335bede1523758591a8e75fbb070996df489bfdc015576eb` |

Each copy has the bytes of its evidence file (`cmp`). Each also has the bytes of the same file in
the local worktree of library's move, read at its head `d581dff2`.

The counts of the suites:

| Suite | Before the build | After the tests commit | After the code commit |
| --- | --- | --- | --- |
| Resolver | 385 passed, 0 failed | 385 passed, 0 failed | 385 passed, 0 failed |
| Wiring | 946 passed, 0 failed | 951 passed, 8 failed | 959 passed, 0 failed |

The wiring suite gained 14 cases and lost one: the old case of library, whose tree was on core 2.
The plan's trial counted 958 cases. It did not hold the case of the static file.

## Assumptions of the writers

The test writer:

- Which commit does a case of the mirror alone read? `HEAD`. The read by `WORKTREE` is in the case
  that holds the copy beside the mirror on core 1.
- Which catalog version does the tree on core 2 pin? `v4.8.0`. The spec names none.
- What is a tree with no loader file? A tree with `opm/schema/doc.go` in place of `loader.go`.
- How exact is the check of the constant that names core 2? The first row has the key
  `opmodel.dev/core@v1` in field 1 and `v2.0.0-beta.4` in field 4.
- How exact is the message of a malformed version? The case of the mirror alone looks for the text
  of the spec inside the error output. The case of both readers compares the two error outputs as
  whole texts.
- How does a case change only library's value of `lib.sh`? With a `sed` range from the line
  `library)` to the next `;;`, because other receivers record a `lib.sh` too.
- Where do the new cases stand? Beside the matching cases of the catalog. The old case of library
  stood under the heading of the recorded files, so the cases of library moved to the part on the
  pin mirrors.
- Is the count of four recorded files a guard? Yes. The table holds four rows before the change.

The code writer:

- Does the text `core@v2` in the pin readers of the other receivers change? No. Those rows follow
  the moves of opm-controller and cli.
- Where do the lists New and Changed of the design go in the reference file? Into the paragraph "To
  check a mirror" and the paragraph "The wiring suite holds a byte copy".

The docs writer:

- Is the word "It" still clear after the new sentence on library's copies? No. The sentence now
  names the suite.

## Bugs, fix slices and leads

- Bugs fixed: none.
- Fix slices: none.
- Leads, from the test writer:
  - The helper `recorded_ok` passes for a path that the table does not record at all. Only the case
    of the count catches a row that is missing. The form is the form of the catalog's cases on
    `main`.
  - The scenario "A recorded value of library that no copy has" says that a case of the suite fails
    and names the file. The case holds the output of the helper against that path, as the catalog's
    case does. It does not run a failing suite.

## Disputed tests

None.

## Guard tests

Six of the 14 new cases pass before the code, by design. The test writer broke the covered code for
one run for each, and each failed on its own assertion.

| Guard test | Scenario | The break |
| --- | --- | --- |
| `mirror: library with no loader file reports no core row` | A library tree with no loader file | a fixed core version in `pins_library` |
| `mirror: library and its copy agree with no loader file, with no core row` | The copy and the mirror agree on a tree with no loader file | the same |
| `mirror: library's recorded .tasks/cascade/pins.sh is the sha256 of its copy` | Each recorded value of library is the sha256 of its copy | one digit of the recorded value changed |
| `mirror: library's recorded .tasks/cascade/classes is the sha256 of its copy` | Each recorded value of library is the sha256 of its copy | one digit of the recorded value changed |
| `mirror: library records four files` | Each recorded value of library is the sha256 of its copy | one row of the table removed |
| `static: the lint reads none of library's copies` | The folder of library's copies holds no script name | a file `break.sh` in the folder |

The last one is not a guard in the strict sense. Its scenario is made true by the test data of the
tests commit, not by code. The test writer ran it before the copies were there, and it failed
because the folder was missing. With the copies it passes. The break showed that it can fail.

## Base failures and checkout failures

None. No command ran in a changed form.

The check command ran with `shellcheck` 0.11.0 first on `PATH`, the version that the CI of this repo
pins. The `shellcheck` of the machine is newer.

## Checks that failed

None. The red check passed at the first round: 8 new cases failed on the behaviour of their
scenario, and 6 passed as guards. The test lock held. The test command and the check command passed
at the code commit.

## Stops

None.

## Rules and commands

Project rules: i2c.yaml repo.rules.commit, repo.rules.release, AGENTS.md ## Text rules

Check command: task check:commit, passed (`Totals: 11 passed, 0 failed (11 items)`) at the code
commit and at the docs commit. Not run at the tests commit.

## Docs

Docs commit: `207994d4f9c816ca57859fe7b2977bf17365684a`,
`docs(cascade): name the suite as what proves the recorded values`.

It corrects one sentence of `references/cascade-security.md`. The docs writer read `README.md`,
`AGENTS.md`, `CONTEXT.md` and every file under `references/`, and found no other text that the
change made false. The test command and the check command passed after the docs commit.

### Answers

None.
