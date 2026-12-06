# Tracker: GitHub Issues

Specs, tickets and Efforts for kstack live as issues in `YuriiSrohyi/kstack`. Every operation runs through the `gh` CLI, which acts on the repo it resolves, and `{owner}/{repo}` in a `gh api` path is that repo too. It isn't always `origin`'s: in a clone with more than one GitHub remote, such as a GitHub fork with an `upstream` remote, `gh` can resolve to the other one, and `gh repo set-default` can point it at any repo. Write a multi-line body or comment to a file and pass it with `--body-file`. `gh` 2.99 or later is needed for `--attach`.

**Check the repo before the session's first write.** Before the first command in a session that writes to the tracker, whether it creates, comments, claims, labels, edits or closes, run `gh repo view --json nameWithOwner`. It must print `YuriiSrohyi/kstack`. When it prints any other repo, stop: write nothing, and tell the dev both names. Never run `gh repo set-default` to fix it: pointing `gh` at the repo is the dev's call. Reads need no check, and a session runs it once, not before every command.

## Create

`gh issue create --title "<title>" --body-file <file>`. It prints the issue's URL. The id is the number, `#<n>`, and a branch starts with it: `<n>-<short-name>`.

## Read

`gh issue view <n> --json number,title,body,state,stateReason,labels,assignees,comments,url`. The parent is in `gh api repos/{owner}/{repo}/issues/<n>/parent` (a 404 means none).

## Edit

`gh issue edit <n> --body-file <file>` replaces the body.

## Children

- **Make a ticket a child**: `gh issue create --parent <effort> ...`, or `gh issue edit <effort> --add-sub-issue <ticket>` afterwards. With an older `gh`: `gh api --method POST repos/{owner}/{repo}/issues/<effort>/sub_issues -F sub_issue_id=<ticket's database id>`, where the database id is `gh api repos/{owner}/{repo}/issues/<ticket> --jq .id`.
- **List an Effort's tickets**, open and closed: `gh api repos/{owner}/{repo}/issues/<effort>/sub_issues`.

## Comment

`gh issue comment <n> --body-file <file>`. GitHub records the time and the author. A comment the run posts starts with its own bold marker, such as `**Parked:` or `## Checkpoint`, so a later comment can tell the run's from the dev's. Refer to a comment by its URL.

## Claim

- **Take**: `gh issue edit <n> --add-assignee @me`, as the session's first write.
- **Read who holds it**: `gh issue view <n> --json assignees`.
- **Release**: `gh issue edit <n> --remove-assignee @me`, then read the assignees back.

A ticket assigned to someone else is theirs: leave it.

## Close

- **Done**: `gh issue close <n>`. Never hand the comment to `close`: on an issue that is already closed, `gh` drops it and still exits 0. When the close has a closing comment, post it first, as Comment says, then close.
- **Dropped**: `gh issue close <n> --reason "not planned"`.
- **Reopen**: `gh issue reopen <n>`.
- **Which kind**: `gh issue view <n> --json state,stateReason`. `COMPLETED` is done. `NOT_PLANNED` and `DUPLICATE` are dropped.

## Triage labels

The five state roles use the default label names, and all five exist in the repo:

| Role | Label | Meaning |
|---|---|---|
| `needs-triage` | `needs-triage` | The maintainer needs to evaluate this issue |
| `needs-info` | `needs-info` | Waiting on the reporter for more information |
| `ready-for-agent` | `ready-for-agent` | Fully specified, ready for an agent |
| `ready-for-human` | `ready-for-human` | Needs a person to do it |
| `wontfix` | `wontfix` | Will not be actioned |

- **Set or clear a role**: `gh issue edit <n> --add-label <label>` / `--remove-label <label>`.
- **The `parked` mark** is the `parked` label: `gh issue edit <n> --add-label parked` to set, `--remove-label parked` to clear, and `gh issue view <n> --json labels` to read.

## Blocking

GitHub's native issue dependencies.

- **Add**: `gh api --method POST repos/{owner}/{repo}/issues/<ticket>/dependencies/blocked_by -F issue_id=<blocker's database id>`. The database id is `gh api repos/{owner}/{repo}/issues/<blocker> --jq .id`, not the number or the `node_id`. The blocker can belong to another Effort.
- **Remove**: `gh api --method DELETE repos/{owner}/{repo}/issues/<ticket>/dependencies/blocked_by/<blocker's database id>`.
- **Read**: `gh api repos/{owner}/{repo}/issues/<ticket>/dependencies/blocked_by` lists the blockers. `issue_dependencies_summary.blocked_by` on the issue counts the open ones. A ticket is unblocked when every blocker is closed.

## Effort state

`skills/effort/scripts/state.sh <effort> [<effort branch>]`, run in the Effort worktree. It reads the tracker through GraphQL and prints the JSON that `state.jq` reads.

## Attachments

`gh issue comment <n> --body-file <file> --attach <file>`, one `--attach` per file. `--attach` takes only an image or a video, so a log or a transcript goes in the comment's text. A file is capped at 10 MB, and an upload can't be deleted.

## List and search

`gh issue list --state open --json number,title,labels,assignees`, with `--label <label>`, `--state closed|all` and `--search "<words>"` as needed.

## Category label

`bug` and `enhancement`: `gh issue edit <n> --add-label bug`.

## Shareable link

The issue's URL: `gh issue view <n> --json url --jq .url`. The repo is private until [Open the repo](https://github.com/YuriiSrohyi/kstack/issues/40), so only collaborators can open it.

## PR link

The PR body carries `Closes #<effort>`. The merge closes the Effort.

## Source item

This tracker: kstack's work starts here. There is no other team tracker.

## Follow-ups

`gh issue create --title "<title>" --body-file <file> --label needs-triage`, linking the PR or issue that found it.

## PRs as a request surface

No. A PR in this repo is the maintainer's own change, never a feature request.

## Wayfinding operations

Used by `kstack:wayfinder`. The **map** is a single issue, with **child** issues as tickets.

- **Map**: an issue labelled `wayfinder:map`, holding the Notes, Decisions-so-far and Fog body: `gh issue create --label wayfinder:map`.
- **Child ticket**: a sub-issue of the map, as Children says, labelled `wayfinder:<type>` (`research`, `prototype`, `grilling` or `task`). Once claimed, it is assigned to the driving dev.
- **Blocking**: native dependencies, as Blocking says.
- **Frontier**: the map's open sub-issues, minus any with an open blocker (`issue_dependencies_summary.blocked_by > 0`) or an assignee. The first in map order wins.
- **Claim**: `gh issue edit <n> --add-assignee @me`, the session's first write.
- **Resolve**: `gh issue comment <n> --body-file <answer>`, then `gh issue close <n>`, then add a pointer, the gist and the link, to the map's Decisions-so-far.
