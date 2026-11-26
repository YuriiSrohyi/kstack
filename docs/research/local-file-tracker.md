# Local-file tracker

Research for the ticket "Local-file tracker" on the map "kstack: a project-agnostic skill stack".

The question: what does a tracker made of local files in `.scratch/` provide, measured against what bq's skills do on GitHub Issues?

## Summary

- **Upstream's local tracker is a 30-line doc.** It is `skills/engineering/setup-matt-pocock-skills/issue-tracker-local.md` in mattpocock/skills. It is byte-identical at bq's Reviewed-through commit `5beb35b` and at HEAD `6f7f783`. Nothing changed for the local tracker between them.
- **It defines a file layout and a few line conventions.** A feature directory, a spec file, one file per ticket, a `Status:` line, a `Blocked by:` line, a `Type:` line, a `## Comments` heading, a `map.md` and a frontier scan. It defines no list, no close for a build ticket, no close reason, no reopen, no release of a claim, and no name on a claim.
- **bq does 28 distinct things on GitHub Issues.** Upstream's local doc covers 10 of them, 3 in part, and 15 not at all. The 15 are listed in Part 2.
- **An ignored `.scratch/` does not exist in a child worktree.** Tried: `ls .scratch` in a new worktree prints `No such file or directory`. A child that writes the same relative path makes a second private copy, and `git status` stays clean, so nothing warns.
- **Upstream's claim is not safe for two sessions.** Tried: with "read the file, then set `Status: claimed`", 3 of 3 sessions believed they held the ticket. `mkdir`, a `noclobber` file and `git update-ref` each gave exactly 1 winner of 20.
- **Most of what the GitHub flow leaves on issues has no home once the files are removed.** The spec, the ticket briefs, each ticket's closing comment, light Verify's Evidence, Parked comments and the decisions trail all live on issues today. Only full Verify's Results and Evidence are already on the PR.
- **bq's rules say the tracker is the durable state.** Part 4 lists 15 of them. The plainest is `effort/SKILL.md:36`: "The tracker and the pushed branches are the whole state". With local files that state sits on one machine, in a directory that `git worktree remove` deletes without asking.

## How to read this file

Each fact is marked one of three ways.

- **Read**: a file and line. The commit is named once here and holds for every citation of that source.
- **Tried**: a command and its result, run for this research.
- **Not established**: collected in its own section at the end.

Sources and the short names used below:

