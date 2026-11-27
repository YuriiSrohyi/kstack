# Testing

How a kstack change is checked before it merges. A skill's behaviour is proven by a test run, which the verify doc describes, not by a test here.

## Layers

- **Script tests**: a `<script>.test.sh` beside each script that has one, such as `skills/effort/scripts/state.test.sh`. Each runs with `sh`, builds a throwaway repo and made-up tickets in a temp folder, and prints `ok:` when it passes. They need `jq` and `git`. A new or changed script gets its script test in the same PR.
- **The plugin manifest**: `claude plugin validate .` reads `.claude-plugin/` and every skill's frontmatter.

## Checks

The full check, run from the repo root before Review and again before push:

```sh
claude plugin validate . && for t in $(git ls-files '*.test.sh'); do sh "$t" || exit 1; done
```

- `claude plugin validate .` passes with one warning today: no `version` in `plugin.json`. A new warning or an error fails the check.
- The repo has no CI, so nothing runs this check for you.
- In a TDD loop on a script, run that script's test alone.

## Local stack

None: kstack has no app. No stack starts or stops, and a Wave takes no slot.
