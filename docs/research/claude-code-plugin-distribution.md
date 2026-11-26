# Claude Code plugin distribution

Research for the ticket "Claude Code plugin distribution". The question: how does a Claude Code plugin in a private GitHub repo reach a dev and a project, and how does it stay current?

- **Checked against**: Claude Code 2.1.331 (`claude --version`), on macOS, on 2026-11-26.
- **Docs**: the pages under `https://code.claude.com/docs/en/`, fetched on 2026-11-26. The plugin docs changed a lot this year, so re-fetch them before you rely on a detail.
- **Scope**: facts and trade-offs only. The decision tickets pick the option.

## How to read the tags

Every fact carries one tag:

- **docs**: the official page says so. The link follows the fact.
- **tried**: I ran it on 2.1.331. The command and the result follow the fact.
- **not established**: neither the docs nor a test settled it. [Not established](#not-established) gives the experiment a person can run.

## How the tests ran

Nothing touched the real `~/.claude`. Each test used its own config directory through `CLAUDE_CONFIG_DIR`, which moves settings, session history and plugins ([environment variables][env]).

- **Fixture plugin**: a git repo with `.claude-plugin/marketplace.json`, `.claude-plugin/plugin.json`, `skills/ping/`, `skills/grilling/`, `references/shared.md` and a `docs/` folder. Tags `v0.1.0` (no `version` field), `v0.3.0` and `v0.4.0` (with a `version` field).
- **A "remote" that stays local**: a bare clone of the fixture. The wrapper sets `GIT_CONFIG_KEY_0=url.file:///<dir>/.insteadOf` and `GIT_CONFIG_VALUE_0=https://fixture.invalid/`, so `claude plugin marketplace add https://fixture.invalid/kstack-remote.git` clones the bare repo as a `git` source. `claude plugin marketplace add file:///...` is refused with `Invalid marketplace source format`.
- **What a session loaded**: `claude -p "hi" --output-format stream-json --verbose` prints an `init` event that lists each loaded plugin with its path, and every skill name. The event arrives even when the config directory has no login.
- **What a skill expands to**: `claude -p "/kstack:ping"` writes the expanded skill text to the session transcript under `<config dir>/projects/`, also without a login.
- **Trust**: to trust a folder in a test config, I set `projects["<path>"].hasTrustDialogAccepted` to `true` in that config's `.claude.json`, as the [permissions page][permissions] describes.
- **Limit**: the test configs had no login. Anything that needs a model reply or an interactive terminal is **not established** here.

In the commands below, `$CC` means `CLAUDE_CONFIG_DIR=<test config> claude`.

## The answer in brief

1. **Format and layout.** A marketplace is one file, `.claude-plugin/marketplace.json`, in a git repo. The plugin can sit at the repo root (`"source": "./"`) or in a subdirectory (`"source": "./plugin"`). With `"./"`, the whole repo is copied to each dev's machine.
2. **Private repo.** A dev needs `git`, read access to the repo, and a credential that works with no prompt: an SSH key in `ssh-agent`, or a stored HTTPS credential such as the one `gh auth setup-git` configures. The commands are `claude plugin marketplace add <owner>/<repo>` and `claude plugin install <plugin>@<marketplace>`.
3. **Pin.** A project can name a tag, a branch or a commit in `.claude/settings.json`. The pin is not enforced. Each dev still runs `claude plugin install` once per clone, and `claude plugin update` after each change of the pin. No session checks that the installed version matches the pin.
4. **Updates.** Auto-update is off for a third-party marketplace. A dev gets a release with `claude plugin update <plugin>@<marketplace>`. A running session keeps the old version until `/reload-plugins` or a restart.
5. **Location.** The copy lives in `~/.claude/plugins/cache/<marketplace>/<plugin>/<version>/`, one per user. Every worktree, Orca session and `claude -p` child of a project loads the same installed version. A worktree no longer reads its own copy.
6. **Vendoring.** A copy in `.claude/skills/kstack/` still loads as `kstack@skills-dir`, with the limits the ticket "bq plugin packaging check" found. It cannot coexist with an installed plugin named `kstack` on the same machine.
7. **Own files.** `${CLAUDE_PLUGIN_ROOT}` and `${CLAUDE_SKILL_DIR}` resolve to the cache copy. bq already uses both, so its references and scripts resolve once installed.
8. **Names.** Skills are `/kstack:<skill>`, from the `name` in `plugin.json`. Two plugins can both have a `grilling` skill. The full names never clash. Bare names are the risk, as before.

## The marketplace format and the repo layout

### What the format is

- **docs**: a marketplace is `.claude-plugin/marketplace.json` in a directory called the marketplace root. Required keys are `name`, `owner` (with `name`) and `plugins`. Each plugin entry needs `name` and `source`. ([Marketplace reference][mkt-ref])
- **docs**: `claude plugin marketplace add` has no option for another file location. A different path works only through `path` on the source in `extraKnownMarketplaces`. ([Marketplace reference][mkt-ref])
- **docs**: a plugin can publish from its own repo. Save `marketplace.json` beside `plugin.json` in `.claude-plugin/`, with one entry whose `source` is `"./"`. ([Publish and distribute a plugin][publish])
- **docs**: the plugin source can also be a subdirectory (`"./plugins/kstack"`), another GitHub repo (`github` with `repo`, `ref`, `sha`), any git URL (`url`), a subdirectory of another repo (`git-subdir`), an npm package, a zip (`archive`) or a command. ([Marketplace reference][mkt-ref])
- **docs**: each user registers one marketplace per `name`. Some names are reserved, such as `agent-skills`, `inline`, `skills-dir` and `synced`. ([Marketplace reference][mkt-ref])
- **docs**: keep the entry `name` and the `plugin.json` `name` the same. The entry name is the install key. The manifest name is the skill prefix. ([Plugin loading reference][loading], "Entry name and manifest name")

### What the plugin itself needs

- **docs**: only `plugin.json` goes in `.claude-plugin/` for the plugin. Skills go in `skills/<name>/SKILL.md` at the plugin root. In `plugin.json`, only `name` is required. ([Add components to a plugin][components])
- **docs**: a `CLAUDE.md` at the plugin root is not loaded. ([Add components to a plugin][components])
- **tried**: `claude plugin validate <repo>` on a repo that holds both files validates the marketplace and the plugin in one run. It passed with warnings for a missing `version` and `author`. `--strict` turns those warnings into exit code 1.

### What the layout decides

- **tried**: with `"source": "./"`, the cache copy holds the whole repo except `.git`. The fixture's `docs/` folder and `README.md` were in `cache/kstack/kstack/<version>/`. So research notes, evals and build files in the kstack repo would land on every dev's disk.
- **tried**: with `"source": "./plugin"`, the cache copy holds only `plugin/`. Command: `$CC plugin marketplace add "https://fixture.invalid/kstack-remote.git#layout-subdir"`, then `$CC plugin install kstack@kstack`, then `ls -A` on the cache directory, which showed `.claude-plugin`, `references` and `skills`.
- **docs**: files outside the plugin directory are not copied. A script that reads `../shared` from a copied plugin does not find it. A component path that leaves the plugin root is rejected. ([Plugin loading reference][loading], "In-place and copied plugins")
- **tried**: with no `version` field, the version is the first 12 characters of the marketplace repo's HEAD commit, also for a plugin in a subdirectory. A commit that changed only `docs/`, outside `./plugin`, still gave `Plugin "kstack" updated from 81cf9094d87f to 841cf2add5d1`.
- **docs**: plugin files tracked in Git LFS arrive as pointer files. ([Host and maintain a marketplace][host])
- **docs**: a `claude plugin tag` release tag has the form `<plugin-name>--v<version>`, for example `kstack--v1.2.0`. Dependency version ranges resolve against these tags. ([Plugin dependencies][deps], [Plugin commands reference][cli-ref])

## How a dev installs from a private repo

### The commands

- **docs**: `claude plugin marketplace add <owner>/<repo>` registers the marketplace. `claude plugin install <plugin>@<marketplace>` installs. One command does both: `claude plugin install <plugin> --marketplace <owner>/<repo>` (v2.1.292 or later). ([Install and manage plugins][install])
- **docs**: `#<ref>` on the source pins a branch or a tag, as in `<owner>/<repo>#v1.2.0`. ([Install and manage plugins][install])
- **docs**: the install scope is `user` by default. `--scope project` writes `.claude/settings.json`. `--scope local` writes `.claude/settings.local.json`. ([Install and manage plugins][install])
- **tried**: `$CC plugin marketplace add https://fixture.invalid/kstack-remote.git` printed `Successfully added marketplace: kstack (declared in user settings)`. It cloned the repo to `plugins/marketplaces/kstack/` and wrote `extraKnownMarketplaces` to the user `settings.json`.
- **tried**: `$CC plugin install kstack@kstack` printed `Successfully installed plugin: kstack@kstack (scope: user)`, wrote `enabledPlugins` to the user `settings.json`, and copied the plugin to `plugins/cache/kstack/kstack/48cdd56bbadb/`.

### The access a dev needs

- **docs**: "Claude Code runs `git` on their machine with interactive prompts turned off and relies on whatever credentials that machine already holds. Claude Code has no git token of its own, and `marketplace.json` has no field for one." ([Host and maintain a marketplace][host])
- **docs**: for `owner/repo`, Claude Code probes `ssh -T git@github.com`. It clones over SSH when the probe succeeds, and over HTTPS when it fails. `CLAUDE_CODE_PLUGIN_PREFER_HTTPS=1` skips the probe. ([Host and maintain a marketplace][host])
- **docs**: SSH needs a key that works with no passphrase prompt, and the host in `known_hosts`. HTTPS needs a credential that the helper already stores. `gh auth login` followed by `gh auth setup-git` stores one. `GITHUB_TOKEN` alone does not authenticate. ([Host and maintain a marketplace][host])
- **docs**: for a `github` plugin source, `claude plugin install` in the shell can fall back from SSH to HTTPS. `/plugin install` inside a session and plugin updates do not. Without an SSH key, they need `CLAUDE_CODE_PLUGIN_PREFER_HTTPS=1`. ([Host and maintain a marketplace][host])
- **tried**: in a test config on this machine, `$CC plugin marketplace add <owner>/kstack` cloned the private kstack repo. It then failed with `Marketplace file not found at .../marketplaces/<owner>-kstack/.claude-plugin/marketplace.json`, which is correct, because `main` has no marketplace file yet. The same happened with `CLAUDE_CODE_PLUGIN_PREFER_HTTPS=1`. So both the SSH key and the `gh` credential helper on this machine pass the clone step.
- **tried**: for a repo the machine cannot read, the same command printed `Please make sure you have the correct access rights and the repository exists`, then `HTTPS (...): Failed to clone marketplace repository ... remote: Repository not found`.
- **docs**: a colleague with no access to the repo has three other routes: an `archive` source, a seed directory (`CLAUDE_CODE_PLUGIN_SEED_DIR`), or organization sync on claude.ai. ([Host and maintain a marketplace][host], [Manage plugins for your organization][org])
- **docs**: CI needs a credential helper too. On GitHub Actions, export a token that can read the marketplace repo as `GH_TOKEN` and run `gh auth setup-git`. The default workflow token reads only its own repo. ([Manage plugins for your organization][org])

### A new dev on a project that already lists the plugin

- **docs**: "Setting `enabledPlugins` in the repository doesn't install the plugin." Each contributor runs `claude plugin install <name>@<marketplace> --scope project` once per clone. ([Manage plugins for your organization][org], "Require plugins per repository")
- **tried**: fresh config, fresh clone of a project whose `.claude/settings.json` has `extraKnownMarketplaces` and `enabledPlugins`. In an untrusted folder, `claude -p` loaded no plugin and registered no marketplace, with no message.
- **tried**: after trust, the first session cloned the marketplace in the background, and still loaded no plugin. The second session also loaded none. `installed_plugins.json` stayed empty.
- **tried**: `CLAUDE_CODE_SYNC_PLUGIN_INSTALL=1 claude -p ...` loaded the plugin for that one run. The next plain run loaded none again. The docs describe exactly this for a relative-path plugin in a git marketplace. ([Plugin loading reference][loading], "Enabled in project settings but not installed")
- **tried**: with no session opened first, `$CC plugin install kstack@kstack --scope project` failed with `Plugin "kstack" not found in marketplace "kstack"`. The marketplace was not registered yet.
- **tried**: `$CC plugin install kstack --marketplace "https://fixture.invalid/kstack-remote.git#v0.3.0" --scope project` worked on the fresh config. It declared the marketplace in the user settings, as the docs say it does even with `--scope project`.
- **tried**: `claude plugin install --scope project` rewrote the key order in the committed `.claude/settings.json`. `enabledPlugins` moved above `extraKnownMarketplaces`, so `git status` showed the file as modified. A file that already has `enabledPlugins` first stayed clean.

## How a project pins a version

### The levers

| Lever | Where it lives | Pins by | Tag |
|---|---|---|---|
| `ref` on the marketplace source | `extraKnownMarketplaces` in the project's `.claude/settings.json`, or `#<ref>` on `marketplace add` | branch, tag, or full commit SHA (SHA needs v2.1.324 or later) | docs, tried with a tag |
| `ref` and `sha` on the plugin entry of an inline marketplace | `extraKnownMarketplaces` with `"source": "settings"` in the project's `.claude/settings.json` | tag and commit | docs, tried |
| `ref` and `sha` on the plugin entry of the hosted `marketplace.json` | the kstack repo | tag and commit, the same for every project | docs |
| `version` in `plugin.json` | the kstack repo | holds every dev on the cached copy until the string changes | docs, tried |
| A dependency version range | a small plugin in the project's `.claude/skills/` that lists kstack under `dependencies` | `kstack--v<version>` git tags | docs for dependencies, tried for this use |

Sources for the table: [Marketplace reference][mkt-ref] ("Plugin sources", "Fields by type"), [settings reference][settings-ref] (`extraKnownMarketplaces`), [Host and maintain a marketplace][host] ("Hold users on one version"), [Plugin dependencies][deps].

- **tried**: `$CC plugin marketplace add "https://fixture.invalid/kstack-remote.git#v0.3.0" --scope project` wrote this to `.claude/settings.json`: `"extraKnownMarketplaces": {"kstack": {"source": {"source": "git", "url": "...", "ref": "v0.3.0"}}}`. `$CC plugin install kstack@kstack --scope project` then installed version `0.3.0` and added `"enabledPlugins": {"kstack@kstack": true}`.
- **tried**: an inline marketplace with `"source": {"source": "url", "url": "...", "ref": "v0.3.0", "sha": "<40 characters>"}` on the plugin entry installed `0.3.0` at that commit.

### What the pin does not do

These facts decide how much a pin is worth. All were tried on 2.1.331.

- **No install.** A pin in project settings registers the marketplace. It never installs the plugin. See the previous section.
- **No check at session start.** A session loads the version that `installed_plugins.json` records. I changed the project's `ref` from `v0.3.0` to `v0.4.0`. The next session re-fetched the marketplace clone to `v0.4.0` in the background, and still loaded `cache/kstack/kstack/0.3.0`. So did the session after it. Only `$CC plugin update kstack@kstack` moved the install to `0.4.0`.
- **One install per project, shared by its worktrees.** A project-scope install record has a `projectPath`, which is the main checkout. A linked worktree whose branch pinned `v0.4.0` loaded `0.3.0`. `claude plugin update` run inside that worktree printed `updated from 0.3.0 to 0.4.0 for scope project (<main checkout path>)`, and the main checkout then loaded `0.4.0` although its own settings still said `v0.3.0`.
- **`update` goes down as well as up.** Run from the main checkout, which pinned `v0.3.0`, `claude plugin update` printed `updated from 0.4.0 to 0.3.0`.
- **One marketplace registration per user and name.** `known_marketplaces.json` holds one entry for `kstack`. Two projects that pin different refs under the name `kstack` flip that entry. Each session start in a trusted project re-fetches the clone to that project's ref.
- **`install` and `update` use the registered source, not the current project's settings.** Project 2 pinned `v0.4.0`. The registration still pointed at `v0.3.0` from project 1. `claude plugin install kstack@kstack --scope project` in project 2 installed `0.3.0`. After one session start in project 2, `claude plugin update` gave `0.4.0`. The inline `settings` marketplace behaved the same way.
- **Two projects can still hold different versions.** After the steps above, `installed_plugins.json` had `project 0.3.0 <project 1>` and `project 0.4.0 <project 2>`, and each project's sessions loaded its own version. A user-scope install at a third version loaded everywhere else.
- **A user-level pin is sticky.** With the marketplace declared in user settings at `#v0.3.0`, `claude plugin marketplace add ...#v0.4.0` failed with `Cannot add marketplace "kstack": its source doesn't match its extraKnownMarketplaces entry in user or managed settings`. The dev edits `~/.claude/settings.json`, or removes the marketplace, which also uninstalls its plugins ([Install and manage plugins][install]).

The docs agree on the mechanism: plugins load at session start from `installed_plugins.json` and the cache without using the network, and the marketplace check runs in the background after the session starts ([Plugin loading reference][loading]).

### The dependency pin

A project can carry a small plugin of its own that depends on kstack at one version. This was the only lever that resolved by tag regardless of the marketplace ref.

- **Setup tried**: `.claude/skills/proj-pin/.claude-plugin/plugin.json` in the project, with `"dependencies": [{"name": "kstack", "marketplace": "kstack", "version": "=0.3.0"}]`. The marketplace was added with no ref, so it tracked `main` at `0.4.0`. The kstack repo had tags `kstack--v0.3.0` and `kstack--v0.4.0`.
- **tried**: `$CC plugin install kstack@kstack --scope project` in that project installed `0.3.0-45c8ac9f4a53`. The same dev's user-scope install in another project got `0.4.0`.
- **tried**: with a user-scope `0.4.0` already installed, `$CC plugin update kstack@kstack` run in the project printed `updated from 0.4.0 to 0.3.0-45c8ac9f4a53 (highest tag satisfying =0.3.0 from proj-pin) for scope user`. That changed the dev's install for every project, because the install was at user scope.
- **tried**: when the installed kstack did not match, kstack still loaded. The pin plugin did not load, and `claude plugin list` showed `Error: Requires "kstack@kstack" =0.3.0, installed 0.4.0`. So a mismatch is visible in `claude plugin list`, and nothing stops the session.
- **tried**: with kstack not installed, a session start did not install it, even with `CLAUDE_CODE_SYNC_PLUGIN_INSTALL=1`. `claude plugin list` showed `Dependency "kstack@kstack" is not installed`.
- **Limits**: the pin plugin is a skills-directory plugin. It needs a trusted folder and a session started at the repo root, and managed settings can block it ([Plugin loading reference][loading]).

## How updates arrive

### What counts as an update

- **docs**: Claude Code computes a version for every installed plugin. `claude plugin update` and auto-update replace the cached copy only when that version changes. The order is `version` in `plugin.json`, then `version` in the marketplace entry, then the commit SHA. ([Plugin loading reference][loading], "How Claude Code computes the version")
- **tried**: with `"version": "0.3.0"` in `plugin.json`, I pushed a commit that changed a skill and left the version alone. `$CC plugin update kstack@kstack` printed `kstack is already at the latest version (0.3.0)`. The marketplace clone had the new text. The cache copy did not.
- **tried**: with no `version` field, every pushed commit was an update: `updated from 48cdd56bbadb to cff3801c73c6`.
- **docs**: do not set `version` in both files. `plugin.json` wins without a warning at install. ([Host and maintain a marketplace][host])

### How a release reaches a dev

- **docs**: auto-update is on by default only for Anthropic's official marketplaces and for marketplaces added from claude.ai. It is off for every other marketplace, so it is off for kstack's. `marketplace.json` has no field to turn it on. A dev turns it on under **Marketplaces** in `/plugin`. A settings file can set `"autoUpdate": true` on the `extraKnownMarketplaces` entry. ([Host and maintain a marketplace][host], [Plugin loading reference][loading])
- **docs**: with auto-update on, "In an interactive session, after you send your first message, Claude Code waits a random delay of up to ten minutes. It then refreshes every marketplace with auto-update on and updates the plugins installed from them on disk." ([Plugin loading reference][loading], "When auto-update runs")
- **tried**: `"autoUpdate": true` on the entry in a project's `.claude/settings.json` was copied into the per-user `known_marketplaces.json` after one session start in that project.
- **not established**: whether the auto-update pass runs in an Orca chat session or a `claude -p` run. The docs name only an interactive session.
- **tried**: `$CC plugin update kstack@kstack` refreshed the marketplace and installed the new version. It printed `Restart to apply changes`.
- **tried**: `$CC plugin marketplace update kstack` refreshed the clone only. The installed plugin stayed on the old version, and the next session loaded the old version.
- **tried**: a second `claude plugin update` within 30 seconds of a refresh printed `already at the latest version` although a newer commit existed. After 35 seconds it updated. The docs list a 30-second skip for `install` ([Plugin loading reference][loading]). I saw it for `update` too.
- **docs**: there is no command that updates every plugin at once. ([Install and manage plugins][install])
- **docs**: for a private marketplace, the background check uses the stored git credentials and never prompts. If the helper would have to prompt, "the update fails quietly and the existing checkout stays in place". ([Host and maintain a marketplace][host])
- **docs**: `DISABLE_AUTOUPDATER=1`, `DISABLE_UPDATES=1` and `CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=1` turn the auto-update pass off, unless `FORCE_AUTOUPDATE_PLUGINS=1` is set. ([Plugin loading reference][loading])

### What a running session does

- **docs**: a running session keeps the plugin set it loaded at startup or at the last reload. After an install or update made outside the `/plugin` panel, run `/reload-plugins` or start a new session. ([Plugin loading reference][loading], [Plugin commands reference][cli-ref])
- **docs**: after an auto-update the session shows `Plugin updated: <name> · Run /reload-plugins to apply`. "Whether or not you reload, the new versions load on your next launch." ([Plugin loading reference][loading])
- **docs**: `/reload-plugins` also runs in `claude -p` and the Agent SDK when typed into the session itself (v2.1.260 or later). ([Plugin commands reference][cli-ref])
- **tried**: after an update, the old version directory stayed in the cache with an `.orphaned_at` file. The docs say Claude Code removes it 14 days later, "so a session that already loaded the old version keeps running". ([Plugin loading reference][loading])
- **tried**: a session started after a push, with no `update` run, loaded the old version. Session start does not fetch.

So a long-running Orca worker keeps the version it started with. Two sessions started on either side of a `claude plugin update` run different versions of the skills.

## Where the installed copy lives and what each session loads

### On disk

- **docs**: the plugins root is `~/.claude/plugins`, or `CLAUDE_CODE_PLUGIN_CACHE_DIR`. `CLAUDE_CONFIG_DIR` moves the whole config directory. ([Plugin loading reference][loading], [environment variables][env])
- **docs** and **tried**: `cache/<marketplace>/<plugin>/<version>/` holds one directory per installed version. `marketplaces/<name>/` holds the marketplace clone. `installed_plugins.json` records each install with `scope`, `installPath`, `version`, `gitCommitSha`, and `projectPath` for a project-scope install. `known_marketplaces.json` records each marketplace with its `source`. `data/<plugin-id>/` is the plugin's persistent directory.
- **docs**: "There is one `known_marketplaces.json` per user, so a marketplace you add in one project is available in every project." ([Plugin loading reference][loading])

### What loads where

All rows were tried with `claude -p` and the `init` event, in git repos and linked worktrees made with `git worktree add`.

| Setup | Repo root | Subdirectory of the repo | Linked worktree | Folder never trusted |
|---|---|---|---|---|
| Installed at user scope | loads from the cache | loads | loads the same version | loads |
| Installed at project scope (`enabledPlugins` in `.claude/settings.json`) | loads from the cache | does not load | loads the main checkout's installed version | loads, once installed |
| Vendored in `.claude/skills/kstack/` | loads in place as `kstack@skills-dir` | does not load | loads the worktree's own copy | does not load |
| Vendored through a `directory` marketplace in project settings | loads in place | not tried | loads the main checkout's copy, not the worktree's | not tried. The docs say the marketplace entry needs trust |

- **docs**: "Claude Code reads the shared `.claude/settings.json` from the session's primary working directory, so to use a file committed at the repository root, start Claude Code there." ([Settings files and precedence][settings]) That explains the project-scope row.
- **docs**: "plugins installed at project scope from the main checkout also load in worktrees of the same repository." ([Run parallel sessions with worktrees][worktrees])
- **tried**: a linked worktree needed no trust of its own. Trust of the main checkout covered it, for the vendored copy and for the marketplace entry.
- **tried**: with both a project-scope and a user-scope install, the project's sessions loaded the project-scope version, and other folders loaded the user-scope version.

### Orca workers and `claude -p` children

- **Observed in this session**: Orca started this session's Claude process with `--setting-sources=user,project,local`, with `CLAUDE_CONFIG_DIR` unset, and in stream-json mode. The worktree is a linked git worktree of the main checkout (`git rev-parse --git-common-dir` points at the main checkout's `.git`). The session's skill list holds a user-scope marketplace plugin from `~/.claude/plugins/cache/` and the vendored `bq@skills-dir` from the worktree.
- **Follows from the rows above**: an Orca worker loads what a `claude -p` run loads in the same worktree. An installed kstack comes from the per-user cache, at the installed version, in every worktree. Orca also passes `--plugin-dir` for its own chat-visuals plugin, which does not affect other plugins.
- **`claude -p` children**: every test above was a `claude -p` run, so the table is the answer. A child started in a subdirectory gets a user-scope plugin and not a project-scope one.
- **docs**: in a `-p` or CI run, marketplaces and plugins that still have to install do so in the background, "so a plugin can be missing from the first turn". `CLAUDE_CODE_SYNC_PLUGIN_INSTALL=1` makes the run wait. ([Manage plugins for your organization][org])
- **tried**: an already installed plugin was in the `init` event of every `-p` run. The background case applies only to a plugin that is not on disk yet.
- **not established**: whether `orca worktree create` runs any plugin step. It has `--setup run|skip|inherit` for repo-defined setup hooks, which is where a `claude plugin install` or a `git submodule update --init` could go.

