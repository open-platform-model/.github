# Spec Delta

## ADDED Requirements

### Requirement: The mirror of cli reads its core pin at major 1

The mirror of cli SHALL read the core pin of `templates/minimal/cue.mod/module.cue` under the key `opmodel.dev/core@v1` and SHALL name its core row by that key, as the cli's own `pins.sh` does after its move to core 1.2.0. The row SHALL have the name `core`, the class `shipped` and no label. The mirror SHALL report no core row, and SHALL exit 0, for a commit whose module file holds no core at major 1, and for a commit that holds no such module file.

#### Scenario: The cli on core 1

- **WHEN** the mirror of cli reads a commit whose `go.mod` requires library at `v1.0.0-beta.11`, whose `internal/controller/pin.go` names the controller release `v1.0.0-beta.11` and the module version `0.2.0`, and whose `templates/minimal/cue.mod/module.cue` pins `opmodel.dev/catalogs/opm@v4` at `v4.9.0` and `opmodel.dev/core@v1` at `v1.2.0`
- **THEN** it reports the row of library at `v1.0.0-beta.11`, the row of opm-controller at `v1.0.0-beta.11`, the row of the opm-controller module at `v0.2.0`, the row of the opm catalog at `v4.9.0`, then the row `opmodel.dev/core@v1`, `core`, `shipped`, `v1.2.0` with no label

#### Scenario: A cli tree that is still on core 2

- **WHEN** the mirror of cli reads a commit whose `templates/minimal/cue.mod/module.cue` pins `opmodel.dev/core@v2` and no core at major 1
- **THEN** it exits 0 and reports the rows of library, opm-controller, the opm-controller module and the opm catalog, and no core row

#### Scenario: A cli tree with no module file of the minimal template

- **WHEN** the mirror of cli reads a commit that holds no `templates/minimal/cue.mod/module.cue`
- **THEN** it exits 0 and reports the rows of library, opm-controller and the opm-controller module, and no row of the opm catalog or of core

### Requirement: The mirror of cli refuses a core pin that is not a v-prefixed version

For a `templates/minimal/cue.mod/module.cue` that holds a version under the key `opmodel.dev/core@v1` that is not a v-prefixed version, the mirror of cli SHALL exit 1 with a message that names `opmodel.dev/core@v1` and the text that it read, as the cli's own `pins.sh` does. The rows that stand before the core row SHALL be on stdout then.

#### Scenario: A malformed core version of the cli

- **WHEN** the mirror of cli reads a commit whose `templates/minimal/cue.mod/module.cue` pins `opmodel.dev/core@v1` at `1.2`
- **THEN** it reports the rows of library, opm-controller, the opm-controller module and the opm catalog, then exits 1 with the message `opmodel.dev/core@v1: not a v-prefixed version: 1.2`
