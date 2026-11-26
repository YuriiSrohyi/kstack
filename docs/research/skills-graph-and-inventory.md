# Skills graph and portability inventory

Research for the kstack map ticket "Skills graph and portability inventory". It answers one question: how do bq's 40 skills depend on each other and on the project, and what in them is not yet project-agnostic?

- **Source read:** `BoltQuote/BoltQuote` at `origin/main`, commit `bfadb34885d1e8c1b3ee38f62997bdabf89f0fbb`. The plugin is `.claude/skills/bq/`. The docs are `docs/agents/` and `CLAUDE.md`.
- **Cites:** a path such as `skills/implement/SKILL.md:81` is relative to `.claude/skills/bq/`. A path that starts with `docs/` is relative to the repo root. In the inventory table a bare `SKILL.md:18` is in that row's own skill folder.
- **The picture:** [`skills-graph.html`](skills-graph.html) is the usage picture for a dev. This file carries the completeness.

## Summary

The facts a person deciding the port needs first.

1. **The skills are already written to be project-agnostic about BoltQuote.** The plugin holds no link into BoltQuote and names BoltQuote twice: `.claude-plugin/plugin.json:3` and `skills/create-verification-skill/SKILL.md:36`. It never names Railway, Drizzle, oRPC, pg-boss or Turborepo. All 138 BoltQuote links sit in `docs/agents/`, 112 of them in the Skill Ledger.
2. **What is not portable is the environment, not the project.** The skills assume GitHub Issues as the tracker, a seeded app that runs on a local stack per worktree, Orca or `claude -p` as the Runner, and a two-dev team that squash-merges.
3. **Project docs through `CLAUDE.md` is the assumption held most widely.** 21 skills find a Project doc through "the doc `CLAUDE.md` names". 12 of them do not say what to do when the doc is missing. 9 say it for at least one doc.
4. **"The tracker varies by project" is the most expensive line on the map.** 17 skills touch the tracker. 11 skills carry 92 inline `gh` commands. 6 of them write tracker actions as `gh issue` commands: `effort`, `implement`, `verify`, `pr`, `maintain-verification-skill` and `ship`. `effort`'s `scripts/state.sh` reads run state from GitHub's GraphQL API. bq removed the Upstream's local-files branch from `to-tickets`. So a local-file tracker in `.scratch/` is not a tracker-doc change. It is a rewrite of the Checkpoint machinery.
5. **The rename is small.** `bq:` appears 173 times in 30 files of the plugin, across 23 skills. 17 skills never write `bq:`. Bare-name calls such as `tdd` need no change.
6. **Port effort, by my judgment:** 25 skills are rename only, and 12 of those need no edit at all. 7 need a partial rewrite. 8 need a design decision first.
7. **TypeScript and pnpm are thin.** One skill is TypeScript only: `typescript-best-practices`. No skill needs pnpm. pnpm appears as one example among several in 3 skill folders and 1 shared reference.
8. **Orca is contained.** Orca commands live in one file, `skills/effort/runners.md:11-27`. Three more skills name `orchestration ask` or an Orca worker in one sentence each: `implement`, `tdd` and `verify`.
9. **11 skills are human-only by mechanism** (`disable-model-invocation: true`). The other 29 are model-invocable. No skill is marked skills-only, so "only other skills call it" is a usage fact, not a setting.

### The 8 design decisions, and why

| Skill | The decision it waits on |
|---|---|
| `implement` | Claim, release, park, close and the Evidence upload are written as `gh issue` commands. The tracker doc alone cannot swap the tracker. |
| `verify` | Evidence goes up as attachments on GitHub issue and PR comments. A local-file tracker has no such upload. The `verify-<app>` contract is also the port's biggest ask of a project. |
| `pr` | It requests every other collaborator with write access as reviewer (`SKILL.md:154`), which fits a two-dev repo only. It reads tickets through the sub-issues API. |
| `ship` | The agent merges with a squash and watches a deploy. A mature project has its own merge rules, reviewers and release process. |
| `effort` | Three open calls meet here: the Runner at a workplace, unattended runs with permissions bypassed, and run state read from GitHub's API. |
| `typescript-best-practices` | The only TypeScript-only skill. The map leaves open whether it is core or optional. |
| `retro` | A lesson about a stack skill must land in the stack's home repo. For kstack that is another repo with another owner, so the route needs a decision. |
| `upstream` | It maintains the stack, not a project. Decide where the Ledger lives in kstack and whether colleagues get this skill at all. |

### The 7 partial rewrites

| Skill | What changes |
|---|---|
| `wayfinder` | The setup pointer names an Upstream skill that bq does not have. An edit turns this adopt into a fork. |
| `to-spec` | Swap the two examples. Say what a spec does in a project with no seed or no viewports. |
| `to-tickets` | bq removed the Upstream's local-files branch (Skill Ledger, `docs/agents/skills.md:251`). kstack v1 must prove a local-file tracker, so the sub-issue and edge wording needs a file form. |
| `agent-ready` | Shape calls a dependency written in prose a gap (`SKILL.md:46`). A local-file tracker has only prose, so Shape needs a second form. |
| `create-verification-skill` | Drop the BoltQuote sentence and the example. Say how it uses test tooling a mature project already has. |
| `maintain-verification-skill` | The product-bug step is written as `gh issue` commands (`SKILL.md:102`). Move it behind the tracker doc. |
| `observability-and-instrumentation` | It names three skills bq does not have (`SKILL.md:21-23`): `debugging-and-error-recovery`, `performance-optimization`, `shipping-and-launch`. An edit turns this adopt into a fork. |

### The 25 rename-only skills

- **No edit needed (12):** `grilling`, `domain-modeling`, `codebase-design`, `prototype`, `blast-radius`, `benchmark-checklist`, `technical-writing`, `source-driven-development`, `research`, `wizard`, `visuals`, `writing-for-agents`.
- **`bq:` renames only (13):** `scope` (6), `triage` (1), `tdd` (3), `code-review` (4), `security-and-hardening` (1), `deprecation-and-migration` (1), `diagnosing-bugs` (8), `how` (7), `why` (5), `teach` (18), `bro` (1), `ketchup` (3), `handoff` (2). The number is the count of `bq:` mentions in the skill's folder.

## The skills graph

### How the 40 skills are placed

- **Stage skills (21):** each sits at the Stage where `docs/agents/flows/hands-on.md:94-104` puts it.
- **Orchestrator (1):** `effort` drives the One-command and Unattended Flows (`docs/agents/flows/README.md:8-9`).
- **Loaders (5):** reference skills that a Stage loads on a trigger (`docs/agents/flows/hands-on.md:99-100`).
- **Helpers (11):** the ten rows of the Helpers table (`docs/agents/flows/README.md:41-52`) plus `visuals` (`docs/agents/flows/README.md:54`).
- **Upkeep (2):** `upstream` and `writing-for-agents`. No Flow doc gives them a Stage. Placing them here is my inference.

Who starts a skill:

- **Dev only (11):** the frontmatter has `disable-model-invocation: true`.
- **Dev or a skill (5):** a Flow doc has the dev type it, and another skill calls it too: `scope`, `to-spec`, `to-tickets`, `implement`, `ship`.
- **A skill or its description (24):** another skill calls or loads it, or Claude Code loads it when its description matches. A dev can still type any of these.

