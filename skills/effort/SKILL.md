---
name: effort
description: "Run one whole Effort from an idea or an issue: Scope, one go-ahead, a fresh session per ticket, then the tail to a healthy deploy. --unattended runs a queue of approved Efforts that parks instead of asking."
argument-hint: "<idea | effort> | --unattended <effort …>"
disable-model-invocation: true
---

# Effort

You are the **orchestrator** of one Effort. You own the Effort, never the code: you route the work, start each Checkpoint as a child session, merge what the children push, and run the tail. Every line of code comes from a child or from `kstack:ship`.

## Terms

- **The Effort**: one branch and one PR. It's a spec with its tickets as children, or a single issue when Spec was skipped.
- **Ids**: `<effort>` and `<ticket>` are ids as the tracker doc's Create returns them, such as `12` on GitHub Issues or `k12` on local files. Commands, branch names and paths take them as they are, so drop a leading `#` from an id you're handed, such as `#12` from an older park's Resume line; text on GitHub Issues writes `#12`, so GitHub links it.
- **Tickets**: the Effort's children, as the tracker doc's Children says. A single-issue Effort is its own only ticket.
- **The Effort branch**: the branch its PR comes from, named as the review-and-land doc's PR line "Branch name" says: by default `<id>-<short-name>`, the Effort's id and a slug of its title, and a pattern such as `feature/PROJ-123-<id>-<short-name>` keeps its other parts as written. A title can change between runs, so the branch is found by the id, as Baseline says. **The base branch**: the review-and-land doc's Merge line "Base branch", by default the repo's default branch. **The Effort worktree**: the one this session runs in.
- **A Checkpoint**: one ticket's pass, run by `/kstack:implement` in a **child** session started through the Runner.
- **The frontier**: the open tickets nobody holds, with no open blocker and no `parked` mark. `state.sh` prints them as `frontier`.
- **Dropped**: a ticket closed as dropped, as the tracker doc's Close says, such as not planned or a duplicate on GitHub Issues. It isn't finished, and none of its work is expected. **The Effort is closed under the run** when `state.sh` prints it `effort-dropped` while a ticket isn't `dropped`. The run is then **stopping**.
- **A slot**: one running stack. A child worktree holds one while its ticket is `started` or `asking`, a live session is in it, or its stack is up, and the Effort worktree holds one while its stack is up. Together they stay within the **cap**, the parallel cap the testing doc sets.
- **The Runner**: how a child starts and how you hear it end. Read [runners.md](runners.md) before you start the first child.
- **A push notification**: the `PushNotification` tool, one line under 200 characters that leads with what the dev acts on. Send one whenever the run waits on the dev, and at no other time.

## Read first

Find each Project doc by its name, as `${CLAUDE_PLUGIN_ROOT}/references/project-docs.md` says. Read these before step 1, and follow them over anything general here:

- the tracker doc: its operations Read, Edit, Children, Blocking, Claim, Comment, Close, Triage labels, Effort state, PR link, Shareable link, and List and search. Each step below names the operation it runs: run it as the doc's heading says. On "None" under an optional heading, use the fallback the step gives, and name it in the report;
- the testing doc: the full check, how the stack starts and stops, and the cap, as its Local stack's "Parallel cap" line;
- the review-and-land doc: its PR line "Branch name" and its Merge line "Base branch".

Run every project command, such as the full check or a stack's start, as `${CLAUDE_PLUGIN_ROOT}/references/project-commands.md` says.

**Unattended**: with `--unattended` in your prompt, read [unattended.md](unattended.md) before anything else. It says which role you have, and its rules win where they differ from the steps below.

## State

The tracker and the pushed branches are the whole state, so a rerun of `/kstack:effort <effort>` picks up where the last run stopped. Keep nothing anywhere else, apart from **the baseline file**, `${TMPDIR:-/tmp/}kstack-effort-<effort>/baseline-<$CLAUDE_CODE_SESSION_ID>.txt`, a copy for this run's Report that no pass reads. Read the state with the command the tracker doc's Effort state gives, in the Effort worktree, with each script it names at `${CLAUDE_SKILL_DIR}/scripts/<script>`: `state.sh <effort> <effort branch>` for GitHub Issues, and `state-local.sh <effort> <effort branch>` handing its JSON to `state.sh` for local files. Below, `state.sh <effort> <effort branch>` stands for that command.

