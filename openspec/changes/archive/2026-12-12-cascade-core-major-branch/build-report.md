# Build report

Base: main

The build ran once, from the first slice to the last, with no stop and no resume. Each slice was
built by fresh sub-agents: a test writer, then a code writer. The third slice adds tests only, so it
had a test writer and no code writer.

## Slices

### S1: tag-on-main accepts a core tag on its major branch

- Tests commit: `85bb91f` test(cascade): cover a core tag on its major branch
- Code commit: `5b37a75` feat(cascade): accept a core tag on the branch of its major

### S2: the fetch of the major branch is retried

- Tests commit: `704d620` test(cascade): cover the retries of the major branch fetch
- Code commit: `8274ded` feat(cascade): retry a failed fetch of the major branch of core

### S3: the limits of the rule, and newest

- Tests commit: `de78e15` test(cascade): cover the limits of the major branch rule
- Closing commit: `57ec0f7` chore(openspec): tick the tasks of the major branch limit tests. It holds
  `tasks.md` alone, because the slice changes no code.

## Other commits of the build

- Plan gate record: `b8e334f` chore(openspec): record the plan gate of cascade-core-major-branch.
  The plan gate was shown under the autonomy `run`, and the owner approved the plan and chose to
  build.
- Docs commit: `62e7ff0` docs(cascade): state the major branch rule for core tags. It changes
  `references/cascade-resolver.md`: a paragraph on the major branch of core, the new meaning of exit
  0 and exit 3 of `tag-on-main`, and a paragraph on the precondition. The test command and the check
  command passed after it.

## Assumptions of the writers

S1, test writer:

- Does the old marker that fails a fetch (`<repo>.fetch.fail`) also fail a branch fetch? No. It
  stays a marker for tag fetches only, so that it cannot change the attempt counts of the retry
  cases.
- Which commit holds a tag of a branch file in the stand-in? A commit made once per clone as a child
  of `main`. So a tag on `main` is also on the branch, as with real git, and a tag of the branch
  file is on the branch and not on `main`.
- What happens when a tag stands in a branch file and in `<repo>.offmain`? The branch file wins. No
  case uses both for one tag.
- How strict is "one clone, one fetch of the tag, one fetch of `refs/heads/v1`"? Each is counted as
  exactly one, and the clone must name the URL of core. The order of the two fetches is not
  asserted.

S1, code writer:

- How is the major read from a tag? It is the text after the leading `v` up to the first dot, and it
  must be digits only. A tag with any other text there gets no branch fetch and is not accepted.
- Do the two new helpers keep their results in shell variables like `ONMAIN`? Yes, because the
  function is never called inside a subshell, so the kept answers last for the run.

S2, test writer:

- Which words must the error after four failed fetches hold? The spec says only "exits 1 after four
  attempts". The case asserts the words `after 4 attempts`, which every other retry of the resolver
  prints, and which the existing clone case asserts. Without them the case would pass before the
  code existed.
- Does the retry case assert the words of the retry note? No. The spec does not give them. The case
  asserts exit 0, two fetch lines of the branch and one sleep of 2 seconds.
- How does a fixture put the tag "not on main" in the case of four failures? With the branch file,
  so the tag is on the branch and the branch fetch is what fails.
- Can a branch whose name ends in `.fail` be a fixture? No. The stand-in reads such a name as a
  marker. No branch of the scenarios has such a name.

S2, code writer:

- Which words does the final error hold? "cannot fetch the branch `v1` of `core` to check its tags
  (failed after 4 attempts: ...)", in the form of the tag fetch.

S3, test writer:

- How does a fixture make a tag that neither `main` nor `v1` has? With `core.offmain` beside a
  branch file that lists another tag. The branch fetch then succeeds, and only the ancestor test
  refuses the tag.
- For "a core tag that does not exist", does the remote hold the branch `v1`? Yes, so that a wrong
  fetch of the branch would succeed and change the answer.
- What counts as "writes no warning"? No `warning:` text on stderr, and an empty `CASCADE_WARNINGS`
  file.
- Which tag list of GHCR do the `newest` cases use? A small list written in the case, so that no
  tag of another major adds a "new major" warning.
- One case goes beyond the words of its scenario: "a core tag on neither branch was tried against
  refs/heads/v1". It shows that the tag is refused by the ancestor test and not by a missing branch.

Docs writer:

- Does the rule need a new section? No. It stands inside the section "Tags must be on main", whose
  heading and first sentence stay, because `main` is still the rule for every repo and the branch
  that is tried first.
