---
name: maintain-verification-skill
description: Audit the project's verify-<app> skill against the running app, feature by feature, and land its proven corrections in one PR or, in the Local home, in place. Run on demand, when kstack:verify reports a stale feature file or for an audit.
disable-model-invocation: true
---

# Maintain the verification skill

A Feature map goes stale as the app changes. Each ticket that changes a journey updates its own feature file; this pass is the safety net for the rest. It keeps the project's verify skill (`verify-<app>`, made by `/kstack:create-verification-skill`) honest: every feature file read against the source, every feature driven live, and the proven corrections landed in one go. The unit of rigor is the feature, not the sentence: cover every feature file, without proving each bullet on its own.

The project's **verify doc** gives the verify skill's folder under its "Verify skill" heading, and its drivers, its viewports and what Evidence holds. Its **testing doc** says how the stack starts and when it's torn down. Its **tracker doc** says how to find and file a product bug. Find each Project doc by its name, as `${CLAUDE_PLUGIN_ROOT}/references/project-docs.md` says.

Run every project command, such as the stack's start, as `${CLAUDE_PLUGIN_ROOT}/references/project-commands.md` says: the heading is the source, a command that is missing or no longer runs goes to the dev, and every commit and push goes through the project's hooks.

**The home** is where the skill sits, the folder step 1 finds. A folder under `.scratch/`, such as `.scratch/tooling/verify-<app>/`, is in the Local home: its helpers are in its own `scripts/`, and corrections are written in place, with no branch, no commit and no PR. Any other folder is in the Shared home: the skill sits in the repo, its helpers may sit where the project keeps its scripts, and corrections arrive as one PR. The verify doc's own path doesn't decide it: a verify doc in the Local home can name a skill a team keeps in the repo, and that skill's corrections still go in a PR. `kstack:verify` holds the rules for what counts as proof: read its Results, Proof and Browser safety sections before the first drive.

## Outcome

The pass ends with one of these, named in the report:

- **clean**: every feature got source and live coverage, and nothing in Edit scope needed changing, the verify doc's line included, apart from a line step 1 gives the dev instead of writing it. No branch, no PR, no edit.
- **changed**: proven corrections, written in place in the Local home. In the Shared home, those in the repo go in one PR, and those under `.scratch/` are written in place.
- **blocked**: coverage couldn't finish, or a proven fix couldn't ship safely. The report says exactly what blocked it.

A feature that is `BLOCKED` with its prerequisite and the route tried (step 5) counts as covered. Filing a product bug doesn't change the outcome either: a pass that filed one and changed nothing is clean.

## Edit scope

Edit only the verify skill: its folder's `SKILL.md`, `features/` and `scripts/`, the helper scripts and task-runner entries its Helpers section names, and the line under the verify doc's "Verify skill" heading. When the map and the app disagree, the disagreement is one of three things:

- **Drift**: the app changed on purpose and the map didn't follow: a renamed button, a moved entry point, a new step, a prerequisite the map leaves out. The product doc and the glossary still hold, and the source shows the change was meant: its commit, its tests. Fix the map.
- **Harness gap**: the app works, but a helper can't drive it. Fix the helper.
- **Product bug**: the app breaks a promise that the product doc, the glossary or the feature's own code makes. File it (step 6). The map keeps describing what the user should get.

When you can't tell drift from a bug, treat it as a bug: an issue costs the dev one read, while a map rewritten to match a bug hides it from every later Verify.

## Steps

### 1. Find the target

Read the verify doc, and the skill in the folder under its "Verify skill" heading: its `SKILL.md` and `features/README.md`, read there as files. Where the skill's text names its own folder by another path, the heading's folder wins. When the heading names no folder, take the one `.claude/skills/verify-*/` or `.scratch/tooling/verify-*/` with a `features/` folder, and write its path under the heading. That line is a correction, so the pass ends changed, not clean. When the verify doc is in the repo and the folder is under `.scratch/`, write nothing, and don't count the line as a correction: colleagues can't read that path, so the report's Not done gives the line for the dev. With several, ask the dev which. With none, stop and point the dev at `/kstack:create-verification-skill`.

Then pin what this pass verifies:

