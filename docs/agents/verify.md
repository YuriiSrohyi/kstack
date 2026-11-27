# Verify

How a kstack change is proven to work. Proof is a test run on the fixture project, `YuriiSrohyi/kstack-fixture`, as the Skill Ledger's Building a skill section says (`docs/skills.md`). The ledger's rules win where this file and the ledger differ.

## Verify skill

None: kstack has no app, so there is no `verify-kstack`. A build issue's Test run section lists the cases, each with its prompt, who drives it, and its checks.

## Driving the app

- **Which copy a case loads**: the working copy, the branch's own folder, through `--plugin-dir`. The session that builds the change runs on the installed copy, and a scenario run loads the installed copy too.
- **Driven by: worker**: a `claude -p` child that the fixture's `scripts/drive.sh` starts in a fresh worktree: `scripts/drive.sh start --plugin-dir <this branch's folder> <stage> <prompt-file>`. Its header and `cases/README.md` in the fixture project have the rest. An Orca worker can't take `--plugin-dir`, so it never drives a case.
- **Driven by: dev**: the dev runs it. Ask before you start one.
- **Judging**: write the checks before the run. A fresh subagent that didn't drive the run judges each check `PASS`, `FAIL` or `NOT PROVEN`. One passing run passes a case.

## Viewports

None: kstack has no UI.

## Evidence

- **Raw files**: `scripts/drive.sh` keeps each stage's transcript in `fixture-drive/<worktree>/<stage>/` under the fixture clone's shared `.git` folder, the main checkout's, so it outlives the worktree. `scripts/drive.sh log` gives each stage's session id.
- **The Result**: one comment per case on the build issue, with the case, the checks, each check's verdict, and the lines of Evidence the judge relied on.
- Capture only the fixture's test data, never a secret.

## Keeping it current

A change to how kstack is proven updates the ledger's Building a skill section, and this file only where it says something the ledger doesn't. A fixture case that no longer fits its skill is fixed in the fixture project, as its `cases/README.md` says.
