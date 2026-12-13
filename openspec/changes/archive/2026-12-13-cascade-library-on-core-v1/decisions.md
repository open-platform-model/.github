# Decisions

The ledger tool printed this file from questions.yaml. Do not edit it: the next print writes it again.

## Least confident

### What proves the text and the tag check of publish for a plan of library on core 1?

> Not proven by a test: the suite runs publish only as the sandbox repo. The one input of publish that this change alters, the pin report, is proven through library's pin mirror

**Doubt:** The text and the tag check of publish for library's core pin at major 1 first meet real code at library's first live publish on the new pin.

### Library's move pins this change while the canary of the last change, catalog_opm, has had no live publish on its pin. What does the plan do about it?

> The plan names the conflict under the owner steps and leaves the order to the owner. No task of this change moves a pin

**Doubt:** If the owner wants the pin rule changed for a repo that moves across a core major, this change gains a reference edit and a spec delta that it does not hold now.

### What does the copy of library's pin reader print after the change?

> The core row under the key opmodel.dev/core@v1, with the version that the Go constant names, whatever major that version has. The refusal of a version that is not v-prefixed names the same key. The code that reads the constant stays as it is

**Doubt:** For a commit of library before its move, both readers print a core 2 version under the key of major 1, so if publish on the new pin ever reads such a commit, the pull request text names the wrong core line.

### When are the bytes of the copies fixed, and from where does the build take them?

> In this plan: the evidence folder of the change holds the four files, two as they are on library's main and two as library's approved plan fixes them, and the build copies them byte for byte

**Doubt:** A fix round of library's build that changes one byte of its lib.sh or its cascade.sh after this change merged makes a recorded value and its copy wrong, and a second change here must merge before library can pin.

## Product design

| Decision | Decided | By |
| --- | --- | --- |
| Does the org workflow repo follow library's move to core 1, and which of the two changes merges first? | Yes: the copy of library's pin reader and its recorded files follow the move, and this change merges before library's move, which then pins its commit | owner |
| What does this change hold, and what stays out of it? | Library only: the two texts of the copy of its pin reader that name core, its two changed rows of the table of recorded files, byte copies of its four recorded files with their cases in the wiring suite, and the reference text | agent |
| What changes for a repo that has not moved its pin of the org workflows? | Nothing: each repo runs the wiring code of the commit that it pins. Library gets the new copy and the new rows when its own move pins this change | agent |
| Which title type does the pull request take? | feat(cascade): the change is behaviour that another repo calls, and nothing in this repo releases | rule |

### Does the org workflow repo follow library's move to core 1, and which of the two changes merges first?

> Yes: the copy of library's pin reader and its recorded files follow the move, and this change merges before library's move, which then pins its commit

**Why:** The approved road says: After each move, the cascade mirror of that repo is refreshed in the org workflow repo. The owner approved the plan of library's move on 2026-12-13, whose last slice pins the commit of this change.

**Not chosen:**

- Library's move merges alone, and the copy and the recorded files are refreshed after it: Every push and recreate of library's cascade is refused until the refresh, and the pull request text names no true core pin

---

### What does this change hold, and what stays out of it?

> Library only: the two texts of the copy of its pin reader that name core, its two changed rows of the table of recorded files, byte copies of its four recorded files with their cases in the wiring suite, and the reference text

**Why:** The security reference says what the partner change of a move holds, and nothing more. The expected pair of a core release and the breaking check hold for every major already.

**Not chosen:**

- Library, opm-controller and cli in one change: The plans of the moves of opm-controller and cli do not exist, so the bytes of their files are not fixed, and a recorded value with no fixed file can not be proven
- Library, with a copy of each pin reader that accepts core at both majors: A copy that reports a row that the repo's own reader does not report breaks the rule that both report the same rows, and the recorded values must follow each repo's files anyway

---

### What changes for a repo that has not moved its pin of the org workflows?

> Nothing: each repo runs the wiring code of the commit that it pins. Library gets the new copy and the new rows when its own move pins this change

**Why:** The publish step and the pin report run at the pinned commit; only the daily drift check of this repo reads its own main. Read in receive-publish.sh and mirror-drift.sh.

---

### Which title type does the pull request take?

> feat(cascade): the change is behaviour that another repo calls, and nothing in this repo releases

**Why:** The repo guide gives the types and the scopes.

---

### Critical behaviours

| Behaviour | Criterion | Why | Marked by |
| --- | --- | --- | --- |
| The wiring suite holds library's mirrored files | security | The recorded sha256 decide when publish refuses to push for a repo whose cascade files changed, so a wrong value opens or blocks the push path of library. | agent |
| The mirror of library names its core pin at major 1 | security | Publish names and checks only the pins that the copy reports, so a copy that names library's core pin under another key than library's own reader lets a moved core pin pass with no tag check under its true name. | agent |

## Architecture design

