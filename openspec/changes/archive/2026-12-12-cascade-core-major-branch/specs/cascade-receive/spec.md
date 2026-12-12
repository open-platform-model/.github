# Spec Delta

## MODIFIED Requirements

### Requirement: Publish checks the tag of each moved pin

For `push` and `recreate`, and for every pin whose version differs between the merge base and the new tip (read with the `.github` pin mirror), `publish` SHALL run the resolver's `tag-on-main` itself and SHALL refuse when `tag-on-main` answers that the tag is not accepted (exit 3) or the check fails, so a forged tag is refused even when `compute` skipped the resolver. The resolver alone decides which tags are accepted.

#### Scenario: A pin moved to a forged tag

- **WHEN** the new tip moves a pin to `v0.2.0` and that tag of its repo is not on `main`
- **THEN** `publish` refuses with "whose tag is not on its repo's main" before the mint
