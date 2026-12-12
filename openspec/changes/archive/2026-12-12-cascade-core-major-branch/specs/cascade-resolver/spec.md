# Spec Delta

## ADDED Requirements

### Requirement: A core tag is also accepted on the branch named after its major

For a pin whose versions are tags of the repo `core`, a tag whose commit is not on `main` SHALL be accepted when its commit is on the branch of `core` named `v<major of the tag>` (the tag `v1.2.0` on the branch `v1`). `main` SHALL be tried first, and a tag on `main` SHALL be accepted with no fetch of another branch. A tag on neither branch, a tag whose major branch `core` does not hold, and a tag that `core` does not hold SHALL NOT be accepted.

#### Scenario: A core tag on its major branch

- **WHEN** the tag `v1.2.0` of `core` points to a commit that is on core's branch `v1` and not on its `main`
- **THEN** `tag-on-main opmodel.dev/core@v1 v1.2.0` exits 0

#### Scenario: A core tag on main needs no second branch

- **WHEN** the tag `v2.0.0-beta.2` of `core` points to a commit on core's `main`
- **THEN** `tag-on-main opmodel.dev/core@v2 v2.0.0-beta.2` exits 0 and fetches no branch

#### Scenario: A core tag on neither branch

- **WHEN** the tag `v1.3.0` of `core` points to a commit that neither core's `main` nor its branch `v1` has
- **THEN** `tag-on-main opmodel.dev/core@v1 v1.3.0` exits 3

#### Scenario: Core holds no branch of that major

- **WHEN** the tag `v0.7.0` of `core` points to a commit that is not on core's `main`, and `core` holds no branch `v0`
- **THEN** `tag-on-main opmodel.dev/core@v0 v0.7.0` exits 3

#### Scenario: A core tag that does not exist

- **WHEN** `core` holds no tag `v1.4.0`
- **THEN** `tag-on-main opmodel.dev/core@v1 v1.4.0` exits 3 and fetches no branch

### Requirement: Only core has a second accepted branch

For every repo other than `core`, a tag SHALL be accepted only when its commit is on that repo's `main`, and the resolver SHALL fetch no other branch of that repo.

#### Scenario: Another repo keeps the main-only rule

- **WHEN** the tag `v1.2.0` of `library` points to a commit that is on a branch `v1` of `library` and not on its `main`
- **THEN** `tag-on-main github.com/open-platform-model/library v1.2.0` exits 3 and fetches no branch

## MODIFIED Requirements

### Requirement: Newest answers only candidates whose tag is on main

For a pin whose versions are tags of an `open-platform-model` repo, `newest` SHALL answer a published candidate only when its tag is accepted: on that repo's `main`, or by "A core tag is also accepted on the branch named after its major". A candidate whose tag is not accepted, or is missing, SHALL be skipped with the warning "`<v>` is published but its tag is not on `<repo>` main; skipped", and the walk SHALL continue with the next candidate.

#### Scenario: A forged tag

- **WHEN** the Go proxy lists library `v1.2.0` and `v1.1.0`, both published, and the `v1.2.0` tag points to a commit not on library's `main`
- **THEN** `newest go github.com/open-platform-model/library --current v1.0.0` prints `v1.1.0` and warns that `v1.2.0`'s tag is not on main

#### Scenario: A core candidate on its major branch

- **WHEN** GHCR lists core `v1.2.0`, published, and its tag points to a commit that is on core's branch `v1` and not on its `main`
- **THEN** `newest cue opmodel.dev/core@v1 --current v1.1.0` prints `v1.2.0` and writes no warning

#### Scenario: A core candidate on neither branch

- **WHEN** GHCR lists core `v1.3.0` and `v1.2.0`, both published, the `v1.3.0` tag points to a commit that neither core's `main` nor its branch `v1` has, and the `v1.2.0` tag is on the branch `v1`
- **THEN** `newest cue opmodel.dev/core@v1 --current v1.1.0` prints `v1.2.0` and warns "`v1.3.0` is published but its tag is not on `core` main; skipped"

### Requirement: The tag check uses git only

The resolver SHALL learn whether a tag is accepted with git only (a tree-less bare clone of the repo's `main`, a fetch of the one tag and, for a `core` tag that is not on `main`, a fetch of the one major branch, each isolated like `git ls-remote`: no system or global config, no credential helper, no prompt), never with `api.github.com`; a git failure after four attempts SHALL be exit 1, never a guess. A major branch that the repo does not hold is not a git failure.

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

`tag-on-main <pin-key> <v>` SHALL answer whether the tag of `<v>` is accepted, for one version: exit 0 when the tag is on its repo's `main`, when it is a `core` tag on the branch that "A core tag is also accepted on the branch named after its major" names, or when the pin has no tag to check; 3 when the tag is missing or not accepted; 1 on a git failure after four attempts.

#### Scenario: One version checked on its own

- **WHEN** the `v1.2.0` tag of library points to a commit not on library's `main`
- **THEN** `tag-on-main github.com/open-platform-model/library v1.2.0` exits 3, and `tag-on-main example.com/mod v0.2.0` exits 0 without a clone
