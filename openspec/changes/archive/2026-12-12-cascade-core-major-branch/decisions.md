# Decisions

The ledger tool printed this file from questions.yaml. Do not edit it: the next print writes it again.

## Least confident

### In which order are the branches tried, and what does a missing major branch mean?

> Main first for every repo; for core only, a tag that is not on main is then tried against the branch named v and the major of the tag; a branch that core does not hold means not accepted

**Doubt:** The rule trusts every branch of core named v and a number, so a branch of that form that nobody protects would let a forged tag pass, where a fixed list of core and v1 would not.

### What does the trust in a tag on a major branch of core rest on?

> A precondition that the design states: each branch of core named v and a number is protected like main and admitted to the release Environment. It is a GitHub setting of the owner, and no work of this change

**Doubt:** Nothing in the cascade checks the precondition, so a lapse of the protection of the v1 branch of core is not seen by any test or job of this repo.

### What do the warning of newest and the refusal of publish say for a core tag that is on neither branch?

> The same words as today, for every repo

**Doubt:** A reader of the warning for a core v1 tag on neither branch sees only the word main and may think that the major branch was not tried.

### How does the resolver learn that a tag is on the major branch?

> It fetches the one branch by its name into the same clone, then tests whether the commit of the tag is an ancestor of that branch

**Doubt:** A missing branch is told from a failed fetch by the words of git's error text, which a later git release could change, though the tag fetch already relies on the same words.

### Where is the tag check of publish proven for a core pin?

> No new test at publish. The rule is proven through the row The resolver command line, and the existing publish cases of the wiring suite, unchanged, prove that publish passes on exit 0 and refuses on exit 3. Catches: a publish that stops obeying the resolver. Misses: a publish run with a real core pin

**Doubt:** The proof that publish accepts a core pin on its major branch rests on reading the code of publish, and no test runs publish with a core pin.

## Product design

| Decision | Decided | By |
| --- | --- | --- |
| Which release tags of core does the cascade accept besides the tags on main? | A tag on the branch named after the major of the tag (v1.2.0 on v1), for the repo core only | owner |
| In which order are the branches tried, and what does a missing major branch mean? | Main first for every repo; for core only, a tag that is not on main is then tried against the branch named v and the major of the tag; a branch that core does not hold means not accepted | agent |
| What does the trust in a tag on a major branch of core rest on? | A precondition that the design states: each branch of core named v and a number is protected like main and admitted to the release Environment. It is a GitHub setting of the owner, and no work of this change | agent |
| What do the warning of newest and the refusal of publish say for a core tag that is on neither branch? | The same words as today, for every repo | agent |
| What does the change leave out? | The hand-written core major in the wiring scripts and in the live check, and release branches of any repo | agent |

### Which release tags of core does the cascade accept besides the tags on main?

> A tag on the branch named after the major of the tag (v1.2.0 on v1), for the repo core only