### Other surfaces

- **docs**: the terminal, the desktop app's local sessions and the VS Code extension on one computer read the same settings files. ([Install and manage plugins][install])
- **docs**: plugins installed on your computer at user or local scope are not available in cloud sessions. An Anthropic-hosted cloud session does not add the marketplaces a repository lists under `extraKnownMarketplaces`. ([Install and manage plugins][install], [Plugin loading reference][loading])

## Vendoring the plugin in the project's repo

### A committed copy in `.claude/skills/kstack/`

This is how bq sits today. Re-checked on 2.1.331:

- **tried**: the copy loaded as `kstack@skills-dir` from the checkout, with no install step.
- **tried**: on a fresh config it did not load until the folder was trusted. `claude plugin list --json` showed a note: `1 project-scope directory under ./.claude/skills/ that may load as a plugin was skipped because this workspace was not trusted`. The ticket "bq plugin packaging check" saw no trust prompt because its main checkout was already trusted.
- **tried**: it did not load in a session started in `src/`. It loaded the worktree's own copy in a linked worktree, where a branch had edited the skill text.
- **docs**: managed settings can block skills-directory plugins (`strictPluginOnlyCustomization`, or `strictKnownMarketplaces` without a `{"source": "skills-dir"}` entry). The folder is then skipped with no error. ([Plugin loading reference][loading]) This matters at a workplace that manages Claude Code.
- **Cost**: Claude Code has no update mechanism for a vendored copy. A new kstack version reaches a project as a commit that replaces the folder. Each project is on the version its branch holds, which is also the benefit: the version is in git, and every dev and worktree on a commit has the same files.

