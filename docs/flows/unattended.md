# Unattended Flow

You type `/kstack:effort --unattended k12 k15 …` and walk away. The run works through the Efforts one at a time on your own machine, with the full local stack, and never waits for an answer. A gate that needs you is **parked**: the run leaves a comment, takes the ticket or the Effort out of the run, and carries on with the rest. Stages and terms: [`README.md`](README.md). Fixed rules and defaults: [`rules.md`](rules.md).

## Shape

The [One-command](one-command.md) shape, with four differences:

1. **No go-ahead in the run.** You name the Efforts in the command, and naming one is its go-ahead. The run takes only approved work (see Queue).
2. **A gate parks or decides. It never waits.** See Gates.
3. **It never merges.** An Effort ends at a ready PR that waits for the merge, at a park, or dropped when you closed all its tickets as not planned. Land always runs attended, so a rollback never happens unattended.
4. **A queue.** One run takes several Efforts, one after another, each in a fresh orchestrator session.

```mermaid
flowchart LR
  Start["/kstack:effort --unattended k12 k15"] --> Check{Docs check}
  Check -->|a doc missing| Refuse[Run not started]
  Check -->|passes| Next{Next Effort in the list}
  Next --> Run[Effort session: Waves, then full Verify and PR]
  Run -->|all PASS, CI green| Ready[PR ready, stopped before the merge]
  Run -->|gate| Parked[Parked]
  Ready --> Next
  Parked --> Next
  Next -->|list done or usage limit| Report[Run report and a push notification]
```

## Your journey

1. Turn on Remote Control, so a push notification reaches your phone: see Push to your phone.
2. Run `/kstack:effort --unattended k12 k15 k18`, with ids as your tracker writes them, such as `12` on GitHub Issues. Under Orca, or in a session you sit at, the session must run with all permissions allowed (bypass mode). Under any other mode the run stops before the first Effort and names the setting to change.
3. Read the opening message. It names the Runner, the permission mode and what keeps the machine awake, and lists every item as queued or refused. Then walk away, with the machine awake: see Staying awake.
4. A push notification arrives at each park. Nothing waits on it. Answer it on the issue, or leave it.
5. At the end, a run report and one more push notification.
6. Back at the desk, run `/kstack:effort <effort>` for each Effort in the report. A ready one goes on to the merge question, or under "Who merges: a person" to the stop for that person's merge, and lands as in Hands-on. A parked one picks up from your answer.

## The docs check

Before anything else, while you're still at the desk, the run checks that every Project doc its skills need exists in a home. It reads the plugin's table of which skill needs which doc, `references/skill-needs.md`. A Hands-on session that finds a doc missing writes it with `kstack:setup` and asks you any Open heading, but an unattended run has nobody to ask.

When a doc is missing, or a heading the run needs is still Open, the run doesn't start. Its message names each doc or heading and the setup command that fixes it, such as `/kstack:setup testing`. The check writes nothing itself. A heading that says "None" passes: the skill that reads it skips that part.

## Queue

- **An explicit list.** The run takes only the items named in the command, in their order. It never scans the tracker for `ready-for-agent` work.
- **Approved work only.** Each item must be a spec, a spec with tickets, or one agent-ready or bug ticket. The run refuses an idea, or any other issue, at the start, because Scope needs you. The opening message lists every item as queued or refused.
- **One Effort at a time.** The testing doc's parallel cap is what one machine can hold, so the whole run shares it. Each Effort's Waves use it as in One-command.
- **A fresh session per Effort.** The queue session starts each Effort's orchestrator through your Runner, like a Checkpoint, so each context stays clean. It starts the next Effort when that one ends ready, parked or dropped.
- **Dependent Efforts park.** An Effort that is blocked by an earlier one, or whose spec says it needs one, parks as "waits on k12 merging", since nothing merges unattended. It waits until that Effort's PR has merged. When the earlier Effort was dropped, it parks with two options: start without it, or drop this Effort too.

## Gates

| Gate | Unattended |
|---|---|
| An action `git revert` can't undo | **Park** the ticket. Never decided unattended. |
| A new seam | **Decide and log.** `kstack:tdd` picks the seam with `kstack:codebase-design`, posts a **Seam decided unattended** comment on the ticket, and lists it again in the closing comment, for review. A seam is reversible, and parking would stall almost every feature. |
| `BLOCKED`, for a cause outside the ticket | **Park** the ticket. The rest of the tickets carry on. When no ticket is left to take, park the Effort. |
| A ticket short of `kstack:agent-ready` | **Park** it, with the gaps as the question and a drafted ticket that closes them, so a yes is enough. |
| A fix loop still failing after 2 rounds | **Park.** Light Verify or the full check parks the ticket. Full Verify `ISSUES` or red CI parks the Effort, with the PR still a draft. |
| A tool call that was denied | **Park** the ticket or the Effort as "needed permission for X". Never try the action another way. |
| A question of the run's own, such as a ticket you closed in the middle of the run | **Park** the Effort, and stop its run. |
| A Project doc missing in the middle of the run | The Effort session **parks** the Effort with the doc and the setup command. A Checkpoint that finds one writes it with `kstack:setup <doc>` and carries on, as in Hands-on. |
| Merge | **Stop before the merge.** With every full-Verify Result `PASS` and CI green on the head, `kstack:ship` marks the PR ready. Otherwise it stays a draft. A ready Effort gets no `parked` mark: the run report lists it as ready. |
| Rollback | Can't happen: nothing merges unattended. |

