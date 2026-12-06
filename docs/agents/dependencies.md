# Dependencies

kstack has no package dependencies and installs nothing. Its scripts call tools the dev's machine already has, such as `sh`, `git`, `gh`, `jq` and `node`. It vendors one file: the Mermaid browser bundle that `kstack:visuals`' page script inlines, committed in the repo and pinned below. The Upstream skills kstack copies are tracked in the Skill Ledger's Upstreams table and brought in by `kstack:upstream`, not here.

## Pins

- **Mermaid 12.4.1**: `skills/visuals/scripts/vendor/mermaid.min.js`, the `dist/mermaid.min.js` of the npm tarball `mermaid-12.4.1.tgz`, with its `LICENSE` and `THIRD_PARTY_NOTICES` beside it. Its sha256 is `9b5293fd4b93ee841010d1089147c585d2a29a7f9605070d2a0d8d3c32f90820`, and `skills/visuals/scripts/page.test.sh` checks it. There is no package manifest and no lockfile.

## Finding upgrades

`npm view mermaid version` gives the latest release. To upgrade:

1. Download that release's tarball (`npm view mermaid@<version> dist.tarball`) into an empty temp folder, and check its sha512 against `npm view mermaid@<version> dist.integrity`.
2. Copy `package/dist/mermaid.min.js`, `package/LICENSE` and `package/THIRD_PARTY_NOTICES` over the files in `skills/visuals/scripts/vendor/`.
3. Put the new version and sha256 here under Pins and in `page.test.sh`, read the changelog for changes to `initialize`, `run` or `securityLevel`, and run the full check. `page.mjs` refuses a bundle that holds `<script` or `</script`.
4. Before the PR, run the page script on a file with two diagrams and open the page with the network off: both draw.

## Reach

`skills/visuals/scripts/page.mjs` reads the vendored bundle and inlines it into the page it writes. Nothing else reads it, and no code imports a package.

## Guard

None: nothing is installed, so there is no install script to run. A Mermaid upgrade is a manual copy, checked as Finding upgrades says.

## Fix forward

A Mermaid upgrade that stops a diagram from drawing is fixed forward by another upgrade, or rolled back by copying the previous release in again, as Finding upgrades says.
