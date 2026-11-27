---
name: read-ref-allowed-b
description: Read a file from the plugin's own folder, with an allowed-tools line. Test fixture.
allowed-tools: Read(/${CLAUDE_PLUGIN_ROOT}/**)
---

Read the file `${CLAUDE_PLUGIN_ROOT}/references/shared.md` with the Read tool. Use no other tool.

Reply with the marker line the file holds. If the read is refused, reply with exactly: READ-REFUSED