| Skill | Home | Started by | Verdict | Calls or loads | Called or loaded by |
|---|---|---|---|---|---|
| `scope` | Scope | Dev or a skill | build | `agent-ready`, `codebase-design`, `domain-modeling`, `grilling`, `prototype`, `to-spec` | `effort` |
| `wayfinder` | Scope | Dev only | adopt | `domain-modeling`, `grilling`, `prototype`, `research` | none |
| `grilling` | Scope | A skill or its description | adopt | none | `scope`, `triage`, `wayfinder` |
| `domain-modeling` | Scope | A skill or its description | adopt | none | `scope`, `triage`, `wayfinder` |
| `codebase-design` | Scope | A skill or its description | fork | none | `implement`, `scope`, `tdd` |
| `prototype` | Scope | A skill or its description | adopt | none | `scope`, `wayfinder` |
| `to-spec` | Spec | Dev or a skill | fork | `agent-ready`, `deprecation-and-migration` | `scope` |
| `to-tickets` | Tickets | Dev or a skill | fork | `agent-ready` | `agent-ready`, `effort` |
| `triage` | Tickets | Dev only | fork | `agent-ready`, `domain-modeling`, `grilling` | none |
| `agent-ready` | Tickets | A skill or its description | build | `to-tickets` | `implement`, `scope`, `to-spec`, `to-tickets`, `triage` |
| `implement` | Implement | Dev or a skill | fork | `agent-ready`, `code-review`, `codebase-design`, `deprecation-and-migration`, `diagnosing-bugs`, `how`, `observability-and-instrumentation`, `pr`, `security-and-hardening`, `source-driven-development`, `tdd`, `technical-writing`, `verify` | `effort` |
| `tdd` | Implement | A skill or its description | fork | `codebase-design` | `code-review`, `implement`, `ship` |
| `code-review` | Review | A skill or its description | fork | `blast-radius`, `deprecation-and-migration`, `security-and-hardening`, `tdd`, `technical-writing`, `typescript-best-practices` | `implement` |
| `blast-radius` | Review | A skill or its description | fork | `technical-writing` | `code-review`, `pr` |
| `verify` | Verify | A skill or its description | build | `benchmark-checklist` | `implement`, `maintain-verification-skill`, `ship` |
| `benchmark-checklist` | Verify | A skill or its description | fork | none | `diagnosing-bugs`, `verify` |
| `create-verification-skill` | Verify | Dev only | fork | none | none |
| `maintain-verification-skill` | Verify | Dev only | fork | `technical-writing`, `verify` | none |
| `pr` | PR | A skill or its description | fork | `blast-radius`, `technical-writing` | `effort`, `implement`, `ship` |
| `technical-writing` | PR | A skill or its description | fork | none | `blast-radius`, `code-review`, `handoff`, `implement`, `ketchup`, `maintain-verification-skill`, `pr`, `retro`, `teach` |
| `ship` | Land | Dev or a skill | build | `pr`, `tdd`, `verify` | `effort` |
| `effort` | Orchestrator | Dev only | fork | `implement`, `pr`, `scope`, `ship`, `to-tickets` | none |
| `typescript-best-practices` | Loaders | A skill or its description | fork | none | `code-review` |
| `source-driven-development` | Loaders | A skill or its description | fork | none | `implement` |
| `security-and-hardening` | Loaders | A skill or its description | fork | none | `code-review`, `implement` |
| `deprecation-and-migration` | Loaders | A skill or its description | fork | none | `code-review`, `implement`, `to-spec` |
| `observability-and-instrumentation` | Loaders | A skill or its description | adopt | none | `implement` |
| `diagnosing-bugs` | Helpers | A skill or its description | fork | `benchmark-checklist` | `implement` |
| `how` | Helpers | A skill or its description | fork | `visuals` | `implement`, `teach` |
| `why` | Helpers | A skill or its description | fork | none | `teach` |
| `teach` | Helpers | Dev only | fork | `how`, `technical-writing`, `visuals`, `why` | none |
| `research` | Helpers | A skill or its description | adopt | none | `wayfinder` |
| `bro` | Helpers | Dev only | fork | `visuals` | none |
| `ketchup` | Helpers | Dev only | fork | `technical-writing`, `visuals` | none |
| `handoff` | Helpers | Dev only | fork | `technical-writing` | none |
| `wizard` | Helpers | A skill or its description | adopt | none | none |
| `retro` | Helpers | Dev only | fork | `technical-writing`, `writing-for-agents` | none |
| `visuals` | Helpers | A skill or its description | build | none | `bro`, `how`, `ketchup`, `teach` |
| `upstream` | Upkeep | Dev only | build | none | none |
| `writing-for-agents` | Upkeep | A skill or its description | fork | none | `retro` |

### Diagram 1: the Flow spine

Stages run left to right. Each box names the Stage and the skill that runs it. A rounded node is a skill only the dev can start.

```mermaid
flowchart LR
  subgraph plan ["Plan the Effort"]
    Scope["Scope<br/>scope"] --> Spec["Spec<br/>to-spec"] --> Tickets["Tickets<br/>to-tickets"]
  end
  subgraph cp ["Checkpoint, one per ticket: implement runs all three"]
    Implement["Implement<br/>tdd"] --> Review["Review<br/>code-review"] --> LV["Verify, light<br/>verify"]
  end
  subgraph tail ["Tail: ship runs all three"]
    FV["Verify, full<br/>verify"] --> PR["PR<br/>pr"] --> Land["Land<br/>ship"]
  end
  Tickets --> Implement
  LV -->|next ticket| Implement
  LV -->|last ticket| FV
  effort(["effort"]) -.->|calls| Scope
  effort -.->|calls| Tickets
  effort -.->|child session per ticket| Implement
  effort -.->|calls| FV
```

- **Hands-on Flow:** the dev starts `scope`, then `/bq:implement <ticket>` for each ticket, then `/bq:ship <effort>` (`docs/agents/flows/hands-on.md:49`, `docs/agents/flows/hands-on.md:61`).
- **One-command Flow:** the dev starts `effort` once. It makes the dotted calls above (`skills/effort/SKILL.md:65`, `:110`, `:150`, `:191`).
- **Unattended Flow:** `effort --unattended`. It skips Scope and Spec, parks instead of asking, and stops before the merge (`docs/agents/flows/unattended.md:125-127`).

### Diagram 2: planning, from Scope to Tickets

```mermaid
flowchart LR
  effort(["effort"]) -->|calls| scope
  effort -->|calls| toTickets["to-tickets"]
  scope -->|calls| toSpec["to-spec"]
  scope -->|loads| grilling
  scope -->|loads| domain["domain-modeling"]
  scope -->|loads| design["codebase-design"]
  scope -->|calls| prototype
  scope -->|loads| ready["agent-ready"]
  scope -.->|hands the dev| wayfinder(["wayfinder"])
  toSpec -->|loads| ready
  toSpec -->|loads| deprecation["deprecation-and-migration"]
  toTickets -->|loads| ready
  triage(["triage"]) -->|loads| ready
  triage -->|loads| grilling
  triage -->|loads| domain
  wayfinder -->|calls| grilling
  wayfinder -->|calls| domain
  wayfinder -->|calls| prototype
  wayfinder -->|subagent calls| research
```

### Diagram 3: the Checkpoint and the tail

```mermaid
flowchart LR
  effort(["effort"]) ==>|child session through the Runner| implement
  implement -->|subagent| ready["agent-ready"]
  implement -->|subagent| how
  implement -->|calls| tdd
  implement -->|calls, for a bug| bugs["diagnosing-bugs"]
  implement -->|calls| review["code-review"]
  implement -->|calls| verify
  implement -->|calls| pr
  tdd -->|calls| design["codebase-design"]
  bugs -->|calls| bench["benchmark-checklist"]
  review -->|fixes with| tdd
  verify -->|loads| bench
  verify -->|drives| app[["verify-app, the project's own skill"]]
  effort -->|calls| ship
  ship -->|calls| verify
  ship -->|calls| pr
  pr -->|calls| blast["blast-radius"]
```

### Diagram 4: loaders

A loader is a reference skill. A Stage skill loads it when the work meets its trigger.

```mermaid
flowchart LR
  implement -->|new or changed library| sdd["source-driven-development"]
  implement -->|migration or contract| dep["deprecation-and-migration"]
  implement -->|logs, metrics, alerts| obs["observability-and-instrumentation"]
  implement -->|trust boundary| sec["security-and-hardening"]
  toSpec["to-spec"] -->|schema change| dep
  review["code-review"] -->|Risk axis| sec
  review -->|Risk axis| blast["blast-radius"]
  review -->|migration or contract diff| dep
  review -->|.ts diff| ts["typescript-best-practices"]
  tsfiles[".ts or .tsx file is read"] -.->|description and paths glob| ts
```

