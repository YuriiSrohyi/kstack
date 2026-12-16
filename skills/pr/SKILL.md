---
name: pr
description: "Write a PR body and put it on the PR: an Effort's draft body at its first Checkpoint, or the final body at the tail. Use when opening a PR or writing its body."
argument-hint: "[draft | final] <effort | PR>"
metadata:
  credits:
    skill: show-me
    author: Dex Horthy
    organisation: Humanlayer
    url: "https://github.com/humanlayer/skills/blob/main/plugins/show-me/skills/show-me/SKILL.md"
---

# PR

A PR body is a **briefing**: it tells a reviewer who has the diff why the change exists, what it leaves out, how it was proved, what it could break and how to walk it back. It becomes the merge's commit message, so `git log` on the base branch carries it too.

In that commit, a closing keyword (`Closes`, `Fixes`, `Resolves`) followed by `#N` closes this repo's issue N, even inside backticks or a quote. Write an issue or PR in another repo in full, as `owner/repo#N`, such as a fixture case's issue.

Find each Project doc by its name, as `${CLAUDE_PLUGIN_ROOT}/references/project-docs.md` says. Before you write, read:

- **the review-and-land doc**: its PR lines (Title, Body), its Merge lines (Base branch, Method), the risk list, the important flag with its line "Who is asked to look", and Rollback. Each line with no project value keeps its default: a plain sentence as the title, kstack's body, the repo's default branch, squash, and nobody asked to look. A line that needs a tracker read or search, such as a "Who is asked to look" rule that depends on the issue a PR works, gets it through the tracker doc: a read as its Read says, a search as its List and search says, in place of any command that the line, or a doc it links to, names.
- **the tracker doc**: each step below names the tracker operation it runs, such as Read or Children. Run it as the doc's heading says. On "None" under an optional heading, use the fallback the step gives, and name it in the report.

Write every line with `kstack:technical-writing` and the glossary's terms. The title never takes a Conventional Commits prefix, unless the doc's Title line asks for one.

## Pick the body

- **Draft**: the Effort's first Checkpoint, once its commits are pushed. It opens the PR as a draft, so CI runs from the first push and anyone can follow the Effort.
- **Final**: the tail, once every ticket is closed and full Verify has run. It rewrites the draft so a reader can judge the PR in about a minute.

The caller says which, as the first argument. Without one, a PR whose tickets are all closed gets the final, and anything else gets the draft. A **final body** is one with a `## Merge Danger` section; a draft body has none.

**The Effort** is the item the caller names: a spec with its tickets as children, or a single issue when Spec was skipped. On a PR that exists, it's the body's **Effort line**, the one the PR link writes.

- **The Effort line**: as the tracker doc's PR link says, such as `Closes #<effort>`. When PR link says "None", it's `Effort: <id>`, with the id as the tracker writes it, no `#` and no closing keyword, so the merge closes nothing and `kstack:ship` closes the Effort after it.
- **Tickets**: the Effort's tickets, open and closed, as the tracker doc's Children says. With none, the items whose body says `Part of <effort>`, found as List and search says. A single-issue Effort is its own only ticket.
- **A ticket's state**: as the tracker doc's Close says, which kind of close it is. A ticket closed as dropped, or as a duplicate, is **dropped**.
- **An id** is written as the tracker writes it: `#13` on GitHub Issues, a plain `k13` on local files.
- **How we'll verify**: the spec's section of that name. For a single-issue Effort, its Verify: line.
- **The Effort branch**: the branch its PR comes from. Under a wide Wave the current branch can be a ticket's sub-branch, so name the Effort branch with `--head`.
- **The base**: the caller's base, or else the review-and-land doc's Base branch.

## Draft body

1. **Write it** to a temp file outside the repo:

   ```markdown
   <the Effort line>

   ## Tickets

   - [x] <id> <title>
   - [ ] <id> <title>
   ```

   One line per ticket, in the Effort's order, ticked when the ticket is closed as done. A dropped ticket's line reads `- [ ] ~~<id> <title>~~ (dropped)`.

   **Done when** the file lists every ticket of the Effort, each with its state from the tracker.