## Parking

A parked ticket or Effort:

- gets the `parked` mark.
- loses its claim, so it is free to take again.
- gets one comment:

  ```markdown
  **Parked: <gate>**

  <what happened, with Evidence pointers: SHA, file:line, a `.scratch/verify/<ticket>/` path>

  **Question:** <what the run needs from you>

  1. <option> ← the run would take this one
  2. <option>

  Resume: `/kstack:effort <effort>`
  ```

- sends a push notification.

Answer with a comment on the issue: "2" is enough. The next run reads the answer from there, clears the `parked` mark and goes on. On local files, answer at the desk, as [`rules.md`](rules.md#what-changes-on-the-local-tracker) says.

## Guardrails

- **It never merges.** The rule lives in `kstack:effort`, whatever the review-and-land doc's Who merges line says. No permission rule enforces it: a deny rule on `gh pr merge` would also block the attended merge, and a Bash rule is no boundary, since `sh -c` or `gh api` gets past it. The merge needs your yes in the session, and unattended nobody gives it.
- **Permissions: allow all.** Under Orca or in an interactive session, the run needs bypass mode so nothing waits on a prompt. Under `claude -p`, a permission prompt in a child is denied on the spot, which parks. The project's `permissions.deny` rules apply in every mode, and a denied call is a park.
- **Bounded loops.** Every fix loop gets 2 rounds, then a park (see Gates). `kstack:code-review` differs, as [`rules.md`](rules.md#the-eight-fixed-rules) says: its Risk axis stops after the third cycle, and a fix that a hook still blocks after 2 rounds, or that turns the tests red, becomes a Consider finding.
- **Light Verify stays with the author.** The Checkpoint session proves its own ticket's line. The tail's full Verify is already a fresh subagent that sees only the spec.
- **A usage limit ends the run.** When the 5-hour or weekly window runs out, the queue writes its report with what's left under Not started.

## The trail

The tracker and the branches, as in every Flow. Unattended adds:

- One comment per park and per decided seam, never an edit.
- Evidence as pointers, not prose.
- A correction as a new comment that starts `**Supersedes:`, and a new **Parked** comment when an unanswered park's question or options change.
- A **Resumed** comment when a run picks up an answered park.

## Coming back

The run report has one section per outcome, in this order:

1. **Ready**, each with its PR, the head CI is green on and full Verify's Results.
2. **Parked**, each with its gate, its question and its comment.
3. **Dropped**, **Refused** and **Not started**.
4. **Docs setup wrote**, each in full, such as a review-and-land doc a Checkpoint met missing, so you see its defaults before you act on the run.
5. A **Not done** list.

One push notification announces it. Then run `/kstack:effort <effort>` for each, attended, or `--unattended` again. `/kstack:ketchup` catches you up later.

## Staying awake

A sleeping machine stops a local run.

- **Plain `claude -p`:** on macOS the run holds `caffeinate -i -w <pid>` on its own process, so the hold ends when the run does, even after a crash.
- **Orca:** turn on Orca's setting that keeps the machine awake while agents work.
- **Either way:** keep the lid open and the machine on power. Closing the lid on battery sleeps a Mac whatever holds it awake.

## Push to your phone

This is a Claude Code setting. No kstack skill changes it. A push reaches your phone only from a session with [Remote Control](https://code.claude.com/docs/en/remote-control) active. With it off, the run sends no push.

- **Before the run:** in `/config`, turn on **Enable Remote Control for all sessions**, which each new interactive session picks up, and **Push when Claude decides**. In a session that's already open, run `/remote-control`. A project's settings can't turn it on.
- **On the phone:** the Claude app, signed in to the same account, with notifications allowed.
- **Try it once with your Runner:** start a session the way your Runner does, ask it to send a push in two minutes, and leave its terminal. Claude Code skips the push while you're typing in it or focused on it.
- **Without it,** nothing is lost: each park is a comment on its issue, and the run report is in the queue's chat.

## Skills per Stage

As in [`one-command.md`](one-command.md), with `kstack:effort --unattended` driving:

| Stage | Change from One-command |
|---|---|
| Scope, Spec | Not run: the queue takes approved work only. |
| Implement to Verify | `kstack:implement` and `kstack:tdd` park, or decide and log a seam, at their gates instead of asking. Fix loops stop at 2 rounds. |
| PR, Land | `kstack:ship --unattended` stops before the merge: it marks the PR ready only with every full-Verify Result `PASS` and CI green, and adds no `parked` mark. Land runs attended. |
