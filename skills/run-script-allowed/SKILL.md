---
name: run-script-allowed
description: Run a script from the skill's own folder, with an allowed-tools line. Test fixture.
allowed-tools: Bash(sh ${CLAUDE_SKILL_DIR}/scripts/hello.sh)
---

Run this exact command with the Bash tool, once, and use no other tool:

```sh
sh ${CLAUDE_SKILL_DIR}/scripts/hello.sh
```

Reply with the command's output. If the command is refused, reply with exactly: BASH-REFUSED