It prints one state per ticket, from the last of the run's comments on it and from what's pushed; step 5's table says what each state needs. Without the branch, it reads the tracker alone. Whether a session is alive is the Runner's to say (runners.md). When Effort state says "None", read each ticket by hand, as Read and Children say, and give it the state `${CLAUDE_SKILL_DIR}/scripts/state.jq` would: the last of the run's markers on it, defined at the top of that file, beside its state, its claim, its blockers and its `parked` mark. Name the fallback in the report.

`origin/<effort branch>` is the Effort, and the draft PR from it shows the progress. Apart from Baseline's merge of the base branch, work reaches it only after a green full check: a child's push, or a merge back's.

The run's comments on a ticket open with fixed words, because the script reads them. Post one **started** comment each time a session takes the ticket, whether it's the first, a fresh one after a crash, or the same one after a send back. Under `claude -p`, post it before the launch; under Orca, right after it, since it names the dispatch:

```markdown
**Checkpoint started** by `kstack:effort` for <effort>.

- Runner: <Orca | claude -p>
- Session: <the id runners.md names>
- Worktree: <path>, on `<branch>`
- To step in: <runners.md's "to step in" for this Runner>
```

## Steps

Before step 1, make the baseline file's folder and empty the file (`mkdir -p` the folder, then `: > <file>`): it is this session's, and an earlier run in it is over.

### 1. Route

Route on the artifact you're handed. The kind of work was already routed by `kstack:scope` and `kstack:implement`.

| Handed in | Route | Go-ahead |
|---|---|---|
| Text, not an issue reference: an **idea** | Step 3.2's clean-tree check, then call the Skill tool with `kstack:scope`, passing `--effort <idea>` | Asked at step 2 |
| An issue with children, as Children says (or items whose body says `Part of <it>`, found as List and search says) | A **spec with tickets**: step 3, then step 5 | Already given |
| An issue with a How we'll verify section and no children | A **spec**: step 3, then step 4 | Already given |
| An issue with the `ready-for-agent` role, as Triage labels says, or a bug report in `kstack:agent-ready`'s shape | **One issue**: step 3, then step 5 with it as the only ticket | Already given |
| Any other issue | An idea carried by an issue: as an idea, passing `--effort <n>` | Asked at step 2 |

`kstack:scope` routes an idea on: a spec through `to-spec`, or one agent-ready issue. After the go-ahead, that artifact goes on as its row says: a spec to step 3, then step 4; one issue to step 3, then step 5. When it reports the idea **foggy**, stop: relay its destination and open decisions, and tell the dev to run `/kstack:wayfinder` with them, since a map takes many sessions with the dev. With two or more capabilities, this run carries the first and the report lists the rest, each for its own `/kstack:effort`.

Scope may leave glossary or ADR drafts in the working tree. Its artifact carries each one as an acceptance criterion with the entry's text. Check the text is there, then `git restore` the edited files and `git clean -f -- <path>` the new ones, such as a new ADR, so the tree is clean for the children.

**Done when** the chat names the route and the Effort issue; or, for a foggy idea, the wayfinder hand-off is in the chat and the run has stopped.

### 2. Go-ahead

Only for an Effort `kstack:scope` wrote in this run. Ask once, in the chat, about the Effort issue:

> Spec written: <link>. Run it?

For a single issue, "Issue written: <link>. Run it?". Under it, in a few lines: the restate's Outcome, each How we'll verify line (or the Verify: line), and each seam marked new, since the yes approves them.

Only an **unhedged yes** counts: "yes", "go", "run it". "Looks fine I guess", "sure, but…", a question or silence is not a yes: answer it, or put the open call to the dev as two options. A correction gets edited into the issue, as the tracker doc's Edit says; then show what changed and ask again. After the yes the dev can walk away.

**Done when** the dev's unhedged yes follows the question for the issue as it now reads, or the Effort was handed in.

### 3. Baseline

