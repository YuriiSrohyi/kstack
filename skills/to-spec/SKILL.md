---
name: to-spec
description: Spec, the Effort's contract. Turns the design agreed in this conversation into a spec with user stories, test seams, How we'll verify and, for a schema change, Migration safety. Use when a design is agreed and needs a spec.
argument-hint: "[--effort] [<design | issue>]"
---

Turn the agreed design into a **spec**: the issue that is the Effort. The tickets are cut from it, every Checkpoint reviews against it, and the tail's full Verify proves its How we'll verify on the finished feature.

The spec is a **synthesis**: the design is already agreed, in this conversation or in the issue the argument names, so you write it up rather than interview the dev. The one question a spec can carry to the dev is a new seam's approval (step 2).

## Modes

- **Hands-on**, the default: the dev is in the session and approves any new seam before you publish.
- **Effort**: the argument starts with `--effort`, which is how `kstack:scope --effort` calls this skill under `kstack:effort`. The dev's go-ahead comes after, on the published spec, so publish without asking, and mark each new seam so that go-ahead approves it.

## 1. Gather

Find each Project doc by its name, as `${CLAUDE_PLUGIN_ROOT}/references/project-docs.md` says. Read the product doc, the glossary and any ADR in the area, and the testing doc's Layers: the project's test layers, the seam each one tests at, and what the project mocks. Then read the code the design touches. Read the tracker doc's Create, Read and Claim headings, which publish the spec, and Comment and Source item when the idea came from an issue or a team item. Each tracker step below names the heading it follows.

Collect the design from the conversation, or from the issue the argument names, read as Read says: the restate, every decision with its reason, each glossary or ADR edit with its text, each prototype with its branch and the question it settled, and the issue the idea came from.

**The team's item.** When the idea came from an item in the team's own tracker, such as a Jira or Linear key, read it as the tracker doc's Source item says. The spec then carries a `Source:` line that names it. When Source item says the Efforts start in this tracker, or says None, no spec has a `Source:` line: link an issue of this tracker under Further Notes, as step 5 says.

A call the spec needs that the design leaves open gets decided here, from the product doc, the glossary and the code, and goes into the spec marked "decided in the spec", with its reason, so the dev's read of the spec catches it.

**Done when** the chat names the actors and principles the design touches, in the product doc's words; the glossary terms it uses; the test layers, in the testing doc's words, or that it has none; every decision and the calls decided here; each glossary or ADR edit; each prototype; and the item the idea came from, or none.

## 2. Seams

Sketch the **test seams**: the interfaces the tests will drive the feature through, each naming the layer it sits at, in the testing doc's words. Prefer existing seams to new ones, and the highest seam that reaches the behaviour; the fewer seams the better, and one is ideal. Each seam says what it catches and what it misses, so the tickets know what the tests prove and what is left to How we'll verify. What the project mocks, as the testing doc gives it, is part of what a seam misses. A seam's kind comes from `agent-ready`'s rule below, whatever layer it sits at.

**No layers**: when the testing doc is not used, or its Layers says None, a seam names no layer: leave out the template's `, at the <layer> layer`. Say so in Not done.

**An unlisted layer**: when Layers lists layers and a seam sits at none of them, name its layer in the code's words. Not done names the gap in Layers.

Seams follow the rule in `kstack:agent-ready`. Load it now: it defines pre-agreed, existing and new seams, and the ticket template the tickets will copy these seams into.

- **Existing** seams need no approval.
- **New** seams wait for the dev:
  - **Hands-on**: put the new seams to the dev, each with what it catches and misses and the existing seam you'd use instead, and wait for an explicit yes. A correction gets folded in and the seams shown again.
  - **Effort**: mark each one `new, approved by the go-ahead on this spec`.

**Done when** every seam has its kind, its catches and misses, and its layer when the testing doc has layers, and every new seam has the dev's explicit yes in the chat (Hands-on) or its mark (Effort).

## 3. How we'll verify

Write the spec's **done-predicate**: the lines that pass or fail on the finished feature. The tail's full Verify hands this section alone to a fresh subagent, with the project's verify skill and none of this conversation, so each line stands on its own.

- **Test** lines name the seam and the behaviour the test asserts through it: "Test: through the Orders module interface, a second refund of the same Order is refused."
- **App** lines are a check on the running app, written like a ticket's Verify: line: the viewport, the actor and seeded account, what they do, what they see. Use the viewports and the seed the project's verify doc and product doc name.

Each line passes or fails on its own; "the form works" is a line nobody can fail. Name every seed record an App line needs, and look each one up in the seed. Work out each count or state a line expects from the seed's code, as `agent-ready`'s Verify: line says. To read one from a freshly seeded stack instead, start it as the testing doc's Local stack says. When the testing doc is not used, or its Local stack says None, keep to the seed's code and say so in Not done. Data the seed lacks is part of the feature: write it into a user story or an implementation decision, so a ticket creates it.

