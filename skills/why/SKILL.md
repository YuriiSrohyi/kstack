---
name: why
description: "Explains why code is the way it is, with cited evidence and calibrated confidence. Use for 'why does X work this way', 'why we picked Y', design rationale, regressions, postmortems, or data-backed thresholds. For runtime behavior, use kstack:how."
---

# Why

Investigate the motivation and intent behind code. The companion `kstack:how` skill answers what the code does and how it works. `why` answers what forces led to its shape.

## Subagents

Every spawn is an `Agent` call with `subagent_type: general-purpose` and `model` left unset, so it runs on the session model. A general-purpose subagent keeps the session's MCP tools, which the MCP-backed investigators and the synthesizer's citation spot-checks need. Investigators and the synthesizer write nothing: no files, no commits, no comments, no change to external state.

**When you run as a subagent**, because a parent session or a skill such as `kstack:teach` or `kstack:diagnosing-bugs` dispatched you, investigate inline, since subagents can't start subagents, even when an `Agent` tool is in your tool list: do each spawn below yourself, one after another. Each investigator becomes a pass through its one source that leaves notes in the investigator prompt's output format, and the synthesizer becomes the pass that writes the answer from all the notes.

## Operating Posture

Operate as a **careful, cautious, and precise investigator**. Be honest about what you know vs what you're inferring. Read [`references/epistemics.md`](references/epistemics.md) for the full confidence framework and phrasing guide. The synthesizer must follow it.

## Step 1. Understand the Target and the Question

The **target** is usually a chunk of code, a pattern, a feature, or a named design decision. The **question** is usually a design rationale, a tradeoff, a motivating edge case, an external constraint, dead code, or a broad history sweep.

If the target is vague ("why do we do it this way?" with no clear referent), make your best guess from conversation context (open files, recent edits, what was just discussed). State your interpretation briefly so the user can redirect if you're off, then proceed.

**Done when**: you've stated the target and the question in a line each.

## Step 2. Establish the Code Anchor

Before spawning investigators, build the seed context inline: file paths and line ranges, key symbols (functions, classes, constants), the last few commits touching the target, PR numbers from merge commits (pattern `(#1234)` in the subject line), and any linked ticket IDs. Run `git blame -L <start>,<end> <file>` for last-touch commits, `git log --follow -p -- <file>` for full history with patches through renames, `git log --oneline -20 -- <file>` for recent commits with PR numbers visible, and `git log -1 --format=%B <commit>` to extract PR numbers. Then pull the PR bodies and discussion for any substantive commit: `gh pr view <number> --json title,body,author,createdAt,mergedAt,labels,closingIssuesReferences,comments,reviews`. This anchor goes to every investigator and to the synthesizer.

**Done when**: the anchor holds the target's files and line ranges, its symbols, the commits from `git blame` and `git log`, and the PR numbers and ticket IDs they name, with a `gh pr view` read for each substantive commit's PR. A commit with no PR is part of the anchor too: say it has none.

## Step 3. Spawn Parallel Investigators

**Default to the full parallel investigation.** The goal is a complete coverage map, not a minimal one. Document the null, don't skip the search.

### Discovery

Before spawning investigators, list the MCP servers connected to this session: their tools appear as `mcp__<server>__<tool>`, in your tool list or in the deferred-tool list that ToolSearch loads from, and a server still connecting appears through a ToolSearch for its name.

Map each source to one evidence category:

1. Source control history
2. Issue / ticket tracker
3. Long-form documents
4. Real-time team chat
5. Infrastructure observability
6. Error / exception tracking
7. Product analytics warehouse

Two categories are always available. **Source control** is git and `gh`. The **issue tracker** is the one the project's tracker doc names (`${CLAUDE_PLUGIN_ROOT}/references/project-docs.md` says how to find it), through its CLI (such as `gh` for GitHub Issues) or its MCP. Together they answer for any project.

The other five run only when an MCP for that category is connected. Classify each connected MCP using its name, server instructions, tool names, and resource descriptors. If an MCP could fit more than one category, choose the one matching its primary evidence. Record ambiguous cases in the coverage map. Search only the project's own sources: an MCP connected to something the project doesn't use, such as a personal chat account or another team's tracker, is skipped with that reason.

Spawn one investigator per category that has a source, all in a single message so they run concurrently, each owning exactly one tool or MCP. Don't ask one agent to cover multiple MCPs.

Each investigator's prompt is [`references/investigator-prompt.md`](references/investigator-prompt.md) filled in, plus:
- the category playbook from `references/sources/`, adapted for the selected tool or MCP from the examples in [`references/source-playbook.md`](references/source-playbook.md)
- `references/sources/incident-postmortem.md` **if the target code looks defensive** (null checks, retry logic, timeout handling, rate limiting, feature flags, egress guards, OOM handlers)
- the code anchor and the user's original question
- since the prompt names ticket ids: the tracker doc's path for the tracker investigator, and for every other investigator the tracker-call line, as `${CLAUDE_PLUGIN_ROOT}/references/project-docs.md`'s Briefing a subagent says

