# Review and land

How a kstack change is reviewed, described and merged. `kstack:code-review`, `kstack:pr` and `kstack:ship` read this file.

## Risk list

A diff that does any of these runs Review's Risk axis and makes the PR important:

- **Renames or removes a name.** After v1, names are only added: the ten Project doc names and the fixed headings ([Project docs](https://github.com/YuriiSrohyi/kstack/issues/5#issuecomment-7195242221)), the 19 tracker operations ([Tracker contract](https://github.com/YuriiSrohyi/kstack/issues/6#issuecomment-7204832750)), the `## kstack` section and the Local home's layout. A project's docs and a colleague's older copy still use the old name.
- **Changes one of the eight fixed rules**, listed in [Flows: fixed rules and project settings](https://github.com/YuriiSrohyi/kstack/issues/7#issuecomment-7205759953). The PR's title then starts with "Fixed rule:".
- **Assumes that every dev has the previous version.** Nobody is forced to update, so a colleague can jump over several merges at once.

## The important flag

An important PR gets the `important` label and a first line in its body: **Important:** <why>.

- **Who is asked to look**: nobody. kstack has one maintainer, who reads every PR at the merge.

## PR

- **Branch name**: `<id>-<short-name>`.
- **Title**: a plain sentence. It becomes the squash commit's title on `main`.
- **Body**: kstack's body, from `kstack:pr`. It says what was not run, so the maintainer can decide whether the proof is enough.

## Merge

- **Base branch**: `main`.
- **Method**: squash. The repo also allows a merge commit and a rebase; use squash.
- **Before a merge**: the testing doc's full check passes on the head commit, and each Test run case has a `PASS` Result comment on the build issue. The repo has no CI.
- **Who merges**: the agent, on the dev's yes.

## After merge

Two steps, decided in [Maintaining kstack](https://github.com/YuriiSrohyi/kstack/issues/11#issuecomment-7219491677). A merge changes no colleague's machine: each dev's copy updates when they run step 1 themselves.

1. Run `claude plugin update kstack@kstack`, so that the next build session uses what was merged. A session that is already open keeps the copy it loaded.
2. When the merge touched how the plugin loads (`.claude-plugin/plugin.json`, `.claude-plugin/marketplace.json`, `hooks/hooks.json` or `scripts/index.sh`), start one fresh session in a project that is set up, and check that the index prints. The proof ran with `--plugin-dir`, and the installed copy can behave differently only in how it loads.

### Healthy

Step 1 has run, and `claude plugin list` shows `kstack@kstack` with a Version that is the first 12 characters of the merge SHA, or of a later commit on `main`.

### Production smoke

Step 2, when the merge touched how the plugin loads. Run it directly, not through `kstack:verify smoke`: the verify doc's Verify skill is None, so that would return `BLOCKED`. In a fresh worktree of this repo, with no `--plugin-dir`, run `d="$(sh scripts/index.sh --home)/verify/<effort>/production"; mkdir -p "$d"; claude -p --output-format stream-json --verbose "Say ok." < /dev/null > "$d/smoke.jsonl"`. The Local home is where `.scratch` points, so the file lands in `.scratch/verify/<effort>/production/`. Its one smoke line is `PASS` when a SessionStart `hook_response` event's output holds the `## kstack skills` lines and this repo's index, such as its Tracker doc line. For any other merge, None: the proof ran before the merge.

### Watch

None: kstack has no running service, logs or metrics. A fault shows up in the next session that uses the changed skill.

### Rollback

Restoring the previous deployment: none. `claude plugin update` only moves to the head of `main`, so the installed copy can't go back until a revert merges. The revert PR is the rollback: merge it as Merge says, then run step 1 again.

### Land's record

One comment on the merged PR: the squash SHA, the Version that step 1 installed, and step 2's result, or that the merge didn't touch how the plugin loads.