2. **Open the PR.** The title follows the doc's Title line, as step 6 of the final body says. With no PR yet there is no title to keep, so a placeholder you can't fill opens nothing: report the placeholder as a question for the caller.

   - No PR for the Effort branch yet: `gh pr create --draft --base <base> --head <effort-branch> --title "<title>" --body-file <file>`.
   - A PR with a draft body: `gh pr edit <pr> --body-file <file>`, which updates the ticks.
   - A PR with a final body: leave it, and report that.

   **Done when** `gh pr view <pr> --json isDraft,title,body` shows a draft PR with that title and body, or you reported a final body left in place, or, with no PR yet, you opened none and reported the placeholder.

## Final body

1. **Gather.** Read the Effort and its spec, as the tracker doc's Read says, then `gh pr diff <pr>` and `git log <base>..<effort-branch>`. Read each ticket's closing comments, the ones that start `## Checkpoint`, as Read says: a ticket `kstack:effort` sent back has one more for each round. A dropped ticket's comments count only when its commits are in that log and not reverted: then its line reads `- [ ] ~~<id> <title>~~ (dropped, its work is in)`, and the Summary says so. Read them for:

   - its commits and its Evidence, in `.scratch/verify/<ticket>/`;
   - the risk flags it raised;
   - the contract steps it left pending, such as a column to drop in a later Effort;
   - the follow-ups it filed, under Outside the ticket;
   - its Review findings marked Consider or Noted.

   Then find full Verify's Results and Evidence: its proof notes and files in `.scratch/verify/<effort>/`, and its Evidence comment on the PR, if it posted one: the latest comment that lists the How we'll verify lines with their Results and has attachments (`gh pr view <pr> --json comments`). Each full Verify run posts its own, so an older one holds Results from before a fix.

   A ticket that is still open, or a How we'll verify line with no Result, stops the final body: report what is missing and leave the draft in place.

   **Done when** you have, for every ticket, its closing comment read, or known it's dropped with none of its commits in the log, or all reverted, and for every How we'll verify line, its Result and its Evidence files or upload URLs.

2. **Merge Danger.** Run `kstack:blast-radius` on the Effort's diff. Take its one fact with the rung it reached, and its Door. Distrust your own "two-way door, small blast radius" call: a change that writes data, sends email, or changes what deployed code or open tabs call has effects a revert doesn't undo. Write Merge Danger no lighter than the hand-back's Risks and Door.

   **Done when** you hold `blast-radius`'s hand-back: the one fact and its rung (or "unproven"), and the Door with its why.

3. **Important.** The PR is important when any of these holds:

   - the Effort's diff falls under an item of the review-and-land doc's risk list. Read the files (`gh pr diff <pr> --name-only`) and what changed in them: an additive procedure in a contract file isn't a contract change, and a major upgrade shows only in a `package.json` line;
   - a ticket's closing comment flagged a risky area;
   - the Door is one-way.

   **Done when** you have checked every changed file against every risk-list item, and written down the items it touches, or "none".

4. **Evidence.** Uploads can't be deleted, so each file goes up once.

   - Full Verify's Evidence comment from step 1: take its upload URLs. Upload nothing.
   - No such comment: upload the files in one comment, as a fallback, and say so in the report. Run `gh pr comment <pr> --body-file <note> --attach <file>` with one `--attach` for each screenshot and the recording, where the note names each How we'll verify line and its Result. Read the URLs back from the comment.

   Upload only seeded test data, never a real person's data or a secret. A line with no screenshot, such as a change with no UI, shows the command that proved it and its output.

   **Done when** every Evidence file has exactly one upload on the PR, and you hold its URL.