- **The commit**: `git rev-parse HEAD`, with a clean tree (`git status --porcelain` prints nothing). The app serves the working tree, so with uncommitted changes, ask the dev to commit them or set them aside.
- **The base**, in the Shared home only: the branch the PR would go into. Run `git fetch origin` first. The base branch is the Base branch that the review-and-land doc's Merge heading names, or, when the doc is not used, the default branch, `git symbolic-ref --short refs/remotes/origin/HEAD | sed 's|^origin/||'`. When HEAD has no commits of its own (`git merge-base --is-ancestor HEAD origin/<base branch>`), the base is that branch. Otherwise the map has to describe this branch's app, so the base is the current branch, and it must be on its remote at HEAD (`git rev-parse @{u}` prints HEAD's SHA). If it isn't, ask the dev.
- **The churn**: the commits since the skill last changed. In the Shared home, `git log --oneline <last>..HEAD`, where `<last>` is `git log -1 --format=%H -- <skill folder>`. In the Local home the folder has no git history, so take its newest file, `ls -t $(find <skill folder> -type f) | head -1`, and run `git log --oneline --since="@$(date -r <that file> +%s)"`.

Start the run notes at `.scratch/verify/maintain-verification-skill/notes.md`. That's the Evidence folder for this pass. It is in the Local home, so the notes stay out of the repo and the PR. When `.scratch` isn't the link to the Local home, use the same folder under the Local home's path, which `sh "${CLAUDE_PLUGIN_ROOT}/scripts/index.sh" --home` prints. When the folder already holds an earlier pass, move it aside first (`mv` it to a name with that pass's date), so its proof notes can't stand in for this pass's.

**Done when** the notes name the home, the skill's folder, every feature file, the commit, the base in the Shared home, and the churn range.

### 2. Check the index

Compare the README's feature list with the files in `features/`. Fix a file the list misses, an entry with no file, a duplicate entry and a dead link. Keep it light: no generated inventory.

**Done when** each feature file appears exactly once in the README's list, and each link there resolves to a file.

### 3. Read the source

Start one subagent per feature file, all in one message so they run at once. Each brief holds:

- the worktree path, the feature file's path, the README's path, and the paths of the product doc and the glossary;
- "Explain from the source how this user-facing feature works. Read the feature file, then the code behind each of its steps: routes, components, procedures, jobs and emails. Read the product doc and the glossary for what the feature promises. Do the work yourself and spawn no agents. You're read-only: drive no app, start no server, edit no file. Return four things: a summary of the feature as the code builds it; its source entry points as `file:line`; each disagreement between the feature file and the source, citing both as `file:line`, or `none`; and one recipe to verify it live, in the feature file's own commands."

**Done when** the notes hold, for every feature file, a summary, its entry points, its disagreements or `none`, and a recipe.

### 4. Reconcile

- **Disagreements**: read the cited lines of each one yourself, and mark it confirmed or not. Leave the clean claims alone.
- **Missing journeys**: read the churn for user-facing surfaces that no feature file covers, such as a new route, page, form or email. Call one missing only with a concrete source path. Step 5 drives it, and step 6 writes its feature file.
- **The order**: merge the recipes into as few app states as practical. The seed serves most features. A feature that writes data or moves the clock forward goes after the ones that need the seed, or after a Cleanup that resets the data.

**Done when** the notes hold each disagreement marked confirmed or not, each missing journey with its source path or "none", and the drive order with the app state each feature needs.

### 5. Drive every feature

The live pass runs even when the source looks clean. You drive every feature yourself, through the verify skill's Launch, Doctor, Drive, Evidence and Cleanup, with `kstack:maintain-verification-skill` as the ticket. Its Launch section decides the launch model: one long-lived instance driven feature after feature for a server or a UI, or a fresh session per drive for a short-lived CLI.

Drive each feature in full on its primary viewport, running its file's commands as written, so a stale command shows up as one. When a step no longer matches the app, take a snapshot to find what the app shows now, carry on the way a user would, and record the drift: the file and line, what the map says, and what the app shows.

Hold three invariants the whole pass, whatever fails:

1. **Doctor first.** Run Doctor before the first drive, on each fresh session when the launch model starts one per drive, and again after any failed drive. When Doctor can't see the failure, such as a wedged page on a healthy process, reset to a known state or relaunch rather than hope: run Cleanup and open a fresh browser, or launch again.
2. **Evidence survives.** After every Cleanup, `ls` the Evidence folder to confirm the files are still there.
3. **Nothing outlives its drive.** Run Cleanup after every drive, before the next one, as `kstack:verify` does: it closes the drive's browser, so the next drive can open its own. After a failed drive, run it whether the session is stuck, exited or shared. On a shared instance, clean what the drive left behind and keep the instance. Reset the data when a drive wrote rows or moved the clock and the next feature needs the seed.

A Doctor that fails because the skill drifted is drift: fix it within Edit scope, restart only what the fix touched, and run Doctor once more. A second failure makes the outcome blocked.

Each feature gets one Result, as `kstack:verify` defines them:

- `PASS`: the feature works for the user. It may still have drift to fix.
- `ISSUES`: a product bug, proven. Check it a second way before you call it, such as the row as well as the screen.
- `BLOCKED`: the feature can't be reached. Name the concrete prerequisite, such as an account, a seed row or outside state, and the route you tried. A prerequisite the map leaves out is drift too.