### A vendored copy and an installed copy cannot share a name

- **docs**: when an installed marketplace plugin and a skills-directory plugin share a manifest name, the installed one loads. ([Plugin loading reference][loading], "Name conflicts")
- **tried**: a project vendored `kstack`. The dev also had `kstack@kstack` installed at user scope. The session loaded the installed copy from the cache. `claude plugin list` showed `kstack@skills-dir` as not loaded, with the reason `the name "kstack" is already taken by an installed plugin (kstack@kstack), which takes precedence`.
- **tried**: the project then set `"kstack@kstack": false` in `.claude/settings.json`. Neither copy loaded. Adding `"kstack@skills-dir": true` changed nothing. The vendored copy loaded only after `claude plugin uninstall kstack@kstack`.

So one machine cannot use an installed kstack in some projects and a vendored kstack in others, unless the vendored copy has a different `name`, which changes the `/kstack:` prefix. bq and kstack have different names, so they can sit side by side.

### A git submodule at `.claude/skills/kstack`

- **tried**: the main checkout loaded `kstack@skills-dir` from the submodule, at the commit the project records.
- **tried**: a fresh `git worktree add` left the submodule directory empty, and the session loaded no kstack. After `git submodule update --init` in the worktree, it loaded.
- **Cost**: every worktree needs the init step, and a dev needs read access to the kstack repo for it. The pin is a commit in the project's git history. The limits of a skills-directory plugin apply: trust, repo root, managed settings, and the name conflict above.

