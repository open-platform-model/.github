# Spec Delta

## MODIFIED Requirements

### Requirement: A valid payload sets the cascade variables

A valid payload SHALL set `CASCADE_SOURCE`, `CASCADE_TAGS` and one `CASCADE_EXPECT` pair built from the last tag (`catalog_opm` tags lose their `opm-` prefix). For the source `core`, the key of the pair SHALL name core at the module major of that tag's own version: the major is the text of the tag from its `v` to its first dot. A core tag with no such start SHALL give no pair. Only `cascade-sandbox-down` SHALL export `CASCADE_EXTRA_SOURCES=cascade-sandbox-up`.

#### Scenario: The renamed repo's release reaches cli

- **WHEN** cli receives `{"source":"opm-controller","tags":["v1.0.0-beta.9"]}`
- **THEN** the payload is valid and `CASCADE_EXPECT` is `github.com/open-platform-model/opm-controller=v1.0.0-beta.9`

#### Scenario: A core tag of major 1 names core at major 1

- **WHEN** catalog_opm receives `{"source":"core","tags":["v1.2.1"]}`
- **THEN** the payload is valid and `CASCADE_EXPECT` is `opmodel.dev/core@v1=v1.2.1`

#### Scenario: A core tag of major 2 keeps its pair

- **WHEN** library receives `{"source":"core","tags":["v2.0.0-beta.5"]}`
- **THEN** the payload is valid and `CASCADE_EXPECT` is `opmodel.dev/core@v2=v2.0.0-beta.5`

#### Scenario: The last tag gives the major

- **WHEN** catalog_opm receives `{"source":"core","tags":["v2.0.0-beta.5","v1.2.1"]}`
- **THEN** the payload is valid and `CASCADE_EXPECT` is `opmodel.dev/core@v1=v1.2.1`

#### Scenario: A core tag with no major gives no pair

- **WHEN** the pair of the source `core` is asked for the tag `latest`
- **THEN** no pair is printed and the answer is exit 1

### Requirement: The breaking check covers the whole range

The breaking check SHALL cover the whole range between the pin on `main` and the pin on the branch, never read the payload, ignore pins of third-party modules, and on an API error add no label and write a summary warning. A pin of `opmodel.dev/core` at any module major SHALL be a pin of the repo `core`, and the check SHALL read the releases of `core` for it. A core release of another major SHALL count only when its version is inside the range of the pin.

#### Scenario: API error in the breaking check

- **WHEN** the release read of the breaking check fails with an API error
- **THEN** `compute` adds no `deps-cascade:breaking` label and writes a summary warning

#### Scenario: A breaking core release inside major 1

- **WHEN** catalog_opm's pin `opmodel.dev/core@v1` moves from `v1.2.0` to `v1.2.2`, and of the core releases `v1.2.0`, `v1.2.1`, `v1.2.2` and `v2.0.0-beta.5` the bodies of `v1.2.0`, `v1.2.1` and `v2.0.0-beta.5` contain `BREAKING CHANGES`
- **THEN** the planned labels include `deps-cascade:breaking`

#### Scenario: A core release of another major is outside the range

- **WHEN** catalog_opm's pin `opmodel.dev/core@v1` moves from `v1.2.0` to `v1.2.2`, and of the core releases only `v1.2.0` and `v2.0.0-beta.5` contain `BREAKING CHANGES`
- **THEN** the planned labels are `deps-cascade` alone

#### Scenario: A pin of core at major 2 keeps its check

- **WHEN** a pin `opmodel.dev/core@v2` moves from `v2.0.0-beta.4` to `v2.0.0-beta.6`, and of the core releases `v2.0.0-beta.5` and `v1.2.1` contain `BREAKING CHANGES`
- **THEN** the planned labels include `deps-cascade:breaking`

#### Scenario: A core path with no major is no cascade pin

- **WHEN** the breaking check meets the pin key `opmodel.dev/core`, with no major
- **THEN** it reads no release for that pin, as for a third-party module

### Requirement: The mirrored pins report matches the receiver's

The mirror of each receiver's `pins.sh` SHALL report the same rows as that receiver's own `pins.sh` on its `main`. The mirror of catalog_opm SHALL read the core pin under the key `opmodel.dev/core@v1`, as catalog_opm's own `pins.sh` does after its move to core 1.2.0.

#### Scenario: Same rows

- **WHEN** a receiver's own `pins.sh` and its `.github` mirror read the same `main`
- **THEN** both report the same rows

#### Scenario: The catalog on core 1

- **WHEN** the mirror of catalog_opm reads a commit whose `src/cue.mod/module.cue` pins `opmodel.dev/core@v1` at `v1.2.0` and whose `.opm-cli-version` holds `v1.0.0-beta.14`
- **THEN** it reports the row `opmodel.dev/core@v1`, `core`, `shipped`, `v1.2.0` with no label, then the row of the opm CLI at `v1.0.0-beta.14`

#### Scenario: A catalog tree that is still on core 2

- **WHEN** the mirror of catalog_opm reads a commit whose module file pins `opmodel.dev/core@v2` and no core at major 1
- **THEN** it reports no core row and the row of the opm CLI

#### Scenario: A malformed core version

- **WHEN** the mirror of catalog_opm reads a commit whose module file pins `opmodel.dev/core@v1` at `1.2`
- **THEN** it fails with a message that names a malformed version
