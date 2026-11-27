# Probe harness

The scripts that ran the checks for the ticket "Installed plugin in a real session". They expect a test project at `~/kstack-probe/project`, a child worktree at `~/kstack-probe/project-wt`, and a Local home at `~/.kstack/projects/kstack-probe/project/` with a `.scratch` link to it in each checkout.

- `cc <config dir|real> <args>`: runs `claude` without the calling session's Orca and Claude identity.
- `run-case <name> <mode> <settings json|none> <prompt>`: writes the settings to the main checkout's `.claude/settings.local.json`, runs `claude -p` in the child worktree, and prints the result and the permission denials.
- `run-skill <name> <mode> <prompt>`: the same with `stream-json` output. It also prints the loaded plugin path, the hook output and each tool call.
- `watch-update <label> <seconds>`: waits until the installed kstack version changes.