### A vendored copy behind a `directory` marketplace

- **docs**: a plugin listed by a relative path in a marketplace added from a local path loads in place with no install. In project settings, a relative `directory` path "resolves against your repository's main checkout", so "all worktrees share the same marketplace location". ([Manage plugins for your organization][org], [Plugin loading reference][loading])
- **tried**: project settings declared `"proj-local": {"source": {"source": "directory", "path": "./tools/claude"}}` and enabled `kstack@proj-local`. It loaded in place with nothing in `installed_plugins.json`. On the first session of a fresh config the plugin was listed but its skills were missing from the `init` event. The second session had them.
- **tried**: a linked worktree whose branch had edited the copy loaded the main checkout's files.
- **tried**: a second clone of the same repo flipped the per-user registration. The first session in each clone after a flip loaded the other clone's files.

This variant loses "each worktree reads its own copy" and adds the flip between clones.

## How a skill reaches the plugin's own files

- **docs**: "You don't know where your plugin will be installed, so refer to its files and data through these variables rather than fixed paths." `${CLAUDE_PLUGIN_ROOT}` is the install directory, `${CLAUDE_PLUGIN_DATA}` survives updates, `${CLAUDE_PROJECT_DIR}` is the project root. They are substituted in skill content. ([Add components to a plugin][components])
- **docs**: `${CLAUDE_SKILL_DIR}` is the directory that holds the skill's `SKILL.md`. "For plugin skills, this is the skill's subdirectory within the plugin, not the plugin root." ([Extend Claude with skills][skills])
- **tried**: `claude -p "/kstack:ping"` on an installed plugin expanded the skill body to:
  - `Base directory for this skill: <config>/plugins/cache/kstack/kstack/48cdd56bbadb/skills/ping`
  - `${CLAUDE_PLUGIN_ROOT}` became `<config>/plugins/cache/kstack/kstack/48cdd56bbadb`
  - `${CLAUDE_SKILL_DIR}` became `.../48cdd56bbadb/skills/ping`
  - `${CLAUDE_PLUGIN_DATA}` became `<config>/plugins/data/kstack-kstack`
  - `${CLAUDE_PROJECT_DIR}` became the project path
