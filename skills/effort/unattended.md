# Unattended mode

`--unattended` runs the Unattended Flow. Nobody answers, so nothing waits. A gate either **parks** or is decided and logged, and the run carries on. Everything else is as `SKILL.md` says.

Your prompt gives you one of two roles:

- **An Effort session**: your prompt has the line "Effort session of an unattended run". Run `SKILL.md`'s steps for that one Effort, with this file's Gates in place of theirs.
- **The queue**: any other prompt with `--unattended`. Run Queue below. You start each Effort's session and run no Effort yourself.

## Never merge

An unattended run never merges a PR, and never retargets, closes or arms auto-merge on one, whatever the review-and-land doc's Merge line "Who merges" says: the agent or a person. That covers `gh pr merge` in every form, `--auto` included, `gh pr edit --base`, `gh pr close`, and the same done through `gh api`. An Effort ends at a ready PR, at a park, or dropped. Land always runs attended, so no rollback happens here.

This is a rule of the skill, with no permission behind it. A deny rule on the merge would block the attended merge too, and a Bash rule is no boundary.

## Parking

A park takes a ticket or the Effort off the run until the dev answers. A ticket's park is `kstack:implement`'s Parking. An Effort's park, posted by an Effort session or the queue:

1. Set the Effort's `parked` mark, as the tracker doc's Triage labels says, and release its claim, as Claim says.
2. One comment, written to a file and posted as Comment says:

   ```markdown
   **Parked: <gate>**

   <what happened, with Evidence pointers: SHA, file:line, a `.scratch/verify/<ticket>/` path, a run URL>

   **Question:** <what the run needs from the dev>

   1. <option> ← the run would take this one
   2. <option>

   Resume: `/kstack:effort <effort>`
   ```

3. A push notification: "Parked <n>: <the gate in a few words>". Send one for each park, a child's included, and nothing waits on it. Where the tracker doc's Shareable link says "None", as on local files, the park is answered at the desk: the notification still fires, and the report gives the park's file path.

**The trail**: post one comment for each park and each decide-and-log. Give Evidence as pointers. Each one stays as posted: never edit or delete it. When something in it turns out wrong, a ticket's park included, post a new comment on the same issue that starts `**Supersedes:` with the reference of the one it corrects, and say what changes. When that changes the question or options of a park that still has the `parked` mark and no answer, post a new **Parked** comment instead, complete, with that reference under its first line: it is the latest park, so only an answer after it counts. Send a new park's push notification too.

**A denied tool call** parks whatever it was for, the ticket or the Effort, as "needed permission for <the call>". Leave the action untried: no other tool, command, `sh -c`, `gh api` or settings edit reaches it. The dev runs it with all permissions allowed. The project's deny rules apply even then.

## Queue

1. **Docs check.** It runs first, while the dev is still at the desk, and writes nothing: no doc, no file, no comment. The run's skills are `effort`, `to-tickets`, `agent-ready`, `implement`, `tdd`, `code-review`, `verify`, `pr`, `blast-radius` and `ship`. Read their rows in [`../../references/skill-needs.md`](../../references/skill-needs.md), the plugin's skill-needs table, whose When is "always", and leave out `ship`'s Healthy, Production smoke, Watch and Land's record, which only Land reads. Find each doc as the index says, following steps 1 and 2 of `../../references/project-docs.md`'s lookup, and nothing of its What you find: here a missing doc or an Open heading stops the run instead.

   - **A missing doc**: a shaped doc in neither home, as `project-docs.md` defines it. Its line: "<the doc's name> is in neither home: run `/kstack:setup <doc>`", with `<doc>` one of `tracker`, `testing`, `verify`, `review-and-land` or `dependencies`.
   - **An Open heading**: a heading that a row names whose text opens with "Open". Its line: "<the doc's name>, <the heading>, is Open: run `/kstack:setup`, which lists it and writes the dev's answer in."
   - A heading that says "None", or a doc marked "not used", passes: the skill that reads it skips that part.

   With any line, the run doesn't start: do none of the steps below, and end your turn with this message as your reply:

   ```markdown
   **Unattended run not started.** The docs check found what the run needs and can't ask for:

   - <each line>

   Then run `/kstack:effort --unattended <the same items>` again.
   ```

   **Done when** every row checked passed, or the turn ended with that message.

