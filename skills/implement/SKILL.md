---
name: implement
description: "Run one whole Checkpoint from a ticket, from claim to close. Use when asked to implement, build or pick up a ticket or issue, or when kstack:effort starts a Checkpoint."
argument-hint: "<ticket> [stop after commit]"
---

# Implement

A **Checkpoint** is one ticket's pass on the Effort branch: Implement, Review, light Verify, push, close the ticket. This skill runs all of it from a ticket reference. With "stop after commit" in the prompt it runs the Implement Stage alone, for a spike: steps 1 and 2, then the report.

**The Effort** is the ticket's parent spec issue, or the ticket itself when it has no parent. **The Effort branch** is the branch its PR comes from.

## Read first

Find each Project doc by its name, as `${CLAUDE_PLUGIN_ROOT}/references/project-docs.md` says. Read these before step 1, and follow them over anything general here:

- the code rules;
- the testing doc: the test layers, the loop's commands, the full check, and how the stack starts and reports healthy;
- the tracker doc: how to read, assign, comment on and close an issue;
- the review-and-land doc's risk list, for the flags in step 7.

## Who started you

Your prompt says when `kstack:effort` started you. Otherwise the dev did.

- **The dev**: a gate is a question in this session. Ask it, and wait for the answer.
- **`kstack:effort`**: you run as your own top-level session, so your subagents work. A gate is asked through the Runner the prompt names. Under Orca, it's an `orchestration ask`, as your worker preamble says, and the answer comes back to this session. Under `claude -p`, post the question as a ticket comment that starts `**Gate: <kind>**`, and exit; the dev's answer resumes this session. A ticket that still fails light Verify or the full check after 2 fix rounds parks instead of asking (see Parking).
- **`kstack:effort --unattended`**: nobody answers, so no gate waits. Every gate parks the ticket, except a new seam, which `tdd` decides and logs. That includes a seam the ticket lacks for a behaviour it asks for: it's a new seam, not an agent-ready gap. A tool call that's denied is a gate too: park it as "needed permission for <the call>", and leave the action untried.
- **Sub-branch mode**: the prompt names the Effort branch, and you run on a sub-branch off it, in your own worktree with its own stack slot. Steps 6 and 7 change, as they say.

### Gates

A **gate** is a stop for the dev. There are three kinds:

- **Irreversible**: before any action `git revert` can't undo. Force-push, rewriting pushed history, a deploy, deleting data outside the local stack, changing or exposing a secret, messaging anyone outside the team, and the contract step of a migration. Stop before the action, name it with its exact target (the refs and SHAs it rewrites, or the deployment, rows or people it reaches), and wait. On a branch others push to, say what happens to commits that land before you act, such as "drop `<sha>`, keep everything after it". The answer approves that action on that target, and whatever the question said happens to later commits. Anything else by the time you act is a new gate, even a safer action.
- **New seam**: `tdd` asks it, as its "A new seam waits for the dev" says.
- **Blocked**: a cause outside the ticket stops the work, such as a stack that won't start for a reason the ticket didn't make, or light Verify `BLOCKED` on one.

Everything else is reversible, so go ahead without asking. Risky areas such as auth, tenancy, payments and migrations are **flags**: build them, and raise each in the closing comment for the PR.

### Parking

A parked ticket gets the `parked` label (`gh label create parked` if the repo has none), is unassigned, and gets one comment:

```markdown
**Parked: <gate>**

<what happened, with Evidence pointers: SHA, file:line, a `.verify/` path, with each log it cites copied there first>

**Question:** <what the run needs from the dev>

1. <option> ← the run would take this one
2. <option>

Resume: `/kstack:effort #<effort>`
```

Move your commits off the Effort branch, so the next ticket doesn't build on unreviewed work: `git branch parked/<ticket> && git push -u origin parked/<ticket>`, then `git reset --hard <base>`. In sub-branch mode, push the sub-branch instead. Name the branch and its last SHA in the comment, then report and end the session.

### The trail

A **Parked** or **Seam decided unattended** comment stays as posted: never edit or delete it. When something in it turns out wrong, post a new comment on the same issue that starts `**Supersedes:` with the link of the one it corrects, and say what changes. When that changes the question or options of a park that still has the `parked` label and no answer, post a new **Parked** comment instead, complete, with that link under its first line: it is the latest park, so only an answer after it counts.

### Sent back

In sub-branch mode, `kstack:effort` sends a ticket back when merging your sub-branch conflicts, makes the full check red, or leaves a stack that won't start. Its `**Sent back**` comment on the ticket says which. The same session, or a fresh one whose prompt links the comment, does this in place of steps 1 to 5:

1. Read the comment. Abort a merge a dead session left in progress (`git merge --abort`), be on the sub-branch with a clean tree, and start the worktree's stack as step 1's item 5 does: it was stopped. When the comment reports the stack, leave that to item 2.
2. Step 6's items 2 and 3: merge the Effort branch's tip in, resolve any conflict and check. When the comment reports the stack, start yours on the merge before the check, seed included, since the check alone doesn't show it. A stack the merged code stops is fixed as a red check is, within the same 2 rounds. Run the check even on an unchanged HEAD: the last green one didn't see what the comment reports. A failure in the comment is this ticket's to fix, whichever file it shows in, and nothing else is. No failure left after the merge is an answer too: say so in the closing comment.
3. When the fix or the resolved conflict changes what the Verify: line proves, light Verify again, with the commit of the last closing comment as its base. Then step 6's item 4, the push.
4. Always step 7's closing comment again, as one new comment that covers only what changed since the last one. `kstack:effort` reads it as your report.

## Scope

Build what the ticket asks and nothing beside it. Anything you notice outside the ticket, such as a bug, a stale doc or a cleanup, gets written down instead of fixed: a comment on this ticket when it bears on it, or else a new issue labelled `needs-triage` (`gh issue create --label needs-triage`). The closing comment links each one. The file you're editing may be the one with the bug; the edit still stays inside the ticket.

## Subagents

You keep the claim, git, the `tdd` loop and every commit. Two subagents do the reading and the checking:

- **Brief subagent**, in step 1. Its prompt holds the ticket number, the repo path and this brief: "Read the ticket's parent spec, and the closing comment of each closed issue that blocked it. Explore the code around the ticket's seams with `kstack:how`: the modules, their tests, the callers. Then check the ticket against `kstack:agent-ready` (`${CLAUDE_PLUGIN_ROOT}/skills/agent-ready/SKILL.md`, its Checking an issue). A seam marked `(new, approval at Implement)` is no gap: list it as a new seam. <Unattended only:> So is a seam the ticket lacks for a behaviour it asks for. Return under 60 lines: the agent-ready verdict with one line per gap, what the spec and the blockers' closing comments say this ticket must fit, and the files and tests around each seam with what they do. Edit nothing."
- **Check subagent**, wherever a step runs the full check. Its prompt: "In <worktree>, run <the full check command> on HEAD (<sha>). Edit nothing. When it stops at its first failing task, run it again so that every task runs. Return `green on <sha>` with the summary line, or each failure: the task, the file:line and the error, verbatim."

Read the ticket yourself, in full; the brief doesn't replace it. When you are a subagent yourself and have no Agent tool, do both jobs inline.

## Steps

### 1. Preflight

In this order, every time, even when you can already see a later item will stop. The claim comes first so no second session starts on the ticket while this one checks it, and the claim and its release leave the attempt on the ticket's history. A stop here comes before any edit and names why. It's a gate, parked when unattended, except at item 1: someone else's claim is theirs, so report it and leave the ticket as it is.

1. **Claim.** Read the ticket in full, as the tracker doc says: body, comments, labels, assignee, parent. Assigned to someone else: stop, naming who holds it. Unassigned: assign it to yourself (`gh issue edit <n> --add-assignee @me`). Already yours: this resumes an interrupted Checkpoint. State the ticket's title in the chat.
2. **Agent-ready.** Start the brief subagent and wait for it. With a gap, name each one and who closes it, then stop: as a gate, or parked when unattended.
3. **Clean tree.** `git status --porcelain` must print nothing. Otherwise stop, listing the files: they're someone's work, and they would leak into this ticket's commits.
4. **Branch.** In sub-branch mode, stay on the sub-branch: fetch, the base is `git merge-base HEAD origin/<effort branch>`, and of the list below only Parked before applies. Otherwise be on the Effort branch: on the default branch, check it out, or create it as `<effort>-<slug of the Effort's title>`. On another branch, that branch is the Effort's, unless it plainly belongs to another Effort: its PR closes another issue, or its name starts with another issue's number. Then stop, naming the branch and that issue. Then:
   - **Fresh**: fetch, and when the default branch has moved past the merge base, merge it in (`git merge origin/<default>`), resolving any conflict in the merge commit. Merge, never rebase. HEAD now is **the base**: the last Checkpoint, which Review and light Verify start from.
   - **Resuming** a Checkpoint that's already yours: the base is where this ticket's work starts: `@{u}` when the branch has an upstream, else the merge base with the default branch (`git merge-base HEAD origin/<default>`). A spike's commits are this kind of resume. Skip the merge, so the diff from the base stays this ticket's.
   - **Parked before**: when a `parked/<ticket>` branch exists, record the base first, then merge that branch in, so Review covers its commits.
