# Spec Delta

## ADDED Requirements

### Requirement: The mirror of library names its core pin at major 1

The mirror of library SHALL name its core row `opmodel.dev/core@v1`, as library's own `pins.sh` does after its move to core 1.2.0. The version of the row SHALL be the text that the constant `DefaultSchemaModule` of `opm/schema/loader.go` holds behind `opmodel.dev/core@`. The mirror SHALL fail for a version that is not a v-prefixed version, with a message that names `opmodel.dev/core@v1`.

#### Scenario: Library on core 1

- **WHEN** the mirror of library reads a commit whose `opm/schema/loader.go` holds `DefaultSchemaModule = "opmodel.dev/core@v1.2.0"` and whose `testdata/parity/cue.mod/module.cue` pins `opmodel.dev/catalogs/opm@v4` at `v4.9.0`
- **THEN** it reports the row `opmodel.dev/core@v1`, `core`, `shipped`, `v1.2.0` with the label `need-human-review`, then the row `opmodel.dev/catalogs/opm@v4`, `opm catalog`, `test`, `v4.9.0` with no label

#### Scenario: A library tree with no loader file

- **WHEN** the mirror of library reads a commit that holds no `opm/schema/loader.go`
- **THEN** it reports no core row and the row of the opm catalog

#### Scenario: A malformed core version of library

- **WHEN** the mirror of library reads the commit `HEAD`, whose constant is `opmodel.dev/core@1.2`
- **THEN** it exits 1 with the message `opmodel.dev/core@v1 at HEAD reads '1.2', not a v-prefixed version`
