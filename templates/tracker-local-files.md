# Tracker: local files

> **Template.** `kstack:setup` writes the project's tracker doc from this file when the agent's tickets go to local files. Keep every heading, in this order: each is one tracker operation that skills name. The project may add its own headings after them. Each heading holds one of four values:
>
> - **The answer**, written out. Most headings below already hold it: the files work the same in every project.
> - **A link** to where the project already says it.
> - **None** with a reason, when the tracker has none. The eight core headings, Create through Triage labels, never say None. Under any other heading, None means a skill uses kstack's fallback for it and says so in its report.
> - **Open** with where setup looked, when nobody has answered yet.
>
> A heading with a guide line, in italics, needs the project's answer: replace the guide line with it. Keep a written line below it as the default where the project shows no other rule. A line that has a default is never Open.
>
> Drop this note from the written doc.

Specs, tickets and Efforts are Markdown files in the Local home, at `~/.kstack/projects/<owner>/<repo>/tracker/`. Every worktree reaches that folder as `.scratch/tracker/`, because `.scratch` links to the Local home. Every worktree and clone on this machine sees one copy, and removing a worktree deletes none of it.

**Limits.** This is one dev's tracker on one machine:

- No colleague can read or claim a ticket.
- A park is answered at the desk. A push notification still fires.
- A handoff to a colleague goes through the PR.
- Two machines never share an Effort.
- Nothing is deleted. A closed Effort moves to `done/`, and the dev deletes `done/` at will.

**Layout.**

```
.scratch/tracker/
  next-id                       the next number, such as 21
  k12-discount-line/            an Effort: a folder with spec.md, also with no tickets
    spec.md
    k13-schema.md               its tickets
    k14-editor.md
  inbox/
    k20-drop-old-discount-column.md   a follow-up
  maps/<name>/map.md            a wayfinder map, its tickets beside it
  done/                         closed Efforts
```

- **One counter per repo** numbers Efforts, tickets and follow-ups. An id is written `k12`, never `#12`, so GitHub links nothing by accident.
- **Names are built from the id**: the folder `k12-discount-line` is also the Effort's branch name under the default Branch name pattern, `<id>-<short-name>`. Another pattern keeps the id, such as `feature/PROJ-123-k12-discount-line`.
- **Evidence is not here.** It sits in `.scratch/verify/<ticket id>/`, as Attachments says.

**File format.** One line per job at the top of the file, then the body, then the comments:

```markdown
# k14: Discount line in the editor

State: open
Label: ready-for-agent
Parked: no
Claim: none
Blocked by: k13

## What to build
...

## Comments

### c1 · 2026-11-26 11:15 · run
**Parked: seam** Should the discount apply before or after tax?

### c2 · 2026-11-26 13:30 · dev
Before tax.
```

- **`State:`** is `open`, `done` or `dropped`.
- **`Label:`** is one state role from Triage labels, or `none`.
- **`Parked:`** is `yes` or `no`.
- **`Claim:`** is the name of the worktree that holds the item, or `none`.
- **`Blocked by:`** lists the ids that block it, such as `k13, k15`, or `none`.
- **`Source:`**, on a spec only, names the team's item it came from, as Source item says.
- **The body** is everything between the top lines and `## Comments`.

## Create

1. When `.scratch/tracker/` is missing, create it, with a `next-id` file that holds `1` and the folders `inbox/`, `maps/` and `done/`.
2. Read the number in `next-id`. While `find .scratch/tracker/ -name 'k<number>-*'` finds an item, add one to the number. Write the number plus one back to `next-id`. The item's id is `k<number>`. Two sessions that create an item at the same moment can still take one number, as two claims can.
3. Write the file with the title line, the top lines and the body, and an empty `## Comments` section:
   - **A spec, or a single-issue Effort**: `k<n>-<short-name>/spec.md`, a new folder.
   - **A ticket**: `k<n>-<short-name>.md` in its Effort's folder.
   - **A follow-up**: `inbox/k<n>-<short-name>.md`.

It returns the id, `k<n>`, which is unique in the repo and safe in a branch name, and the file's path, which opens the item. A branch starts with the id: `k<n>-<short-name>`.

## Read

Find the item by its id with `find .scratch/tracker/ -name 'k<n>-*'`, and read it. For an Effort, `find` returns its folder: read the folder's `spec.md`. The top lines give the state, the label, the park and the claim. The parent of a ticket is the `spec.md` of the folder it sits in. An Effort or a follow-up has no parent.

## Edit

Replace the body: everything between the top lines and `## Comments`. Leave the title, the top lines and the comments as they are.

## Children

- **Make a ticket a child**: create it in the Effort's folder, as Create says. Its place makes it a child.
- **List an Effort's tickets**, open and closed: every `k*.md` file in the Effort's folder, beside `spec.md`, in `.scratch/tracker/` or in `done/`.

## Comment

A comment is a header `### c<n> · <YYYY-MM-DD HH:MM> · run` or `· dev` under the item's `## Comments`, with the comment's number in that file and the local time, then the text. `run` marks a comment a session posts, and `dev` one the dev writes. Refer to a comment by the item's id and its number, such as `k14 c2`.