5. **Stack.** Start the worktree's stack with the testing doc's command, as a background process, and wait until it reports healthy. Leave other worktrees' stacks as they are. When it won't come up for a cause outside the ticket, that's a Blocked gate.

On a stop at 2 or 3, release a claim you made at 1: `gh issue edit <n> --remove-assignee @me`, then read the assignees back. The stop report says the ticket is unassigned only once that read shows it.

**Done when** the ticket is assigned to you, the brief says `agent-ready`, the tree is clean, the base SHA is in the chat, and the stack is healthy; or the run stopped, saying at which item and why, with a claim it made at 1 read back as released.

### 2. Build

Pick the path by the ticket. Commit after each green cycle, staging files by path, with a message that says what the cycle made true. Never rewrite pushed history.

- **A feature**: call the Skill tool with `kstack:tdd`, at the ticket's seams. A seam marked `(new, approval at Implement)`, or one the brief subagent listed as new, is a new seam: `tdd` asks for it, or decides it when unattended. In the loop, run the single test file and the package's typecheck, as the testing doc says.
- **`Seams: none`**: skip `kstack:tdd`. Make the change and commit it.
- **A bug**, where the ticket says the system does something wrong that it should already do right: call the Skill tool with `kstack:diagnosing-bugs` in place of `tdd`. Its Exit brings you back here for step 3.
- **A refactor**, where the ticket changes structure and keeps behaviour: read [refactoring.md](refactoring.md) and follow it in place of `tdd`.
- **An upgrade**: read `${CLAUDE_PLUGIN_ROOT}/references/dependency-upgrades.md` and the project's dependencies doc. Each dependency or release family is one commit: read its changelog across the versions, bump it in its one pin, fix what goes red, run the full check, commit. A major also loads `kstack:source-driven-development` for its migration guide.

Load, as the work reaches it:

- `kstack:deprecation-and-migration` before the ticket writes a migration or touches an API contract: it adds, renames, removes or retypes a procedure, an input field or an output field. An additive change counts, because this skill is what proves it additive. When the ticket's Key interfaces names a procedure or a field, load it before the first cycle;
- `kstack:observability-and-instrumentation` when it adds logs, metrics, traces or alerts;
- `kstack:security-and-hardening` when it touches auth, tenancy, input at a boundary, secrets, uploads or dependencies;
- `kstack:source-driven-development` when it writes against a library that's new to the project or changed version.

With "stop after commit", go to the report after this step.

**Done when** every acceptance criterion has a commit that made it true, the chat lists each skill in the Load list as loaded, or names the trigger the ticket didn't meet, `git status --porcelain` is empty, and `git log --oneline <base>..HEAD` is in the chat.

### 3. Check

Run the check subagent. On failures, fix them in a new commit and run it again. After 2 fix rounds still red, it's a gate when the dev started you, and a park under `kstack:effort`, as light Verify's is. A red check in step 6 is fixed the same way, within the same bound.

**Done when** the check subagent returned `green on <HEAD>`.

### 4. Review

Call the Skill tool with `kstack:code-review`, passing the base and the ticket: `<base> #<ticket>`. Keep its report: Consider and Noted go into the closing comment.

**Done when** the report is in the chat, with its full check green after its last fix commit.

### 5. Light Verify