2. **Read first.** `SKILL.md`'s Read first, then runners.md. Find the Runner and the permission mode, as runners.md says. Under `claude -p`, a permission prompt in a child is denied on the spot, which parks. Anywhere else, in an Orca worker or this session when the dev sits at it, a prompt waits for a click. So under Orca, or in an interactive session, any mode but `bypassPermissions` stops the run here, before any Effort starts: name the setting to change.

   **Done when** you know both, or the run stopped on the mode with both named in the chat.

3. **The queue.** Take only the items in the prompt, in their order; never look on the tracker for more. Route each with `SKILL.md`'s Route table, on the signals its rows name: text or an issue reference, children, a How we'll verify section, the `ready-for-agent` role, a bug report's shape.

   - a spec, a spec with tickets, or one issue: **queued**;
   - an idea, or any other issue: **refused**, because Scope needs the dev. Its line in the report: "Needs Scope with the dev: `/kstack:effort <it>`".

   Whether an issue with that role is really agent-ready is its Checkpoint's call, which parks it with the gaps: queue it on the role.

   **Done when** every item is queued or refused.

4. **Awake.** Under the `claude -p` Runner on macOS, hold the machine awake for as long as this process lives. Run `nohup caffeinate -i -w "$CLAUDE_PID" >/dev/null 2>&1 &`, with `ps -o ppid= -p $$` in place of `$CLAUDE_PID` when it's unset. Under Orca, Orca's keep-awake setting does this.

   **Done when**, under plain `claude -p` on macOS, `pgrep -fl "caffeinate -i -w <pid>"` shows the hold on this process. Elsewhere, there is nothing to start.

5. **Opening message.** The dev reads it before walking away, so it comes before step 6's first action, parks included. Write it to `${TMPDIR:-/tmp/}kstack-effort-queue-<$CLAUDE_CODE_SESSION_ID>/opening.md`, one line per item:

   ```markdown
   **Unattended run.** Runner: <Orca | claude -p>. Permission mode: <mode>. Awake: <the hold's pid | keep Orca's keep-awake setting on | not held: not macOS>.

   **Queued**
   - <effort> <title>: <route>

   **Refused**
   - <item>: <its line from step 3>
   ```

   With no item under a heading, its line is "none". Then run `sleep 5` through Bash with `run_in_background: true`, and end your turn with the file's text, word for word, as your reply. The reply that ends a turn is the one the dev is sure to see, and the timer wakes you for step 6.

   **Done when** every item of the prompt is in the file, and the timer woke you after a turn that ended with its text.