- **Post**: write the text to a file, then run kstack's `scripts/comment-local.sh <id> <run|dev> <text file>` from the worktree, such as `sh "<plugin folder>/scripts/comment-local.sh" k14 run notes.md`. The plugin folder is two above the base directory of the kstack skill you were loaded from, the one that holds `.claude-plugin/`: write its path out, since Claude Code fills it in only in a `SKILL.md`. The script finds the item as Read does, takes the next number, stamps the header with the clock's local time, appends the comment and prints its reference, such as `k14 c3`. A session posts only through the script, and never types a header. The dev may write a `· dev` comment by hand.
- **No script**: when the plugin folder has no `scripts/comment-local.sh`, as an older kstack doesn't, append the comment by hand: the next number after the highest `c<n>` in the file, and the time `date '+%Y-%m-%d %H:%M'` prints, never one you type. Name the fallback in your report.
- **A posted comment is never changed.** A correction is a new comment that names the one it replaces, such as `Replaces k14 c2.`, before anything else it says. Only a disclaimer or heading that the posting skill requires at the top comes before it.

## Claim

- **Take**: read the `Claim:` line. When it says `none`, write this worktree's name there, as the session's first write, and read it back.
- **Read who holds it**: the `Claim:` line.
- **Release**: write `none` in the `Claim:` line, then read it back.

A ticket whose `Claim:` line names another worktree is that session's: leave it. Two sessions that claim one ticket in the same second can both believe they hold it, as a claim on GitHub Issues can.

## Close

- **Done**: `State: done`.
- **Dropped**: `State: dropped`.
- **Reopen**: `State: open`.
- **Which kind**: the `State:` line.

Closing an Effort also moves its folder into `done/`, and reopening it moves the folder back.

## Triage labels

The five state roles keep their names in the `Label:` line: `needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human` and `wontfix`. Set or clear a role by rewriting the `Label:` line, with `none` for no role.

The `parked` mark is the `Parked:` line: `yes` to set it, `no` to clear it.

## Blocking

None: files have no native edges. kstack's fallback writes them in the `Blocked by:` line.

## Effort state

`kstack:effort`'s `scripts/state-local.sh <effort> <effort branch>`. It reads the Effort's folder, in `.scratch/tracker/` or in `done/`, and the merged PRs of the Effort branch, and prints the JSON that `state.jq` reads. The branch follows the review-and-land doc's Branch name pattern; with no branch given, the script takes the folder's name, the default pattern's. To print the states, hand that JSON to `state.sh`:

```sh
f="$(mktemp)" && sh state-local.sh k12 <effort branch> > "$f" && KSTACK_STATE_JSON="$f" sh state.sh k12 <effort branch>
```

## Attachments

A ticket's Evidence stays in `.scratch/verify/<ticket id>/`. The comment names the path of each file in that folder, and nothing is copied.

## List and search

A scan of the tracker folder. `done/` holds closed Efforts, so a search for open items leaves it out:

- **By state**: `grep -rl --include='*.md' --exclude-dir=done '^State: open' .scratch/tracker/`.
- **By label**: the open items, piped through `xargs -r grep -l '^Label: needs-triage'`.
- **By text**: the open items, piped through `xargs -r grep -li '<words>'`.

A closed item can also sit outside `done/`, such as a ticket dropped from an open Effort, so these searches scan the whole folder:

- **Every item, closed ones too**: drop the state filter and `--exclude-dir=done`, such as `grep -rli --include='*.md' '<words>' .scratch/tracker/` by text.
- **Closed items only**: `grep -rl --include='*.md' -e '^State: done' -e '^State: dropped' .scratch/tracker/`.

## Category label

None: the one `Label:` line holds the state role, and the files keep no category.

## Shareable link

None: the files are on this machine only, so no colleague or phone can open them.

## PR link

None: a merge can't close a file.

## Source item

_Where the team's own work items live, such as Jira or Linear, how to read the item an Effort came from, through the team tracker's CLI or MCP server, and how the PR names it. Write "This tracker: Efforts start here." when the team keeps its work nowhere else._

A spec that came from a team item carries a `Source:` line with the item's key or link.

## Follow-ups

_Where an item that must outlive its Effort goes: this tracker, or the team's tracker that Source item names. Keep the line below when it is this tracker._

This tracker: a file in `inbox/` with `Label: needs-triage`, made as Create says, linking the PR or the item that found it. `kstack:triage` runs on the inbox.

## PRs as a request surface

No: this tracker holds only the dev's own items.

## Wayfinding operations

Used by `kstack:wayfinder`. The **map** is a folder in `maps/`, with its child tickets beside it.

- **Map**: `maps/<name>/map.md`, holding the Notes, Decisions-so-far and Fog body. It outlives any one Effort.
- **Child ticket**: `maps/<name>/k<n>-<short-name>.md`, made as Create says, with a `Type:` line under the top lines: `research`, `prototype`, `grilling` or `task`.
- **Blocking**: the `Blocked by:` line.
- **Frontier**: the map's open child tickets, minus any whose `Blocked by:` line names an open item or whose `Claim:` line names a worktree. The lowest id wins.
- **Claim**: the `Claim:` line, as Claim says, the session's first write.
- **Resolve**: a comment with the answer, as Comment says, then `State: done`, then a pointer, the gist and the ticket's id, in the map's Decisions-so-far.