### Investigator roster, one per available evidence category

Each category below is uniquely positioned to surface one shape of "why", shown after "Best at". Use it to know what to expect back, to name a gap when a category returns empty, and, only in the rare provably-irrelevant case, to justify a skip.

1. **Source control** (git history, `gh` for PRs, code comments, tests). Always spawn, the only guaranteed source. Best at *implementation-time rationale captured during review*.
2. **Issue / ticket tracker** (the project's tracker: GitHub Issues through `gh`, or e.g. a Linear, Jira, Plane or Shortcut MCP). Always spawn. Best at *the product or business forcing function*. Strongest when the why is external to engineering.
3. **Long-form documents** (e.g. Notion, Confluence, Google Docs, Coda MCP). Best at *long-form design rationale*, written out before it becomes code.
4. **Real-time team chat** (e.g. Slack, Discord, Microsoft Teams, Mattermost MCP). Best at *real-time deliberation that never reached a doc*. Especially important when the source control, ticket, and doc paper trail is thin.
5. **Infrastructure observability** (e.g. Datadog, New Relic, Honeycomb, Grafana, Splunk MCP). Best at *infrastructure and runtime reality that motivated the code*. Strongest when the target reacts to an infra signal (timeouts, retries, rate limits, circuit breakers).
6. **Error / exception tracking** (e.g. Sentry, Rollbar, Bugsnag, Airbrake MCP). Best at *the specific exceptions and error trajectories that motivated defensive or corrective code*. Strongest for catch blocks, null guards, type checks, retries, and other defenses.
7. **Product analytics warehouse** (e.g. Databricks, Snowflake, BigQuery, ClickHouse, dbt, Redshift MCP). Best at *product and data reality that shaped the code*. Strongest for flag-gated code, experiment-driven ships, data migrations, and "where did this number come from" questions.

### When to skip an investigator

Only with an **explicit, written justification** that goes in the final Sources Consulted. Four valid reasons:

- **No MCP is available for that category** in this environment. Flag it as a gap, not a choice: "Real-time team chat skipped. No matching MCP available, so the conversational record was not searchable."
- **The connected MCP isn't the project's**: "Real-time team chat skipped. The connected Telegram MCP is a personal account, not this project's chat."
- **The source is provably irrelevant**, not just "probably irrelevant." A high bar: "Error / exception tracking skipped. Target is a build-time script with no runtime code path."
- **The caller narrowed the ask** to named sources, as `kstack:teach` does to keep a run short: "Long-form documents skipped. The ask was narrowed to git and the tracker."

If your scope assessment suggests a single-commit trivial target where the PR description already contains the complete answer, you may answer inline **only after** confirming all seven available category searches would be redundant. Say so explicitly. This should be rare.

**Done when**: every category has an investigator that returned findings, or a written skip reason.

## Step 4. Synthesize

Spawn one synthesizer. It gets:
1. The investigator findings, including any null results and any categories skipped with justification
2. The code anchor
3. The user's original question
4. The epistemics framework: the full text of `references/epistemics.md`
5. The synthesizer prompt template from [`references/synthesizer-prompt.md`](references/synthesizer-prompt.md)
6. The tracker doc's path and the tracker-call line, since the anchor and the findings name ticket ids, which its spot-checks read as the tracker doc's Read says (`${CLAUDE_PLUGIN_ROOT}/references/project-docs.md`, Briefing a subagent)

**Done when**: the synthesizer has returned the answer in the output format, with a line in Sources Consulted for every category.

## Step 5. Present

Present the synthesizer's output to the user. You may lightly edit for clarity or add context from the conversation, but **do not rewrite the confidence language**. That language is its section headings (see Output Format), the `[Direct]`, `[Supported]` and `[Inferred]` tag on each claim, and the hedges: present all three as the synthesizer wrote them.

End with a **Not done** list: each step you skipped or did differently, with why, such as investigating inline inside a subagent or answering a trivial target inline. A category skip is already in Sources Consulted, so it doesn't repeat here. Write "Not done: none" when nothing applies.

**Done when**: the user, or the caller, has the answer under the synthesizer's headings, every claim still tagged, and its Not done list.

## Output Format

The structure is the one in `references/synthesizer-prompt.md`: The Question, The Code in Question, What We Found, What We Can Reasonably Infer, Competing Hypotheses, What We Don't Know, Sources Consulted, Confidence Summary. Adapt as needed, but keep the confidence separation intact, and keep Sources Consulted as one line per investigator, including the ones that returned nothing or were skipped, with the reason.

After Sources Consulted, if the user's `why` question is a precursor to changing this code, convert the lineage findings into a Preserve / Change / Avoid / Risk constraint set for planning the change.

## Common Failure Modes to Avoid

- **Recency bias**. Assuming the most recent commit is authoritative. The current shape is often the accretion of many earlier decisions. Trace back.
