# Decisions

The ledger tool printed this file from questions.yaml. Do not edit it: the next print writes it again.

## Least confident

### What proves the text and the tag check of publish for a plan of the controller on core 1?

> Not proven by a test: the suite runs publish only as the sandbox repo. The one input of publish that this change alters, the pin report, is proven through the controller's pin mirror

**Doubt:** The text and the tag check of publish for the controller's core pin at major 1 first meet real code at the controller's first live publish on the new pin.

### The controller's move pins this change while the trial repos of the last two changes, catalog_opm and library, have had no live publish on their pins. What does the plan do about it?

> The plan names the conflict under the owner steps and leaves the order to the owner. No task of this change moves a pin

**Doubt:** If the owner wants a live publish of catalog_opm or of library before a third repo pins, the controller's move waits for a release that moves one of their pins, and no such release stands before it on the road.

### What does the copy of the controller's pin reader print after the change?

> What the controller's own reader prints after its move: the core row under the key opmodel.dev/core@v1, with the version of that block in the module file of the hello fixture; no core row with no such module file; and a refusal, after the rows before the core row, when the module file holds no core at major 1 or a version that is not v-prefixed

**Doubt:** Both readers refuse a commit of the controller from before its move, so if publish on the new pin ever read such a commit as the merge base, it would refuse the plan and not name a pin.

### When are the bytes of the copies fixed, and from where does the build take them?

> In this plan: the evidence folder of the change holds the four files, two as they are on the controller's main and two as the plan of the controller's move fixes them, and the build copies them byte for byte

**Doubt:** A review of the controller's plan or a fix round of its build that changes one byte of its pins.sh or its cascade.sh makes a recorded value and its copy wrong; after this change merged, a second change here must merge before the controller can pin.

## Product design

| Decision | Decided | By |
| --- | --- | --- |
| Does the org workflow repo follow the controller's move to core 1, and which of the two changes merges first? | Yes: the copy of the controller's pin reader and its recorded files follow the move, and this change merges before the controller's move, which then pins its commit | owner |
| What does this change hold, and what stays out of it? | The controller only: the two texts of the copy of its pin reader that name core, its two changed rows of the table of recorded files, byte copies of its four recorded files with their cases in the wiring suite, and the reference text | agent |
| What changes for a repo that has not moved its pin of the org workflows? | Nothing: each repo runs the wiring code of the commit that it pins. The controller gets the new copy and the new rows when its own move pins this change | agent |
| Which title type does the pull request take? | feat(cascade): the change is behaviour that another repo calls, and nothing in this repo releases | rule |

### Does the org workflow repo follow the controller's move to core 1, and which of the two changes merges first?

> Yes: the copy of the controller's pin reader and its recorded files follow the move, and this change merges before the controller's move, which then pins its commit

**Why:** The approved road says: After each move, the cascade mirror of that repo is refreshed in the org workflow repo. The owner approved the same order for the catalog and for library.

**Not chosen:**

- The controller's move merges alone, and the copy and the recorded files are refreshed after it: Every push and recreate of the controller's cascade is refused until the refresh, and the copy refuses every commit of the controller, because it finds no core at major 2

---

### What does this change hold, and what stays out of it?

> The controller only: the two texts of the copy of its pin reader that name core, its two changed rows of the table of recorded files, byte copies of its four recorded files with their cases in the wiring suite, and the reference text

**Why:** The security reference says what the partner change of a move holds, and nothing more. The expected pair of a core release and the breaking check hold for every major already. The install module of the controller has no copy and no row in this repo.

**Not chosen:**

- The controller and cli in one change: The plan of the move of cli does not exist, so the bytes of its files are not fixed, and a recorded value with no fixed file can not be proven
- The controller, with a copy of its pin reader that reads core at both majors: The controller's own reader refuses a tree with no core at major 1, so a copy that prints a row there breaks the rule that both report the same rows or both refuse

---

### What changes for a repo that has not moved its pin of the org workflows?

> Nothing: each repo runs the wiring code of the commit that it pins. The controller gets the new copy and the new rows when its own move pins this change

**Why:** The publish step and the pin report run at the pinned commit; only the daily drift check of this repo reads its own main. Read in receive-publish.sh and mirror-drift.sh.

---

### Which title type does the pull request take?

