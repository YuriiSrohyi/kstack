# Running a project command

A **project command** is a command that a Project doc names for a step: the full check and the loop's commands under the testing doc's Checks, or the stack's start under its Local stack. Read this before a skill runs one, and follow it with the doc lookup in `project-docs.md`, beside this file.

## Where the command comes from

**The heading is the source.** Take the command from the heading the step names, such as Checks in the testing doc, and run it as written. Setup searched the repo once to fill the heading, so the skill takes the heading's word and searches nothing.

"None" under the heading skips the step, as `project-docs.md` says. Everything else that leaves the step without a command that runs goes through the fallback below.

## When the command is missing or no longer runs

- **Missing**: the heading is Open, or it names no command for this step.
- **No longer runs**: it fails before it checks anything. The shell can't find the command, the package or Makefile has no such script (`Missing script`, `No rule to make target`), or a file it calls is gone.

A command that runs and reports failures is a **red check**, not a stale one. Fix it as your skill says.

The fallback, in order:

1. **Look at the task runner.** Read the `package.json` scripts first, or the Makefile where the project uses one, and pick the script that does the step's job, such as `check` for the full check. Read the files only. A guessed script runs only after the dev's yes.
2. **Ask the dev**, as your skill asks the dev a question: in the session, or as a gate through the Runner under `kstack:effort`. Show what the doc says, why it doesn't run, the script you found with its definition, and the line you would write:

   ```
   The testing doc's Checks names `pnpm verify-all`, which no longer runs: `ERR_PNPM_NO_SCRIPT Missing script: verify-all`.
   package.json has `check`: `turbo run typecheck lint test`.
   Run `pnpm check` as the full check, and write it under Checks?
   ```

   When no script fits, say so, and ask for the command.
3. **On a yes, run it, and write the line into the doc**, under the same heading, in place of the old one, so the next run asks nothing. A doc in the Local home, under `.scratch/`, is written in place. A doc in the repo goes in a commit of its own, with only that file staged: `Name <the command> under <heading> in the <doc>`. Then carry on with the step. A different command from the dev is run and written the same way.
4. **Unattended**, under `kstack:effort --unattended`, nobody answers. The doc stays as it is and the script stays unrun. The question becomes a park, as `kstack:implement`'s Parking says, with "Run `<script>` and write it under <heading>" as the option the run would take. A skill that `kstack:implement` called hands the question back, and `implement` parks.

Name the fallback in the report: the heading, what was wrong with it, and what the dev answered or the park.

## Hooks and settings

- **Every commit and every push goes through the project's hooks**, git hooks and Claude Code hooks alike, as the project set them. Commit and push with the hooks on, with no flag or variable that skips one.
- **A hook that blocks a step is a failed check.** A pre-commit hook that fails made no commit. Read its output, fix the cause, and make the commit again, within your skill's fix rounds. When the cause is outside the ticket, or the rounds run out, stop for the dev with the hook's output: a gate, or a park when unattended.
- **The project's settings stay as they are.** kstack never edits a project's `.claude/settings.json`. A tool call that the settings deny is a gate, or a park when unattended.