### Diagram 5: helpers, writing and upkeep

```mermaid
flowchart LR
  teach(["teach"]) -->|subagent| how
  teach -->|subagent| why
  teach --> visuals
  how --> visuals
  bro(["bro"]) --> visuals
  ketchup(["ketchup"]) --> visuals
  ketchup --> tw["technical-writing"]
  teach --> tw
  handoff(["handoff"]) --> tw
  retro(["retro"]) --> tw
  retro --> wfa["writing-for-agents"]
  maintain(["maintain-verification-skill"]) --> tw
  maintain -->|reads its rules| verify
  maintain -.->|points the dev to| create(["create-verification-skill"])
  create -.->|points the dev to| maintain
  verify -.->|suggests| maintain
```

Four more skills load `technical-writing`: `implement`, `code-review`, `pr` and `blast-radius`. `upstream` and `wizard` have no edge at all.

### Every edge, with its line

Each row is one line in the source that makes the call. "calls" is a Skill tool call or a "run" in the same session. "loads" reads the skill as a reference. "subagent loads" puts the load in a subagent's brief. "child session" starts a separate session through the Runner. "hand-off to the dev" tells the dev to run it, because the target is human-only.

| From | To | How | Line |
|---|---|---|---|
| `effort` | `scope` | calls | `skills/effort/SKILL.md:65` |
| `effort` | `to-tickets` | calls | `skills/effort/SKILL.md:110` |
| `effort` | `implement` | child session | `skills/effort/SKILL.md:150` |
| `effort` | `pr` | calls | `skills/effort/SKILL.md:174` |
| `effort` | `ship` | calls | `skills/effort/SKILL.md:191` |
| `effort` | `wayfinder` | hand-off to the dev | `skills/effort/SKILL.md:71` |
| `scope` | `grilling` | loads | `skills/scope/SKILL.md:24` |
| `scope` | `domain-modeling` | loads | `skills/scope/SKILL.md:24` |
| `scope` | `prototype` | calls | `skills/scope/SKILL.md:29` |
| `scope` | `codebase-design` | loads | `skills/scope/SKILL.md:33` |
| `scope` | `to-spec` | calls | `skills/scope/SKILL.md:69` |
| `scope` | `agent-ready` | loads | `skills/scope/SKILL.md:68` |
| `scope` | `wayfinder` | hand-off to the dev | `skills/scope/SKILL.md:67` |
| `to-spec` | `agent-ready` | loads | `skills/to-spec/SKILL.md:30` |
| `to-spec` | `deprecation-and-migration` | loads | `skills/to-spec/SKILL.md:52` |
| `to-tickets` | `agent-ready` | loads | `skills/to-tickets/SKILL.md:14` |
| `triage` | `agent-ready` | loads | `skills/triage/SKILL.md:10` |
| `triage` | `grilling` | loads | `skills/triage/SKILL.md:87` |
| `triage` | `domain-modeling` | loads | `skills/triage/SKILL.md:87` |
| `agent-ready` | `to-tickets` | reads its file | `skills/agent-ready/SKILL.md:46` |
| `wayfinder` | `grilling` | calls | `skills/wayfinder/SKILL.md:111` |
| `wayfinder` | `domain-modeling` | calls | `skills/wayfinder/SKILL.md:111` |
| `wayfinder` | `prototype` | calls | `skills/wayfinder/SKILL.md:78` |
| `wayfinder` | `research` | subagent loads | `skills/wayfinder/SKILL.md:115` |
| `implement` | `agent-ready` | subagent loads | `skills/implement/SKILL.md:81` |
| `implement` | `how` | subagent loads | `skills/implement/SKILL.md:81` |
| `implement` | `tdd` | calls | `skills/implement/SKILL.md:109` |
| `implement` | `diagnosing-bugs` | calls | `skills/implement/SKILL.md:111` |
| `implement` | `source-driven-development` | loads | `skills/implement/SKILL.md:120` |
| `implement` | `deprecation-and-migration` | loads | `skills/implement/SKILL.md:117` |
| `implement` | `observability-and-instrumentation` | loads | `skills/implement/SKILL.md:118` |
| `implement` | `security-and-hardening` | loads | `skills/implement/SKILL.md:119` |
| `implement` | `code-review` | calls | `skills/implement/SKILL.md:134` |
| `implement` | `verify` | calls | `skills/implement/SKILL.md:140` |
| `implement` | `technical-writing` | loads | `skills/implement/SKILL.md:160` |
| `implement` | `pr` | calls | `skills/implement/SKILL.md:200` |
| `implement` | `codebase-design` | calls | `skills/implement/refactoring.md:8` |
| `tdd` | `codebase-design` | calls | `skills/tdd/SKILL.md:30` |
| `diagnosing-bugs` | `benchmark-checklist` | calls | `skills/diagnosing-bugs/SKILL.md:36` |
| `code-review` | `tdd` | calls | `skills/code-review/SKILL.md:84` |
| `code-review` | `technical-writing` | loads | `skills/code-review/SKILL.md:95` |
| `code-review` | `deprecation-and-migration` | subagent loads | `skills/code-review/SKILL.md:40` |
| `code-review` | `security-and-hardening` | subagent loads | `skills/code-review/AXES.md:119` |
| `code-review` | `blast-radius` | subagent loads | `skills/code-review/AXES.md:119` |
| `code-review` | `typescript-best-practices` | subagent loads | `skills/code-review/AXES.md:18` |
| `verify` | `benchmark-checklist` | loads | `skills/verify/SKILL.md:31` |
| `verify` | `maintain-verification-skill` | hand-off to the dev | `skills/verify/SKILL.md:79` |
| `pr` | `technical-writing` | loads | `skills/pr/SKILL.md:19` |
| `pr` | `blast-radius` | calls | `skills/pr/SKILL.md:74` |
| `ship` | `verify` | calls | `skills/ship/SKILL.md:39` |
| `ship` | `pr` | calls | `skills/ship/SKILL.md:46` |
| `ship` | `tdd` | calls | `skills/ship/SKILL.md:41` |
| `how` | `visuals` | loads | `skills/how/SKILL.md:14` |
| `teach` | `how` | subagent loads | `skills/teach/SKILL.md:16` |
| `teach` | `why` | subagent loads | `skills/teach/SKILL.md:16` |
| `teach` | `visuals` | calls | `skills/teach/SKILL.md:19` |
| `teach` | `technical-writing` | loads | `skills/teach/SKILL.md:21` |
| `bro` | `visuals` | loads | `skills/bro/SKILL.md:14` |
| `ketchup` | `technical-writing` | calls | `skills/ketchup/SKILL.md:11` |
| `ketchup` | `visuals` | calls | `skills/ketchup/SKILL.md:37` |
| `handoff` | `technical-writing` | loads | `skills/handoff/SKILL.md:28` |
| `retro` | `writing-for-agents` | loads | `skills/retro/SKILL.md:88` |
| `retro` | `technical-writing` | loads | `skills/retro/SKILL.md:109` |
| `blast-radius` | `technical-writing` | loads | `skills/blast-radius/SKILL.md:61` |
| `maintain-verification-skill` | `verify` | reads its file | `skills/maintain-verification-skill/SKILL.md:11` |
| `maintain-verification-skill` | `technical-writing` | loads | `skills/maintain-verification-skill/SKILL.md:102` |
| `maintain-verification-skill` | `create-verification-skill` | hand-off to the dev | `skills/maintain-verification-skill/SKILL.md:37` |
| `create-verification-skill` | `maintain-verification-skill` | hand-off to the dev | `skills/create-verification-skill/SKILL.md:20` |

Edges that leave the plugin:

- `effort` loads Orca's `orchestration` skill (`skills/effort/runners.md:13`).
- `verify` drives the project's `verify-<app>` skill (`skills/verify/SKILL.md:9`). So do `diagnosing-bugs` (`skills/diagnosing-bugs/SKILL.md:26`) and `maintain-verification-skill` (`skills/maintain-verification-skill/SKILL.md:74`).
- `effort`'s unattended queue starts `effort` again, one session per Effort (`skills/effort/unattended.md:96`).
- `verify`'s full run briefs a prover subagent that reads `verify`'s own file (`skills/verify/SKILL.md:124`). `agent-ready` does the same for its fresh reader (`skills/agent-ready/SKILL.md:54`).

