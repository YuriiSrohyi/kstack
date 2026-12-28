# Hands-on Flow

You drive every Stage live, one session at a time. Stages and terms: [`README.md`](README.md). Fixed rules and defaults: [`rules.md`](rules.md).

## Shape

Work happens in Efforts. Each Effort has one branch and one PR, and runs in three parts:

1. **Plan the Effort:** Scope, then Spec, then Tickets.
2. **One Checkpoint per ticket**, one ticket after another, on the Effort branch: Implement, Review, light Verify, push, then close the ticket.
3. **The tail:** full Verify, then PR, then Land.

```mermaid
flowchart LR
  subgraph plan [Plan the Effort]
    Scope --> Spec --> Tickets
  end
  subgraph checkpoint [Checkpoint: one per ticket]
    Implement --> Review --> LV[Verify: the ticket's line] --> Push[Push and close the ticket]
  end
  subgraph tail [Tail]
    FV[Verify: full] --> PR --> Land
  end
  Tickets --> Implement
  Push -->|next ticket| Implement
  Push -->|last ticket| FV
```

## Entry points

| Work arrives as | Enters at |
|---|---|
| A foggy idea | Scope, which hands it to `/kstack:wayfinder`: a map worked over several sessions. Spec and Tickets follow once its decisions are in. |
| A clear feature | Scope, in one session: `/kstack:scope <idea>`. |
| A small change | Scope, which writes one agent-ready ticket. It skips Spec, and that ticket is the Effort. |
| A `ready-for-agent` ticket | Implement: `/kstack:implement <ticket>`. |
| A bug ticket | Implement, which runs `kstack:diagnosing-bugs` in place of test-first. |
| An issue someone else filed | `/kstack:triage`, which turns it into an agent-ready ticket. |

Every change goes through a ticket, so the work can be claimed and the PR can name it.

## The Effort branch

- **The Effort** is the spec, or the single issue when Spec was skipped. The branch is named after it, as the review-and-land doc's Branch name line says: by default `<id>-<short-name>`. Where the tracker gives the Effort's name as its branch writes it, as a local-files Effort's folder does, `kstack:ship` finds the branch, or its PR, by that whole name. Otherwise, or when neither exists, it finds the branch by the id.
- **The first Checkpoint opens a draft PR** whose body names the Effort and lists every ticket. On GitHub Issues the Effort line is `Closes #<effort>`. On local files it is `Effort: <id>`. CI runs on every push, and anyone with access to the repo can follow it.
- **The base branch** is the review-and-land doc's Base branch line, by default the repo's default branch. When it has moved, each Checkpoint merges it in. kstack never rebases a pushed branch, because that needs a force-push.

## Checkpoint

Each ticket gets a fresh session, and `/kstack:implement <ticket>` runs the whole Checkpoint. It ends when the ticket is closed:

1. **Implement.** Claim the ticket before any work. Build it test-first, commit at each green step, and get the testing doc's full check green.
2. **Review** the commits since the last Checkpoint with `kstack:code-review`, and fix what it finds. Findings left for later go in the ticket's closing comment.
3. **Verify, light.** The session that built the ticket proves only its **Verify:** line. A ticket with `Verify: none` skips this. On `ISSUES`, the session goes back to Implement, and the ticket closes only on `PASS`. On `BLOCKED`, it fixes a cause inside the ticket, such as seed data the ticket should have added, and stops for you on any other cause.
4. **Push.**
5. **Close the ticket** with a comment that lists its commits and its Evidence. A closed blocker blocks nothing, and a ticket is unblocked once all of its blockers are closed. The PR's Effort line closes nothing before the merge, so the Checkpoint closes the ticket itself. Then `kstack:pr` ticks the ticket in the draft PR's list. The first Checkpoint opens the draft PR at this step.

The next Checkpoint doesn't wait for CI. A red check on the draft PR gets fixed in the next Checkpoint, before that ticket closes.

The Checkpoint stops for you at three kinds of gate: an action `git revert` can't undo, a new test seam, and a cause outside the ticket that blocks the work. It also stops:

