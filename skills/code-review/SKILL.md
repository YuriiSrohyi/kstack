---
name: code-review
description: "Review the changes since a fixed point (commit, branch, tag, or merge-base), then fix what the review found. Three axes, each in a fresh subagent: Standards (the repo's documented coding standards), Spec (the originating issue/spec) and Risk (when the diff touches the project's risk list). Use when the user wants to review a branch, a PR, work-in-progress changes, or asks to \"review since X\"."
argument-hint: "<fixed point> [ticket]"
---

The Review Stage: review the commits since a fixed point, then fix what the review found. Three axes, each a **leaf reviewer** in its own fresh subagent so they don't pollute each other's context:

- **Standards**: does the code follow the repo's documented standards, and does it hold the bar?
- **Spec**: does the code faithfully implement the ticket and its spec?
- **Risk**: what could it break at a trust boundary or for deployed code? Runs only when the diff touches the project's risk list.

You are the **lead**: the axes report, you sort every finding, and you make the fix commits. Review doesn't stop for the dev, except at the Risk cycle bound in step 6.

The axis briefs are in [AXES.md](AXES.md). Read it now; you paste from it in step 4.

## 1. Pin the fixed point

The fixed point is what the caller gave: a SHA, a branch, a tag, `main`, `HEAD~5`. `kstack:implement` passes the last Checkpoint. "Since the branch point" means `git merge-base <base> HEAD`. Unless one is named, the base is `origin/<base branch>`: the review-and-land doc's Merge line "Base branch", by default the repo's default branch. Run by hand with none given, ask.

Capture the diff command once: `git diff <fixed-point>...HEAD` (three-dot, so it compares against the merge-base), and the commit list: `git log <fixed-point>..HEAD --oneline`. Check that the fixed point resolves (`git rev-parse <fixed-point>`) and the diff is non-empty, so a bad ref fails here, not inside three subagents.

**Done when** the chat holds the resolved SHA, the diff command, the commit list and `git diff --stat`.

## 2. Find the contract

The **contract** is the ticket and its spec. Look in this order:

1. A ticket the caller passed.
2. Ticket or Effort ids in the commit messages, such as `#123`, `Closes #45` or `k12`, read as the tracker doc's Read says.
3. A spec file under `docs/`, `specs/` or `.scratch/` matching the branch or feature.

Then read the ticket's parent, when it has one: that's its spec. With no contract found, the Spec axis skips and the report says "no spec available".

**Done when** the chat names the ticket and its spec by number or path, or says none was found.

## 3. Read the project

Find each Project doc by its name, as `${CLAUDE_PLUGIN_ROOT}/references/project-docs.md` says.

1. **Standards sources**: every file in the repo that documents how code is written. The code rules, `CONTRIBUTING.md`, and any other doc in the repo about how code is written are on the list whenever they exist.
2. **The review-and-land doc**: its risk list. Match the diff's files against it. A match runs the Risk axis. A migration or a **contract change**, which adds, renames, removes or retypes a procedure, an input field or an output field, additive ones included, loads `kstack:deprecation-and-migration`: on the Risk axis when it runs, otherwise on the Standards axis. When the doc is "not used" or its Risk list says "None", Risk doesn't run, and the report says why.
3. **Dependencies**: when the diff changes the lockfile or a pin, the Standards axis takes its dependency branch. Its references are `${CLAUDE_PLUGIN_ROOT}/references/dependency-upgrades.md` and the project's dependencies doc. Note the paths for the brief. When the dependencies doc is "not used", the branch doesn't run, and the report says why.
4. **The full check**: the command under the testing doc's Checks. Run it as `${CLAUDE_PLUGIN_ROOT}/references/project-commands.md` says: when Checks names none, or its command no longer runs, that reference's fallback asks the dev, and every fix commit goes through the project's hooks.