### Mentions that are not calls

These lines name another skill's rule and neither load nor call it. They are not drawn.

| From | Names | Line |
|---|---|---|
| `agent-ready` | `tdd` | `skills/agent-ready/SKILL.md:32` |
| `to-tickets` | `deprecation-and-migration` | `skills/to-tickets/SKILL.md:46` |
| `to-tickets` | `implement` | `skills/to-tickets/SKILL.md:77` |
| `tdd` | `code-review` | `skills/tdd/SKILL.md:56` |
| `diagnosing-bugs` | `tdd` | `skills/diagnosing-bugs/SKILL.md:160` |
| `security-and-hardening` | `implement` | `skills/security-and-hardening/SKILL.md:63` |
| `security-and-hardening` | `observability-and-instrumentation` | `skills/security-and-hardening/SKILL.md:157` |
| `security-and-hardening` | `diagnosing-bugs` | `skills/security-and-hardening/SKILL.md:162` |
| `observability-and-instrumentation` | `security-and-hardening` | `skills/observability-and-instrumentation/SKILL.md:106` |
| `source-driven-development` | `security-and-hardening` | `skills/source-driven-development/SKILL.md:41` |
| `deprecation-and-migration` | `ship` | `skills/deprecation-and-migration/SKILL.md:193` |
| `codebase-design` | `deprecation-and-migration` | `skills/codebase-design/API-DESIGN.md:14` |
| `technical-writing` | `writing-for-agents` | `skills/technical-writing/SKILL.md:8` |
| `how` | `why` | `skills/how/SKILL.md:3` |
| `why` | `how` | `skills/why/SKILL.md:3` |
| `handoff` | `implement` | `skills/handoff/SKILL.md:24` |
| `create-verification-skill` | `verify` | `skills/create-verification-skill/SKILL.md:43` |
| `pr` | `ship` | `skills/pr/SKILL.md:143` |

Nine skills also name `bq:effort` as their possible caller, to switch mode: `scope`, `to-spec`, `to-tickets`, `implement`, `tdd`, `diagnosing-bugs`, `code-review`, `pr` and `ship`. Those are back-references and are not drawn.

### Where the Flow docs and the skills disagree

- **`security-and-hardening` at Scope.** `docs/agents/flows/hands-on.md:96` puts it at the Scope Stage. No line in `skills/scope/SKILL.md` loads it. Only its own description can bring it in there.
- **`typescript-best-practices` at Implement.** `docs/agents/flows/hands-on.md:99` says it loads on TS files. `skills/implement/SKILL.md` never names it. Its description and `paths` glob do the loading (`skills/typescript-best-practices/SKILL.md:3-4`).
- **`why` under `diagnosing-bugs`.** `skills/why/SKILL.md:14` says `bq:diagnosing-bugs` may dispatch it. No line in `skills/diagnosing-bugs/SKILL.md` does.
- **`create-verification-skill` has no row.** The Flow docs name `/maintain-verification-skill` at Verify (`docs/agents/flows/hands-on.md:101`) and never name `create-verification-skill`. I placed it at Verify.

## The inventory

One row per skill, in the order of the picture. "Port effort" is my judgment, not a fact in the source.

