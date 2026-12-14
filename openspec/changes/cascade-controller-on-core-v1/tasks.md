# Tasks

Gates for the section (the repo's Validation Gates): `shellcheck` on every `*.sh` under
`.github/scripts/` and on the test stand-ins; `actionlint` on `.github/workflows/*.yml`;
`bash .github/scripts/cascade/test/run.sh` and `bash .github/scripts/cascade/wiring/test/run.sh`;
`openspec validate --all --strict`. All run offline. Every path below is under
`.github/scripts/cascade/wiring/`, apart from the evidence of the change and the reference file.

The build starts after the owner approved the plan of the controller's move. When that review
changed the controller's `.tasks/cascade/pins.sh` or `.tasks/cascade/cascade.sh`, stop before 1.1:
the evidence files and the two values of `design.md` must follow first.

## 1. The controller's mirror follows its move to core 1

- [ ] 1.1 Copy the four evidence files of the change into `test/receivers/opm-controller/`, byte for byte: `evidence/01-controller-mirror-trial/controller-pins.sh.copy` as `pins.sh.copy`, `controller-lib.sh.copy` as `lib.sh.copy`, `controller-classes.copy` as `classes.copy` and `controller-cascade.sh.copy` as `cascade.sh.copy`. Verify: `sha256sum` of the four new files prints the four values of `evidence/01-controller-mirror-trial/controller-files-sha256.txt`.
- [ ] 1.2 In `test/cases/bound.sh`, in the part on the pin mirrors, give the existing case of the controller a tree whose `go.mod` requires library at `v1.0.0-beta.11`, whose sample Platform pins the opm catalog at `4.9.0`, whose hello fixture pins `opmodel.dev/core@v1` at `v1.2.0` and whose `.opm-cli-version` holds `v1.0.0-beta.14`, for the scenario "The controller on core 1", and add cases for "A controller tree with no module file of the hello fixture", "A controller tree that is still on core 2" and "A malformed core version of the controller". Lay `pins.sh.copy` and `lib.sh.copy` side by side in the fixture folder, as `pins.sh` and `lib.sh`, and run that reader beside the mirror on the same commits, for the scenarios "The copy and the mirror agree on the controller on core 1" (by the commit and by `WORKTREE`), "The copy and the mirror agree on a tree with no module file of the hello fixture", "The copy and the mirror both refuse a controller tree on core 2" and "The copy and the mirror both refuse a malformed version of the controller". A refusal holds the rows before the core row on stdout: compare them too. `evidence/01-controller-mirror-trial/trial-cases.sh.txt` drafts the cases.
- [ ] 1.3 In `test/cases/bound.sh`, add one case for each of the four recorded files of the controller and one for their count, for the scenario "Each recorded value of the controller is the sha256 of its copy", and one case for "A recorded value of the controller that no copy has", which runs the helper of the recorded files on a copy of `lib.sh` with the value of the controller's `.tasks/cascade/pins.sh` changed and gets that path. All go through the helper that takes the receiver as an argument. In `test/cases/static.sh`, add the case of the scenario "The folder of the controller's copies holds no script name".
- [ ] 1.4 In `lib.sh`, set the two texts of `pins_opm_controller` that name core and the two values of `mirror_sources opm-controller` as the section "The rules" of `design.md` gives them, and correct the comment above `publish_paths` and the comment of the mirror sources so that both say where the files of opm-controller come from. Verify: the cases of 1.2 and 1.3 pass, and `shellcheck` is clean on `lib.sh`.
- [ ] 1.5 In `references/cascade-security.md`, in the part on keeping the mirrors in step, work through the lists New and Changed of the section "Docs" of `design.md`. Verify: the text on how a mirror is checked and the text on the copies of the suite both name opm-controller beside catalog_opm and library.
- [ ] 1.6 Run every gate. Verify: all four are green.
