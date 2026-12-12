# Design

## Context

See `proposal.md` for the reason. This section holds only what shapes the approach.

- One function of the resolver, `on_main` in `.github/scripts/cascade/lib/release.sh`, answers
  whether a release tag is trusted. It clones the repo once per run (bare, commits only, `main`
  only), fetches the one tag by its name, and tests whether the commit of the tag is an ancestor of
  `main`.
- The function has two callers inside the resolver: `newest`, which skips a candidate with a
  warning, and the subcommand `tag-on-main`, which exits 3. The publish script of the receive
  workflow runs `tag-on-main` on every moved pin and reads only its exit code.
- Every pin of core, of any major, maps to the repo `core` with no tag prefix. The checked tag of
  core `v1.2.0` is `v1.2.0`.
- The spec of the resolver forbids `api.github.com` and any token for this check, and says that a
  git failure after four attempts is exit 1, never a guess.
- Callers pin this repo by commit, so the change reaches a receiver only when its pin moves.

## Goals / Non-Goals

**Goals:**

- A core tag on the branch named after its major is accepted by `newest`, by `tag-on-main` and so by
  the publish step.
- Every answer of today stays as it is for a tag on `main`, and for every repo other than core.
- One place holds the rule.

**Non-Goals:**

- No caller of the function changes: not `newest`, not the subcommand, not the publish script, and
  none of their texts.
- No check that the major branch is protected. That is a precondition (below).
- No workflow changes. The triggers, job names, permissions and timeouts of every workflow stay as
  they are, and the required check `Resolver tests` runs the new cases with no edit.

## The rule

The function MUST answer in this order:

1. It clones the repo and fetches the tag as today. A tag that the repo does not hold is not
   accepted, and no branch is fetched.
2. It tests the commit of the tag against `main`. A tag on `main` is accepted, and no other branch
   is fetched.
3. For a repo other than `core`, a tag that is not on `main` is not accepted. The function MUST NOT
   fetch any other branch of that repo.
4. For `core`, it takes the major of the tag and builds the branch name `v<major>`. The major MUST
   be digits only: the function MUST NOT build a refspec from any other text, and a tag with no
   such major is not accepted.
5. It fetches that one branch into the same clone, and tests the commit of the tag against it. A tag
   on that branch is accepted. A tag that is not on it is not accepted.
6. A branch that core does not hold is not accepted, and is no error.

The function SHOULD fetch a major branch at most once per run, and SHOULD keep the answer "core
holds no such branch" for the rest of the run, as it keeps the clone.

### Command syntax and exit codes

No command gains or loses an argument, a flag or an environment variable. The exit codes keep their
numbers. The Interface sheet below gives each one with its meaning after the change.

### Network requests

The change adds one request, made only for a core tag that is not on `main`:

- `git fetch --quiet --no-tags origin +refs/heads/v<major>:refs/heads/v<major>` in the bare clone,
  whose origin is `https://github.com/open-platform-model/core`.
- It MUST run through the resolver's isolated git wrapper, like the clone and the tag fetch: no
  system or global config, no credential helper, no prompt, no token, and a stalled transfer
  aborted after 60 seconds.
- Success: the branch exists in the clone, and the ancestor test runs.
- The remote holds no such branch (git ends with the words `couldn't find remote ref`): not
  accepted, no retry.
- Any other failure: retried, four attempts in all, with sleeps of 2, 4 and 8 seconds through
  `CASCADE_SLEEP`, then exit 1 with a message that names the branch and the repo.
- An ancestor test that ends with a status other than 0 or 1 is exit 1, as today.

The change sends no request to `api.github.com` and no request with a credential.

## Precondition

The trust in a tag on `main` rests on two facts: `main` takes only reviewed pull requests, and only
the release App makes a tag. The same two facts MUST hold for each branch of core named `v` and a
number, or the rule trusts a branch that anybody with write access can make:

- The branch is protected like `main`, and such a branch cannot be created by a plain push.
- The branch is admitted to the release Environment of core.

Both are GitHub settings of the owner. The resolver cannot check them, because it reads GitHub with
git only and holds no token. No task of this change sets or tests them.

## Research & Decisions

