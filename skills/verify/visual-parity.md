# Visual parity

For a line that says the UI must look exactly as it did: a styling-only refactor, a component swap, "no visual change". Parity is proven by image diff, never by eye.

**The baseline is the spec.** It's the app's screenshots from before the change. Keep it exactly as taken: its files, its states, and the harness that took them (viewports, data, the steps and waits before each shot). If the baseline itself looks wrong, the line is `BLOCKED`: report it and leave it for the dev.

The diff script is the one `SKILL.md` names: `node <script> <baseline.png> <after.png> <diff.png>`. It prints the count of differing pixels and their bounding box. It exits 0 when the images are identical, 1 when any pixel differs or the sizes differ, and 2 when it can't read a file. A size mismatch writes no diff image.

The shots go into four folders inside the Evidence folder: `baseline/`, `baseline-check/`, `after/` and `diff/`. Make them first with `mkdir -p`, because the verify skill's screenshot command may not create a folder.

## 1. Baseline first

The **states** are every screen the line names, plus each state its feature file's journey reaches on those screens. Each state is shot on every viewport the verify doc names, through the verify skill's screenshot command, into `<evidence>/baseline/<viewport>-<state>.png`.

- A `baseline/` that a session took before its first edit is the baseline. Use it as it is.
- With none, take it from the base commit, as `SKILL.md`'s Pick the run defines it, in this worktree:
  1. Check that the diff has no migration and no seed change (`git diff --name-only <base>...HEAD`), and that `git status --porcelain` is empty. Otherwise the line is `BLOCKED`: the base can't run on this slot's database.
  2. Note the branch: `git branch --show-current`. Run `git switch --detach <base>`. Run Doctor until its build line shows that commit, since the apps reload on file changes.
  3. Shoot every state into `baseline/`. Then shoot them all again into `baseline-check/`.
  4. Run `git switch <branch>`, by the name you noted. Run Doctor until its build line shows the branch's HEAD again. A run that stops anywhere after step 2 does this first, so no commit lands on a detached HEAD.
  5. Diff each `baseline/` and `baseline-check/` pair, now that the base commit's checkout, which may lack this skill's script, is gone. A nonzero diff here means the harness is unstable, not the app: an animation, a caret, a clock on the page. The line is `BLOCKED`, with those diffs.

**Done when** `baseline/` holds every state on every viewport, or the line is `BLOCKED` with why. A baseline taken from the base commit also has a `baseline-check/` that diffs to zero against it.

## 2. After

On HEAD, shoot the same states, on the same viewports, with the same steps, into `after/<viewport>-<state>.png`.

**Done when** every file in `baseline/` has a file of the same name in `after/`.

## 3. Diff

Run the script on each pair, writing `diff/<viewport>-<state>.png`. Save its output into the proof note.

- Every pair at zero: `PASS`.
- Any pair the script can't read (exit 2): `BLOCKED`, with its output.
- Any pair above zero, or of a different size: `ISSUES`. List each such state with its count, its box and its diff image, or with both sizes. Find what moved inside each box: compare the two screenshots there, and name the element and the property, such as a heading 2 px lower or a lighter border. The caller fixes the code, never the baseline or the harness, and then Verify runs again.

**Done when** the proof note lists every pair with its count, and the Result follows from the counts alone.
