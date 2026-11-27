> **Template.** `kstack:setup` writes the project's index from this file: `index.md` in the Local home, or a `## kstack` section in the repo's `CLAUDE.md`, or in `AGENTS.md` where the project has no `CLAUDE.md`. Both homes use the format below, from the `## kstack` heading down.
>
> - **One line per Project doc**, in this order: the doc's name, then its path or "not used", then its "Read before" line. Keep each "Read before" line word for word: skills rely on it.
> - **The path** is relative to the repo root. A doc in the Local home is written through the `.scratch` link, such as `.scratch/testing.md`. The default paths are below, for the Shared home first and the Local home second; setup writes the path it finds where the project keeps its own.
> - **An own doc that doesn't exist yet** keeps the path where it would be created, marked "(not written yet)", such as `GLOSSARY.md (not written yet)`. In a Local-home project that path is in the Local home, such as `.scratch/GLOSSARY.md (not written yet)`.
> - **"not used"** replaces the path only when the dev marks the doc that way. Setup never writes it by itself.
> - **Local notes** exist only in the Local home, so their line appears only in the Local home's `index.md`.
>
> | Doc | Shared home | Local home |
> |---|---|---|
> | Tracker doc | `docs/agents/tracker.md` | `.scratch/tracker.md` |
> | Testing doc | `docs/agents/testing.md` | `.scratch/testing.md` |
> | Verify doc | `docs/agents/verify.md` | `.scratch/verify.md` |
> | Review-and-land doc | `docs/agents/review-and-land.md` | `.scratch/review-and-land.md` |
> | Dependencies doc | `docs/agents/dependencies.md` | `.scratch/dependencies.md` |
> | Product doc | `PRODUCT.md` | `.scratch/PRODUCT.md` |
> | Glossary | `GLOSSARY.md` | `.scratch/GLOSSARY.md` |
> | ADRs | `docs/adr/` | `.scratch/adr/` |
> | Coding standards | `CODING_STANDARDS.md` | `.scratch/CODING_STANDARDS.md` |
> | Local notes | no line | `.scratch/local-notes.md` |
>
> Drop this note from the written index.

## kstack

The Project docs. Each line gives the doc's name, its path, and when to read it.

- **Tracker doc**: `<path>`. Read before you create, read, edit, claim, comment on, label, link or close an issue or a ticket. Its Triage labels section is the triage-labels doc.
- **Testing doc**: `<path>`. Read before you write or run a test, run the full check, or start or stop the stack.
- **Verify doc**: `<path>`. Read before you prove that a change works, or reproduce a bug in the running app.
- **Review-and-land doc**: `<path>`. Read before you review a diff, write a PR, merge, or act after a merge.
- **Dependencies doc**: `<path>`. Read before you add, upgrade or audit a dependency.
- **Product doc**: `<path>`. Read before you scope, spec, slice or triage work, or name a user, a screen or a promise the product makes.
- **Glossary**: `<path>`. Read before you name a concept in an issue, a PR, a skill or a test. Use its terms. When a concept you need isn't in it, note the gap for `kstack:domain-modeling`.
- **ADRs**: `<path>`. Read the ADRs that touch the area before you change it. When your output contradicts one, say so and name the ADR.
- **Coding standards**: `<path>`. Read before you write or review code.
- **Local notes**: `<path>`. Read before you start work in this project. They are the dev's standing notes, such as code rules, and you follow them as you follow the project's `CLAUDE.md`.
