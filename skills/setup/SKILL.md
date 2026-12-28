---
name: setup
description: "Write a project's Project docs and their index, or check them. Use when asked to set up kstack in a repo, when a skill needs a shaped doc that is in neither home (`kstack:setup <doc>`), or to check a set-up repo's docs."
argument-hint: "[tracker | testing | verify | review-and-land | dependencies]"
---

# Setup

Setup writes a project's Project docs: the five **shaped docs**, whose headings kstack fixes, and the **index** that names every Project doc. It reads the repo, fills each heading, and writes. Setup is no gate: a skill that needs a missing shaped doc calls `kstack:setup <doc>` and carries on.

## The two forms

- **`/kstack:setup`**, the **full form**: all five shaped docs and the index, shown as one draft and written on the dev's yes. In a repo that is already set up it is the **check**: follow [`CHECK.md`](CHECK.md) in place of steps 3 to 5. A full setup that you start by yourself still waits for the yes.
- **`kstack:setup <doc>`**, the **one-doc form**: `<doc>` is `tracker`, `testing`, `verify`, `review-and-land` or `dependencies`. It writes that one doc to the Local home and returns to the caller, whose final report shows the dev the doc. When the dev called it, its own final reply does. It also runs in a repo that was never set up. Follow [One doc](#one-doc).

## The rules

- **Read, never run.** Run none of the project's commands: no test, build, install or script, not even to prove a command works. A wrong command is caught the first time a skill uses it. Read-only `gh` calls are allowed: the repo's settings, its labels and its branch rules. Shell commands that only read, such as `git`, `ls` and `cat`, are reads too.
- **Every heading holds one of four values**: the answer, a link to where the project already says it, **None** with a reason, or **Open** with where you looked: `Open: looked in the CI workflows and the README, found no rollback steps.` **Absence is Open.** A thing you didn't find, such as no test folder, no deploy workflow or no app yet, means that nobody has written it yet, never that the project has none: write Open, with where you looked. In a brand-new repo most headings are Open, and they fill up as the project grows. None is the project's own claim: write it only where the project's docs or the dev say so, such as a README line "This library has no UI", and cite it. A None line the template already holds, such as the local-files tracker's "None: files have no native edges.", is kstack's fact about the tracker: keep it. A line that has a default is never Open: keep the default where the repo shows no other rule.
- **A shaped doc points.** Where the project already says it, in `CONTRIBUTING.md`, the README or its own docs, link there, such as "See `docs/agents/testing.md`, Checks." Copy only what is short.
- **Only the dev marks a doc "not used".** Every doc gets a path in the index.
- **Setup's writes stay in the repo's Project docs and in `~/.kstack/`**, apart from the one-doc form's draft in a temp folder. Setup adds no permission rule and names none in its report, writes nothing in `~/.claude/`, builds no tooling (no test runner, CI, hooks or verify skill), and creates a label only on the dev's yes. It changes no `gh` or git setting, and never runs `gh repo set-default`.

## Where things go

`sh "${CLAUDE_PLUGIN_ROOT}/scripts/index.sh" --home` prints this repo's **Local home**, `~/.kstack/projects/<owner>/<repo>/`, and creates nothing. The templates are in `${CLAUDE_PLUGIN_ROOT}/templates/`.

| | Local home | Shared home |
|---|---|---|
| The five shaped docs | In the Local home: `tracker.md`, `testing.md`, `verify.md`, `review-and-land.md`, `dependencies.md` | `docs/agents/`, or the folder the dev names, with the same file names |
| The index | `index.md` in the Local home | A `## kstack` section at the end of `CLAUDE.md`, or of `AGENTS.md` when the repo has `AGENTS.md` and no `CLAUDE.md`. A repo with neither gets a new `CLAUDE.md` that holds only the section. |
| Committed | Never | The dev commits the files. Setup writes them and stops: no branch, no commit, no PR. |

- **The index** follows `templates/index.md`: one line per Project doc, in its order, with its "Read before" line word for word. A path is relative to the repo root, and a Local-home doc's path goes through the `.scratch` link, such as `.scratch/testing.md`. A new `index.md` starts with the template's `## kstack` heading and opening line.
- **An own doc** (Product doc, Glossary, ADRs, Coding standards) gets the path where the repo keeps it, such as `ADRs: docs/decisions/`. Look for the usual names and for a doc that `CLAUDE.md`, `AGENTS.md` or the README names. For one that doesn't exist yet, write the path where it would be created, marked "(not written yet)" after the path's backticks: the template's default for the home, such as ``- **Glossary**: `GLOSSARY.md` (not written yet). Read before…``, or `.scratch/GLOSSARY.md` in a Local-home project. The Local notes line goes only in the Local home's `index.md`.
- **A file already at a path you would write** is the project's own doc, such as a `docs/agents/testing.md` written before kstack: the shaped doc links to it, and goes at a path that is free, such as `docs/agents/kstack/testing.md`, which the draft names. Setup overwrites only a file that it wrote.
- **What the template says to drop**, its note and its guide lines in italics, is left out of the written doc. Keep every heading in the template's order.
- **The Local home folder and the `.scratch` link** are made by `sh "${CLAUDE_PLUGIN_ROOT}/scripts/index.sh"`, run from the repo root once the index is written: it makes the folder, links `.scratch` to it in this worktree, and hides the link in `.git/info/exclude`. Make the folder with `mkdir -p` before you write a file into it.

## Full form

### 1. Find the state

Run `sh "${CLAUDE_PLUGIN_ROOT}/scripts/index.sh" --home`. The repo is **set up** when the Local home has `index.md`, or `CLAUDE.md` or `AGENTS.md` has a `## kstack` heading.

**Done when** you have the Local home's path, and know whether the repo is set up. When it is, go to [`CHECK.md`](CHECK.md) now.

### 2. Read the repo

Read every template in `${CLAUDE_PLUGIN_ROOT}/templates/`. Each guide line says what its heading must answer and where to look. Look in all of these, and in what they name:

- `package.json` scripts, or a Makefile, and the other task runners the repo uses;
- the CI workflows, the git hooks and the deploy and hosting config;
- the PR template, CODEOWNERS, and the project's `.claude/` folder, its MCP servers (`.mcp.json`) and its own skills;
- end-to-end tooling, seed scripts and the test folders;
- the manifests, lockfiles and runtime version files;
- `CLAUDE.md`, `AGENTS.md`, `CONTRIBUTING.md`, the README and the docs they name;
- read-only `gh`: `gh repo view --json nameWithOwner,defaultBranchRef,squashMergeAllowed,mergeCommitAllowed,rebaseMergeAllowed`, and the default branch's rules, `gh api repos/{owner}/{repo}/rules/branches/<default>`. A call that fails is a fact for the Open line, not a stop. The tracker's own reads, its labels, its visibility and whether Issues are on, wait for [the tracker step](TRACKER.md), which makes them once it has picked the repo.

Fill the review-and-land doc's PR, The important flag and Merge lines from what the repo shows: the allowed merge methods, the branch rules and required checks, the PR template, CODEOWNERS and recent merged PRs' titles. Draft the **Risk list** from the code: a `migrations/` folder, an auth, tenancy or payments module, a contract or schema package, the paths CODEOWNERS guards. It is a guess the dev corrects.

**Done when** every heading of the five shaped docs, except the tracker headings that the tracker step fills, has its value in your notes, each Open one with where you looked, and every own doc has its path.

### 3. Ask the three questions

Ask in one message, as the turn's last reply, then wait for the answers:

1. **The home.** The Local home, `~/.kstack/projects/<owner>/<repo>/`, kept on this machine and never committed, or the Shared home, `docs/agents/` or a folder the dev names, committed with the repo. The Local home is the default.
2. **The tracker** for the agent's tickets: this repo's GitHub Issues, or local files in the Local home. The default follows the home: local files for the Local home, GitHub Issues for the Shared home. Either works with either home. When the Local home already has a `tracker/` folder, name its open items here, each with its id and title, from `grep -r '^State: open' <Local home>/tracker/`: once the tickets go to GitHub Issues, no skill reads that folder.
3. **The team's own tracker.** "Does the team keep its work somewhere else, such as Jira or Linear?" The answer fills the tracker doc's Source item and Follow-ups headings.

Then run [The tracker step](TRACKER.md) for the answer.

**Done when** the dev has answered all three, and the tracker step has picked the repo and found Issues on, or the dev has picked local files.

### 4. Show one draft

Show everything you would write, in one message, as the turn's last reply:

- each of the five docs, with its path. Show every heading you filled, in full. Where a heading keeps the template's text word for word, name the heading in place of repeating its text.
- the index, with its path, and for the Shared home whether `CLAUDE.md` gets a section or is created;
- the labels you would create, and each role mapped to a label the repo already has (see [TRACKER.md](TRACKER.md));
- the Open headings, each with what it holds back: read `${CLAUDE_PLUGIN_ROOT}/references/skill-needs.md` for the skills that read it, such as "Verify skill is Open, so `verify` can't prove a ticket yet. Run `/kstack:create-verification-skill`.";
- what you would create outside the docs: the Local home folder, the `.scratch` link, and for local files the `tracker/` folder.

Ask for a yes, or for corrections. The dev can answer an Open heading now, or leave it.

**Done when** the dev has said yes to the draft, with their corrections in it. A correction you can't fit in gets a new draft.

### 5. Write

Write each file as the draft showed it, word for word with the dev's corrections in, and with the template's text under each heading the draft only named: the dev said yes to that text. Then run `sh "${CLAUDE_PLUGIN_ROOT}/scripts/index.sh"` from the repo root and read that its output names the Local home and links `.scratch`. Create the labels the draft listed. For local files, create the `tracker/` folder as [TRACKER.md](TRACKER.md) says.

**Done when** every file in the draft exists with its content, `.scratch` links to the Local home, and each label in the draft shows in `gh label list`, with `--repo` as [TRACKER.md](TRACKER.md) says.

### 6. Report

End with three parts, then the Not done list:

- **What it wrote**: each doc and the index, with its path.
- **What is still Open**: each Open heading, with what it holds back.
- **What it created outside the docs**: the labels, the Local home folder, the `.scratch` link and the `tracker/` folder, each that it made.
- **Not done**: each step you skipped or did differently, with why, or "none".

In the Shared home, add that the files are uncommitted, for the dev to land the way the project lands any change. On GitHub Issues, when `gh` resolves to another repo than the one the tickets go into, say so, as [TRACKER.md](TRACKER.md)'s step 6 says.

**Done when** the report, its Not done list included, is the turn's last reply.

## One doc

`kstack:setup <doc>` writes one shaped doc. The caller is a skill that found the doc in neither home, or the dev. One call writes one doc: step 4's script refuses a doc that this session has no unused `kstack:setup` call for.

1. **Find the doc.** Run `sh "${CLAUDE_PLUGIN_ROOT}/scripts/index.sh" --home`, and look for the doc in both homes: the Local home's file, and the path that the index in either home gives. When the Local home has the doc's file but no index line in either home names the doc, its line was lost, such as to a full setup or an older kstack writing `index.md` at the same moment: add the doc's line from `templates/index.md` to the Local home's `index.md`, with its `.scratch/` path, and run `sh "${CLAUDE_PLUGIN_ROOT}/scripts/index.sh"` from the repo root. Leave the doc's file as it is, and ask nothing. When the doc is there, say where, name any index line you put back, and return: the full form checks a written doc. **Done when** you know the doc is missing, or have returned with an index line that names it and, after a repair, `.scratch` linking to the Local home.
2. **For the tracker doc, ask the one tracker question**: this repo's GitHub Issues, or local files. Ask it unless the dev's own words in this conversation have already picked one, such as "local files" or "put it on GitHub Issues". A repo file that names a tracker, such as `CLAUDE.md`, is no pick, and neither is a yes to a message about something else that names one in passing. With no pick, name both, say that the Local home suggests local files, and wait for the dev's answer: never pick one by yourself. Then run [The tracker step](TRACKER.md). **Done when** the dev has picked a tracker, and the tracker step has picked the repo and found Issues on, and the dev has answered the labels to create, or the dev has picked local files.
3. **Read** only what that doc's template sends you to, as step 2 of the full form says, plus `CLAUDE.md`, `AGENTS.md`, `CONTRIBUTING.md` and the README. **On local files, a line that reads the tracker goes through the tracker doc:**
   - **Local files** is the tracker when the tracker doc, in either home, is titled `Tracker: local files`, or when this call picks local files. For a doc other than the tracker doc, it is local files too when no tracker doc exists yet.
   - **A line you would copy** from a repo doc that reads or searches tracker items, such as a `gh issue` command or "an issue whose body holds X", gets written out in the doc. The written line does the read as the tracker doc's Read says, and the search as its List and search says, never with a GitHub Issues command, such as `gh issue` or `gh search issues`.
   - **A line in a repo doc you link to** gets the same: write it out under the heading that links, beside the link, and say that it stands in for the linked doc's line.
   - **A line that can't be put that way** is Open, with what it needs.
   - **The tracker doc's own Source item** may name GitHub Issues, as the team's own tracker: leave it as it is.

   **Done when** each of its headings has its value, and on local files every line outside the tracker doc's Source item that reads or searches tracker items does it as the tracker doc's Read or List and search says, or is Open.
4. **Write** the doc's text to a draft file in a new `mktemp -d` folder. Then, from the repo root, run the script that owns the write:

   ```sh
   sh "${CLAUDE_PLUGIN_ROOT}/scripts/doc-local.sh" <doc> <draft file>
   ```

   It puts the doc and its index line in the Local home, links `.scratch` to it, and prints the doc's path and the index line. Where `.scratch` can't link there, it prints a note that says so: keep the note for step 5. When it refuses, do what its message says. For a tracker doc on local files, create the `tracker/` folder as [TRACKER.md](TRACKER.md) says. On GitHub Issues, create the labels the dev said yes to. **Done when** the script has printed the path and the index line, and each label the dev took shows in `gh label list`, with `--repo` as [TRACKER.md](TRACKER.md) says.
5. **Hand over what the final report needs.** The dev sees the doc in the report that ends the caller's run, or ends yours when the dev called you: text before a tool call can stay hidden from them. The report holds, for the doc:
   - its path and its index line;
   - its full text: every line of the doc's file, as written, also when the report gets long. A shortened doc, with a heading summed up or named in place of its text as the full form's draft may do, is not shown in full;
   - its Open headings, each with what it holds back, or "none";
   - what you created outside the doc, step 4's `.scratch` note, and that `gh` resolves to another repo when [TRACKER.md](TRACKER.md)'s step 6 says so;
   - the doc's Not done list: each step you skipped or did differently, with why, or "none".

   **When a skill called you**, return to it with every item but the full text, and go on with its next step. Its final report shows them all, with the text read from the doc's file, as `${CLAUDE_PLUGIN_ROOT}/references/project-docs.md` says. **When the dev called you**, your own final reply shows them all.

   **Done when** you have written out for the caller every item but the text, with "none" where there is none, or, when the dev called you, the turn's last reply holds every item.
