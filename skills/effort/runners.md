# Runners

How `kstack:effort` starts a child, hears it end, answers its gate and checks it's gone. Read the section for your Runner, and for each Runner that a started comment of an earlier run names.

**Which Runner**: the one the dev names for this run, else the one a Runner line in the dev's `~/.claude/CLAUDE.md` names for `kstack:effort`. With neither, plain `claude -p`, also when Orca is running. That is the Runner for the children you start. A child an earlier run started is checked, waited for and answered by the Runner its newest started comment names, which can differ from yours.

Write every prompt, answer and message to a file outside the repo, such as `${TMPDIR:-/tmp/}kstack-effort-<effort>/`, and pass the file. Ticket and comment text never goes inside a shell command.

**Evidence** is in `.scratch/verify/<ticket>/`, in the Local home, which every worktree shares, so freeing a worktree leaves it where the ticket's comments cite it.

**Free a worktree** only when `git -C <path> status --porcelain` prints nothing: its files would go with it. With anything printed, keep it, and name it with its files in the report.

## Orca

Load the `orchestration` skill first (`orca skills get orchestration`). This session is the coordinator.

- **Start, in the Effort worktree**: `orca orchestration worker-start --environment local --agent claude --worktree current --task-title "<ticket> <title>" --spec-file <prompt file> --json`. `current` is this session's Orca workspace, so run `kstack:effort` from the Effort worktree's own Orca workspace.
- **Start, in a child worktree**: the same, with `--worktree new-child --name <ticket>-<slug> --base-branch origin/<effort branch>`. Orca makes the worktree and names its branch `<gh login>/<name>`: read the path and the branch from `orca orchestration worker-show --dispatch <id> --json` and `git -C <path> branch --show-current`.
- **Start, in an existing worktree**, to resume an interrupted Checkpoint there: the same, with `--worktree path:<path>`.
- **Session**: the receipt's `dispatchId` and `runId`. **To step in**: the worker's tab in Orca, under its worktree.
- **A rerun of `kstack:effort`** is a new coordinator: before anything else, `orca orchestration run-use --id <runId>` from the last started comment, so the live workers' mail comes to this session, then `orca orchestration inbox --run <runId> --limit 50 --full` for a question left unanswered: a "Question" with no reply to it, or an escalation from a worker that isn't gone, with no later message to or from it. `check` shows unread mail only, so it misses one the dead run had already read. When the ticket has an `**Answered**` comment newer than the question, that answer wasn't passed on: pass it.
- **Another orchestrator**: Orca restarts a chat whose process died, so the orchestrator a rerun replaces can come back. `orca agent list --json` lists it: a chat in this worktree, other than you and the workers the started comments name, that's `working` or was coordinating this Effort.
- **Permission mode**: a worker starts the way the dev's Orca setting starts agent tabs, the same as this session when it is an Orca chat too. There is no flag for it.
- **It ends**: Orca wakes you with its `worker_done`. An `escalation` with a `stopReason` is no end by itself: a worker that ended its turn to wait for a background command sends one too. `exited` or `lost` means it's gone. Stopped on a usage limit, stop it with `worker-stop`, and it's gone once that's confirmed. With any other, leave it while it waits on its own work or its own workers (`orca orchestration worker-read --dispatch <id>`); otherwise send it, once, "Carry on, or report why you can't." Stopped again with no report, stop it with `worker-stop`, and it's gone. Between wakes, end your turn.
- **A gate**: the child's `orchestration ask` wakes you with a `question` and its `message_id`. Once the dev answers, `orca orchestration reply --id <message_id> --body-file <file>`. The child resumes in its own session. A blocked escalation takes no reply: answer it with `send --to dispatch:<id>`.
- **Back to the same child**, for a send back: `orca orchestration send --to dispatch:<id> --subject "<ticket> was sent back" --body-file <file> --json`. It reaches a worker that already finished, as a follow-up with a **new dispatch**: the receipt's `dispatchId` is the session its started comment names. The old dispatch reads settled for good, so checking that one calls a live child gone.
- **Gone** is read per worktree, so a follow-up's dispatch can't hide a live child: in `orca orchestration worker-list --run <runId> --json`, every worker but you (your own dispatch, when you are one) whose `workspace` ends in `::<worktree>` has the state `succeeded`, `failed` or `stopped`, or the liveness `exited`, or sent an escalation that says `lost`. A state that never settles, such as `abandoned` or `stop_unknown`, is a Blocked gate of the run's own: only the dev can see whether that agent still runs.
- **A child with no started comment**: `worker-list` names its dispatch and its worktree, whose name starts with the ticket's number. With no started comment on any ticket, `orca orchestration run-list` gives the Run.
- **Free it**, after its merge, or its `parked/<ticket>` branch, is pushed, and only with a clean tree, as Free a worktree says: stop its stack in its worktree, `orca orchestration worker-release --dispatch <id>` with the newest started comment's dispatch, then `orca worktree rm --worktree path:<path> --force`.

