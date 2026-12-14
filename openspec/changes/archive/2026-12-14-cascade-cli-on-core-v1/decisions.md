# Decisions

The ledger tool printed this file from questions.yaml. Do not edit it: the next print writes it again.

## Least confident

### What proves the text and the tag check of publish for a plan of the cli on core 1?

> Not proven by a test: the suite runs publish only as the sandbox repo. The one input of publish that this change alters, the pin report, is proven through the pin mirror of the cli

**Doubt:** The text and the tag check of publish for the core pin of the cli at major 1 first meet real code at the first live publish of the cli on the new pin.

### The move of the cli pins this change while the three trial repos before it have had no live publish on their pins. What does the plan do about it?

> The plan takes the earlier answers of the owner: the cli pins as the next trial repo, with each first live run watched. It names the new fact under the owner steps, and no task of this change moves a pin

**Doubt:** The release of the cli starts the first live publish of the catalog and of the controller, each on a trial commit that no live publish has run on, so three first live runs fall together; if the owner wants one of them seen first, a release of core must come before the move of the cli.

### What does the copy of the pin reader of the cli print after the change?

> The core row under the key of major 1 with the class shipped; no core row for a tree that is still on core 2 or that has no module file of the minimal template; exit 1 for a version that is not v-prefixed

**Doubt:** A commit of the cli from before its move reads as a tree with no core pin and not as an error, so a plan that publish read against such a commit would name core as a new pin; publish on the new pin reads no such commit, because every new tip holds the main branch.

### When are the bytes of the copies fixed, and from where does the build take them?

> The build takes them from the built branch of the cli, after it compared their sha256 with the values of this plan; when one differs it stops, and the rows and the evidence follow first

**Doubt:** The first slice of the cli is not built yet, so the bytes of its two changed files are the planned bytes only; the build of this change stops when a built file differs.

## Product design

| Decision | Decided | By |
| --- | --- | --- |
| Does the org workflow repo follow the move of the cli to core 1, and which of the two changes merges first? | A partner change in this repo that merges first; the third slice of the move of the cli pins its squash commit | agent |
| What does this change hold, and what stays out of it? | The one line of the pin copy of the cli, its two changed rows of the table, the two comments, three byte copies with cases, and the reference text | agent |
| What changes for a repo that has not moved its pin of the org workflows? | Nothing | agent |
| Which title type does the pull request take? | feat(cascade) | agent |

### Does the org workflow repo follow the move of the cli to core 1, and which of the two changes merges first?

> A partner change in this repo that merges first; the third slice of the move of the cli pins its squash commit

**Why:** The security reference says what a partner change holds and that it merges first. With the other order the publish step of the cli refuses every push, and its pin copy reports no core pin.

**Not chosen:**

- The move of the cli merges first, with the old pin: Its publish step refuses every push and recreate for a stale mirror, and the pin copy reports no core row for the cli until this repo follows

---

### What does this change hold, and what stays out of it?

> The one line of the pin copy of the cli, its two changed rows of the table, the two comments, three byte copies with cases, and the reference text

**Why:** The move of the cli changes the core key of its pin reader and the bytes of two of its three recorded files. Nothing else in this repo names them.

**Not chosen:**

- Also a pin copy that reads core at both majors: The copy must report what the own reader of the cli reports, and that reader reads one key
- Also the allow-list and the classes of the cli: The task of the cli writes the same paths after the move, and its classes file keeps its bytes

---

### What changes for a repo that has not moved its pin of the org workflows?

> Nothing

**Why:** Each repo runs the wiring code at the commit that it pins.

---

### Which title type does the pull request take?

> feat(cascade)

**Why:** This repo has no release tool, so the type follows the kind of the edit. The partner changes of the catalog, of library and of the controller took the same type.

---

### Critical behaviours

| Behaviour | Criterion | Why | Marked by |
| --- | --- | --- | --- |
| The mirror of cli reads its core pin at major 1 | security | Publish names and checks only the pins that the copy reports, so a copy that reads the core pin of the cli under another key than the own reader of the cli names no core pin for it. | agent |
| The mirror of cli refuses a core pin that is not a v-prefixed version | security | A copy that passes a version that the own reader of the cli refuses lets publish name and check the pins of a tree that the code of the repo does not accept. | agent |
| The wiring suite holds the mirrored files of the cli | security | The recorded sha256 decide when publish refuses to push for a repo whose cascade files changed, so a wrong value opens or blocks the push path of the cli. | agent |

## Architecture design

