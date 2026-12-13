# Spec Delta

## ADDED Requirements

### Requirement: The wiring suite holds the catalog's mirrored files

The wiring suite SHALL hold a byte copy of each file of catalog_opm whose sha256 `mirror_sources` records, under `.github/scripts/cascade/wiring/test/receivers/catalog_opm/`: `pins.sh.copy`, `classes.copy` and `cascade.sh.copy`. The sha256 of each copy SHALL equal the value that `mirror_sources` records for that file. No lint SHALL read a copy as a script of this repo.

#### Scenario: Each recorded value is the sha256 of its copy

- **WHEN** the recorded files of catalog_opm are read from `mirror_sources`
- **THEN** each of the three recorded sha256 equals the sha256 of the copy of that file in the suite

#### Scenario: A recorded value that no copy has

- **WHEN** a recorded sha256 of catalog_opm differs from the sha256 of the copy of that file
- **THEN** a case of the wiring suite fails and names the file

#### Scenario: The lint leaves the copies alone

- **WHEN** the files named `*.sh` under `.github/scripts/` are listed, as the lint of this repo lists them
- **THEN** no file under `.github/scripts/cascade/wiring/test/receivers/` is among them

### Requirement: The wiring suite runs the catalog's reader beside the mirror

The wiring suite SHALL run the copy of catalog_opm's `pins.sh` and the `.github` mirror of the catalog's pins on the same commits. Both SHALL report the same rows, or both SHALL fail.

#### Scenario: The copy and the mirror agree on a tree on core 1

- **WHEN** the copy of the catalog's `pins.sh` and the mirror read a commit that pins `opmodel.dev/core@v1` at `v1.2.0`, by the commit and by `WORKTREE` on a clean tree
- **THEN** both report the same rows, and the rows hold the core pin

#### Scenario: The copy and the mirror agree on a tree on core 2

- **WHEN** both read a commit that pins `opmodel.dev/core@v2` and no core at major 1
- **THEN** both report the same rows, and no row holds a core pin

#### Scenario: The copy and the mirror both refuse a malformed version

- **WHEN** both read a commit that pins `opmodel.dev/core@v1` at `1.2`
- **THEN** both exit with a status other than 0 and a message that names a malformed version
