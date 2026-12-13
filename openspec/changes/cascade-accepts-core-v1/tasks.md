# Tasks

Gates for every section (the repo's Validation Gates): `shellcheck` on every `*.sh` under
`.github/scripts/` and on the test stand-ins; `actionlint` on `.github/workflows/*.yml`;
`bash .github/scripts/cascade/test/run.sh` and `bash .github/scripts/cascade/wiring/test/run.sh`;
`openspec validate --all --strict`. All run offline. Every path below is under
`.github/scripts/cascade/wiring/`, apart from the evidence of the change.

## 1. A core release names its own major

- [x] 1.1 In `test/cases/lib.sh`, beside the map cases and the payload cases that they extend, add cases in the `expect` form for these scenarios: "A core tag of major 1 names core at major 1" (the pair of `core` and `v1.2.1`, and the payload `{"source":"core","tags":["v1.2.1"]}` at catalog_opm), "A core tag of major 2 keeps its pair" (the payload `{"source":"core","tags":["v2.0.0-beta.5"]}` at library; the existing case of the pair stays), "The last tag gives the major" and "A core tag with no major gives no pair" (the tag `latest`, exit 1, no output). Add cases for the changelog map of the scenarios "A pin of core at major 2 keeps its check" and "A core path with no major is no cascade pin": `opmodel.dev/core@v1`, `opmodel.dev/core@v2` and `opmodel.dev/core@v3` each give the repo `core` with an empty tag prefix, and `opmodel.dev/core` gives exit 1 with no output.
- [x] 1.2 In `test/cases/compute.sh`, in the part on the labels and the breaking check, add three cases that run the compute steps as catalog_opm on the toy repo, as `evidence/01-core-major-trial/trial-cases.sh.txt` drafts them: a pin reader of the toy that reports its one version under a core key from the environment, the pull request list of catalog_opm and the release lists of its upstreams answered by the `gh` stand-in. They cover the scenarios "A breaking core release inside major 1", "A core release of another major is outside the range" and "A pin of core at major 2 keeps its check", each with the pins, the releases and the labels of its scenario.
- [x] 1.3 In `lib.sh`, change `expect_pair` and `changelog_source` as the section "The rules" of `design.md` says, with a comment on each that gives the reason in its own words. Verify: the cases of 1.1 and 1.2 pass, and `shellcheck` is clean on `lib.sh`.
- [x] 1.4 Run every gate. Verify: all four are green.

## 2. The catalog's mirror follows its move to core 1

- [ ] 2.1 Copy the three evidence files of the change into `test/receivers/catalog_opm/`, byte for byte: `evidence/01-core-major-trial/catalog-pins.sh.copy` as `pins.sh.copy`, `catalog-classes.copy` as `classes.copy` and `catalog-cascade.sh.copy` as `cascade.sh.copy`. Verify: `sha256sum` of the three new files prints the three values of `evidence/01-core-major-trial/catalog-files-sha256.txt`.
- [ ] 2.2 In `test/cases/bound.sh`, in the part on the pin mirrors, give the existing case of catalog_opm a module file that pins `opmodel.dev/core@v1` at `v1.2.0` and the opm CLI at `v1.0.0-beta.14`, for the scenario "The catalog on core 1", and add cases for "A catalog tree that is still on core 2" and "A malformed core version". On the same three commits, run `test/receivers/catalog_opm/pins.sh.copy` beside the mirror, for the scenarios "The copy and the mirror agree on a tree on core 1" (by the commit and by `WORKTREE`), "The copy and the mirror agree on a tree on core 2" and "The copy and the mirror both refuse a malformed version".
- [ ] 2.3 In `test/cases/bound.sh`, add a helper that reads `mirror_sources catalog_opm` from a given `lib.sh` and prints each recorded path whose sha256 differs from its copy. Add one case for each of the three recorded files, for the scenario "Each recorded value is the sha256 of its copy", and one case for "A recorded value that no copy has", which runs the helper on a copy of `lib.sh` with one changed value and gets the path of that file. In `test/cases/static.sh`, add the case of the scenario "The lint leaves the copies alone".
- [ ] 2.4 In `lib.sh`, set the key of `pins_catalog_opm` and the two values of `mirror_sources catalog_opm` as the section "The rules" of `design.md` gives them, and correct the comment above `publish_paths` and the comment of the mirror sources so that both say where the files of catalog_opm come from. Verify: the cases of 2.2 and 2.3 pass.
- [ ] 2.5 Run every gate. Verify: all four are green.