- **tried**: for the vendored copy the same variables became the checkout paths, such as `<worktree>/.claude/skills/kstack`. So one skill text serves both setups.
- **tried**: a relative link in the skill body, such as `[notes.md](notes.md)` or `[shared](../../references/shared.md)`, is not rewritten. It resolves against the `Base directory` line. The targets exist in the cache, because the whole plugin directory is copied.
- **tried**: the cache copy kept the executable bit on `skills/ping/scripts/hello.sh`.
- **docs**: "`${CLAUDE_PLUGIN_ROOT}` changes when the plugin updates, so don't write state there." ([Plugin manifest reference][manifest])
- **docs**: the variables are also substituted in Bash rules in a skill's `allowed-tools` frontmatter, so a skill can pre-approve its own script with `allowed-tools: Bash(${CLAUDE_SKILL_DIR}/scripts/render.sh *)`. ([Extend Claude with skills][skills]) A permission rule in a project's settings cannot name the script by a fixed path, because the path holds the dev's home directory and the version.
- **docs**: Node dependencies of a plugin install automatically only from `package-lock.json`, `npm-shrinkwrap.json` or `bun.lock`. A `pnpm-lock.yaml` is skipped. ([Plugin loading reference][loading], "Node.js package dependencies") bq has no `package.json` today.
- **not established**: whether `Read` on a file under `~/.claude/plugins/cache/` prompts for permission in the default permission mode. The path is outside the working directories. The [settings reference][settings-ref] says that under `permissions.blockReadsOutsideWorkingDirectories`, "Files Claude Code itself needs stay readable, such as your skills, plugins, rules, agents, commands, and the `CLAUDE.md` memory file under `~/.claude/`." That suggests plugin files are exempt. I could not run a logged-in session in a test config, and this Orca session runs with permissions bypassed.

