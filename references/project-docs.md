# Finding a Project doc

A skill asks for a Project doc by its fixed name: the **tracker doc**, the **testing doc**, the **verify doc**, the **review-and-land doc**, the **dependencies doc**, the **product doc**, the **glossary**, the **ADRs**, the **coding standards** and **Local notes**. The first five are shaped docs, whose headings kstack fixes. The other five are own docs, in the project's own shape. Match the name, not a meaning: a project's `CONTRIBUTING.md` is not its review-and-land doc.

## The lookup

1. **Read the index in your context.** It is a `## kstack` section with one line per doc: the doc's name, then its path or "not used", then when to read it. The session-start hook prints it, the subagent-start hook prints it for a subagent, and a repo in the Shared home carries it in `CLAUDE.md`. When you see no index, run kstack's `scripts/index.sh` from the repo root and read its output. The script is in the plugin folder that holds this file: `sh "<the folder above references/>/scripts/index.sh"`, with the path written out, since `${CLAUDE_PLUGIN_ROOT}` is empty in a Bash call. Hooks can be blocked on a machine, so the script is the lookup and the hooks are a shortcut.
2. **Open the doc at its path.** A path under `.scratch/` is in the Local home. When a doc is in both homes, the index already gives the Local one: it replaces the Shared doc whole.
3. **Act on what you find**, as the next section says.

**Only the index makes a file a shaped doc.** A file that looks like one, such as a `docs/agents/testing.md` or a `CONTRIBUTING.md`, is just a repo file until an index line names it. A repo with no index has no shaped docs yet, whatever files it holds: each one is in neither home. A link inside a Project doc, such as "See `docs/agents/testing.md`, Layers", is that doc's answer: follow it when you need that heading.

## What you find

- **A shaped doc in neither home**: no index line, no index at all, or a path with no file. Call `kstack:setup <doc>`, once for each missing doc, before you read anything in its place, where `<doc>` is `tracker`, `testing`, `verify`, `review-and-land` or `dependencies`. It writes the doc to the Local home and returns what your final report needs. Then read that doc and carry on with your own work. Setup is no gate: the dev runs nothing first.
  - **On its own.** Call it while no subagent of yours is running, and start nothing beside it: your next step starts once setup has returned.
  - **In your final report**, show each doc that setup wrote for you: its full text, every line read from its file, with its path, its index line, its Open headings with what each holds back, or "none", and its Not done list, or "none". Add what else setup returned for the doc: what it created outside the doc, its `.scratch` note, and that `gh` resolves to another repo. For an item that no longer reaches you, such as from a child's report that was cut short, write "lost", never "none". The final report is where the dev sees the doc and its defaults, such as the review-and-land doc's Method and Who merges lines: what you write before a tool call can stay hidden from them. Paste the doc also when it was in an earlier message, since a pointer to it, such as "shown above", leaves the dev to find it. When another skill started you, inline, as a subagent or as a child session, your final report goes to that skill: return all of that for each doc in it, for that skill to show in its own final report.
- **"not used" for a doc, or "None" under a heading**: the project has none. Skip the part of your work that needs it, and name the skip in your report. Skip it whole: fill it from no other file, such as a repo file on the same topic that no index line names. When your skill can't work without it, say that the skill doesn't run in this project, and why, and stop.
- **An Open heading**: nobody has answered it yet. Ask the dev that one question, once. Write the answer under the heading in place of the Open line, then carry on with it.
- **An own doc with no index line**: read it at its usual path when the file exists: the product doc at `PRODUCT.md`, the glossary at `GLOSSARY.md`, the ADRs at `docs/adr/` and the coding standards at `CODING_STANDARDS.md`, each at the repo root. Local notes are at `.scratch/local-notes.md`, in the Local home.
- **An own doc that doesn't exist**, such as a path marked "(not written yet)": skip it, and carry on without it. `kstack:domain-modeling` creates the glossary and the ADRs when it has something to write.
- **Local notes**: the dev's standing notes for the project, such as code rules. Follow them as you follow the project's `CLAUDE.md`.

A missing file means that nobody has written it yet. It never means that the project has none.

## The code rules

The project's code rules are in three places: the coding standards, Local notes, and the prose in the project's `CLAUDE.md` or `AGENTS.md`. A skill that reads "the code rules" reads all three that exist.

## Briefing a subagent

A subagent, or a child session a skill starts, knows only its brief. Handed a bare id, such as "ticket k2", it guesses where the item lives from whatever else names a tracker, such as the project's `CLAUDE.md`, and looks in the wrong one. So a brief that names a ticket or a spec locates each item it names, in one of two ways:

- **its text**, pasted in full, such as a Verify: line or a review's contract;
- **the tracker doc's path, and the item's path or id as that doc reads it**, with "Read it as the tracker doc's Read says."

An item reached from a located one as the tracker doc says, such as its parent spec or a blocker, is located too. The brief also carries the **tracker-call line**, word for word: "Make no tracker call to find an item this brief doesn't locate."

Three briefs differ:

- **A prompt that starts a kstack skill which reads the item as the tracker doc says**, such as `/kstack:implement <ticket>`, needs neither the location nor the tracker-call line: that skill finds the tracker doc itself. A prompt that starts a skill which reads no tracker doc, such as `kstack:research`, still locates the item.
- **A subagent whose job is to search the tracker**, such as `kstack:why`'s tracker investigator, gets the tracker doc's path and no tracker-call line.
- **An id given only as a term to search another source for**, such as the ids `kstack:why` gives its chat or docs investigator, needs only the tracker-call line: that subagent reads no item.
