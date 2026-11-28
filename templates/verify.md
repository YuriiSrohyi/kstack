# Verify

> **Template.** `kstack:setup` writes the project's verify doc from this file. Keep every heading, in this order. The project may add its own headings after them. Under each heading, replace the guide line, in italics, with one of four values:
>
> - **The answer**, written out.
> - **A link** to where the project already says it, such as "See `e2e/README.md`, Signing in."
> - **None** with a reason, only where the project's docs or the dev say it has none, citing them, such as "None: the README says the app is a CLI with no screens." What setup didn't find is Open, not None.
> - **Open** with where setup looked, when nobody has answered yet, such as "Open: looked in `.claude/skills/` and the Local home's `tooling/`, found no verify skill."
>
> Drop this note from the written doc.

## Verify skill

_The path of the project's verify skill, `verify-<app>`, which `kstack:verify` reads by path: in the repo, such as `.claude/skills/verify-<app>/`, or in the Local home at `tooling/verify-<app>/`. Look in `.claude/skills/` and the Local home's `tooling/`; while there is none, this heading is Open until `kstack:create-verification-skill` writes one._

## Driving the app

_How an agent drives the running app the way a user does: the driver for each surface, such as a browser driver, a CLI or an HTTP client, the seeded accounts and how to sign in as each, where the seed lives, and the first journeys to prove. Look in the end-to-end tooling, such as a Playwright config, the seed scripts, the login helpers and the README._

## Viewports

_The viewports a UI line is proven on, and which one is a journey's primary viewport. Look in the CSS breakpoints, the end-to-end config's devices and the product doc's screens._

## Evidence

_What a Verify run captures beside kstack's own Evidence folder, `.scratch/verify/<ticket>/`, such as recordings, sent email or database rows, and how to read each side effect. Look in the end-to-end tooling's output folders and the mail and log tooling of the local stack._

## Keeping it current

_When the verify skill and its feature map are updated, and by whom, such as "a PR that changes a journey updates its feature file". Look in `CONTRIBUTING.md`, the PR template and the verify skill's own README._
