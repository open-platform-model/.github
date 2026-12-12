# Tasks

Gates for every section (the repo's Validation Gates): `shellcheck` on every `*.sh` under
`.github/scripts/` and on the test stand-ins; `actionlint` on `.github/workflows/*.yml`;
`bash .github/scripts/cascade/test/run.sh` and `bash .github/scripts/cascade/wiring/test/run.sh`;
`openspec validate --all --strict`. All run offline. Every path below is under
`.github/scripts/cascade/`.

## 1. tag-on-main accepts a core tag on its major branch

- [x] 1.1 In the `git` stand-in `test/shim/git`, add the fixture of a second branch, as its header comment then says: a file `git/<repo>.branch.<name>` in the fixture folder means that the remote holds the branch `<name>`, and each of its lines is a tag whose commit is on that branch and not on `main`. A fetch of `+refs/heads/<name>:refs/heads/<name>` in the stand-in's clone creates the branch when the file is present, and fails with `fatal: couldn't find remote ref refs/heads/<name>` when it is absent. A fetch of a tag that the file lists puts the tag on the commit of that branch. The fetch is logged to `git.log` like the tag fetch. Verify: every existing case of `bash test/run.sh` and of `bash wiring/test/run.sh` passes with the changed stand-in.
- [x] 1.2 In `test/cases/newest.sh`, add the case of the scenario "A core tag on its major branch", in the `expect` form, through `cascade-resolve.sh tag-on-main opmodel.dev/core@v1 v1.2.0`, with a `check` that the git log holds one clone, the fetch of the tag and one fetch of `refs/heads/v1`. Verify: the case is listed by name in the output of `bash test/run.sh newest`.
- [x] 1.3 In `lib/release.sh`, extend the function that answers the tag check, by the section "The rule" of `design.md`: `main` first; for the repo `core` only, a tag that is not on `main` is tried against the branch `v<major of the tag>`, fetched into the same clone through the isolated git wrapper; the major is digits only; a branch that core does not hold means not accepted; in this section any other failure of the branch fetch ends the run with exit 1 at once. No caller of the function changes. Verify: `bash test/run.sh` passes, the new case included.
- [x] 1.4 Update the comment of that function and the header comment of `cascade-resolve.sh` (the paragraph on `newest` and `tag-on-main`), so that both state the rule for core. Verify: `shellcheck` is clean on both files, and neither comment says that a tag must be on `main` without the core rule.
- [x] 1.5 Run every gate. Verify: all four are green.

## 2. The fetch of the major branch is retried

- [ ] 2.1 In the `git` stand-in, add the marker that fails the fetch of a branch, `git/<repo>.branch.<name>.fail`, counted like the other fail markers (always when empty, else for the first N calls). In `test/cases/newest.sh`, add the cases of the scenarios "One failed fetch of the major branch is retried" and "The fetch of the major branch fails four times", with a `check` on the four fetch lines of the branch in the git log and on the sleeps 2, 4 and 8 in the sleep log. Verify: both cases are listed by name in the output of `bash test/run.sh newest`.
- [ ] 2.2 In `lib/release.sh`, retry a failed fetch of the major branch like the tag fetch: four attempts in all, the sleeps 2, 4 and 8 through `CASCADE_SLEEP`, a note on stderr for each retry, then exit 1 with a message that names the branch and the repo. A branch that core does not hold stays not accepted, with no retry. Verify: `bash test/run.sh` passes, both new cases included.
- [ ] 2.3 Run every gate. Verify: all four are green.

## 3. The limits of the rule, and newest

- [ ] 3.1 In `test/cases/newest.sh`, add one case for each of these scenarios, through `cascade-resolve.sh tag-on-main`: "A core tag on main needs no second branch", "A core tag on neither branch", "Core holds no branch of that major", "A core tag that does not exist" and "Another repo keeps the main-only rule". The cases of "A core tag on main needs no second branch", "A core tag that does not exist" and "Another repo keeps the main-only rule" also `check` that the git log holds no fetch of `refs/heads/`. Verify: the five cases are listed by name in the output of `bash test/run.sh newest`, and each passes.
- [ ] 3.2 In `test/cases/newest.sh`, add one case for each of these scenarios, through `cascade-resolve.sh newest cue opmodel.dev/core@v1 --current v1.1.0`: "A core candidate on its major branch" (stdout `v1.2.0`, no warning) and "A core candidate on neither branch" (stdout `v1.2.0`, the warning for `v1.3.0` on stderr and in the `CASCADE_WARNINGS` file). Verify: both cases are listed by name in the output of `bash test/run.sh newest`, and each passes.
- [ ] 3.3 Run every gate. Verify: all four are green.
