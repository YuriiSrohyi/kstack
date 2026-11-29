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
- the **glossary**: the names of things;
- the **review-and-land doc**: its Production smoke, when the verify doc gives the skill one, and, in the Shared home, the PR's title and the base branch it goes into.

Run every project command, such as the stack's start, as `${CLAUDE_PLUGIN_ROOT}/references/project-commands.md` says: the heading is the source, a command that is missing or no longer runs goes to the dev, and every commit and push goes through the project's hooks.

## The home

The verify skill lives in the verify doc's home. A verify doc whose path starts with `.scratch/` is in the Local home. Any other path is in the Shared home.

| | Shared home | Local home |
|---|---|---|
| The skill's folder | `.claude/skills/verify-<app>/`, or where the project keeps its skills | `.scratch/tooling/verify-<app>/`, in the Local home |
| Its helper scripts | Where the project keeps its scripts, such as `scripts/verify/`, each with an entry in the task runner where the project has one | The folder's own `scripts/` |
| How it arrives | One commit on a branch of its own, and a PR (step 5) | Written in place, with no branch, no commit and no PR |

In both homes the folder's path goes under the verify doc's "Verify skill" heading. That path is how `kstack:verify` finds the skill: it reads the files there, and never depends on Claude Code having registered it. In the Local home, the repo ends the run as it started: `git status --porcelain` shows nothing this run made.

## 1. Interview the repo, not the user

Read the verify doc first. If the folder under its "Verify skill" heading holds a `SKILL.md`, or any `.claude/skills/verify-*/` or `.scratch/tooling/verify-*/` does, stop and point the dev at `/kstack:maintain-verification-skill`.

Then read the other three docs in full, and the code where they're silent. Answer each question from them, and ask the dev only what you can't observe:

- **Surface:** what does a user actually touch? A web UI, a CLI, an API? Pick the primary one and note the rest.
- **Run:** the stack command, how to tell it's ready, the ports, the seed data and the sign-in. Where no app runs on this machine and CI builds a preview deployment from the PR's branch, the run is that deployment: how to find its URL, how to tell it serves this commit, and how long it takes.
- **Reuse:** the project's end-to-end tooling, such as a Playwright suite, its login helpers, its fixtures and its seed scripts. Note each one's command or import path.
- **Drive:** the driver the verify doc names, and the stable handles the app gives it.
- **Observe:** what evidence can be captured: screenshots, recordings, response bodies, logs, sent email, rows.
- **Isolate:** how two instances run side by side (slots, ports, browser profiles). If they can't, the generated skill says so: refusing to double-drive a shared instance beats corrupting the dev's session.

Note the commit you start from, `git rev-parse HEAD`, as `<start>`, and the branch, `git branch --show-current`, as `<start branch>`, for step 5. If the checkout doesn't start as-is, fix that first, or report precisely what fails: a skill written against a broken base teaches wrong steps. In the Shared home, a fix to the base is its own commit, on the run's branch, and a line in the report: make the run's branch off HEAD first, as step 5 names it, so the fix goes into the PR. In the Local home, the repo gets no change: leave the base as it is, and report the fix it needs for the dev to make. When an irrelevant missing asset blocks startup (a static dir the API never serves, a sample config), the generated skill may create it, marked as verification scaffolding, and remove it in Cleanup.

