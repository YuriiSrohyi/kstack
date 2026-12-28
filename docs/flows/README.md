# Flows

A **Flow** is a way through the dev lifecycle with kstack. These docs are for people: you and your colleagues. The skills hold the rules, and no skill reads these docs.

## Start here

1. Install kstack once on your machine:

   ```sh
   claude plugin install kstack --marketplace YuriiSrohyi/kstack
   ```

2. In your project's repo, run `/kstack:setup`. It reads the repo, asks three questions (where the docs live, where the agent's tickets go, and whether your team keeps its work in another tracker such as Jira), and shows you one draft of the project's docs. When the tickets go to GitHub Issues and your repo is a GitHub fork, or `gh` resolves to another repo than `origin`'s, such as through an `upstream` remote, it also asks which repo the tickets go into. It writes the docs on your yes. By default they go to your Local home, `~/.kstack/projects/<owner>/<repo>/`, and nothing is committed.
3. Start the Flow that fits the work:

   | You have | Run | Flow |
   |---|---|---|
   | An idea or a feature | `/kstack:scope <idea>` | [Hands-on](hands-on.md) |
   | A ready ticket | `/kstack:implement <ticket>` | [Hands-on](hands-on.md) |
   | An Effort with every ticket closed | `/kstack:ship <effort>` | [Hands-on](hands-on.md) |
   | An idea or an issue, and you want one command to carry it to the merge | `/kstack:effort <idea or issue>` | [One-command](one-command.md) |
   | Approved Efforts to run while you're away | `/kstack:effort --unattended <effort> …` | [Unattended](unattended.md) |

Each session prints the first four entry points when it starts.

## The three Flows

Every Flow walks the same eight **Stages**. Flows differ in who drives them and where they stop for you.

| Flow | Who drives | Doc |
|---|---|---|
| Hands-on | You, live in each session | [`hands-on.md`](hands-on.md) |
| One-command | `/kstack:effort`, an orchestrator you start once. It walks the Hands-on Stages and starts a fresh session for each ticket. | [`one-command.md`](one-command.md) |
| Unattended | `/kstack:effort --unattended`, a run through a list of approved Efforts on your machine while you're away. It parks what needs you and never merges. | [`unattended.md`](unattended.md) |

[`rules.md`](rules.md) holds the eight fixed rules that no project can change, the defaults a project changes in its review-and-land doc, and what changes when the tickets are local files.

The terms **Effort**, **Checkpoint**, **Wave**, **Park** and **Runner** are defined in [`GLOSSARY.md`](../../GLOSSARY.md). Each diagram repeats what the text around it says, and the text wins.

## Stages

The eight Stages run in this order: Scope, Spec, Tickets, Implement, Review, Verify, PR and Land.

| Stage | Does | Starts with | Hands on |
|---|---|---|---|
| **Scope** | Decides what to build, why, and the design. | An idea, or a bug that turned out to be a feature. | Decisions, plus glossary and ADR edits. A foggy idea becomes a wayfinder map instead. |
| **Spec** | Writes the agreed design down as one issue. | The Scope conversation, in the same session. | A spec: problem, solution, user stories, test seams, How we'll verify. |
| **Tickets** | Slices the work into agent-ready tickets. | A spec. | Child tickets marked `ready-for-agent`, with blocking edges. Each has a **Verify:** line. |
| **Implement** | Claims the ticket and builds it test-first. | A `ready-for-agent` ticket. | Commits on the Effort branch, with the testing doc's full check green. |
| **Review** | Checks the diff against the project's standards and the ticket. | The commits since the last Checkpoint. | Fix commits, plus the findings noted but not acted on. |
| **Verify** | Proves the change works for the user on the running app. | The reviewed branch, on the worktree's own stack. | A Result (`PASS`, `ISSUES` or `BLOCKED`) per line, with Evidence in `.scratch/verify/`. |
| **PR** | Turns the draft PR into one a reviewer can judge in a minute. | The Effort branch and the Verify Evidence. | A ready PR: its Effort line, Evidence, Merge Danger, Rollback, and the important flag. |
| **Land** | Gets the PR mergeable, merges it, and follows the project's After merge steps. | A ready PR. | A merged PR, and the deploy healthy with the Effort closed, or no deploy at all with the Effort closed, or the deploy rolled back with the Effort left open. |

- **Design is part of Scope.** Scope reaches for design skills when it needs them.
- **Test is part of Implement.** Implement writes the tests, test-first.
- **Helpers aren't Stages.** Any Stage can call them.

```mermaid
flowchart LR
  Scope --> Spec --> Tickets --> Implement --> Review --> Verify --> PR --> Land
```

## Helpers

Skills that any Stage of any Flow can call. Each one's entry in the [Skill Ledger](../skills.md) says what it does.

| Helper | Reach for it when |
|---|---|
| `kstack:diagnosing-bugs` | Something is broken, throwing or slow. `kstack:implement` calls it for a bug ticket. |
| `kstack:how` | You need to know how some code works, or where something should live. |
| `kstack:why` | You need to know why the code is the way it is. |
| `/kstack:teach` | You want to understand a subsystem or a change, one diagram at a time. |
| `kstack:research` | A decision waits on facts from outside the repo. |
| `/kstack:bro` | The last message didn't land. |
| `/kstack:ketchup` | You're back after the agent worked a while, and want what changed and what waits on you. |
| `/kstack:handoff` | You're passing the session to a new session, or to a colleague as a comment on the issue. |
| `kstack:wizard` | A step needs a human: secrets, a dashboard, a cutover. |
| `/kstack:setup` | You want to check the project's docs, or a doc is missing. A skill that needs a missing doc calls it for you and carries on. For the tracker doc it first asks you to pick GitHub Issues or local files, unless you've already picked one in the session. The skill's final report shows you the doc in full, with what is still Open. |
| `/kstack:retro` | A session needed corrections. Run it after the Effort, so the lessons become checks and docs. |

Pictures in chat follow `kstack:visuals`. Name your own visual tool in `~/.claude/CLAUDE.md`.