1. **Alone.** No other orchestrator may still run this Effort, as runners.md says. Two would each merge, close and start Checkpoints. With one, stop and ask the dev which keeps the Effort; the other stands down. Then run `state.sh <effort>`. Each time Baseline runs `state.sh`, write its output, as it printed, to the baseline file, so a stop inside Baseline leaves it too. When a ticket's live session works in this worktree, its child owns the files and git, so skip 2 and 3. When every ticket is `dropped`, skip 2, 3 and 4 and go to step 5, where rows 2 and 9 end it: create nothing. When the Effort is closed under the run, ask the dev, unless an answer since the close, read as Resume reads one, settles it: reopen the Effort, or drop all of it. Post a chat answer on the Effort issue, as Comment says. With an answer, do it, as Close says: reopen the Effort, or close every ticket as dropped, reopening a done one first. Then run `state.sh` again and go on from it.
2. **Clean tree.** On a detached HEAD, a merge back died there. Abort a merge in progress (`git merge --abort`); one that was made is dropped by 3's checkout, and step 5 makes it again. Then `git status --porcelain` must print nothing. Otherwise stop and list the files: they're someone's work, and they would leak into the Effort's commits. For an idea, check this before `kstack:scope` runs.
3. **The Effort branch.** Fetch. Find it by the id: make a glob from the Branch name pattern, with the Effort's id in place of `<id>` and `*` in place of every other `<…>` part, such as `feature/PROJ-123-k12-*` or, by default, `k12-*`. Then `git for-each-ref --format='%(refname:short)' 'refs/heads/<glob>' 'refs/remotes/origin/<glob>'` lists it, locally or on the remote, and prints a remote one as `origin/<branch>`. A sub-branch, `<effort branch>--<ticket>`, isn't it. Check it out when it exists, and fast-forward it to `origin/<branch>`. When it's ahead instead, `git log --oneline --no-merges origin/<branch>..HEAD ^origin/<base branch>` tells whose commits those are. With any listed, they're a Checkpoint's that died here, and no check has passed on them: skip the rest of this item, so its next child finds them unpushed. With none, a Baseline died before its push: go on. Two different names stop the run, naming both. With none, create it from `origin/<base branch>`, named by the pattern, with no upstream (`git checkout --no-track -b <branch> origin/<base branch>`). When `origin/<base branch>` has moved past the merge base, merge it in (`git merge origin/<base branch>`), so the children don't each merge it and collide, such as on a migration number. A conflict stops the run for the dev. Push it (`git push -u origin <branch>`), so child worktrees can start from it.
4. **Resume.** Run `state.sh <effort> <effort branch>`. Step 5's table takes every ticket from there, whichever run started it; a live child an earlier run started is waited for as runners.md says. A `claimed` ticket may be a child whose run died before posting its started comment. Look for it as runners.md says: with one found, live or gone, post that comment. With none, it's the dev's own. Then, in the baseline file, add a line under each `started` ticket that says live or gone, and again after any later `state.sh` rewrite.

   Then the parks, the Effort's and each ticket's; a single-issue Effort's is one park, handled once as the Effort's. The **answer** is a comment after its latest `**Parked:` comment that the run didn't post: `state.sh` prints `answered` with each one's link. The dev and the run may post as the same login, so it tells them apart by the opening. Read them: a comment that only adds to the park is no answer, and the latest answer wins. With an answer, clear the `parked` mark, as Triage labels says, and post one comment, as Comment says:

   ```markdown
   **Resumed** by `kstack:effort` for <effort>, in session `<$CLAUDE_CODE_SESSION_ID>`<, Orca dispatch `<id>` under Orca>.

   Answer: <the answer comment's link>
   ```

   A resumed ticket goes back on the frontier, and its child's prompt names the answer. A resumed Effort goes on from the step it parked at, following the answer. An Effort parked as "tickets parked" resumes once any of its tickets does. A park with no answer stays as it is, with nothing new posted. A dev running `/kstack:effort` attended on a parked Effort is here: put its question to them in the chat, post their answer on the Effort as a comment, then resume it as above.

