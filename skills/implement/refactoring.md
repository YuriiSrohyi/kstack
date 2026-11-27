# Refactoring

Read this when the ticket changes structure and keeps behaviour. It replaces `tdd` in step 2 of `kstack:implement`. Taken from pstack's refactoring playbook.

**You own the contract. The structure changes. The behaviour does not.** When the cleanup turns up a missing feature or a real bug, it goes outside the ticket, as the skill's Scope says. The structural change ships first, against the pinned contract. A change of behaviour is a feature, not this ticket.

1. **Pin the behaviour first.** Learn the contract with `kstack:how` over the code in scope: its callers and its tests. Then make sure tests hold that behaviour before any structure moves: the existing tests at the ticket's seams, plus a characterization test, a snapshot or an equivalence harness for each path in scope that no test reaches. Type check and lint are not a pin. Run the pin and see it green on the untouched code. New pin tests are the first commit. **Done when** every path the refactor moves is held by a test that passed on the old structure, and the chat names each path with its test.
2. **Name the target shape**: the module layout, the interface and the call graph you'd build today. The reshape must delete branches, duplicated decisions or invalid states, not add indirection. Code whose shape is already clear and local stays as it is. When the shape is in question, call the Skill tool with `kstack:codebase-design` for the vocabulary. **Done when** the chat holds the target shape in a few lines, with what it deletes.
3. **Subtract before you add.** Delete dead code, collapse one-caller wrappers, drop redundant checks and orphan references, before the new shape goes in. The smallest change that reaches the target shape is the one that ships; a cleanup that only might help gets reverted. **Done when** the subtraction is its own commit, with the pin green, or the chat says `Subtraction: none`, with why.
4. **Reshape in small steps**, each keeping the pin green. Move every caller and delete the old API in the same change: no shims, no re-exports under the old name, no old and new paths side by side. Check each rename with a search across the repo: renames miss uses in strings, docs and comments. **Done when** the reshape commits are in, the pin is green, and a search for each old name finds nothing.
5. **Prove behaviour is unchanged** on the real thing, not "it compiles": the pin's tests, unedited, plus the project's full check. A larger reshape also gets an equivalence check: a script that diffs old and new outputs, or a recorded baseline replayed against the new code. A pin test whose assertion had to change means behaviour changed: revert that step. **Done when** the pin passes with its assertions as they were in step 1.
6. **Clean up**: the follow-on tidying the reshape made possible, such as names, imports and comments that now read wrong. **Done when** it's its own commit, or the chat says `Cleanup: none`, with why.
7. **Keep it only if it lowers reader load.** Read the diff as someone new to the code. If it doesn't make the code easier to follow somewhere, revert it and say so in the report. **Done when** the chat says where the diff lowers reader load.

The commits land in this order: pin, subtraction, reshape, cleanup. Reorder only commits you haven't pushed.

**Report**, which goes into the closing comment under `### Refactor`:

- **Commits**, in order: pin, subtraction, reshape, cleanup, each with its SHAs or `none` and why. Review's fix commits come after, listed as such.
- The structure that changed, the pin and its tests, and the proof that behaviour held.
- Where reader load dropped, and what shipped and what got reverted.
