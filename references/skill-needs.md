# Skill needs

Which skill reads which Project doc, and which of its headings. Three readers use this table:

- **`kstack:setup`**, to know what each doc must answer.
- **The step that writes one missing doc**: a skill that needs a shaped doc that is in neither home runs `kstack:setup <doc>` for it, then carries on.
- **The docs check before an unattended run**, which checks that each doc and heading the run's skills need exists in a home and isn't Open.

How to read a row:

- **Doc** is the doc's fixed name, as the index gives it. The five shaped docs have fixed headings; an own doc has none, so its row says "the whole doc".
- **Headings** are the doc's headings that the skill reads. A tracker doc heading is a tracker operation.
- **When** is "always", or the one branch of the skill that reads the doc. A run that never takes that branch doesn't need it.
- **An own doc that doesn't exist** is skipped, as each skill's own text says, and `kstack:domain-modeling` creates the glossary and the ADRs when it has something to write.
- **Local notes** stand in for the code rules of a repo whose `CLAUDE.md` has none, so a skill that reads the code rules reads Local notes too.

| Skill | Doc | Headings | When | For |
|---|---|---|---|---|
| `scope` | Product doc | the whole doc | always | the actors and principles the idea touches |
| `scope` | Glossary | the whole doc | always | the terms the idea uses |
| `scope` | ADRs | the whole doc | always | the decisions in the area |
| `scope` | Tracker doc | Create, Read, Triage labels | always | filing one agent-ready issue, or an upgrade issue, with `ready-for-agent` |
| `scope` | Dependencies doc | Pins, Finding upgrades, Reach, Guard, Fix forward | an upgrade or a security alert | listing what is outdated and shaping the upgrade issues |
| `scope` | Review-and-land doc | Risk list | an upgrade or a security alert | marking an override's issue important |
| `to-spec` | Product doc | the whole doc | always | the actors, and each user story's actor |
| `to-spec` | Glossary | the whole doc | always | the spec's terms |
| `to-spec` | ADRs | the whole doc | always | the decisions the spec keeps to |
| `to-spec` | Tracker doc | Create, Read, Claim, Comment | always | creating the spec, assigning it to the dev, linking the source item |
| `to-spec` | Tracker doc | Source item | the idea came from the team's tracker | linking the item the Effort came from |
| `to-spec` | Verify doc | Driving the app, Viewports | always | the seeded accounts and the viewports of the App lines |
| `to-tickets` | Product doc | the whole doc | always | the actors of each slice |
| `to-tickets` | Glossary | the whole doc | always | the tickets' terms |
| `to-tickets` | ADRs | the whole doc | always | the decisions in the area |
| `to-tickets` | Local notes | the whole doc | always | the code rules that name the collision points |
| `to-tickets` | Tracker doc | Read, Create, Children, Blocking, Triage labels | always | reading the spec, filing the tickets as its children with their edges and `ready-for-agent` |
| `agent-ready` | Verify doc | Verify skill, Driving the app | always | which skill proves a Verify: line, and where the seed lives |
| `agent-ready` | Testing doc | Local stack | a count read from a freshly seeded stack | starting the stack |
| `agent-ready` | Tracker doc | Read, Children, Blocking, Triage labels, Claim | always | the issue's parent, siblings, edges, label and claim |
| `triage` | Tracker doc | Read, Comment, Edit, Triage labels, Category label, Close, Blocking, List and search, PRs as a request surface | always | reading, labelling, commenting on and closing issues, and finding the ones to triage |
| `triage` | Product doc | the whole doc | always | the actors and what the product promises |
| `triage` | Glossary | the whole doc | always | the brief's terms |
| `triage` | ADRs | the whole doc | always | the decisions in the area |
| `triage` | Verify doc | Verify skill, Driving the app | a bug report | reproducing the bug on the worktree's own stack |
| `triage` | Testing doc | Local stack | a bug report | starting the worktree's stack |
| `wayfinder` | Tracker doc | Wayfinding operations, Create, Children, Blocking, Claim, Comment, Close | always | the map, its child tickets and the frontier |
| `implement` | Local notes | the whole doc | always | the code rules |
| `implement` | Testing doc | Layers, Checks, Local stack | always | the loop's commands, the full check, and starting the stack |
| `implement` | Tracker doc | Read, Claim, Comment, Attachments, Close, Triage labels, Blocking | always | claiming the ticket, parking it, the closing comment with its Evidence, and closing it |
| `implement` | Tracker doc | Follow-ups | it notices work outside the ticket | filing it as `needs-triage` |
| `implement` | Review-and-land doc | Risk list | always | the flags in the closing comment |
| `implement` | Review-and-land doc | PR, Merge | always | the Effort branch's name and the base branch it merges in |
| `implement` | Dependencies doc | Pins, Reach, Guard, Fix forward | an upgrade ticket | bumping each pin in its one place, and the release-age guard |
| `tdd` | Testing doc | Layers, Checks, Local stack | always | the layers and their seams, what is mocked, the loop's commands, and starting a stopped service |
| `tdd` | Glossary | the whole doc | always | test names |
| `tdd` | ADRs | the whole doc | always | the decisions in the area |
| `code-review` | Coding standards | the whole doc | always | the Standards axis |
| `code-review` | Local notes | the whole doc | always | the code rules, for the Standards axis |
| `code-review` | Review-and-land doc | Risk list | always | whether the Risk axis runs |
| `code-review` | Testing doc | Checks | always | the full check after the fixes |
| `code-review` | Tracker doc | Read | the commits name an issue | the spec for the Spec axis |
| `code-review` | Tracker doc | Follow-ups | a finding outside the diff | filing it as `needs-triage` |
| `code-review` | Dependencies doc | Pins, Reach, Guard, Fix forward | the diff changes a lockfile or a pin | the dependency branch of the Standards axis |
| `code-review` | Glossary | the whole doc | always | finding a doc the diff made wrong |
| `verify` | Verify doc | Verify skill, Driving the app, Viewports, Evidence | always | the verify skill's path, the drivers, the viewports, and what to capture |
| `verify` | Tracker doc | Read, Comment, Attachments, Close | a light run | the ticket's Verify: line, the closing comment with its Evidence, and closing the ticket |
| `create-verification-skill` | Verify doc | Verify skill, Driving the app, Viewports, Evidence, Keeping it current | always | where the skill goes and what it holds |
| `create-verification-skill` | Testing doc | Local stack | always | Launch, the health check, the ports, the logs and the teardown |
| `create-verification-skill` | Product doc | the whole doc | always | the users, their screens and the seeded accounts |
| `create-verification-skill` | Glossary | the whole doc | always | the feature files' names |
| `maintain-verification-skill` | Verify doc | Verify skill, Driving the app, Viewports, Evidence, Keeping it current | always | the skill to maintain, its drivers, its viewports and its Evidence |
| `maintain-verification-skill` | Testing doc | Local stack | always | when the stack starts and is torn down |
| `maintain-verification-skill` | Product doc | the whole doc | always | what a feature promises, to tell drift from a product bug |
| `maintain-verification-skill` | Glossary | the whole doc | always | what a feature promises, and the feature files' names |
| `maintain-verification-skill` | Review-and-land doc | PR, Merge | always | the PR's title and its base branch |
| `maintain-verification-skill` | Tracker doc | List and search, Comment, Create, Triage labels, Attachments | a product bug | finding or filing the bug with its screenshot |
| `pr` | Review-and-land doc | Risk list, The important flag, PR, Merge, Rollback | always | the title, the body, the important flag and who is asked to look, and the Rollback section |
| `pr` | Verify doc | Evidence | always | where full Verify's Evidence is |
| `pr` | Glossary | the whole doc | always | the body's terms |
| `pr` | Tracker doc | Read, Children, Close, PR link, Source item, Follow-ups | always | the ticket list, each ticket's state, the closing line, and the follow-up titles |
| `ship` | Review-and-land doc | Risk list, The important flag, Merge, Healthy, Production smoke, Watch, Rollback, Land's record | always | the merge rules and every After merge step |
| `ship` | Testing doc | Checks, Local stack | always | the full check, and stopping the stack |
| `ship` | Tracker doc | Read, Children, PR link, Close | always | the Effort's tickets, and closing the Effort when PR link says None |
| `ship` | Tracker doc | List and search, Follow-ups | a pending contract step | filing it once |
| `effort` | Tracker doc | Read, Edit, Children, Blocking, Claim, Comment, Close, Triage labels, Effort state, PR link | always | the Effort's tickets and their state, parks and answers, and closing what landed |
| `effort` | Testing doc | Checks, Local stack | always | the full check, starting and stopping stacks, and the parallel cap |
| `effort` | Review-and-land doc | PR, Merge | always | finding the Effort branch by its name, and its base branch |
| `effort` | Glossary | the whole doc | an idea that `scope` drafts entries for | checking the drafts are in the artifact |
| `effort` | ADRs | the whole doc | an idea that `scope` drafts entries for | checking the drafts are in the artifact |
| `diagnosing-bugs` | Glossary | the whole doc | always | the modules' names |
| `diagnosing-bugs` | ADRs | the whole doc | always | the decisions in the area |
| `diagnosing-bugs` | Verify doc | Verify skill, Driving the app, Evidence | a bug in the running app | reproducing it, and where its Evidence goes |
| `diagnosing-bugs` | Testing doc | Checks | called directly | the full check before it reports |
| `why` | Tracker doc | Read, List and search | always | the issue tracker as a source |
| `handoff` | Tracker doc | Read, Comment | the reader is a colleague | posting the note on the issue |
| `handoff` | Glossary | the whole doc | always | the note's terms |
| `retro` | Coding standards | the whole doc | always | where a judgement-call lesson goes |
| `retro` | Local notes | the whole doc | always | the guardrails, and where a lesson goes in a repo that refused kstack |
| `retro` | Testing doc | Checks | always | the check command a lesson can add to |
| `security-and-hardening` | Local notes | the whole doc | always | the tenancy rule and the code rules |
| `security-and-hardening` | Review-and-land doc | Risk list | always | the project's risky areas |
| `security-and-hardening` | Dependencies doc | Guard | a dependency change | the install-script allowlist and the release-age guard |
| `deprecation-and-migration` | Local notes | the whole doc | always | the migration and contract rules |
| `typescript-best-practices` | Coding standards | the whole doc | always | the project's standards, before the skill's own |
| `codebase-design` | Glossary | the whole doc | always | the domain's names |
| `codebase-design` | Local notes | the whole doc | an API design | the project's contract rules |
| `domain-modeling` | Glossary | the whole doc | always | challenging a term, and writing it down |
| `domain-modeling` | ADRs | the whole doc | always | recording a decision |
| `bro` | Glossary | the whole doc | always | the restatement's terms |
