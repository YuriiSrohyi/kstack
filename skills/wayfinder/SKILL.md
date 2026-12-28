---
name: wayfinder
description: Plan a huge chunk of work (more than one agent session can hold) as a shared map of decision tickets on your tracker, and resolve them one at a time until the way to the destination is clear.
disable-model-invocation: true
---

A loose idea has arrived, too big for one agent session, and wrapped in fog: the way from here to the **destination** isn't visible yet. Wayfinding is about finding that way, not charging at the destination. This skill charts the way as a **shared map** on the project's tracker, then works its **decision tickets** (questions whose resolution is a decision, not slices of a build to execute) one at a time until the route is clear.

The destination varies per effort, and naming it is the first act of charting: it shapes every ticket. It might be a spec to hand off and iterate on, a decision to lock before planning starts, or a change made in place like a data-structure migration. The map is domain-agnostic: engineering work, course content, whatever fits the shape.

## Plan, don't do

Wayfinder is **planning** by default: each ticket resolves a decision, and the map is done when the way is clear, with nothing left to decide before someone goes and does the thing. The pull to just do the work is usually the signal you've reached the edge of the map and it's time to hand off. An effort can override this in its **Notes**, carrying execution into the map itself, but absent that, produce decisions, not deliverables.

## Refer by name

