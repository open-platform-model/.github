# Tasks

## 1. The rule

- [x] 1.1 Add `has_major_branches` and read the major after the tag's prefix in `on_main`. Verify: `bash .github/scripts/cascade/test/run.sh` passes with the new cases for library, cli, opm-controller (both trains) and catalog_opm.
- [x] 1.2 Move the main-only case to a repo outside the list, and add a tag on the branch of another major. Verify: the same suite.
- [x] 1.3 State the rule in the header of `cascade-resolve.sh` and in `references/cascade-resolver.md`. Verify: `task check:commit` and the wiring suite.
