# The check

Read when `/kstack:setup` runs in a repo that is already set up. It takes the place of the full form's steps 3 to 5. Step 2's reading still runs, for what the repo shows today.

The check adds what is missing, shows what no longer matches, lists the Open headings again, and writes in the ones the dev answers. Every written answer stays as it is until the dev says yes to a change.

## 1. Read what is written

Read the index in each home: the Local home's `index.md`, and the `## kstack` section of `CLAUDE.md` or `AGENTS.md`. A doc in both homes is read from the Local home, which wins. Read each doc the index names. Then look in the Local home for each shaped doc's file, at the file name that [Where things go](SKILL.md#where-things-go) gives. A file there whose doc no index line in either home names is a written doc whose line was lost, such as to two one-doc setups writing `index.md` at the same moment: read it too. The home of the written docs is the home for anything you add, apart from a lost Local line, which step 2 sends to the Local home.

**Done when** you hold every index line and every written shaped doc, with its path, a Local-home file that no line names included.

## 2. Find what is missing

- **A doc**: a shaped doc that no index names and that has no file in the Local home, or whose file is gone. Fill it as the full form's step 2 says. A missing tracker doc needs the tracker question first, as the one-doc form asks it, and the full form's question 3, about the team's own tracker, in the same message.
- **A heading**: a heading in a template that the written doc lacks, such as one that a newer kstack added. Fill it the same way, and place it where the template puts it. A tracker doc that came from no template is the dev's own: it gets only the core-heading check in step 3.
- **The repo and its check**, in a tracker doc that came from the GitHub Issues template: its opening text names no `<owner>/<repo>`, or doesn't tell the agent to check the repo before the session's first write. Offer the template's text for what it lacks as an addition, with the repo filled in, as [TRACKER.md](TRACKER.md), What the dev's answers fill, says. When the doc names a repo, that is the repo. When it names none, pick it as TRACKER.md's step 1 says, and put any question that asks in the draft.
- **The comment script**, in a tracker doc that came from the local files template: its Comment heading names no `comment-local.sh`, as one an older kstack wrote doesn't, so sessions type the comment's number and time by hand. Offer the template's Comment text as an addition that takes the place of the heading's text.
- **An index line**: a Project doc with no line, such as an own doc the repo has gained, or a shaped doc that step 1 found in the Local home with no line. That line goes in the Local home's `index.md`, with its `.scratch/` path, in the template's order and with its "Read before" text word for word. Offer only the line: the doc is already written, so it gets steps 2 and 3 like any other written doc, and is never filled again.

**Done when** every template heading, every index line, a GitHub tracker doc's repo and its check, and a local tracker doc's comment script, are each either in place or on your list of additions.

## 3. Find what no longer matches

Check each written answer against the repo, by reading:

- **A command** a doc names: the script is still in `package.json` or the Makefile, and the file it runs still exists. A doc names `pnpm test` and the `test` script is gone: that no longer matches.
- **A path** a doc or the index names: the file or folder is still there. A doc the index names that was moved: that no longer matches. An own doc marked "(not written yet)" that now exists gets its mark dropped.
- **An index line's "Read before" text**: it matches `templates/index.md` word for word, since skills rely on it. A line that a newer kstack reworded no longer matches, and the template's text is the fix.
- **A fact**, such as the merge method or the default branch, against the read-only `gh` calls.
- **The tracker doc**: its eight core headings, as [TRACKER.md](TRACKER.md), The core headings, says. A tracker doc came from a template when its title is that template's title, `# Tracker: GitHub Issues` or `# Tracker: local files`. Its opening paragraph doesn't tell: setup fills in its path, and a newer kstack can reword it. Step 2 still reads that paragraph for the repo and its check. A refused doc stays as it is.
- **A GitHub tracker doc's own facts**: run [TRACKER.md](TRACKER.md)'s steps 3 and 4 and its Shareable link read, on the repo the doc names or the one step 2 picks, with the repo named as TRACKER.md's step 2 says. They give the Issues check, the labels the repo still lacks, and the visibility.

For each, write the proposed fix: the new line, with what you found that backs it. A stale command whose replacement the repo doesn't show becomes Open, with where you looked.

**Done when** each answer that names a command, a path or a fact, and each index line's "Read before" text, is either confirmed or on your list of fixes.

## 4. Show the draft

With nothing to add, nothing to fix, no refused tracker doc and no label to create, show no draft and go to step 6, which lists the Open headings. Otherwise show one message, as the turn's last reply:

- **The additions**: each doc, heading or index line, with its text. For the comment script, the Comment heading's text as it is now, then the template's Comment text in full, which takes its place.
- **The fixes**: each stale answer, what it says now, the fix and why.
- **A refused tracker doc**: each core heading it is refused for, as [TRACKER.md](TRACKER.md), The core headings, says: one it lacks, or one that says None. Add the template's text for it when there is one.
- **The Open headings**, every one, with what each holds back, as the full form's step 4 says.
- **The labels** a GitHub tracker still lacks.

Ask for a yes, which can take some items and leave others, or for corrections. The dev can also answer an Open heading now, or leave it.

**Done when** the dev has answered the latest draft, or you went to step 6 with nothing to show. A correction you can't fit in gets a new draft, shown the same way.

## 5. Write what the dev took

Write each addition and fix the dev said yes to, word for word as the draft showed it with the dev's corrections in, and each Open heading the dev answered, with that answer in place of the Open line. Create the labels they took, with `--repo` as [TRACKER.md](TRACKER.md) says. A tracker doc on local files that you add gets its `tracker/` folder, as [TRACKER.md](TRACKER.md) says. When an index line the dev took goes in the Local home and its `index.md` doesn't exist, start it as the one-doc form's step 4 does: the `## kstack` heading, the opening line from `templates/index.md`, and the lines you add. Leave every other line as it is. Then run kstack's `scripts/index.sh` from the repo root. The script is in the plugin folder two above the one that holds this file: `sh "<the folder above skills/>/scripts/index.sh"`, with the path written out, since Claude Code fills in the plugin's path only in a `SKILL.md`, never in a file read with a tool.

**Done when** each item the dev took and each answer the dev gave is in its file, and nothing else in the docs changed.

## 6. Report

The full form's report: what it wrote, what is still Open, and what it created outside the docs, then the Not done list. Add the fixes the dev turned down, as still stale, a lost index line the dev turned down, as still missing, and a tracker doc that is still refused, with each core heading it is refused for, as step 4 says. When step 4 came straight here, with no draft shown, the report also asks for an answer to any Open heading, which the dev can give or leave. Write an answer that comes back as step 5 says, then give the full form's report again, every part of it and the Not done list, with the answers you just wrote under what it wrote, and ask nothing more.

**Done when** the report, its Not done list included, is the turn's last reply, and the answers the dev gave to its ask are in their files and in one more report, the last reply of the turn the dev answered in.