Every map and ticket is an item on the tracker, so it has a **name**: its title. In everything the human reads (narration, the map's Decisions-so-far), refer to it by that name, never by a bare id, number, or slug. A wall of `#42, #43, #44` is illegible; names read at a glance. The id and its link or path don't vanish; a name wraps its link or path, but they ride _inside_ the name, never stand in for it.

## The Map

The map is one item on the project's tracker, the canonical artifact. Its tickets are its child tickets.

The map is an **index**, not a store. It lists the decisions made and points at the tickets that hold their detail; a decision lives in exactly one place, its ticket, so the map never restates it, only gists it and links.

**Where the map, its child tickets, blocking, and frontier queries physically live is tracker-specific.** Find the tracker doc by its name, as `${CLAUDE_PLUGIN_ROOT}/references/project-docs.md` says; when the project has none yet, that lookup runs `kstack:setup tracker`. Take each of these from the tracker doc's **Wayfinding operations** heading, and name it there when you use it: the **Map**, the **Child ticket** and its type, **Blocking**, the **Frontier**, the **Claim** and the **Resolve** step. Create, Read, Edit, Children, Comment and Close, where they say how, follow the tracker doc's headings of those names. On local files, a map is `.scratch/tracker/maps/<name>/map.md`, with its tickets beside it.

When Wayfinding operations says None, wayfinder doesn't run in this project: tell the user so, and why, create nothing, and stop.

### The map body

The whole map at low resolution, loaded once per session. Open tickets are **not** listed: they are open child tickets, found by the Frontier query.

```markdown
## Destination

<what reaching the end of this map looks like: the spec, decision, or change this effort is finding its way to. One or two lines; every session orients to it before choosing a ticket.>

## Notes

<domain; skills every session should consult; standing preferences for this effort>

## Decisions so far

<!-- the index: one line per closed ticket, enough to judge relevance, then zoom the link for the detail the ticket holds -->

- [<closed ticket title>](<link or path>): <one-line gist of the answer>

## Not yet specified

<!-- see "Fog of war": in-scope fog you can't ticket yet; graduates as the frontier advances -->

## Out of scope

<!-- see "Out of scope": work ruled beyond the destination; closed, never graduates -->
```

### Tickets

Each ticket is a **child ticket** of the map, made as Child ticket says; the tracker's id is its identity. Its body is the question, sized to one 100K token agent session:

```markdown
## Question

<the decision or investigation this ticket resolves>
```

Each ticket carries its **type**, one of `research`, `prototype`, `grilling`, `task` (see [Ticket Types](#ticket-types)), where Child ticket says: a `wayfinder:<type>` label on GitHub Issues, a `Type:` line on local files. The type is the only mark a map and its tickets carry, never a triage role like `ready-for-agent`: they are decisions, not implementation work.

A session **claims** a ticket as Claim says, **first**, before any work, so concurrent sessions skip it. That claim is the only one: an open ticket nobody holds is unclaimed. On local files it is the ticket's `Claim:` line, which holds the worktree's name, so two sessions in two worktrees on one machine each take a different ticket.

Blocking is what Wayfinding operations' Blocking says: the tracker's **native** dependency relationship where it has one, because it renders the frontier _visually_ in the tracker's own UI, so the human sees what's takeable without opening the map. A tracker without one, such as local files, uses the `Blocked by:` line. A ticket is **unblocked** when every ticket blocking it is closed; the **frontier** is the open, unblocked, unclaimed children, the edge of the known, read as Frontier says.

The answer isn't part of the body; it's recorded on resolution (see [Work through the map](#work-through-the-map)). Assets created while resolving a ticket are linked from the ticket, not pasted in.

## Ticket Types

Every ticket is either **HITL** (human in the loop, worked _with_ a human who speaks for themselves) or **AFK**, driven by the agent alone. A HITL ticket only resolves through that live exchange; the agent never stands in for the human's side of it (a grilling agent that answers its own questions has broken this).

- **Research** (AFK): Reading documentation, third-party APIs, or local resources like knowledge bases to surface a fact a decision waits on. Resolved by a subagent that calls the Skill tool with "kstack:research". Use when knowledge outside the current working directory is required.
- **Prototype** (HITL): Call the Skill tool with "kstack:prototype". Links the prototype as an asset. Use when "how should it look" or "how should it behave" is the key question.
- **Grilling** (HITL): Conversation. The default case. Always call the Skill tool twice, for "kstack:grilling" and "kstack:domain-modeling".
- **Task** (HITL or AFK): Manual work that must happen before a _decision_ can be made: nothing to decide, prototype, or research, but the discussion is blocked until it's done. Signing up for a service so its API can be judged, provisioning access, moving data so its shape can be seen. This is the one type that _does_ rather than decides, and it earns its place by unblocking a decision, not by delivering the destination. The agent drives it alone where it can (AFK); otherwise it hands the human a precise checklist (HITL). Resolved when the work is done; the answer records what was done and any resulting facts (credentials location, new URLs, row counts) later tickets depend on.

## Fog of war

The map is _deliberately_ incomplete: don't chart what you can't yet see. Beyond the live tickets lies the **fog of war**: the dim view of decisions and investigations you can tell are coming but can't yet pin down, because they hang on questions still open. Resolving a ticket clears the fog ahead of it, graduating whatever's now specifiable into fresh tickets, one at a time, until the way to the destination is clear and no tickets remain.

The map's **Not yet specified** section is where that dim view is written down: the suspected question, the area to revisit later. It's the undiscovered frontier _toward_ the destination: everything here is in scope, just not sharp enough to ticket. Write as loosely or as fully as the view allows; it doubles as a signpost for collaborators reading where the effort is headed.

**Fog or ticket?** The test is whether you can state the question precisely now, _not_ whether you can answer it now.

- **Ticket when** the question is already sharp, even if it's blocked and you can't act on it yet.
- **Not yet specified when** you can't yet phrase it that sharply. Don't pre-slice the fog into ticket-sized pieces: it's coarser than a ticket, and one patch may graduate into several tickets, or none, once the frontier reaches it.

**Not yet specified** excludes what's already decided (Decisions so far), what's already a live ticket, and what's out of scope (the next section).

## Out of scope

Fog only ever gathers _toward_ the destination. The destination fixes the scope, so work beyond it is **out of scope**: it isn't fog, and it doesn't belong in **Not yet specified**. It gets its own **Out of scope** section on the map: work you've consciously ruled out of _this_ effort. Scope, not sharpness, lands it here.

Out-of-scope work never graduates (the frontier stops at the destination), so it returns only if the destination is redrawn, and then as a fresh effort, not a resumption.

Ruling something out of scope is a scoping act, not a step on the route. When a ticket that already exists turns out to sit past the destination (mis-scoped in while charting, or exposed by a resolution), **close it** (a closed ticket is unambiguously off the frontier) and leave one line in the **Out of scope** section: the gist plus why it's out of scope, linking the closed ticket. It stays out of **Decisions so far**, which records the route actually walked; a scope boundary isn't a step on it.

## Invocation

Two modes. Either way, **never resolve more than one ticket per session**, with the exception of research tickets.

### Chart the map

User invokes with a loose idea.

1. **Name the destination.** Call the Skill tool twice, for "kstack:grilling" and "kstack:domain-modeling", to pin down what this map is finding its way to: the spec, decision, or change. The destination fixes the scope, so it's settled first.
2. **Map the frontier.** Grill again, **breadth-first** this time: fan out across the whole space rather than deep on any one thread, surfacing the open decisions and the first steps takeable now. **If this surfaces no fog** (the way to the destination is already clear, the whole journey small enough for one session), you don't need a map. Stop and ask the user how they'd like to proceed.
3. **Create the map** as Map says: Destination and Notes filled in, Decisions-so-far empty, the fog sketched into **Not yet specified**.
4. **Create the tickets you can specify now** as Child ticket says, then wire blocking edges in a **second pass**, as Blocking says (tickets need ids before they can reference each other). Write cross-references in that pass too, with real ids: a placeholder `#<n>` auto-links to an unrelated issue. Wiring sorts them into the frontier and the blocked; everything you can't yet specify stays in the fog: the **Not yet specified** section.
5. **Fire the research subagents.** For each `research` ticket you just created, spin up a subagent with a fresh context window that calls the Skill tool with "kstack:research" to resolve it in parallel, capturing its findings on a throwaway `research/<name>` branch with a context pointer from the ticket, on every tracker, local files included. Push the branch but open no PR: it is never merged. Each brief locates its ticket, as `${CLAUDE_PLUGIN_ROOT}/references/project-docs.md`'s Briefing a subagent says.
6. Stop: charting is one session's work; it hand-resolves nothing. End with the report below.

### Work through the map

User invokes with a map (its link, id or name). A ticket is **optional**: without one, you pick the next decision, not the user.

1. Load the **map**: the low-res view, not every ticket body.
2. Choose the ticket. If the user named one, use it. Otherwise take the first frontier ticket, in the order Frontier gives. **Claim it** as Claim says, before any work, and read the claim back: when another session holds it, take the next frontier ticket.
3. Resolve it as the type it carries names (see [Ticket Types](#ticket-types)). Read the type where Child ticket puts it, not just the body: the body never states the type. **Zoom as needed**: fetch the full body of any related or closed ticket on demand; call the Skill tool for whichever skills the `## Notes` block names. If in doubt, call the Skill tool twice, for "kstack:grilling" and "kstack:domain-modeling".
4. Record the resolution as Resolve says: post the answer as a **resolution comment**, **close** the ticket, and **append a context pointer** to the map's Decisions-so-far.
5. Add newly-surfaced tickets (create-then-wire); graduate any fog the answer has made specifiable, clearing each graduated patch from **Not yet specified** so it lives only as its new ticket. If the answer reveals that a ticket (this one or another) sits beyond the destination, **rule it out of scope** rather than resolving it on the route. If the decision invalidates other parts of the map, update those tickets, or close them as dropped, as Close says: nothing on the tracker is deleted.

6. End with the report below.

The user may run unblocked tickets in parallel, so expect other sessions to be editing the tracker concurrently. Take a claim only on a ticket nobody holds, as Claim reads it (on local files, a `Claim:` line that says `none`), and re-read the map just before you append to it.

### Report

End every session with a report: the map, each ticket you created, claimed or resolved, with its name, what changed on the map, each Project doc that `kstack:setup` wrote for this run, by this session or by a skill or session it started: its full text, read from its file, pasted into the report with its path, its index line, its Open headings, its Not done list and what else setup returned for it, as `project-docs.md`'s "A shaped doc in neither home" says, and a **Not done** list: every step you skipped or did differently, with why. A session that stopped because wayfinder doesn't run in this project reports that, and why.
