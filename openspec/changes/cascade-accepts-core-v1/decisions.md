# Decisions

The ledger tool printed this file from questions.yaml. Do not edit it: the next print writes it again.

## Least confident

### Where do the tests of the catalog's pin mirror go?

> The pins script of the wiring library with the catalog as the repo, held against a byte copy of the catalog's own pin reader, both run on the same small git repos of the suite

**Doubt:** A fix round of the catalog's move that changes one byte of its pin reader, its classes or its cascade task after this change merged makes a recorded value and its copy wrong, and a second change here must follow before the catalog can pin.

### What proves the label that publish derives for a plan of the catalog on core 1?

> Not proven by a test: the suite runs publish only as the sandbox repo, and publish reads the same changelog map and the pin mirror, which both have their tests. The first live publish of the catalog on the new pin shows it

**Doubt:** The suite never runs publish as the catalog, so the label and the tag check of publish for a core 1 pin first meet real code at the catalog's first live publish on the new pin.

### In which order do this change and the catalog's move merge, and what is red in between?

> This change merges first. The catalog's move then pins its commit, and carries its new files and that pin in one squash commit. In between, only the daily drift check of this repo is red, for two files of the catalog. No publish is refused: every repo compares its main with the table of the commit that it pins

**Doubt:** The drift check is red on every day between the two merges, and a reader of that red run who does not know the order can take it for a fault and revert this change.

### How does the expected pair of a core release get its major?

> From the tag: the pair names core at the major of the tag's own version, so v1.2.1 gives opmodel.dev/core@v1=v1.2.1. A core tag that does not start with v, digits and a dot gives no pair and exit 1

**Doubt:** All four repos look the pair up by the key they pin today, but the tasks of library, the controller and the cli after their moves are not written, so a task that looks core up under another key would get no expected version.

### Which pins of core does the breaking check read core's releases for?

> A pin of opmodel.dev/core at any major, by the same pattern as the resolver's own map from a pin key to a repo

**Doubt:** The pattern also answers for a pin key of a core major that does not exist; the check then reads core's releases for it, which is harmless today but is one fixed list less in a file of fixed maps.

## Product design

