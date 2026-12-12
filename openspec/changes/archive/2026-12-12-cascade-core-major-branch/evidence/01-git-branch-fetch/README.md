# Git check: a second branch in the resolver's tree-less clone

## Hypothesis

A bare clone made with `--single-branch --branch main --filter=tree:0 --no-tags` can fetch a second
branch later by its refspec, the ancestor test of a tag against that branch then works with commits
only, and a branch that the remote does not hold fails with the words `couldn't find remote ref`.

## Setup

`check.sh` copies nothing from a repo. It runs git with the options of the resolver's own clone and
fetch (`.github/scripts/cascade/lib/release.sh` of `open-platform-model/.github` at commit `2ab0ca4`,
read, not imported), with git 2.56.1.

- The offline part builds a local remote with `main`, a branch `v1` that left `main` one commit
  earlier, a tag on each, and one tag on a commit that neither branch has. It serves the remote over
  `file://`.
- The live part runs the same steps against `https://github.com/open-platform-model/core`,
  anonymous and read only, with the tags `v2.0.0-beta.4` and `v1.1.0` and the branch `v1`.

## Run

```sh
bash check.sh --live
```

Without `--live` it runs the offline part only. `output.txt` holds the output of the run of
2026-12-12.

## Outcome

```text
== offline: a local remote over file://
clone: refs after the clone: refs/heads/main
tag v2.0.0 against main: exit 0
tag v1.2.0 against main: exit 1
branch v1 fetched: refs now: refs/heads/main refs/heads/v1 refs/tags/v1.2.0 refs/tags/v2.0.0
tag v1.2.0 against v1: exit 0
tag v2.0.0 against v1: exit 1
forged tag v1.9.9 against main: exit 1
forged tag v1.9.9 against v1: exit 1
fetch of the missing branch v97: exit 128, stderr: fatal: couldn't find remote ref refs/heads/v97
object types in the clone:       4 commit
== live: core on github.com
clone: refs after the clone: refs/heads/main
tag v2.0.0-beta.4 against main: exit 0
tag v1.1.0 against main: exit 1
branch v1 fetched: refs now: refs/heads/main refs/heads/v1 refs/tags/v1.1.0 refs/tags/v2.0.0-beta.4
tag v1.1.0 against v1: exit 0
tag v2.0.0-beta.4 against v1: exit 1
fetch of the missing branch v97: exit 128, stderr: fatal: couldn't find remote ref refs/heads/v97
object types in the clone:     210 commit
```

Two more facts that the run shows:

- The clone holds commits only after every step, so the branch fetch brings no tree.
- The real tag `v1.1.0` of core is on the branch `v1` and not on `main`. Today's resolver therefore
  skips it.

Hypothesis held. The fetch of `+refs/heads/v1:refs/heads/v1` works in the main-only clone, offline
and on github.com, and the ancestor test then answers 0 for a tag on that branch and 1 for a tag on
no branch.
