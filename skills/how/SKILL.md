---
name: how
description: "Explains how code works: subsystem architecture, runtime flow, the mental model for working in it. Use for \"how does X work\", a walkthrough before changing code, and placement questions (\"where should this live\", \"which module owns this\", \"is this the right layer\"). For why the code is this way, use kstack:why."
---

# How

Explore the codebase to answer "how does X work?" questions. Produce architectural explanations at the level of a senior engineer onboarding onto a subsystem, enough to build a working mental model, not so much that it reads like annotated source code.

## Subagents

Every spawn is an `Agent` call with `subagent_type: general-purpose` and `model` left unset, so it runs on the session model. Start each prompt with "Read only: write, edit and commit nothing."

**When you run as a subagent**, because a parent session or a skill such as `kstack:teach` or `kstack:implement` dispatched you, explore inline, since subagents can't start subagents, even when an `Agent` tool is in your tool list: do each spawn below yourself, one after another. Each explorer becomes a pass through its angle that leaves notes in the explorer prompt's output format, and the explainer becomes the pass that writes the explanation from those notes. That pass follows the explainer prompt in full, so it loads `kstack:visuals` before it draws.

## 1. Assess complexity

If the scope is ambiguous, state your interpretation and explore. The user can redirect.

- **Simple** (the flow stays inside one module: a small utility, a narrow question such as "how does function X work"): no explorers. Spawn one explainer that explores and explains in one pass, built from [`references/explainer-prompt.md`](references/explainer-prompt.md) without the explorer-findings section. Go to step 4.
- **Complex** (the flow crosses modules or services, such as a job, its scheduler and the email it sends; a cross-cutting feature; a full architectural overview): go to step 2.

Name the modules the flow passes through before you pick. Two or more is complex.

**Done when**: you've named the path. For a simple question, the explainer has returned the explanation. For a complex one, you've named its angles.

## 2. Explore (complex only)

Decompose the question into 2 to 4 angles, each a distinct slice of the subsystem. Spawn all explorers in a single message, each with [`references/explorer-prompt.md`](references/explorer-prompt.md) and its angle filled in.

**Done when**: every explorer has returned its findings.

## 3. Synthesize (complex only)

Once all explorers have returned, spawn one explainer with [`references/explainer-prompt.md`](references/explainer-prompt.md) and every explorer's findings filled in.

**Done when**: the explainer has returned the explanation.

## 4. Present

Present the explainer's output. Light edits for clarity or context from the conversation are fine. Do not substantially rewrite it. Keep its section headings as written (see Output format), since they are the contract callers read by.

The explainer writes each diagram as a Mermaid block. Where the explanation goes decides what happens to them:

- **To the dev**: render each diagram where `kstack:visuals` says a session visual goes, and keep the Mermaid source out of the reply.
- **To a caller**, when another skill or a parent session asked: return the Mermaid blocks as they are. The caller renders them.

End with a **Not done** list: each step you skipped or did differently, with why, such as exploring inline inside a subagent. The simple path skipping steps 2 and 3 is the skill working, not a skip. Write "Not done: none" when nothing applies.

**Done when**: the dev has the explanation with every diagram rendered, or the caller has it with its Mermaid blocks. Each diagram keeps `kstack:visuals`' How to draw and Build it up rules.

## Output format

The explanation uses the sections defined in `references/explainer-prompt.md`, dropping any that do not apply: Overview, Key Concepts, How It Works, Where Things Live, Gotchas.