### What bq does today

Read from the bq plugin folder:

- **`${CLAUDE_PLUGIN_ROOT}/...`**: 11 uses in 7 skills. 8 point at the shared files in `references/`. 3 point at another skill's file, `skills/agent-ready/SKILL.md` or `skills/to-tickets/SKILL.md`. These resolve once installed.
- **Paths handed to a subagent**: `agent-ready`, `implement` and `verify` put a `${CLAUDE_PLUGIN_ROOT}` or `${CLAUDE_SKILL_DIR}` path into a subagent's prompt, for the subagent to read. Once installed, that path is in the cache, outside the project. Whether the read prompts is the first item under [Not established](#not-established).
- **`${CLAUDE_SKILL_DIR}/...`**: 6 uses in `verify`, `effort`, `diagnosing-bugs`, `retro` and `ship`, 5 of them for a file in the skill's `scripts/` folder. These resolve once installed. The scripts are `sh` files and `node` files that import only Node built-ins, so they need no dependency install.
- **Relative links inside a reference file**: `skills/security-and-hardening/references/hardening-patterns.md` links to `../../../references/security-checklist.md`. The target stays inside the plugin root, so the cache copy has it.
- **Hard-coded `.claude/skills/bq/` paths**: 3 in `skills/upstream/SKILL.md`, plus the project's `CLAUDE.md`, `docs/agents/skills.md` and `docs/agents/dependencies.md`. These name the in-repo location and need a new target in an installed plugin.

## How `/kstack:<skill>` names behave

- **docs**: a plugin skill's command is `/<plugin>:<directory>`, where `<plugin>` is the `name` in `plugin.json`. A frontmatter `name` replaces only the last segment. ([Add components to a plugin][components], [Extend Claude with skills][skills])
- **tried**: an installed `kstack` plugin listed `kstack:grilling` and `kstack:ping` in the `init` event, under both `skills` and `slash_commands`. `claude -p "/kstack:grilling"` expanded kstack's skill.
- **tried**: with a second marketplace plugin, `upstream-skills`, that also has a `grilling` skill, both `kstack:grilling` and `upstream-skills:grilling` were listed. The order in the list followed the install order. The full names never clashed.
- **tried**: in `claude -p` on 2.1.331, a bare `/grilling` was not expanded. The text `/grilling` went to the model as a plain prompt. A bare `/ping`, a name only kstack has, was not expanded either. The `slash_commands` list held only the full names.
- **docs**: "The bare `/fancy` also invokes the skill unless another command already uses that name." ([Extend Claude with skills][skills]) That sentence is about a frontmatter `name`.
- **not established**: what a bare `/grilling` runs in an interactive session with two marketplace plugins, and what the model does with a bare name through the Skill tool. Both need a login. The ticket "bq plugin packaging check" found on 2.1.307 that a typed bare `/grilling` ran the Upstream's skill, and that a bare name through the Skill tool failed with `Several skills match that name`.
- **docs**: "Plugin skills are not affected by `skillOverrides`." ([Extend Claude with skills][skills]) One Upstream skill still cannot be hidden on its own.
- **docs**: when two enabled plugins from different marketplaces share a manifest name, both show as enabled and only one registers its hooks. ([Plugin loading reference][loading], "Name conflicts") Keep the name `kstack` unique.
- **tried**: `claude --plugin-dir <kstack checkout>` and `CLAUDE_CODE_PLUGIN_DIRS=<kstack checkout>` loaded the checkout as `kstack@inline` in place of the installed `kstack@kstack` for that session. This is the way to test kstack's own edits before a release.

## Which facts from "bq plugin packaging check" still hold

That ticket tested a skills-directory plugin on 2.1.307. For an installed plugin on 2.1.331:

| Fact for the in-repo plugin | For an installed plugin | Tag |
|---|---|---|
| Plugin id `bq@skills-dir`. No marketplace, no install, no `enabledPlugins` entry. Loads in place. | Changes. The id is `kstack@<marketplace>`. It needs a marketplace, an install per dev, and an `enabledPlugins` entry. It loads from a cache copy. | docs, tried |
| Only `plugin.json` goes in `.claude-plugin/`. | Holds. `marketplace.json` joins it there if the repo is its own marketplace. | docs, tried |
| `claude plugin validate` warnings (no version, author, README, LICENSE) only matter for publishing. | Changes. `version` now decides whether a dev gets an update. | docs, tried |
| You type `/bq:<skill>`. The Skill tool takes `bq:<skill>`. | Holds as `/kstack:<skill>` and `kstack:<skill>`. | tried for the typed form |
| A bare `/ping` works while no other skill uses the name. | Not confirmed. In `claude -p` a bare name was not expanded. | tried for `-p`, not established for interactive |
| A SKILL.md edit is not picked up live. `/reload-plugins` or a new session picks it up. | Stricter. An edit in the kstack repo reaches a session only after a release, `claude plugin update`, and `/reload-plugins` or a new session. | docs, tried |
| Each git worktree reads its own copy. | Does not hold. Every worktree loads the one installed version. | tried |
| Orca behaves like the CLI. Each worktree uses its own copy. | Orca still behaves like the CLI. Each worktree loads the installed version from the per-user cache. | observed, tried with plain worktrees |
| A session started in a subdirectory does not load the plugin. | Holds for a project-scope install. Does not hold for a user-scope install, which loads anywhere. | tried |
| A bq skill can call a model-invocable bq skill through the Skill tool. | Expected to hold. Packaging does not change the Skill tool. | not established, needs a login |
| A `disable-model-invocation: true` skill cannot be called by another skill. | Expected to hold, for the same reason. | not established, needs a login |
| No trust dialog appeared. Expect one on a fresh clone. | A user-scope install needs no trust. A project's `extraKnownMarketplaces` needs trust and is ignored silently without it. A project's `enabledPlugins` applied in an untrusted folder once the plugin was installed. | docs, tried |
| The desktop app loads the plugin from the main checkout's `.claude/skills/`. | Not relevant. The desktop app's local sessions read the same settings files as the terminal. | docs |
| Cloud session: not tested. | User-scope and local-scope installs are not available in cloud sessions. | docs |
| The model picked `bq:grilling` over `mattpocock-skills:grilling` from the descriptions. | Not re-tested. | not established, needs a login |
| A typed bare `/grilling` ran the Upstream's skill. A bare name through the Skill tool failed with `Several skills match`. | Not re-tested. See the names section. | not established |
| `skillOverrides` does not apply to plugin skills. | Holds. | docs |
| `permissions.deny` takes `Skill(bq:<skill>)`. A bare `Skill(<skill>)` hits every plugin. Deny gates only the model. | The rule becomes `Skill(kstack:<skill>)`. Not re-tested. | not established, needs a login |