> feat(cascade): the change is behaviour that another repo calls, and nothing in this repo releases

**Why:** The repo guide gives the types and the scopes.

---

### Critical behaviours

| Behaviour | Criterion | Why | Marked by |
| --- | --- | --- | --- |
| The mirror of opm-controller reads its core pin at major 1 | security | Publish names and checks only the pins that the copy reports, so a copy that reads the controller's core pin under another key than the controller's own reader names no true core pin, or refuses every plan of the controller. | agent |
| The wiring suite holds the controller's mirrored files | security | The recorded sha256 decide when publish refuses to push for a repo whose cascade files changed, so a wrong value opens or blocks the push path of the controller. | agent |
| The mirror of opm-controller refuses a core pin with no valid version | security | A copy that passes a commit whose core pin the controller's own reader refuses lets publish name and check the pins of a tree that the repo's own code does not accept. | agent |

## Architecture design

| Decision | Decided | By |
| --- | --- | --- |
| Which parts does the change have? | Two parts in the wiring library and its suite: the controller's pin mirror, and the recorded files of the controller. Two more parts are not proven by a test: publish for a plan of the controller, and what GitHub runs | agent |
| Where do the tests of the controller's pin mirror go? | The pins script of the wiring library with opm-controller as the repo, held against a byte copy of the controller's own pin reader and of the lib.sh that it sources, both run on the same small git repos | rule |
| Where do the tests of the recorded files of the controller go? | The table of recorded files, read from the wiring library, held against the sha256 of the byte copies of the controller's four files in the suite | rule |
| What proves the text and the tag check of publish for a plan of the controller on core 1? | Not proven by a test: the suite runs publish only as the sandbox repo. The one input of publish that this change alters, the pin report, is proven through the controller's pin mirror | agent |
| What proves that GitHub runs the change as the suite does? | Not proven by a test: the rollout of the pin rule proves it, with the controller as the trial repo: the dry-run checks, then its first live notify and its first live publish on the new pin | agent |
| What is red between the merge of this change and the merge of the controller's move? | Only the daily drift check of this repo, for two files of the controller: its pins.sh and its cascade.sh. No push and no recreate of any repo is refused, because each repo compares its main with the table of the commit that it pins | rule |
| The controller's move pins this change while the trial repos of the last two changes, catalog_opm and library, have had no live publish on their pins. What does the plan do about it? | The plan names the conflict under the owner steps and leaves the order to the owner. No task of this change moves a pin | agent |
| The plan of the controller's move is not approved yet. When does this change merge? | After the owner approved the plan of the controller's move, and before that move merges. When a review changes the controller's pins.sh or cascade.sh, the two rows and the two copies follow before either merges | agent |

### Which parts does the change have?

> Two parts in the wiring library and its suite: the controller's pin mirror, and the recorded files of the controller. Two more parts are not proven by a test: publish for a plan of the controller, and what GitHub runs

**Why:** The partner changes of the catalog's move and of library's move have the same parts, and the cases of the suite are laid out by them.

**Not chosen:**

- One part: the mirror of the controller: The copy of the reader and the table fail in different ways and have different tests: a wrong row of the reader names a wrong pin, and a wrong value of the table refuses or lets through a push

---

### Where do the tests of the controller's pin mirror go?

> The pins script of the wiring library with opm-controller as the repo, held against a byte copy of the controller's own pin reader and of the lib.sh that it sources, both run on the same small git repos

**Why:** The security reference names the mirror case of the receiver with a byte copy of its recorded files, as for catalog_opm. It catches the core row under the key of major 1, a tree with no module file of the hello fixture, a tree that is still on core 2, a version that is not v-prefixed, and any row or refusal on which the copy and the controller's reader differ. It misses that the copies in the suite are the files on the controller's main.

---

### Where do the tests of the recorded files of the controller go?

> The table of recorded files, read from the wiring library, held against the sha256 of the byte copies of the controller's four files in the suite

**Why:** The security reference says that the suite proves each recorded sha256 against its copy, so a wrong value fails a test and not a publish. It catches a recorded value that is not the sha256 of its copy and a copy that the lint would read. It misses that the copies are the files on the controller's main: the controller's build holds its files against the values of its plan, and the daily drift check shows it after both merges.

---

### What proves the text and the tag check of publish for a plan of the controller on core 1?