| Decision | Decided | By |
| --- | --- | --- |
| Which parts does the change have? | Two parts in the wiring library and its suite: library's pin mirror, and the recorded files of library. Two more parts are not proven by a test: publish for a plan of library, and what GitHub runs | agent |
| Where do the tests of library's pin mirror go? | The pins script of the wiring library with library as the repo, held against a byte copy of library's own pin reader and of the lib.sh that it sources, both run on the same small git repos | rule |
| Where do the tests of the recorded files of library go? | The table of recorded files, read from the wiring library, held against the sha256 of the byte copies of library's four files in the suite | rule |
| What proves the text and the tag check of publish for a plan of library on core 1? | Not proven by a test: the suite runs publish only as the sandbox repo. The one input of publish that this change alters, the pin report, is proven through library's pin mirror | agent |
| What proves that GitHub runs the change as the suite does? | Not proven by a test: the rollout of the pin rule proves it, with library as the canary: the dry-run checks, then its first live notify and its first live publish on the new pin | agent |
| What is red between the merge of this change and the merge of library's move? | Only the daily drift check of this repo, for two files of library: its lib.sh and its cascade.sh. No push and no recreate of any repo is refused, because each repo compares its main with the table of the commit that it pins | rule |
| Library's move pins this change while the canary of the last change, catalog_opm, has had no live publish on its pin. What does the plan do about it? | The plan names the conflict under the owner steps and leaves the order to the owner. No task of this change moves a pin | agent |

### Which parts does the change have?

> Two parts in the wiring library and its suite: library's pin mirror, and the recorded files of library. Two more parts are not proven by a test: publish for a plan of library, and what GitHub runs

**Why:** The partner change of the catalog's move has the same parts, and the cases of the suite are laid out by them.

**Not chosen:**

- One part: the mirror of library, with the copy of the reader and the table together: The copy of the reader and the table fail in different ways and have different tests: a wrong row of the reader names a wrong pin, and a wrong value of the table refuses or lets through a push

---

### Where do the tests of library's pin mirror go?

> The pins script of the wiring library with library as the repo, held against a byte copy of library's own pin reader and of the lib.sh that it sources, both run on the same small git repos

**Why:** The security reference names the mirror case of the receiver with a byte copy of its recorded files, as for catalog_opm. It catches the core row under the key of major 1, a tree with no loader file, a version that is not v-prefixed, and any row on which the copy and library's reader differ. It misses that the copies in the suite are the files on library's main.

---

### Where do the tests of the recorded files of library go?

> The table of recorded files, read from the wiring library, held against the sha256 of the byte copies of library's four files in the suite

**Why:** The security reference says that the suite proves each recorded sha256 against its copy, so a wrong value fails a test and not a publish. It catches a recorded value that is not the sha256 of its copy and a copy that the lint would read. It misses that the copies are the files on library's main: library's build holds its files against the values of its plan, and the daily drift check shows it after both merges.

---

### What proves the text and the tag check of publish for a plan of library on core 1?

> Not proven by a test: the suite runs publish only as the sandbox repo. The one input of publish that this change alters, the pin report, is proven through library's pin mirror

**Why:** Publish judges every path by the receiver's allow-list, so a run as library needs a toy repo with library's layout. The change alters no code of publish.

**Not chosen:**

- A second toy repo with library's layout, so that publish runs as library: A new fixture repo with library's loader file, module files and allow-list, for a change of two texts; the partner change of the catalog's move left the same gap for the same reason

---

### What proves that GitHub runs the change as the suite does?

> Not proven by a test: the rollout of the pin rule proves it, with library as the canary: the dry-run checks, then its first live notify and its first live publish on the new pin

**Why:** The pin rule of this repo is the procedure, and the security reference names the receiver that moves as the canary of its partner change.

**Not chosen:**

- A run in the sandbox repos: The pin rule says that no sandbox proves a change of the cascade, and the sandbox receiver is archived

---

### What is red between the merge of this change and the merge of library's move?

> Only the daily drift check of this repo, for two files of library: its lib.sh and its cascade.sh. No push and no recreate of any repo is refused, because each repo compares its main with the table of the commit that it pins

**Why:** The security reference says so for every partner change, and the code agrees: the drift script reads the table of this repo's main, publish reads the table of the pinned commit, and library, cli, opm-controller and core pin an older commit.

---

### Library's move pins this change while the canary of the last change, catalog_opm, has had no live publish on its pin. What does the plan do about it?

> The plan names the conflict under the owner steps and leaves the order to the owner. No task of this change moves a pin

**Why:** The merge of this change moves no pin, so it breaks no rule. The pin move is a step of library's move, which the session of the road runs on the owner's word.

**Not chosen:**

- The plan changes the pin rule, so that a repo that moves across a core major may pin while another canary is open: It makes a written safety rule weaker, which is the owner's decision and stands outside the list of this change
- The plan adds a task that waits for the catalog's first live publish: A task of this repo can not wait for an event of another repo, and no pin of the catalog moves before the next cli release

## Program design