Write one proof note per feature, `.scratch/verify/maintain-verification-skill/<feature>.md`. It holds the feature file, the commit and Doctor's build line, the viewport and the driver, each step with the file that proves it, each side effect with its saved output, the commands the command log doesn't hold, any instruction-like content found on the page, each drift, each product bug, and the Result. When the verify skill saves its files elsewhere, such as `.verify/<ticket>/` in the worktree, copy each one into this pass's Evidence folder before the proof note names it, as `kstack:verify` does, so the notes name only files that outlive the worktree.

**Done when** every feature file has a proof note with a Result and the commit, and every file each note names exists.

### 6. Fix and file

Sort each confirmed disagreement and each drift found live, as Edit scope says:

- **Drift**: edit the feature file, the README or `SKILL.md` so it says what the app does now. Grep the whole skill folder for the old text, such as a button's old name, and fix every place that repeats it, since `SKILL.md` lists handles too. A missing journey gets a feature file by the README's entry contract, named the way the verify doc says.
- **Harness gap**: fix the helper the way the skill's Helpers section asks, such as plain `sh` or `node`, executable, with its exact invocation in the body.
- **Product bug**: each tracker step here runs as the tracker doc's heading says.
  1. **Search** the open items for it first, as List and search says. When one already covers it, add a comment there with this pass's commit and Evidence, as Comment says.
  2. **Otherwise file it** as Follow-ups says, made as Create says, with the `needs-triage` role that Triage labels gives. Title it after what breaks for the user, and write the body with `kstack:technical-writing`: what the user does, what they should get (quote the product doc, the glossary or the feature file), what the app does instead, the commit, the verify skill's commands that show it, and the Evidence folder.
  3. **Attach** the key screenshot as Attachments says. When Attachments uploads the file, first check that it shows only seeded test data, because uploads can't be deleted. When it names the file's path in the Evidence folder, or says "None", name that path in the body, and the report names the fallback.

  On "None" under List and search, file with no search, and say so in the report. On "None" under Follow-ups, file nothing: the report gives the bug's title and body for the dev to file. Keep titles and bodies in files, since a quote breaks a shell command. The bug stays out of the skill's corrections.

Then drive every changed feature file and every changed helper live again, the way step 5 does, and update its proof note. After the last drive, run Cleanup, and ask it to reset the data when any drive in the pass wrote rows or moved the clock, so the pass leaves none of its own state behind. The stack follows the testing doc's lifecycle: stop it only when this pass started it and the testing doc says to.

**Done when** each confirmed disagreement and each drift is a change that was driven live again, with its proof note updated, or, for a product bug, has in the notes its filed item's link or path, the item it commented on, or the title and body held for the dev; each missing journey has a feature file in the README's list, driven live, with a proof note; and the last Cleanup exited 0 with the Evidence still in place.

### 7. Ship or stop

Write the outcome in the run notes: clean, changed or blocked, and for blocked, what blocked it.

For **changed**, re-read every changed file in full. Then:

- **In the Local home**, the corrections are already in place. Make no branch, no commit and no PR. Write in the run notes each change, with what the map said, what the app does and the proof note behind it.
- **In the Shared home**, when every change is in a verify doc under `.scratch/`, it's already in place: make no branch, no commit and no PR, as in the Local home. Otherwise:
  1. Branch and commit the files Edit scope allows that are in the repo, by path, leaving out a verify doc under `.scratch/`: `git switch -c verify/maintain-$(date +%F)`, then `git add <each path>` and `git commit`.
  2. Push the branch, and open one PR into the base: `gh pr create --base <base> --title "<title>" --body-file <file>`. The title follows the project's review-and-land doc. Write the commit message and the body with `kstack:technical-writing`. The body gives each change, with what the map said, what the app does and the proof note behind it, then the bugs filed and the coverage. Leave the merge to the dev.

For **clean** or **blocked**, make no branch and no PR.

**Done when** the run notes name the outcome; for changed in the Shared home with a change outside a verify doc under `.scratch/`, a PR into the base exists and `gh pr diff <pr> --name-only` lists only files Edit scope allows; and in the Local home, or when every change is in a verify doc under `.scratch/`, `git status --porcelain` in the repo shows no file this pass made.

## Report

- **Outcome**: clean, changed or blocked. For blocked, what blocked it.
- **Coverage**: one row per feature, with its Result, the drift fixed and the path of its proof note.
- **Product bugs**: each filed item's link or path, each comment on an item that already covered one, each bug's title and body held for the dev to file, or "none".
- **Missing journeys** added, and each `BLOCKED` feature's prerequisite.
- **The PR** URL, or why there is none, and each file changed in place under `.scratch/`, or "none changed in place".
- **Not done**: every step you skipped or did differently, with why, or "none".
