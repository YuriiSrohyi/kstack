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

## Focus: the dev's journey first

kstack exists so that a dev can take an idea to a merged, checked change. Work on what that dev feels first, and on how a skill gets there second.

- **The bar.** A defect counts when a dev would feel it: a wrong or unsafe result, lost work, a missing or needless question, a repair by hand, or a wait or a report long enough to get in the way. Hold a finding to the bar before you file an issue, change a skill or fail a run, and say in the issue or PR what the dev would feel.
- **Below the bar**, a finding gets one line in the run report or the PR. It becomes an issue once it has cost a dev something.
- **Breadth first.** Run every Flow end to end once before you polish any of them. A scenario run fails only on the bar. After a failure, fix it, rerun the Stage that failed, and carry on from there.
- **Smallest fix.** Cut or sharpen existing text before you add any. A hook or a script is for a rule whose break does real harm, because hooks run on every user's machine.
- **Measure the journey.** A scenario run's report gives the time from idea to merge, the questions the dev answered and the words they had to read.

Where `docs/skills.md`, Building a skill, says otherwise, such as rerunning a whole scenario after one failed check, this section wins.

## Working on kstack

- **Same PR.** A PR that changes what a skill does also updates the skill's entry in the Skill Ledger, `docs/skills.md`, and the Flow doc in `docs/flows/` that describes it. A PR that adds, removes or renames a skill, or changes what it's for, also updates its row in `README.md`. When it changes which Project docs or headings the skill reads, it also updates the skill's rows in `references/skill-needs.md`. The skill is the source of truth.
- **Reload after edits.** After you edit a `SKILL.md`, run `/reload-plugins` or start a new session.