**Done when** every ticket is `dropped`; or the tree is clean and HEAD is the Effort branch, not detached, with `@{u}` set, or a live child holds both; and, whichever way Baseline ended once its first `state.sh` ran, the baseline file holds its last output, with a line under each `started` ticket that says live or gone.

### 4. Tickets

Only for a spec with no tickets. Call the Skill tool with `kstack:to-tickets`, passing `--effort <effort>`. It publishes without waiting, since the go-ahead was given on the spec.

**Done when** `to-tickets` reported its tickets, and the spec's children, read back as Children says, list them.

### 5. The run

A **reconcile loop**. What woke you (a report, a crash, a question, the dev's answer) only says to look; the state says what to do. You trust the ticket graph: `kstack:to-tickets`' collision edges already decided what may run together.

**A pass**: run `state.sh`, and check with the Runner, as runners.md says, which of the run's sessions are **live**: in each worktree `state.sh` names that still exists, whatever its ticket's state. Take the first row below that matches, do its action to the end, and pass again. When no row matches, end your turn: under both Runners you're woken when a child ends. Start nothing to poll, except the wait runners.md gives for a child an earlier run started. Whatever arrives in the middle of an action waits for the next pass. An action that left its ticket in the same state isn't repeated: put it to the dev, as a Blocked gate of the run's own.

Rows 2 to 7 take a ticket only once its session is gone. When a pass first shows a ticket of this run `closed`, `parked`, `answered` or `dropped`, print its **Checkpoint line**: `<ticket> <title>: light Verify <Result>, <n> commits <first sha>..<last sha>`, or `parked: <gate>` or `dropped` in place of the rest.

| | State | Action |
|---|---|---|
| 1 | A question you haven't put to the dev (`asking`, a child's question or "Blocked" escalation under Orca, or the Effort worktree holding files with no live session but yours in it, as Free says), or a dev's answer you haven't passed on | As Gates says |
| 2 | `parked`, `answered`, `closed` or `dropped`, with its child worktree's stack still up, or under Orca, in either worktree, its worker's release not yet asked for | In a child worktree, stop its stack. Under Orca, release its worker, by the newest started comment's dispatch. Keep the worktree; a `dropped` ticket's child worktree is named in the report. |
| 3 | `landed` | Finish |
| 4 | `closed-early`, with no gate open on it | Ask, as a gate of the run's own: carry on with it, or drop it. Carry on: reopen it, as Close says. Drop: reopen it, then close it as dropped. |
| 5 | `sent-back`, the run not stopping | Send back |
| 6 | `ready`, the Effort worktree free, and no gate of the run's own open | Merge back |
| 7 | `started`, the run not stopping | Start one fresh child on the same ticket and worktree. Gone again in this run: the run **stops**. |
| 8 | `frontier`, a free slot, the Effort worktree free, no ticket `ready`, `landed`, `sent-back` or `closed-early`, no gate open, the Effort not closed under the run, the run not stopping | Start a Checkpoint |
| 9 | Every ticket `closed` or `dropped`, the Effort not closed under the run, nothing live | With one `closed` or more: when `state.sh` says a `dropped` ticket's work is in the Effort branch, ask first, as a gate of the run's own, unless an answer on the Effort issue posted after that ticket closed settles it, the latest winning. Take the close time from Read. Where Read gives none, as on local files, the question names each dropped ticket whose work is in the branch and asks the answer to name each one. The answer you post names each one too. An answer counts only when it names that ticket and comes after that ticket's newest comment. The two ways: ship it with that work in, or the run **stops**, so the dev reverts it on the Effort branch and then answers "ship it" on the Effort issue, naming each dropped ticket when the question did. Unattended, an answer to revert parks the Effort again with the same question. Then tick any the PR's list lacks (`kstack:pr draft <effort> base <base branch>`), and step 6. With none, the Effort was **dropped**: stop the Effort worktree's stack if it's up. The run ends here, without step 6. Go to Report. |
| 10 | Nothing live, no gate open, and a ticket still open, `parked` or `answered` with the run not stopping, or the Effort closed under the run | The run **stops** |

