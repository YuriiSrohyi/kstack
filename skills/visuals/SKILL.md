---
name: visuals
description: Drawing a diagram or chart to explain something, in a session or on GitHub: where it renders and how to draw it. Use when a picture would explain a flow, a design or a change faster than words.
---

A **visual** is a picture: a diagram, a chart, a screenshot, a recording. A Markdown table is not a visual, even with before and after columns. Draw one when something is easier to grasp as a picture than as sentences: how a flow or a design works, a chain of dependencies with each one's state, a before and after, options side by side. A single simple point needs no figure.

## Where it renders

Pick the medium by where the reader sees it:

- **On GitHub** (a PR body, an issue, a comment): a Mermaid code block. GitHub renders it.
- **In a session**: the visual tool named in the dev's own user-level `CLAUDE.md` (`~/.claude/CLAUDE.md`, already in your context). Follow its instructions, including any condition it gives for when the tool works.
- **In a session with no such tool, or when the named tool isn't available**: a self-contained HTML file, opened in the browser. Write it outside the repo, such as in a temp directory, so it never lands in a commit.

A terminal shows Mermaid as raw text, so a reply in the session carries the visual through its tool or the HTML file, and the reply's own text holds no diagram source. When a visual goes to GitHub, the Mermaid lives in the posted body, and the session reply links to it.

## How to draw

- **Six boxes, eight words.** At most six boxes per diagram, with at most eight words in each. A fact that needs a sentence belongs in the text, or nowhere.
- **Plain labels.** Write each label as words a person would say ("User clicks Save"), not a tag ("Save: pass").
- **Connected.** Every box connects to another. A status list, a list of action items, or boxes with nothing connecting them is a list; write it as text.
- **Each fact once**, in the text or in one visual, never in both. A build-up series (below) redraws earlier parts on purpose; the text between its diagrams explains the new piece rather than repeating labels.
- **Real facts only.** Draw from facts you have. Never invent a number, and never draw a screen you didn't capture.

## Build it up

For anything with three or more moving parts, draw a short series instead of one diagram with every part. Each diagram redraws the last and adds one idea, so the reader watches the system assemble. To show a flow from A to B to C:

1. A to B.
2. The same, plus C.
3. The same, plus the return edge or the next piece.

Each diagram in the series stays inside the six-box limit. Put a sentence or two of text between them saying what the new piece does. One all-at-once diagram, especially one saved for the end, is a reference, not an explanation.
