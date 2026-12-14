# Spec Delta

## ADDED Requirements

### Requirement: The wiring suite holds the mirrored files of the cli

The wiring suite SHALL hold a byte copy of each file of cli whose sha256 `mirror_sources` records, under `.github/scripts/cascade/wiring/test/receivers/cli/`: `pins.sh.copy`, `classes.copy` and `cascade.sh.copy`. The sha256 of each copy SHALL equal the value that `mirror_sources` records for that file. No copy SHALL have a name that ends in `.sh`.

#### Scenario: Each recorded value of the cli is the sha256 of its copy

- **WHEN** the recorded files of cli are read from `mirror_sources`
- **THEN** there are three of them, and each recorded sha256 equals the sha256 of the copy of that file in the suite

#### Scenario: A recorded value of the cli that no copy has

- **WHEN** the recorded sha256 of the cli's `.tasks/cascade/pins.sh` differs from the sha256 of `pins.sh.copy`
- **THEN** a case of the wiring suite fails and names `.tasks/cascade/pins.sh`

#### Scenario: The folder of the cli's copies holds no script name

- **WHEN** the files named `*.sh` under `.github/scripts/` are listed, as the lint of this repo lists them
- **THEN** the folder `.github/scripts/cascade/wiring/test/receivers/cli/` exists and none of its files is among them

### Requirement: The wiring suite runs the cli's reader beside the mirror

The wiring suite SHALL run the copy of the cli's `pins.sh` and the `.github` mirror of the cli's pins on the same commits. Both SHALL report the same rows, or both SHALL fail with the same rows before the failure and the same message.

#### Scenario: The copy and the mirror agree on the cli on core 1

- **WHEN** the copy of the cli's `pins.sh` and the mirror read a commit whose `templates/minimal/cue.mod/module.cue` pins `opmodel.dev/core@v1` at `v1.2.0`, by the commit and by `WORKTREE` on a clean tree
- **THEN** both report the same rows, and one row is `opmodel.dev/core@v1`, `core`, `shipped`, `v1.2.0` with no label

#### Scenario: The copy and the mirror agree on a cli tree on core 2

- **WHEN** both read a commit whose `templates/minimal/cue.mod/module.cue` pins `opmodel.dev/core@v2` and no core at major 1
- **THEN** both exit 0 and report the same rows, and no row holds a core pin

#### Scenario: The copy and the mirror agree on a tree with no module file of the minimal template

- **WHEN** both read a commit that holds no `templates/minimal/cue.mod/module.cue`
- **THEN** both report the same rows, and no row holds a core pin

#### Scenario: The copy and the mirror both refuse a malformed version of the cli

- **WHEN** both read the commit `HEAD` whose `templates/minimal/cue.mod/module.cue` pins `opmodel.dev/core@v1` at `1.2`
- **THEN** both exit with a status other than 0, print the same rows before the failure and print the same message, which names `opmodel.dev/core@v1` and the text `1.2`