- **Free**: no live session but yours works in the Effort worktree, no `started` or `asking` ticket's worktree is this one, and `git status --porcelain` there prints nothing. A child there owns the files and git: leave both alone until it ends. Files left with no live session but yours, such as a Checkpoint that parked with work in no commit, are a gate of the run's own: ask the dev, naming the worktree and the files.
- **Stops**: the rows that say "not stopping" are out, and the others carry on until nothing is live. Then send a push notification and report to the dev: what stopped it, and each park with its reference and question. The dev answers on the ticket, or on the Effort issue for a gate of the run's own, and runs `/kstack:effort <effort>` again. Where the tracker doc's Shareable link says "None", as on local files, the dev answers at the desk: give each park's file path, since no phone can open it.
- **A gate is open** from the question to the answer passed on. **The run's own** are the ones no child asked, such as a check that couldn't run.
- **No row** takes `theirs` (someone else's), `claimed` (held by the dev with no session of yours), `answered` (the next Resume takes it) or `blocked`. Name the first two in the report.

A session's last message is a claim: judge its ticket from the state, the ticket's comments and `git log` of the branch it pushed.

**Start a Checkpoint**:

- **In the Effort worktree**, when the frontier is one ticket and every other open ticket is `blocked`, `parked`, `answered`, `theirs` or `claimed`. The child works on the Effort branch, in this checkout.
- **In a child worktree**, in every other case, with `kstack:implement`'s sub-branch mode: a new worktree off `origin/<effort branch>`, with its own slot. Stop the Effort worktree's stack first, with the testing doc's command, when it's up.

Start it as runners.md says, with this prompt, and post its started comment. The next ticket always gets a fresh child.

```
/kstack:implement <ticket>

Started by kstack:effort for Effort <effort>. Runner: <Orca | claude -p>; a gate goes through it, as kstack:implement's Who started you says. Use subagents wherever kstack:implement does.
<In a child worktree only:> Sub-branch mode. The Effort branch is `<effort branch>`.
<After a park only:> The dev answered its park: <the answer's link>.
<A fresh child on a ticket state.sh shows as sent back:> Sent back: <the comment's link>. Do kstack:implement's Sent back.
<Unattended only:> the line unattended.md's Gates gives.
```

**Merge back** a `ready` ticket, in the Effort worktree. The merge is made on a detached HEAD, so the Effort branch never holds unchecked work and a merge back that dies leaves nothing to clean up.

1. Stop the child's stack, so its slot frees.
2. `git fetch`, `git checkout --detach origin/<effort branch>`, then `git merge --no-ff -m "Merge <ticket>'s sub-branch" origin/<sub-branch>`. Commits on the Effort branch that the run didn't make come along: name them in the report. On a conflict, go to 5.
3. Start the Effort worktree's stack, with its dependencies installed, and wait until it's healthy. Run the full check in a **check subagent**, in the foreground: "In <worktree>, run <the full check command> on HEAD (<sha>). Edit nothing. When it stops at its first failing task, run it again so that every task runs. Return `green on <sha>` with the summary line, or each failure: the task, the file:line and the error, verbatim."
4. **Green**: `git push origin HEAD:refs/heads/<effort branch>`. Rejected, because the branch moved: again from 2. Then `git checkout <effort branch>` and `git merge --ff-only origin/<effort branch>`. The ticket is `landed`.
5. **A conflict, or red**: after a conflict, note its files (`git diff --name-only --diff-filter=U`) and `git merge --abort`. Then `git checkout <effort branch>`, `git merge --ff-only origin/<effort branch>`, and post the comment below. The ticket is `sent-back`. Red includes a stack that won't start because of the merged code: its install, migration, seed or app fails. Any other check that couldn't run, such as a port another process holds, is neither: check the branch out, and ask it as a Blocked gate of the run's own.

   ```markdown
   **Sent back** by `kstack:effort`: <conflict in <files> | the full check is red | the stack won't start> merging `<sub-branch>` at <sha> into `<effort branch>` at <sha>.

   <red only: the check subagent's failures, or the stack's error, verbatim>
   ```
6. Whichever way it ended, stop the Effort worktree's stack if it's up.

**Finish** a ticket. Close a `landed` one that's open as done, as Close says, since its closing comment is already on it. Call the Skill tool with `kstack:pr`, passing `draft <effort> base <base branch>`, which opens the draft PR on the Effort's first push and ticks the ticket. A Checkpoint in the Effort worktree does both itself: run `kstack:pr` only when the PR's list lacks its tick. Last, free its worktree as runners.md says, only when `state.sh` calls it `child worktree` and doesn't say to keep it. Name one that stays in the report.

**Send back** a `sent-back` ticket. Stop the Effort worktree's stack if it's up: the child's takes a slot again. Then hand it to the child that made the branch, as runners.md's Back to the same child says, with "<ticket> was sent back: <the comment's link>. Do kstack:implement's Sent back." When that session can't be reached, start a fresh child in the same worktree. Post its started comment either way. When `state.sh` says it was sent back 3 times or more, park it instead: post `kstack:implement`'s Parking comment, which its The trail binds too, with the gate "still doesn't merge after 2 rounds", then release its claim, as Claim says, and set its `parked` mark, as Triage labels says. Its sub-branch is pushed already.

**Gates** are the stops `kstack:implement` already has: an irreversible action, a new seam, `BLOCKED` for a cause outside the ticket. Reversible work goes ahead without asking. At a gate:

1. Until it's answered, row 8 starts nothing. Running children finish theirs.
2. Send a push notification: "Effort <effort> waits on you: <ticket>, <the gate in a few words>."
3. Put the child's question to the dev in the chat, with the ticket's link and what it would change.
4. Post the answer on the ticket, as Comment says, in a comment that starts `**Answered**`. Then pass it to that child through the Runner, so the same session resumes, and go on with a pass. A gate of the run's own has no child: post its answer on the Effort issue, and go on as it says.

**A parked ticket back on the frontier**, once its mark is off, by Resume or by the dev: when its old child worktree exists and `git -C <path> status --porcelain` prints anything, its Checkpoint parked with work in no commit. Leave that worktree and the ticket as they are, and ask the dev, as a gate of the run's own, naming the worktree and the files. Otherwise, when its old child worktree exists, push its sub-branch as `parked/<ticket>` (`git push origin origin/<sub-branch>:refs/heads/parked/<ticket>`) and free that worktree as runners.md says. Then start the ticket like any other, in a new worktree under a new name such as `<ticket>-<slug>-2`. `kstack:implement`'s Parked before merges `parked/<ticket>` in after it records its base, so Review covers the parked commits.

**Done when** every ticket is closed or dropped, every sub-branch is merged and pushed but a dropped ticket's, the Effort branch's last full check is green on HEAD, and the draft PR's ticket list has every ticket ticked but a dropped one; or the run stopped for the dev, with each park and its link, or the failure that stopped it, in the chat; or every ticket is `dropped`.

### 6. The tail

Not for a dropped Effort. Call the Skill tool with `kstack:ship`, passing `<effort>`, in this session: the merge waits for the dev's yes, and a rollback for another. Send a push notification right before each of `kstack:ship`'s stops for the dev, the merge question included.

**Done when** `kstack:ship` has reported, with Land's record on the merged PR, or it stopped for the dev, saying where.

## Report

Whenever the run ends, whether at the tail's end, at a stop for the dev such as `kstack:ship`'s merge question or a park, or dropped, end your turn with the Report as your reply. Under Orca as a worker, send your `worker_done` first. A stop's question goes first, word for word, and the rest follows it:

- The Effort, its route, its PR.
- **State at Baseline**: the baseline file's text, word for word, or "not reached" when it's empty, as after a stop at Route, the go-ahead or Alone.
- Each Checkpoint line, in the order they ended.
- Each gate with its answer, and each park with its link and question.
- `kstack:ship`'s report: the merge SHA, the deploy and the smoke Results. Or, for a dropped Effort, that it was dropped, with the draft PR's link if there is one: closing the PR and the branch is the dev's call.
- Later Efforts `kstack:scope` listed, each with its `/kstack:effort` line.
- Commits on the Effort branch the run didn't make, or "none".
- Each worktree kept for a `dropped` ticket, with its path.
- **Not done**: every step skipped or done differently, with why, or "none".