| Skill | Project docs and files it reads | When one is missing | Tools it assumes | `bq:` mentions | Fixed paths | BoltQuote links and leaks | Port effort |
|---|---|---|---|---|---|---|---|
| `scope` | Product doc, glossary and ADRs that `CLAUDE.md` names (`SKILL.md:18`). The dependencies doc (`UPGRADES.md:12`). | Not stated. | Tracker labels only (`ready-for-agent`). No `gh` command. | 6: effort 5, wayfinder 1 | `${CLAUDE_PLUGIN_ROOT}/references/dependency-upgrades.md` | None. | **Rename only.** Rename only. |
| `wayfinder` | The tracker doc's "Wayfinding operations" section (`SKILL.md:25`). | No tracker: tells the user to run `/setup-matt-pocock-skills`, then defaults to a local-markdown tracker (`SKILL.md:25`). | A tracker with child issues, native blocking and `wayfinder:*` labels. Skill tool and subagents. | 0 | `research/<name>` branch. | None. | **Partial rewrite.** The setup pointer names an Upstream skill that bq does not have. An edit turns this adopt into a fork. |
| `grilling` | None. | Not applicable. | None. | 0 | None. | None. | **Rename only.** No edit needed. |
| `domain-modeling` | `GLOSSARY.md`, `GLOSSARY-MAP.md`, `docs/adr/`. | Creates each file lazily, when there is something to write (`SKILL.md:40`). | None. | 0 | `GLOSSARY.md`, `GLOSSARY-MAP.md`, `docs/adr/` | None. | **Rename only.** No edit needed. |
| `codebase-design` | None. `API-DESIGN.md` defers to the project's own contract rules. | Not applicable. | TypeScript in the examples only (`SKILL.md:73-92`, `API-DESIGN.md`). | 0 | None. | None. | **Rename only.** No edit needed. |
| `prototype` | None. It uses "the project's task runner" (`SKILL.md:22`). | Not applicable. | `pnpm <name>` is one of three example commands (`SKILL.md:22`). | 0 | None. | None. | **Rename only.** No edit needed. |
| `to-spec` | Product doc, glossary, ADRs and tracker doc (`SKILL.md:18`). Verify doc and product doc for viewports and the seed (`SKILL.md:44`). | Not stated. | A tracker through the tracker doc. One GitHub aside: "on GitHub, `@me`" (`SKILL.md:66`). A seeded app with viewports. | 2: scope 1, effort 1 | `GLOSSARY.md` in the spec template (`SKILL.md:139`). | Two example lines use BoltQuote's domain: "Quotes module", "Quote Version" (`SKILL.md:43`) and "As a Member, I want to send a Quote" (`SKILL.md:105`). | **Partial rewrite.** Swap the two examples. Say what a spec does in a project with no seed or no viewports. |
| `to-tickets` | Issue-tracker doc, triage-labels doc, product doc, glossary, ADRs, and the code rules that name collision points (`SKILL.md:14`, `SKILL.md:25`). | Not stated. | A tracker with sub-issues, native `blocked_by` edges and labels, through the tracker doc. No `gh` command. | 4: effort 3, implement 1 | None. | None. | **Partial rewrite.** bq removed the Upstream's local-files branch (Skill Ledger, `docs/agents/skills.md:251`). kstack v1 must prove a local-file tracker, so the sub-issue and edge wording needs a file form. |
| `triage` | Issue-tracker doc, triage-labels doc, product doc, glossary, ADRs (`SKILL.md:12`). Verify doc (`SKILL.md:85`). `.out-of-scope/*.md` (`SKILL.md:73`). | No tracker doc or labels doc: tells the dev and stops (`SKILL.md:12`). A role the labels doc does not map: uses the canonical name and creates the label (`SKILL.md:41`). | A tracker through the tracker doc. The worktree's own stack, to reproduce a bug. | 1: triage 1 | `.out-of-scope/` | None. | **Rename only.** Rename only. |
| `agent-ready` | The docs `CLAUDE.md` names for the verify skill, the seed and the tracker (`SKILL.md:8`). | Not stated. With no Agent tool it checks inline and says so (`SKILL.md:54`). | A tracker with sub-issues, native `blocked_by` edges, labels and an assignee. A seeded stack. | 1: agent-ready 1 | `${CLAUDE_PLUGIN_ROOT}/skills/agent-ready/SKILL.md`, `${CLAUDE_PLUGIN_ROOT}/skills/to-tickets/SKILL.md` | None. | **Partial rewrite.** Shape calls a dependency written in prose a gap (`SKILL.md:46`). A local-file tracker has only prose, so Shape needs a second form. |
| `implement` | Code rules, testing doc, issue tracker doc, the review doc's risk list (`SKILL.md:15-20`). Dependencies doc for an upgrade (`SKILL.md:113`). | Not stated. With no Agent tool it does both subagent jobs inline (`SKILL.md:84`). | 10 inline `gh` commands: 7 on issues and labels, 3 on the PR. Runner gates name Orca's `orchestration ask` and `claude -p` (`SKILL.md:27`). git, a local stack. | 27: effort 10, how 2, tdd 2, source-driven-development 2, agent-ready 1, diagnosing-bugs 1, deprecation-and-migration 1, observability-and-instrumentation 1, security-and-hardening 1, code-review 1, verify 1, technical-writing 1, pr 1, implement 1, codebase-design 1 | `.verify/<ticket>/`, branches `<effort>-<slug>` and `parked/<ticket>`, `${CLAUDE_PLUGIN_ROOT}/references/dependency-upgrades.md` | None. | **Design decision.** Claim, release, park, close and the Evidence upload are written as `gh issue` commands. The tracker doc alone cannot swap the tracker. |
| `tdd` | Testing doc (`SKILL.md:10`). `GLOSSARY.md` if it exists, and ADRs (`SKILL.md:12`). | Glossary: skipped when absent. Testing doc: not stated. | Runner gates name Orca and `claude -p` (`SKILL.md:39`). `index.ts` is the example seam (`SKILL.md:27`). TypeScript in `tests.md` and `mocking.md`. | 3: effort 3 | `GLOSSARY.md` | None. | **Rename only.** Rename only. |
| `code-review` | Tracker doc (`SKILL.md:30`), standards sources (`SKILL.md:39`), review doc (`SKILL.md:40`), dependencies doc (`SKILL.md:41`), testing doc (`SKILL.md:42`). A spec file under `docs/`, `specs/` or `.scratch/` (`SKILL.md:31`). | No contract: the Spec axis skips (`SKILL.md:33`). No review doc: the Risk axis does not run and the report says why (`SKILL.md:40`). No check named: it runs the check CI runs (`SKILL.md:42`). | Subagents, git. Files `needs-triage` issues through the tracker. | 4: implement 3, effort 1 | `CODING_STANDARDS.md`, `CONTRIBUTING.md`, `${CLAUDE_PLUGIN_ROOT}/references/dependency-upgrades.md` | None. | **Rename only.** Rename only. `AXES.md:18` loads `typescript-best-practices` on a `.ts` diff, so it changes if that skill becomes optional. |
| `blast-radius` | None. | Not applicable. | `gh pr view` and `git log` (`SKILL.md:30`). Assumes a squash merge (`SKILL.md:57`). | 0 | None. | None. | **Rename only.** No edit needed. |
| `verify` | `CLAUDE.md`'s Verify section, then the verify doc, then the `verify-<app>` skill (`SKILL.md:9`). | Not stated. With no subagent tool, full Verify starts a session through the Runner (`SKILL.md:120`). With no PR it posts nothing (`SKILL.md:107`). | 8 inline `gh` commands: 5 on issues, 3 on the PR, with `--attach` uploads. A browser driver, a seeded stack per worktree. Mailpit is named (`SKILL.md:28`). `node` for `pixel-diff.mjs`. | 3: implement 2, pr 1 | `.verify/<ticket>/`, `.verify/<effort>/`, `.verify/<effort>/production/`, `doctor.txt` | None. | **Design decision.** Evidence goes up as attachments on GitHub issue and PR comments. A local-file tracker has no such upload. The `verify-<app>` contract is also the port's biggest ask of a project. |
| `benchmark-checklist` | None. | Not applicable. | `uptime`, `nproc` and profilers as examples. | 0 | None. | None. | **Rename only.** No edit needed. |
| `create-verification-skill` | Verify doc, testing doc, product doc, glossary (`SKILL.md:11-16`). | No location in the verify doc: writes to `.claude/skills/verify-<app>/` (`SKILL.md:36`). No journeys listed: takes the top 3 to 5 from the product doc and the routes (`SKILL.md:53`). | A stack that starts locally and a browser driver. | 5: verify 3, maintain-verification-skill 2 | `.claude/skills/verify-<app>/`, `features/README.md`, branch `verify/create-verify-<app>` | "synced from BoltQuote" (`SKILL.md:36`). Example file `member-sends-a-quote.md` (`SKILL.md:57`). | **Partial rewrite.** Drop the BoltQuote sentence and the example. Say how it uses test tooling a mature project already has. |
| `maintain-verification-skill` | `CLAUDE.md`'s Verify section, verify doc, testing doc (`SKILL.md:11`). Product doc and glossary (`SKILL.md:59`). Review doc for the PR title (`SKILL.md:115`). | Verify doc names no skill: takes the one `.claude/skills/verify-*/`. With none it stops and points to `/bq:create-verification-skill` (`SKILL.md:37`). | 4 inline `gh` commands: `gh issue list`, `gh issue create --attach`, `gh pr create`, `gh pr diff`. Subagents. | 6: verify 4, create-verification-skill 2 | `.verify/maintain-verification-skill/`, `.claude/skills/verify-*/`, branch `verify/maintain-<date>` | None. | **Partial rewrite.** The product-bug step is written as `gh issue` commands (`SKILL.md:102`). Move it behind the tracker doc. |
| `pr` | Review doc, named "under review and land" (`SKILL.md:19`). Glossary. Verify doc for where Evidence is (`SKILL.md:68`). | Not stated. | 15 inline `gh` commands: 11 on the PR, 2 on issues, 2 through `gh api`. GitHub's sub-issues API (`SKILL.md:30`). A squash merge. The label `important`. | 2: effort 1, ship 1 | `.verify/<effort>/` | None. The frontmatter credits Humanlayer's show-me skill. | **Design decision.** It requests every other collaborator with write access as reviewer (`SKILL.md:154`), which fits a two-dev repo only. It reads tickets through the sub-issues API. |
| `technical-writing` | None. | Not applicable. | None. | 0 | It names `docs/agents/` as an example of agent docs (`SKILL.md:8`). | None. | **Rename only.** No edit needed. |
| `ship` | Review doc and testing doc (`SKILL.md:11`). | Not stated. When the squash SHA triggers no deployment it skips the smoke and the watch (`SKILL.md:87`). | 21 inline `gh` commands: 15 on the PR and runs, 5 through `gh api`, 1 on issues. The agent squash-merges (`SKILL.md:79`). A deploy host, through the review doc's After merge. | 4: verify 3, effort 1 | `.verify/<effort>/production/`, `${CLAUDE_SKILL_DIR}/scripts/threads.sh` | Example `quotes.old_col` (`SKILL.md:92`). | **Design decision.** The agent merges with a squash and watches a deploy. A mature project has its own merge rules, reviewers and release process. |
| `effort` | Issue tracker doc, testing doc, and the Flows doc "when the project has one" (`SKILL.md:26-30`). `~/.claude/CLAUDE.md` for the Runner (`runners.md:5`). | Tracker without sub-issues or edges: reads the tickets by hand (`SKILL.md:42`). No Runner named: Orca when it runs, else `claude -p` (`runners.md:5`). | 22 inline `gh` commands. `state.sh` reads GitHub GraphQL with `gh` and `jq`. Orca CLI (`runners.md:11-27`). `claude -p` (`runners.md:29-47`). `PushNotification`. `caffeinate` on macOS and bypass permissions (`unattended.md:44`, `unattended.md:57`). | 59: effort 22, implement 15, ship 9, scope 6, pr 3, to-tickets 2, agent-ready 1, wayfinder 1 | `.verify/`, `${TMPDIR}/bq-effort-<effort>/`, branches `<effort>-<slug>` and `parked/<ticket>`, `${CLAUDE_SKILL_DIR}/scripts/state.sh`, env `BQ_STATE_JSON` | None. | **Design decision.** Three open calls meet here: the Runner at a workplace, unattended runs with permissions bypassed, and run state read from GitHub's API. |
| `typescript-best-practices` | The coding standards file `CLAUDE.md` names (`SKILL.md:9`). | Falls back to `CODING_STANDARDS.md` at the repo root (`SKILL.md:9`). | TypeScript. The whole skill, with a `paths` glob on `.ts` and `.tsx`. | 0 | `CODING_STANDARDS.md` | None. | **Design decision.** The only TypeScript-only skill. The map leaves open whether it is core or optional. |
| `source-driven-development` | The lockfile (`SKILL.md:16`) and the installed package's types (`SKILL.md:39`). | Not applicable. | Lockfiles of nine ecosystems are listed, `pnpm-lock.yaml` first (`SKILL.md:16`). Web fetch. | 0 | None. | None. | **Rename only.** No edit needed. |
| `security-and-hardening` | The tenancy rule, the review doc's risk list and the dependencies doc (`SKILL.md:12`, `SKILL.md:148`). | Not stated. | npm and pnpm audit commands as examples (`SKILL.md:146`). TypeScript in `references/hardening-patterns.md`. | 1: implement 1 | `${CLAUDE_PLUGIN_ROOT}/references/security-checklist.md`, `.env.example` | None. | **Rename only.** Rename only. |
| `deprecation-and-migration` | The migration and contract rules in `CLAUDE.md` and the docs it names (`SKILL.md:14`). | Not stated. | A deploy that migrates before the new code serves. TypeScript in two examples. | 1: ship 1 | None. | None. | **Rename only.** Rename only. |
| `observability-and-instrumentation` | None. | Not applicable. | TypeScript, Express, prom-client and OpenTelemetry in the examples. | 0 | `docs/runbooks/` (`SKILL.md:174`), `${CLAUDE_PLUGIN_ROOT}/references/observability-checklist.md` | None. | **Partial rewrite.** It names three skills bq does not have (`SKILL.md:21-23`): `debugging-and-error-recovery`, `performance-optimization`, `shipping-and-launch`. An edit turns this adopt into a fork. |
| `diagnosing-bugs` | `GLOSSARY.md` if it exists (`SKILL.md:10`). Verify doc and the verify skill (`SKILL.md:26`). Testing doc for the full check (`SKILL.md:190`). | Glossary: skipped when absent. The others: not stated. | The project's verify skill, for a bug in the running app. | 8: benchmark-checklist 4, implement 2, tdd 1, effort 1 | `diagnosis.md`, `repro/` and `fixed/` in the Evidence folder, `${CLAUDE_SKILL_DIR}/scripts/hitl-loop.template.sh` | None. | **Rename only.** Rename only. |
| `how` | None. | Not applicable. | Agent tool. | 7: visuals 4, why 1, teach 1, implement 1 | None. | None. | **Rename only.** Rename only. |
| `why` | The tracker `CLAUDE.md` names (`SKILL.md:52`). | A source category with no MCP is skipped with a written reason (`SKILL.md:79`). | `git`, `gh pr view` (`SKILL.md:30`), and MCP servers when connected. | 5: how 2, teach 2, diagnosing-bugs 1 | None. | None. | **Rename only.** Rename only. |
| `teach` | None. | Not applicable. | Agent tool and Skill tool. | 18: why 9, how 6, visuals 2, technical-writing 1 | None. | None. | **Rename only.** Rename only. |
| `research` | Where the repo already keeps such notes (`SKILL.md:12`). | No convention: it puts the file somewhere sensible and says where (`SKILL.md:12`). | A background agent. | 0 | None. | None. | **Rename only.** No edit needed. |
| `bro` | `GLOSSARY.md`, and `GLOSSARY-MAP.md` when it exists (`SKILL.md:11`). | Not stated. | None. | 1: visuals 1 | `GLOSSARY.md`, `GLOSSARY-MAP.md` | None. | **Rename only.** Rename only. |
| `ketchup` | None. | Not applicable. | None. | 3: ketchup 1, technical-writing 1, visuals 1 | None. | None. | **Rename only.** Rename only. |
| `handoff` | Issue tracker doc (`SKILL.md:14`). Glossary (`SKILL.md:28`). | No tracker doc: asks the dev how the project does it (`SKILL.md:14`). | git. A tracker through the tracker doc. | 2: implement 1, technical-writing 1 | `${TMPDIR}/handoff-<issue>-<time>.md` | None. | **Rename only.** Rename only. |
| `wizard` | `.env*`, `README`, `docker-compose*`, `.github/workflows/*` (`SKILL.md:20`). | Not applicable. | bash. `gh secret` and `gh variable` in `template.sh`, skipped with a warning when `gh` is missing (`template.sh:157`). | 0 | `.env`, `scripts/` | None. | **Rename only.** No edit needed. |
| `retro` | `CLAUDE.md` and its docs, the coding standards file, the check command, the lint config and the hooks (`SKILL.md:31`). The Skill Ledger (`SKILL.md:102`). | A repo with no guardrail is itself a finding (`SKILL.md:40`). | `node` for `digest.mjs`. `gh pr view`. Claude Code transcripts. | 0 | `docs/agents/skills.md`, `~/.claude/projects/<slug>/<session-id>.jsonl`, branch `retro/<session-id>` | "bq skill" and "the bq plugin's home repo" (`SKILL.md:98-105`). | **Design decision.** A lesson about a stack skill must land in the stack's home repo. For kstack that is another repo with another owner, so the route needs a decision. |
| `visuals` | `~/.claude/CLAUDE.md`, for the dev's visual tool (`SKILL.md:13`). | No tool named: a self-contained HTML file outside the repo (`SKILL.md:14`). | GitHub's Mermaid rendering. | 0 | `~/.claude/CLAUDE.md` | None. | **Rename only.** No edit needed. |
| `upstream` | The Skill Ledger at `docs/agents/skills.md` (`SKILL.md:8`). | Not stated. | `gh pr list`, `git clone` from github.com, the branch `main` (`SKILL.md:20`). | 0 | `docs/agents/skills.md`, `.claude/skills/bq/references/`, `.claude/skills/bq/skills/<name>/`, `.claude/skills/bq/LICENSES/<upstream>.txt` | None. | **Design decision.** It maintains the stack, not a project. Decide where the Ledger lives in kstack and whether colleagues get this skill at all. |
| `writing-for-agents` | None. | Not applicable. | None. | 0 | None. | None. | **Rename only.** No edit needed. |

