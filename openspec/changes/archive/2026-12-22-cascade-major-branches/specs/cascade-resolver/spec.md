## MODIFIED Requirements

### Requirement: Newest answers only candidates whose tag is on main

For a pin whose versions are tags of an `open-platform-model` repo, `newest` SHALL answer a published candidate only when its tag is accepted: on that repo's `main`, or by "A release tag is also accepted on the branch named after its major". A candidate whose tag is not accepted, or is missing, SHALL be skipped with the warning "`<v>` is published but its tag is not on `<repo>` main; skipped", and the walk SHALL continue with the next candidate.

#### Scenario: A forged tag

- **WHEN** the Go proxy lists library `v1.2.0` and `v1.1.0`, both published, and the `v1.2.0` tag points to a commit that neither library's `main` nor its branch `v1` has
- **THEN** `newest go github.com/open-platform-model/library --current v1.0.0` prints `v1.1.0` and warns that `v1.2.0`'s tag is not on main

#### Scenario: A core candidate on its major branch

- **WHEN** GHCR lists core `v1.2.0`, published, and its tag points to a commit that is on core's branch `v1` and not on its `main`
- **THEN** `newest cue opmodel.dev/core@v1 --current v1.1.0` prints `v1.2.0` and writes no warning

#### Scenario: A core candidate on neither branch

- **WHEN** GHCR lists core `v1.3.0` and `v1.2.0`, both published, the `v1.3.0` tag points to a commit that neither core's `main` nor its branch `v1` has, and the `v1.2.0` tag is on the branch `v1`
- **THEN** `newest cue opmodel.dev/core@v1 --current v1.1.0` prints `v1.2.0` and warns "`v1.3.0` is published but its tag is not on `core` main; skipped"

#### Scenario: A library candidate on its major branch

- **WHEN** the Go proxy lists library `v1.0.1`, published, and its tag points to a commit that is on library's branch `v1` and not on its `main`
- **THEN** `newest go github.com/open-platform-model/library --current v1.0.0` prints `v1.0.1`

### Requirement: The tag check uses git only

The resolver SHALL learn whether a tag is accepted with git only (a tree-less bare clone of the repo's `main`, a fetch of the one tag and, for a tag that is not on `main` in a repo with major branches, a fetch of the one major branch, each isolated like `git ls-remote`: no system or global config, no credential helper, no prompt), never with `api.github.com`; a git failure after four attempts SHALL be exit 1, never a guess. A major branch that the repo does not hold is not a git failure.

#### Scenario: Git failure

- **WHEN** the clone of the source repo fails four times
- **THEN** `newest` exits 1

#### Scenario: One failed fetch of the major branch is retried

- **WHEN** the tag `v1.2.0` of `core` is on core's branch `v1` and not on its `main`, and the fetch of the branch `v1` fails once and then succeeds
- **THEN** `tag-on-main opmodel.dev/core@v1 v1.2.0` exits 0 after one retry

#### Scenario: The fetch of the major branch fails four times

- **WHEN** the tag `v1.2.0` of `core` is not on core's `main`, and the fetch of the branch `v1` fails four times
- **THEN** `tag-on-main opmodel.dev/core@v1 v1.2.0` exits 1 after four attempts, with sleeps of 2, 4 and 8 seconds between them

### Requirement: tag-on-main answers the check for one version

`tag-on-main <pin-key> <v>` SHALL answer whether the tag of `<v>` is accepted, for one version: exit 0 when the tag is on its repo's `main`, when it is on the branch that "A release tag is also accepted on the branch named after its major" names, or when the pin has no tag to check; 3 when the tag is missing or not accepted; 1 on a git failure after four attempts.

#### Scenario: One version checked on its own

- **WHEN** the `v1.2.0` tag of library points to a commit that neither library's `main` nor its branch `v1` has
- **THEN** `tag-on-main github.com/open-platform-model/library v1.2.0` exits 3, and `tag-on-main example.com/mod v0.2.0` exits 0 without a clone

## ADDED Requirements

### Requirement: A release tag is also accepted on the branch named after its major

For a pin whose versions are tags of `core`, `library`, `cli`, `opm-controller` or `catalog_opm`, a tag whose commit is not on `main` SHALL be accepted when its commit is on the branch of that repo named `v<major of the tag>`, where the major is read after the tag's prefix. `main` SHALL be tried first, and a tag on `main` SHALL be accepted with no fetch of another branch.

#### Scenario: A core tag on its major branch

- **WHEN** the tag `v1.2.0` of `core` points to a commit that is on core's branch `v1` and not on its `main`
- **THEN** `tag-on-main opmodel.dev/core@v1 v1.2.0` exits 0

#### Scenario: A core tag on main needs no second branch

- **WHEN** the tag `v2.0.0-beta.2` of `core` points to a commit on core's `main`
- **THEN** `tag-on-main opmodel.dev/core@v2 v2.0.0-beta.2` exits 0 and fetches no branch

#### Scenario: A tag with a prefix on its major branch

- **WHEN** the tag `opm-v4.9.1` of `catalog_opm` is on its branch `v4` and not on `main`, and the tag `opm_controller-v1.0.1` of `opm-controller` is on its branch `v1` and not on `main`
- **THEN** `tag-on-main opmodel.dev/catalogs/opm@v4 v4.9.1` and `tag-on-main opmodel.dev/modules/opm_controller@v1 v1.0.1` exit 0

### Requirement: A tag on no accepted branch is refused

A tag on neither `main` nor the branch of its major, a tag whose major branch the repo does not hold, and a tag that the repo does not hold SHALL NOT be accepted.

#### Scenario: A core tag on neither branch

- **WHEN** the tag `v1.3.0` of `core` points to a commit that neither core's `main` nor its branch `v1` has
- **THEN** `tag-on-main opmodel.dev/core@v1 v1.3.0` exits 3

#### Scenario: Core holds no branch of that major

- **WHEN** the tag `v0.7.0` of `core` points to a commit that is not on core's `main`, and `core` holds no branch `v0`
- **THEN** `tag-on-main opmodel.dev/core@v0 v0.7.0` exits 3

#### Scenario: A core tag that does not exist

- **WHEN** `core` holds no tag `v1.4.0`
- **THEN** `tag-on-main opmodel.dev/core@v1 v1.4.0` exits 3 and fetches no branch

#### Scenario: A tag on the branch of another major

- **WHEN** the tag `v1.0.1` of `library` points to a commit that is on its branch `v2` only
- **THEN** `tag-on-main github.com/open-platform-model/library v1.0.1` exits 3

### Requirement: Every other repo keeps the main-only rule

For every repo that "A release tag is also accepted on the branch named after its major" does not name, a tag SHALL be accepted only when its commit is on that repo's `main`, and the resolver SHALL fetch no other branch of that repo.

#### Scenario: A repo with no major branches

- **WHEN** the tag `v1.2.0` of `docs-kit` points to a commit that is on a branch `v1` of `docs-kit` and not on its `main`
- **THEN** `tag-on-main github.com/open-platform-model/docs-kit v1.2.0` exits 3 and fetches no branch

## REMOVED Requirements

### Requirement: A core tag is also accepted on the branch named after its major

**Reason**: The rule now holds for five repos, not for core alone.

**Migration**: "A release tag is also accepted on the branch named after its major" holds every scenario of this requirement.

### Requirement: Only core has a second accepted branch

**Reason**: Library, the cli, opm-controller and catalog_opm have a second accepted branch too.

**Migration**: "Every other repo keeps the main-only rule" replaces it.
