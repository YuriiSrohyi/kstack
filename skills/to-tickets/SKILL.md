---
name: to-tickets
description: Tickets, the slicing of a spec into agent-ready tracer-bullet child tickets with blocking edges, collision edges included. Use when a spec needs its tickets, or to break a plan or the conversation into tickets.
argument-hint: "[--effort] [<spec id> | spec path]"
---

Break a spec into **tickets**: tracer-bullet vertical slices, each one agent-ready and each declaring the tickets that **block** it. A ticket's blockers are its edges, and there are two kinds:

- A **need** edge: the ticket builds on the other ticket's code.
- A **collision** edge: both tickets write the same **collision point**, so they can't run at the same time, even when neither needs the other's code. `kstack:effort` runs every unblocked ticket of a Wave in parallel, each on its own sub-branch, and trusts the graph you write: a missing collision edge is two tickets merging into one conflict.

A collision point is a **generated file** (a migration journal, a schema snapshot) or a **public interface** (an API contract, a module's exported surface). Shared mutable state serializes. A ticket writes a public interface when it adds, changes or removes anything on it, a new procedure or a new export included, so two tickets that each add their own procedure to one contract collide. Each API contract and each module's exported surface is one collision point, unless the project's docs name a finer one. A file two tickets edit by hand, such as a page component, is no collision point: git merges it.

The project's Project docs hold its specifics: the tracker doc's Read, Create, Edit, Children, Blocking, Claim and Triage labels headings, the product doc, the glossary and the ADRs, and the code rules that name its generated files and contracts. Find each Project doc by its name, as `${CLAUDE_PLUGIN_ROOT}/references/project-docs.md` says. Each tracker step below names the heading it follows. Load `kstack:agent-ready` before the first ticket you write: it is the bar every ticket clears.

## Modes

- **Hands-on**, the default: the dev is in the session and approves the breakdown at step 4.
- **Effort**: the argument starts with `--effort`, which is how `kstack:effort` calls this skill. The go-ahead was given on the spec, so show the breakdown and publish it without waiting.

## 1. Read

Read the spec in full, as the tracker doc's Read says: its body, comments and labels, and the tickets it already has, listed as Children says. Or read the spec in the conversation. Then the product doc, the glossary, the ADRs in the area and the code the spec touches. Use the glossary's terms in every ticket.

Find the project's collision points in its code rules: which files are generated, which interfaces are contracts, and any finer point they name. Look for a **prefactor** too: "make the change easy, then make the easy change".

Tickets the spec already has stay as they are: slice only what they leave uncovered, and say so in the breakdown. They still take part in step 3's edges, because a new slice can need or collide with one.

**Done when** the chat lists the spec's user stories, its How we'll verify lines, its test seams, and each collision point with the doc or rule that names it.

## 2. Slice

Cut the work into **tracer bullets**:

- Each slice cuts a narrow but complete path through every layer it needs (schema, API, UI, tests): vertical, never one layer.
- A finished slice is demoable or verifiable on its own.
- A prefactor is its own slice, first.

**Split a slice** when any of these holds:

- it needs more than one fresh session to build, test and verify;
- it takes more than three acceptance criteria;
- it touches two independent subsystems;
- its title has "and" in it.

**Wide refactors** are the exception to vertical slicing. A wide refactor is one mechanical change (rename a column, retype a shared symbol) whose blast radius fans across the codebase, so no vertical slice can land green. Sequence it as **expand–contract**: an expand ticket adds the new form beside the old; migrate tickets move the call sites in batches sized by blast radius (per package, per directory), each blocked by the expand; a contract ticket deletes the old form, blocked by every batch. When even a batch can't stay green alone, the batches share an integration branch and all block a final integrate-and-verify ticket, the only one that promises green. When the old form is something deployed code or clients still use, such as a column or an API procedure, the contract step belongs to a later Effort, as `deprecation-and-migration` says: file no contract ticket, and name the pending step in the report.

Carry the spec into the slices: every user story and every How we'll verify line lands on a slice, each glossary or ADR edit the spec carries becomes an acceptance criterion on the slice that first uses the term, and a spec's Migration safety lands on the slice that writes the migration.

**Done when** every user story and How we'll verify line maps to a slice, and every slice clears all four split tests.

## 3. Edges

The spec's existing tickets are nodes here too, ahead of the new slices. Every edge goes on a new slice, so the existing ones stay as they are.

- **Need edges**: give each slice an edge to every slice or existing ticket whose code it builds on.
- **The order**: one order for the whole graph. Each node comes after everything it needs, directly or through another node; slicing order breaks the ties. Every chain below follows it, so chains can't loop.
- **Collision edges**: for each collision point, list every slice and existing ticket that writes it. Two or more make a **chain**: put them in the order and block each one by the one before it.

**Done when** the chat has a table of every slice and existing ticket with each of its edges marked `needs` or `collides: <collision point>`, every collision point with two or more of them is a chain, and the graph has no cycle.

## 4. Breakdown

Show the breakdown as a numbered list in dependency order, blockers first. For each slice:

- **Title**: short, in the glossary's terms.
- **Blocked by**: each edge with its kind, or "none".
- **Delivers**: the end-to-end behaviour it makes work.
- **Seams** and **Verify**: in one line each.

Then the **first frontier**: the slices with no blockers, which `kstack:effort`'s first Wave runs together.

A slice's seams come from the spec's test seams, which are pre-agreed, or are seams the codebase already tests through. Any other seam is new.

**Hands-on**: ask whether the granularity is right, whether each edge truly gates its ticket, which slices to merge or split, and put each new seam to the dev. Fold the answers in and show the whole breakdown again, until the dev approves it.

**Effort**: show it and go on. A new seam goes on the ticket as `<seam> (new, approval at Implement): catches …; misses …`, and `kstack:implement` asks for it at its gate.

**Done when** the breakdown is in the chat with its first frontier, and in Hands-on mode the dev's approval follows it.

## 5. Publish

Write each ticket body to `agent-ready`'s template:

- the brief describes behaviour and interfaces, and leaves file paths and line numbers out. One exception: a snippet from a prototype that pins a decision better than prose (a state machine, a schema, a type shape) goes in trimmed to the decision, marked as from the prototype;
- `Seams:` from step 4, each with what it catches and misses. A seam the dev approved in step 4 says `(new, approved by @<dev> in to-tickets)`;
- `Verify:` from the spec's How we'll verify line for this slice, naming each seed record it needs. Look each one up in the project's seed, and work out each count or state it expects from the seed's code, as `agent-ready`'s Verify: line says; data the seed lacks is an acceptance criterion of this ticket or of a ticket that blocks it.

File the tickets in dependency order, blockers first, so every edge can name a real ticket. Give each the shape `agent-ready` asks for, each part as its tracker doc heading says:

- **Create** the ticket, and make it a child of the spec as **Children** says, when the spec is on the tracker. On local files, Children is the ticket's place: a file in the Effort's folder.
- **Blocking**: one edge for each edge in the table. When Blocking says None, write the edges as a `Blocked by:` line instead, with each blocker's id, such as `Blocked by: k13, k15`, or `Blocked by: none`: one of the top lines where the tracker doc's file format has them, and otherwise the first line of the ticket's body. Name this fallback in the report.
- **Triage labels**: the `ready-for-agent` role.
- **Claim**: nobody holds it.

Leave the spec itself as it is.

Then run `kstack:agent-ready`'s **Checking an issue** on every filed ticket, as its own pass after filing, through the fresh reader that skill starts for an issue you wrote. It reads each ticket back as Read says. Edit each ticket that has a gap, as Edit says; a missing edge in a `Blocked by:` top line is rewritten in that line, since Edit leaves the top lines as they are. Then have a fresh reader check the edited ones again, until each reports agent-ready. A draft you checked before filing still gets this pass, because the tracker holds what the next session reads. In Effort mode, a new seam awaiting approval at Implement is the one gap a ticket may keep.

**Done when** every slice is a filed ticket with its role, a child of the spec when the spec is on the tracker, its edges read back from the tracker (through Blocking, or its `Blocked by:` line) match the step 3 table, and the fresh reader's last check of each filed ticket reports agent-ready, or only that new-seam gap in Effort mode.

## 6. Report

End with:

- each ticket with its id and its link or path, in dependency order;
- the edge table, each edge marked `needs` or `collides: <collision point>`;
- the first frontier;
- how the edges were written: through Blocking, or as `Blocked by:` lines because Blocking says None;
- each contract step left to a later Effort, or none;
- each ticket's `agent-ready` verdict, and each new seam with who approves it;
- **Not done**: every step you skipped or did differently, with why.

**Done when** the report is in the chat with every item, its Not done list included.