**Done when** each question has an answer and its source (a doc line, a file, a command's output) in your notes for the report, or is listed as asked, and the stack command's output shows the app ready.

## 2. Generate the skill

Write it in the home's folder, as [The home](#the-home) says, never inside the kstack plugin: it holds project specifics. In the Local home, when `.scratch` isn't the link to the Local home, write it under the Local home's path, which `sh "${CLAUDE_PLUGIN_ROOT}/scripts/index.sh" --home` prints, so it outlives the worktree. Then write the folder's path under the verify doc's "Verify skill" heading, in place of what the heading held, such as its Open line. In the Local home that path is `.scratch/tooling/verify-<app>/` wherever you wrote it, since every session reads a `.scratch/` path under the Local home, and `kstack:maintain-verification-skill` takes a folder under `.scratch/` as the Local home's.

**A thin layer.** Where the project has end-to-end tooling, the skill calls it: Launch, sign-in, seed data and Drive go through the project's own commands and helpers, and the skill re-implements none of them. A helper of the skill's own covers only what the tooling lacks.

`SKILL.md` has YAML frontmatter, `name: verify-<app>` and a `description` that names the app, the surface and when to reach for it. It's model-invoked: in the Shared home the frontmatter registers it, and in both homes `kstack:verify` reads it by path. Then these sections, each grounded in what step 1 found, with no placeholders left:

- **Launch:** the stack command the testing doc names, and how to tell it's ready. Call it; leave the stack's own steps (migrations, seed, ports) to it rather than spelling them out again. On a preview deployment, Launch waits for the deployment of this commit and gives its URL, and Drive drives that URL. Launch reaches a usable state from an empty data dir, as in a fresh worktree. Ready means usable, not just that a process answers: a database health check can pass while its init scripts still run. Name the teardown command and when the testing doc runs it.
- **Doctor:** one read-only check that answers "is this instance worth driving?": the process is up, it's this worktree's build, the port is this slot's, sign-in works, and whatever else the verify doc asks Doctor to report, such as the driver in use. An agent runs it first, and whenever anything looks off.
- **Drive:** the driver recipe from the verify doc, with real roles, names and commands from this app, not examples. Use stable handles: roles and accessible names first, then `data-testid`, prompt strings and route paths, never coordinates or tab order. Show how to set each viewport the verify doc names, and how to sign in as each seeded account.
- **Evidence:** what to capture and where it goes: kstack's Evidence folder, `.scratch/verify/<ticket>/`, and what the verify doc's Evidence heading adds, the file names, how each driver's screenshot and recording land there, how to read each side effect (sent email, rows), and where Light and Full Verify attach it. The rules for what counts as proof live in `kstack:verify`, so Evidence holds the mechanics and points there.
- **Cleanup:** how to undo the state a run created: tabs, browser profiles, scratch rows, a moved clock, scaffolding. Kill only what you started, never by process name. The stack follows the testing doc's lifecycle, so Cleanup stops it only when this run started it and the testing doc says to. Cleanup leaves the evidence where Evidence put it.
- **Helpers:** each script the skill ships lives where [The home](#the-home) puts it, is plain `sh` or `node`, is executable, and is shown in the body with its exact invocation, run from the worktree root, such as `sh .scratch/tooling/verify-<app>/scripts/doctor.sh`. A helper that needs its own folder finds it from `$0`, so it runs from a child worktree too. A helper the reader has to reverse-engineer is not a helper. A step the project already has a command for calls that command.

Add every other section the verify doc gives the skill, such as a production smoke, with its lines from the doc it points to.

**Done when** `SKILL.md` has the frontmatter and each section above, plus each section the verify doc adds, every command in it is one you ran or read in the repo, and the "Verify skill" heading holds the folder's path.

## 3. Seed the Feature map

Write `features/README.md` and one file per user journey. Start with the journeys the verify doc lists; when it lists none, take the top 3 to 5 from the product doc's screens and the app's routes.

Read [`references/feature-map-example/`](references/feature-map-example/) when you write these files, and follow its shape: a README index (baseline preconditions, driving conventions, proof and skip reporting, the feature entry contract, the feature list), and per feature an H1, one paragraph on what the user sees, and the four H2s `Sub-features`, `How to get to it (user POV)`, `Driving it with <harness>` and `Gotchas`. Each file answers, from the user's point of view: what the feature is, how to reach it, how to drive it, and what observable end state proves it works. Three things differ from the example:

- **Names**: a journey the verify doc lists keeps its name exactly, since tickets use it. Name any other after what the user does, in the glossary's terms, with the file named after the title. A route, a component or a table never names a feature.
- **Primary viewport**: when the verify doc names more than one viewport, a `Primary viewport:` line follows the opening paragraph, taken from its viewport table. When the table doesn't place a journey, take the screen of the user who does it, from the product doc, and say so in `Gotchas`. The journey is driven in full on its primary viewport.
- **Commands** are in the syntax of the verify doc's driver, run through the drivers it names.

When the seed lacks a precondition a journey needs, the journey reports `BLOCKED`, and the missing data goes in that feature's `Gotchas`. Keep the journey whole: a journey cut down to pass proves nothing. The map is the project's maintained verification source, so a proof that drives one convenient entry point is incomplete when the map lists others.

**Done when** the README lists every feature file, and each file has its H1, the paragraph, a `Primary viewport:` line where the verify doc names more than one viewport, and the four H2s with real commands.

## 4. Prove it live

Run the generated skill's own instructions end to end once: Launch, Doctor, drive one mapped feature in full on its primary viewport, capture its Evidence, then Cleanup. One feature is enough; the map exists so later runs cover the rest. Put the evidence in `.scratch/verify/<ticket>/`, where `<ticket>` is the ticket's id if this run has one, otherwise `create-verification-skill`. When `.scratch` isn't the link to the Local home, use the same folder under the Local home's path, which `sh "${CLAUDE_PLUGIN_ROOT}/scripts/index.sh" --home` prints.

Judge the run by the proof rules:

- the real user path, not internal setters or test-only routes;
- the action and the resulting state, not just the final screen;
- each side effect (a sent email, a row) read back as well as what's on screen;
- mocks only where a production boundary already isolates the external system;
- a dry-run or test mode proven by observing what it skips (files, network, git refs), never trusted by its name: some still touch the network or open a browser.

After Cleanup, confirm the evidence is still at the named location: a Cleanup that eats the proof fails this step.

Fix what fails in the generated skill, run its Cleanup after every failed attempt so no process or port is stranded, and run again. A generated skill that was never executed is a draft, not a deliverable. If you proved it on a stand-in for the real target (a local stack in place of a remote one), list every setup step the stand-in did that the target won't; those stay unverified until a run on the real target covers them.

**Done when** one run went through Launch, Doctor, the feature, Evidence and Cleanup with the skill unchanged since, and the evidence files exist after Cleanup.

## 5. Hand over

**In the Local home**, the files are already in place. Make no branch, no commit and no PR.

**Done when** `git status --porcelain` in the repo shows no file this run made, and the skill's folder and the verify doc's heading hold what steps 2 and 3 wrote.

**In the Shared home**, make one commit with the skill's folder, its helper scripts and their task-runner entries, and the verify doc, on the branch made for this run: `verify/create-verify-<app>`, off HEAD, so it holds the code the live run proved. Step 1 made it when it fixed the base; otherwise make it now (`git switch -c verify/create-verify-<app>`). The PR's base is the Base branch that the review-and-land doc's Merge heading names, or the default branch when the doc is not used. Run `git fetch origin` first. When the commit you started from, `<start>`, isn't on `origin/<base branch>` (`git merge-base --is-ancestor <start> origin/<base branch>` fails), the skill describes this branch's app, so the base is `<start branch>`, and it must be on its remote at the commit you started from (`git rev-parse origin/<start branch>` prints `<start>`). If it isn't, or HEAD was detached, ask the dev. Push the run's branch and open the PR into the base with `gh pr create`, with the title the doc's PR heading asks for and a body written with `kstack:technical-writing`: the skill's sections, its feature files, the live run and its Evidence. Leave the merge to the dev.

**Done when** `git show --stat HEAD` lists only those files, on a branch that isn't the base branch, and the PR's URL is in your notes.

## Report

- The home, where the skill is, and the line under the verify doc's "Verify skill" heading. Its sections and its feature files, and the end-to-end tooling it calls.
- **Shared home**: the branch and the PR's URL. **Local home**: that the repo has no change from this run.
- The interview: each answer and its source, and each question you asked the dev with the answer.
- Any fix to the base, and why: its commit in the Shared home, or the fix left for the dev in the Local home.
- The live run: the feature driven, the viewport, each command's outcome, and the evidence paths.
- **Not done**: every step skipped or done differently, with why. Include each section or feature left unproven (a production smoke, the other viewport) and each stand-in step.
- Next: `/kstack:maintain-verification-skill` keeps the map honest as the app changes; each ticket that changes a journey updates its feature file.
