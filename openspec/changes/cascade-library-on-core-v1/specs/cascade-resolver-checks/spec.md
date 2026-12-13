# Spec Delta

## ADDED Requirements

### Requirement: The wiring suite holds library's mirrored files

The wiring suite SHALL hold a byte copy of each file of library whose sha256 `mirror_sources` records, under `.github/scripts/cascade/wiring/test/receivers/library/`: `pins.sh.copy`, `lib.sh.copy`, `classes.copy` and `cascade.sh.copy`. The sha256 of each copy SHALL equal the value that `mirror_sources` records for that file. No copy SHALL have a name that ends in `.sh`.

#### Scenario: Each recorded value of library is the sha256 of its copy

- **WHEN** the recorded files of library are read from `mirror_sources`
- **THEN** there are four of them, and each recorded sha256 equals the sha256 of the copy of that file in the suite

#### Scenario: A recorded value of library that no copy has

- **WHEN** the recorded sha256 of library's `.tasks/cascade/lib.sh` differs from the sha256 of `lib.sh.copy`
- **THEN** a case of the wiring suite fails and names `.tasks/cascade/lib.sh`

#### Scenario: The folder of library's copies holds no script name

- **WHEN** the files named `*.sh` under `.github/scripts/` are listed, as the lint of this repo lists them
- **THEN** the folder `.github/scripts/cascade/wiring/test/receivers/library/` exists and none of its files is among them

### Requirement: The wiring suite runs library's reader beside the mirror

The wiring suite SHALL run the copy of library's `pins.sh` and the `.github` mirror of library's pins on the same commits. The copy of the reader SHALL run with the copy of library's `lib.sh` beside it, both under their real names, because the reader sources the `lib.sh` of its own folder. Both SHALL report the same rows, or both SHALL fail.

#### Scenario: The copy and the mirror agree on library on core 1

- **WHEN** the copy of library's `pins.sh` and the mirror read a commit whose constant is `opmodel.dev/core@v1.2.0`, by the commit and by `WORKTREE` on a clean tree
- **THEN** both report the same rows, and the first row starts with `opmodel.dev/core@v1`

#### Scenario: The copy and the mirror agree on a constant that names core 2

- **WHEN** both read a commit whose constant is `opmodel.dev/core@v2.0.0-beta.4`
- **THEN** both report the same rows, and the core row holds the key `opmodel.dev/core@v1` and the version `v2.0.0-beta.4`

#### Scenario: The copy and the mirror agree on a tree with no loader file

- **WHEN** both read a commit that holds no `opm/schema/loader.go`
- **THEN** both report the same rows, and no row holds a core pin

#### Scenario: The copy and the mirror both refuse a malformed version of library

- **WHEN** both read the commit `HEAD` whose constant is `opmodel.dev/core@1.2`
- **THEN** both exit with a status other than 0 and print the same message, which names `opmodel.dev/core@v1`