- Does the doc name the sleeps, the refspec and the kept answer? No. It says that the fetch is
  retried like the other git calls, four attempts in all.

## Bugs, fix slices and leads

- No writer fixed a bug, and none left one.
- The build added no fix slice.
- One lead, from the session's read of the diff: in the header comment of `cascade-resolve.sh`, the
  first line of the paragraph on `newest` now ends in the middle of a sentence ("... (see the
  exception for core below), for"). The text is true, and only its line breaks are uneven.

## Disputed tests

None.

## Guard tests

Every test of S3 is a guard test: the slice adds tests for behaviour that S1 and S2 built. Each one
passed at once, and each one failed when the test writer broke the rule in the code for one run. The
test writer restored the file after each break, and the session then checked that the tree held only
the test file.

| Case | Scenario that it guards | The break that makes it fail |
| --- | --- | --- |
| tag-on-main: a core tag on main | A core tag on main needs no second branch | `main` is never accepted for core |
| tag-on-main: a core tag on main fetches no branch | A core tag on main needs no second branch | core fetches its major branch also for a tag on `main` |
| tag-on-main: a core tag on neither main nor its major branch | A core tag on neither branch | the ancestor test against the major branch is skipped |
| tag-on-main: a core tag on neither branch was tried against refs/heads/v1 | A core tag on neither branch | the rule for core is removed |
| tag-on-main: a core tag off main when core holds no branch of its major | Core holds no branch of that major | a tag is accepted when its major branch is missing |
| tag-on-main: a core tag that does not exist | A core tag that does not exist | a missing core tag goes on to its major branch |
| tag-on-main: a core tag that does not exist fetches no branch | A core tag that does not exist | a missing core tag goes on to its major branch |
| tag-on-main: a library tag on its branch v1 and not on main | Another repo keeps the main-only rule | every repo tries a major branch |
| tag-on-main: a library tag off main fetches no branch | Another repo keeps the main-only rule | every repo tries a major branch |
| cue: a core candidate on its major branch is the answer | A core candidate on its major branch | the rule for core is removed |
| cue: a core candidate on its major branch writes no warning | A core candidate on its major branch | the rule for core is removed |
| cue: a core candidate on neither branch is skipped for the one on v1 | A core candidate on neither branch | the ancestor test is skipped; and, in a second break, the warning line is removed |
| cue: the warning for a core candidate on neither branch is keyed by the pin | A core candidate on neither branch | the same two breaks |

S1 and S2 hold no guard test: each of their six cases failed before the code existed, on what its
scenario names.

## Base failures, checkout failures and the form of the commands

- The test command passed before the first slice, at each code commit and after the docs commit. Its
  last run printed `385 passed, 0 failed` for the resolver suite and `923 passed, 0 failed` for the
  wiring suite.
- No base failure and no checkout failure was put to the owner.
- The check command ran in one changed form at every run: `task check:commit` with a folder that
  holds shellcheck 0.11.0 first on `PATH`. The session that started the build asked for that form.
  The reason: CI pins shellcheck 0.11.0 (`.github/workflows/cascade-resolver.yml`), and the machine
  has 0.12.0. With 0.12.0, the lint part of the check command fails with the codes SC2336 and SC2337
  in four files that this change does not touch: `wiring-check.sh`, `wiring/receive-publish.sh`,
  `wiring/test/cases/bound.sh` and `wiring/test/lib.sh`. The shellcheck 0.11.0 archive was checked
  against the checksum of that workflow file before use. No owner's answer on this is recorded here.

## Checks that failed

None. No red check, test lock, test command or check command failed in any slice.

## Stops

None.

## Rules and commands

Project rules: i2c.yaml repo.rules.commit, repo.rules.release, AGENTS.md ## Text rules

Check command: `task check:commit`, with shellcheck 0.11.0 first on `PATH`: exit 0 before every
commit that is not a tests commit. Not run before the three tests commits.

## Fix round

The owner's answer at the result gate started this round. Verify had passed with no finding and
eight leads, and the owner approved the result on 2026-12-12. With the approval the owner answered
one question, "Are the two text leads fixed in this pull request, before the merge?", with "Fix them
now". A change to code or docs that the owner asks for at the result gate is a finding, so the two
leads became two findings of the route Fix. No finding needed a test first, so the round had no
test writer and no tests commit. One fresh code writer made the edits.

### Findings