| Decision | Decided | By |
| --- | --- | --- |
| Does the release cascade accept core at major 1, and when? | Yes, as a step of stage 3 of the road: the cascade accepts core at major 1 before the first repo moves, and the copy of each repo's cascade files follows that repo's move | owner |
| What does this change hold, and what stays out of it? | Two rules that hold for every receiver (the expected pair of a core release names the major of its tag; the breaking check reads core's releases for a pin of core at any major), the copy of the catalog's pin reader with the recorded sha256 of its files after its move, the tests, and a written list of what the partner change of a later move holds | agent |
| What changes for a repo that is still on core 2? | Nothing until it moves its pin of the org workflows. After that, a core 2 tag gives the same expected pair as today, byte for byte. A core 1 tag gives a pair that the repo does not look up, so its task passes no expected version, where today it passes one that the resolver ignores with a note. The pins that move are the same in both cases | agent |
| Which title type does the pull request take? | feat(cascade): the change is new behaviour that other repos call, and nothing in this repo releases | rule |

### Does the release cascade accept core at major 1, and when?

> Yes, as a step of stage 3 of the road: the cascade accepts core at major 1 before the first repo moves, and the copy of each repo's cascade files follows that repo's move

**Why:** The approved road of 2026-12-12, stage 3, step 3: 'The cascade wiring accepts core version 1.' And below the steps: 'After each move, the cascade mirror of that repo is refreshed in the org workflow repo.'

**Not chosen:**

- No: each repo moves its core pin by hand until version 2 of the tools: The bot names no core pin for a moved repo, so publish checks no core tag and adds no breaking label for it

---

### What does this change hold, and what stays out of it?

> Two rules that hold for every receiver (the expected pair of a core release names the major of its tag; the breaking check reads core's releases for a pin of core at any major), the copy of the catalog's pin reader with the recorded sha256 of its files after its move, the tests, and a written list of what the partner change of a later move holds

**Why:** The two rules are the same for every repo and are needed once. The copy and the sha256 of a repo can only follow the files that the repo's own move fixes, and the security text of this repo asks for the matching change here with each change of those files.

**Not chosen:**

- The same, and the copies and the sha256 of library, the controller and the cli now: The plans of those three moves do not exist, so the bytes of their files are not fixed, and the daily drift check would be red for three more repos until each has moved
- One copy of each pin reader that accepts core at both majors, so that no later move needs a change here: A copy that prints a core row where the repo's own reader prints none breaks the rule that both report the same rows, and the recorded sha256 must change with each repo's files anyway, so no later change is saved

---

### What changes for a repo that is still on core 2?

> Nothing until it moves its pin of the org workflows. After that, a core 2 tag gives the same expected pair as today, byte for byte. A core 1 tag gives a pair that the repo does not look up, so its task passes no expected version, where today it passes one that the resolver ignores with a note. The pins that move are the same in both cases

**Why:** Each repo runs the cascade code of the commit that it pins, and the pair of a core 2 tag is built as before. The expected version is a hint: the resolver ignores one of another major today.

---

### Which title type does the pull request take?

> feat(cascade): the change is new behaviour that other repos call, and nothing in this repo releases

**Why:** The guide of the repo: the type is descriptive, feat for behaviour other repos call, and cascade is a scope in use.

---

### Critical behaviours

| Behaviour | Criterion | Why | Marked by |
| --- | --- | --- | --- |
| A valid payload sets the cascade variables | security | The pair carries text of a payload from outside into the task of the repo and from there into the resolver. | agent |
| The mirrored pins report matches the receiver's | security | Publish names and checks only the pins that the copy reports, so a copy that misses core lets a moved core pin pass with no tag check and no breaking label. | agent |
| The wiring suite holds the catalog's mirrored files | security | The recorded sha256 decide when publish refuses to push for a repo whose cascade files changed, so a wrong value opens or blocks that check. | agent |

## Architecture design

| Decision | Decided | By |
| --- | --- | --- |
| Which parts does the change have? | Four parts in the wiring library and its suite: the expected pair, the breaking check of a core pin, the catalog's pin mirror, and the recorded files of the catalog with their copies in the suite. No workflow, no action file and no resolver file changes | agent |
| Where do the tests of the expected pair go? | The pair function and the payload check of the wiring library, called in a shell that sources it, as the map cases and the payload cases of the suite do | agent |
| Where do the tests of the breaking check of a core pin go? | The changelog map in a shell that sources the library, and the compute steps run as the catalog on the toy repo of the suite, with a pin reader that reports core | agent |
| Where do the tests of the catalog's pin mirror go? | The pins script of the wiring library with the catalog as the repo, held against a byte copy of the catalog's own pin reader, both run on the same small git repos of the suite | agent |
| Where do the tests of the recorded files of the catalog go? | The table of recorded files, read from the library, held against the sha256 of the byte copies of the three files in the suite | agent |
| What proves the label that publish derives for a plan of the catalog on core 1? | Not proven by a test: the suite runs publish only as the sandbox repo, and publish reads the same changelog map and the pin mirror, which both have their tests. The first live publish of the catalog on the new pin shows it | agent |
| What proves that GitHub runs the change as the suite does? | Not proven by a test: no sandbox proves a change of the cascade. The rollout of the pin rule proves it: the catalog is the canary, with the dry-run checks after its move has merged, its first live notify at its next release, and its first live publish at its next run that moves a pin | agent |
| In which order do this change and the catalog's move merge, and what is red in between? | This change merges first. The catalog's move then pins its commit, and carries its new files and that pin in one squash commit. In between, only the daily drift check of this repo is red, for two files of the catalog. No publish is refused: every repo compares its main with the table of the commit that it pins | agent |

### Which parts does the change have?

> Four parts in the wiring library and its suite: the expected pair, the breaking check of a core pin, the catalog's pin mirror, and the recorded files of the catalog with their copies in the suite. No workflow, no action file and no resolver file changes

**Why:** Every fixed place of core at major 2 that a move of the catalog meets is in the wiring library. The resolver reads core at any major already, and its live check of core 2 stays true while core 2 is released.

---

### Where do the tests of the expected pair go?

> The pair function and the payload check of the wiring library, called in a shell that sources it, as the map cases and the payload cases of the suite do

**Why:** The repo tests every map and the payload check at this one seam. Catches: the major of the tag in the pair, the last tag of a payload, the unchanged pair of a core 2 tag, a tag with no major. Misses: that a repo's own task looks the pair up by the key it pins, and the dispatch of GitHub.

---

### Where do the tests of the breaking check of a core pin go?

> The changelog map in a shell that sources the library, and the compute steps run as the catalog on the toy repo of the suite, with a pin reader that reports core

**Why:** The trial ran compute as the catalog on the toy repo: the label comes for a breaking release inside major 1, and not for one outside the range or of major 2. Misses: the label that publish derives again for a plan of the catalog, because the suite runs publish only as the sandbox.

**Not chosen:**

- The changelog map alone: It shows that the map answers, not that a plan gets the label, and not that a release of the other major stays outside the range

---

### Where do the tests of the catalog's pin mirror go?

> The pins script of the wiring library with the catalog as the repo, held against a byte copy of the catalog's own pin reader, both run on the same small git repos of the suite

**Why:** The catalog's reader needs only git and runs offline. With its copy in the suite, the rule that both report the same rows is a test and no longer a check by hand. Catches: the core row on core 1, no core row on a core 2 tree, a malformed version in both. Misses: that the copy in the suite is the file that the catalog merges.

**Not chosen:**

- The pins script alone, against rows written by hand, as the mirror cases do today: It proves the rows that the author of the case expects, not that the copy and the catalog's reader agree, which is the rule of the spec

---

### Where do the tests of the recorded files of the catalog go?

> The table of recorded files, read from the library, held against the sha256 of the byte copies of the three files in the suite

**Why:** A recorded value is true only as the sha256 of a file. With the three files in the suite, each value is proven against its file, and a later change of the table cannot pass with an old copy. Misses: that the copies are the files on the catalog's main, which the catalog's own build checks against the table of the commit it pins, and the daily drift check after both merges.

**Not chosen:**

- No test: the values are constants, checked by hand against the catalog's plan: A wrong value shows only as a red drift check or a refused publish after both merges

---

### What proves the label that publish derives for a plan of the catalog on core 1?

> Not proven by a test: the suite runs publish only as the sandbox repo, and publish reads the same changelog map and the pin mirror, which both have their tests. The first live publish of the catalog on the new pin shows it

**Why:** The two inputs of that label are tested at their own seams, and the code between them does not change.

**Not chosen:**

- A publish run as the catalog in the suite: Publish judges every path by the catalog's allow-list, so the toy repo would need the catalog's file layout and a task that writes a module file: a second toy for one label

---

### What proves that GitHub runs the change as the suite does?

> Not proven by a test: no sandbox proves a change of the cascade. The rollout of the pin rule proves it: the catalog is the canary, with the dry-run checks after its move has merged, its first live notify at its next release, and its first live publish at its next run that moves a pin

**Why:** The pin rule of this repo says that a change of the wiring library touches both actions and needs a canary, and that a change of behaviour comes with suite cases.

---

### In which order do this change and the catalog's move merge, and what is red in between?

> This change merges first. The catalog's move then pins its commit, and carries its new files and that pin in one squash commit. In between, only the daily drift check of this repo is red, for two files of the catalog. No publish is refused: every repo compares its main with the table of the commit that it pins

**Why:** The security text of this repo says that the matching change merges here first and that the repo's change carries its pin. Read in the code: publish checks the receiver's main against the table of its own commit, and the drift check reads the table of main.

**Not chosen:**

- The catalog's files merge first, and this change after them: From the catalog's merge on, publish refuses every push and recreate of the catalog, and its copy at the old commit names no core pin

## Program design

| Decision | Decided | By |
| --- | --- | --- |
| How does the expected pair of a core release get its major? | From the tag: the pair names core at the major of the tag's own version, so v1.2.1 gives opmodel.dev/core@v1=v1.2.1. A core tag that does not start with v, digits and a dot gives no pair and exit 1 | agent |
| Which pins of core does the breaking check read core's releases for? | A pin of opmodel.dev/core at any major, by the same pattern as the resolver's own map from a pin key to a repo | agent |
| Where do the byte copies of the catalog's files stand, and under which names? | In the wiring suite, .github/scripts/cascade/wiring/test/receivers/catalog_opm/, as pins.sh.copy, classes.copy and cascade.sh.copy | agent |
| When are the bytes of the copies fixed, and from where does the build take them? | In this plan: the evidence folder of the change holds the three files as the catalog's plan fixes them after its move, and the build copies them from there | agent |
| How does a compute case of the suite run as the catalog? | The toy repo gets a pin reader that reports its one version under a core key from the environment, the compute steps run with the catalog as the repo, and the release lists of the four upstreams of the catalog are answered by the gh shim | agent |
| In which files do the new cases stand? | Beside the cases that they extend: the map and payload cases in cases/lib.sh, the breaking check in cases/compute.sh, the mirror and the recorded files in cases/bound.sh | agent |
| Where does the rule land that a later partner change needs? | references/cascade-security.md, in the part that keeps the mirrors in step: what the partner change of a repo's move across a core major holds, the order of the two merges, and what is red in between | rule |
| Does the weekly live check of the resolver move to core 1? | No: it asks the real registry for core at major 2, which is still released, and it stays as it is | agent |

### How does the expected pair of a core release get its major?

> From the tag: the pair names core at the major of the tag's own version, so v1.2.1 gives opmodel.dev/core@v1=v1.2.1. A core tag that does not start with v, digits and a dot gives no pair and exit 1

**Why:** The module major of a core version is the major of its tag, and a repo looks the pair up by the key that it pins. The payload check accepts only tags of the release shape before it builds the pair.

**Not chosen:**

- Two pairs for every core tag, one for each major: Every repo gets an expected version of the wrong major for its key, and the resolver writes its note at every core release
- The pair stays at major 2, and a repo on core 1 gets no expected version: A run that starts before the registry serves the new core version waits for nothing and finds nothing, so the pin moves a day later with the daily sweep

---

### Which pins of core does the breaking check read core's releases for?

> A pin of opmodel.dev/core at any major, by the same pattern as the resolver's own map from a pin key to a repo

**Why:** The check compares versions of one pin key, so a release of another major is outside every range by its version. The resolver's map uses the same pattern for the same question.

**Not chosen:**

- A fixed list: core at major 1 and core at major 2: A third core major needs this change again, while the resolver already reads core at any major

---

### Where do the byte copies of the catalog's files stand, and under which names?

> In the wiring suite, .github/scripts/cascade/wiring/test/receivers/catalog_opm/, as pins.sh.copy, classes.copy and cascade.sh.copy

**Why:** A copy is data of the suite: its bytes are fixed by the recorded sha256, so no lint may ask for an edit.

**Not chosen:**

- Under their own names, pins.sh and cascade.sh: The lint of this repo checks every file named *.sh under its scripts, the catalog's reader gets a warning from the shellcheck of this machine, and the bytes of a copy must not change

---

### When are the bytes of the copies fixed, and from where does the build take them?

> In this plan: the evidence folder of the change holds the three files as the catalog's plan fixes them after its move, and the build copies them from there

**Why:** The catalog's plan gives the exact edit of its pin reader and its cascade task, and the two sha256 of the result. Applied to the files of the catalog's main, the edit gives those two values, and classes does not change.

**Not chosen:**

- The build reads them from the catalog's worktree or branch: A build of this repo would read a path outside the repo, and a branch that can move

---

### How does a compute case of the suite run as the catalog?

> The toy repo gets a pin reader that reports its one version under a core key from the environment, the compute steps run with the catalog as the repo, and the release lists of the four upstreams of the catalog are answered by the gh shim

**Why:** The trial ran it this way: compute judges no path, so the toy needs no file of the catalog. The helper of the suite already takes the repo from the environment.

---

### In which files do the new cases stand?

> Beside the cases that they extend: the map and payload cases in cases/lib.sh, the breaking check in cases/compute.sh, the mirror and the recorded files in cases/bound.sh

**Why:** Each case file of the suite holds one script or one topic, and the runner takes a fixed list of them.

---

### Where does the rule land that a later partner change needs?

> references/cascade-security.md, in the part that keeps the mirrors in step: what the partner change of a repo's move across a core major holds, the order of the two merges, and what is red in between

**Why:** The config of the flow names a file under references/ as the decision home of this repo, and that file already holds the rule for a receiver that changes its cascade files.

---

### Does the weekly live check of the resolver move to core 1?

> No: it asks the real registry for core at major 2, which is still released, and it stays as it is

**Why:** The check stays true, and this change touches no workflow.

**Not chosen:**

- Yes: it asks for core at major 1 too: It is a check of the resolver against real services, not of the wiring, and the catalog's own cascade runs ask for core 1 every day after its move

## Slices and tests

| Decision | Decided | By |
| --- | --- | --- |
| How is the change cut into slices? | Two slices. The first: a core release names its own major in the expected pair, and the breaking check reads core's releases for a pin of core at any major. The second: the catalog's pin copy reads core at major 1, the table records its files after its move, and the suite holds their copies | agent |

### How is the change cut into slices?

> Two slices. The first: a core release names its own major in the expected pair, and the breaking check reads core's releases for a pin of core at any major. The second: the catalog's pin copy reads core at major 1, the table records its files after its move, and the suite holds their copies

**Why:** The first slice crosses the map, the payload check and a compute plan. The second adds the mirror of one repo. Each leaves the suite green.

**Not chosen:**

- One slice: The two rules hold for every repo and leave the suite green alone; the mirror of the catalog opens the red time of the drift check, so it is the part to hold back or to revert alone