Call the Skill tool with `kstack:verify`, passing `light <ticket> base <base> hand-back`. A ticket with `Verify: none` has nothing to prove: note that, and go to step 6.

- **`PASS`**: go on.
- **`ISSUES`**: back to step 2 for the defects, in this session. Then step 3, step 4 with the commit light Verify ran on as its base, and light Verify again. After 2 fix rounds still `ISSUES`, it's a gate when the dev started you, and a park under `kstack:effort`.
- **`BLOCKED`**: a cause inside the ticket, such as seed data it should have added, gets fixed like `ISSUES`. A cause outside it is a Blocked gate.

**Done when** light Verify reported `PASS`, with the Evidence folder and the files to attach; or the ticket says `Verify: none`.

### 6. Push

1. **CI on the last push.** Outside sub-branch mode, when the Effort already has a draft PR, read its checks (`gh pr checks <effort-branch>`): they ran on the previous push. A red check is fixed in this Checkpoint, in a new commit, before the ticket closes, as the Hands-on Flow says; this is the one fix outside the ticket that Scope allows. A check still running doesn't wait.
2. **Sub-branch mode**: merge the Effort branch's tip in (`git fetch && git merge origin/<effort-branch>`), and resolve any conflict.
3. Run the check subagent again, on HEAD. When the last green check already ran on this exact HEAD, such as Review's, that run counts: name its SHA.
4. Push: `git push -u origin <branch>` the first time, `git push` after.
5. **CI on this push.** Outside sub-branch mode, read the Effort PR's `mergeable` (`gh pr view <effort-branch> --json mergeable`; `UNKNOWN` is still computing, so read it again). On `CONFLICTING`, GitHub starts no `pull_request` check for the pushed SHA, so this push has no CI: merge the default branch in as preflight's Fresh does, resolving the conflict in the merge commit, run the check subagent on it, and push again.

**Done when** no check on the Effort's PR was red on the previous push, or its fix is in; `git rev-parse @{u}` matches HEAD; the last check was green on that SHA; and the Effort's PR isn't `CONFLICTING`.

### 7. Close

Write the closing comment to a temp file, with `kstack:technical-writing`, and post it with each file light Verify handed back: `gh issue comment <ticket> --body-file <file> --attach <file> …`. Post it once: uploads can't be deleted.

```markdown
## Checkpoint

**Light Verify:** `PASS` on `<sha>`: <the Verify: line>. Evidence in `.verify/<ticket>/`. (Or: none, with the ticket's reason.)

### Commits

- <sha> <subject>

### Flags

- <each risk-list item the diff touches, with the file>, or "none"

### Contract steps

- <each later contract step this ticket leaves, such as a column to drop>, or "none"

### Consider

- <each Consider finding from Review, with its location>, or "none"

### Noted

- <each Noted finding>, or "none"

### Outside the ticket

- <each comment or issue from Scope, linked>, or "none"

### Not done

- <each step skipped or done differently, with why>, or "none"
```

Add `### Seams decided unattended` after Flags when `tdd` decided one, and `### Refactor` after Light Verify with [refactoring.md](refactoring.md)'s report on a refactor. Write the commits with full SHAs, so GitHub links them.

Then close the ticket: `gh issue close <ticket>`. Closing clears its `blocked_by` edges, so the next ticket reaches the frontier. In sub-branch mode, leave it open: `kstack:effort` closes it once it has merged your sub-branch.

Then, except in sub-branch mode, call the Skill tool with `kstack:pr`, passing `draft #<effort>`. On the Effort's first push it opens the draft PR; after that it ticks this ticket in the PR's list.

**Done when** `gh issue view <ticket> --comments` shows the comment with its uploads, the ticket is closed (open in sub-branch mode), and, outside sub-branch mode, `gh pr view <effort-branch> --json isDraft,body` shows the draft PR with this ticket ticked.

## Report

- The ticket and its path through step 2: feature, no seams, bug, refactor or upgrade.
- The base, and the commits since it.
- Each check's result, with its SHA.
- Review's buckets, light Verify's Result, the PR and the closing comment's URL.
- Each issue or comment from Scope.
- Any gate, with what it waits on, or the park's comment URL, and the URL of each `**Supersedes:` comment.
- **Not done**: every step skipped or done differently, with why. A spike lists steps 3 to 7.
