# One-command Flow

You type `/kstack:effort <idea or issue>` once. An orchestrator walks the Hands-on Stages, runs each Checkpoint as a session of its own, and stops only where you have to answer. Stages and terms: [`README.md`](README.md). Fixed rules and defaults: [`rules.md`](rules.md).

## Shape

The [Hands-on](hands-on.md) shape, with three differences:

1. **One go-ahead.** You answer Scope's questions, then say yes once, on the spec or the single ticket Scope writes. After that you can walk away.
2. **A fresh session per Checkpoint, started for you.** The orchestrator runs `/kstack:implement <ticket>` as a separate top-level session through your Runner, so the Checkpoint's subagents work and its context starts clean.
3. **Waves.** Every unblocked ticket runs at once, up to the testing doc's parallel cap. In a wider Wave each ticket runs on a sub-branch that the orchestrator merges back into the Effort branch.

The tail runs in the orchestrator's own session, because the merge needs your yes.

```mermaid
flowchart LR
  subgraph you [You, in the session]
    Scope --> Spec --> GA{Go-ahead on the spec}
  end
  subgraph run [You can be away]
    Tickets --> Wave[Wave: one session per ticket] --> Merge[Merge sub-branches, check] -->|tickets left| Wave
  end
  subgraph tail [Tail]
    FV[Verify: full] --> PR --> MY{Merge} --> Land
  end
  GA --> Tickets
  Merge -->|last ticket| FV
```

## Your journey

1. `/kstack:effort "customers can add a discount line to a quote"`.
2. Scope asks only what it can't decide from the docs and the code, or settle with a prototype. That can be no questions at all. It shows its restate and goes on.
3. "Spec written: <link>. Run it?" Read the spec. Its How we'll verify is what the end of the run proves, and your yes also approves each new seam it marks. A correction edits the spec, and it asks again.
4. Walk away. A push notification arrives only when the run waits on you.
5. "CI green on `<sha>`, merge?" Say yes. Under "Who merges: a person", the run stops in place of this question and says what the PR waits for, as [the Hands-on tail](hands-on.md#merge-when-a-person-merges) says.
6. Land runs the project's After merge steps. A rollback waits for your yes, as in Hands-on.

## Entry points

| You hand in | Starts at | Go-ahead |
|---|---|---|
| An idea | Scope, then Spec and Tickets | On the spec |
| A small change | Scope, which writes one agent-ready ticket | On that ticket |
| A foggy idea | Scope, which finds it foggy. The run stops there and points you to `/kstack:wayfinder` | |
| A spec | Tickets | Already given |
| A spec with tickets | The first Wave | Already given |
| One `ready-for-agent` or bug ticket | One Checkpoint, then the tail | Already given |

An idea with several capabilities runs the first one. The report lists the rest, each with its own `/kstack:effort` line.

## Waves

- **A Wave** is the open tickets that nobody holds, with no open blocker and no `parked` mark, up to the testing doc's parallel cap.
- **The graph decides what runs together.** `kstack:to-tickets` chains tickets that would collide with blocking edges when it writes them: any two that write the same generated file, such as a migration journal, or the same public interface, such as an API contract. The project's code rules name these. The orchestrator never judges it.
- **A Wave of one** runs in the Effort worktree, on the Effort branch, when every other open ticket is blocked, parked, or held by someone outside the run. A ticket still running sends the next one to a child worktree. A ticket waiting to merge back holds the next Checkpoint until its merge lands.
- **A wider Wave** gives each ticket a child worktree off the Effort branch, with its own stack. The orchestrator stops the Effort worktree's stack before each child starts, and starts it only to check a merge. Each child merges the Effort branch's tip in and runs the full check before it reports.
- **Merge back**, one ticket at a time: the orchestrator merges the sub-branch on a detached HEAD, runs the full check there, and pushes it to the Effort branch only when it's green. Then it closes the ticket. The Effort branch never holds a merge that no check passed on.
- **The orchestrator never edits code.** A conflict or a red check goes back to the child as a **Sent back** comment on the ticket, and the child fixes it on its sub-branch. A ticket that still doesn't merge after 2 rounds parks.
- **The state decides, not the order of reports.** At each wake the orchestrator reads every ticket's state from the tracker and git with a script, and does the first thing the state calls for. A rerun after a crash does the same.

## Gates

The orchestrator stops for you at:

- **Go-ahead**: on the spec or the single ticket.
- **Inside a Checkpoint**: the Hands-on Checkpoint's stops, mainly an action `git revert` can't undo, a new seam, and `BLOCKED` for a cause outside the ticket.
- **In the run**: questions only you can answer, such as a ticket you closed in the middle of the run, or a check that couldn't run.
- **In the tail**: `kstack:ship`'s stops, as in [the Hands-on tail](hands-on.md#tail), mainly full Verify or CI still failing after 2 fix rounds, the merge, and a rollback.

At a gate, running children finish their work, no new Checkpoint starts, and you get a push notification. A ticket that still fails light Verify or the full check after 2 fix rounds parks with a comment, and the rest of the Wave carries on.

## Runners

The Runner is how the orchestrator starts a Checkpoint and hears it end. Name yours in `~/.claude/CLAUDE.md` with a Runner line for `kstack:effort`, or name it in the run's prompt. With neither, `kstack:effort` uses plain `claude -p`, also when Orca is running.

| Runner | A Checkpoint is | A gate is | To step in |
|---|---|---|---|
| Plain `claude -p` | `claude -p` in the background | A comment on the ticket that starts `**Gate:`. The child exits, and your answer resumes it. | `claude --resume <id>`, from the ticket's "Checkpoint started" comment, once the child has exited |
| Orca | An Orca worker, in the Effort worktree or a child worktree | `orchestration ask`. The child waits for the answer. | The worker's tab in Orca |

Under `claude -p`, a child runs with the orchestrator's permission mode. An Orca worker starts the way your Orca setting starts agent tabs. Either way the project's `permissions.deny` rules still apply.

## Pause and resume

The tracker and the pushed branches are the whole state, as in Hands-on. A closed ticket is done, the run's last comment on an open ticket says where it is, and the draft PR shows the Effort's progress. To resume after a stop, a crash or a closed laptop, run `/kstack:effort <effort>` again.

To run while you're away, with gates parked instead of asked: [`unattended.md`](unattended.md).

## Progress

- The draft PR's ticket list gets a tick at each Checkpoint, and each ticket's closing comment holds its commits and Evidence.
- The orchestrator's chat gets one line per Checkpoint.
- Back after a while: `/kstack:ketchup`.

## Skills per Stage

As in [`hands-on.md`](hands-on.md), with `kstack:effort` driving:

| Stage | Change from Hands-on |
|---|---|
| Scope | `kstack:scope --effort` decides what the evidence settles and shows the restate without waiting. The go-ahead moves to the spec. |
| Spec | `kstack:to-spec --effort` publishes without asking and marks each new seam, so the go-ahead approves it. |
| Tickets | `kstack:to-tickets --effort` publishes without waiting. Its collision edges decide what a Wave runs together. |
| Implement → Verify | `kstack:implement` as a child session, in sub-branch mode in a wider Wave. Gates go through the Runner. |
| PR, Land | `kstack:ship` in the orchestrator's session, as in Hands-on. |