| Decision | Decided | By |
| --- | --- | --- |
| What does the copy of library's pin reader print after the change? | The core row under the key opmodel.dev/core@v1, with the version that the Go constant names, whatever major that version has. The refusal of a version that is not v-prefixed names the same key. The code that reads the constant stays as it is | agent |
| Where do the byte copies of library's files stand, and under which names? | In the wiring suite, under .github/scripts/cascade/wiring/test/receivers/library/, as pins.sh.copy, lib.sh.copy, classes.copy and cascade.sh.copy | rule |
| How does the copy of library's reader find the lib.sh that it sources? | The case copies pins.sh.copy and lib.sh.copy into its fixture folder under their real names, side by side, and runs the reader from there | agent |
| When are the bytes of the copies fixed, and from where does the build take them? | In this plan: the evidence folder of the change holds the four files, two as they are on library's main and two as library's approved plan fixes them, and the build copies them byte for byte | agent |
| How do the cases hold library's recorded values against its copies? | Through the helper of the catalog's cases, which takes the receiver as an argument from now on. The moves of opm-controller and cli then add copies and cases, and no new helper | agent |
| In which files do the new cases stand? | Beside the cases that they extend: the mirror and the recorded files in cases/bound.sh, where the one existing case of library gets a tree on core 1, and the check of the folder in cases/static.sh | agent |
| Where does the text land that says where library's files come from? | In the two comments of wiring/lib.sh that name the commits the mirrors were read from, and in references/cascade-security.md, in the part that keeps the mirrors in step: the suite holds byte copies for catalog_opm and library and runs each reader beside its mirror | agent |

### What does the copy of library's pin reader print after the change?

> The core row under the key opmodel.dev/core@v1, with the version that the Go constant names, whatever major that version has. The refusal of a version that is not v-prefixed names the same key. The code that reads the constant stays as it is

**Why:** The copy prints what library's reader prints, its odd cases included. The trial ran both on the same commits.

**Not chosen:**

- The key takes its major from the text of the constant: Library's own reader takes the key from its own lib.sh, so for a commit before the move the two would print different rows, which breaks the rule that both report the same rows
- The copy refuses a constant of another major: Library's own reader prints a row for such a constant, so the copy would refuse a commit that the repo's own reader accepts

---

### Where do the byte copies of library's files stand, and under which names?

> In the wiring suite, under .github/scripts/cascade/wiring/test/receivers/library/, as pins.sh.copy, lib.sh.copy, classes.copy and cascade.sh.copy

**Why:** The spec of the suite says that no lint reads a copy as a script of this repo, and a static case fails for a file named *.sh under the receivers folder. The catalog's copies have the same form.

---

### How does the copy of library's reader find the lib.sh that it sources?

> The case copies pins.sh.copy and lib.sh.copy into its fixture folder under their real names, side by side, and runs the reader from there

**Why:** Library's reader sources the lib.sh of its own folder. The trial ran the two copies this way.

**Not chosen:**

- A file named lib.sh stands beside the copies: A static case of the suite fails for any file named *.sh under the receivers folder, and the lint would read it
- The case rewrites the source line of the reader: The reader that runs is then no byte copy of library's file

---

### When are the bytes of the copies fixed, and from where does the build take them?

> In this plan: the evidence folder of the change holds the four files, two as they are on library's main and two as library's approved plan fixes them, and the build copies them byte for byte

**Why:** The sha256 of the two planned files equal the values of library's plan, and the two planned files are the result of library's planned patch on its main. Measured in the trial.

**Not chosen:**

- The build reads the files from library's branch when it runs: The branch can change between the plan and the build, so the owner would review other bytes than the build records

---

### How do the cases hold library's recorded values against its copies?

> Through the helper of the catalog's cases, which takes the receiver as an argument from now on. The moves of opm-controller and cli then add copies and cases, and no new helper

**Why:** It is the one thing that can be written once for every receiver without the bytes of its files. The trial ran a helper of this form.

**Not chosen:**

- Through a second helper for library: Two helpers with one body, and two more with the next two moves
- Through copies and cases for opm-controller and cli too, from their files of today: Their files change with their own moves, so the copies would be replaced soon, and the bytes of their moves are not fixed

---

### In which files do the new cases stand?

> Beside the cases that they extend: the mirror and the recorded files in cases/bound.sh, where the one existing case of library gets a tree on core 1, and the check of the folder in cases/static.sh

**Why:** The suite sources its case files in a fixed order, and the mirror cases of every receiver stand in one part of cases/bound.sh.

---

### Where does the text land that says where library's files come from?

> In the two comments of wiring/lib.sh that name the commits the mirrors were read from, and in references/cascade-security.md, in the part that keeps the mirrors in step: the suite holds byte copies for catalog_opm and library and runs each reader beside its mirror

**Why:** The comment above the allow-lists names a commit of library that no longer matches its cascade.sh, and the reference text names only catalog_opm as a receiver with copies.

## Slices and tests

| Decision | Decided | By |
| --- | --- | --- |
| How is the change cut into slices? | One slice: library's mirror follows its move to core 1. The copy of the reader, the two rows, the four copies and their cases are true only together | agent |

### How is the change cut into slices?

> One slice: library's mirror follows its move to core 1. The copy of the reader, the two rows, the four copies and their cases are true only together

**Why:** A change of one slice is not cut. Its tests go through both rows of the seam map.

**Not chosen:**

- Two slices: the copy of the reader first, then the recorded files: After the first slice the copy would name core at major 1 while the table still records library's old lib.sh, a state that no repo may pin
