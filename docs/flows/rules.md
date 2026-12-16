# Rules and defaults

kstack runs every project's Flows by two kinds of rule. A **fixed rule** holds in every project, whatever its docs say. A **default** is the rule a skill follows until the project's review-and-land doc says otherwise. Stages and terms: [`README.md`](README.md).

The skills are the source of truth. These docs describe them for people, and no skill reads them.

## The eight fixed rules

A project's docs can't change these.

1. The eight Stages run in this order: Scope, Spec, Tickets, Implement, Review, Verify, PR, Land.
2. One Effort is one branch and one PR. The PR opens as a draft at the first Checkpoint.
3. A Checkpoint runs Implement, Review, light Verify, push, and close the ticket. The tail runs full Verify, PR and Land.
4. The agent never merges before full Verify passes on the code that merges.
5. The agent merges or rolls back only on the dev's yes in the session.
6. An unattended run never merges.
7. No force-push without the dev's say-so.
8. A fix loop gets 2 rounds, then stops for the dev.

Under `kstack:effort`, a ticket whose fix loop is still red after 2 rounds parks, and waits for the dev there while the rest of the run carries on. `kstack:code-review` differs from rule 8 in two ways today. After a round that fixed Risk findings it runs its Risk axis again, and it stops for the dev after the third cycle, not the second. And a fix that a hook still blocks after 2 rounds, or that turns the tests red, doesn't stop for the dev: Review drops the fix and lists the finding under Consider, for the closing comment and the PR.

kstack also merges the base branch into the Effort branch and never rebases it. There is no rebase setting.

One merge skips rule 4: a revert PR after a bad deploy. It restores code that full Verify already passed, so `kstack:ship` merges it on the dev's yes with its CI green, and runs the production smoke after it.

## The defaults

Each default is one line in the project's review-and-land doc. To change it, write the project's value on that line. `kstack:setup` fills these lines from what the repo shows, such as its allowed merge methods, its branch rules, its PR template and CODEOWNERS.

| Heading | Line | Default | A project might write |
|---|---|---|---|
| PR | Branch name | `<id>-<short-name>` | `feature/PROJ-123-<id>-<short-name>` |
| PR | Title | A plain sentence | `PROJ-123: <sentence>` |
| PR | Body | kstack's body, from `kstack:pr` | "Use `.github/pull_request_template.md`" |
| The important flag | Who is asked to look | Nobody | A login, a team, or "GitHub picks from CODEOWNERS" |
| Merge | Base branch | The repo's default branch | `develop` |
| Merge | Method | Squash | Merge commit |
| Merge | Before a merge | Every check green on the head commit | "All checks green and 1 approval. GitHub enforces both." |
| Merge | Who merges | The agent, on the dev's yes | A person |

- **The Method is squash or a merge commit.** With any other Method, such as rebase and merge, the merge and any rollback are the dev's: `kstack:ship` stops where it would merge, as under "Who merges: a person", and says so.
- **The branch name keeps the Effort's id**, because the skills find the Effort branch by the id. Where the tracker gives the Effort's name as its branch writes it, such as a local folder `k12-discount-line`, `kstack:ship` looks for the branch by that name first.
- **With a PR template**, `kstack:pr` fills the template's sections in its order. Below the template it adds what the template has no place for: Evidence, Merge Danger, Rollback, the follow-ups when there are any, and the ticket list.
- **The Risk list** and four of the **After merge** headings (Healthy, Production smoke, Watch and Rollback) have no default value. They hold the project's own steps, or "None" with the project's reason. **Land's record** has no default in the doc either, but where its heading holds no value, `kstack:ship` writes one comment on the merged PR.
- **Commit message rules**, such as Conventional Commits, are not a setting. They are code rules, in the project's `CLAUDE.md` or in Local notes.
- **Two Wave rules live in other docs.** `kstack:to-tickets` finds collision points in the project's code rules. The cap on parallel stacks is the testing doc's `Parallel cap` line.

A sample for a project where a person merges and a merge deploys nothing:

```markdown
## Merge
- Base branch: `develop`
- Method: squash
- Before a merge: all checks green and 1 approval. GitHub enforces both.
- Who merges: a person

## After merge
### Healthy
None: a merge deploys nothing. The release team ships on Thursdays.
### Production smoke
None: see Healthy.
### Watch
None: see Healthy.
### Rollback
Revert PR, reviewed like any other.
### Land's record
One comment on the merged PR.
```

## When a project's rule and a skill's rule disagree

- **The project's doc beats a default.** The skill follows the doc.
- **A fixed rule beats the doc.** The skill does every step up to the one the rule forbids, stops, and hands that step to the dev with the rule and the doc's line. For example, when the doc forbids merge commits in a PR branch, `kstack:ship` merges nothing at the tail. When the base branch has moved, or the branch already holds a merge commit, it stops before full Verify and before it marks the PR ready, and gives the dev the rebase commands. `kstack:implement` and `kstack:effort` don't read that rule: when the base branch has moved, `kstack:effort` merges it in at its start, and a Checkpoint on the Effort branch merges it in too. On such a project, expect that stop at the tail.
- **A rule with no setting**, such as "every PR needs a changelog entry", goes in the project's `CLAUDE.md` or in Local notes. Skills follow it like any other instruction.

A skill never quietly picks its own rule over the project's.

## What changes on the local tracker

A project can keep the agent's tickets as Markdown files in the Local home, under `.scratch/tracker/`, in place of GitHub Issues. `kstack:setup` asks which. The Flows stay the same, with these differences:

- **Ids are written `k12`**, never `#12`, so GitHub links nothing by accident. The default branch name is the Effort's folder name, such as `k12-discount-line`.
- **The PR names its Effort with an `Effort:` line**, such as `Effort: k12`, in place of `Closes #12`. A merge can't close a file, so `kstack:ship` closes the Effort itself after the merge, and its folder moves to `done/`.
- **Follow-ups go in the PR body by title.** No colleague can open a local file, so the PR's Follow-ups section lists each follow-up's title. Each follow-up is a file in `tracker/inbox/`, marked `needs-triage`: a Checkpoint files what it finds outside its ticket, and `kstack:ship` files each pending contract step after the merge.
- **Evidence stays in `.scratch/verify/`.** A closing comment names the path of each Evidence file in place of attaching it. `kstack:pr` puts the final Evidence on the PR.
- **A session posts a comment through a script.** kstack's `scripts/comment-local.sh` stamps the comment's number and the local time, so no session types either. A posted comment is never changed: a correction is a new comment that names the one it replaces, such as `Replaces k14 c2.`
- **A doc line that reads or searches the tracker goes through the tracker doc.** When `kstack:setup` writes one doc and a repo doc's line reads or searches issues, such as a `gh issue list` in a reviewer rule, it writes the line through the tracker doc's Read or List and search, or Open, and `kstack:pr` runs such a line the same way.
- **A subagent's brief locates its items.** A brief that names a ticket or a spec gives its text, or the tracker doc's path with its id, so a subagent never looks for `k12` in GitHub Issues.
- **A park is answered at the desk.** Its push notification still fires, but no phone can open the file. Answer it by adding a comment headed `· dev` under the item's `## Comments`, by hand or with the script, then run `/kstack:effort <effort>` again. The run report gives each park's file path.
- **Nobody else sees the tickets.** A colleague can't read or claim one, and two machines never share an Effort. To pass work to a colleague, use the PR: `/kstack:handoff` posts its note on the ticket, which on local files no colleague can open.
