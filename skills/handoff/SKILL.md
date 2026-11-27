---
name: handoff
description: "Compact this session into a handoff note for your next session, or for a colleague as a comment on the issue."
argument-hint: "[for <colleague>] [what the next session will do]"
disable-model-invocation: true
---

# Handoff

Compact this session into a **note** a fresh reader can pick the work up from. The reader is the dev's own next session, or a colleague. The note **points at artifacts** (issues, commits, the PR, comments, Evidence) by URL or path rather than copying them, and carries only what lives nowhere else: where the work stopped, the decisions and why, and what waits on the reader.

When the dev passed what the next session will do, shape the note around that.

1. **Pick the reader.** The reader is the dev's next session, unless the prompt names a colleague or "the other dev". For a colleague, read the issue tracker doc `CLAUDE.md` names, for how to read and comment on an issue; with none, ask the dev how this project does it. Then find the issue the work belongs to: the ticket being worked on, from the branch, the commits and this conversation, else the Effort issue. When you find none, ask the dev which issue.
   **Done when** the chat names the reader and where the note goes: `$TMPDIR`, or the issue number.
2. **Make the work reachable.** For a colleague only: a colleague can't read your working tree. Run `git status --short` and check for commits the remote lacks (`git log @{u}..`, or no upstream at all). If there is uncommitted work, offer the dev one `wip: <what was in progress>` commit, then a push of the branch. The offer lists each file the commit takes. Leave out any file that holds a secret, such as a `.env` or a credentials file, and list it under "Only on this machine". With only unpushed commits, offer the push. Wait for the answer. When the tree is broken, such as a failing test, the commit body says so in one line. Push without force.
   **Done when** the branch on the remote holds all the work, or "Only on this machine" lists what stays local.
3. **Gather the state.** Collect, from this conversation and the artifacts:
   - the goal, with the issue link, and the branch, worktree and PR;
   - what's done, each with the artifact that shows it;
   - what's in progress, where it stopped, and the next concrete action;
   - the decisions made and why, where no artifact records them;
   - every item waiting on the reader, with its link, what it changes for users, the evidence, the risk and your pick;
   - the command that resumes the work, such as `/kstack:implement #<n>`, and the skills the next session needs.

   Check the current state of each PR, CI run and issue rather than trusting what you remember. For a colleague, keep to artifacts they can open: a pushed commit, a PR or an issue comment, never a local path. List under "Only on this machine" every artifact the remote lacks, such as ignored files like Evidence, or a stash, with the one fact the reader needs from it. Mid-Checkpoint, name the commit the ticket's work starts after, so the reader reviews the whole ticket.
   **Done when** you re-read each PR, CI run and issue just now, each bullet is gathered or marked "unknown", the resume command is named, and every done item has an artifact or is marked "only in this note".
4. **Write the note** to the template below, in the glossary's terms, with prose by `kstack:technical-writing`. Each waiting item is decidable from the note alone. Then redact: replace every API key, token, password, connection string, `.env` value and piece of personal data with `[redacted]`.
   **Done when** each section the note keeps is filled or says "none", and a reread finds no secret.
5. **Deliver it.**
   - **Your next session**: write it to `${TMPDIR:-/tmp}/handoff-<issue number, or the branch with / as ->-<YYYYMMDD-HHMM>.md` (`%TEMP%` on Windows), outside the workspace.
   - **A colleague**: post it as a comment on the issue from step 1, as the tracker doc says.

   **Done when** the file exists, or the comment's URL is in hand.

## The note

```markdown
# Handoff: <the goal in one line>

**For**: <your next session, or the colleague>. **Work**: <issue link>, branch `<branch>`, PR <link or "none">. <Mid-Checkpoint only: this ticket's work starts after `<sha>`.>

## Pick it up

1. <For a colleague: assign the issue to yourself, and check out the branch.>
2. Resume with `<command>`.
3. Load <skill>, for <why>. <One line per skill.>

Build on what Done says. Don't redo it: this note and the artifacts it links are the record. Before you count a claim toward the goal, check it against the goal on the artifact itself, such as by running the test or opening the PR. A past "it passed" is not the proof.

## Done
- <what> (<artifact link>, or "only in this note")

## In progress
- <where it stopped>. Next: <the next concrete action>.

## Decisions
- <decision>: <why>.

## Waiting on you
- <the call>. Pick: <your pick>. <link>. For users: <what it changes>. Evidence: <what backs the pick>. Risk: <the risk>.

## Only on this machine
- <what stays local, and the fact the reader needs from it>. For a colleague, whenever something stays local; otherwise leave the section out.
```

**Reply:**

- where the note is: the file path, or the comment's URL;
- for your next session, the line to start it with: `Read <path> and pick up from it.`;
- the commits and pushes you made, and whether the tree is clean;
- **Not done**: every step you skipped or did differently, with why.
