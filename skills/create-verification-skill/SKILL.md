---
name: create-verification-skill
description: Generate the project's verify-<app> skill (Launch, Doctor, Drive, Evidence, Cleanup, Helpers and a Feature map) and prove it with one live run. Run once, after the walking skeleton runs locally.
disable-model-invocation: true
---

# Create a verification skill

Generate the project's `verify-<app>` skill: the scripted way an agent drives the running app the way a user does and captures the proof. `kstack:verify` and every later Verify run through it. Write it for the next agent, not for a human: it will be read cold, mid-task, by an agent that has never seen the app.

The project's docs are the spec for what you write. Find each Project doc by its name, as `${CLAUDE_PLUGIN_ROOT}/references/project-docs.md` says. They are:

- the **verify doc**: where the skill lives, its first journeys, the drivers, the viewports, Evidence and anything else the skill must hold;
- the **testing doc**: the stack command and, where it names them, the health check, ports, logs and when the stack is torn down;
- the **product doc**: the users, their screens and the seeded accounts;
- the **glossary**: the names of things.

## 1. Interview the repo, not the user

Read the verify doc first. If the skill it names already exists, or any `.claude/skills/verify-*/` does, stop and point the dev at `/kstack:maintain-verification-skill`.

Then read the other three docs in full, and the code where they're silent. Answer each question from them, and ask the dev only what you can't observe:

- **Surface:** what does a user actually touch? A web UI, a CLI, an API? Pick the primary one and note the rest.
- **Run:** the stack command, how to tell it's ready, the ports, the seed data and the sign-in.
- **Drive:** the driver the verify doc names, and the stable handles the app gives it.
- **Observe:** what evidence can be captured: screenshots, recordings, response bodies, logs, sent email, rows.
- **Isolate:** how two instances run side by side (slots, ports, browser profiles). If they can't, the generated skill says so: refusing to double-drive a shared instance beats corrupting the dev's session.

If the checkout doesn't start as-is, fix that first, or report precisely what fails: a skill written against a broken base teaches wrong steps. A fix to the base is its own commit, and a line in the report. When an irrelevant missing asset blocks startup (a static dir the API never serves, a sample config), the generated skill may create it, marked as verification scaffolding, and remove it in Cleanup.

