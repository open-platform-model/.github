# Build report

Base: main

The local branch `main` of this checkout is behind the remote. Every comparison of the build used
`origin/main` at `ab6d03ca`, the commit that the working branch starts from.

The build started at the first slice. It stopped once, before the tests commit, and resumed in the
same session at the red check (see Stops).

## Slices

### S1: the controller's mirror follows its move to core 1

- Tests commit: `bb10250ba7151746fcb2b26129b67fbffeb6f61c`,
  `test(cascade): cover the controller's core 1 mirror and recorded files`
- Code commit: `b913b660202d32db52d586bf8399879427a99f5c`,
  `feat(cascade): follow the controller's pin reader and files to core 1`

The tests commit holds tasks 1.1, 1.2 and 1.3: the four copies under
`.github/scripts/cascade/wiring/test/receivers/opm-controller/` and the cases in `cases/bound.sh`
and `cases/static.sh`. The code commit holds tasks 1.4 and 1.5 and the ticked boxes. Task 1.6 is the
run of the four gates at the code commit.

The copies were taken from the built branch of the controller's move, in the worktree of its first
slice (head `046218c7`), which this build only read. Before any code was written, the sha256 of the
four files there were compared with the values of the plan. All four are equal, and each copy has
the bytes of its evidence file (`cmp`):

| Copy | sha256 |
| --- | --- |
| `pins.sh.copy` | `02c0bc4074e6de60b66888219c1f4cf3b128e6810176a2bf9d309409ea3cda51` |
| `lib.sh.copy` | `d72bca993a94d836cb91959b869fdeba5a0d9043a1263af0ecef7135d0f3b7aa` |
| `classes.copy` | `46419df9ba39b70d869e4be0dfc5fb539d6f874fa633df0a23c3923942eeb073` |
| `cascade.sh.copy` | `6ca180637889ce40d88b828da6209513274b8daace8851cb22f302f39729e750` |

The counts of the suites:

| Suite | Before the build | After the tests commit | After the code commit | After the docs commit |
| --- | --- | --- | --- | --- |
| Resolver | 385 passed, 0 failed | 385 passed, 0 failed | 385 passed, 0 failed | 385 passed, 0 failed |
| Wiring | 959 passed, 0 failed | 964 passed, 9 failed | 973 passed, 0 failed | 973 passed, 0 failed |

The wiring suite gained 15 cases and lost one: the old case of the controller, whose tree was on
core 2. The plan's trial counted 973 cases.

## Assumptions of the writers

The test writer:

- How does a case run only the suite's own files? It does not: `cases/bound.sh` uses helpers of
  earlier case files, so every run was the full suite.
- How does a case change only the controller's value of `pins.sh`? With a `sed` range from the line
  `opm-controller)` to the next `;;`, because every receiver records a `pins.sh`. The case expects
  the single path, so it was red while the table also held the old `cascade.sh` value.
- Which version does the tree on core 2 pin? `v2.0.0-beta.4`. The spec names none.
- What does a refusal compare on stdout? The rows before the core row only (library and the opm
  catalog), as the task says. The scenarios do not say whether the opm CLI row is absent.
- The Done when line maps to the case of the copy beside the mirror on core 1 and to the four cases
  of the recorded files. No extra case.

The code writer:

- How does the comment above `publish_paths` keep the commit of cli and drop the commit of
  opm-controller? The sentence was rewritten so that only the cli commit and its date of read stay.
- Does the later text of the reference, "with a byte copy of its recorded files in the suite, as for
  catalog_opm", change? No. It is generic and still true.

The docs writer:

- Is the move of the controller to core 1.2.0 stated as a fact in the reference? Yes, as the design
  says. The sentence of the code commit stays.
- Does the list of what a partner change holds need text for the controller? No. It is generic.

## Bugs, fix slices and leads

- Bugs fixed: none.
- Bugs left: none.
- Fix slices: none.
- Leads: none from the writers.

## Disputed tests

None.

## Guard tests

Six of the 15 new cases pass before the code, by design. The session ran the break check for them
itself, in one run of the full wiring suite with every break in place at once, and then restored
`wiring/lib.sh` with `git checkout` and removed the extra file. Each guard failed on its own
assertion (955 passed, 18 failed in that run).

| Guard test | Scenario | The break |
| --- | --- | --- |
| `mirror: opm-controller with no hello module file reports no core row` | A controller tree with no module file of the hello fixture | the read of the hello module file made to run when the file is missing |
| `mirror: opm-controller and its copy agree with no hello module file, with no core row` | The copy and the mirror agree on a tree with no module file of the hello fixture | the same |
| `mirror: opm-controller's recorded .tasks/cascade/lib.sh is the sha256 of its copy` | Each recorded value of the controller is the sha256 of its copy | one digit of the recorded value changed |
| `mirror: opm-controller's recorded .tasks/cascade/classes is the sha256 of its copy` | Each recorded value of the controller is the sha256 of its copy | one digit of the recorded value changed |
| `mirror: opm-controller records four files` | Each recorded value of the controller is the sha256 of its copy | a fifth row added to the table |
| `static: the lint reads none of the controller's copies` | The folder of the controller's copies holds no script name | a file `break.sh` in the folder |

The last one holds by the test data of the tests commit, not by code, as for library's copies.

## Base failures and checkout failures

None. No command ran in a changed form.

The test command and the check command ran with `shellcheck` 0.11.0 first on `PATH`, the version
that the CI of this repo pins. The `shellcheck` of the machine is newer. The two parts of the test
command ran each in a shell call of its own.

## Checks that failed

None. The red check passed at the first round: 9 new cases failed on the behaviour of their
scenario, and 6 passed as guards. The test lock held. The test command and the check command passed
at the code commit and after the docs commit.

## Stops

One. The session that ran the build handed back to its caller while the test writer of S1 was still
running, before the red check. Nothing was committed then. The caller resumed the build in the same
session: the session read the test writer's work from the tree and its report, ran the red check and
the break checks, and went on from the tests commit. The test writer had not run the break checks of
its guards, so the session ran them.

## Rules and commands

Project rules: i2c.yaml repo.rules.commit, repo.rules.release, AGENTS.md ## Text rules

Check command: task check:commit, passed (`Totals: 11 passed, 0 failed (11 items)`) at the code
commit and at the docs commit. Not run at the tests commit.

## Docs

Docs commit: `555116d584d89dc7a534ce4c2cb076c0cf2940dc`,
`docs(cascade): rewrap the mirror paragraphs of the security reference`.

It rewraps the two paragraphs of `references/cascade-security.md` that the code commit changed,
with no change of wording. The docs writer read `README.md`, `AGENTS.md`, `CONTEXT.md` and every
file under `references/`, and found no other text that the change made false.

### Answers

None.
