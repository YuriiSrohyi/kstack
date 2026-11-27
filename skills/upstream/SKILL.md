---
name: upstream
description: Review what changed in our Upstream skill repos since the Skill Ledger's pins, agree a Take per change, and open the PR that moves the pins.
argument-hint: "[upstream]"
disable-model-invocation: true
---

Bring our skills up to date with the Upstreams, one change at a time, with the dev deciding every Take. The **Skill Ledger** at `docs/agents/skills.md` is the source of truth: read it in full first, since its vocabulary (Upstream, Verdict, Take, Not taken) is the language of this run.

Scope is the Upstream named in the argument, or every row in the ledger's Upstreams table when there's none.

## 1. Take the lock

One run at a time across the team: an open PR from an `upstream/` branch is the lock.

```bash
gh pr list --state open --json number,headRefName,url --jq '.[] | select(.headRefName | startswith("upstream/"))'
```

If it lists a PR, stop and point the dev at it. Otherwise branch from fresh `main` as `upstream/<YYYY-MM-DD>`.

**Done when** no `upstream/` PR is open and you're on the new branch.

## 2. Fetch

For each Upstream in scope, clone it into a fresh temp directory outside the repo. Use a blobless clone, which carries the history back to the pin:

```bash
dir=$(mktemp -d) && git clone --filter=blob:none https://github.com/<repo>.git "$dir"
```

Record its HEAD sha. An Upstream whose HEAD equals its pin has nothing to review; it still gets a line in the PR saying so.

**Done when** every Upstream in scope has a clone and a recorded HEAD.

## 3. Sort

For each Upstream, read `git log --oneline <pin>..HEAD` for intent and `git diff --stat <pin>..HEAD` for the paths. Put every changed path in exactly one group:

- **Ours**: under some entry's Sources. A rename or move of a source path belongs here too; its Take updates Sources.
- **Not used**: a skill with a row in the ledger's Not used table.
- **New**: a skill directory, playbook or reference file that didn't exist at the pin. We keep a playbook as a skill or as a reference inside one.
- **Other**: everything else: skills we never listed, docs, tooling, repo files.

Flag any New skill whose name matches a bq skill it isn't the source of: a clash for bare-name calls.

**Done when** every changed path sits in exactly one group.

## 4. Decide

Work one Upstream at a time, in rounds, groups in the order Ours, New, Not used, Other. Each round lists its items numbered, each with what changed, your proposed call and why, worded so "yes" accepts it. Then wait for the dev's answers.

- **Ours**: a Take per change: `take`, `adapt`, `skip` or `re-verdict`. For every `skip`, also propose standing or one-off. A change that matches a line in the entry's Not taken is skipped citing that line; list it, but don't ask.
- **New**: one of `adopt`, `fork`, `reject` or `ignore`, with a one-line summary of what it does. A new playbook or reference can also go `into bq:<name>`, as a Source of an existing skill.
- **Not used**: surface a change only when it touches the reason the skill was rejected, as a proposed new Verdict. The rest go into Other.
- **Other**: one line per Upstream summarising them, skipped unless the dev pulls one out.

**Done when** every item in Ours, New and the surfaced Not used has a call the dev confirmed.

## 5. Apply

Make every confirmed call real on the branch:

- **take**: bring the change into our copy. For an adopted skill, the copy is the Upstream folder at HEAD, verbatim, plus any shared reference its Sources list, copied to `.claude/skills/bq/references/`. Links to those references keep the `${CLAUDE_PLUGIN_ROOT}/references/` form.
- **adapt**: bring it in with our changes, and update the entry's Lean. An adopted entry becomes `fork`.
- **skip**: a standing skip adds a line to the entry's Not taken, with why.
- **re-verdict**: our copy stays as it is. Open an issue `Re-verdict bq:<name>: <change>` labelled `needs-triage`, and link it from the PR table.
- **New, adopt**: copy the Upstream folder to `.claude/skills/bq/skills/<name>/` and add an entry: Status `live`, Decided in this PR.
- **New, fork**: add an entry with Status `planned` and open a build issue labelled `needs-triage` for the rework. The PR stays small.
- **New, reject**: add a Not used row.
- **New, into bq:<name>**: add the path to that entry's Sources. If the skill is `live`, open a build issue labelled `needs-triage` for the change.

Then, for each Upstream in scope, move its Reviewed-through to the HEAD you fetched and its date to today. Refresh `.claude/skills/bq/LICENSES/<upstream>.txt` if its license changed.

**Done when** every confirmed call is in the diff and every pin in scope points at its fetched HEAD.

## 6. Open the PR

Every run opens a PR, even one that skips everything, because the pins move. The body has one section per Upstream:

- the old pin → new pin, with a compare link: `https://github.com/<repo>/compare/<old>...<new>`
- a table of upstream change → Take → why, covering every item from step 4, plus the Other line

Push the branch and open the PR. Tell the dev that SKILL.md changes reach a session only after `/reload-plugins` or a new session.

**Done when** the PR is open and its table accounts for every change from step 3.
