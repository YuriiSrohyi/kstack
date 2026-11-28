# kstack

This repo is the `kstack` plugin, and it is also a kstack project: a change to kstack runs as an Effort here.

## kstack

The Project docs. Each line gives the doc's name, its path, and when to read it.

- **Tracker doc**: `docs/agents/issue-tracker.md`. Read before you create, read, claim, comment on, label or close an issue. Its Triage labels section is the triage-labels doc.
- **Testing doc**: `docs/agents/testing.md`. Read before you write or run a test, or run the full check.
- **Verify doc**: `docs/agents/verify.md`. Read before you prove that a change works.
- **Review-and-land doc**: `docs/agents/review-and-land.md`. Read before you review a diff, write a PR, merge, or act after a merge.
- **Dependencies doc**: `docs/agents/dependencies.md`. Read before you add or upgrade a dependency.
- **Glossary**: `GLOSSARY.md`. Read before you name a concept in an issue, a PR, a skill or a test. Use its terms. When a concept you need isn't in it, note the gap for `kstack:domain-modeling`.
- **ADRs**: `docs/adr/` (not written yet). Read the ADRs that touch the area before you change it. When your output contradicts one, say so and name the ADR.

## Working on kstack

- **Same PR.** A PR that changes what a skill does also updates the skill's entry in the Skill Ledger, `docs/skills.md`, and the Flow doc in `docs/flows/` that describes it. When it changes which Project docs or headings the skill reads, it also updates the skill's rows in `references/skill-needs.md`. The skill is the source of truth.
- **Reload after edits.** After you edit a `SKILL.md`, run `/reload-plugins` or start a new session.
- **`kstack:<skill>` first.** Until [Catch-up with bq](https://github.com/YuriiSrohyi/kstack/issues/34) is merged, prefer `kstack:<skill>` over an Upstream skill of the same name. The installed copy has no index that prints this rule, and a bare name fails when an Upstream plugin has a skill of the same name.
