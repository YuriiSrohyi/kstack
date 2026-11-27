# Testing

How a kstack change is checked before it merges. A skill's behaviour is proven by a test run, which the verify doc describes, not by a test here.

## Layers

- **Script tests**: a `<script>.test.sh` beside each script that has one, such as `skills/effort/scripts/state.test.sh`. Each runs with `sh`, builds a throwaway repo and made-up tickets in a temp folder, and prints `ok:` when it passes. They need `jq` and `git`. A new or changed script gets its script test in the same PR.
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
