# Skill needs

Which skill reads which Project doc, and which of its headings. Three readers use this table:

- **`kstack:setup`**, to know what each doc must answer.
- **The step that writes one missing doc**: a skill that needs a shaped doc that is in neither home runs `kstack:setup <doc>` for it, then carries on.
- **The docs check before an unattended run**, which checks that each doc and heading the run's skills need exists in a home and isn't Open.

How to read a row:

- **Doc** is the doc's fixed name, as the index gives it. The five shaped docs have fixed headings; an own doc has none, so its row says "the whole doc", or "the path only" for a skill that reads only where the doc is, not what it says.
- **Headings** are the doc's headings that the skill reads. A tracker doc heading is a tracker operation.
- **When** is "always", or the one branch of the skill that reads the doc. A run that never takes that branch doesn't need it.
- **An own doc that doesn't exist** is skipped, as each skill's own text says, and `kstack:domain-modeling` creates the glossary and the ADRs when it has something to write.
- **Local notes** stand in for the code rules of a repo whose `CLAUDE.md` has none, so a skill that reads the code rules reads Local notes too.
- **A skill that loads or runs another skill** needs that skill's rows too, such as `scope` running the `agent-ready` check. A row lists only what the skill's own text reads.
- **A value written into a skill that a heading sets**, such as "the default branch" for Base branch or a branch pattern for Branch name, counts as a read of that heading: the project's doc can change the value.
- **A sweep that greps every doc** for a name the diff changed, such as `code-review`'s stale-docs check, needs no doc in particular. Its rows name only the docs the skill names for it, such as the glossary.
- **A PR that changes what a skill reads** updates the skill's rows here.

