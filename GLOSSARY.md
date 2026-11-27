# Glossary

The terms kstack's skills, issues and docs use. Most came from bq's Skill Ledger. [The map](https://github.com/YuriiSrohyi/kstack/issues/1) added the terms under Projects, Installed copy, Working copy, Fixed rule and Default, and gave Fixture project its kstack meaning. v1 comes from [Build kstack v1](https://github.com/YuriiSrohyi/kstack/issues/17).

## Skills and the ledger

- **Skill Ledger**: `docs/skills.md`, one entry per kstack skill: where it came from and what we decided about it.
- **Upstream**: a skill repo kstack leans on, listed under Upstreams in the Skill Ledger.
- **Verdict**: our decision on a skill.
  - `adopt`: an unchanged copy of an Upstream skill. Its one allowed change: a link to an Upstream shared reference points at our copy, as the ledger's Beside skills says.
  - `fork`: a changed copy, possibly combining several Upstream skills.
  - `build`: written by us.
  - `reject`: not used; listed under Not used in the ledger.
- **Take**: our call on one Upstream change during `/kstack:upstream`.
  - `take`: apply as is.
  - `adapt`: apply with our changes. On an adopted skill this makes it a fork.
  - `skip`: leave it out. A standing skip goes into the entry's Not taken; a one-off skip goes nowhere.
  - `re-verdict`: the change is big enough to reopen the skill's Verdict.
- **v1**: kstack's first release: bq's 40 skills made project-agnostic, plus `kstack:setup`, built under [Build kstack v1](https://github.com/YuriiSrohyi/kstack/issues/17). A change after v1 is proven as the ledger's Building a skill says.
- **Installed copy**: the kstack that a machine got at its last update.
- **Working copy**: the kstack files in the branch that a session is editing.

## Flows

- **Flow**: a way through the dev lifecycle: Hands-on, One-command or Unattended. The Flow docs in `docs/flows/` describe them for people; skills never read them.
- **Stage**: a step inside a Flow. The Flow docs say which skill runs at each Stage; the ledger's entries don't.
- **Effort**: one branch and one PR. It's a spec, or a single issue when Spec was skipped. A wayfinder map can lead to several Efforts.
- **Checkpoint**: one ticket's pass on the Effort branch: Implement, Review, light Verify, push, close the ticket.
- **Wave**: the frontier tickets `kstack:effort` runs at once, up to the project's cap. A wave of one runs on the Effort branch; a wider wave runs each ticket on its own sub-branch.
- **Park**: what an unattended run does at a gate nobody can answer. The ticket or Effort gets the `parked` mark, loses its claim, and gets a **Parked** comment with the question, the options and the one the run would take. The run carries on with the rest. `kstack:effort`'s unattended mode holds the rules.
- **Runner**: how `kstack:effort` starts a Checkpoint as a separate session and hears how it ended: Orca workers, or plain `claude -p`. Each dev names theirs in `~/.claude/CLAUDE.md`. With no Runner line, `kstack:effort` uses plain `claude -p`.
- **Fixed rule**: a Flow rule that kstack sets for every project. A project's docs can't change it.
- **Default**: a Flow rule that a skill follows until the project's review-and-land doc says otherwise.
- **Agent-ready**: an issue an agent can take with no one to ask. Defined in `kstack:agent-ready`.

## Proof

- **Result**: the outcome of proving one Verify: line or How we'll verify line. Not to be confused with a Verdict. A check of a test run or scenario run has Results of its own: see Judging in the ledger's Building a skill.
  - `PASS`: proven on the running app, with Evidence.
  - `ISSUES`: proven broken. Every defect that can be proven is listed, not only the first.
  - `BLOCKED`: couldn't be proven, for example the stack won't start or the seed lacks a precondition. A gap never counts as a pass.
- **Evidence**: what backs a Result: screenshots, recordings, the commands that ran, and a short proof note. It goes in `.scratch/verify/<ticket>/`.
- **Feature map**: the verify skill's map of the app from the user's side, one file per feature. Each file says how to reach the feature and how to drive it.
- **Fixture project**: `YuriiSrohyi/kstack-fixture`, the one test project that kstack's proof runs on, a small local-only app. In bq the term meant bq's own fixture, which this one is a copy of. See the ledger's Building a skill.
- **Case**: a situation a run puts a skill through, in the fixture project.
  - **Standing**: a template in `cases/`, filed fresh for each run.
  - **Planted**: a script in `scripts/plant/` that sets up a failure for one run, such as a flaky test or a bad deploy, and resets it.
- **Test run**: the one-time proof that a newly built skill does what its entry says, case by case.
- **Scenario run**: the one-time proof that a whole Flow works end to end on the fixture project, once its skills are live.

## Projects

- **Project docs**: what a project tells the skills about itself and its processes, such as the tracker doc and the testing, verify and review-and-land docs.
- **Project tooling**: anything a project already has that does a job: scripts, commands, CI, hooks, CLIs, MCP servers and its own skills. A kstack skill uses one for a step where a Project doc names it.
- **Shaped doc**: a Project doc whose headings kstack fixes, such as the testing doc. A heading holds the answer, links to where the project already says it, says "None" with a reason, or is Open.
- **Open heading**: a heading in a shaped doc that nobody has answered yet. It differs from "None", which says that the project has none.
- **Own doc**: a Project doc in the project's own shape, such as the glossary. kstack needs only its path.
- **Shared home**: where a project's Project docs live when the project takes kstack: the repo, with a `## kstack` section in `CLAUDE.md`.
- **Local home**: the folder on a dev's machine, `~/.kstack/projects/<owner>/<repo>/`, that holds the Project docs, the tooling a project doesn't carry, the local tracker's files and Verify's Evidence. Every worktree reaches it through a `.scratch` link. It is never committed.
- **Index**: the list that names each Project doc, with its path or "not used". Each home has one.
- **Local notes**: a dev's standing notes for one project, kept in the Local home. They stand in for a project `CLAUDE.md` in a repo that carries none.
- **Core operation**: a tracker operation every tracker must provide, such as Create or Claim.
- **Optional operation**: a tracker operation a tracker doc may answer with "None". kstack fixes the fallback a skill then uses.
- **Source item**: the item in the team's own tracker that an Effort came from.
- **Follow-up**: an item that must outlive the Effort that found it, such as a contract step filed after the merge.