Counts: 40 rows. Rename only 25, Design decision 8, Partial rewrite 7. The `bq:` column counts every `bq:<name>` in the skill's whole folder, references and scripts included, and a skill's mention of its own name counts too.

## Assumptions, ranked by how many skills hold them

| # | Assumption | Skills | Which |
|---|---|---|---|
| 1 | `bq:` prefix written in the text | 23 | 173 mentions in 30 files. `effort` 59, `implement` 27, `teach` 18, then 8 or fewer each. |
| 2 | Project docs are found through `CLAUDE.md` | 21 | `scope`, `to-spec`, `to-tickets`, `triage`, `agent-ready`, `implement`, `tdd`, `typescript-best-practices`, `security-and-hardening`, `deprecation-and-migration`, `code-review`, `verify`, `create-verification-skill`, `maintain-verification-skill`, `pr`, `ship`, `effort`, `diagnosing-bugs`, `why`, `handoff`, `retro`. Three of them expect a named section of `CLAUDE.md`: "Verify" (`skills/verify/SKILL.md:9`, `skills/maintain-verification-skill/SKILL.md:11`) and "review and land" (`skills/pr/SKILL.md:19`, `skills/ship/SKILL.md:11`). |
| 3 | A tracker with GitHub Issues features: sub-issues, native `blocked_by` edges, labels, the assignee as the claim | 17 | `scope`, `to-spec`, `to-tickets`, `triage`, `agent-ready`, `wayfinder`, `implement`, `code-review`, `verify`, `pr`, `ship`, `effort`, `handoff`, `maintain-verification-skill`, `upstream`, `retro`, `why`. |
| 4 | A seeded app on a local stack, one per worktree | 11 | `agent-ready`, `to-spec`, `to-tickets`, `triage`, `implement`, `verify`, `create-verification-skill`, `maintain-verification-skill`, `diagnosing-bugs`, `pr`, `effort`. `ship` and `tdd` also start or stop a stack. |
| 5 | Inline `gh` commands | 11 | 92 commands. `effort` 22, `ship` 21, `pr` 15, `implement` 10, `verify` 8, `wizard` 7, `maintain-verification-skill` 4, `why` 2, `blast-radius` 1, `retro` 1, `upstream` 1. 28 are `gh issue` or `gh label`, 14 are `gh api`, 43 are `gh pr` or `gh run`, 7 are `gh secret`, `gh variable` or `gh auth` in `wizard/template.sh`. |
| 6 | The Effort vocabulary and `bq:effort` as a possible caller | 10 | `effort` and the nine skills listed under "Mentions that are not calls". |
| 7 | TypeScript | 10 folders | By grep for `typescript`, `.ts`, `.tsx`. One skill is TypeScript only: `typescript-best-practices`. The others use it in examples or example file names: `codebase-design`, `security-and-hardening`, `tdd`, `observability-and-instrumentation`, `pr`, `code-review`, `deprecation-and-migration`, `prototype`, `triage`. |
| 8 | The `.verify/` Evidence folder | 6 | `effort`, `implement`, `verify`, `pr`, `ship`, `maintain-verification-skill`. |
| 9 | A squash merge | 4 | `ship` (11 mentions), `pr`, `blast-radius`, `source-driven-development`. |
| 10 | The Runner: Orca or `claude -p` | 4 | `effort` (`runners.md`, `unattended.md`), `implement` (`SKILL.md:27`), `tdd` (`SKILL.md:39`), `verify` (`SKILL.md:120`). `code-review` names "a Runner gate" without a tool (`SKILL.md:89`). |
| 11 | The dev's own `~/.claude/` files | 4 | `effort` (`runners.md:5`), `verify` (`SKILL.md:120`) and `visuals` (`SKILL.md:13`) read `~/.claude/CLAUDE.md`. `retro` reads transcripts under `~/.claude/projects/` (`SKILL.md:22`). |
| 12 | A team of two: "the other dev" | 3 | `pr` (`SKILL.md:23`, `SKILL.md:154`), `ship` (`SKILL.md:34`), `handoff` (`SKILL.md:14`). |
| 13 | pnpm | 3 folders | Always one example among several: `prototype` (`SKILL.md:22`), `source-driven-development` (`SKILL.md:16`, `:24`, `:25`), `security-and-hardening` (`SKILL.md:146`). Also the shared `references/security-checklist.md:152-177`. |
| 14 | A deploy host | 1 | `ship` step 7, which takes every command from the review doc. `verify smoke`, `pr`'s Rollback section and `deprecation-and-migration` assume a deploy exists. The plugin never names Railway. |
| 15 | The Skill Ledger at `docs/agents/skills.md` | 2 | `upstream` (`SKILL.md:8`), `retro` (`SKILL.md:102`). Also `.claude-plugin/plugin.json:3`. |
| 16 | The plugin's own path `.claude/skills/bq/` | 1 | `upstream` (`SKILL.md:64`, `:68`, `:73`). The skills otherwise use `${CLAUDE_PLUGIN_ROOT}` (11 mentions in 7 skills) or `${CLAUDE_SKILL_DIR}` (6 mentions in 5 skills). |
| 17 | BoltQuote by name | 1 | `create-verification-skill` (`SKILL.md:36`). Domain words from BoltQuote appear as examples in `to-spec` (`SKILL.md:43`, `:105`), `create-verification-skill` (`SKILL.md:57`) and `ship` (`SKILL.md:92`). |

