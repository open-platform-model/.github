## ADDED Requirements

### Requirement: A catalog release names the catalog at its own major

For the source `catalog_opm`, the key of the `CASCADE_EXPECT` pair SHALL name `opmodel.dev/catalogs/opm` at the module major of the tag's own version. A catalog tag with no major SHALL give no pair. The breaking check SHALL read the releases of `catalog_opm` for a catalog pin at every major.

#### Scenario: A release of catalog 5

- **WHEN** cli receives `{"source":"catalog_opm","tags":["opm-v5.0.0"]}`
- **THEN** `CASCADE_EXPECT` is `opmodel.dev/catalogs/opm@v5=v5.0.0`

#### Scenario: A release of catalog 4

- **WHEN** library receives `{"source":"catalog_opm","tags":["opm-v4.11.0"]}`
- **THEN** `CASCADE_EXPECT` is `opmodel.dev/catalogs/opm@v4=v4.11.0`

#### Scenario: The changelog of a catalog 5 pin

- **WHEN** the source of the pin `opmodel.dev/catalogs/opm@v5` is asked
- **THEN** it is the repo `catalog_opm` with the tag prefix `opm-`

### Requirement: The mirror of cli reports each catalog major

The mirror of cli SHALL report `opmodel.dev/catalogs/opm@v5` of `templates/minimal/cue.mod/module.cue` as `opm catalog` of class `shipped`, then `opmodel.dev/catalogs/opm@v4` of `hack/platform/cue.mod/module.cue` as `opm catalog 4` of class `test`, then the core row. Each catalog row SHALL be left out when its file holds no such pin.

#### Scenario: Both catalog rows

- **WHEN** the mirror reads a commit whose templates pin catalog 5 and whose `hack/platform` pins catalog 4
- **THEN** it reports the catalog 5 row, then the catalog 4 row, then the core row

#### Scenario: No template module file

- **WHEN** the mirror reads a commit with no `templates/minimal/cue.mod/module.cue`
- **THEN** it reports the catalog 4 row, and no catalog 5 row and no core row

## MODIFIED Requirements

### Requirement: The mirror of cli reads its core pin at major 1

The mirror of cli SHALL read the core pin of `templates/minimal/cue.mod/module.cue` under the key `opmodel.dev/core@v1` and SHALL name its core row by that key, as the cli's own `pins.sh` does after its move to core 1.2.0. The row SHALL have the name `core`, the class `shipped` and no label. The mirror SHALL report no core row, and SHALL exit 0, for a commit whose module file holds no core at major 1, and for a commit that holds no such module file.

#### Scenario: The cli on core 1

- **WHEN** the mirror of cli reads a commit whose `go.mod` requires library at `v1.0.0-beta.11`, whose `internal/controller/pin.go` names the controller release `v1.0.0-beta.11` and the module version `0.2.0`, and whose `templates/minimal/cue.mod/module.cue` pins `opmodel.dev/catalogs/opm@v5` at `v5.0.0` and `opmodel.dev/core@v1` at `v1.2.0`, and whose `hack/platform/cue.mod/module.cue` pins `opmodel.dev/catalogs/opm@v4` at `v4.9.0`
- **THEN** it reports the row of library at `v1.0.0-beta.11`, the row of opm-controller at `v1.0.0-beta.11`, the row of the opm-controller module at `v0.2.0`, the row of the opm catalog at `v5.0.0`, the row of the opm catalog 4 at `v4.9.0`, then the row `opmodel.dev/core@v1`, `core`, `shipped`, `v1.2.0` with no label

#### Scenario: A cli tree that is still on core 2

- **WHEN** the mirror of cli reads a commit whose `templates/minimal/cue.mod/module.cue` pins `opmodel.dev/core@v2` and no core at major 1
- **THEN** it exits 0 and reports the rows of library, opm-controller, the opm-controller module and both catalog rows, and no core row

#### Scenario: A cli tree with no module file of the minimal template

- **WHEN** the mirror of cli reads a commit that holds no `templates/minimal/cue.mod/module.cue`
- **THEN** it exits 0 and reports the rows of library, opm-controller and the opm-controller module and the catalog 4 row, and no catalog 5 row and no core row

### Requirement: The mirror of cli refuses a core pin that is not a v-prefixed version

For a `templates/minimal/cue.mod/module.cue` that holds a version under the key `opmodel.dev/core@v1` that is not a v-prefixed version, the mirror of cli SHALL exit 1 with a message that names `opmodel.dev/core@v1` and the text that it read, as the cli's own `pins.sh` does. The rows that stand before the core row SHALL be on stdout then.

#### Scenario: A malformed core version of the cli

- **WHEN** the mirror of cli reads a commit whose `templates/minimal/cue.mod/module.cue` pins `opmodel.dev/core@v1` at `1.2`
- **THEN** it reports the rows of library, opm-controller, the opm-controller module and both catalog rows, then exits 1 with the message `opmodel.dev/core@v1: not a v-prefixed version: 1.2`
