# The tracker step

Read when the dev has picked the tracker, in the full form or the one-doc form, and when [`CHECK.md`](CHECK.md) checks a tracker doc.

The tracker is one of two: this repo's GitHub Issues, written from `templates/tracker-github-issues.md`, or local files, written from `templates/tracker-local-files.md`. Setup has no third choice. A dev who wants another tracker, such as Jira, writes the tracker doc by hand, and setup checks only its core headings.

## GitHub Issues

1. **Check first.** `gh repo view --json nameWithOwner,hasIssuesEnabled` must succeed and show `hasIssuesEnabled: true`. When it fails, say what is missing, such as "`gh` can't reach the repo: no origin on GitHub" or "Issues are off in the repo's settings", and offer local files. Wait for the dev's pick.
2. **Map the labels.** The Triage labels heading maps five roles, `needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human` and `wontfix`, plus the `parked` mark. Read `gh label list --limit 200`. Where the repo has a label for a role's job under another name, such as `triage` for `needs-triage`, map the role to it in the table and create no duplicate. A label counts by its job, read from its name and description, not by its spelling. Every other role keeps its default name.
3. **The labels to create** are the roles and the mark with no label in the repo. They go in the draft, and you create them only on the dev's yes, with `gh label create <name> --description "<the template's meaning>"`. In the one-doc form, show the list and ask for that yes before you write the doc.

## Local files

Create the tracker's folder when you write the tracker doc, never before: in the full form's step 5, the one-doc form's step 4, or the check's step 5. It goes in the Local home, `tracker/`, with a `next-id` file that holds `1` and the empty folders `inbox/`, `maps/` and `done/`. Skip what already exists, and never change a `next-id` that is there.

## What the dev's answers fill

- **Source item** and **Follow-ups**: from the question about the team's own tracker, which the full form asks, and the check asks when it adds a tracker doc. When the team keeps its work elsewhere, name it, and say how to read an item, through the team tracker's CLI or MCP server where the repo has one. When it doesn't, keep the template's line, "This tracker". The one-doc form asks no such question: keep the line where the template has one, and fill the rest from what the repo shows or as Open.
- **Shareable link**, on GitHub Issues: from `gh repo view --json visibility`.
- **PRs as a request surface**, on GitHub Issues: from `CONTRIBUTING.md` and whether people outside the team open PRs, or Open.

## The core headings

A tracker doc must have these eight headings, and none of them can say None: **Create, Read, Edit, Children, Comment, Claim, Close, Triage labels**.

A tracker doc that lacks one, or says None under one, is **refused**: name each such heading, say that no skill can use the doc until it holds an answer there, and change nothing in it. When the doc came from one of kstack's tracker templates, show the template's text for that heading as the proposed fix, and write it on the dev's yes. A doc that came from no template is the dev's own: check only the eight core headings, and leave every other heading to the dev.
