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

None, except Land's record: the build runs on a frozen copy. Every session in this repo loads the installed copy, which doesn't update until [Catch-up with bq](https://github.com/YuriiSrohyi/kstack/issues/34), so a merge deploys nothing and changes no running session. That issue writes the two After merge steps in, and Land's record stays.

### Healthy

None: see After merge.

### Production smoke

None: see After merge.

### Watch

None: see After merge.

### Rollback

None: see After merge.

### Land's record

One comment on the merged PR: the squash SHA, and that no running session loads it until [Catch-up with bq](https://github.com/YuriiSrohyi/kstack/issues/34).
