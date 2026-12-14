# Build report

Base: main

The local branch `main` of this checkout is behind the remote. Every comparison of the build used
`origin/main` at `cfb13749`, the commit that the working branch starts from.

The build started at the first slice and did not stop.

## Slices

### S1: the cli's mirror follows its move to core 1

- Tests commit: `79054899ddf74583ed4081bb7095585f4e96af6b`,
  `test(cascade): cover the cli's core 1 mirror and recorded files`
- Code commit: `7a27d2a3dfadb0fe1f35c8c63e1a84cca1fd86e2`,
  `feat(cascade): follow the cli's pin reader and files to core 1`

Task 1.1 was done by the session before any writer started. The tests commit holds tasks 1.2, 1.3
and 1.4: the three copies under `.github/scripts/cascade/wiring/test/receivers/cli/` and the cases in
`cases/bound.sh` and `cases/static.sh`. The code commit holds tasks 1.5 and 1.6 and the ticked boxes.
Task 1.7 is the run of the four gates at the code commit.

The copies were taken from the built branch of the cli's move, in the worktree of its first slice
(head `b3d26c15`), which this build only read. Before any writer started, the sha256 of the three
files there were compared with the values of the plan. All three are equal, and each copy has the
bytes of its built file and of its evidence file (`cmp`):

| Copy | sha256 |
| --- | --- |
| `pins.sh.copy` | `ff8aa759875a05499c6fab2a583918cd962ab8efefa356d44cacce165593d99f` |
| `classes.copy` | `4a0a74ffea8d3415b2edcb634ab143a7d84011bc7da0eecf39f3d66536d0e528` |
| `cascade.sh.copy` | `c86465a7094a2623b4b320f09998dae3de1296ed4876d9074aa047095f9505af` |

The counts of the suites:

| Suite | Before the build | After the tests commit | After the code commit |
| --- | --- | --- | --- |
| Resolver | 385 passed, 0 failed | not run (no change) | 385 passed, 0 failed |
| Wiring | 973 passed, 0 failed | 977 passed, 10 failed | 987 passed, 0 failed |

The wiring suite gained 14 cases. The existing case `mirror: cli` now reads a tree on core 1, so it
was red after the tests commit too. The plan's trial counted 987 cases.

## Assumptions of the writers

The test writer:

- Where does the new part go? Before the part on the other receivers' pin mirrors, after the
  recorded files of the controller. It uses `$D`, `mirror_repo` and `stale_copies` of earlier parts.
- How does a case run the copy? It runs `pins.sh.copy` from where it lies, inside the mirror repo,
  as the cases of catalog_opm do.
- How does the malformed case check the failure? With `expect` on the rows before the core row and
  the message of the spec, and a second case that compares the exit status, stdout and stderr of the
  copy and the mirror.
- Which version does the tree on core 2 pin? `v2.0.0-beta.4`. The spec names none.
- The tree of the existing case `mirror: cli` keeps the catalog at `v4.6.0`. Only its core pin and
  its expected core row change.
- The cases of "no core row" check that no row holds the text `opmodel.dev/core@`.
- The agreement case on core 1 compares `WORKTREE` on a clean, committed tree. It adds no case for a
  tree with uncommitted edits.
- The case "A recorded value of the cli that no copy has" changes only the cli's value of `pins.sh`,
  with a `sed` range from the line `cli)` to the next `;;`. It was red before the code because the
  table also held the old value of `cascade.sh`.
- The Done when line maps to the agreement case on core 1 and to the three cases of the recorded
  files. No extra case.

The code writer:

- Both comments (above `publish_paths` and of the mirror sources) say that the files of cli are the
  copies of the suite, the files of its move to core 1.2.0. The cli commit `105cadee` and its date of
  read are gone.
- "the commits named above" in the comment of the mirror sources became "the files named above",
  because the comments now name no commit.

The docs writer:

- Do the mentions of `core@v2` in `AGENTS.md` and in `references/mention-guard.md` change? No. They
  are examples of the mention rule, not statements about the cli's pin.

## Bugs, fix slices and leads

- Bugs fixed: none.
- Bugs left: none.
- Fix slices: none.
- Leads: none from the writers.

## Disputed tests

None.

## Guard tests

Five of the 14 new cases pass before the code, by design. The test writer ran the break check for
them, in one run of the full wiring suite with every break in place at once (969 passed, 18 failed),
then restored `wiring/lib.sh` with `git checkout` and removed the extra file. Each guard failed on its
own assertion. The session then saw that the tree held only test files, and its own red check run
showed the five guards passing.

| Guard test | Scenario | The break |
| --- | --- | --- |
| `mirror: cli with no template module file reports no catalog row and no core row` | A cli tree with no module file of the minimal template | a core row printed at the end of `pins_cli` |
| `mirror: cli and its copy agree with no template module file` | The copy and the mirror agree on a tree with no module file of the minimal template | the same |
| `mirror: cli's recorded .tasks/cascade/classes is the sha256 of its copy` | Each recorded value of the cli is the sha256 of its copy | one digit of the recorded value changed |
| `mirror: cli records three files` | Each recorded value of the cli is the sha256 of its copy | a fourth row added to the table |
| `static: the lint reads none of the cli's copies` | The folder of the cli's copies holds no script name | a file `break.sh` in the folder |

The last one holds by the test data of the tests commit, not by code, as for the other receivers'
copies.

## Base failures and checkout failures

None. No command ran in a changed form.

The test command and the check command ran with `shellcheck` 0.11.0 first on `PATH`, the version
that the CI of this repo pins. The `shellcheck` of the machine is 0.12.0. The two parts of the test
command ran each in a shell call of its own.

## Checks that failed

None. The red check passed at the first round: 10 cases failed on the behaviour of their scenario
(9 new cases and the changed case `mirror: cli`), and 5 passed as guards. The test lock held. The
test command and the check command passed at the code commit.

## Stops

None.

## Rules and commands

Project rules: i2c.yaml repo.rules.commit, repo.rules.release, AGENTS.md ## Text rules

Check command: task check:commit, passed (`Totals: 11 passed, 0 failed (11 items)`) at the code
commit. Not run at the tests commit.

## Docs

No doc changed in the docs pass, so the build made no docs commit. The code commit holds the one doc
that the plan names, `references/cascade-security.md`. The docs writer read `README.md`, `AGENTS.md`,
`CONTEXT.md` and every file under `references/`, and found no other text that the change made false.

### Answers

None.
