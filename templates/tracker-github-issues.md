# Tracker: GitHub Issues

> **Template.** `kstack:setup` writes the project's tracker doc from this file when the agent's tickets go to the repo's GitHub Issues. Keep every heading, in this order: each is one tracker operation that skills name. The project may add its own headings after them. Each heading holds one of four values:
>
> - **The answer**, written out. Most headings below already hold it: the commands work in any GitHub repo.
> - **A link** to where the project already says it.
> - **None** with a reason, only where the project's docs or the dev say it has none, citing them. What setup didn't find is Open, not None. The eight core headings, Create through Triage labels, never say None. Under any other heading, None means a skill uses kstack's fallback for it and says so in its report.
> - **Open** with where setup looked, when nobody has answered yet.
>
> A heading with a guide line, in italics, needs the project's answer: replace the guide line with it. Keep a written line below it as the default where the repo shows no other rule. A line that has a default is never Open.
>
> `<owner>/<repo>`, in the opening paragraph and the check below it, is the repo that setup's tracker step picks: fill in each one, and leave no placeholder.
>
> Drop this note from the written doc.

Specs, tickets and Efforts live as issues in the GitHub repo `<owner>/<repo>`. Every operation runs through the `gh` CLI, which acts on the repo it resolves, and `{owner}/{repo}` in a `gh api` path is that repo too. It isn't always `origin`'s: in a clone with more than one GitHub remote, such as a GitHub fork with an `upstream` remote, `gh` can resolve to the other one, and `gh repo set-default` can point it at any repo. Write a multi-line body or comment to a file and pass it with `--body-file`. `gh` 2.99 or later is needed for `--attach`, and 2.94 or later for `--add-sub-issue`.

**Check the repo before the session's first write.** Before the first command in a session that writes to the tracker, whether it creates, comments, claims, labels, edits or closes, run `gh repo view --json nameWithOwner`. It must print `<owner>/<repo>`. When it prints any other repo, stop: write nothing, and tell the dev both names. Never run `gh repo set-default` to fix it: pointing `gh` at the repo is the dev's call. Reads need no check, and a session runs it once, not before every command.

## Create

`gh issue create --title "<title>" --body-file <file>`, with `--label <label>` for each label it starts with. It prints the issue's URL. The id is the number, `#<n>`, and a branch starts with it: `<n>-<short-name>`.

A title or body that would break a shell command, such as one with backticks, goes in a JSON file: `{"title": "<title>", "body": "<body>", "labels": ["<label>"]}`, posted with `gh api --method POST repos/{owner}/{repo}/issues --input <file>`.

## Read

- **The item**: `gh issue view <n> --json number,title,body,state,stateReason,labels,assignees,comments,url,closedAt`.
- **The comments in full**: `gh issue view <n> --comments`.
- **The parent**: `gh api repos/{owner}/{repo}/issues/<n>/parent`. A 404 means none.

## Edit

`gh issue edit <n> --body-file <file>` replaces the body.

## Children

- **Make a ticket a child**: `gh issue edit <effort> --add-sub-issue <ticket>`. With a `gh` older than 2.94: `gh api --method POST repos/{owner}/{repo}/issues/<effort>/sub_issues -F sub_issue_id=<ticket's database id>`, where the database id is `gh api repos/{owner}/{repo}/issues/<ticket> --jq .id`.
- **List an Effort's tickets**, open and closed: `gh api repos/{owner}/{repo}/issues/<effort>/sub_issues`.

## Comment

`gh issue comment <n> --body-file <file>`. GitHub records the time and the author. The dev and the run may post as the same login, so a comment the run posts starts with its own bold marker, such as `**Parked:` or `## Checkpoint`, and a comment without one is the dev's. Refer to a comment by its URL.

## Claim

- **Take**: `gh issue edit <n> --add-assignee @me`, as the session's first write.
- **Read who holds it**: `gh issue view <n> --json assignees`.
- **Release**: `gh issue edit <n> --remove-assignee @me`, then read the assignees back.

A ticket assigned to someone else is theirs: leave it.

## Close

- **Done**: `gh issue close <n>`.
- **Dropped**: `gh issue close <n> --reason "not planned"`.
- **Reopen**: `gh issue reopen <n>`.
- **Which kind**: `gh issue view <n> --json state,stateReason`. `COMPLETED` is done. `NOT_PLANNED` and `DUPLICATE` are dropped.
- **The original of a duplicate**: its latest duplicate event, `gh api graphql -F owner='{owner}' -F repo='{repo}' -F n=<n> -f query='query($owner:String!,$repo:String!,$n:Int!){repository(owner:$owner,name:$repo){issue(number:$n){timelineItems(itemTypes:[MARKED_AS_DUPLICATE_EVENT,UNMARKED_AS_DUPLICATE_EVENT],last:1){nodes{__typename ... on MarkedAsDuplicateEvent{isCrossRepository canonical{... on Issue{number}}}}}}}}'`. An unmark, an original in another repo or none named reads as dropped.

## Triage labels