Claude Code mechanics that v1 keeps, since v1 is Claude Code only: the Skill tool, the Agent tool and subagents, `disable-model-invocation`, `${CLAUDE_PLUGIN_ROOT}`, `${CLAUDE_SKILL_DIR}`, `${CLAUDE_SESSION_ID}` (`skills/retro/SKILL.md:20`), `$CLAUDE_CODE_SESSION_ID` (`skills/effort/SKILL.md:99`), background Bash, the `PushNotification` tool (`skills/effort/SKILL.md:22`) and `/reload-plugins` (`skills/upstream/SKILL.md:84`).

### What a skill does when a Project doc is missing

- **Says nothing (12):** `scope`, `to-spec`, `to-tickets`, `agent-ready`, `implement`, `tdd` (for the testing doc), `security-and-hardening`, `deprecation-and-migration`, `verify`, `pr`, `ship`, `diagnosing-bugs` (for the verify doc and the testing doc).
- **Stops and tells the dev:** `triage` (`SKILL.md:12`), `maintain-verification-skill` when no verify skill exists (`SKILL.md:37`).
- **Asks the dev:** `handoff` (`SKILL.md:14`).
- **Falls back to a default:** `typescript-best-practices` to `CODING_STANDARDS.md` (`SKILL.md:9`), `code-review` to the check CI runs (`SKILL.md:42`), `create-verification-skill` to `.claude/skills/verify-<app>/` (`SKILL.md:36`), `effort` to reading tickets by hand and to the Runner it finds (`SKILL.md:42`, `runners.md:5`), `visuals` to an HTML file (`SKILL.md:14`), `research` to "somewhere sensible" (`SKILL.md:12`), `wayfinder` to a local-markdown tracker (`SKILL.md:25`).
- **Skips the part and reports it:** `code-review` skips the Spec axis or the Risk axis (`SKILL.md:33`, `SKILL.md:40`), `why` skips a source category (`SKILL.md:79`).
- **Creates the file lazily:** `domain-modeling` (`SKILL.md:40`). `tdd`, `diagnosing-bugs` read `GLOSSARY.md` only "if it exists".
- **Treats the gap as a finding:** `retro` (`SKILL.md:40`).

## Shared references and scripts

### `.claude/skills/bq/references/`

| File | Read by | Project-bound content |
|---|---|---|
| `dependency-upgrades.md` (41 lines) | `scope` (`skills/scope/SKILL.md:9`), `implement` (`skills/implement/SKILL.md:113`), `code-review` (`skills/code-review/SKILL.md:41`) | None. It defers to the project's dependencies doc (`references/dependency-upgrades.md:5`). It names three skills by bare name. |
| `security-checklist.md` (248 lines) | `security-and-hardening` (`skills/security-and-hardening/SKILL.md:127`, `:150`, `:190`) | None. A package-manager matrix that covers pnpm among others (`references/security-checklist.md:152-177`). |
| `observability-checklist.md` (92 lines) | `observability-and-instrumentation` (`skills/observability-and-instrumentation/SKILL.md:238`) | None. |