**Why:** The cascade accepts a core tag on the branch named after its major, core only (the owner's decision of 2026-12-11 in the plan of the V1 release).

**Not chosen:**

- No other tag: every repo keeps the main-only rule: No release of the v1 line of core ever becomes a cascade pull request
- A tag on a release branch or a major branch, for every repo: Every repo gains trusted branches that nobody protects today

---

### In which order are the branches tried, and what does a missing major branch mean?

> Main first for every repo; for core only, a tag that is not on main is then tried against the branch named v and the major of the tag; a branch that core does not hold means not accepted

**Why:** Main first keeps every answer of today as it is and costs no extra fetch for a tag on main. The rule by name follows the owner's words and needs no new change when core opens another major line.

**Not chosen:**

- A fixed list in the code that names core and v1 only: A later major line of core needs a new change of the cascade, and the owner's rule names the branch by the major, not v1 alone
- The major branch first, then main: Every core check pays a branch fetch, also for the v2 tags that are on main

---

### What does the trust in a tag on a major branch of core rest on?

> A precondition that the design states: each branch of core named v and a number is protected like main and admitted to the release Environment. It is a GitHub setting of the owner, and no work of this change

**Why:** The spec of the resolver forbids api.github.com and a token, and the same precondition already carries the trust in main.

**Not chosen:**

- The resolver reads the protection of the branch from the GitHub API before it accepts the tag: It breaks the requirement that the tag check uses git only, and it needs a token in a step that holds none

---

### What do the warning of newest and the refusal of publish say for a core tag that is on neither branch?

> The same words as today, for every repo

**Why:** The three callers keep their behaviour, so the change stays inside one function. The words stay true: such a tag is not on main.

**Not chosen:**

- For core, words that also name the major branch that was tried: The callers must learn which branches were tried, which widens a security change to three more places and two more test files

---

### What does the change leave out?

> The hand-written core major in the wiring scripts and in the live check, and release branches of any repo

**Why:** The pin of the receivers moves to core v1 in a later change of the V1 road, and that change owns the wiring maps. Release branches have their own automation still to come.

**Not chosen:**

- Nothing: the wiring scripts and the live check learn the v1 pin of core in this change too: It mixes the trust rule with the wiring maps, whose callers pin this repo by commit and need a rollout

---

### Critical behaviours

| Behaviour | Criterion | Why | Marked by |
| --- | --- | --- | --- |
| A core tag is also accepted on the branch named after its major | security | The rule decides which release tags the cascade trusts, so a fault in it lets a forged tag become a cascade pull request. | agent |
| Only core has a second accepted branch | security | A second trusted branch in any other repo would let a tag on a branch that nobody protects become a cascade pull request. | agent |

## Architecture design

| Decision | Decided | By |
| --- | --- | --- |
| Where does the rule live? | In that one function: it tries main, then for core the major branch, and its callers stay as they are | agent |
| How does the resolver learn that a tag is on the major branch? | It fetches the one branch by its name into the same clone, then tests whether the commit of the tag is an ancestor of that branch | agent |
| Where do the tests of the tag rule go? | The resolver command line: the subcommands tag-on-main and newest of cascade-resolve.sh in the offline resolver suite. The git stand-in plays github.com and gains a fixture for a second branch. Catches: the exit code and the output for a core tag on its major branch, on neither branch, with no major branch and for another repo, the warning of newest, and which fetches ran. Misses: what real git and github.com answer to the fetch of a branch, which the runnable check showed once | agent |
| Where is the tag check of publish proven for a core pin? | No new test at publish. The rule is proven through the row The resolver command line, and the existing publish cases of the wiring suite, unchanged, prove that publish passes on exit 0 and refuses on exit 3. Catches: a publish that stops obeying the resolver. Misses: a publish run with a real core pin | agent |

### Where does the rule live?

> In that one function: it tries main, then for core the major branch, and its callers stay as they are

**Why:** One place decides which tags the cascade trusts, so newest, tag-on-main and publish cannot disagree.

**Not chosen:**

- In each caller: newest and tag-on-main each ask a second time for core: Two copies of a trust rule can drift apart, and publish would trust what newest refuses

---

### How does the resolver learn that a tag is on the major branch?

> It fetches the one branch by its name into the same clone, then tests whether the commit of the tag is an ancestor of that branch

**Why:** The check shows that the fetch works in the main-only clone, brings commits only, and fails with the words couldn't find remote ref for a branch that core does not hold.

**Not chosen:**

- A second clone of core on the major branch: A second clone doubles the transfer for every run that meets a v1 tag
- One clone of core with all its branches: Core holds about sixty branches, and a branch of any name would then sit in the clone that decides trust

---

### Where do the tests of the tag rule go?

> The resolver command line: the subcommands tag-on-main and newest of cascade-resolve.sh in the offline resolver suite. The git stand-in plays github.com and gains a fixture for a second branch. Catches: the exit code and the output for a core tag on its major branch, on neither branch, with no major branch and for another repo, the warning of newest, and which fetches ran. Misses: what real git and github.com answer to the fetch of a branch, which the runnable check showed once

**Why:** It is the only seam that the repo tests the resolver at, and it is the interface that publish and the tasks of the receivers call.

---

### Where is the tag check of publish proven for a core pin?

> No new test at publish. The rule is proven through the row The resolver command line, and the existing publish cases of the wiring suite, unchanged, prove that publish passes on exit 0 and refuses on exit 3. Catches: a publish that stops obeying the resolver. Misses: a publish run with a real core pin

**Why:** publish holds no rule of its own to test: it cannot tell core from another repo.

**Not chosen:**

- A new publish case with a core pin in the toy receiver: The toy receiver gets its pins from the pin mirror of a sandbox repo, so a core pin there needs a change of the wiring maps, which this change leaves out

## Program design

| Decision | Decided | By |
| --- | --- | --- |
| Do the subcommand tag-on-main and its exit codes keep their names and meanings? | Yes: the same name, arguments and exit codes; exit 0 now means that the tag is accepted | agent |
| What does a failed fetch of the major branch do? | A branch that core does not hold means not accepted. Any other failure is retried like every git call of the resolver, four attempts in all with sleeps of 2, 4 and 8 seconds, and then ends the run with exit 1 | rule |
| How often does one run fetch the major branch? | At most once per run and branch: the answer, a missing branch included, is kept for the rest of the run | agent |
| Do the function and its result keep their names inside the resolver? | Yes: on_main and ONMAIN stay, and the comment of the function says that for core the answer also covers the major branch | agent |
| Which form does the fixture of a second branch take in the git stand-in? | One file for each branch, named after the repo and the branch: when it is present the remote holds the branch, and its lines are the tags whose commit is on that branch and not on main. A marker beside it fails the fetch of that branch, counted like the other markers | agent |

### Do the subcommand tag-on-main and its exit codes keep their names and meanings?

> Yes: the same name, arguments and exit codes; exit 0 now means that the tag is accepted

**Why:** The callers pin this repo by commit and call the subcommand by name, so a new name is a rollout to every receiver for no change in what they do.

**Not chosen:**

- A new name such as tag-accepted, with the old name kept as an alias: Two names for one check, and a rollout to the receivers

---

### What does a failed fetch of the major branch do?

> A branch that core does not hold means not accepted. Any other failure is retried like every git call of the resolver, four attempts in all with sleeps of 2, 4 and 8 seconds, and then ends the run with exit 1

**Why:** The requirement The tag check uses git only says that a git failure after four attempts is exit 1 and never a guess.

---

### How often does one run fetch the major branch?

> At most once per run and branch: the answer, a missing branch included, is kept for the rest of the run

**Why:** The clone is kept for the run in the same way, and a branch does not need a second fetch within one run.

**Not chosen:**

- Once for each tag that is not on main: Up to ten fetches of one branch in one newest run

---

### Do the function and its result keep their names inside the resolver?

> Yes: on_main and ONMAIN stay, and the comment of the function says that for core the answer also covers the major branch

**Why:** The callers stay untouched, which keeps a security change in one place.

**Not chosen:**

- New names that say accepted, in the function and in its two callers: A rename edits both callers for no change in behaviour

---

### Which form does the fixture of a second branch take in the git stand-in?

> One file for each branch, named after the repo and the branch: when it is present the remote holds the branch, and its lines are the tags whose commit is on that branch and not on main. A marker beside it fails the fetch of that branch, counted like the other markers

**Why:** It follows the form of the files that the stand-in already reads, where a line is a tag.

**Not chosen:**

- Two files for each repo: a list of branches, and a list of pairs of a tag and a branch: Two files must agree with each other in every case that uses a branch

## Slices and tests

| Decision | Decided | By |
| --- | --- | --- |
| How is the change cut into slices? | Three slices. The first is the tracer bullet: tag-on-main accepts a core tag on its major branch. The second adds the retries of the branch fetch and the exit 1 after four failures. The third adds tests only: the limits of the rule (neither branch, no major branch, a missing tag, another repo, main first) and newest | agent |

### How is the change cut into slices?

> Three slices. The first is the tracer bullet: tag-on-main accepts a core tag on its major branch. The second adds the retries of the branch fetch and the exit 1 after four failures. The third adds tests only: the limits of the rule (neither branch, no major branch, a missing tag, another repo, main first) and newest

**Why:** The first slice crosses every layer with one scenario. The limits and newest hold as soon as the first slice is built, so their tests go in a slice of tests only, where each one is shown to fail when the new rule is broken.

**Not chosen:**

- One slice with every scenario: The tests of the limits would be written before the rule exists, so the check that each of them can fail could only break the old code, not the new rule
- A slice for each scenario: Ten slices for one function, each with its own commits
