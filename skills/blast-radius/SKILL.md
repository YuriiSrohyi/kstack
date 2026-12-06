---
name: blast-radius
description: "Find what a change could break somewhere else before it ships, beyond the diff, and prove the one fact it's safe because of by running real code instead of writing it up. Use for 'blast radius of X', 'what could this break', a PR's Merge Danger, or reviewing a risky diff you don't trust."
---

# Blast radius

Find what a change breaks somewhere else, before it ships.

Listing the callers is not the job. The agent can grep those in a second. The job is the breakage grep won't show you.

## Don't trust your own writeup

A blast-radius writeup that sounds right is worthless. It reads as convincing whether or not it's true. So don't hand back the writeup. Find the one or two facts the whole thing depends on and prove them by running code.

### The certainty ladder

For each fact the change's safety depends on, get it as far down this ladder as is cheap, and say which rung it stopped on.

1. You said so. Worthless on its own.
2. You pointed at the line. A real `file:line`, or the library's own source.
3. You showed the bad case can't happen. You walked the failure step by step and it doesn't reach.
4. You ran it. A script or test that calls the real code and fails loud if you're wrong.
5. You reproduced it in the running app.

Rung 4 is usually one small script that imports the same library the app ships and calls the exact function you're worried about.

## Steps

1. **Read the change.** The diff, the symbols it adds, changes, and deletes, and what it now does differently, including the part the diff doesn't spell out. Pull the PR and its commits with `gh pr view` and `git log`, and its Effort as the tracker doc's Read says: the PR names it on its Effort line, as PR link says. Find each Project doc by its name, as `${CLAUDE_PLUGIN_ROOT}/references/project-docs.md` says, and read the review-and-land doc's Merge Method, by default squash, for the Door.

   **Done when** you can write the hand-back's What it does, the non-obvious part included.

2. **Find the one fact it's safe because of.** Most changes that look risky are safe because of a single fact, like "this call only drops already-dead cache entries and does nothing else". Find that fact. If it holds, most risky cases are cleared at once. Spend your time here, not on a long list of maybes.

   **Done when** the fact is one sentence, or you've written that no single fact carries the change and named the two or three that do.

3. **Look where grep stops.** Read the source of the library you call, and check its pinned version and any local patch. Work out when things run: microtasks, unmount and teardown, Solid versus React. Follow what a symbol search misses: the JSON an API returns, a DB column, a wire format, another language reading the same bytes, a feature flag, code three hops downstream.

   **Done when** each place grep stops that the change reaches is read, or listed as not read with why.

4. **Be honest about each risk.** Give it a real chance of happening and a real cost if it does. Keep the risks you confirmed. List the ones you checked and cleared separately. Cite a real `file:line`, a search that finds nothing is still an answer, and never make up a caller or an API.

   **Done when** every risk you considered sits under Risks or Cleared, each with its `file:line` or the search that came back empty.

5. **Prove the one fact.** Write a script or test that runs the real code, run it, and paste what happened.

   **Done when** the run's output is pasted, or the fact is marked unproven with the rung it reached.

## What to hand back

- **What it does.** What changed, including the part that isn't obvious.
- **The one fact it's safe because of.** State it, name the rung it reached on the certainty ladder, and show the proof. If you couldn't prove it, write unproven.
- **Where grep stopped.** The library source, versions, timing, wire and database formats or flags you followed past a symbol search, and what each showed.
- **Risks.** Each names how it breaks, the `file:line`, how likely and how bad, and how to check. Paste the proof for the ones that matter.
- **Cleared.** What you checked and why it's fine.
- **Door.** One-way or two-way: can reverting the merge undo everything the change does, data and external effects included? Under a Method with no single merge commit, such as rebase and merge, ask it of reverting the PR's commits. Say why.
- **Before you merge.** The cheapest test or repro that catches the real bug, including the script you wrote.
- **Not done.** Each step you skipped or did differently, with why.

Write it with `kstack:technical-writing`, cite real code, and strip anything private before it goes anywhere public.

**Reply:** the writeup above, with the one safety fact either proven or marked unproven.