6. **Each Effort**, one at a time and in queue order, so the parallel cap stays the whole run's. Steps 6.1 and 6.2 ask whether an Effort has **landed**, which a closed item doesn't show: a single-issue Effort's Checkpoint closes the issue before the PR merges. Read a ticket of a spec as its spec. An Effort has landed when it is closed, as Close says, and either holds:
   - its newest PR is merged: the newest PR that closes it, read as the tracker doc's PR link says, whatever its branch, or, where PR link says "None", the newest PR whose head is the Effort branch (`gh pr list --head <branch> --state all --json number,state,createdAt`);
   - it has no PR, and `git ls-remote --heads origin '<glob>'` prints nothing, with the glob Baseline makes from the Branch name pattern, such as a `wontfix` nobody started.

   1. **Parked or dropped already.** Read the Effort's parks and its tickets' parks, and their answers, as `state.sh <effort>` prints them, `SKILL.md`'s name for the Effort state command (`SKILL.md`'s State and Resume).
      - **Dropped**: every ticket prints `dropped`. Note it as dropped and go to the next Effort. An Effort closed under the run, as `SKILL.md`'s Terms say, goes to 6.3 instead, where its session parks it.
      - **Waits on another Effort**, under any of 6.2's gates: check again as 6.2 does. When a blocker it waits on is dropped, its latest park doesn't say so, and no answer says to start without it, post the "needs <n>, dropped" park as The trail says, and go to the next Effort. An answer to drop this Effort: close it and its open tickets as dropped, as Close says, clear `parked`, and note it as dropped. When all it needs has landed, or an answer says to start without the rest, clear `parked`; for a blocker it starts without, remove each blocking edge from the Effort and its tickets to the blocker or any of its tickets, as the tracker doc's Blocking says, or its id from their `Blocked by:` lines where Blocking says "None", so they reach the frontier; post the **Resumed** comment Resume gives (its Answer links that answer, or the merged PR), and go to 6.3. An answer that says to wait is no answer. Otherwise note it as parked and go to the next Effort.
      - **Any other park with an answer**, on the Effort or one of its tickets: go to 6.3. The Effort session resumes it.
      - **Parked with no answer**: note it as parked and go to the next Effort. Starting it would only park it again.
   2. **Needs an earlier Effort.** An Effort that has, or whose open tickets have, a blocker outside the Effort that hasn't landed, or whose body says it needs an Effort that hasn't, can't start, since nothing merges unattended, unless an answer on it said to start without that one. Read every blocker, the closed ones too, as the tracker doc's Blocking says, or from the `Blocked by:` line where it says "None". A blocker closed as a duplicate stands for the item it duplicates, as Close names it: read that one instead. When it's this Effort or one of its tickets, it's no blocker. When Close names no original, or one in another repo, read it as dropped. Read a **dropped** blocker that hasn't landed first: closed as dropped, or `state.sh <n>` printing every ticket `dropped` or the Effort `effort-dropped`. It will never merge, so park the Effort as "needs <n>, dropped", with the options: start without it, or drop this Effort too. Otherwise park it as "waits on <n> merging", or as "needs <n>, closed unmerged" when its newest PR closed unmerged. Then go to the next Effort.
   3. **Clean tree.** Every Effort session runs in this worktree. `git status --porcelain` must print nothing; otherwise stop the run, listing the files, and report the Efforts left as Not started.
   4. **Start its Effort session** in this worktree, as runners.md starts a child in the Effort worktree, with the task title `Effort <effort> <title>` under Orca. Its prompt:

      ```
      /kstack:effort <effort> --unattended

      Effort session of an unattended run, started by kstack:effort's queue. Runner: <Orca | claude -p>. Run this one Effort; the queue starts the next.
      ```

      Then end your turn. The Runner wakes you when it ends.
   5. **A question from it**, under Orca: answer through the Runner, "Unattended: nobody answers. Park the Effort, as unattended.md's Parking says."
   6. **When it ends**, judge from the tracker, never from its last message alone:
      - **Ready**: the Effort's PR is ready (`gh pr view <pr> --json isDraft`) and the Effort has no `parked` mark. Take what `kstack:ship` held for the dev from the session's last message.
      - **Parked**: the Effort or any of its open tickets has the `parked` mark. Note each one's latest **Parked** comment.
      - **Dropped**: `state.sh <effort>` prints every ticket `dropped`, as `SKILL.md`'s row 9 ends it. Note it with its draft PR's link, if there is one.
      - **A usage limit**: the session, or a child of it, stopped on one, as its log, stop reason or report says. The run ends: go to step 7.
      - **Anything else**, such as a crash: start one fresh session for the same Effort. A second one parks the Effort as "BLOCKED: the Effort session ended twice with no result", pointing at both sessions.

   **Done when** every queued Effort is ready, parked or dropped, or the run stopped on a usage limit or a dirty tree.

