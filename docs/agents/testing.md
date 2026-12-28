# Testing

How a kstack change is checked before it merges. A skill's behaviour is proven by a test run, which the verify doc describes, not by a test here.

## Layers

- **Script tests**: a `*.test.sh` that runs with `sh` and prints `ok:` when it passes. Most sit beside the script they prove, build throwaway repos in a temp folder, and need `jq` and `git`. A new or changed script gets its script test in the same PR. Today there are seven:
  - `skills/effort/scripts/state.test.sh` proves `state.sh` on made-up tickets.
  - `skills/effort/scripts/state-local.test.sh` proves `state-local.sh`: an Effort on the local tracker, run through `state.sh`, reads as the same states as on GitHub Issues.
  - `scripts/index.test.sh` proves `scripts/index.sh` with `HOME` in the temp folder, so it never touches the real `~/.kstack/`.
  - `scripts/doc-local.test.sh` proves `scripts/doc-local.sh`, with `HOME` in the temp folder: a shaped doc is written only on an unused `kstack:setup` call for that doc in that session, each refusal writes nothing, two sessions at once keep both docs and both index lines, and the hook records a doc only for a call that names that one doc.
  - `scripts/comment-local.test.sh` proves `scripts/comment-local.sh`: a comment on a local tracker item gets the next number and the local time, writes nothing on a wrong call, and reads through `state-local.sh` at the time it shows.
  - `scripts/readme.test.sh` checks `README.md` against `skills/`: the skill tables under `## Skills` name exactly the folders that hold a `SKILL.md`. It sits beside no script, reads both in place, builds no temp repo, and needs no `jq`.
  - `skills/visuals/scripts/page.test.sh` proves `page.mjs`: a Markdown file in, a self-contained page out, with the pinned Mermaid bundle's sha256 checked. It builds no temp repo and needs only `node`.
- **The plugin manifest**: `claude plugin validate .` reads `.claude-plugin/` and every skill's frontmatter.

## Checks

The full check, run from the repo root before Review and again before push:

```sh
claude plugin validate . && git ls-files -z '*.test.sh' | xargs -0 -n 1 sh
```

- `claude plugin validate .` exits 0 on a warning, so read its output. It prints four warnings today, and each is expected:
  - no `version`, once for `marketplace.json` and once for `plugin.json`;
  - `CLAUDE.md at the plugin root is not loaded as project context`. That file is for sessions in this repo, not for the plugin;
  - `ICON_MISSING`, from the plugin directory checks.

  Any other warning, or an error, fails the check.
- The repo has no CI, so nothing runs this check for you.
- In a TDD loop on a script, run that script's test alone.

## Local stack

None: kstack has no app. No stack starts or stops, and a Wave takes no slot.