| Short name | What it is | Commit |
|---|---|---|
| `U:` | [mattpocock/skills](https://github.com/mattpocock/skills), cloned to `/tmp/kstack-research/mattpocock-skills` | old is `5beb35b040e3de97e54fa9e386d7e42d15c295c2` (2026-10-19). HEAD is `6f7f7831a625f040a8e06a0e7954826b87ce775a` (2026-11-25). Line numbers are HEAD's. |
| `LOCAL:` | `U:skills/engineering/setup-matt-pocock-skills/issue-tracker-local.md` | Same blob at both commits, so every line holds for both. |
| `GH:` | `U:skills/engineering/setup-matt-pocock-skills/issue-tracker-github.md` | HEAD, unless a line says old. |
| bq skill files, such as `implement:92` | `.claude/skills/bq/skills/<skill>/SKILL.md` in the extract at `/tmp/kstack-research/bq-main/` | bq main at `bfadb34` (2026-11-26). Tried: `diff -rq` of the extract against `git archive origin/main` printed nothing. |
| `unattended:`, `runners:`, `state.sh:`, `state.jq:` | `effort/unattended.md`, `effort/runners.md`, `effort/scripts/state.sh`, `effort/scripts/state.jq` | Same. |
| `issue-tracker.md:`, `verify.md:`, `testing.md:`, `skills.md:`, `flows/...` | Files in the extract's `docs/agents/` | Same. |

The tests ran in `/tmp/kstack-research/scratch-test/`, on git 2.36.1 and gh 2.104.0, on macOS.

## Part 1. The Upstream local tracker

### 1.1 What sets it up

- **Read** `U:skills/engineering/setup-matt-pocock-skills/SKILL.md:38-49`. The setup skill asks one question, Section A, and offers four trackers: GitHub, GitLab, local markdown, or "Other" as free prose. It records the choice in `docs/agents/issue-tracker.md`.
- **Read** the same file, line 46. Local markdown is offered as "good for solo projects or repos without a remote".
- **Read** line 28. An existing `.scratch/` directory is read as "a sign that a local-markdown issue tracker convention is already in use".
- **Read** lines 108-114. The setup skill copies a seed template: `issue-tracker-github.md`, `issue-tracker-gitlab.md` or `issue-tracker-local.md`. The triage label table comes from `triage-labels.md`, and only when the `triage` skill is installed.
- **Read** `U:.out-of-scope/mainstream-issue-trackers-only.md:13`. Upstream supports exactly three trackers first-class, and says "local markdown needs no CLI at all".
- **Read** `U:docs/engineering/setup-matt-pocock-skills.md:47`. "Local markdown is a full option, not a fallback." The same paragraph says "don't use local markdown if you use GitHub. They are alternatives, so pick one."
- **Read** `U:skills/engineering/wayfinder/SKILL.md:25`. With no tracker provided, wayfinder defaults to the local-markdown tracker. bq's `wayfinder/SKILL.md:25` carries the same sentence, because bq adopted the skill unchanged (`skills.md:189`).

### 1.2 Each operation it defines

The whole doc is 30 lines. This table is all of it.

| Operation | How the local doc writes it | Line |
|---|---|---|
| Where work lives | One directory per feature: `.scratch/<feature-slug>/` | `LOCAL:7` |
| Spec | `.scratch/<feature-slug>/spec.md` | `LOCAL:8` |
| Create ("publish to the issue tracker") | "Create a new file under `.scratch/<feature-slug>/` (creating the directory if needed)." | `LOCAL:13-15` |
| Ticket | One file per ticket: `.scratch/<feature-slug>/issues/<NN>-<slug>.md`, numbered from `01`, "never a single combined tickets file" | `LOCAL:9` |
| Read ("fetch the relevant ticket") | "Read the file at the referenced path. The user will normally pass the path or the issue number directly." | `LOCAL:17-19` |
| Child of a parent | By place only. The ticket file sits in its feature's `issues/` directory. There is no parent field. | `LOCAL:7-9` |
| Label | One `Status:` line "near the top of each issue file", holding a triage role string from `triage-labels.md` | `LOCAL:10` |
| Comment | "append to the bottom of the file under a `## Comments` heading" | `LOCAL:11` |
| Map (wayfinding) | `.scratch/<effort>/map.md`, holding the Notes, Decisions-so-far and fog | `LOCAL:25` |
| Child ticket (wayfinding) | `.scratch/<effort>/issues/NN-<slug>.md`, the question in the body. A `Type:` line holds `research`, `prototype`, `grilling` or `task`. A `Status:` line holds `claimed` or `resolved`. | `LOCAL:26` |
| Blocker (wayfinding) | "a `Blocked by: NN, NN` line near the top. A ticket is unblocked when every file it lists is `resolved`." | `LOCAL:27` |
| Frontier (wayfinding) | "scan `.scratch/<effort>/issues/` for files that are open, unblocked, and unclaimed". First by number wins. | `LOCAL:28` |
| Claim (wayfinding) | "set `Status: claimed` and save before any work" | `LOCAL:29` |
| Resolve (wayfinding) | Append the answer under an `## Answer` heading, set `Status: resolved`, then append a pointer to the map's Decisions-so-far in `map.md` | `LOCAL:30` |

Upstream's `to-tickets` skill adds the build-ticket file template.

- **Read** `U:skills/engineering/to-tickets/SKILL.md:62`. Local files are written "numbered from `01` in dependency order (blockers first)". The same skill has a second branch for "a real issue tracker" at line 63. It is the only Upstream skill that branches on the kind of tracker in its own text.
- **Read** the same file, lines 71-80. The local template is a title `# <NN>: <Ticket title>`, a `**What to build:**` paragraph, a `**Blocked by:**` line holding "the numbers/titles of the tickets that gate this one, or None (can start immediately)", a `**Status:** ready-for-agent` line, and acceptance checkboxes.

### 1.3 What it leaves undefined

Each line here is a **read** of an absence: the 30 lines of `LOCAL` hold no such rule.

- **List.** No operation lists or searches tickets. The only scan is the wayfinding frontier (`LOCAL:28`).
- **Close.** The Conventions section has no close. Only the wayfinding section has `Status: resolved` (`LOCAL:30`). A finished build ticket has no written state. `U:skills/engineering/implement-spec/SKILL.md:40` says to "resolve each ticket the way the issue tracker closes work", and the local doc does not say how.
- **Close reason and reopen.** Nothing tells "done" from "dropped". `wontfix` in `triage-labels.md:11` is the closest value.
- **"Open".** The frontier needs "open" files (`LOCAL:28`), and `Status:` has no value for open.
- **One line, three jobs.** `Status:` holds the triage role (`LOCAL:10`), and in the wayfinding section it holds `claimed` or `resolved` (`LOCAL:26`). Setting `Status: claimed` overwrites the triage role.
- **Who holds a claim.** `claimed` is a flag with no name.
- **Release a claim.** Not written.
- **Two formats for one field.** The tracker doc writes `Blocked by: NN, NN` (`LOCAL:27`). The `to-tickets` template writes `**Blocked by:**` in bold with numbers or titles (`U:skills/engineering/to-tickets/SKILL.md:75`). `Status:` has the same split.
- **Attachments.** None.
- **A reference to a ticket in another feature directory.** None. `NN` is a file in the same `issues/` directory.
- **Tracked or ignored.** Upstream never says whether `.scratch/` is committed. **Tried**: `git grep -n -i -E '\.scratch.{0,60}(commit|tracked|ignored)' HEAD` in the Upstream clone prints nothing. Upstream's own `.gitignore` holds `node_modules` and `.claude` only.
- **Worktrees and removal.** Nothing on either. `<effort>` in `LOCAL:25` is Upstream's lower-case word for a wayfinding effort. It is not bq's Effort.

Upstream also says how the local tracker is meant to be worked.

- **Read** `U:docs/engineering/to-tickets.md:39`. With local markdown the edges are worked "Top to bottom, by hand". Line 42: "The tracker only decides whether anything can act on them in parallel."
- **Read** `U:skills/engineering/ask-matt/SKILL.md:26`. On a local tracker the tickets are "worked blockers-first by hand".
- **Read** `U:docs/engineering/to-tickets.md:71`. One file per ticket replaced a single `tickets.md`, because "A single shared file also caused race conditions when parallel agents wrote to it."
- **Read** `U:docs/engineering/triage.md:96`. The local template has an open bug: a generated file can hold the acceptance criteria twice.
- **Read** `U:docs/engineering/implement-spec.md:68`. "A worktree holds only what git tracks."
- **Read** `U:skills/engineering/implement-spec/SKILL.md:25`. Upstream's own answer for notes that several worktrees share is "a directory outside the repo, accessible by all future subagents".

### 1.4 What changed between `5beb35b` and HEAD

20 commits lie between them (**tried**: `git rev-list --count 5beb35b..HEAD` prints 20).

- **The local tracker doc: nothing.** **Tried**: `git rev-parse` gives blob `0209a19af92c9c485cf3acc3d9e253171517ea17` at both commits. Its last change is commit `3216582` (2026-08-19), which removed em dashes.
- **The triage label table: nothing.** Blob `5276464244857a3cc29890ff4a978a197b21f3fc` at both.
- **The setup skill: two additions, neither about local files.** **Tried**: `git diff 5beb35b HEAD -- skills/engineering/setup-matt-pocock-skills/SKILL.md`. Line 25 now handles a legacy `CONTEXT.md`. Line 51 now requires a reachable repo for a GitHub or GitLab tracker.
- **The GitHub tracker doc changed.** Blocking moved into Conventions with the flags `gh issue create --blocked-by` and `gh issue edit <child> --add-blocked-by` for `gh` 2.94 and later (`GH:11`). A new "Count open blockers" entry was added (`GH:12`). Close became a comment followed by `gh issue close`, because "On an already-closed issue, `gh issue close --comment` drops the comment and still exits 0" (`GH:15`). A rule against filing into `mattpocock/skills` was added (`GH:19`).
- **bq's tracker doc is the old GitHub template.** **Tried**: `diff` of `git show 5beb35b:skills/engineering/setup-matt-pocock-skills/issue-tracker-github.md` against the extract's `docs/agents/issue-tracker.md` prints nothing. So bq's doc lacks the four changes above, and still says `gh issue close <number> --comment "..."` (`issue-tracker.md:13`).
- **The skills that touch the tracker changed in one way only.** `code-review`, `implement-spec`, `research` and `wayfinder` each gained "fresh context window" wording. No tracker step changed.
- **New at HEAD: an in-progress `software-factory` skill.** Commit `4ae2317` (2026-10-31) adds `U:skills/in-progress/software-factory/TICKET-TRACKERS.md`. Its type 5, "Repo-native tracker" (line 53), describes tickets stored as files in the repo. It says a factory picks it "when one developer drives agents locally and wants the plan in git, or as a run's working memory beside a real tracker", and that it "graduates to a git-host tracker once others file tickets".

### 1.5 How Upstream skills word their tracker steps

**Tried**: `grep -rnE '\bgh (issue|pr|api|label|repo|run)\b' skills` at HEAD, and `git grep` of the same pattern at `5beb35b`. Outside the three tracker templates, literal `gh` appears in two places at both commits: the setup skill, and one example sentence in `triage/AGENT-BRIEF.md:32`. Every other skill is generic.

| Upstream skill | How it words the tracker step | Line |
|---|---|---|
| `to-spec` | "publish it to the project issue tracker. Apply the `ready-for-agent` triage label" | `to-spec/SKILL.md:19` |
| `to-tickets` | "Publish the tickets to the configured tracker", then one branch for local files and one for a real tracker | `to-tickets/SKILL.md:58-63` |
| `triage` | "Query the issue tracker", "post an agent brief comment", "close the issue". Label strings come from the mapping. | `triage/SKILL.md:43, 58, 79-86` |
| `implement` | "fetch it from the issue tracker" | `implement/SKILL.md:9` |
| `implement-spec` | "every ticket resolved the way the issue tracker closes work". A draft PR only "If the issue tracker closes work through PRs". | `implement-spec/SKILL.md:11, 27, 40` |
| `code-review` | Issue references in commit messages, "fetched via the workflow in the tracker doc". Then a spec file under `docs/`, `specs/` or `.scratch/`. | `code-review/SKILL.md:29-31` |
| `wayfinder` | GitHub-shaped nouns: "a single issue", "labelled `wayfinder:map`", "assigning it", "resolution comment", "close the issue". It sends the reader to the tracker doc's "Wayfinding operations" for how the repo expresses them. | `wayfinder/SKILL.md:21, 25, 65-69, 125` |

All paths in that table are under `U:skills/engineering/`.

## Part 2. What bq does on GitHub Issues

### 2.1 Tracker operations

28 distinct things. The last column gives Upstream's local equivalent, or "None" with what breaks.

| # | Operation | Where bq uses it | Local-file equivalent in the Upstream doc |
|---|---|---|---|
| 1 | Create an issue: a spec, a ticket, a single-issue Effort, a map | `to-spec:63`, `to-tickets:89`, `scope:68`, `scope/UPGRADES.md:45`, `wayfinder:113-114`, `triage:90` | **Yes.** A new file under `.scratch/<feature-slug>/` (`LOCAL:13-15`, `LOCAL:9`). |
| 2 | File a follow-up issue that outlives the Effort, labelled `needs-triage` | `implement:75` (`gh issue create --label needs-triage`), `code-review:74`, `ship:92` (contract steps, after the deploy), `maintain-verification-skill:102`, `retro:93`, `upstream:67-71` | **None.** A file in the Effort's directory is removed with the Effort, and `bq:ship` files contract-step issues after the merge. A pending step such as "drop a column" is then tracked nowhere. |
| 3 | Read an issue in full: body, comments, labels, assignee, parent | `implement:92`, `verify:60`, `agent-ready:56`, `to-tickets:23`, `triage:70`, `pr:61`, `handoff:14`, `code-review:30`, `wayfinder:122` | **Yes.** Read the file (`LOCAL:17-19`). |
| 4 | Edit an issue body | `effort:85` (`gh issue edit <n> --body-file <file>`), `to-tickets:91`, `scope:68`, `wayfinder:125-126` | **In part.** Named only for `map.md` (`LOCAL:30`). Elsewhere it is a plain file edit. |
| 5 | List and search issues by state, label or text, open and closed | `triage:56-60`, `triage:72`, `ship:92` (`gh issue list --state all --limit 1000 --json number,title`), `maintain-verification-skill:102` (`gh issue list --state open --search`), `retro:47` | **None.** Only the frontier scan exists (`LOCAL:28`). Triage's three buckets and its duplicate search have nothing to query. |
| 6 | Parent and children: make a ticket a sub-issue, and list an Effort's tickets, open and closed | `to-tickets:89, 93`, `agent-ready:45`, `pr:30` (`gh api repos/{owner}/{repo}/issues/<effort>/sub_issues`), `ship:22`, `effort:15, 66`, `state.sh:36`, `state.jq:26` | **Yes, by place.** The tickets are the files in the feature's `issues/` directory (`LOCAL:7-9`). |
| 7 | Add a blocking edge | `to-tickets:89`, `triage:92`, `agent-ready:46`, `wayfinder:114`, `issue-tracker.md:43` | **Yes.** A `Blocked by:` line (`LOCAL:27`). |
| 8 | Read whether a ticket is blocked | `state.sh:33` (`issueDependenciesSummary { blockedBy }`), `state.jq:70`, `agent-ready:56`, `to-tickets:93`, `implement:198` ("Closing clears its `blocked_by` edges") | **Yes, by rule.** Open each listed file and read its `Status:` (`LOCAL:27`). There is no count to read. |
| 9 | Delete a blocking edge | `unattended:88` (`gh api -X DELETE repos/{owner}/{repo}/issues/<n>/dependencies/blocked_by/<id>`) | **In part.** Not named. It is an edit of the `Blocked by:` line. |
| 10 | A blocking edge to an issue outside the Effort, and a read of every edge, closed ones too | `unattended:91` (`gh api repos/{owner}/{repo}/issues/<n>/dependencies/blocked_by`), `flows/unattended.md:40` | **None.** `NN` names a file in the same directory. The unattended queue's "waits on #<n> merging" check has nothing to read. |
| 11 | Triage state label: `needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human`, `wontfix` | `triage:29-43, 89-99`, `to-tickets:89`, `scope:68`, `effort:68`, `unattended:48`, `agent-ready:47`, `to-spec:67` | **Yes.** The `Status:` line (`LOCAL:10`). |
| 12 | A category label, `bug` or `enhancement`, beside the state label | `triage:24-27`, `triage:39` | **None.** One `Status:` line holds one value. |
| 13 | The `parked` label: add, remove, read, create | `implement:43`, `unattended:20`, `effort:18, 96, 176`, `state.sh:32`, `state.jq:32, 52`, `unattended:104-105`, `flows/unattended.md:60` | **None.** `Status:` already holds the triage role or `claimed`. A parked ticket would read as frontier and start again, and the queue could not tell parked from ready. |
| 14 | Wayfinder labels: `wayfinder:map` and `wayfinder:<type>` | `wayfinder:21, 65, 113, 124` | **Yes.** The file name `map.md` and a `Type:` line (`LOCAL:25-26`). |
| 15 | Claim a ticket | `implement:92` (`gh issue edit <n> --add-assignee @me`), `wayfinder:67, 123`, `to-spec:66`, `flows/hands-on.md:51` | **Yes, weaker.** `Status: claimed` (`LOCAL:29`). It overwrites the triage role, and it is not safe for two sessions (Part 3). |
| 16 | Read who holds a claim: this session's login, someone else, nobody | `implement:92`, `state.sh:31, 35` (`viewer { login }`), `state.jq:51, 64, 69`, `effort:138` | **None.** The flag has no name. "Already yours: this resumes an interrupted Checkpoint" and the state `theirs` cannot be told apart. |
| 17 | Release a claim | `implement:101` (`gh issue edit <n> --remove-assignee @me`, then a read back), `implement:43`, `unattended:20`, `effort:176` | **None.** Not written. The value `Status:` held before the claim is gone. |
| 18 | Post a comment | `implement:27, 43-56, 75, 160-194`, `effort:46-55, 96-102, 165-171, 183`, `unattended:21-34, 38`, `tdd:34, 39, 40`, `triage:92-101`, `handoff:32`, `code-review:106`, `to-spec:68`, `wayfinder:125` | **Yes.** Append under `## Comments` (`LOCAL:11`), or `## Answer` for a wayfinding ticket (`LOCAL:30`). |
| 19 | Read comments with their author, time and link, and link to one comment | `state.sh:34`, `state.jq:29-33, 48, 72-78`, `effort:96, 101, 155, 176`, `implement:62` (`**Supersedes:` with the link), `pr:61`, `runners:19`, `triage:60` | **None.** Comments are text under one heading. `state.sh` and `state.jq` have no input, an answer after a park cannot be told from the run's own text, and `**Supersedes:` has nothing to link. |
| 20 | Attach Evidence files to an issue comment | `implement:160` (`gh issue comment <ticket> --body-file <file> --attach <file>`), `verify:105`, `verify.md:45`, `maintain-verification-skill:102` | **None.** Light Verify's screenshots have no durable place. `.verify/<ticket>/` is gitignored and lives in one worktree (`verify.md:42`). |
| 21 | Close a ticket as completed | `implement:198` (`gh issue close <ticket>`), `effort:174`, `verify:105, 143`, `wayfinder:125`, `ship:32`, `pr:47, 70` | **In part.** Only `Status: resolved`, and only in the wayfinding section (`LOCAL:30`). No close is written for a build ticket. |
| 22 | Close as not planned or as a duplicate, and read the reason | `effort:19, 91, 127` (`gh issue close <n> --reason "not planned"`), `unattended:88, 91`, `state.jq:55, 61-62`, `pr:47` (`--json state,stateReason`), `triage:95` | **None.** The states `dropped`, `closed-early` and `effort-dropped` cannot be read, and neither can `bq:pr`'s dropped line. |
| 23 | Reopen an issue, and read when it closed | `effort:91, 127` (`gh issue reopen <n>`), `effort:132` (`--json closedAt`), `state.jq:33` (`REOPENED`) | **None.** |
| 24 | Frontier query | `effort:18`, `effort:131`, `state.jq:71`, `wayfinder:69, 123`, `flows/one-command.md:52` | **Yes, for a map.** Scan the directory (`LOCAL:28`). "Open" has no written value, and `parked` does not exist. |
| 25 | `Closes #<effort>`: the PR closes the Effort issue at merge, the Effort is read from the PR's body, and the merged PRs that close an issue are read | `pr:17, 28, 39, 136, 145`, `ship:21`, `verify:61`, `implement:95`, `state.sh:36` (`closedByPullRequestsReferences`), `state.jq:25`, `unattended:77-84`, `code-review:30`, `flows/hands-on.md:44, 55` | **None.** `bq:pr`, `bq:ship` and `bq:verify` find the Effort through this line. The queue's "landed" test reads it. Worse, `pr:17` says a closing keyword followed by `#N` "closes this repo's issue N", so `Closes #1` written for a local ticket `01` would act on GitHub's issue or PR number 1. |
| 26 | A repo-wide number for the Effort and for each ticket | `effort:16` (branch `<effort>-<slug>`), `effort:93` (sub-branch `<effort branch>--<ticket>`), `implement:58` (`parked/<ticket>`), `verify:46-47` (`.verify/<ticket>/`), `unattended:84` (`git ls-remote --heads origin 'refs/heads/<n>-*'`), `implement:95` | **None.** `NN` starts at `01` in every feature directory, and the spec has a slug and no number. `parked/01` and `.verify/01/` would repeat from one Effort to the next. |
| 27 | A link anyone can open: the other dev, or the dev's phone | `effort:81, 136`, `flows/unattended.md:30, 79, 117`, `handoff:26, 32`, `wayfinder:17`, `ketchup:29` | **None.** A local path opens on one machine. A park cannot be answered away from the desk, and a handoff to a colleague has no issue to comment on. |
| 28 | Who wrote it: the viewer's login, the author's association with the repo, the reporter | `state.sh:34-35`, `state.jq:23, 30`, `triage:12, 60, 90` | **None.** |

The count: 10 with an equivalent (1, 3, 6, 7, 8, 11, 14, 15, 18, 24). 3 in part (4, 9, 21). 15 with none (2, 5, 10, 12, 13, 16, 17, 19, 20, 22, 23, 25, 26, 27, 28).

The ticket named five to start from. All five are in the "none" group or the weak group: `Closes #N` is 25, Evidence with `gh --attach` is 20, the `parked` label and Parked comment are 13 and 19, the assignee as a claim is 15 to 17, and native `blocked_by` is 7 to 10.

### 2.2 What `bq:effort`'s state script reads

- **Read** `state.sh:30-36`. One GraphQL query reads, for the Effort and each sub-issue: `number`, `title`, `state`, `stateReason`, the assignees' logins, the label names, `issueDependenciesSummary { blockedBy }`, and the last 100 comments with `createdAt`, `url`, `body`, `viewerDidAuthor` and `authorAssociation`. For the Effort it also reads `closedByPullRequestsReferences` with `state` and `mergedAt`, and the viewer's login.
- **Read** `state.jq:9-19`. A ticket's state comes from the opening words of the run's comments: `**Checkpoint started**`, `**Answered**`, `**Sent back**`, `**Parked:`, `**Resumed**`, `**Gate:`, `## Checkpoint`, `**Supersedes:` and `**Seam decided unattended**`.
- **Read** `state.jq:30`. Only comments by the viewer or by an owner, member or collaborator count.
- **Read** `state.jq:25, 31`. Comments older than the merge of a PR that closes the Effort are history. This compares a comment's time with a PR's merge time.
- **Read** `state.jq:53-71`. The states are `frontier`, `blocked`, `claimed`, `theirs`, `started`, `asking`, `sent-back`, `ready`, `parked`, `answered`, `done`, `closed`, `dropped`, and for the Effort `effort`, `effort-parked`, `effort-answered` and `effort-dropped`.
- **Read** `effort:42`. bq already names a fallback: the script "reads native sub-issues and blocking edges: where the tracker has neither, read the tickets by hand against the same table."
- **Read** `state.sh:38`. When `BQ_STATE_JSON` is set, the script runs `state.jq` on that JSON file and calls no `gh`. Its tests use this. A local tracker that printed the same JSON shape could feed it.

### 2.3 Code-host operations

These act on PRs, CI and branches. The code host stays GitHub, so they are not part of the tracker.

| Operation | Where bq uses it |
|---|---|
| Open a draft PR | `pr:53` (`gh pr create --draft --base <base> --head <effort-branch> --title "<title>" --body-file <file>`), `maintain-verification-skill:115` |
| Edit a PR's body and title | `pr:54`, `pr:151` |
| The `important` label on a PR, a reviewer request, the list of collaborators | `pr:153-154` |
| Read a PR: draft state, body, labels, head, `mergeable`, merge state, comments | `pr:57, 68, 158`, `ship:34, 48, 52, 66, 81`, `implement:154, 202`, `unattended:104`, `why:32`, `blast-radius:30` |
| Read a PR's diff | `pr:61, 80`, `maintain-verification-skill:119` |
| CI: read and watch checks, read a failed log, rerun a workflow, list runs for a commit | `implement:150`, `ship:59, 61, 64, 87` |
| Mark a PR ready | `ship:15, 46` |
| Merge | `ship:79` (`gh pr merge <pr> --squash --match-head-commit <H>`). Forbidden unattended: `unattended:12`. |
| Comment on a PR with attachments: full Verify's Evidence, the Evidence fallback, Land's record | `verify:107`, `pr:89`, `ship:91`, `verify.md:46` |
| Review threads: read, reply, resolve | `ship:53, 58`, `ship/scripts/threads.sh:7` |
| List open PRs, used as a lock | `upstream:17` |
| Remote branches: push, `git ls-remote`, `parked/<ticket>` | `implement:58, 153`, `effort:93, 164, 185`, `unattended:84` |
| Repo secrets and variables | `wizard/template.sh:158, 172` |
| External PRs as a triage surface | `triage:14, 62`, `issue-tracker.md:17-27` |

Two things sit on the border. Operation 25 links the tracker to the code host. And the flag "PRs as a request surface" is a code-host fact that lives in the tracker doc today (`issue-tracker.md:19`).

### 2.4 Where bq's wording is generic and where it is literal

- **Generic.** `to-spec:63` ("create it on the tracker, as the tracker doc says"), `to-tickets:89` ("as the issue-tracker doc says"), `triage:12`, `handoff:32`, `code-review:30`, `agent-ready:8`, `effort:28`. `scope`, `to-spec`, `to-tickets`, `triage`, `agent-ready`, `handoff`, `code-review`, `tdd` and `wayfinder` hold no `gh issue` command.
- **Literal `gh issue` or issue API calls** are in 8 files: `effort/SKILL.md` (lines 85, 91, 96, 127, 132, 174), `effort/unattended.md` (20-21, 81, 88, 91), `effort/scripts/state.sh` (39, with `state.jq` bound to the GraphQL shape), `implement/SKILL.md` (43, 75, 92, 101, 160, 198, 202), `verify/SKILL.md` (60, 105, 110, 143), `pr/SKILL.md` (30, 47, 61), `ship/SKILL.md` (22, 92) and `maintain-verification-skill/SKILL.md` (102). The project doc `verify.md:45` holds one too.
- **Generic words with a GitHub shape.** Even the generic skills name GitHub's model: "sub-issue", "native `blocked_by` edge", "label", "assignee", "comment", "close". Examples: `agent-ready:45-48`, `to-tickets:89`, `triage:92`.

## Part 3. `.scratch/` across git worktrees

`bq:effort` runs each ticket of a wider Wave in its own child worktree (`effort:145`). The cap is 3 (`testing.md:34`). Each child is its own top-level session that runs `/bq:implement #<ticket>` (`effort:149-157`), and `bq:implement` reads the ticket, claims it, comments on it and parks it itself (`implement:92, 160, 43`).

### 3.1 What a session in a child worktree sees

Setup: a repo whose `.gitignore` holds `.scratch/` and `.verify/`. The Effort branch `12-discount-line` is checked out in `repo/`, with `.scratch/discount-line/spec.md` and two ticket files.

**Tried** in the Effort worktree:

```
$ git status --porcelain            # prints nothing
$ git status --porcelain --ignored
!! .scratch/
```

**Tried**, the child worktree as `runners:38` makes it:

```
$ git worktree add --no-track -b 12-discount-line--01 ../repo-01 12-discount-line
$ cd ../repo-01 && ls -A
.git
.gitignore
README.md
$ ls .scratch
ls: .scratch: No such file or directory
```

The child sees the tracked `.gitignore` and no tickets. There is no spec, no ticket and no claim to read.

**Tried**, a child that writes the same relative path:

```
$ mkdir -p .scratch/discount-line/issues
$ echo 'Status: claimed' > .scratch/discount-line/issues/02-ui.md
$ git status --porcelain            # prints nothing
$ grep Status ../repo/.scratch/discount-line/issues/02-ui.md
**Status:** ready-for-agent
```

The child now has a second, private copy. Its tree is clean, so `bq:implement`'s clean-tree check (`implement:94`) passes and nothing warns. The Effort worktree's ticket is unchanged.

**Tried**, removing a child that holds ignored files:

```
$ git worktree remove ../repo-02    # holds .scratch/ and .verify/, no --force
$ echo $?
0
```

Both ignored directories are deleted with no warning. bq already handles this for Evidence: `runners:9` copies a child's `.verify/` to the Effort worktree before the worktree is freed.

**Tried**: `git clean -fd -n` leaves `.scratch/` alone. `git clean -fdx -n` prints `Would remove .scratch/`. `git stash push -u` and `git reset --hard` leave it.

**Tried**, one Orca-made workspace of bq's project: `git rev-parse --git-dir` ends in `.git/worktrees/<id>`. So that Orca workspace is a git worktree of one clone, and the facts above apply to it.

### 3.2 Ways several worktrees could share one set of tickets

| Way | What was tried | What it costs |
|---|---|---|
| **A. An absolute path into the Effort worktree**, named in each child's prompt | Not run on its own. It is the same file access that way B tests through a link. | Every skill takes a tracker root in place of `.scratch/` under the current directory. The tickets die with the Effort worktree. A child writes outside its own worktree. |
| **B. A symlink** `.scratch` in each child, pointing at the Effort worktree's directory | Reads and writes go through. With the ignore pattern `.scratch/`, `git status --porcelain` in the child prints `?? .scratch`, `git add -A -n` prints `add '.scratch'`, and `git worktree remove` fails with "contains modified or untracked files, use --force to delete it". With the pattern `.scratch` and no slash, the link is ignored, and `git worktree remove` deletes the link and leaves the target. | A step after each child worktree is made. Under Orca, Orca makes the worktree (`runners:16`), so the child or the orchestrator must add the link. The ignore pattern must have no trailing slash, or `implement:94` stops every child. |
| **C. The git common dir**, such as `$(git rev-parse --path-format=absolute --git-common-dir)/kstack-scratch/` | Both worktrees resolve the same path, `<Effort worktree>/.git/kstack-scratch`. A line appended from one is read from the other. `git status --porcelain --ignored` never shows it. It survives `git worktree remove`, `git clean -fdx` and `git gc --prune=now`. A fresh `git clone` does not carry it. | The files are not in `.scratch/`, so the dev does not see them in the file tree. Nothing removes them when the Effort ends unless a step does. From a child, `git rev-parse --git-common-dir` prints an absolute path, and from the main checkout it prints `.git`, so the flag `--path-format=absolute` is needed. |
| **D. A path outside every worktree**, in the home or temp directory | The worktree's own directory name differs per worktree (`repo`, `repo-01`, `repo-04`), and so does the branch. The common dir is the same from all three. So the key must come from the common dir or the remote, plus the Effort. | Outside the repo. The same visibility and cleanup costs as C. Upstream uses this for shared notes (`U:skills/engineering/implement-spec/SKILL.md:25`), and bq writes its prompt files to `${TMPDIR:-/tmp/}bq-effort-<effort>/` (`runners:7`). |
| **E. A tracked directory** on the Effort branch | Each child sees the tickets as of the commit it branched from. A claim edit shows as ` M` until committed. The other child and the Effort worktree still read `Status: ready-for-agent` after the first child commits its claim. A ticket added on the Effort branch later is absent in the children. Files added and later removed on the branch leave no net diff against `main` (`git diff --stat main...HEAD` prints nothing), and stay in the branch's history. | Every tracker write is a commit, or the tree is dirty and `implement:94` stops. Claims and comments reach other sessions only at merge back. Ticket text is pushed and runs CI. The history holds the files only until the branch is deleted after the squash merge. |
| **F. Only the orchestrator writes the tracker.** Each child gets its ticket text in its prompt and reports back through the Runner. | Not run. It is a design, not a file layout. | `bq:implement`'s own tracker steps (`implement:92, 101, 160, 198, 43, 27`) become hand-backs to the caller. A run started by hand, with no orchestrator, needs another path. `bq:effort` already posts the started comment and closes the ticket in sub-branch mode (`effort:46, 174`, `implement:198`), and Upstream's `implement-spec` passes "context pointers" to subagents (`U:skills/engineering/implement-spec/SKILL.md:17`). |

Ways A to D keep one copy of each file, so they need a claim that is safe for two writers. Way E has one copy per branch.

### 3.3 Two sessions claiming the same ticket at once

**Tried**, Upstream's rule from `LOCAL:29`, as "read the file, and when it is not claimed, set the `Status:` line", against one shared file:

| Test | Sessions that believed they held the claim |
|---|---|
| 20 shell processes, no pause between the read and the write | 12 of 20 |
| 3 processes, 1 second between the read and the write, as an agent that reads a file and then edits it | 3 of 3 |

After each test the file read `**Status:** claimed`, with nothing to say whose.

**Tried**, three claims that the system makes atomic, 20 processes each:

| Claim | Winners | Notes |
|---|---|---|
| `mkdir <store>/claims/02` | 1 of 20 | Works for ways A to D. |
| A file made under `set -o noclobber` | 1 of 20 | The file can hold the session id. |
| `git update-ref refs/kstack/claims/02 <sha> 0000000000000000000000000000000000000000` | 1 of 20, with the 20 split over two worktrees | The ref is visible from every worktree through `git for-each-ref refs/kstack`. `git update-ref -d` releases it. It needs no shared directory. |

**Tried**, the sub-branch as a claim: a second `git worktree add -b 12-discount-line--04` fails with "fatal: a branch named '12-discount-line--04' already exists". Under the `claude -p` Runner the sub-branch is named `<effort branch>--<ticket>` (`runners:38`), so git already refuses a second child worktree for one ticket.

**Tried**, way E, the tracked directory:

- Two children each commit the same line, `Status: claimed`, on their own sub-branch. Both merges into the Effort branch exit 0. The double claim is never seen.
- When each claim names its session, the second merge fails with "CONFLICT (content): Merge conflict in .scratch/discount-line/issues/01-schema.md". `bq:effort` would read that as a merge-back conflict and send the ticket back (`effort:165`).

How exposed bq is, **read**:

- One orchestrator picks the frontier and starts each child (`effort:131`), and a second orchestrator on the same Effort is ruled out (`effort:91`). So two children of one run do not race for a ticket.
- The race is open to a dev who runs `/bq:implement` by hand beside a run, and to two wayfinder sessions. `wayfinder:128` says "expect other sessions to be editing the tracker concurrently".
- The other dev on another machine does not share the files at all, under any of ways A to D.
- bq's GitHub claim is also a read followed by a write (`implement:92`), and the dev and the run may post as the same login (`effort:96`).

## Part 4. What must outlive the files

The files are removed when the Effort ends. Before the merge they must still be there: `bq:pr`'s final body reads the spec and every closing comment (`pr:61`), and `bq:ship` can send the run back to full Verify, which reads How we'll verify from the spec (`ship:69`, `verify:61`). A parked Effort can wait for days (`flows/unattended.md:30`). After the merge, `bq:ship` reads the pending contract steps from the PR body's Rollback section and not from the tracker (`ship:92`).

### 4.1 Each thing the GitHub flow leaves on issues

| Thing | Where bq puts it today | On the PR already? | Options for it to survive |
|---|---|---|---|
| **The spec** | The Effort issue's body (`to-spec:63`, template at `to-spec:89-150`). The PR points at it with `Closes #<effort>` (`pr:39, 136`). | In part. The final body holds a one or two sentence Summary and each How we'll verify line with its Result (`pr:100-108`). The problem statement, user stories, implementation decisions, seams, migration safety and out of scope are not on the PR. | 1. The spec in a `<details>` of the PR body. The body becomes the squash commit message (`pr:15`), so `git log` on the main branch would carry it. 2. The spec as one PR comment, which the squash commit does not carry. 3. A spec file committed to the repo. It shows in the diff and stays. `code-review:31` already looks for "A spec file under `docs/`, `specs/` or `.scratch/`". 4. Nothing more than the Summary and the verify lines. |
| **Ticket briefs** | Each ticket issue's body, to `agent-ready`'s template (`to-tickets:83-89`). The PR lists `- [x] #<ticket> <title>` (`pr:43, 134`). | Titles only, as links to the issues. | 1. Titles as plain text with no `#`, since `#01` would link to another issue or PR. 2. Each brief in a `<details>`. 3. Titles only, with the commits and the diff as the record. |
| **Verify: lines and light Verify's Results** | The line is in the ticket body (`agent-ready:36`). The Result is the first line of the ticket's closing comment (`implement:165`). | No. The final body's Evidence section lists the spec's How we'll verify lines only (`pr:108, 141`). A single-issue Effort is the exception: its Verify: line stands in (`pr:31`). | 1. One line per ticket in the PR body's Tickets list, with its Verify: line and Result. 2. The closing comment posted on the PR. |
| **Full Verify's Results and Evidence** | One Evidence comment on the PR per run (`verify:107`), with the uploads embedded in the final body by URL (`pr:86-93, 110-116`). | **Yes.** Nothing changes. | None needed. |
| **Light Verify's Evidence** | Key screenshots uploaded to the ticket's closing comment (`implement:160`, `verify.md:45`). Raw files in `.verify/<ticket>/`, gitignored (`verify.md:42`). | No. | 1. Upload to the PR. **Tried**: `gh pr comment --help`, `gh pr create --help` and `gh pr edit --help` on gh 2.104.0 each list `--attach`, for an image or a video. 2. Keep raw files only, which a colleague cannot open (`handoff:26`). Either way the order matters: in the Effort worktree the closing comment is posted before `bq:pr` opens the draft PR (`implement:160, 200`), so the first Checkpoint has no PR to upload to yet. |
| **The closing comment's other parts**: commits, flags, contract steps, Consider, Noted, outside the ticket, not done | The `## Checkpoint` comment on the ticket (`implement:162-194`). | In part. The final body gathers flags into Important, contract steps into Rollback, and Consider and Noted into "Noted in review" (`pr:61-66, 143-144`). "Outside the ticket" and "Not done" are not carried. | 1. The comment on the PR, once per Checkpoint. 2. The file until `bq:pr` has gathered it, then nothing. |
| **Follow-up issues** | New `needs-triage` issues (`implement:75`, `code-review:74`, `ship:92`). | No. | 1. A list in the PR body. 2. The project's real tracker, when it has one for intake. 3. A tracked file in the repo. |
| **Parked comments** | One `**Parked: <gate>**` comment on the ticket or the Effort, with the `parked` label and no assignee (`implement:43-56`, `unattended:18-34`). The dev answers on the issue (`flows/unattended.md:79`). | No. | 1. On the draft PR, where the dev can answer from a phone. A park at preflight, such as an agent-ready gap, comes before any edit (`implement:90`), and "a branch with no commits ahead of main can't open one" (`U:skills/engineering/implement-spec/SKILL.md:27`). 2. In the ticket file, with the push notification as the only thing that leaves the machine, answered by an attended rerun. |
| **The decisions trail** | Comments with fixed openings: `**Seam decided unattended**` (`tdd:40`), `**Answered**` (`effort:183`), `**Gate:` (`implement:27`), `**Supersedes:` (`implement:62`), `**Resumed**` (`effort:99`), `**Sent back**` (`effort:168`), `**Checkpoint started**` (`effort:49`). | Seams decided unattended reach the closing comment (`implement:196`) and are meant for the PR (`flows/unattended.md:48`). The rest are on issues only. | 1. PR comments. 2. A section of the PR body, written at the tail from the files. 3. A tracked trail file. The trail's own rule is "never edit or delete it" (`implement:62`), which a local file cannot enforce. |
| **Scope's decisions** | In the spec, marked "decided in the spec" (`to-spec:22`). Glossary and ADR edits ride as acceptance criteria and are committed with the code (`to-spec:139`, `scope:71`). | The glossary and ADR edits are in the repo already. | Same as the spec. |
| **A wayfinder map** | One issue labelled `wayfinder:map`, with its tickets as sub-issues (`wayfinder:21`). | No, and it has no PR. See below. | 1. A tracked file. 2. The destination artifact alone, such as the spec the map ends in. |
| **Wayfinder resolution comments** | A comment on each ticket, then a pointer in the map's Decisions-so-far (`wayfinder:125`). Research findings go on a pushed `research/<name>` branch that is never merged (`wayfinder:115`). | No. The research branch is in git on the code host, so it survives whatever the tracker is. | As the map. |

A map does not fit "removed when the Effort ends". `skills.md:23` says "A wayfinder map can lead to several Efforts", and `effort:71` says a map "takes many sessions with the dev". A map comes before any Effort, so it has no branch, no PR to carry it, and no Effort end to remove it at.

### 4.2 bq rules that assume the tracker is the durable record

| Rule | Where |
|---|---|
| "The tracker and the pushed branches are the whole state, so a rerun of `/bq:effort #<effort>` picks up where the last run stopped. Keep nothing anywhere else." | `effort:36` |
| "State is the tracker and the branch, as in Hands-on. A closed ticket is done, the run's last comment on an open ticket says where it is, and the draft PR is the Effort." Resume "after a stop, a crash or a closed laptop" is a rerun. | `flows/one-command.md:83` |
| "**State** is the tracker and the branch, nothing else." A state store and a plan file were both turned down because "its state is on the tracker" and "tickets live on the tracker". | `skills.md:617, 638, 639` |
| "Every break point leaves its hand-off on the tracker or the branch, so a new session starts from there, not from the old conversation." | `flows/hands-on.md:84` |
| "Every change goes through an issue, so the work can be claimed and the PR can close it." | `flows/hands-on.md:39` |
| An unattended run's trail is "The tracker and the branch, as in every Flow", with one comment per park and per decide-and-log, never an edit. | `flows/unattended.md:89-96`, `unattended:38`, `implement:62` |
| The dev answers a park "from your phone on the issue". Without push, "nothing is lost: each park is a comment on its issue". | `flows/unattended.md:30, 79, 117` |
| The queue judges each Effort session "from the tracker, never from its last message alone". | `unattended:103` |
| "A session's last message is a claim: judge its ticket from the state, the ticket's comments and `git log`". | `effort:140` |
| A ticket is checked after filing "because the tracker holds what the next session reads". | `to-tickets:91` |
| "The issue may wait days while the code moves", so a brief leaves out file paths. | `agent-ready:14` |
| For a colleague, a handoff keeps "to artifacts they can open: a pushed commit, a PR or an issue comment, never a local path." | `handoff:26` |
| Under the `claude -p` Runner, a gate is a ticket comment and an exit, and the answer resumes the session. | `runners:42`, `implement:27`, `tdd:39` |
| The final PR body is gathered from each ticket's closing comments, and an open ticket stops it. | `pr:61, 70` |
| Uploads are posted once, because they "can't be deleted". | `implement:160`, `verify:103` |

One bq rule already points the other way. `source-driven-development:71` says "A squash merge keeps only the PR body."

## Not established

- **Orca and duplicate child worktrees.** Whether `orca orchestration worker-start --worktree new-child --name <ticket>-<slug>` refuses a name that exists. Only plain `git worktree add -b` was tried.
- **Orca worktrees in general.** One Orca workspace was checked and is a git worktree of one clone. Whether every Orca child worktree is was not checked.
- **Permissions.** Whether Claude Code lets a session in a child worktree write to the Effort worktree, to the git common dir or to a home or temp path with no prompt. It matters unattended, where a prompt under `claude -p` "is denied on the spot, which parks" (`unattended:44`).
- **The PR body's size limit**, and whether a long spec fits in it.
- **The GitHub claim under one login.** Whether two sessions that share a login can both add the assignee and both go on. Read only (`implement:92`, `effort:96`), not tried.
- **`--attach` on a PR.** Read from `--help` on gh 2.104.0. No file was uploaded.
- **Temp directory cleanup** by the OS, for way D.
- **The oldest git that has `--path-format=absolute`.** Tried on 2.36.1 only.
- **An end-to-end run.** No bq or Upstream skill was run against local files. Part 1 is a reading of the doc, and Part 3 tests git and the file system.
- **Upstream's `#200`**, the local template bug, was read from Upstream's docs page and not opened.

## Surprises, and where the ticket's or the map's assumptions do not hold

1. **Nothing changed Upstream for the local tracker.** The ticket asks for the doc at two commits. It is the same blob. Every tracker change since `5beb35b` is in the GitHub and GitLab templates, and bq's own `docs/agents/issue-tracker.md` is the old GitHub one.
2. **The local doc has no list and no close.** The ticket's first bullet names "create, read, list, child tickets, blocking, claim, labels, comments, close". Upstream's doc has no list at all, and a close only as `Status: resolved` for a wayfinding ticket. Claim and label share one line.
3. **Upstream does not use the local tracker the way v1 would.** It describes it as worked "by hand", "top to bottom", for "solo projects or repos without a remote", and says "don't use local markdown if you use GitHub". Local tickets with GitHub PRs and Waves of 3 is a pairing Upstream does not describe.
4. **Upstream never says `.scratch/` is ignored.** The map's "removed when the Effort ends" and the ticket's worktree bullet both assume it. Tracked, it is visible in every worktree, and then claims and comments do not cross worktrees until a merge.
5. **In bq each child is its own session and talks to the tracker itself.** That is why the worktree question bites. In Upstream's `implement-spec` the workers are subagents that get pointers from the orchestrator.
6. **`#N` is unsafe with local ticket numbers.** A local ticket `01` written as `#1` in a PR body links to GitHub's number 1, and after `Closes` it closes it (`pr:17`).
7. **The PR is the natural second home, and it is not there at the start.** A park at preflight and the first Checkpoint's closing comment both come before the draft PR exists.
8. **A map is not inside an Effort.** So "removed when the Effort ends" gives no rule for a local map. This map itself is worked by several agents at once on GitHub Issues, which local ignored files on one machine cannot do across machines.
9. **bq already has three hooks that help.** The `.verify/` copy rule for a per-worktree ignored directory (`runners:9`), the by-hand fallback for a tracker without native edges (`effort:42`), and `BQ_STATE_JSON` as a second input to `state.jq` (`state.sh:38`).
10. **The tracker contract is wider than nine verbs.** Of the 15 things with no local equivalent, 6 are not operations on a ticket at all: a repo-wide number (26), a link anyone can open (27), authorship (28), comment metadata (19), the PR link (25), and issues that outlive the Effort (2).