| Decision | Decided | By |
| --- | --- | --- |
| Which parts does the change have? | Two parts: the pin mirror of the cli, and the recorded files of the cli | agent |
| Where do the tests of the pin mirror of the cli go? | Through wiring/pins.sh with CASCADE_PINS_REPO=cli and through the copy of the own pins.sh of the cli, both run on the same small git repos | agent |
| Where do the tests of the recorded files of the cli go? | Through mirror_sources cli, held against the sha256 of three byte copies in the suite | agent |
| What proves the text and the tag check of publish for a plan of the cli on core 1? | Not proven by a test: the suite runs publish only as the sandbox repo. The one input of publish that this change alters, the pin report, is proven through the pin mirror of the cli | agent |
| What proves that GitHub runs the change as the suite does? | The rollout: the dry-run checks of the cli after its move, then its first live notify and its first live publish | agent |
| What is red between the merge of this change and the merge of the move of the cli? | Only the daily drift check of this repo, for two files of the cli | agent |
| The move of the cli pins this change while the three trial repos before it have had no live publish on their pins. What does the plan do about it? | The plan takes the earlier answers of the owner: the cli pins as the next trial repo, with each first live run watched. It names the new fact under the owner steps, and no task of this change moves a pin | agent |
| The first slice of the move of the cli is still in build. When is this change built, and when does it merge? | It is built when the first slice of the cli is built, from the files of that built branch, and it merges before the move of the cli merges | agent |

### Which parts does the change have?

> Two parts: the pin mirror of the cli, and the recorded files of the cli

**Why:** The two things that the move of the cli makes wrong are read through two different commands, and each has its own cases.

**Not chosen:**

- One part for the whole wiring file: A case of the recorded values and a case of the pin report would share a row and hide what each one misses

---

### Where do the tests of the pin mirror of the cli go?

> Through wiring/pins.sh with CASCADE_PINS_REPO=cli and through the copy of the own pins.sh of the cli, both run on the same small git repos

**Why:** The mirror is right when it prints what the own reader of the cli prints. Running both on the same commits proves that with no made expectation.

---

### Where do the tests of the recorded files of the cli go?

> Through mirror_sources cli, held against the sha256 of three byte copies in the suite

**Why:** A recorded value is true when it is the sha256 of the file that the cli holds. The suite can hold that file as data.

---

### What proves the text and the tag check of publish for a plan of the cli on core 1?

> Not proven by a test: the suite runs publish only as the sandbox repo. The one input of publish that this change alters, the pin report, is proven through the pin mirror of the cli

**Why:** Publish judges every path by the allow-list of the receiver, so a run as the cli needs a toy repo with the layout of the cli. The change alters no code of publish.

**Not chosen:**

- A new case that runs publish as the cli on a toy repo with the layout of the cli: A new fixture repo with go.mod, the pin file, the templates and the allow-list of the cli, for a change of two texts; the three partner changes before this one left the same gap for the same reason

---

### What proves that GitHub runs the change as the suite does?

> The rollout: the dry-run checks of the cli after its move, then its first live notify and its first live publish

**Why:** No sandbox proves a change of the cascade. The pin rule gives the proof: the dry-run checks, then the first live runs of the trial repo.

**Not chosen:**

- A run in the sandbox repos: The sandbox repos are archived, and their last trial proved the wiring of that time only

---

### What is red between the merge of this change and the merge of the move of the cli?

> Only the daily drift check of this repo, for two files of the cli

**Why:** Publish reads the table of the commit that the receiver pins, and the drift check reads the table of the main branch of this repo. No repo pins the new rows before the move of the cli.

---

### The move of the cli pins this change while the three trial repos before it have had no live publish on their pins. What does the plan do about it?

> The plan takes the earlier answers of the owner: the cli pins as the next trial repo, with each first live run watched. It names the new fact under the owner steps, and no task of this change moves a pin

**Why:** The owner decided the same point twice, for library and for the controller: the repo pins as a further trial repo, and each first live run is watched. The merge of this change moves no pin. One fact is new for the cli: its release wakes the catalog and the controller, so it starts the first live publish of both, each on its own trial commit.

**Not chosen:**

- The change also edits the pin rule: It makes a written safety rule weaker, which is the decision of the owner and stands outside the list of this change
- The change waits, as a task, for a live publish of an earlier trial repo: A task of this repo can not wait for an event of another repo, and the first such publish is started by the release of the cli itself

---

### The first slice of the move of the cli is still in build. When is this change built, and when does it merge?