1. Three comments stated the main-only rule with no word on core. Route: Fix. Outcome: fixed. Each
   comment now says that a tag counts on its repo's `main`, or, for core, on the branch named `v`
   and the major of the tag.
   - `.github/scripts/cascade/lib/newest.sh`, the comment above `probe_first`.
   - `.github/scripts/cascade/wiring/receive-publish.sh`, the header comment.
   - `.github/scripts/cascade/wiring/receive-publish.sh`, the comment above `check_tags_on_main`.
2. `references/cascade-resolver.md`, the section "Tags must be on main": the opening sentence gave
   the main-only rule, and the exception for core came only in the next paragraph. Route: Fix.
   Outcome: fixed. The first sentence now names the exception for core and points at the paragraph
   below it.

The writer read the other comments of `cascade-resolve.sh`, `lib/*.sh` and `receive-publish.sh`, and
the files under `references/`, for the same stale text, and found no other place.

### Commits of the round

- `a7eb9c7` docs(cascade): name the core exception beside the main-only rule

### Checks of the round

- Test files: none differs from the commit that the writer started from (`8e04713`), and the tree
  holds no uncommitted test file.
- Test command: exit 0. The resolver suite printed `385 passed, 0 failed`, and the wiring suite
  printed `923 passed, 0 failed`.
- No task box changed: every task was ticked before the round.

### Questions to the owner

None in this round. The round rests on the owner's answer "Fix them now" at the result gate. No
commit of the branch has a test-lock offence, no past commit has a finding, and no base failure was
found, so this section holds no record line.

### Assumptions of the writer

- How is the exception worded in the three comments? In one short form in each: "(for core, or on
  the branch named v and the tag's major)".
- May the opening of the doc point at the paragraph below? Yes. The exception stands in the first
  sentence, with "(see below)", and the details stay in the paragraph on core.

### Leads

- The refusal text that `receive-publish.sh` prints for a moved pin still says "whose tag is not on
  its repo's main", and the warning text of `newest` is unchanged too. The owner's word for this
  round was to edit comments only, because the specs and the tests hold these texts.
- In `receive-publish.sh`, the comment above `check_tags_on_main` now has one short line
  ("... checked"), because the writer did not wrap the line after it again.
- The writer ran shellcheck by hand on `receive-publish.sh`, with the machine's 0.12.0 and without
  the options of the lint task, and saw the codes SC2034, SC1091 and SC2337 on lines that this
  change does not touch. The session ran the same call on the commit that the round started from,
  and it gives the same codes, so the round added none. The check command, with shellcheck 0.11.0
  as CI pins it, passes. The build report names the same difference of the two versions above.

### Rules and commands of the round

Project rules: i2c.yaml repo.rules.commit, repo.rules.release, AGENTS.md ## Text rules

Check command: `task check:commit`, with shellcheck 0.11.0 first on `PATH`: exit 0 before the
commit of the fix.

## Fix round

This is one more round, for text only. The verify pass after the round above held one finding, and
it was about a sentence of a doc. The owner answered on 2026-12-12, for every change of this stage
of the release work, the question "Is a second fix round allowed without asking, when all that is
left is wrong text?" with "Yes, in all seven changes". So this round ran with no new question: one
fresh code writer changed text only, and verify runs once more after it. The owner sees the finding
and its fix here, in the result review.

### Findings

1. From the docs check of verify: `references/cascade-resolver.md`, the section "Tags must be on
   main". The last sentence of its first paragraph said that `newest` skips, with a warning, a tag
   "whose commit is not an ancestor of `main`". The change made that false for core: a core tag on
   its major branch is not on `main`, and `newest` does not skip it. The round above reworded the
   first sentence of the paragraph and left this one. Route: Fix. Outcome: fixed. The sentence now
   says that `newest` skips a tag "whose commit is on no accepted branch: `main`, or for core also
   its major branch". The writer also wrapped the lines of that paragraph again, with no other
   change of its words.

The writer read the whole of `references/cascade-resolver.md` and the comments of
`cascade-resolve.sh`, `lib/*.sh` and `receive-publish.sh` for another sentence that the change made
false, and found none.

### Commits of the round

- `c3ca94c` docs(cascade): say which tags newest skips, with core's major branch

### Checks of the round

- Test files: none differs from the commit that the writer started from (`6bb2d45`), and the tree
  holds no uncommitted test file.
- Test command: exit 0. The resolver suite printed `385 passed, 0 failed`, and the wiring suite
  printed `923 passed, 0 failed`.
- No task box changed.

### Questions to the owner

None in this round. It rests on the owner's answer above. That verify pass found no test-lock
offence, no finding about a past commit and no base failure, so this section holds no record line.

### Assumptions of the writer