**Done when** each question has an answer and its source (a doc line, a file, a command's output) in your notes for the report, or is listed as asked, and the stack command's output shows the app ready.

## 2. Generate the skill

Write it where the verify doc says, or at `.claude/skills/verify-<app>/`. It sits beside the `bq` plugin, never inside it: it holds project specifics, and bq is shared across projects, synced from BoltQuote, so a sync replaces it.

`SKILL.md` has YAML frontmatter, `name: verify-<app>` and a `description` that names the app, the surface and when to reach for it. Without frontmatter the skill never registers. It's model-invoked, since `kstack:verify` loads it. Then these sections, each grounded in what step 1 found, with no placeholders left:

- **Launch:** the stack command the testing doc names, and how to tell it's ready. Call it; leave the stack's own steps (migrations, seed, ports) to it rather than spelling them out again. Launch reaches a usable state from an empty data dir, as in a fresh worktree. Ready means usable, not just that a process answers: a database health check can pass while its init scripts still run. Name the teardown command and when the testing doc runs it.
- **Doctor:** one read-only check that answers "is this instance worth driving?": the process is up, it's this worktree's build, the port is this slot's, sign-in works, and whatever else the verify doc asks Doctor to report, such as the driver in use. An agent runs it first, and whenever anything looks off.
- **Drive:** the driver recipe from the verify doc, with real roles, names and commands from this app, not examples. Use stable handles: roles and accessible names first, then `data-testid`, prompt strings and route paths, never coordinates or tab order. Show how to set each viewport the verify doc names, and how to sign in as each seeded account.
- **Evidence:** what to capture and where it goes, as the verify doc says: the folder, the file names, how each driver's screenshot and recording land there, how to read each side effect (sent email, rows), and where Light and Full Verify attach it. The rules for what counts as proof live in `kstack:verify`, so Evidence holds the mechanics and points there.
- **Cleanup:** how to undo the state a run created: tabs, browser profiles, scratch rows, a moved clock, scaffolding. Kill only what you started, never by process name. The stack follows the testing doc's lifecycle, so Cleanup stops it only when this run started it and the testing doc says to. Cleanup leaves the evidence where Evidence put it.
- **Helpers:** each script the skill ships lives in its `scripts/`, is plain `sh` or `node`, is executable, and is shown in the body with its exact invocation, from the directory the skill runs its commands in. A helper the reader has to reverse-engineer is not a helper. A step the project already has a command for calls that command.

Add every other section the verify doc gives the skill, such as a production smoke, with its lines from the doc it points to.

**Done when** `SKILL.md` has the frontmatter and each section above, plus each section the verify doc adds, and every command in it is one you ran or read in the repo.

## 3. Seed the Feature map

Write `features/README.md` and one file per user journey. Start with the journeys the verify doc lists; when it lists none, take the top 3 to 5 from the product doc's screens and the app's routes.

Read [`references/feature-map-example/`](references/feature-map-example/) when you write these files, and follow its shape: a README index (baseline preconditions, driving conventions, proof and skip reporting, the feature entry contract, the feature list), and per feature an H1, one paragraph on what the user sees, and the four H2s `Sub-features`, `How to get to it (user POV)`, `Driving it with <harness>` and `Gotchas`. Each file answers, from the user's point of view: what the feature is, how to reach it, how to drive it, and what observable end state proves it works. Three things differ from the example:

- **Names**: a journey the verify doc lists keeps its name exactly, since tickets use it. Name any other after what the user does, in the glossary's terms: `member-sends-a-quote.md`, "Member sends a Quote". A route, a component or a table never names a feature.
- **Primary viewport**: when the verify doc names more than one viewport, a `Primary viewport:` line follows the opening paragraph, taken from its viewport table. When the table doesn't place a journey, take the screen of the user who does it, from the product doc, and say so in `Gotchas`. The journey is driven in full on its primary viewport.
- **Commands** are in the syntax of the verify doc's driver, run through the drivers it names.

When the seed lacks a precondition a journey needs, the journey reports `BLOCKED`, and the missing data goes in that feature's `Gotchas`. Keep the journey whole: a journey cut down to pass proves nothing. The map is the project's maintained verification source, so a proof that drives one convenient entry point is incomplete when the map lists others.

**Done when** the README lists every feature file, and each file has its H1, the paragraph, a `Primary viewport:` line where the verify doc names more than one viewport, and the four H2s with real commands.

## 4. Prove it live

Run the generated skill's own instructions end to end once: Launch, Doctor, drive one mapped feature in full on its primary viewport, capture its Evidence, then Cleanup. One feature is enough; the map exists so later runs cover the rest. Put the evidence in the verify doc's folder, under the issue number if this run has one, otherwise `create-verification-skill`.

Judge the run by the proof rules:

- the real user path, not internal setters or test-only routes;
- the action and the resulting state, not just the final screen;
- each side effect (a sent email, a row) read back as well as what's on screen;
- mocks only where a production boundary already isolates the external system;
- a dry-run or test mode proven by observing what it skips (files, network, git refs), never trusted by its name: some still touch the network or open a browser.

After Cleanup, confirm the evidence is still at the named location: a Cleanup that eats the proof fails this step.

Fix what fails in the generated skill, run its Cleanup after every failed attempt so no process or port is stranded, and run again. A generated skill that was never executed is a draft, not a deliverable. If you proved it on a stand-in for the real target (a local stack in place of a remote one), list every setup step the stand-in did that the target won't; those stay unverified until a run on the real target covers them.

**Done when** one run went through Launch, Doctor, the feature, Evidence and Cleanup with the skill unchanged since, and the evidence files exist after Cleanup.

## 5. Commit and hand over

Commit the skill's folder alone, as one commit, on a branch made for this run. On the default branch, create `verify/create-verify-<app>` first. Leave the PR to the dev.

**Done when** `git show --stat HEAD` lists only files in the skill's folder, on a branch that isn't the default branch.

## Report

- Where the skill is, its sections and its feature files.
- The interview: each answer and its source, and each question you asked the dev with the answer.
- Any commit that fixed the base, and why.
- The live run: the feature driven, the viewport, each command's outcome, and the evidence paths.
- **Not done**: every step skipped or done differently, with why. Include each section or feature left unproven (a production smoke, the other viewport) and each stand-in step.
- Next: `/kstack:maintain-verification-skill` keeps the map honest as the app changes; each ticket that changes a journey updates its feature file.