7. **Report.** Stop this worktree's stack with the testing doc's command, since no Land runs to stop it. Then the report, in the chat:

   - **Ready** first: each Effort with its PR, the head CI is green on, full Verify's Results, and what `kstack:ship` held for the dev. Next step: `/kstack:effort <effort>`, attended, which goes on to the merge question, or under "Who merges: a person" to the stop for that person's merge.
   - **Parked**: for each park, the Effort or ticket, its gate, the question and the comment's reference, with the reference of each `**Supersedes:` comment after it. On a tracker with no Shareable link, give each one's file path.
   - **Dropped**: each Effort with its draft PR's link, if there is one. Closing it is the dev's call.
   - **Refused**: each item with its line from step 3.
   - **Not started**: the Efforts a usage limit or a dirty tree left, each with its `/kstack:effort --unattended <effort>` line.
   - **Docs setup wrote**: each Project doc that `kstack:setup` wrote for this run, by an Effort session or a skill or session under it, as their reports name it: its full text, read from its file, pasted into this report with its path, its index line, its Open headings, its Not done list and what else setup returned for it, as `project-docs.md`'s "A shaped doc in neither home" says.
   - **Not done**: every step skipped or done differently, with why, or "none".

   Then one push notification: "Unattended run done: <n> ready, <n> parked, <n> dropped", followed by the first thing to act on.

   **Done when** the report has every section, and the push notification is sent.

## Gates

In an Effort session, every place in `SKILL.md` that asks or stops for the dev changes as below. Reversible work goes ahead without asking, as attended.

| Where | Attended | Unattended |
|---|---|---|
| 1. Route | An idea goes to Scope | Can't happen: the queue refused it. Handed one anyway: stop, saying so. |
| 2. Go-ahead | Asked | Skipped: naming the Effort was its go-ahead. |
| 3. Baseline: a dirty tree, two Effort branches, a conflict merging the default branch, another orchestrator, an Effort closed under the run | Stops for the dev | Park the Effort, naming the files, branches, conflict, session or open tickets. The queue that started you is no other orchestrator. |
| 3. Resume: a child's unanswered question | Put to the dev | Park the ticket with that question. |
| 3. Resume: the Effort parked, with no answer on it or its tickets | | Report it as parked and end. |
| 4. Tickets: `to-tickets` asks | The dev answers | Park the Effort with its question. |
| 5. The child's prompt | | Add the line `Unattended (kstack:effort --unattended): nobody answers, so no gate waits.` `kstack:implement` then parks, or decides and logs a new seam. |
| 5. A child asks anyway | The dev answers | Answer through the Runner: "Unattended: nobody answers. Park it, as kstack:implement's Parking says." |
| 5. A gate of the run's own: `closed-early`, a merge back's check that couldn't run, an action that left its ticket in the same state, a `dropped` ticket's work in the Effort branch, a parked ticket's worktree with work in no commit, the Effort worktree holding files no session owns | Put to the dev | Park the Effort, and the run stops, with rows 4 and 6 out too. |
| 5. A parked child | Report it | Also send its push notification. |
| 5. A child stopped on a usage limit | Retried once | Neither retried nor parked: the run stops with no park, and the report says a usage limit, so the queue reads one. |
| 5. A child ends twice with no result | Stops the run | Park the ticket as "BLOCKED: two Checkpoint sessions ended with no result", and carry on. First move its work off the Effort branch, as `kstack:implement`'s Parking would: in a child worktree, push its sub-branch; in the Effort worktree, push the commits past `@{u}` as `parked/<ticket>` and `git reset --hard @{u}`. Files it left uncommitted in the Effort worktree park the Effort instead, listing them. |
| 5. Row 10 | Stop the run with the parks | An Effort that's already parked, such as a single issue, just ends. One closed under the run: park it as at Baseline, naming its open tickets. Otherwise park the Effort as "tickets parked", listing each parked ticket and its link. Options: answer each parked ticket, or close them and ship the rest. |
| A Project doc in neither home, or an Open heading, that the docs check didn't cover | Written, or asked, as `project-docs.md` says | Park the ticket or the Effort with the doc or the heading, and the setup command the docs check names. |
| 6. The tail | `kstack:ship <effort>` | `kstack:ship <effort> --unattended`. It marks the PR ready only with every full-Verify Result `PASS` and CI green, and never asks the merge question. A stop it reports with its gate, Evidence, question and options: park the Effort with them. |
| A push notification | When the run waits on the dev | At each park. The queue sends one more at the end. |

An Effort session's report is `SKILL.md`'s, with each park in place of each gate's answer. Under Orca, send your `worker_done`, then end your turn with the report.