| Skill | Doc | Headings | When | For |
|---|---|---|---|---|
| `scope` | Product doc | the whole doc | an idea | the actors and principles the idea touches |
| `scope` | Glossary | the whole doc | an idea | the terms the idea uses |
| `scope` | ADRs | the whole doc | an idea | the decisions in the area |
| `scope` | Tracker doc | Create, Read, Edit, Claim, Triage labels | the one-issue route, or an upgrade | filing the issue unassigned with `ready-for-agent`, and editing it until its check passes |
| `scope` | Dependencies doc | Pins, Finding upgrades, Reach, Guard, Fix forward | an upgrade or a security alert | listing what is outdated and shaping the upgrade issues |
| `scope` | Testing doc | Checks | an upgrade of dev tooling | its Verify: line, which names the full check |
| `scope` | Verify doc | Verify skill, Viewports | an upgrade | its Verify: line by reach: the features that import the dependency, or the whole feature map on every viewport |
| `scope` | Review-and-land doc | Risk list | an upgrade or a security alert | marking an override's issue important |
| `to-spec` | Product doc | the whole doc | always | the actors, and each user story's actor |
| `to-spec` | Glossary | the whole doc | always | the spec's terms |
| `to-spec` | ADRs | the whole doc | always | the decisions the spec keeps to |
| `to-spec` | Tracker doc | Create, Read, Claim | always | creating the spec, taking its claim for the dev, and reading it back |
| `to-spec` | Tracker doc | Comment, Source item | the idea came from an issue or a team item | linking the item the Effort came from |
| `to-spec` | Verify doc | Driving the app, Viewports | always | the seeded accounts and the viewports of the App lines |
| `to-spec` | Testing doc | Layers | always | the test layers, their seams and what the project mocks, for the spec's seams and Test lines |
| `to-spec` | Testing doc | Local stack | a count read from a freshly seeded stack | starting the stack |
| `to-tickets` | Product doc | the whole doc | always | the actors of each slice |
| `to-tickets` | Glossary | the whole doc | always | the tickets' terms |
| `to-tickets` | ADRs | the whole doc | always | the decisions in the area |
| `to-tickets` | Local notes | the whole doc | always | the code rules that name the collision points |
| `to-tickets` | Coding standards | the whole doc | always | the collision points the code rules' docs name |
| `to-tickets` | Tracker doc | Read, Create, Edit, Children, Blocking, Claim, Triage labels | always | reading the spec, filing the tickets unassigned as its children with their edges and `ready-for-agent`, and editing a ticket with a gap |
| `to-tickets` | Verify doc | Driving the app | always | the seed records each Verify: line names |
| `agent-ready` | Verify doc | Verify skill, Driving the app | always | which skill proves a Verify: line, and where the seed lives |
| `agent-ready` | Testing doc | Local stack | a count read from a freshly seeded stack | starting the stack |
| `agent-ready` | Tracker doc | Read, Children, Blocking, Triage labels, Claim | always | the issue's parent, siblings, edges, label and claim |
| `agent-ready` | Tracker doc | Edit | the writer closes a gap | editing the issue before the check runs again |
| `agent-ready` | Local notes | the whole doc | always | the finer collision points the code rules name |
| `agent-ready` | Coding standards | the whole doc | always | the finer collision points the project's docs name |
| `triage` | Tracker doc | Read, Create, Edit, Comment, Children, Claim, Triage labels, Category label, Close, Blocking, List and search, PRs as a request surface, Shareable link | always | finding, reading, labelling, commenting on and closing issues, filing a thread's own issue, leaving a ready issue unassigned, writing a `Blocked by:` line as a body's first line, and links the reporter can open |
| `triage` | Product doc | the whole doc | always | the actors and what the product promises |
| `triage` | Glossary | the whole doc | always | the brief's terms |
| `triage` | ADRs | the whole doc | always | the decisions in the area |
| `triage` | Verify doc | Verify skill, Driving the app, Evidence | a bug report, or a brief that names seed records | reproducing the bug on the worktree's own stack, the seed lookup, and where the verify skill saves the files to copy into the Evidence folder |
| `triage` | Testing doc | Local stack | a bug report | starting the worktree's stack |
| `triage` | Testing doc | Checks | a PR | running the relevant tests or commands |
| `triage` | Review-and-land doc | PR, Merge | a rejected enhancement | opening the PR that records it as out of scope |
| `wayfinder` | Tracker doc | Wayfinding operations, Create, Read, Edit, Children | always | the map, its child tickets and the frontier |
| `wayfinder` | Tracker doc | Claim, Comment, Close | working through the map | claiming and resolving a ticket |
| `wayfinder` | Review-and-land doc | PR | a research ticket | its `research/<name>` branch |
| `implement` | Local notes | the whole doc | always | the code rules |
| `implement` | Coding standards | the whole doc | always | the code rules |
| `implement` | Testing doc | Layers, Checks, Local stack | always | the loop's commands, the full check, and starting the stack |
| `implement` | Tracker doc | Read, Claim, Comment, Attachments, Close, Triage labels, Blocking, PR link | always | claiming the ticket, parking it, the closing comment with its Evidence, and closing it |
| `implement` | Tracker doc | Edit | the dev answered a stop on a ticket that isn't agent-ready | writing the brief into the ticket |
| `implement` | Tracker doc | Follow-ups, Create, Triage labels | it notices work outside the ticket | filing it as `needs-triage` |
| `implement` | Review-and-land doc | Risk list | always | the flags in the closing comment |
| `implement` | Review-and-land doc | PR, Merge | always | the Effort branch's name, and the base branch it merges in |
| `implement` | Dependencies doc | Pins, Finding upgrades, Reach, Guard, Fix forward | an upgrade ticket | bumping each pin in its one place, its Verify by reach, and the release-age guard |
| `tdd` | Testing doc | Layers, Checks, Local stack | always | the layers and their seams, what is mocked, the loop's commands, and starting a stopped service |
| `tdd` | Glossary | the whole doc | always | test names |
| `tdd` | ADRs | the whole doc | always | the decisions in the area |
| `tdd` | Tracker doc | Read | a ticket | its `Seams:` line and its parent spec |
| `tdd` | Tracker doc | Comment | a new seam | the dev's approval, or the seam decided unattended |
| `code-review` | Coding standards | the whole doc | always | the Standards axis |
| `code-review` | Local notes | the whole doc | always | the code rules, for the Standards axis |
| `code-review` | Review-and-land doc | Risk list | always | whether the Risk axis runs |
| `code-review` | Testing doc | Checks | always | the full check after the fixes |
| `code-review` | Tracker doc | Read | a ticket is passed, or the commits name an issue | the spec for the Spec axis, and its parent |
| `code-review` | Tracker doc | Comment | run by hand on a ticket | posting the report |
| `code-review` | Tracker doc | Follow-ups, Create, Triage labels | a finding outside the diff | filing it as `needs-triage` |
| `code-review` | Dependencies doc | Pins, Guard, Fix forward | the diff changes a lockfile or a pin | the dependency branch of the Standards axis |
| `code-review` | Glossary | the whole doc | always | finding a doc the diff made wrong |
| `code-review` | Review-and-land doc | Merge | "since the branch point" with no base named | the base branch it reviews since |
| `verify` | Verify doc | Verify skill, Driving the app, Viewports, Evidence, Keeping it current | always | the verify skill's path, the drivers, the viewports, what to capture, and who updates a feature file |
| `verify` | Tracker doc | Read | a light or full run | the ticket's Verify: line, or the spec's How we'll verify |
| `verify` | Tracker doc | PR link | a full run | the Effort issue and its PR |
| `verify` | Tracker doc | Comment, Attachments, Close | a light `PASS`, without hand-back | the closing comment with its Evidence, and closing the ticket |
| `verify` | Review-and-land doc | Merge | no base given | the base branch the change is measured from |
| `verify` | Testing doc | Local stack | a light or full run | leaving the stack up for the next Checkpoint |
| `create-verification-skill` | Verify doc | Verify skill, Driving the app, Viewports, Evidence, Keeping it current | always | where the skill goes and what it holds |
| `create-verification-skill` | Testing doc | Local stack | always | Launch, the health check, the ports, the logs and the teardown |
| `create-verification-skill` | Product doc | the whole doc | always | the users, their screens and the seeded accounts |
| `create-verification-skill` | Glossary | the whole doc | always | the feature files' names |
| `create-verification-skill` | Review-and-land doc | Production smoke | the verify doc gives the skill a production smoke | the smoke's lines |
| `create-verification-skill` | Review-and-land doc | PR, Merge | the Shared home | the PR's base branch and title |
| `maintain-verification-skill` | Verify doc | Verify skill, Driving the app, Viewports, Evidence, Keeping it current | always | the skill to maintain, its drivers, its viewports and its Evidence |
| `maintain-verification-skill` | Testing doc | Local stack | always | when the stack starts and is torn down |
| `maintain-verification-skill` | Product doc | the whole doc | always | what a feature promises, to tell drift from a product bug |
| `maintain-verification-skill` | Glossary | the whole doc | always | what a feature promises, and the feature files' names |
| `maintain-verification-skill` | Review-and-land doc | PR, Merge | a pass in the Shared home that changed the skill | the PR's title and its base branch |
| `maintain-verification-skill` | Tracker doc | List and search, Comment, Create, Follow-ups, Triage labels, Attachments | a product bug | finding or filing the bug with its screenshot |
| `pr` | Review-and-land doc | PR, Merge | always | the title, the body or the PR template, the base branch, and the merge Method for the Rollback form |
| `pr` | Review-and-land doc | Risk list, The important flag, Rollback | the final body | the important flag, who is asked to look, and the Rollback section |
| `pr` | Glossary | the whole doc | always | the body's terms |
| `pr` | Tracker doc | Read, Children, Close, PR link | always | the ticket list, each ticket's state, and the Effort line |
| `pr` | Tracker doc | List and search | an Effort with no children | the items that say they are part of it |
| `pr` | Tracker doc | Read, List and search | a review-and-land doc line that needs a tracker read or search, such as who is asked to look | running that read or search |
| `pr` | Tracker doc | Shareable link | a final body with follow-ups | a link to each follow-up, or its title on "None" |
| `ship` | Review-and-land doc | Risk list, The important flag, PR, Merge, Healthy, Production smoke, Watch, Rollback, Land's record | always | the Effort branch's name, the merge rules, who merges, and every After merge step or its "None" |
| `ship` | Testing doc | Layers, Checks, Local stack | always | which files are tests, the full check, and stopping the stack |
| `ship` | Tracker doc | Read, Children, Close, PR link | always | the Effort and its tickets, the Effort's name as its branch writes it, when it gives one, and closing the Effort after the merge where PR link says "None" |
| `ship` | Tracker doc | Create | finding the Effort branch by the id | how a branch name writes the id |
| `ship` | Tracker doc | List and search | an Effort with no children | the items that say they are part of it |
| `ship` | Tracker doc | List and search, Follow-ups | a pending contract step | filing it once, as a follow-up |
| `effort` | Tracker doc | Read, Children, Blocking, Claim, Comment, Close, Triage labels, Effort state, PR link | always | the Effort's tickets and their state, parks and answers, and closing what landed |
| `effort` | Tracker doc | Edit | the dev corrects the issue at the go-ahead | editing the correction in |
| `effort` | Tracker doc | Shareable link | a park or a stop for the dev | whether the dev answers at the desk, from the park's file path |
| `effort` | Tracker doc | List and search | an Effort with no children | the issues that say they are part of it |
| `effort` | Testing doc | Checks, Local stack | always | the full check, starting and stopping stacks, and the parallel cap |
| `effort` | Review-and-land doc | PR, Merge | always | the Effort branch's name, which it creates and finds by the id, its base branch, and Who merges, which an unattended run never acts on |
| `effort` | Glossary | the whole doc | an idea that `scope` drafts entries for | checking the drafts are in the artifact |
| `effort` | ADRs | the whole doc | an idea that `scope` drafts entries for | checking the drafts are in the artifact |
| `diagnosing-bugs` | Glossary | the whole doc | always | the modules' names |
| `diagnosing-bugs` | ADRs | the whole doc | always | the decisions in the area |
| `diagnosing-bugs` | Tracker doc | Read | a ticket | the target and its `Seams:` line |
| `diagnosing-bugs` | Tracker doc | Comment | a new seam | the dev's approval, as `tdd` asks for it |
| `diagnosing-bugs` | Verify doc | Verify skill, Driving the app, Evidence | a bug in the running app | reproducing it, and where its Evidence goes |
| `diagnosing-bugs` | Testing doc | Local stack | a bug in the running app | the worktree's own stack |
| `diagnosing-bugs` | Testing doc | Checks | called directly | the full check before it reports |
| `why` | Tracker doc | Read, Children, List and search, Close, PR link, Source item | always | the issue tracker as a source, its parent and sibling tickets, a duplicate's original, the issues a PR closes, and which team tracker counts as the project's own |
| `why` | ADRs | the whole doc | always | the recorded decisions as a source |
| `handoff` | Tracker doc | Read, PR link | always | the current state of each issue, and the PR it belongs to |
| `handoff` | Tracker doc | Comment, Shareable link, Claim | the reader is a colleague | posting the note on the issue, with links they can open, and how they take the issue |
| `handoff` | Glossary | the whole doc | always | the note's terms |
| `ketchup` | Tracker doc | Read | always | the current state of each issue |
| `prototype` | Tracker doc | Comment | a prototype for an issue | the pointer to the prototype's branch |
| `prototype` | Review-and-land doc | Merge | always | the default branch the prototype stays out of |
| `blast-radius` | Tracker doc | Read, PR link | always | the PR's Effort |
| `blast-radius` | Dependencies doc | Pins | always | the pinned version of a library the change calls |
| `blast-radius` | Review-and-land doc | Merge | always | the merge method, for whether a revert undoes the change |
| `source-driven-development` | Dependencies doc | Pins | always | the exact version the lockfile pins |
| `source-driven-development` | Review-and-land doc | Merge | always | the merge method, for what the merged history keeps |
| `source-driven-development` | Testing doc | Checks | always | the build and tests that end the change |
| `benchmark-checklist` | Testing doc | Checks | a change to keep or revert | the tests that must stay green |
| `upstream` | Tracker doc | Create, Triage labels | always | filing `needs-triage` issues |
| `upstream` | Review-and-land doc | PR, Merge | always | its branch, its PR's body, and the base branch |
| `retro` | Coding standards | the whole doc | always | the guardrails, and where a judgement-call lesson goes |
| `retro` | Local notes | the whole doc | always | the guardrails, and where every project lesson goes in a repo that didn't take kstack |
| `retro` | Testing doc | Layers, Checks, Local stack | always | the guardrails it holds, the check command a lesson can add to, and the full check before the push |
| `retro` | Tracker doc | every heading | always | the guardrails it holds, the session's issues, and filing work too big for the session |
| `retro` | Review-and-land doc | Risk list, The important flag, PR, Merge, Healthy, Production smoke, Watch, Rollback, Land's record | always | the guardrails it holds, its branch off the default branch, and its PR's body |
| `retro` | Verify doc | Verify skill, Driving the app, Viewports, Evidence, Keeping it current | always | the guardrails it holds |
| `retro` | Dependencies doc | Pins, Finding upgrades, Reach, Guard, Fix forward | always | the guardrails it holds |
| `retro` | Product doc | the whole doc | always | the guardrails it holds |
| `retro` | Glossary | the whole doc | always | the guardrails it holds |
| `retro` | ADRs | the whole doc | always | the guardrails it holds |
| `security-and-hardening` | Local notes | the whole doc | always | the tenancy rule and the code rules |
| `security-and-hardening` | Review-and-land doc | Risk list | always | the project's risky areas |
| `security-and-hardening` | Dependencies doc | Pins, Finding upgrades, Guard | always | the lockfile and package manager, the audit command, the install-script allowlist and the release-age guard |
| `security-and-hardening` | Coding standards | the whole doc | always | the project rules |
| `deprecation-and-migration` | Local notes | the whole doc | always | the migration and contract rules |
| `deprecation-and-migration` | Coding standards | the whole doc | always | the migration and contract rules |
| `deprecation-and-migration` | Review-and-land doc | Rollback | a migration | what a revert leaves in the database |
| `typescript-best-practices` | Coding standards | the whole doc | always | the project's standards, before the skill's own |
| `codebase-design` | Glossary | the whole doc | designing an interface twice | the domain's names in each design's brief |
| `codebase-design` | Local notes | the whole doc | an API design | the project's contract rules |
| `codebase-design` | Coding standards | the whole doc | an API design | the contract rules |
| `domain-modeling` | Glossary | the whole doc | always | challenging a term, and writing it down |
| `domain-modeling` | ADRs | the whole doc | recording a decision | numbering the new ADR |
| `bro` | Glossary | the whole doc | always | the restatement's terms |
| `setup` | Tracker doc | the title | the one-doc form writes a line that reads or searches tracker items | whether the tracker is local files, so the line goes through the tracker doc's Read or List and search |
| `setup` | Tracker doc | every heading, and the opening text | a set-up repo | the check: what is missing, the repo and its check before the first write and a local tracker doc's comment script included, what no longer matches, the core headings, and the Open list |
| `setup` | Testing doc | every heading | a set-up repo | the check |
| `setup` | Verify doc | every heading | a set-up repo | the check |
| `setup` | Review-and-land doc | every heading | a set-up repo | the check |
| `setup` | Dependencies doc | every heading | a set-up repo | the check |
| `setup` | Product doc | the path only | always | its index line, and dropping "(not written yet)" once the doc exists |
| `setup` | Glossary | the path only | always | its index line, and dropping "(not written yet)" once the doc exists |
| `setup` | ADRs | the path only | always | its index line, and dropping "(not written yet)" once the doc exists |
| `setup` | Coding standards | the path only | always | its index line, and dropping "(not written yet)" once the doc exists |
| `setup` | Local notes | the path only | always | its index line, and dropping "(not written yet)" once the doc exists |

