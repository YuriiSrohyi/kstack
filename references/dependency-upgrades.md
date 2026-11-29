# Dependency upgrades

The general rules for upgrading a project's dependencies. `scope` reads them when it lists what's outdated and files upgrade issues, `implement` when it builds an upgrade ticket, and `code-review` when a diff changes the lockfile or a pin.

The project's specifics are in its dependencies doc, which you find as [project-docs.md](project-docs.md), beside this file, says. The doc gives where each dependency is pinned, where security alerts come from, which dependencies are cross-cutting or dev tooling, the minimum release age, the install-script allowlist, and which upgrades are fix-forward only. Read it beside this file. Where the two disagree, the project doc wins.

## Finding

- **Security**: advisories come from the alerts the project doc names. An alert becomes an upgrade issue, scoped to the alerted dependency and the chain that brings it in. Its fix is one of:
  - upgrade the parent that brings the vulnerable version in;
  - pin the transitive version with a package-manager override until the parent ships the fix; the override is that version's one place, and the upgrade that makes it unneeded removes it;
  - dismiss the alert with the reason, when the project can't reach the vulnerable code.
- **Routine**: upgrades happen when a dev asks. `scope` lists what's outdated across every pin the project doc lists, not only the packages.
- **No bot PRs**: an upgrade reaches the repo only through an issue and an Effort, so it gets the same Review and Verify as any change.

## Effort shape

- **Own Effort**: each major upgrade, and each upgrade the project doc marks fix-forward only.
- **One batched Effort**: patches and minors together, with one commit per dependency or release family (packages released together under one version, such as a framework and its plugins). A bisect or a partial revert then finds the culprit.
- **Issue shape**: an upgrade is a single issue with `Seams: none: <why>`. The project's check and its Verify: line still apply.
- **Needs a design**: a major whose migration holds a real design choice, such as picking between migration paths or reshaping a module, is scoped like any other request and gets a spec. A major the migration guide walks through step by step stays a single issue.

## Verify by reach

The Verify: line proves nothing changed where the dependency reaches. The project doc lists the dev tooling and the cross-cutting dependencies; every other dependency reaches only the code that imports it.

- **Dev tooling**: the project's full check alone, and the Result says so.
- **A library used in a few places**: the features that import it.
- **Cross-cutting** (a dependency the project doc lists as reaching every app): the whole feature map, on every viewport the project proves.

## Guard

- **Release age**: a version younger than the project's minimum release age is refused.
- **Security override**: only a security fix overrides the release age. The override is scoped to that one package, its PR says so, and the next upgrade Effort removes it.
- **Install scripts**: they run only for packages on the project's allowlist. A new allowlist entry is a Review finding.

## What counts

- **Every pin**: packages, the runtime, the package manager, CLIs and their images, CI actions, and the build image are all dependencies.
- **One place**: each is pinned in one place. An upgrade changes that place and nothing else, and a second copy of a version is a finding.
- **Majors**: a runtime or package-manager major is a major upgrade, with its own Effort.