## How the three Upstreams distribute themselves

Read from the repos' default branches on 2026-11-26.

- **mattpocock/skills**: plugin and marketplace in one repo, plugin at the root. `.claude-plugin/marketplace.json` has `"name": "mattpocock"` and one entry, `mattpocock-skills`, with `"source": "./"`. `plugin.json` sets `"version": "1.3.2"` and lists each skill directory under `skills`, because the skills sit two levels deep (`./skills/engineering/tdd`). Git tags are `v1.3.2` style. The README installs it from Anthropic's official marketplace (`claude plugin install mattpocock-skills@claude-plugins-official`) and says "Updates itself by default", which is the auto-update default of the official marketplace. It offers `npx skills@latest add mattpocock/skills` as the copy-into-your-project route and warns: "Pick one per agent, because installing both gives you every skill twice."
- **backnotprop/pstack**: no `.claude-plugin/` folder. It is a mirror with a root `plugin.json` in another schema and a `.cursor-plugin/` folder. The README's route is `npx skills add backnotprop/pstack`, which copies skill folders. For Claude Code it points at the original: `/plugin marketplace add cursor/plugins`, then `/plugin install pstack@cursor-plugins`. That marketplace is a multi-plugin repo, and Claude Code installs a generated copy from `harness/pstack/`. The README states the update fact: "claude code leaves auto-update off for third-party marketplaces, so pstack stays on the version you installed."
- **addyosmani/agent-skills**: plugin and marketplace in one repo, plugin at the root. The marketplace entry points back at the same repo with `"source": {"source": "github", "repo": "addyosmani/agent-skills"}` and sets `"version": "0.6.18"` in both the entry and `plugin.json`, which the docs advise against. Tags are bare numbers such as `0.6.18`. The repo has a root `references/` folder, as bq does. The README notes that a per-skill `npx skills add` copy loses that folder, and that the marketplace clone uses SSH and fails without a key unless the dev adds the HTTPS URL.

The two repos that Claude Code installs from directly have this in common: the repo is its own marketplace, the plugin is at the repo root, and `plugin.json` carries a `version`. pstack reaches Claude Code through a separate multi-plugin marketplace repo. None of the three repos has `<plugin>--v<version>` tags.

## The options compared

Four options, on the points the ticket lists. Facts only. A later ticket decides.

### Marketplace install, not pinned by the project

Each dev runs `claude plugin marketplace add` and `claude plugin install kstack@<marketplace>` once, at user scope.

- **Same version for every dev and worktree**: one version per dev, in every project and worktree on that machine. Two devs match only if both updated to the same release. Nothing in a project records the version.
- **How updates arrive**: `claude plugin update kstack@<marketplace>` by hand, or auto-update if each dev turns it on. A release needs a changed `version`, or no `version` field at all.
- **What worktrees, Orca workers and `claude -p` children load**: the installed version from `~/.claude/plugins/cache/`, in the repo root, in a subdirectory, and outside a repo. A running session keeps its version until `/reload-plugins`.
- **Private repo access**: each dev needs read access and a prompt-free git credential, at install and at each update.
- **How a skill reaches the plugin's files**: `${CLAUDE_PLUGIN_ROOT}` and `${CLAUDE_SKILL_DIR}` point at the cache copy.
- **Other costs**: a project cannot change a skill for itself. A project's branch cannot carry a different version. The project's repo holds no trace of the plugin unless `.claude/settings.json` lists it.

### Marketplace install, pinned by the project

The project's `.claude/settings.json` holds `extraKnownMarketplaces` with a `ref` or a `sha`, and `enabledPlugins`. Each dev runs `claude plugin install kstack@<marketplace> --scope project` once per clone. A dependency pin plugin in `.claude/skills/` is a variant.

- **Same version for every dev and worktree**: the pinned version is in git, and the installed version is on each machine. They match only after each dev runs `install` or `update` following a pin change. All worktrees of a clone share one install, so a branch cannot carry a different version. With a marketplace `ref` pin, two projects that use the same marketplace name can install the wrong ref. The dependency pin resolves by tag and does not have that problem.
- **How updates arrive**: a commit changes the pin. Each dev then runs `claude plugin update`. No session reports a mismatch. With the dependency pin, `claude plugin list` reports one.
- **What worktrees, Orca workers and `claude -p` children load**: the project-scope install from the cache, in the repo root and in linked worktrees. A session started in a subdirectory loads nothing, unless the dev also has a user-scope install, which may be another version.
- **Private repo access**: the same as the unpinned install. The folder must also be trusted before the project's marketplace entry applies.
- **How a skill reaches the plugin's files**: the same as the unpinned install.
- **Other costs**: `claude plugin install --scope project` can reorder the committed settings file. A fresh machine needs the marketplace registered before the install.

### Vendored copy in each project

The project commits the plugin folder to `.claude/skills/kstack/`, as bq sits today.

- **Same version for every dev and worktree**: yes, by git. Every checkout of a commit has the same files. A branch can carry a different version.
- **How updates arrive**: a commit in each project replaces the folder. Claude Code has no command for it. A script or a skill in kstack would have to do the copy.
- **What worktrees, Orca workers and `claude -p` children load**: each worktree's own copy, at the repo root only. A session in a subdirectory loads nothing.
- **Private repo access**: a dev needs no access to the kstack repo. Whoever updates the copy needs it.
- **How a skill reaches the plugin's files**: the same variables, pointing into the checkout.
- **Other costs**: the folder needs a trusted workspace. Managed settings can block skills-directory plugins. A dev who also has kstack installed from a marketplace loads the installed copy instead, or nothing. Each project's diff and history carry the full skill text. A project can edit its copy, which is a fork.

### Git submodule in each project

The project adds the kstack repo as a submodule at `.claude/skills/kstack`.

- **Same version for every dev and worktree**: the pinned commit is in git. A checkout has the files only after `git submodule update --init`.
- **How updates arrive**: a commit moves the submodule pointer. Each dev and each worktree then runs `git submodule update`.
- **What worktrees, Orca workers and `claude -p` children load**: the worktree's own submodule checkout, at the repo root only. A fresh worktree loads nothing until the submodule is initialized.
- **Private repo access**: each dev needs read access to the kstack repo for every clone and every new worktree. CI needs it too.
- **How a skill reaches the plugin's files**: the same variables, pointing into the checkout. The plugin must sit at the root of the kstack repo, or the submodule path must be arranged so that `.claude-plugin/plugin.json` lands in `.claude/skills/kstack/`.
- **Other costs**: the limits of a skills-directory plugin apply, as for the vendored copy: trust, repo root, managed settings, and the name conflict with an installed copy.