## Reads with no doc or heading

What a skill reads today that no Project doc or heading holds. The issue that ports each skill settles it.

- **`agent-ready`'s "project's rule for new seams"**, which a run with no dev to ask follows (`skills/agent-ready/SKILL.md:31`). No shaped doc has a heading for it.
- **`effort`'s docs check reads this table** (`skills/effort/unattended.md`, Queue step 1), which belongs to the stack, not a project.
- **`triage` reads `.out-of-scope/*.md`** (`skills/triage/SKILL.md:77`), its own record, not a Project doc.
- **`bro` and `domain-modeling` read `GLOSSARY-MAP.md`** (`skills/bro/SKILL.md:11`, `skills/domain-modeling/SKILL.md:24`), which has no line in the index.
- **`code-review` reads spec files** under `docs/`, `specs/` or `.scratch/` (`skills/code-review/SKILL.md:31`).
- **`upstream` and `retro` read the Skill Ledger** (`skills/upstream/SKILL.md:14`, `skills/retro/SKILL.md:107`), which belongs to the stack, not a project. Its presence at `docs/skills.md` is how `upstream` tells the kstack repo. `retro` also checks that `git remote get-url origin` names the plugin's `repository` (`skills/retro/SKILL.md:107`).
- **`retro` reads the plugin's `.claude-plugin/plugin.json`** for the kstack repo's `repository` field (`skills/retro/SKILL.md:107`, `:117`), which belongs to the stack, not a project.
- **`retro` searches and files kstack issues with `gh issue ... --repo`** (`skills/retro/SKILL.md:118`, `:120`), because the kstack repo's tracker isn't the project's tracker doc.
- **PR, CI and merge commands**: skills run `gh pr` and `gh run` themselves. The Tracker contract keeps code-host operations out of the tracker doc, and the review-and-land doc holds the rules, not the commands.
- **The dev's own `~/.claude/CLAUDE.md`**, for the Runner and the visual tool (`skills/effort/runners.md:5`, `skills/verify/SKILL.md:120`, `skills/visuals/SKILL.md:13`, `skills/retro/SKILL.md:43`). It belongs to the dev, not the project.
- **`retro` reads two things in the project's `CLAUDE.md`**: whether it, or `AGENTS.md`, has the `## kstack` section, which tells a Shared-home project from one that didn't take kstack (`skills/retro/SKILL.md:108`), and how to make a worktree (`skills/retro/SKILL.md:95`).
- **`code-review` reads `CONTRIBUTING.md`** as a standards source (`skills/code-review/SKILL.md:39`), a repo file, not a Project doc.
- **`effort` reads the project's permission deny rules** (`skills/effort/runners.md:31`, `skills/effort/unattended.md:40`), which are settings, not a doc.
