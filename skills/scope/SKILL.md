---
name: scope
description: Scope, the front door for new work. Grills an idea into a spec, a wayfinder map or one agent-ready issue, and turns a dependency upgrade or security alert into upgrade issues. Use when someone brings an idea or feature to build, asks to upgrade dependencies, or reports a security alert.
argument-hint: "[--effort] <idea | request>"
---

Decide what to build, for whom and why, then route it to the artifact that carries it on: a spec, a wayfinder map, or one agent-ready issue. Scope writes decisions and throwaway prototypes; the code comes later, from the tickets.

**Upgrades branch**: a request to upgrade dependencies, or a security alert, follows [`UPGRADES.md`](UPGRADES.md) in place of the steps below, with the shared reference `${CLAUDE_PLUGIN_ROOT}/references/dependency-upgrades.md`. Read both now.

## Modes

- **Hands-on**, the default: the dev is in the session. The dev answers the grill and says yes to the restate.
- **Effort**: the argument starts with `--effort`, which is how `kstack:effort` calls this skill. Its go-ahead comes later, on the spec or issue the route writes, so here you decide every call the evidence settles, ask only the calls nothing settles (which can be none), and show the restate without waiting. `kstack:effort` runs one Effort, so a request with several capabilities carries the first through, and the restate lists the rest as later Efforts, each for its own `/kstack:effort`.

## 1. Read

Find each Project doc by its name, as `${CLAUDE_PLUGIN_ROOT}/references/project-docs.md` says. Read the product doc, the glossary and any ADR in the area, then the code the idea touches. Split the request into its **capabilities**: things that would each ship and be worth having alone. Two capabilities become two Efforts; scope each one through the steps below, in one conversation.

**Done when** the chat names the actors and principles from the product doc the idea touches, the glossary terms it uses, and each capability in one line.

## 2. Grill

Load `kstack:grilling` and `kstack:domain-modeling`, and run the grill on each capability. Use the glossary's terms, and write a term or decision into the glossary or an ADR the moment it settles, as `domain-modeling` says. It stays a draft until step 4 carries it into its Effort.

**Prototype before asking.** Before each question goes to the dev, classify it. A fact you could observe by running something you settle yourself: what the app does today, a behaviour, a layout, a timing, an output.

- What exists: read or run the code.
- What would be: `prototype`, a logic demo for a state model or rule, UI variants for a screen.

Then put the result in front of the dev, and let it decide the question or frame it. Questions are for product and preference calls no experiment settles.

**Design** in the grill: load `kstack:codebase-design` when the idea adds or reshapes a module, a public interface, an API or a background job.

**Fog**: the idea is **foggy** when its decisions open more decisions than they close, or need work outside this session to settle (research, a person outside it, several prototypes in sequence). Stop grilling a foggy idea and go to step 4.

**Effort mode** overrides `grilling`'s rule that every decision goes to the dev: decide each call you can from the product doc, the glossary, the code and a prototype, and keep each decision with its reason for the restate. Ask the rest in one round.

**Done when** the last round's answers are in with no question left open, and you can predict the dev's answer to the next three questions you would ask; or the chat says the idea is foggy and names the decisions that keep it so.

## 3. Restate

A foggy idea skips this step. Write the restate back, one block per Effort, in the dev's words where you can:

```
- Outcome:      <one line>
- User:         <who benefits, with the product doc's actor names>
- Why now:      <what changed>
- Success:      <how we know it worked>
- Constraint:   <the binding limit>
- Out of scope: <what we're not doing>
- Route:        <spec | one issue>
```

All six lines and the Route, every time; Out of scope is where silent disagreement hides. While the tracker doc is in neither home, the restate and the next step name what gets written and not where, such as "I'll write the spec" or "I'll write the issue": the dev picks the tracker when `kstack:setup` asks. In Effort mode, add the decisions you took without asking, each with its reason.

**Hands-on**: wait for an explicit yes. "Sounds good", "sure", "whatever you think" and silence are not yes: ask what they'd refine, or put the open call to them as two concrete options. A correction gets folded in and the whole restate shown again.

**Effort**: show it and go on.

**Done when** the restate is in the chat with all its lines, and in Hands-on mode the dev's explicit yes follows it.

## 4. Route

Each Effort takes one route:

- **Foggy → a wayfinder map.** `wayfinder` is human-only, so hand it over: write the destination as you understand it and the open decisions you found, and tell the dev to run `/kstack:wayfinder` with them. In Effort mode, report the same back to `kstack:effort`, which stops there.
- **Small → one agent-ready issue.** Small means a single **slice**: `to-tickets` would make exactly one ticket of it, for one actor, that one fresh session builds, tests and verifies with no design decision left. Work that slices into several tickets, such as a schema change plus the screens of two actors, is a feature and takes the spec route, however quickly one session could type it. Write the issue to `agent-ready`'s template and shape, and file it with `ready-for-agent`, unassigned. Then run `kstack:agent-ready`'s check on the filed issue and edit it until every gap is closed. Spec is skipped, and that issue is the Effort.
- **Clear → a spec.** Invoke `kstack:to-spec` in this session for that Effort's restate block, as `to-spec --effort` in Effort mode; this conversation is its input.

Each glossary or ADR edit goes into its Effort's artifact as an acceptance criterion with the entry's text, so the session that builds it commits the entry beside the code.

**Done when** each Effort has its artifact, carrying its glossary and ADR edits: the map hand-off in the chat, the filed issue with an `agent-ready` check that reports agent-ready, or `to-spec` invoked.

## 5. Report

End with:

- each Effort, its route and its link;
- the glossary and ADR edits, and the artifact that carries each;
- every prototype, with its branch and the question it settled;
- in Effort mode, the decisions taken without asking;
- each Project doc that `kstack:setup` wrote for this run, by this session or by a skill or session it started, such as `to-spec`: its full text, read from its file, pasted into this report with its path, its index line, its Open headings, its Not done list and what else setup returned for it, as `project-docs.md`'s "A shaped doc in neither home" says;
- **Not done**: every step you skipped or did differently, with why.

**Done when** the report is in the chat with every item, its Not done list included.
