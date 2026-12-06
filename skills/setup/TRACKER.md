# The tracker step

Read when the dev has picked the tracker, in the full form or the one-doc form, and when [`CHECK.md`](CHECK.md) checks a tracker doc.

The tracker is one of two: this repo's GitHub Issues, written from `templates/tracker-github-issues.md`, or local files, written from `templates/tracker-local-files.md`. Setup has no third choice. A dev who wants another tracker, such as Jira, writes the tracker doc by hand, and setup checks only its core headings.

## GitHub Issues

1. **Pick the repo.** Read two repos: the one `gh` resolves to, with `gh repo view --json nameWithOwner`, and `origin`'s, from `git remote get-url origin`, its last two path parts with no `.git`. Then read whether `origin`'s repo is a GitHub fork: `gh repo view <origin's repo> --json isFork,parent`.
   - **The same repo, and no GitHub fork**: that is the repo. Ask nothing.
   - **Two different repos, or a GitHub fork**: ask the dev which repo the tickets go into. Name each repo you read, the fork's parent included, and make `origin`'s repo the default. Wait for the answer.
   - **No `origin` on GitHub**, because the clone has no `origin` or it is on another host: the repo `gh` resolves to is the only one you read, and there is no fork to read. Ask the dev whether the tickets go into it, and wait for the answer.

   Make no other tracker `gh` call, for Issues, labels or visibility, until the repo is picked, neither before these reads nor in the same command: those come after the pick, as steps 3 and 4 and Shareable link say. Setup only reads here: it never runs `gh repo set-default`, and changes no `gh` or git setting. When `gh` resolves to no repo, say so, offer local files, and wait for the dev's pick.
2. **Name the repo in every later `gh` call.** When the picked repo isn't the one `gh` resolves to, every `gh` call setup makes after the pick names it, in one of three ways: as the argument of `gh repo view <repo>` (it rejects `--repo`); as `--repo <repo>` on `gh label list` and `gh label create`; and written out in place of `{owner}/{repo}` in a `gh api` path. That covers the labels setup creates and the `gh label list` that their Done when reads. In the check, the picked repo is the one the tracker doc names, or the one step 1 picks when the doc names none.
3. **Check that Issues are on.** `gh repo view --json hasIssuesEnabled`, with the repo named as step 2 says, must show `hasIssuesEnabled: true`. When it doesn't, say "Issues are off in the repo's settings" and offer local files. Wait for the dev's pick.
4. **Map the labels.** The Triage labels heading maps five roles, `needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human` and `wontfix`, plus the `parked` mark. Read `gh label list --limit 200`, with `--repo` as step 2 says. Where the repo has a label for a role's job under another name, such as `triage` for `needs-triage`, map the role to it in the table and create no duplicate. A label counts by its job, read from its name and description, not by its spelling. Every other role keeps its default name.
5. **The labels to create** are the roles and the mark with no label in the repo. They go in the draft, and you create them only on the dev's yes, with `gh label create <name> --description "<the template's meaning>"`, with `--repo` as step 2 says. In the one-doc form, show the list and ask for that yes before you write the doc.
6. **Say in the report when `gh` resolves elsewhere.** When the picked repo isn't the one `gh` resolves to, the report names both, and says that the tracker doc's check will stop every tracker write in this clone until the dev points `gh` at the picked repo, such as with `gh repo set-default <repo>`, which the dev runs, not setup.

## Local files

Create the tracker's folder when you write the tracker doc, never before: in the full form's step 5, the one-doc form's step 4, or the check's step 5. It goes in the Local home, `tracker/`, with a `next-id` file that holds `1` and the empty folders `inbox/`, `maps/` and `done/`. Skip what already exists, and never change a `next-id` that is there.

## What the dev's answers fill

- **Source item** and **Follow-ups**: from the question about the team's own tracker, which the full form asks, and the check asks when it adds a tracker doc. When the team keeps its work elsewhere, name it, and say how to read an item, through the team tracker's CLI or MCP server where the repo has one. When it doesn't, keep the template's line, "This tracker". The one-doc form asks no such question: keep the line where the template has one, and fill the rest from what the repo shows or as Open.
- **The repo**, on GitHub Issues: the repo that step 1 picked, as `<owner>/<repo>`, in place of each `<owner>/<repo>` in the template's opening paragraph and the check below it.
- **Shareable link**, on GitHub Issues: from `gh repo view --json visibility`, with the repo named as step 2 says.
- **PRs as a request surface**, on GitHub Issues: from `CONTRIBUTING.md` and whether people outside the team open PRs, or Open.

## The core headings

A tracker doc must have these eight headings, and none of them can say None: **Create, Read, Edit, Children, Comment, Claim, Close, Triage labels**.

A tracker doc that lacks one, or says None under one, is **refused**: name each such heading, say that no skill can use the doc until it holds an answer there, and change nothing in it. When the doc came from one of kstack's tracker templates, show the template's text for that heading as the proposed fix, and write it on the dev's yes. A doc that came from no template is the dev's own: check only the eight core headings, and leave every other heading to the dev.