- How is the sentence made true for every repo? With the words "on no accepted branch", which the
  comments of the scripts use, and the two branches named after them.

### Leads

The leads of that verify pass. None cites a written rule.

- `fetch_major_branch` in `lib/release.sh` is the fourth copy of the retry loop, and the test for
  the git message of a missing remote ref now stands in two places.
- The names `on_main`, `ONMAIN` and `ONMAIN_BRANCH` now stand for "on an accepted branch". The
  decisions of the change keep the first two names on purpose.
- The repo name `core` is written into `on_main`, beside the map from a pin to its repo in
  `tag_source`.
- The slices have a tests commit and a code commit each, and the third slice has a commit that only
  ticks its tasks. The repo's rule asks for one commit per slice. The reviewer judged it no breach,
  because the flow needs the split and the squash merge leaves one commit on `main`.
- In the header comment of `cascade-resolve.sh`, the first line of the paragraph on `newest` ends in
  the middle of a sentence.
- The comment above `check_tags_on_main` has one short line, and the texts that the scripts print
  still say "main", as the round above lists.
- The check command passes in the form with shellcheck 0.11.0 first on `PATH`. No answer of the
  owner on that form is recorded in this file. The reviewer did not run it with the machine's
  0.12.0.

### Rules and commands of the round

Project rules: i2c.yaml repo.rules.commit, repo.rules.release, AGENTS.md ## Text rules

Check command: `task check:commit`, with shellcheck 0.11.0 first on `PATH`: exit 0 before the
commit of the fix.

## Text fixes after the last verify pass

The verify pass after the text round above held three findings. Each is one false sentence, in a
comment or in a doc, that this change added. The owner answered on 2026-12-12, for every change of
this stage of the release work, the question "What happens when a verify pass after the extra round
still holds only text findings?" with "The session fixes the text and sends the result for your
review". The text of that option names text in docs or comments, with no new full verify pass.

Two of the three sentences are comments in test files. The session that runs the release work
decided that the owner's answer covers them too, because only comment lines change. It reads the
diff itself before the merge.

**No verify pass read the three commits below.** The proof of them is what this section lists.

### Findings and fixes

1. `.github/scripts/cascade/test/cases/newest.sh`, a comment above the retry cases, said that the
   fetch of the major branch "is retried like every git call of the resolver". Not every git call
   is retried: the test whether a tag is on a branch ends at once on a git failure. Fix: the comment
   now names the calls that are retried in the same way (the remote tag list, the clone and the tag
   fetch).
2. `references/cascade-resolver.md`, the paragraph on the major branch of core, said that a failed
   fetch of the major branch "is retried like the other git calls". False for the same reason. Fix:
   the sentence now names the remote tag list, the clone and the tag fetch.
3. `.github/scripts/cascade/test/shim/git`, the header comment of the stand-in for git, said that a
   marker file and its counter "are never read as the file of a branch". That holds only where the
   stand-in looks for the branch that lists a tag. Fix: the comment now says so, and it says that a
   fixture must not use a branch whose name ends in `.fail`, because the stand-in would read a
   marker as the file of that branch. The resolver never fetches such a branch, because the major
   is digits only.

### Commits

- `ba16035` test(cascade): correct two comments of the major branch tests. It is a tests commit
  with the trailer `Tests-For: verify`, because it changes two test files (findings 1 and 3). A
  fresh test writer made the edits.
- `b0c58db` docs(cascade): name the git calls that the resolver retries (finding 2). A fresh code
  writer made the edit.

### Proof

- The tests commit changes 15 lines in the two test files, and each of the 15 is a comment line (it
  starts with `#`). It changes no line of a test, of a fixture or of the code of the stand-in. No
  test was red before it, because a comment has no test.
- The test command passed before each of the two commits, with the same counts as before the
  fixes: the resolver suite printed `385 passed, 0 failed`, and the wiring suite printed
  `923 passed, 0 failed`.
- The check command passed before each of the two commits.
- Between the tests commit and the docs commit, no test file changed.

### Open point

Both verify passes named one open point, and it stays open. The check command runs in the form
`task check:commit` with shellcheck 0.11.0 first on `PATH`, as the CI of this repo pins it. The
machine has shellcheck 0.12.0, and this file holds no answer of the owner on that form.

### Rules and commands

Project rules: i2c.yaml repo.rules.commit, repo.rules.release, AGENTS.md ## Text rules

Check command: `task check:commit`, with shellcheck 0.11.0 first on `PATH`: exit 0 before each of
the two commits. The method runs no check command before a tests commit. Here it ran before that
commit too.