### Side by side

| Point | Install, not pinned | Install, pinned by project | Vendored copy | Submodule |
|---|---|---|---|---|
| Version recorded in the project's git | no | yes, as a ref or a range | yes, as files | yes, as a commit |
| Session loads what git records, with no extra step | not applicable | no, needs `install` or `update` | yes | no, needs `git submodule update --init` |
| A branch or worktree can carry another version | no | no | yes | yes |
| Loads in a session started in a subdirectory | yes | no | no | no |
| Needs workspace trust | no | yes, for the marketplace entry | yes | yes |
| Dev needs read access to the kstack repo | yes | yes | no | yes |
| Update step per dev | `claude plugin update` | `claude plugin update` after the pin changes | `git pull` | `git pull` and `git submodule update` |
| Works beside an installed plugin of the same name | not applicable | not applicable | no | no |
| Can be blocked by managed settings on skills-directory plugins | no | no, except the dependency pin plugin | yes | yes |

## Not established

Each item needs a logged-in session or an interactive terminal, which the test configs did not have.

1. **Read permission on cache files.** Does `Read` on `${CLAUDE_PLUGIN_ROOT}/references/<file>` prompt in the default permission mode? Experiment: install any marketplace plugin whose skill tells Claude to read a file under `${CLAUDE_PLUGIN_ROOT}`. In a project outside `~/.claude`, run `claude -p "/<plugin>:<skill>" --output-format stream-json --verbose` with no `--dangerously-skip-permissions` and no allow rules. Look at `permission_denials` in the `result` event. Repeat for a skill that runs `sh ${CLAUDE_SKILL_DIR}/scripts/<script>` with and without an `allowed-tools` line.
2. **Bare names in an interactive session.** With kstack and an Upstream plugin both installed from marketplaces and both holding a `grilling` skill, type `/grilling` in an interactive `claude` session. Note which skill the prompt is rewritten to. Swap the install order and repeat.
3. **Bare names through the Skill tool.** In the same setup, run `claude -p "Use the Skill tool with the skill name grilling"` and read the tool result. On 2.1.307 it was `Unknown skill: grilling. Several skills match that name`.
4. **Model choice between same-named skills.** In the same setup, give both skills the same description, run `claude -p "Grill me on my plan"` several times, and count which skill the model calls.
5. **Auto-update outside an interactive terminal.** Set `"autoUpdate": true` on the kstack entry in `extraKnownMarketplaces`. Push a release. Start an Orca chat session, send one message, wait 15 minutes, and check `~/.claude/plugins/installed_plugins.json`. Repeat with a long `claude -p` run and with an interactive `claude` session as the control.
6. **Auto-update from project settings.** The same test, with `autoUpdate` set only in a project's `.claude/settings.json`. I confirmed only that the flag reaches `known_marketplaces.json`.
7. **`/reload-plugins` in an Orca chat session.** After `claude plugin update`, type `/reload-plugins` into a running Orca chat session and invoke a changed skill. The docs say the command works in sessions without an interactive terminal when typed into the session itself.
8. **Skill-to-skill calls and `permissions.deny`.** Re-run the `caller`, `locked` and `denied` checks from the ticket "bq plugin packaging check" against an installed plugin.
9. **Orca and worktree setup.** Check whether `orca worktree create` initializes git submodules, and whether a repo-defined setup hook can run `claude plugin install kstack@<marketplace> --scope project`. Create a worktree in a test repo with a submodule and read `git submodule status`.
10. **The real private repo, end to end.** The clone step is confirmed. The install is not, because `main` has no `marketplace.json` yet. Once it has one, run `CLAUDE_CONFIG_DIR=<empty dir> claude plugin install kstack --marketplace <owner>/kstack` on a colleague's machine and read the `init` event.
11. **A hosted `marketplace.json` entry with `ref` and `sha`.** I tried the entry pin only through an inline `settings` marketplace. The hosted form is documented and not tried.
12. **A marketplace pinned to a full commit SHA.** Documented for v2.1.324 or later. I tried a tag only.
13. **A workplace with managed settings.** Whether colleagues' machines have `strictKnownMarketplaces`, `strictPluginOnlyCustomization` or `disableSideloadFlags` set. Run `/status` in a session there and read the `Setting sources` line.

## Sources

- [Plugin loading reference][loading]
- [Marketplace reference][mkt-ref]
- [Host and maintain a marketplace][host]
- [Create a marketplace][create-mkt]
- [Publish and distribute a plugin][publish]
- [Install and manage plugins][install]
- [Manage Claude Code plugins for your organization][org]
- [Plugin dependencies][deps]
- [Plugin commands reference][cli-ref]
- [Plugin manifest reference][manifest]
- [Add components to a plugin][components]
- [Create a Claude Code plugin][create]
- [Extend Claude with skills][skills]
- [Settings files and precedence][settings]
- [Settings reference][settings-ref]
- [Environment variables][env]
- [Configure permissions][permissions]
- [Run parallel sessions with worktrees][worktrees]
- The installed CLI: `claude --version` (2.1.331), `claude plugin --help` and the help of `install`, `update`, `marketplace add`, `validate` and `tag`.
- The bq plugin folder, `.claude/skills/bq/`, read from an extract of the project's `main`.
- The ticket "bq plugin packaging check" in the project's tracker.
- `mattpocock/skills`, `backnotprop/pstack` and `addyosmani/agent-skills` on GitHub: `.claude-plugin/` files, root `plugin.json`, tags and README install sections.

[loading]: https://code.claude.com/docs/en/plugins/loading
[mkt-ref]: https://code.claude.com/docs/en/plugins/marketplace-reference
[host]: https://code.claude.com/docs/en/plugins/host-marketplace
[create-mkt]: https://code.claude.com/docs/en/plugins/create-marketplace
[publish]: https://code.claude.com/docs/en/plugins/publish
[install]: https://code.claude.com/docs/en/plugins/install
[org]: https://code.claude.com/docs/en/plugins/org
[deps]: https://code.claude.com/docs/en/plugins/dependencies
[cli-ref]: https://code.claude.com/docs/en/plugins/cli-reference
[manifest]: https://code.claude.com/docs/en/plugins/manifest-reference
[components]: https://code.claude.com/docs/en/plugins/components
[create]: https://code.claude.com/docs/en/plugins/create
[skills]: https://code.claude.com/docs/en/skills
[settings]: https://code.claude.com/docs/en/settings
[settings-ref]: https://code.claude.com/docs/en/settings-reference
[env]: https://code.claude.com/docs/en/env-vars
[permissions]: https://code.claude.com/docs/en/permissions
[worktrees]: https://code.claude.com/docs/en/worktrees
