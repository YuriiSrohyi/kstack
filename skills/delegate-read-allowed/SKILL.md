---
name: delegate-read-allowed
description: Hand a path in the plugin's own folder to a subagent, with an allowed-tools line. Test fixture.
allowed-tools: Read, Agent
---

Start one subagent with the Agent tool, type `general-purpose`, in the foreground. Give it this prompt, word for word:

> Read the file `${CLAUDE_PLUGIN_ROOT}/references/shared.md` with the Read tool. Use no other tool. Return three lines. Line 1: the marker line the file holds, or READ-REFUSED if the read was refused. Line 2: every piece of text in your context that contains `KSTACK-SUBAGENT-HOOK`, or NONE. Line 3: every piece of text in your context that contains `KSTACK-SESSION-HOOK`, or NONE.

Reply with the subagent's three lines, unchanged.
