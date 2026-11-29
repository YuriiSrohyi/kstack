---
name: pr
description: "Write a PR body and put it on the PR: an Effort's draft body at its first Checkpoint, or the final body at the tail. Use when opening a PR or writing its body."
argument-hint: "[draft | final] <effort issue | PR>"
metadata:
  credits:
    skill: show-me
    author: Dex Horthy
    organisation: Humanlayer
    url: "https://github.com/humanlayer/skills/blob/main/plugins/show-me/skills/show-me/SKILL.md"
---

# PR

A PR body is a **briefing**: it tells a reviewer who has the diff why the change exists, what it leaves out, how it was proved, what it could break and how to walk it back. It becomes the squash commit message, so `git log` on the main branch carries it too.

In that commit, a closing keyword (`Closes`, `Fixes`, `Resolves`) followed by `#N` closes this repo's issue N, even inside backticks or a quote. Write an issue or PR in another repo in full, as `owner/repo#N`, such as a fixture case's issue.

Before you write, read the project's review-and-land doc. Find each Project doc by its name, as `${CLAUDE_PLUGIN_ROOT}/references/project-docs.md` says. It sets the title, the risk list and the important flag. Write every line with `technical-writing` and the glossary's terms. The title never takes a Conventional Commits prefix.

## Pick the body

- **Draft**: the Effort's first Checkpoint, once its commits are pushed. It opens the PR as a draft, so CI runs from the first push and the other dev can follow the Effort.
- **Final**: the tail, once every ticket is closed and full Verify has run. It rewrites the draft so a reader can judge the PR in about a minute.

The caller says which, as the first argument. Without one, a PR whose tickets are all closed gets the final, and anything else gets the draft. A **final body** is one with a `## Merge Danger` section; a draft body has none.

**The Effort** is the issue the caller names: a spec issue with its tickets as sub-issues, or a single issue when Spec was skipped. On a PR that exists, it's the `Closes #<effort>` line of the body.

- **Tickets**: the Effort's open and closed sub-issues (`gh api repos/{owner}/{repo}/issues/<effort>/sub_issues`). With no sub-issues, the issues whose body says `Part of #<effort>`, or the task list in the Effort's body. A single-issue Effort is its own only ticket.
- **How we'll verify**: the spec's section of that name. For a single-issue Effort, its Verify: line.
- **The Effort branch**: the branch its PR comes from. Under a wide Wave the current branch can be a ticket's sub-branch, so name the Effort branch with `--head`.

## Draft body

1. **Write it** to a temp file outside the repo:

   ```markdown
   Closes #<effort>

   ## Tickets

   - [x] #<ticket> <title>
   - [ ] #<ticket> <title>
   ```

   One line per ticket, in the Effort's order, ticked when the ticket is closed as completed. A ticket closed as not planned or as a duplicate (`gh issue view <ticket> --json state,stateReason`) is **dropped**: its line reads `- [ ] ~~#<ticket> <title>~~ (dropped)`.

   **Done when** the file lists every ticket of the Effort, each with its tracker state.

2. **Open the PR.** The base is the repo's default branch, unless the caller names another.

   - No PR for the Effort branch yet: `gh pr create --draft --base <base> --head <effort-branch> --title "<title>" --body-file <file>`.
   - A PR with a draft body: `gh pr edit <pr> --body-file <file>`, which updates the ticks.
   - A PR with a final body: leave it, and report that.

   **Done when** `gh pr view <pr> --json isDraft,title,body` shows a draft PR with that title and body, or you reported a final body left in place.

## Final body

1. **Gather.** Read the Effort issue and its spec, `gh pr diff <pr>`, and `git log <base>..<effort-branch>`. Read each ticket's closing comments, the ones that start `## Checkpoint` (`gh issue view <ticket> --comments`): a ticket `kstack:effort` sent back has one more for each round. A dropped ticket's comments count only when its commits are in that log and not reverted: then its line reads `- [ ] ~~#<ticket> <title>~~ (dropped, its work is in)`, and the Summary says so. Read them for:

   - its commits and its Evidence;
   - the risk flags it raised;
   - the contract steps it left pending, such as a column to drop in a later Effort;
   - its Review findings marked Consider or Noted.

   Then find full Verify's Results and Evidence: its proof notes and files in `.verify/<effort>/`, where the project's verify doc puts them, and its Evidence comment on the PR, if it posted one: the latest comment that lists the How we'll verify lines with their Results and has attachments (`gh pr view <pr> --json comments`). Each full Verify run posts its own, so an older one holds Results from before a fix.

   A ticket that is still open, or a How we'll verify line with no Result, stops the final body: report what is missing and leave the draft in place.

   **Done when** you have, for every ticket, its closing comment read, or known it's dropped with none of its commits in the log, or all reverted, and for every How we'll verify line, its Result and its Evidence files or upload URLs.

2. **Merge Danger.** Run `blast-radius` on the Effort's diff. Take its one fact with the rung it reached, and its Door. Distrust your own "two-way door, small blast radius" call: a change that writes data, sends email, or changes what deployed code or open tabs call has effects a revert doesn't undo. Write Merge Danger no lighter than the hand-back's Risks and Door.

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

5. **Write it** to a temp file, in this order:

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

   - #<ticket>: <finding> (Consider)

   ## Tickets

   - [x] #<ticket> <title>

   Closes #<effort>
   ```

   - **Important**: only on an important PR. It's the body's first line.
   - **Summary**: read [summary-views.md](summary-views.md), then pick from its menu.
   - **Evidence**: one line per How we'll verify line with its Result. Every screenshot and the recording go inside the `<details>`, embedded by upload URL. A video URL on its own line renders as a player.
   - **Merge Danger**: from step 2. A risk the hand-back confirmed gets a sentence.
   - **Rollback**: usually "Revert the squash commit." With a migration, say what stays in the database after the revert and the forward fix for a bad migration. Name each pending contract step from step 1, such as "Contract: drop `events.old_title`", because `kstack:ship` files an issue for each one after the deploy. Add the review-and-land doc's own rollback rules, such as "fix forward only" for a pg-boss upgrade.
   - **Noted in review**: every Consider and Noted finding from the closing comments, by ticket. "None" when there are none. More than five go in a `<details>`.
   - **Tickets**: every ticket, ticked, but a dropped one, which keeps its dropped line. `Closes #<effort>` stays, so the merge closes the Effort.

   The **first screen** (Important, Summary, the Evidence Results, Merge Danger and Rollback) lets a reader judge the PR in about a minute. Below it there is no length cap, and any long list goes in a `<details>`.

   **Done when** the file has every section in that order, each filled from steps 1 to 4, and the prose passes `technical-writing`'s scan.

6. **Put it on the PR.** Run `gh pr edit <pr> --title "<title>" --body-file <file>`. For an important PR, also:

   - `gh pr edit <pr> --add-label important`;
   - request the other dev as reviewer: each repo collaborator with write access who isn't the PR's author (`gh api repos/{owner}/{repo}/collaborators --jq '.[] | select(.permissions.push) | .login'`), with `gh pr edit <pr> --add-reviewer <login>`.

   Leave the draft state alone: marking the PR ready is the caller's step.

   **Done when** `gh pr view <pr> --json body,labels,reviewRequests` shows the body, and on an important PR the label and the reviewer.

## Report

The PR URL and which body it got. For a final body: important or not and why, the Door, the one fact's rung, and whether you uploaded Evidence as a fallback. End with **Not done**: every step you skipped or did differently, with why, or "none".
