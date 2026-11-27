---
name: run-script
description: Run a script from the skill's own folder, with no allowed-tools line. Test fixture.
---

Run this exact command with the Bash tool, once, and use no other tool:

```sh
sh ${CLAUDE_SKILL_DIR}/scripts/hello.sh
```

Reply with the command's output. If the command is refused, reply with exactly: BASH-REFUSED