5. **Write it** to a temp file. With kstack's body, in this order:

   ```markdown
   **Important:** <the risk-list items it touches, the risky area a ticket flagged, or why the door is one-way>

   ## Summary

   <one or two sentences: what the Effort does for the user, why, and what it leaves out>

   <the smallest view that makes the change clear>

   ## Evidence

   - <How we'll verify line>: `<Result>`

   <details><summary>Screenshots and recording</summary>

   ![<what it shows>](<upload URL>)

   <recording URL, on its own line>

   </details>

   ## Merge Danger

   **Door:** <one-way or two-way>. <why>

   **Blast Radius:** <one word>. <the one fact it's safe because of, and the rung it reached>

   ## Rollback

   <how to walk it back>

   ## Noted in review

   - <id>: <finding> (Consider)

   ## Follow-ups

   - <link, or title>

   ## Tickets

   - [x] <id> <title>

   <the Effort line>
   ```

   - **Important**: only on an important PR. It's the body's first line.
   - **Summary**: read [summary-views.md](summary-views.md), then pick from its menu.
   - **Evidence**: one line per How we'll verify line with its Result. Every screenshot and the recording go inside the `<details>`, embedded by upload URL. A video URL on its own line renders as a player.
   - **Merge Danger**: from step 2. A risk the hand-back confirmed gets a sentence.
   - **Rollback**: the form for the doc's merge Method:
     - **Squash**: "Revert the squash commit: `git revert <merge SHA>`."
     - **Merge commit**: "Revert the merge commit against its first parent: `git revert -m 1 <merge SHA>`."
     - **Another Method**, such as rebase and merge, which leaves no single merge commit: "The rollback is the dev's: revert the PR's commits on the base." `kstack:ship` hands this merge and its rollback to the dev.

     With a migration, say what stays in the database after the revert and the forward fix for a bad migration. Name each pending contract step from step 1, such as "Contract: drop `events.old_title`", because `kstack:ship` files a follow-up for each one after the merge. Add the review-and-land doc's own rollback rules, such as "fix forward only" for a pg-boss upgrade.
   - **Noted in review**: every Consider and Noted finding from the closing comments, by ticket. "None" when there are none. More than five go in a `<details>`.
   - **Follow-ups**: each follow-up the closing comments name, and each pending contract step, by its link from the tracker doc's Shareable link. When Shareable link says "None", by title, since the PR is the only place the team sees them. Leave the section out when there are none.
   - **Tickets**: every ticket, ticked, but a dropped one, which keeps its dropped line. The Effort line stays as the body's last line.

   **With a PR template**, when the doc's Body line names one, such as `.github/pull_request_template.md`: read the template, keep its headings in its order, and fill each one from steps 1 to 4. A checkbox you can't tick from the artifacts stays unticked, and a section with nothing to say gets "None" and why. Keep the template's own instructions, such as HTML comments, out of the body. Below the template, add kstack's four sections in this order: Evidence, Merge Danger, Rollback, then Tickets with Follow-ups above it when there are any. Leave out of them what the template already holds. The Important line, on an important PR, stays the body's first line, and the Effort line its last.

   The **first screen** (Important, Summary, the Evidence Results, Merge Danger and Rollback, or the template's opening sections) lets a reader judge the PR in about a minute. Below it there is no length cap, and any long list goes in a `<details>`.

   **Done when** the file has every section in that order, each filled from steps 1 to 4, and the prose passes `technical-writing`'s scan.

6. **Put it on the PR.** The **title** follows the doc's Title line. A **placeholder** is a part in angle brackets, such as `<sentence>` or `<source key>`. Every other part is literal text: write it as it stands. So the format `PROJ-123: <sentence>` gives "PROJ-123: Guests can bring a plus-one", with `PROJ-123` copied as it is. Fill `<sentence>` with a plain sentence, and any other placeholder from the Effort, such as `<source key>` from the spec's `Source:` line. A placeholder you can't fill is a question for the caller: leave the title as it is and report it. Run `gh pr edit <pr> --title "<title>" --body-file <file>`. For an important PR, also:

   - `gh pr edit <pr> --add-label important`;
   - request who the important flag's line "Who is asked to look" names, and nobody else. Nobody: request no one. A login or a team: `gh pr edit <pr> --add-reviewer <login or org/team>` for each. "GitHub picks from CODEOWNERS": request no one, since GitHub requests the code owners when the PR is ready for review. A request GitHub refuses, such as the PR's own author, goes in the report with its error.

   Leave the draft state alone: marking the PR ready is the caller's step.

   **Done when** `gh pr view <pr> --json title,body,labels,reviewRequests` shows the title and the body, and on an important PR the label and exactly the reviewers the doc names.

## Report

The PR URL and which body it got. For a final body: important or not and why, who was asked to look, the Door, the one fact's rung, and whether you uploaded Evidence as a fallback. End with **Not done**: every step you skipped or did differently, with why, including each optional tracker heading that said "None" and the fallback you took, or "none".