Two projects lack a part an App line names:

- **No seed**: the verify doc names none. The App line's first action makes the records it needs through the app, as its actor, and each count it expects comes from those records. Say so in Not done.
- **No viewports**: the verify doc's Viewports says None. The App line names no viewport, and runs in the app's default window. Say so in Not done.

**Done when** every user story is covered by at least one line, every line passes or fails on its own, every seed record an App line needs is in the seed or in the spec as work, and every count or state a line expects is worked out from the seed's code or a freshly seeded stack.

## 4. Migration safety

Only when the design changes the database schema; otherwise go to step 5. Load `kstack:deprecation-and-migration` and plan the change expand/contract, so the deployed code keeps running against the new schema while the deploy migrates. The section holds:

- **Expand**: what this Effort adds, in additive phases.
- **Deployed-code test**: why the code serving now runs on the new schema.
- **Backfill**: where it runs, a script or a job, or `none`.
- **Contract step**: the pending drop or narrowing, which is a later Effort, or `none`.

**Done when** the section has all four lines and every destructive step is a later Effort's contract step.

## 5. Publish

Write the spec to the template below in the glossary's terms, keeping to every ADR in the area unless an ADR edit in the spec changes it, then create it as the tracker doc's Create says.

- **Title**: the outcome, in the glossary's terms.
- **Claim**: taken for the dev driving the Effort, the human this session runs for, as the tracker doc's Claim takes it.
- **Labels**: no state role. The spec is the Effort, and the tickets cut from it carry `ready-for-agent`; on the spec, that role would put the whole Effort on an agent's frontier as one ticket.
- **`Source:` line**: the team's item from step 1, by its key or link, where Source item says. Where the tracker doc's file format has top lines, as local files do, it is one of them; otherwise it is the body's first line.
- **Links**: an issue of this tracker that the idea came from goes under Further Notes, and gets a comment pointing to the spec, posted as Comment says.

Then read the spec back as Read says.

**Done when** the read-back shows every template section filled (Migration safety and Glossary and ADR edits only where they apply), the claim held by this session's take, as Claim reads who holds it, and no state role, the `Source:` line when the idea came from a team item, and the issue the idea came from, if any, has the comment linking the spec.

## 6. Report

End with:

- the spec's id, and its link or path;
- its `Source:` line, or that it has none and why;
- each new seam and who approved it, or that the go-ahead will;
- the calls decided in the spec, each with its reason;
- each Project doc that `kstack:setup` wrote for this run, by this session or by a skill or session it started: its full text, read from its file, pasted into this report with its path, its index line, its Open headings, its Not done list and what else setup returned for it, as `project-docs.md`'s "A shaped doc in neither home" says;
- **Not done**: every step you skipped or did differently, with why.

**Done when** the report is in the chat with every item, the full text of each doc setup wrote and its Not done list included.

## Spec template

Describe behaviour, modules and interfaces, which last while the spec waits for its tickets; leave out file paths and code, which go stale. The one exception: a snippet from a prototype that encodes a decision more precisely than prose can (a state machine, a reducer, a schema, a type shape). Inline its decision-rich part inside that decision and say it came from a prototype.

```markdown
Source: <the team's item, by its key or link; only when the idea came from one>

## Problem Statement

The problem the user faces, from the user's perspective.

## Solution

The solution, from the user's perspective.

## User Stories

A LONG, numbered list, extremely extensive, that covers every aspect of the feature, each with an actor from the product doc:

1. As a <actor>, I want <feature>, so that <benefit>

<user-story-example>
1. As a shop owner, I want to refund an Order from my phone, so that the customer has the money back before they call
</user-story-example>

## Implementation Decisions

- The modules built or changed, and the interfaces of those that change
- Schema changes and API contracts
- Architectural decisions and the dev's technical calls
- Specific interactions
- Each call decided in the spec, marked "decided in the spec", with its reason

## Testing Decisions

Seams:
- <seam>, at the <layer> layer (existing | new, approved by @<dev> in the chat | new, approved by the go-ahead on this spec): catches <what>; misses <what>.

- What makes a good test here: external behaviour through the seams, not implementation details
- The modules tested
- Prior art: similar tests in the codebase

## How we'll verify

- Test: through <seam>, <the behaviour asserted>.
- App: on <viewport>, as <actor> (<seeded account>), <what they do>; they see <what>.

## Migration safety

- Expand: <what this Effort adds>
- Deployed-code test: <why the code serving now runs on the new schema>
- Backfill: <where it runs | none>
- Contract step: <the later Effort's drop or narrowing | none>

## Glossary and ADR edits

- [ ] Commit to <GLOSSARY.md | the ADR's path> with the code that uses it: <the entry's full text>

## Out of Scope

What this Effort leaves alone.

## Further Notes

- From: <the issue the idea came from>
- Prototype: <branch>, settled <question>
- <any other note about the feature>
```