_Map each role to the repo's label. Where the repo already has a label for the same job, such as `triage` for `needs-triage`, write that label and create no duplicate. Look in `gh label list`._

The five state roles, with the default label names:

| Role | Label | Meaning |
|---|---|---|
| `needs-triage` | `needs-triage` | The maintainer needs to evaluate this issue |
| `needs-info` | `needs-info` | Waiting on the reporter for more information |
| `ready-for-agent` | `ready-for-agent` | Fully specified, ready for an agent |
| `ready-for-human` | `ready-for-human` | Needs a person to do it |
| `wontfix` | `wontfix` | Will not be actioned |

- **Set or clear a role**: `gh issue edit <n> --add-label <label>` or `--remove-label <label>`.
- **The `parked` mark** is the `parked` label: `gh issue edit <n> --add-label parked` to set it, `--remove-label parked` to clear it, and `gh issue view <n> --json labels` to read it. When the repo has no `parked` label yet, `gh label create parked` first.

## Blocking

GitHub's native issue dependencies.

- **Add**: `gh api --method POST repos/{owner}/{repo}/issues/<ticket>/dependencies/blocked_by -F issue_id=<blocker's database id>`. The database id is `gh api repos/{owner}/{repo}/issues/<blocker> --jq .id`, not the number or the `node_id`. The blocker can belong to another Effort.
- **Remove**: `gh api --method DELETE repos/{owner}/{repo}/issues/<ticket>/dependencies/blocked_by/<blocker's database id>`.
- **Read**: `gh api repos/{owner}/{repo}/issues/<ticket>/dependencies/blocked_by` lists every blocker, the closed ones too. `issue_dependencies_summary.blocked_by` on the issue counts the open ones. A ticket is unblocked when every blocker is closed. Closing a blocker keeps its edges: the list still shows it, and only the open count drops.

## Effort state

`kstack:effort`'s `scripts/state.sh <effort> [<effort branch>]`, run in the Effort worktree. It reads the tracker through GraphQL and prints the JSON that `state.jq` reads.

## Attachments

`gh issue comment <n> --body-file <file> --attach <file>`, or `gh issue create ... --attach <file>`, with one `--attach` per file. `--attach` takes only an image or a video, so a log or a transcript goes in the comment's text. An upload can't be deleted, so post the comment once and attach only test data.

## List and search

`gh issue list --state open --json number,title,labels,assignees`, with `--label <label>`, `--state closed|all`, `--search "<words>"` and `--limit <n>` as needed. To compare titles that would break a shell command, save `gh issue list --state all --limit 1000 --json number,title` to a file and compare there.

## Category label

`bug` and `enhancement`: `gh issue edit <n> --add-label bug`.

## Shareable link

_Who can open the link: everyone when the repo is public, collaborators only when it is private. Look in `gh repo view --json visibility`._

The issue's URL: `gh issue view <n> --json url --jq .url`.

## PR link

The PR body carries `Closes #<effort>`, and the merge closes the Effort. The PRs that close an issue, merged or not: `gh api graphql -F owner='{owner}' -F repo='{repo}' -F n=<n> -f query='query($owner:String!,$repo:String!,$n:Int!){repository(owner:$owner,name:$repo){issue(number:$n){state closedByPullRequestsReferences(first:50,includeClosedPrs:true){nodes{number state createdAt headRefName}}}}}'`.

## Source item

_Where the team's own work items live, such as Jira or Linear, how to read the item an Effort came from, and how the PR names it. Keep the line below when the team keeps its work in this tracker._

This tracker: Efforts start here.

## Follow-ups

_Where an item that must outlive its Effort goes: this tracker, or the team's tracker that Source item names. Keep the line below when it is this tracker._

`gh issue create --title "<title>" --body-file <file> --label needs-triage`, linking the PR or the issue that found it. Search first, as List and search says, and comment on an open issue that already covers it.

## PRs as a request surface

_Yes or No: whether `kstack:triage` treats a PR from outside the team as a request, and who counts as outside, such as anyone without write access. Look in `CONTRIBUTING.md` and whether outside contributors open PRs._

## Wayfinding operations

Used by `kstack:wayfinder`. The **map** is a single issue, with **child** issues as tickets.

- **Map**: an issue labelled `wayfinder:map`, holding the Notes, Decisions-so-far and Fog body: `gh issue create --label wayfinder:map`.
- **Child ticket**: a sub-issue of the map, as Children says, labelled `wayfinder:<type>` (`research`, `prototype`, `grilling` or `task`). Once claimed, it is assigned to the driving dev.
- **Blocking**: native dependencies, as Blocking says.
- **Frontier**: the map's open sub-issues, minus any with an open blocker (`issue_dependencies_summary.blocked_by > 0`) or an assignee. The first in map order wins.
- **Claim**: `gh issue edit <n> --add-assignee @me`, the session's first write.
- **Resolve**: `gh issue comment <n> --body-file <answer>`, then `gh issue close <n>`, then add a pointer, the gist and the link, to the map's Decisions-so-far.