- before any edit, when someone else holds the ticket's claim, the ticket isn't agent-ready, the working tree holds someone's files, or the branch belongs to another Effort.
- when a fix loop is still red after 2 rounds, or a project command no longer runs.

Review stops for you after its third Risk cycle, and moves a fix to a Consider finding when a hook still blocks it after 2 rounds or it turns the tests red, as [`rules.md`](rules.md#the-eight-fixed-rules) says. `kstack:implement` lists every gate, and goes ahead without asking on everything else.

## Tail

Once the last ticket is closed, `/kstack:ship <effort>` runs the tail:

1. **Verify, full.** A fresh subagent proves the spec's whole How we'll verify on the finished feature. It gets only that section, not the diff or the build history, so it proves the spec rather than what the author meant to build. A line with `ISSUES` gets a fix commit on the Effort branch and is proven again, also when the defect is older than the Effort. `kstack:ship` doesn't offer to ship with a line failing. Its Evidence goes on the PR.
2. **PR.** `kstack:pr` rewrites the draft PR's body, flags the PR when it's important, and asks whoever the important flag's line names to look. Then `kstack:ship` marks the PR ready.
3. **Get it mergeable.** `kstack:ship` merges the base branch in when it has moved, handles the review threads, and waits for CI. A flaky check earns one rerun. A real failure gets a fix commit.
4. **The gate.** When a commit since full Verify changed anything but tests and Markdown files, full Verify runs again on the new head.
5. **Merge**, as the review-and-land doc's Who merges line says. See below.
6. **After merge**, as the doc's After merge headings say. See below.

The tail has no second Review. The Checkpoints already reviewed every commit.

`kstack:ship` stops for you mainly at the merge, at a rollback, and when full Verify or CI still fails after 2 fix rounds. Its other stops, such as a merge conflict it can't resolve from the code, are listed under Stops for the dev in the skill.

### Merge when the agent merges

This is the default. `kstack:ship` asks:

> CI green on `<sha>`, merge?

Under it: each How we'll verify line with its Result, the important flag, what the doc's Before a merge line asks and whether it holds, and anything it holds for you, such as a disputed review thread or a flaky test. Only an unhedged yes counts. On a yes, it checks that the head hasn't moved and merges with the doc's Method: squash by default, or a merge commit.

### Merge when a person merges

Under "Who merges: a person", `kstack:ship` asks no merge question and merges nothing. The person's merge is the yes, and what merges is their call. It stops and says what it waits for, from the doc's Before a merge line and the PR's state, such as "Waiting for an approval and the merge of PR #12." It runs no watch and no polling.

Carry the tail on in either of two ways:

- **Say "merged, go ahead"** in the same session.
- **Run `/kstack:ship <effort>` again** in a new session.

Both work, because `kstack:ship` reads the PR's state before it acts:

- **Merged**: it goes on to After merge. When the doc's Land's record says "None", nothing marks a finished Land, so a new session first asks you whether Land already ran.
- **Still open**: it says what the PR still waits for, and stops again. New review comments or commits since the stop go through the usual steps first: a fix commit for a real finding, full Verify again when code changed, then the stop again.

### After merge

`kstack:ship` reads the merge back first, because a merge command can report success when nothing merged. Then it follows the project's After merge steps, in the review-and-land doc:

1. **Healthy.** It waits until every deployment the merge triggers reaches its success state, and CI on the base branch is green for the merge.
2. **Production smoke.** `kstack:verify smoke` proves the Production smoke lines of the project's verify skill on production, as the doc's Production smoke heading says. It only reads.
3. **Watch.** One background command reads the doc's signals at the doc's check times, and compares them with the window before the deploy.
4. **Healthy result**: every deployment in its success state, every smoke line `PASS` and a clean watch, or no deploy at all. It goes on to Finish Land.
5. **Not healthy**: it proposes a rollback with its Evidence and waits for your yes. It restores the previous deployment as the doc's Rollback says, then opens a revert PR. The revert rolls back code, never the schema: the migration files stay, and a bad migration gets fixed forward with a new one.
6. **Finish Land**, healthy or rolled back, in this order. It writes Land's record, as the doc's Land's record says, or one comment on the merged PR when the heading holds no value, and reads it back. On a healthy deploy, it files a follow-up for each pending contract step the PR body's Rollback section names, such as a column to drop. The Checkpoints already filed the other follow-ups. Then it stops the stack. Last, it closes the Effort if the merge didn't, or after a rollback leaves it open, reopening one the merge closed.

### Land when a merge deploys nothing

When the doc's Healthy, Production smoke and Watch all say "None", Land ends at the merge. `kstack:ship` doesn't check or wait for CI on the base branch, and its report says so. After the merge, it does five things, in this order:

1. It reads the merge back.
2. It writes Land's record, with the doc's reason for "None", and reads it back.
3. It files a follow-up for each pending contract step.
4. It stops the local stack.
5. It closes the Effort, where the merge didn't close it. On local files a merge never closes it. The close waits for the record and the stop, so the record leaves the Effort's state out, and `kstack:ship`'s report says what closed it.

A project whose merge deploys to staging describes staging under those headings.

## Sessions

| Session | Covers |
|---|---|
| Planning | Scope, Spec and Tickets. Scope can stretch over many sessions as a wayfinder map. |
| One per ticket | One Checkpoint. |
| Tail | Full Verify, PR and Land. It can be the end of the last ticket's session when there's room. |

Every break point leaves its hand-off on the tracker or the branch, so a new session starts from there, not from the old conversation. To pass work on in the middle of a ticket, run `/kstack:handoff`.

## Parallel work

Git can't check out one branch in two worktrees, so a Hands-on Effort's tickets run one after another. Parallel work means separate Efforts, each in its own worktree with its own stack, within the testing doc's parallel cap. `/kstack:effort` runs one Effort's unblocked tickets in parallel, each on a sub-branch: see Waves in [`one-command.md`](one-command.md).

## Skills per Stage

| Stage | Skills |
|---|---|
| Scope | `kstack:scope`, which calls `kstack:grilling` and `kstack:domain-modeling`, and `kstack:codebase-design` or `kstack:prototype` when needed. `/kstack:wayfinder` for a foggy idea. |
| Spec | `kstack:to-spec`, which loads `kstack:agent-ready` for the seams, and `kstack:deprecation-and-migration` for a schema change. |
| Tickets | `kstack:to-tickets`, or `/kstack:triage` for an issue someone else filed. Both write to `kstack:agent-ready`'s bar. |
| Implement | `kstack:implement`, which runs the whole Checkpoint. It calls `kstack:tdd`, or `kstack:diagnosing-bugs` for a bug. It loads `kstack:source-driven-development` for a library that is new or changed, `kstack:security-and-hardening` for auth, tenancy, input at a boundary, secrets, uploads or dependencies, `kstack:deprecation-and-migration` for a migration or a contract change, and `kstack:observability-and-instrumentation` when the code adds logs, metrics or alerts. `kstack:typescript-best-practices` loads on TypeScript files. |
| Review | `kstack:code-review`: the Standards and Spec axes, plus a Risk axis when the diff touches the review-and-land doc's Risk list. The Risk axis loads `kstack:security-and-hardening` and `kstack:blast-radius`, and `kstack:deprecation-and-migration` for a migration or a contract change. |
| Verify | `kstack:verify`, which drives the project's verify skill, `verify-<app>`, named in the verify doc. `/kstack:create-verification-skill` writes it, and `/kstack:maintain-verification-skill` audits it. `kstack:benchmark-checklist` before any claim about speed or size. |
| PR | `kstack:ship` calls `kstack:pr`, which writes with `kstack:technical-writing` and takes Merge Danger from `kstack:blast-radius`. |
| Land | `kstack:ship`: the merge, then the project's After merge steps, with the production smoke through `kstack:verify`, and a rollback when the deploy isn't healthy. |
| Helpers | Any Stage: see Helpers in [`README.md`](README.md#helpers). |
