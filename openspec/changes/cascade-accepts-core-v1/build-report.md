# Build report

Base: main

The local branch `main` of this checkout is one commit behind `origin/main` (`70abeb0`). The build
compared the working branch with `origin/main`, which is the newest ref of the default branch.

## Slices

| Slice | Commit | Title |
| --- | --- | --- |
| S1 tests | `353b2fbe6fe491695b4c0628fab9c28e6afea017` | `test(cascade): cover the major of a core release in pair and label` |
| S1 code | `fa5c308b0a53155dbb3681d7d4a3f709f2010fb2` | `feat(cascade): take the major of a core release from its tag` |
| S2 tests | `59468d46a12dc19fdf792d12d3be7ebe1c47833d` | `test(cascade): cover the catalog's mirror and its copies on core 1` |
| S2 code | `0b9f8ac7975ffc19812242d6da45556696a72759` | `feat(cascade): move the catalog's mirror to core at major 1` |

The test command after each code commit:

| After | Resolver suite | Wiring suite |
| --- | --- | --- |
| The unchanged code | 385 passed, 0 failed | 923 passed, 0 failed |
| S1 code | 385 passed, 0 failed | 936 passed, 0 failed |
| S2 code | 385 passed, 0 failed | 946 passed, 0 failed |
| The docs commit | 385 passed, 0 failed | 946 passed, 0 failed |

## The copies of the catalog's files

The three copies under `.github/scripts/cascade/wiring/test/receivers/catalog_opm/` were built a
second time, outside the repo, from the files of the catalog's `main` with the edit that the plan of
the catalog's move gives (one token in `pins.sh`, the same token in two lines of `cascade.sh`). The
result equals the evidence files of this change and the committed copies, byte for byte.

| Copy | sha256, measured on the committed file |
| --- | --- |
| `pins.sh.copy` | `529767956d4a5b8a0574ee210804edeaa0be4c11bd4ef72d9b679098438c4f12` |
| `classes.copy` | `83e67ce0d82150b3847a13100ef36dab818a37338a6ba6b9c9e77f30cd5e24e1` |
| `cascade.sh.copy` | `b83f33a63d0c7c0c4ae2367d80adb7a47f32228691b1eca9dfaf9448742ff05f` |

The three values equal the values of the catalog's plan and the rows of `mirror_sources catalog_opm`.

## Assumptions of the writers

S1, test writer:

- Does a test need a stub to build? No: the functions exist, so the tests fail on their assertions.
- How does a test read `P_EXPECT`? Through the helper `pv` of the suite, which prints the return
  code, the source, the tags, the pair and the reason.
- How do the compute cases run as catalog_opm? A pin reader of the toy repo reports its one version
  under the key of `TOY_KEY`, the helper `core_case` runs the compute steps, and the stand-in for
  `gh` answers the pull request list and the release list of core. The release lists hold only the
  releases that the scenarios name.
- Does "A core path with no major is no cascade pin" need a compute case? No: the case stands at the
  changelog map, as the task asks. A compute case would pass with no proof.

S1, code writer:

- How wide is the pattern of the changelog map? `opmodel.dev/core@v[0-9]*`, the same pattern as the
  map of the resolver from a pin key to a repo (read in `lib/release.sh` by the session).
- What does the pair print for a core tag with no major? Nothing, with return 1, as the design says.

S2, test writer:

- Where does the copy of the catalog's reader run? In the small git repo of the mirror cases, because
  the reader finds its checkout with git.
- Which versions do the trees hold? The opm CLI at `v1.0.0-beta.14` on all three trees, and core at
  `v2.0.0-beta.2` on the tree that is still on core 2.
- How is a malformed version found? By the words `malformed version` on standard error.
- How is a wrong recorded value made? A copy of `lib.sh` with the value of `classes` changed, kept in
  the scratch folder of the case. The real `lib.sh` is not edited.
- Which exit code does a malformed version give? The spec does not say. The case asks for 1 from the
  mirror, as the mirror cases of the suite do, and for any code but 0 from the copy.
- Does "by `WORKTREE` on a clean tree" hold for the mirror too? The case reads both ways with both
  readers.

S2, code writer:

- How do the two comments name the source of the catalog's files? As the files after its move to
  core 1, held in the suite under `test/receivers/catalog_opm/`, with no commit id.

Docs writer:

- Does another doc than `references/cascade-security.md` describe the changed behaviour? No.
- Does the new text name the later moves by repo? No: it says "a receiver", with catalog_opm as the
  one that has copies in the suite.

## Bugs, fix slices and leads

None.

## Disputed tests

None.

## Guard tests

Each passes before the code of its slice, by design.

| Case | Scenario that it guards |
| --- | --- |
| `map: expect pair for a core tag of major 2 with a prerelease` | A core tag of major 2 keeps its pair |
| `payload: a core tag of major 2 keeps its pair` | A core tag of major 2 keeps its pair |
| `map: changelog source of core at major 2` | A pin of core at major 2 keeps its check |
| `labels: a pin of core at major 2 keeps its breaking check (guard)` | A pin of core at major 2 keeps its check |
| `map: a core path with no major has no changelog source` | A core path with no major is no cascade pin |
| `labels: breaking core releases outside the range do not count, another major included` | A core release of another major is outside the range |
| `mirror: catalog_opm's recorded .tasks/cascade/classes is the sha256 of its copy` | Each recorded value is the sha256 of its copy |
| `static: the lint reads none of the catalog's copies` | The lint leaves the copies alone |

Two of them are rulings of the session, because the report of the test writer did not use the word
guard for them:

- The case of a core release of another major gives `deps-cascade` alone before the code, because the
  old map read no release of core for a pin of major 1. The label does not change with the code, and
  the trial of the plan lists the range of the check among the cases that hold what must stay.
- The recorded value of `classes` does not change in this change, so its case passes before the code.

## Failures and stops

- Base failures and checkout failures: none.
- Failed checks (red check, test lock, test command, check command): none.
- Stops of the build: none.
- The form of the commands: both ran as `i2c.yaml` gives them. `shellcheck` 0.11.0, the version that
  CI pins, stood first on `PATH` for every run of the check command, because the machine's own is
  0.12.0.

## Owner answers that hold for this build

The session that runs the road gave this build the owner's four build answers of 2026-12-12, which
the owner extended on 2026-12-13 to every change of the road: a branch commit whose scope the guide
does not list is kept; a branch commit with no scope is kept; one more fix round is allowed when a
verify pass after the fix round holds only findings about text; text findings that are left after
that round are fixed in one commit and listed for the result review. The build used none of them.

## Rules and checks

Project rules: i2c.yaml repo.rules.commit, repo.rules.release, AGENTS.md ## Text rules

Check command: task check:commit, exit 0 at each code commit and at the docs commit

## Docs

The docs commit: `ceafdaa06838bbe40f6298af9512f9827fbdc9fe`
`docs(cascade): say how a receiver's move across a core major lands`. It changes
`references/cascade-security.md`, in the part on keeping the mirrors in step.

## Text fixed after verify

Verify passed with no finding and left five leads. One lead named a sentence of this change that
was not exact: `references/cascade-security.md` said "A recorded value that has no copy fails too",
and the suite checks only that each recorded value equals its copy. The session of the road
replaced the sentence with "The failed case names the file whose recorded value differs from its
copy." The edit is text only. No verify pass read it; the test command and the check command ran
again after it, and the result review names it. The other four leads are left as they are.