One fact of the design needed a check with running code: can the main-only, commits-only clone of
the resolver learn about a second branch? The folder `evidence/01-git-branch-fetch/` holds the
check (`check.sh`), its output and a note (`README.md`). It ran with real git, against a local
remote and against core on `github.com`. It shows:

- The fetch of `+refs/heads/v1:refs/heads/v1` works in the clone that was made with
  `--single-branch --branch main --filter=tree:0`.
- The clone holds commits only after that fetch, so the fetch brings no tree.
- The ancestor test then answers 0 for a tag on that branch and 1 for a tag on no branch.
- A branch that the remote does not hold fails with `fatal: couldn't find remote ref`, the same
  words that the tag fetch already relies on.
- The real tag `v1.1.0` of core is on the branch `v1` and not on `main`.

The decisions, each with the options that were weighed and the reason, are in `decisions.md`.

## Decisions

See `decisions.md` in this folder.

## Kept scenarios

The four modified requirements keep their scenarios of today word for word: "A forged tag", "Git
failure", "One version checked on its own" and "A pin moved to a forged tag". Their cases exist in
the two suites and stay as they are, so no slice lists them. The modified requirement of the
publish step gains no scenario: only its words change, from "not on its repo's `main`" to "not
accepted".

## Risks / Trade-offs

- [A branch of core named `v` and a number that nobody protects] → A forged tag on it would pass.
  The precondition above names what the owner must keep. The rule is limited to `core`, to that one
  form of branch name and to the major of the tag itself, so a tag `v1.2.0` is never tried against a
  branch `v2`.
- [The protection of the `v1` branch lapses and nothing reports it] → No job of this repo checks
  it. A later change can add an assertion on that branch to the daily ruleset check of the tag
  ledger.
- [The warning and the refusal still say `main` for a core tag on neither branch] → The texts stay
  true, and the reference says that for core the check also covers the major branch.
- [A later git release changes the words of the missing-ref error] → The fetch would then count as
  a failure and end with exit 1 after four attempts: the cascade stops, and never accepts a tag by
  mistake. The tag fetch has the same dependency today.
- [No test runs the publish step with a core pin] → The publish script holds no rule of its own,
  and its existing cases prove that it obeys the exit code of `tag-on-main`.

## Seam map

Settled at Architecture design.

| Part | Its tests go through | Catches | Misses | Outside systems |
| --- | --- | --- | --- | --- |
| The resolver command line | `cascade-resolve.sh tag-on-main` and `cascade-resolve.sh newest`, run by `bash .github/scripts/cascade/test/run.sh` | The exit code and the output for a core tag on its major branch, on neither branch, with no major branch, for a missing tag and for another repo; the retries and the exit 1 of the branch fetch; the warning of `newest`; which fetches ran | What real git and `github.com` answer to the fetch of a branch. The runnable check in `evidence/01-git-branch-fetch/` showed it once | `github.com` over git: a fake, the `git` stand-in of the suite, which gains a fixture for a second branch. GHCR: a fake, the `curl` stand-in of the suite |
| The publish tag check | The publish cases of `bash .github/scripts/cascade/wiring/test/run.sh`, which do not change. The rule itself is proven through the row The resolver command line | A publish step that stops obeying the exit code of `tag-on-main` | A publish run with a real core pin: the toy receiver of the suite holds one sandbox pin | `github.com` over git: the same fake, reached through the stand-in of the wiring suite. The GitHub API: a fake, the `gh` stand-in |

The two critical behaviours of the change are caught by the first row: which tags of core are
accepted, and that no other repo has a second accepted branch. No behaviour of the change is left
without a row.

## Interface sheet

Settled at Program design.

### The resolver command line

Names that a caller uses:

- `cascade-resolve.sh tag-on-main <pin-key> <v>`
- `cascade-resolve.sh newest <kind> [<coordinate>] --current <v> [--asset NAME]... [--pre] [--repo-root DIR] [--expect <v>] [--max-wait SECONDS] [--json]`
- The environment variables `CASCADE_WARNINGS` (a file that gets one line per warning) and
  `CASCADE_SLEEP` (the program that sleeps between two attempts).

What a caller must know:

- `tag-on-main` prints nothing on stdout. Its exit codes:
  - 0: the tag is accepted, or the pin has no tag to check. A tag is accepted when its commit is on
    `main` of its repo, or, for a pin of `core`, on the branch of core named `v` and the major of
    the tag.
  - 3: the tag is not accepted: the repo does not hold it, or its commit is on no accepted branch.
    For core this covers a major branch that core does not hold.
  - 1: git failed after four attempts: the clone, or a fetch, the fetch of the major branch
    included.
  - 2: a usage error, as the requirement on the subcommands and exit codes of the resolver says. The
    change adds none.
- `newest` answers a candidate only when its tag is accepted by the same rule. It skips any other
  published candidate with the warning "`<v>` is published but its tag is not on `<repo>` main;
  skipped" and goes on with the next one. Its exit codes and its output do not change.
- Order: `main` is always tried first. A caller cannot ask for a branch, and cannot switch the rule
  off.
- Requests: the resolver fetches a major branch only for a core tag that exists and is not on
  `main`. For any other repo, for a tag on `main` and for a tag that the repo does not hold, it
  fetches no branch. A test sees each fetch in the log of the `git` stand-in.

What the part hides:

- How the clone, the fetches and the ancestor test are made.
- Which branch held an accepted tag.
- That the clone and a fetched branch are kept for the run.

### The publish tag check

Names that a caller uses: none of its own. The publish script of the receive workflow runs it on
every pin that the new tip moves.

What a caller must know:

- It refuses the plan with the words "whose tag is not on its repo's main" when `tag-on-main` exits
  3. Its other refusals are outside this change.
- The change edits nothing in it. For a core pin it now passes a tag on the major branch, because
  `tag-on-main` exits 0 for it.

What the part hides: that it holds no rule of its own on which branch counts.

## Libraries

Settled at Program design.

none

## Docs

Settled at Slices and tests.

### New

- A reader must learn that a core tag is also accepted on the branch named after its major, that
  `main` is tried first, that a missing major branch means not accepted, and that every other repo
  keeps the main-only rule: `references/cascade-resolver.md`.
- A reader must learn the precondition: each branch of core named `v` and a number is protected
  like `main` and admitted to the release Environment, and the resolver does not check it:
  `references/cascade-resolver.md`.

### Changed

- The rule of `newest` and `tag-on-main` on which release tags are trusted. Search the docs for
  `Tags must be on main`, `on its repo's main`, `ancestor of` and `tag-on-main`.
- The meaning of exit 0 and exit 3 of `tag-on-main`. Search the docs for `exit 0 on` and
  `3 when not`.

### Retired

none

### Removed

none

## Slices

### S1: tag-on-main accepts a core tag on its major branch

Delivers: A core tag on its major branch
Seam: The resolver command line
May affect: .github/scripts/cascade/test/cases/newest.sh; .github/scripts/cascade/wiring/test/cases/bound.sh; .github/scripts/cascade/wiring/test/cases/publish.sh
Depends on: none
Done when: `tag-on-main opmodel.dev/core@v1 v1.2.0` exits 0 for a tag that is on core's branch `v1` and not on `main`, with one clone, one fetch of the tag and one fetch of `refs/heads/v1` in the git log of the case.
Evidence: evidence/01-git-branch-fetch/README.md (outside tool: real git can fetch a second branch into the main-only clone, and what it prints for a branch that the remote does not hold)

### S2: the fetch of the major branch is retried

Delivers: One failed fetch of the major branch is retried; The fetch of the major branch fails four times
Seam: The resolver command line
May affect: .github/scripts/cascade/test/cases/newest.sh
Depends on: S1
Done when: a fixture that fails the fetch of core's branch `v1` four times gives exit 1 with four fetch lines of that branch in the git log and the sleeps 2, 4 and 8 in the sleep log, and a fixture that fails it once gives exit 0.
Evidence: none

### S3: the limits of the rule, and newest

Delivers: Tests only: A core tag on main needs no second branch; A core tag on neither branch; Core holds no branch of that major; A core tag that does not exist; Another repo keeps the main-only rule; A core candidate on its major branch; A core candidate on neither branch
Seam: The resolver command line
May affect: .github/scripts/cascade/test/cases/newest.sh
Depends on: S1
Done when: each of the seven scenarios has a case in the resolver suite that passes, and the case of another repo shows no fetch of `refs/heads/` in its git log.
Evidence: none