## Plain `claude -p`

- **Permission mode**: your own. Read it from your process's command line: `ps -o args= -p "$(ps -o ppid= -p $$)"`. `--permission-mode <mode>` gives it, and `--dangerously-skip-permissions` means `bypassPermissions`. With neither, use the mode your context names, else `default`. The project's `permissions.deny` rules still apply to the child.
- **Plugin folder**: `<root>` is the absolute path of the plugin you were loaded from: the folder two above `kstack:effort`'s base directory, the one that holds `.claude-plugin/`. When your command line has `--plugin-dir`, pass every child `--plugin-dir "<root>"`; the value `ps` prints can be relative or split at a space, so don't reuse it. That flag is written below as `<plugin-dir flag>`. With no `--plugin-dir`, leave it out.
- **Start**: make a session id (`uuidgen | tr A-Z a-z`), then run, through Bash with `run_in_background: true`, so you're re-invoked when it exits, and `timeout: 7200000`, since Bash stops a background command after 30 minutes by default:

  ```sh
  cd <worktree> && CLAUDE_CODE_PRINT_BG_WAIT_CEILING_MS=2700000 claude -p --session-id <uuid> --permission-mode <mode> <plugin-dir flag> "$(cat <prompt file>)" > <log file> 2>&1
  ```

  The variable gives the child's background subagents, such as a full Verify, 45 minutes after its last turn. Without it, `claude -p` stops them after 10, and their work is lost.

  The `<worktree>` is the Effort worktree, or for a child worktree a new one off the Effort branch: `git worktree add --no-track -b <effort branch>--<ticket> ../<repo>-<ticket> origin/<effort branch>`. Before the launch, run `sh "<root>/scripts/index.sh" > /dev/null` from the new worktree, with `<root>` the plugin folder as Plugin folder gives it. It makes the worktree's `.scratch` link, so the child's Evidence lands in the Local home, not in a folder that goes with the worktree.
- **Session**: the uuid. **To step in**: `cd <worktree> && claude --resume <uuid>`, once the child has exited.
- **It ends**: the background command exits, and you're re-invoked. Read its log's last lines beside the tracker.
- **A child an earlier run started**, still live on a rerun: its exit wakes nobody, so wait on it through Bash with `run_in_background: true`: `while pgrep -f -- '[-]-(session-id|resume) <uuid>' >/dev/null; do sleep 30; done`. When that wait hits its timeout, start it again.
- **A gate**: the child posted its question as a ticket comment and exited, leaving the ticket open and assigned. Once the dev answers, resume it in the background the same way, in the same worktree: `CLAUDE_CODE_PRINT_BG_WAIT_CEILING_MS=2700000 claude -p --resume <uuid> --permission-mode <mode> <plugin-dir flag> "$(cat <answer file>)"`.
- **Back to the same child**, for a send back: resume it the same way, with the instruction as the prompt.
- **Gone**: `pgrep -f -- '[-]-(session-id|resume) <uuid>'` prints nothing. The brackets keep the pattern from matching another wait for the same child.
- **A child with no started comment** can't be: the comment comes before the launch.
- **Another orchestrator**: `pgrep -fl 'kstack:effort #?<effort>([^0-9]|$)'` lists a `claude` process other than yours.
- **Free it**, after its merge, or its `parked/<ticket>` branch, is pushed, and only with a clean tree, as Free a worktree says: stop its stack in its worktree, then `git worktree remove <path>`.
