# kstack

kstack is one Claude Code plugin that takes a change from an idea to a healthy deploy. It scopes the idea into a spec and tickets, builds each ticket test-first, reviews and verifies it, and ships it. You call each skill as `kstack:<skill>`.

## Install

Install it once on your machine:

```sh
claude plugin install kstack --marketplace YuriiSrohyi/kstack
```

Then run `/kstack:setup` in your project's repo.

## Start here

| You have | Run |
|---|---|
| An idea or a feature | `/kstack:scope <idea>` |
| A ready ticket | `/kstack:implement <ticket>` |
| An Effort with every ticket closed | `/kstack:ship <effort>` |
| An idea or an issue, and you want one command to the merge | `/kstack:effort <idea or issue>` |
| Approved Efforts to run while you're away | `/kstack:effort --unattended <effort> …` |

## The picture

```mermaid
flowchart LR
  idea([An idea]) --> scope
  scope[Scope<br/>scope] --> spec[Spec<br/>to-spec]
  spec --> tickets[Tickets<br/>to-tickets]
  tickets --> implement[Implement<br/>implement]
  implement --> review[Review<br/>code-review]
  review --> verify[Verify<br/>verify]
  verify --> pr[PR<br/>pr]
  pr --> land[Land<br/>ship]
  land --> deploy([A healthy deploy])
  scope -. foggy idea .-> wayfinder[wayfinder]
  effort{{effort}} -. drives every Stage .-> scope
  effort -.-> land
```

The [Flow docs](docs/flows/README.md) explain each Stage. For the full graph of skills, open [`docs/skills-graph.html`](docs/skills-graph.html) locally.

## Skills

A skill written `/kstack:<name>` runs only when you type it. You can type any other skill too, and it also loads when the work calls for it.

### Stages

| Skill | What it does |
|---|---|
| `kstack:scope` | Turns an idea into a spec, a map or one ticket. |
| `kstack:to-spec` | Writes the agreed design as the Effort's spec. |
| `kstack:to-tickets` | Slices a spec into agent-ready tickets. |
| `kstack:implement` | Runs one ticket from claim to close. |
| `kstack:code-review` | Reviews a diff, then fixes what it found. |
| `kstack:verify` | Proves a change works on the running app. |
| `kstack:pr` | Writes the PR body and puts it on the PR. |
| `kstack:ship` | Takes a finished Effort from final Verify to a healthy deploy. |

### Running the work

| Skill | What it does |
|---|---|
| `/kstack:effort` | Runs a whole Effort, or a queue of them unattended. |
| `/kstack:wayfinder` | Plans work too big for one session as a map. |
| `/kstack:triage` | Moves issues through triage to an agent-ready brief. |
| `kstack:setup` | Writes or checks a project's docs. |
| `/kstack:create-verification-skill` | Generates the project's verify skill and proves it. |
| `/kstack:maintain-verification-skill` | Audits the project's verify skill against the running app. |

### Helpers

| Skill | What it does |
|---|---|
| `kstack:diagnosing-bugs` | A diagnosis loop for hard bugs and slowdowns. |
| `kstack:how` | Explains how code works. |
| `kstack:why` | Explains why code is the way it is, with evidence. |
| `/kstack:teach` | Explains a subsystem plainly, one diagram at a time. |
| `kstack:research` | Researches a question in primary sources, into a file. |
| `/kstack:bro` | Restates the last message plainly. |
| `/kstack:ketchup` | Catches you up, then lists what waits on you. |
| `/kstack:handoff` | Writes a handoff note for the next session. |
| `kstack:wizard` | Generates a bash wizard for steps only you can do. |
| `kstack:visuals` | Draws a diagram or chart where it renders. |
| `/kstack:retro` | Turns a past session's lessons into checks and docs. |

### Guides other skills load

| Skill | What it does |
|---|---|
| `kstack:agent-ready` | The bar a ticket clears before an agent takes it. |
| `kstack:grilling` | Grills a plan or idea with hard questions. |
| `kstack:domain-modeling` | Builds the glossary and records ADRs. |
| `kstack:prototype` | Builds a throwaway prototype to answer a design question. |
| `kstack:codebase-design` | Shared terms for deep modules and seams. |
| `kstack:tdd` | Test-driven development, red then green. |
| `kstack:typescript-best-practices` | TypeScript practices for `.ts` and `.tsx` files. |
| `kstack:source-driven-development` | Writes library code from the docs for the pinned version. |
| `kstack:benchmark-checklist` | Vets a perf measurement before you act on it. |
| `kstack:blast-radius` | Finds what a change could break beyond the diff. |
| `kstack:security-and-hardening` | Threat-models and hardens code at a trust boundary. |
| `kstack:deprecation-and-migration` | Expand and contract for migrations and API changes. |
| `kstack:observability-and-instrumentation` | Adds logs, metrics, traces and alerts. |
| `kstack:technical-writing` | The style for prose a person reads. |

### Maintaining kstack

| Skill | What it does |
|---|---|
| `/kstack:upstream` | Reviews Upstream skill changes and moves the pins. |
| `kstack:writing-for-agents` | How to write skills and agent instructions. |

## More

- [Flow docs](docs/flows/README.md): the ways through the work, Stage by Stage.
- [Skill Ledger](docs/skills.md): every skill, where it came from, and what we decided.
- [Glossary](GLOSSARY.md): the terms kstack uses.
- [Working on kstack](CLAUDE.md): the rules for a PR to this repo.