> It is built when the first slice of the cli is built, from the files of that built branch, and it merges before the move of the cli merges

**Why:** The recorded values must be the sha256 of files that the move of the cli will hold, and only its built first slice holds them.

**Not chosen:**

- It is built now, from the planned files: A fix in the build of the cli that changes one byte of the two files makes a recorded value wrong after this change is built

## Program design

| Decision | Decided | By |
| --- | --- | --- |
| What does the copy of the pin reader of the cli print after the change? | The core row under the key of major 1 with the class shipped; no core row for a tree that is still on core 2 or that has no module file of the minimal template; exit 1 for a version that is not v-prefixed | agent |
| Where do the byte copies of the files of the cli stand, and under which names? | Under wiring/test/receivers/cli/, as pins.sh.copy, classes.copy and cascade.sh.copy | agent |
| How does the copy of the reader of the cli run in a case? | From where it lies, as the copy of the catalog runs | agent |
| When are the bytes of the copies fixed, and from where does the build take them? | The build takes them from the built branch of the cli, after it compared their sha256 with the values of this plan; when one differs it stops, and the rows and the evidence follow first | agent |
| How do the cases hold the recorded values of the cli against its copies? | Through the helper of cases/bound.sh that takes the receiver | agent |
| In which files do the new cases stand, and what happens to the case of the cli of today? | In cases/bound.sh and cases/static.sh; the case of today keeps its name and its tree, with the core pin of its template module file on major 1 | agent |
| Where does the text land that says where the files of the cli come from? | In the comment above publish_paths, in the comment of the mirror sources, and in the security reference | agent |

### What does the copy of the pin reader of the cli print after the change?

> The core row under the key of major 1 with the class shipped; no core row for a tree that is still on core 2 or that has no module file of the minimal template; exit 1 for a version that is not v-prefixed

**Why:** The own reader of the cli leaves out a pin that it does not find and refuses a version that is not v-prefixed. The copy reports the same.

**Not chosen:**

- A refusal of a tree that is still on core 2, as the copy of the controller gives: The own reader of the cli prints no row there and exits 0, so a copy that refuses would differ from it
- A core row for either major: The own reader of the cli reads one key after its move

---

### Where do the byte copies of the files of the cli stand, and under which names?

> Under wiring/test/receivers/cli/, as pins.sh.copy, classes.copy and cascade.sh.copy

**Why:** The copies of the other three receivers stand in the same form, and the helper of the recorded files finds a copy by that name.

---

### How does the copy of the reader of the cli run in a case?

> From where it lies, as the copy of the catalog runs

**Why:** The pins.sh of the cli sources no other file, as the pins.sh of the catalog. Library and the controller need a folder because their readers source a lib.sh.

**Not chosen:**

- From a fixture folder under its real name: The reader sources nothing from its own folder, so the folder adds nothing

---

### When are the bytes of the copies fixed, and from where does the build take them?

> The build takes them from the built branch of the cli, after it compared their sha256 with the values of this plan; when one differs it stops, and the rows and the evidence follow first

**Why:** The plan of the cli fixes the bytes of its two changed files, and its build holds them to those bytes with a sha256 check. The built branch is the first place where the files exist as files of the cli.

**Not chosen:**

- From the evidence of this change alone: The evidence holds the planned bytes; a fix round in the build of the cli could leave them behind

---

### How do the cases hold the recorded values of the cli against its copies?

> Through the helper of cases/bound.sh that takes the receiver

**Why:** The helper takes the receiver as an argument since the partner change of library.

---

### In which files do the new cases stand, and what happens to the case of the cli of today?

> In cases/bound.sh and cases/static.sh; the case of today keeps its name and its tree, with the core pin of its template module file on major 1

**Why:** The cases of the other receivers stand in the same two files. The case of today reads a tree on core 2, which the edited copy reports with no core row.

---

### Where does the text land that says where the files of the cli come from?

> In the comment above publish_paths, in the comment of the mirror sources, and in the security reference

**Why:** Two comments of the wiring file name a commit of the cli as the source of its mirrored files. After the change the source is the copies of the suite, as for the other three receivers.

## Slices and tests

| Decision | Decided | By |
| --- | --- | --- |
| How is the change cut into slices? | One slice | agent |

### How is the change cut into slices?

> One slice

**Why:** The edit, the copies and the cases are true only together: the cases fail without the edit, and the edit fails a case of today without the new tree.

**Not chosen:**

- One slice for each part: The two parts change the same file and the same case file, and neither leaves the suite green alone
