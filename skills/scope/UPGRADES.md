# Upgrades

The Upgrades branch of [`scope`](SKILL.md). It has two triggers:

- **Routine**: a dev asks to upgrade dependencies. The run covers every pin.
- **Alert**: a security alert arrives. The run covers only the alerted dependency and the chain that brings it in.

The request or the alert is the go-ahead, so the branch goes straight from reading to filed issues, and asks the dev only a call no evidence settles. The shared reference, read with `SKILL.md`, holds the rules; the steps below say how this branch applies them. In Effort mode, report the filed issues back to `kstack:effort`: each is an Effort of its own.

## 1. Read

Read the project's dependencies doc. Find each Project doc by its name, as `references/project-docs.md` at the plugin's root (`../../references/project-docs.md` from this file) says.

**Done when** the chat lists, from the project doc: every pin and where it lives, where alerts come from, the reach classes, the minimum release age, the install-script allowlist, the fix-forward-only list, and every release-age override in place now.

## 2. List

Walk the pins in scope: packages through the package manager's outdated command; the runtime, package manager, CLIs and their images, CI actions and the build image by their own latest releases. For each outdated one, record:

- current and latest version, and the jump: patch, minor or major. A runtime or package-manager major counts as a major;
- the latest version's release date from the registry. A latest younger than the minimum release age is **refused**: take the newest version old enough, or leave it for a later run, and note the date it comes of age;
- a **tie**: a version held to match another pin (type definitions to the runtime, a plugin to its host) moves with that pin, never alone;
- a new install script: an upgrade that brings a package with one needs an allowlist entry, which its issue names;
- its reach class.

Then read the open alerts from the source the project doc names: every one in a routine run, the one in an alert run. For each, find which dependency brings the vulnerable version in and whether the project can reach the vulnerable code. Pick its fix from the reference's Security list. A fix that waits on a too-young release is the one case for the release-age override.

A version written in a second place is a finding: list it.

**Done when** the list has a row for every pin in scope (current ones marked current), every alert has a fix, and every refusal has its date.

## 3. Shape

Shape the issues by the reference's Effort shape, with these placements:

- an alert's fix by upgrade joins the issue that upgrade belongs to, in a routine run;
- an alert's fix that needs the release-age override, a transitive pin or a dismissal is its own issue. An override's issue says the PR uses it and is important, as the project doc's risk list says;
- removing each release-age override in place goes into the batched issue;
- a major whose migration guide leaves a real design choice is scoped with the main steps in [`SKILL.md`](SKILL.md), after the rest is filed.

**Done when** every outdated row and every alert sits in exactly one issue, or is refused, or is left for scoping.

## 4. File

Write each issue to `agent-ready`'s template: its brief names the versions, the changelogs to read, any allowlist entry and, for the batch, the commit list. Give it `Seams: none: <why>` and its `Verify:` line by reach, as the reference says; a dev-tooling `Verify:` line also says the full check is its only proof. File it with `ready-for-agent`, unassigned, then run `kstack:agent-ready`'s check on the filed issue and edit it until every gap is closed.

**Done when** every issue is filed and its check reports agent-ready.

## 5. Report

End with the list from step 2 as a table, each filed issue with its link, each refusal with its date, each alert with its fix, each major left for scoping, and a **Not done** list: every step you skipped or did differently, with why.

**Done when** the report is in the chat with every item, its Not done list included.