> Not proven by a test: the suite runs publish only as the sandbox repo. The one input of publish that this change alters, the pin report, is proven through the controller's pin mirror

**Why:** Publish judges every path by the receiver's allow-list, so a run as the controller needs a toy repo with the controller's layout. The change alters no code of publish.

**Not chosen:**

- A new case that runs publish as opm-controller on a toy repo with the controller's layout: A new fixture repo with the controller's go.mod, sample Platform, fixtures and allow-list, for a change of two texts; the partner changes of the catalog's move and of library's move left the same gap for the same reason

---

### What proves that GitHub runs the change as the suite does?

> Not proven by a test: the rollout of the pin rule proves it, with the controller as the trial repo: the dry-run checks, then its first live notify and its first live publish on the new pin

**Why:** The pin rule of this repo is the procedure, and the security reference names the receiver that moves as the canary of its partner change.

**Not chosen:**

- A run in the sandbox repos before the merge: The pin rule says that no sandbox proves a change of the cascade, and the sandbox receiver is archived

---

### What is red between the merge of this change and the merge of the controller's move?

> Only the daily drift check of this repo, for two files of the controller: its pins.sh and its cascade.sh. No push and no recreate of any repo is refused, because each repo compares its main with the table of the commit that it pins

**Why:** The security reference says so for every partner change, and the code agrees: the drift script reads the table of this repo's main, publish reads the table of the pinned commit, and no repo pins a commit with the new rows before the controller's move.

---

### The controller's move pins this change while the trial repos of the last two changes, catalog_opm and library, have had no live publish on their pins. What does the plan do about it?

> The plan names the conflict under the owner steps and leaves the order to the owner. No task of this change moves a pin

**Why:** The merge of this change moves no pin, so it breaks no rule. The pin move is a step of the controller's move, which the session of the road runs on the owner's word. The owner decided the same point for library: it pinned as a second trial repo, with each first live run watched.

**Not chosen:**

- The change also edits the pin rule, so that a repo that moves across a core major may pin while an earlier trial is open: It makes a written safety rule weaker, which is the owner's decision and stands outside the list of this change
- The change waits, as a task, for a live publish of catalog_opm or of library: A task of this repo can not wait for an event of another repo, and no pin of the catalog or of library moves before the next release of core, of the catalog or of the cli

---

### The plan of the controller's move is not approved yet. When does this change merge?

> After the owner approved the plan of the controller's move, and before that move merges. When a review changes the controller's pins.sh or cascade.sh, the two rows and the two copies follow before either merges

**Why:** The recorded bytes come from a plan that the owner has not approved. The planned cascade files do not rest on the three open questions of that review, so the plan of this change can be written and reviewed now.

**Not chosen:**

- At once, before the plan of the controller's move is approved: A review that changes one byte of the controller's pins.sh or cascade.sh would leave two wrong rows and two wrong copies on main, and the daily drift check would stay red until a second change

## Program design

| Decision | Decided | By |
| --- | --- | --- |
| What does the copy of the controller's pin reader print after the change? | What the controller's own reader prints after its move: the core row under the key opmodel.dev/core@v1, with the version of that block in the module file of the hello fixture; no core row with no such module file; and a refusal, after the rows before the core row, when the module file holds no core at major 1 or a version that is not v-prefixed | agent |
| Where do the byte copies of the controller's files stand, and under which names? | In the wiring suite, under .github/scripts/cascade/wiring/test/receivers/opm-controller/, as pins.sh.copy, lib.sh.copy, classes.copy and cascade.sh.copy | rule |
| How does the copy of the controller's reader find the lib.sh that it sources? | The case copies pins.sh.copy and lib.sh.copy into its fixture folder under their real names, side by side, and runs the reader from there, as the cases of library do | agent |
| When are the bytes of the copies fixed, and from where does the build take them? | In this plan: the evidence folder of the change holds the four files, two as they are on the controller's main and two as the plan of the controller's move fixes them, and the build copies them byte for byte | agent |
| How do the cases hold the controller's recorded values against its copies? | Through the helper of the suite that takes the receiver as an argument, with opm-controller as the receiver. The change adds cases and no helper | agent |
| In which files do the new cases stand? | Beside the cases that they extend: the mirror and the recorded files in cases/bound.sh, where the one existing case of the controller gets a tree on core 1, and the check of the folder in cases/static.sh | agent |
| Where does the text land that says where the controller's files come from? | In the two comments of wiring/lib.sh that name the commits the mirrors were read from, and in references/cascade-security.md, in the part that keeps the mirrors in step: the suite holds copies of catalog_opm, library and opm-controller | agent |

