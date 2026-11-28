# Testing

> **Template.** `kstack:setup` writes the project's testing doc from this file. Keep every heading, in this order. The project may add its own headings after them. Under each heading, replace the guide line, in italics, with one of four values:
>
> - **The answer**, written out.
> - **A link** to where the project already says it, such as "See `CONTRIBUTING.md`, Running tests."
> - **None** with a reason, only where the project's docs or the dev say it has none, citing them, such as "None: the README says this library has no app." What setup didn't find is Open, not None.
> - **Open** with where setup looked, when nobody has answered yet, such as "Open: looked in `package.json`, the Makefile and the CI workflows, found no test command."
>
> Drop this note from the written doc.

## Layers

_The test layers, the seam each layer tests at, what the project mocks, and where each layer's files sit. Look in the test folders, the test runner's config and `CONTRIBUTING.md`._

## Checks

_The full check that runs before a review and before a push, and the loop's commands that run one test file and one package's typecheck. Look in the `package.json` scripts or the Makefile, the CI workflows and the git hooks._

## Local stack

_How a worktree's stack starts, how it reports healthy, how it stops and when it is torn down, its ports and logs, and the parallel cap, as a `Parallel cap: <n>` line: how many stacks run on one machine at once. Look in the dev scripts, the compose files, `.env.example` and the README._
