# Dependencies

> **Template.** `kstack:setup` writes the project's dependencies doc from this file. Keep every heading, in this order. The project may add its own headings after them. Under each heading, replace the guide line, in italics, with one of four values:
>
> - **The answer**, written out.
> - **A link** to where the project already says it, such as "See `CONTRIBUTING.md`, Upgrading packages."
> - **None** with a reason, only where the project's docs or the dev say it has none, citing them, such as "None: the README says the project has no dependencies." What setup didn't find is Open, not None.
> - **Open** with where setup looked, when nobody has answered yet, such as "Open: looked in the package manager's config and the CI workflows, found no minimum release age."
>
> Drop this note from the written doc.

## Pins

_Every pin and the one place it lives: packages, the runtime, the package manager, CLIs and their images, CI actions and the build image. Look in the manifests and lockfiles, the runtime version files, such as `.nvmrc` or `.tool-versions`, the Dockerfiles and the CI workflows._

## Finding upgrades

_How to list what is outdated, and where security alerts come from, such as Dependabot alerts or an audit command. Look in the package manager's outdated and audit commands, the repo's security settings and `.github/dependabot.yml`._

## Reach

_Which dependencies are dev tooling and which are cross-cutting, reaching every app, so an upgrade's Verify line is sized by reach; every other dependency reaches only the code that imports it. Look in the manifests' dev and runtime sections and in the code that imports each package._

## Guard

_The minimum release age, the install-script allowlist, and each release-age override in place now. Look in the package manager's config files, such as `.npmrc` or `bunfig.toml`, and the manifests' override sections._

## Fix forward

_The dependencies whose upgrade can't be rolled back with a revert, such as one that migrates data or a queue, and so are fix-forward only. Look in the changelogs of the database, queue and ORM packages and in the project's past upgrade PRs._
