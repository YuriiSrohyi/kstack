---
name: agent-ready
description: Agent-ready, the bar an issue clears before an agent takes it with no one to ask: the brief, test seams, a Verify: line and its shape. Use when writing a ticket, or checking whether an issue is agent-ready.
---

An issue is **agent-ready** when an agent can take it in a fresh session and finish it with no one to ask. It has four parts: the brief, its seams, a Verify: line and its shape. An item that falls short is a **gap**, and an issue with any gap is not agent-ready.

The project's specifics live in its Project docs: the verify doc says which skill proves a Verify: line and where the seed lives, and the tracker doc's Read, Edit, Children, Blocking, Triage labels and Claim headings say how this tracker holds each part of the shape. The code rules name the finer collision points. Find each Project doc by its name, as `${CLAUDE_PLUGIN_ROOT}/references/project-docs.md` says. Read them where an item below needs them.

## The brief

The brief is the **contract** the agent builds to. We write it as the issue body. For an issue someone else filed, triage posts it as a comment with an `## Agent brief` heading, and that comment is the contract; the body and the discussion are context. With several, the latest is the contract. With no such comment, the body is the contract.

The issue may wait days while the code moves, so the brief describes behaviour and interfaces, which last, and leaves file paths and line numbers out. It says what the system does; the agent explores fresh and makes its own implementation calls.

Its sections, in this order:

- **Summary**: one line on what needs to happen.
- **Current behavior**: what happens now. For a bug, the broken behaviour.
- **Desired behavior**: what happens after, with its edge cases and error conditions where it has any.
- **Key interfaces**: the types, procedures, events or config shapes that change, and how. Leave the section out only when nothing but text, styling or config values changes.
- **Acceptance criteria**: a checklist where each criterion is checkable on its own, so a reader can mark it pass or fail without the others. "Sending the form with no email shows 'Email is required' and saves nothing" is one; "the form works" is a gap.
- **Out of scope**: the adjacent work this ticket leaves alone.

## Seams

A **test seam** is the interface a test drives the change through. Every ticket has a `Seams:` line, and a ticket without one has a gap. Each seam on it says what it catches and what it misses, so the implementer knows what the tests prove and what is left to the Verify: line. Each catch is a behaviour a test can observe through that seam once this ticket and its blockers are built. A catch that needs a later ticket's code, such as a read that ticket adds, is a gap: move it to the ticket that builds it.

- **Pre-agreed**: a seam the spec names, or the ticket names with the dev's agreement.
- **Existing**: reusing a seam the codebase already tests through needs no approval, even when the ticket adds a function to it.
- **New**: any other seam is a new public interface, so the dev approves it, in the spec or a comment on the issue, before the ticket is agent-ready. A run with no dev to ask follows the project's rule for new seams.
- **None**: a ticket with nothing to test, such as copy, styling or config, says `Seams: none: <why>`. It skips `tdd`; the project's check and its Verify: line still apply.

## The Verify: line

Every ticket has a `Verify:` line, and a ticket without one has a gap. It is the user-facing proof on the worktree's own stack: where, as whom, what the user does and what they see. A ticket with nothing user-facing says `Verify: none: not user-facing`.

It names every fixture or seed record the proof needs: the account, the records, the state they're in. Look each one up in the project's seed. Work out each count or state the line expects (a total a page shows, the state a record is in) from the seed's code, or read it from a freshly seeded stack: a rule in the code can change what a list of records or a doc quoting a count suggests. When the data doesn't exist yet, creating it belongs to this ticket, written into its acceptance criteria, or to a ticket that blocks it. A Verify: line that rests on data neither provides is a gap, because the proof can't run.

A line with a speed target says how to measure it: the statistic, over how many runs, and what else the machine runs meanwhile. It gives the floor too, the same measurement without the code under test, and the target sits above it. Anything less is a gap.

## Shape

- **Size**: one fresh session can build, test and verify it. Scope too vague to size is a gap.
- **Parent**: a child of its spec, when there is one, as the tracker doc's Children says.
- **Edges**: every dependency is a blocking edge, as the tracker doc's Blocking says. Where Blocking says None, the edge is the ticket's `Blocked by:` line, with the blocker's id: one of the top lines where the tracker doc's file format has them, as on local files, and otherwise the first line of its body. A dependency in any other prose, such as "depends on #12" in the brief, is a gap. So is a missing edge between this ticket and another open ticket of the same spec, when both write the same **collision point**, as the opening of `${CLAUDE_PLUGIN_ROOT}/skills/to-tickets/SKILL.md` defines it, down to any finer point the project's docs name. An edge counts in either direction, directly or through other tickets. Sharing any other file, such as a page component, is no gap: git merges it.
- **Label**: the `ready-for-agent` role, as Triage labels maps it.
- **Claim**: nobody holds it, as Claim reads it, until an agent claims it to build.

## Checking an issue

Run these steps when asked whether an issue is agent-ready, or before taking one on.

**A fresh reader checks an issue or brief comment you wrote.** You read your own issue as the design you meant, so start a subagent for the check. Its prompt holds the tracker doc's path, the issue ids as that doc reads them, the repo path and this brief: "Check each issue against `kstack:agent-ready` (`${CLAUDE_PLUGIN_ROOT}/skills/agent-ready/SKILL.md`, its Checking an issue). Read each issue, its parent spec and each blocker as the tracker doc's Read and Blocking say, so you know what is built when the issue starts. Read the code around each seam and the seed itself; trust no count or claim the issue makes. Return each issue's report. Edit nothing. Make no tracker call to find an item this brief doesn't locate." That locates each issue, as `${CLAUDE_PLUGIN_ROOT}/references/project-docs.md`'s Briefing a subagent says. One subagent checks all the issues of one run. After you edit an issue for its gaps, a fresh subagent checks it again. With no Agent tool, check inline and say so in Not done.

1. **Read** it in full, as the tracker doc's Read says: body, comments, labels, claim, parent, and its edges through Blocking or its `Blocked by:` line. For a child ticket, list its open siblings as Children says, and read their edges too. **Done when** you know which text is the contract and have read every one of those fields.
2. **Check** every item against it: each brief section, the `Seams:` line, each seam on it and each catch it claims, the `Verify:` line and the seed lookup for each record and each count it needs, each shape line. **Done when** every item is marked holds or gap.
3. **Report** the verdict, `agent-ready` or `not agent-ready: <n> gaps`, then one line per item: holds, or the gap and who closes it. The writer closes a missing section, criterion, line or edge; the dev closes a new seam's approval; this ticket or a blocker closes missing seed data. **Done when** every item has its line, so a reader sees every gap at once, followed by a **Not done** list: each item you couldn't check, such as a seed you couldn't find, with why.

The check reports and leaves the issue as it is; the caller decides what the gaps mean.

## Writing a ticket

Write the body to this template, so a check finds every item where it looks:

```markdown
## Summary

<one line>

## Current behavior

## Desired behavior

## Key interfaces

- `<TypeOrProcedure>`: <what changes and why>

## Acceptance criteria

- [ ] <checkable on its own>

## Out of scope

- <adjacent work left alone>

Seams:
- <seam>: catches <what>; misses <what>.

Verify: <where, as whom, what the user does, what they see>
```