Also at the plugin root: `LICENSES/addyosmani.txt`, `LICENSES/mattpocock.txt`, `LICENSES/pstack.txt` (the three Upstreams' MIT notices, which must travel with the port) and `.claude-plugin/plugin.json`, whose description names BoltQuote and `docs/agents/skills.md`.

### Scripts

| Script | Needs | Project-bound content |
|---|---|---|
| `skills/effort/scripts/state.sh`, `state.jq`, `state.test.sh` | `sh`, `git`, `gh`, `jq` | Reads sub-issues, blocking edges, labels, assignees and comments from GitHub GraphQL. The env name `BQ_STATE_JSON` and the comment markers "by `bq:effort`" carry the old name. This is the hardest file to move to another tracker. |
| `skills/ship/scripts/threads.sh` | `sh`, `gh` | Reads a PR's review threads from GitHub GraphQL. Code host only, so v1 keeps it. |
| `skills/retro/scripts/digest.mjs` | `node` | Reads a Claude Code transcript. A comment names an Orca worker (`digest.mjs:41`). |
| `skills/verify/scripts/pixel-diff.mjs` | `node`, no dependencies | None. |
| `skills/diagnosing-bugs/scripts/hitl-loop.template.sh` | `bash` | None. |
| `skills/wizard/template.sh` | `bash`, `gh` optional | Writes GitHub secrets and variables when `gh` is ready, and warns when it is not (`template.sh:157-165`). |

### References inside skill folders

- **Project-agnostic as written:** `codebase-design/` (5 files), `domain-modeling/` (2), `prototype/` (2), `tdd/` (2), `triage/OUT-OF-SCOPE.md`, `benchmark-checklist/references/keep-or-revert.md`, `diagnosing-bugs/performance-mantras.md`, `implement/refactoring.md`, `how/references/` (2), `why/references/` (12), `verify/visual-parity.md`, `pr/summary-views.md`, `pr/CREDITS.md`, `security-and-hardening/references/hardening-patterns.md`, `typescript-best-practices/references/patterns.md`, `writing-for-agents/SKILL-MECHANICS.md`, `code-review/AXES.md`, `scope/UPGRADES.md`, `create-verification-skill/references/feature-map-example/` (3). A grep of all of them for BoltQuote's stack and domain words found none. I read `runners.md`, `unattended.md`, `UPGRADES.md` and `dependency-upgrades.md` in full, and the rest by grep.
- **Bound to the Runner:** `effort/runners.md` (Orca and `claude -p`) and `effort/unattended.md` (bypass permissions at `:44`, `caffeinate` on macOS at `:57`, `PushNotification` at `:36`).
- **Codex metadata:** 20 skills ship an `agents/openai.yaml`. Four of them set `allow_implicit_invocation: false`. v1 is Claude Code only, so these files do nothing there. Whether to keep them is a small open call.

## What sits in BoltQuote's `docs/agents/` but belongs to the stack

| File | Belongs to | Notes for the port |
|---|---|---|
| `docs/agents/skills.md` (891 lines) | **Stack.** The Skill Ledger. | Vocabulary (`:7-40`), Upstreams and their pins (`:42-53`), Building a skill (`:55-93`), 40 entries (`:95-842`), Not used with 42 rows (`:843`). It holds 112 BoltQuote links, most of them "Decided in" lines and run reports that colleagues cannot open. Building a skill and Driving a scenario run depend on the Fixture project `BoltQuote/fixture` and on Orca. |
| `docs/agents/flows/README.md` | **Stack.** The eight Stages and the Helpers table. | Two project words: "Turborepo `check`" (`:22`) and "the Railway deploy" (`:26`). |
| `docs/agents/flows/hands-on.md` | **Stack.** | Project words at `:51` (Turborepo), `:70` (Railway's Rollback), `:101` (`verify-boltquote`). 9 BoltQuote links in "Decided in" cells. |
| `docs/agents/flows/one-command.md` | **Stack.** | Project words at `:32` (the example idea), `:53` (drizzle-kit and oRPC collision points), `:55-56` (`pnpm dev:down`, `pnpm check`). 5 BoltQuote links. |
| `docs/agents/flows/unattended.md` | **Stack.** | "Both devs are on a subscription" (`:87`). 4 BoltQuote links. |
| `docs/agents/issue-tracker.md` | **Stack template, filled per project.** | It is a generic GitHub Issues tracker doc. Its "Wayfinding operations" section (`:37-46`) is what `wayfinder` reads. kstack needs this one and a local-file twin. |
| `docs/agents/triage-labels.md` | **Stack template, filled per project.** | The five canonical roles mapped to label strings. |
| `docs/agents/domain.md` | **Stack template.** | Generic. It names two Upstream skills bq does not have: `/grill-with-docs` and `/improve-codebase-architecture` (`:11`). |
| `docs/agents/testing.md` | **Project.** Its shape is the contract. | Skills need from it: the test layers and seams, the loop's commands, the full check, how the stack starts, stops and reports healthy, and the parallel cap. |
| `docs/agents/verify.md` | **Project.** Its shape is the contract. | Skills need from it: the verify skill's name and place, the drivers, the viewport table, the Evidence folder and how Evidence is attached. |
| `docs/agents/review-and-land.md` | **Project.** Its shape is the contract. | Skills need from it: the coding standards pointer, the risk list, the important flag, the PR title rule, the merge rules, and After merge (Healthy, Production smoke, Watch, Rollback, Land's record). |
| `docs/agents/dependencies.md` | **Project.** Its shape is the contract. | Skills need from it: the pins, where alerts come from, the reach classes, the guard and the fix-forward list. |
| `CLAUDE.md` | **Project.** Its role as the index is the contract. | Every Project doc is found through it. Its "Agent skills" section (`:31-53`) is stack text: the plugin notes, the Orca notes and the Flows pointer. |

Named by the skills and not in the extract, so I could not read them: `PRODUCT.md`, `GLOSSARY.md`, `docs/adr/`, `CODING_STANDARDS.md`, `.claude/skills/verify-boltquote/` and the `BoltQuote/fixture` repo with its `cases/` and `scripts/sync-bq.sh`.

## What I inferred and what I could not establish

**Inferred, not read:**

- The port-effort column and its three counts. The source has no such rating.
- The placement of `upstream`, `writing-for-agents` and `create-verification-skill`, which no Flow doc places.
- The split of the 29 model-invocable skills into "dev or a skill" and "a skill or its description". The mechanism allows a dev to type any of them.
- That a `load` and a `call` differ. The skills use "load", "call the Skill tool with", "run" and "invoke". I mapped "load" to loads and the rest to calls.
- That a local-file tracker needs a rewrite of the Checkpoint machinery. I read the `gh issue` commands and `state.sh`. I did not try a run on a file tracker.

**Could not establish:**

- Whether `${CLAUDE_PLUGIN_ROOT}` resolves the same way in a plugin installed from another repo. The Ledger reports a test in a skills-directory plugin only (`docs/agents/skills.md:110`).
- What the Fixture project holds, and so how much of "Building a skill" can move.
- What a real `verify-<app>` skill looks like. `verify-boltquote` is not in the extract.
- The Ledger entries from `docs/agents/skills.md:394` to `:842` in full. I read lines 1 to 393 in full. For the rest I read each entry's Verdict, Sources and Status, and grepped for portability statements.

## Surprises, and where this contradicts the ticket or the map

1. **The ticket asks for "every link into BoltQuote". The plugin has none.** The links are all in `docs/agents/`. The port's link problem is the Skill Ledger's provenance, not the skills.
2. **The map says any other tracker "works through a tracker doc the project writes". Six skills bypass the tracker doc.** They write `gh issue` commands inline, and `effort` reads state through GitHub GraphQL. The tracker doc today covers reading and writing an issue, not claims with read-back, attachment uploads, the `parked` label or run state.
3. **The map's open question on TypeScript and pnpm is smaller than it sounds.** One skill is TypeScript only. No skill needs pnpm.
4. **`pr` requests every collaborator with write access as reviewer** on an important PR (`skills/pr/SKILL.md:154`). In a workplace repo that could be dozens of people.
5. **`ship` has the agent merge.** It runs `gh pr merge --squash` after the dev's yes (`skills/ship/SKILL.md:79`). The map says mature projects come first, and those have their own merge rules.
6. **Unattended needs bypass mode to start at all under Orca or in an interactive session** (`skills/effort/unattended.md:44`). This backs the map's open point on work machines.
7. **Two adopted skills carry dead pointers from their Upstream.** `wayfinder` tells the user to run `/setup-matt-pocock-skills` (`skills/wayfinder/SKILL.md:25`). `observability-and-instrumentation` names three skills bq does not have (`skills/observability-and-instrumentation/SKILL.md:21-23`). A fix makes each a fork under the Ledger's rules.
8. **`wayfinder` already defaults to a local-markdown tracker.** That is the one place a local-file tracker survives in bq, and v1 has to prove one.
9. **bq already expects to be copied into other projects.** `skills/retro/SKILL.md:102-104` speaks of a project where "bq is a synced copy" and tells every skill edit to read true in another project. The Ledger says a project that syncs bq has no Skill Ledger (`docs/agents/skills.md:379`). So kstack inherits a home-repo model, and the open part is how a colleague's `retro` reaches that home.
10. **The call graph is shallow.** No chain is longer than four calls, such as `effort`, `implement`, `code-review`, `tdd`, `codebase-design`. Two skills are hubs: `implement` with 13 outgoing edges and `technical-writing` with 9 incoming.
