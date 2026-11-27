# Dependencies

kstack has no package dependencies. Its scripts call tools the dev's machine already has, such as `sh`, `git`, `gh`, `jq` and `node`, and the plugin installs nothing. The Upstream skills kstack copies are tracked in the Skill Ledger's Upstreams table and brought in by `kstack:upstream`, not here.

## Pins

None: kstack has no package manifest and no lockfile.

## Finding upgrades

None: nothing is pinned, so there is nothing to upgrade.

## Reach

None: no code imports a package.

## Guard

None: nothing is installed, so there is no install script and no release age to guard.

## Fix forward

None: with no dependencies, no upgrade can need a fix forward.
