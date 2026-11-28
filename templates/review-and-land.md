# Review and land

> **Template.** `kstack:setup` writes the project's review-and-land doc from this file. Keep every heading, in this order. The project may add its own headings after them. Under each heading, replace the guide line, in italics, with one of four values:
>
> - **The answer**, written out.
> - **A link** to where the project already says it, such as "See `CONTRIBUTING.md`, Releasing."
> - **None** with a reason, only where the project's docs or the dev say it has none, citing them, such as "None: `CONTRIBUTING.md` says a merge deploys nothing." What setup didn't find is Open, not None.
> - **Open** with where setup looked, when nobody has answered yet, such as "Open: looked in the CI workflows and the README, found no rollback steps."
>
> A line written below with a value, such as "**Method**: squash.", is a **default**: the rule a skill follows until the project says otherwise. Under a heading with such lines, drop the guide line and keep each line: change its value where the repo shows another rule, and keep the default where it shows none. A line that has a default is never Open.
>
> Drop this note from the written doc.

## Risk list

_The kinds of change that run Review's Risk axis and make a PR important, such as a migration, a change to auth, tenancy or payments, a public API or contract change, or a release-age override. Look in the migrations folder, the auth and payment modules, the contract or schema files, and the paths CODEOWNERS guards._

## The important flag

_Who is asked to look at an important PR. Look in CODEOWNERS and the repo's branch rules._

- **Who is asked to look**: nobody.

## PR

_How a branch is named and how a PR's title and body are written. Look in the repo's branch rules, `CONTRIBUTING.md`, the PR template and the titles of recent merged PRs._

- **Branch name**: `<id>-<short-name>`. The Effort's id stays in it, because skills find the branch by the id.
- **Title**: a plain sentence.
- **Body**: kstack's body, from `kstack:pr`.

## Merge

_Which branch a PR merges into, how it merges, what must hold first, and who clicks merge. Look in the repo's default branch, its allowed merge methods, its branch rules and required checks, and `CONTRIBUTING.md`._

- **Base branch**: the repo's default branch.
- **Method**: squash.
- **Before a merge**: every check green on the head commit.
- **Who merges**: the agent, on the dev's yes.

## After merge

_What happens from the merge to a healthy release, in the project's own steps. A heading below has no default: it holds the project's steps, None with the reason the project's docs or the dev give, such as "None: `CONTRIBUTING.md` says a merge deploys nothing.", or Open. Look in the deploy workflows, the hosting config, the release scripts and the README._

### Healthy

_Which deployments the merge triggers, how to deploy or wait for them, and the success state of each. Look in the deploy workflows and the hosting config._

### Production smoke

_What is proven on production after the deploy, and which target of the verify skill drives it. Look in the verify skill and any smoke test the deploy workflow runs._

### Watch

_The signals to read after the deploy, the command that reads each, and the check times. Look in the monitoring and log tooling the README or the runbooks name._

### Rollback

_How to restore the previous deployment, and the project's own rules for a rollback, such as "fix forward only" for a migration. Look in the hosting tooling, the runbooks and the README._

### Land's record

_What the record of a landed PR holds and where it goes, such as one comment on the merged PR. Look in `CONTRIBUTING.md` and the release notes or changelog the project keeps._