### What does the copy of the controller's pin reader print after the change?

> What the controller's own reader prints after its move: the core row under the key opmodel.dev/core@v1, with the version of that block in the module file of the hello fixture; no core row with no such module file; and a refusal, after the rows before the core row, when the module file holds no core at major 1 or a version that is not v-prefixed

**Why:** The copy prints what the controller's reader prints, its odd cases included. The trial ran both on the same commits.

**Not chosen:**

- A core row for either major: the copy reads core at major 1, and core at major 2 when it finds none: The controller's own reader refuses a module file with no core at major 1, so the copy would print a row for a commit that the repo's own reader refuses
- No core row and no refusal for a module file with no core at major 1: The controller's own reader takes an empty version as an error, so the copy would pass a commit that the repo's own reader refuses

---

### Where do the byte copies of the controller's files stand, and under which names?

> In the wiring suite, under .github/scripts/cascade/wiring/test/receivers/opm-controller/, as pins.sh.copy, lib.sh.copy, classes.copy and cascade.sh.copy

**Why:** The spec of the suite says that no copy has a name that ends in .sh, and a static case fails for a file named *.sh under the receivers folder. The copies of the catalog and of library have the same form.

---

### How does the copy of the controller's reader find the lib.sh that it sources?

> The case copies pins.sh.copy and lib.sh.copy into its fixture folder under their real names, side by side, and runs the reader from there, as the cases of library do

**Why:** The controller's reader sources the lib.sh of its own folder. The trial ran the two copies this way.

**Not chosen:**

- The copy of lib.sh stands under the receivers folder with its real name: A static case of the suite fails for any file named *.sh under the receivers folder, and the lint would read it
- The copy of the reader is edited to source lib.sh.copy: The reader that runs is then no byte copy of the controller's file

---

### When are the bytes of the copies fixed, and from where does the build take them?

> In this plan: the evidence folder of the change holds the four files, two as they are on the controller's main and two as the plan of the controller's move fixes them, and the build copies them byte for byte

**Why:** The sha256 of the two planned files equal the values of the controller's plan, and the two planned files are the result of the controller's planned patch on its main. Measured in the trial.

**Not chosen:**

- At the build, from the branch of the controller's move: The branch can change between the plan and the build, so the owner would review other bytes than the build records

---

### How do the cases hold the controller's recorded values against its copies?

> Through the helper of the suite that takes the receiver as an argument, with opm-controller as the receiver. The change adds cases and no helper

**Why:** The partner change of library's move gave the helper the receiver as an argument for this use. The trial ran the cases through it.

---

### In which files do the new cases stand?

> Beside the cases that they extend: the mirror and the recorded files in cases/bound.sh, where the one existing case of the controller gets a tree on core 1, and the check of the folder in cases/static.sh

**Why:** The suite sources its case files in a fixed order, and the mirror cases of every receiver stand in one part of cases/bound.sh.

---

### Where does the text land that says where the controller's files come from?

> In the two comments of wiring/lib.sh that name the commits the mirrors were read from, and in references/cascade-security.md, in the part that keeps the mirrors in step: the suite holds copies of catalog_opm, library and opm-controller

**Why:** The comment above the allow-lists names a commit of the controller that no longer matches its cascade.sh after the move, and the reference text names only catalog_opm and library as receivers with copies.

## Slices and tests

| Decision | Decided | By |
| --- | --- | --- |
| How is the change cut into slices? | One slice: the controller's mirror follows its move to core 1. The copy of the reader, the two rows, the four copies and their cases are true only together | agent |

### How is the change cut into slices?

> One slice: the controller's mirror follows its move to core 1. The copy of the reader, the two rows, the four copies and their cases are true only together

**Why:** A change of one slice is not cut. Its tests go through both rows of the seam map.

**Not chosen:**

- Two slices: the copy of the reader first, then the table and the copies: After the first slice the copy would read core at major 1 while the table still records the controller's old pins.sh, a state that no repo may pin
