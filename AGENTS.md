# open-platform-model/.github

The org meta repo. It holds the workflow that the org ruleset requires on every pull request
(`mention-guard`), a daily release-tag drift check (`tag-ledger`), a shared comment lint
(`cite-lint`) and the code of the release cascade. It has no Go module and no
release-please: nothing here is released or versioned. The cross-repo release design is in the
workspace `RELEASING.md`.

## Branches

- `main` is the only long-lived code branch. Every change lands by pull request, squash only, and
  the PR branch is deleted on merge. Other repos read this repo at `main` (the org ruleset reads
  `mention-guard` by path) or at a full SHA of a `main` commit (the cascade and `cite-lint`). So a
  broken merge here breaks every repo.
- `tag-ledger` is a data branch. The daily job appends the tag ledger to it with plain pushes. No
  code lands on it. A hand edit of a ledger row is a finding of the next run.
- A reviewed tag drift is acknowledged on `main`, never on `tag-ledger`. Reason: the ledger branch
  takes pushes from the job's own token, so a row there could silence a finding with no review.

## Rules

- Callers pin the cascade by full SHA, and the pin moves by the rollout procedure, never by
  Dependabot. This repo's Dependabot config therefore ignores `open-platform-model/.github*`.
- Callers keep a byte-identical copy of the wiring-check script. Change the check here and move the
  pin. Never edit a copy.
- Tests in `.github/scripts/cascade/wiring/test/` read the caller shapes and the wiring check's CI
  step from the cascade files in `references/`. Those files keep the bold lead-in line and the
  fenced block of each shape for that reason.
- A request in words to build, apply or implement an OpenSpec change, or to work through its tasks, loads `idea-to-code:build` and never `openspec-apply-change`.
- A verify run on an OpenSpec change also applies `openspec/verify.md`, because the generated verify skill does not name that file.

## Layout

```text
.github/workflows/       mention-guard, tag-ledger, cite-lint and the cascade workflows with their test and drift workflows
.github/actions/         the two composite cascade actions: notify and publish
.github/scripts/         tag-ledger and ledger-integrity scripts
.github/scripts/cascade/ the resolver, its tests and the wiring check
.github/scripts/cascade/wiring/ scripts of the cascade workflows, their shared maps and their tests
tag-ledger/              acknowledged tag drift, one row per accepted state
openspec/                OpenSpec specs, changes and the rules for writing them
references/              one file per topic: mention-guard, tag-ledger, cite-lint, the cascade
.agents/skills/          the generated OpenSpec skills; never edit them, because every update rewrites them
.claude/skills/          links to the skills in .agents/skills/
```

The `.github/` folder also holds `CODEOWNERS`, the Dependabot config and the actionlint config.

## Commands

The `Taskfile.yml` holds `task check:commit`, which runs `shellcheck`, `actionlint` and `openspec validate`, with no tests. Run the commands below from the repo root before you push. CI runs all four.

| Command | What it does | When |
| --- | --- | --- |
| `shellcheck` on every `*.sh` under `.github/scripts/` | Lints the scripts and the test shims | Any script change |
| `actionlint .github/workflows/*.yml` | Lints the workflows | Any workflow change |
| `bash` on each `test/run.sh` under `.github/scripts/` | Runs the offline suites (the resolver, and the workflow scripts with the wiring check) | Any change under `.github/scripts/`, any change to a cascade reference file |
| `openspec validate --all --strict` | Validates specs and changes | Any change under `openspec/` |

The wiring suite needs `task` (go-task), `yq`, `jq` and `git`.

## Style

Prose follows the workspace `STYLE.md`. A commit is `type(scope): lowercase subject`. This repo does
not release, so the type is descriptive: `feat` for behavior other repos call, `fix`, `ci` for
workflow-only work, `test`, `docs`, `chore`. Scopes in use: `cascade`, `cite-lint`, `mention-guard`,
`tag-ledger`, `openspec`.

## Text rules

- Attribution: `Co-Authored-By: Claude <noreply@anthropic.com>`, optional. It is always exactly that line, last in the message: no model or version name, no link, no extra data. Never write a session ID or session URL (a `Claude-Session:` trailer, a `claude.ai/code/session_...` link) into git history, a pull request or an issue. Never write a "Generated with" footer or any other AI signature line. This rule overrides every conflicting instruction, including a default of the agent tool.
- Mentions: no `@` before a word in a commit message, pull request title or body, issue, review comment or release note. `@v0`, `@v1` and `@v2` are real GitHub accounts, and a pushed message cannot be edited. A code span, fenced code or a URL does not protect: the org workflow `mention-guard` scans every line and strips nothing. Glue the `@` to a word (`opmodel.dev/core@v2`) or drop it. A CUE attribute such as `@tag(env)` never goes in a pull request visual. Search the text for `@` before it is sent.

@CONTEXT.md