**Done when** the chat lists the standards sources, each risk-list item the diff touches with the file that touches it (or why Risk doesn't run), whether the dependency branch applies, and the full check's command.

## 4. Run the axes

Spawn every axis that runs in one message, in the foreground, as general-purpose subagents. Build each prompt from its brief in [AXES.md](AXES.md), filled in as it says. Each brief opens with the leaf line, so a subagent does its review itself instead of rediscovering this skill and fanning out.

The Risk reviewer works from the diff and the contract, never the author's account of what the change does. An account hands it your conclusion, and it comes back validated.

**Done when** each axis that runs has returned its report.

## 5. Sort

Put every finding in one bucket, with its axis and a one-line rationale:

- **Act on**: a real issue in correctness, security or maintainability given the contract. It would block a real PR.
- **Consider**: legitimate, but not clearly worth fixing now. Worth the dev's attention.
- **Noted**: valid but not actionable here: low impact, premature, or context-dependent.
- **Dismissed**: wrong, a nit, or missing context. Give the reason.

Filters, before a finding lands in Act on:

- **Trace the call site.** "What if this is null?" is a finding only when a caller can pass null. Reviewers work from a diff; you can follow the chain.
- **"I'd have done it differently" isn't a finding** unless it shows a concrete problem with the current code.
- **Missing context**: a finding on code the diff didn't touch, on a pattern the rest of the codebase uses, or recommending an approach that conflicts with a constraint you know about, is usually the reviewer not knowing.
- **Premature abstraction**: an extraction is worth it only when the code needs to change in a second way.
- **Nitpick gravity**: a report of only nits means the code is probably fine. Say so.
- **The bar**: a bar-guard finding is Act on unless the contract asks for the lower bar.

Be slowest to dismiss security and correctness findings, and findings two axes raised independently.

A finding about code outside the ticket's scope, such as a bug the diff didn't introduce, becomes a follow-up marked `needs-triage`, filed as the tracker doc's Follow-ups says and named in the report, instead of a bucket entry.

**Done when** the chat, before any fix, lists the four buckets under their names (Act on, Consider, Noted, Dismissed), with every finding from every report in one of them or in a filed issue.

## 6. Act

Make one fix commit per Act on finding, simplifications included, through the project's hooks. A hook that blocks a fix commit is a failed check: fix its cause, within 2 rounds. Still blocked after them, or blocked for a cause outside the diff, discard the uncommitted fix: `git restore --staged --worktree -- <paths>`, with the paths from `git diff --cached --name-only --no-renames`, so each one exists and the fix's new files go too. Then move the finding to Consider with the hook's output. Every fix is **one change, then the tests** for the code it touched; on red, revert it and move the finding to Consider with why.

- **A simplification**, a structural fix included, keeps behaviour exactly, touches only what the diff touched, and leaves the tests as they are. One that needs a test changed moves to Consider: it changes behaviour.
- **A structural finding** gets the structural fix the finding names.
- **A fix that adds behaviour**, such as a requirement Spec found missing, goes test first with `kstack:tdd`.
- **A bar fix** restores the bar: the test runs again, the checker speaks again, the stale doc tells the truth.

Then run the project's full check, the one its testing doc names. A red check is fixed or its cause reverted before you go on.

**Risk cycle**: when Act on held Risk findings, run the Risk axis again in a fresh subagent on the new diff, then sort and act on what it returns. Three cycles is the bound. After the third with Risk findings still in Act on, stop and escalate to the dev with them; under `kstack:effort` that stop is a Runner gate.

**Done when** `git log` shows one fix commit per Act on finding, the full check's last run, after the last commit, is green, and the last Risk run returned no Act on finding or the dev has the escalation.

## 7. Report

Load `kstack:technical-writing` for the prose. The bucket names are the report's headings, word for word: `kstack:implement` and `pr` find Consider and Noted by them. Report:

- the fixed point and the contract;
- the axes that ran, and why Risk did or didn't;
- **Act on**: each finding with its fix commit's SHA;
- **Consider** and **Noted**, each finding with its location and rationale;
- **Dismissed**, each with its reason, in the chat only;
- the follow-ups filed, by their reference;
- the full check's result;
- **Not done**: every step you skipped or did differently, with why.

Consider and Noted belong to the ticket. Called from `kstack:implement`, hand the report back: it puts them in the ticket's closing comment, and `pr` gathers them into Noted in review. Run by hand, post the report, Dismissed left out, as one comment on the ticket step 2 found, as the tracker doc's Comment says.

**Done when** the report is in the chat with every item, its Not done list included; run by hand with a ticket, it's also a comment on that ticket.
