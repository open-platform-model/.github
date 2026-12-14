# Spec Delta

## ADDED Requirements

### Requirement: The mirror of opm-controller reads its core pin at major 1

The mirror of opm-controller SHALL read the core pin of `test/fixtures/modules/hello/cue.mod/module.cue` under the key `opmodel.dev/core@v1` and SHALL name its core row by that key, as the controller's own `pins.sh` does after its move to core 1.2.0. The row SHALL have the name `core`, the class `test` and no label. The mirror SHALL report no core row for a commit that holds no such module file.

#### Scenario: The controller on core 1

- **WHEN** the mirror of opm-controller reads a commit whose `go.mod` requires library at `v1.0.0-beta.11`, whose sample Platform pins `opmodel.dev/catalogs/opm@v4` at `4.9.0`, whose `test/fixtures/modules/hello/cue.mod/module.cue` pins `opmodel.dev/core@v1` at `v1.2.0` and whose `.opm-cli-version` holds `v1.0.0-beta.14`
- **THEN** it reports the row of library at `v1.0.0-beta.11`, the row of the opm catalog at `v4.9.0`, the row `opmodel.dev/core@v1`, `core`, `test`, `v1.2.0` with no label, then the row of the opm CLI at `v1.0.0-beta.14`

#### Scenario: A controller tree with no module file of the hello fixture

- **WHEN** the mirror of opm-controller reads a commit that holds no `test/fixtures/modules/hello/cue.mod/module.cue`
- **THEN** it reports no core row and the rows of library, the opm catalog and the opm CLI

### Requirement: The mirror of opm-controller refuses a core pin with no valid version

For a `test/fixtures/modules/hello/cue.mod/module.cue` that holds no version under the key `opmodel.dev/core@v1`, or a version that is not a v-prefixed version, the mirror of opm-controller SHALL exit 1 with a message that names the module file and `opmodel.dev/core@v1`, as the controller's own `pins.sh` does. The rows that stand before the core row SHALL be on stdout then.

#### Scenario: A controller tree that is still on core 2

- **WHEN** the mirror of opm-controller reads a commit whose `test/fixtures/modules/hello/cue.mod/module.cue` pins `opmodel.dev/core@v2` and no core at major 1
- **THEN** it reports the rows of library and the opm catalog, then exits 1 with the message `test/fixtures/modules/hello/cue.mod/module.cue: no valid version for opmodel.dev/core@v1 (read '')`

#### Scenario: A malformed core version of the controller

- **WHEN** the mirror of opm-controller reads a commit whose `test/fixtures/modules/hello/cue.mod/module.cue` pins `opmodel.dev/core@v1` at `1.2`
- **THEN** it reports the rows of library and the opm catalog, then exits 1 with the message `test/fixtures/modules/hello/cue.mod/module.cue: no valid version for opmodel.dev/core@v1 (read '1.2')`
