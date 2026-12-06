---
name: tdd
description: Test-driven development. Use when the user wants to build features or fix bugs test-first, mentions "red-green-refactor", or wants integration tests.
---

# Test-Driven Development

TDD is the red → green loop. This skill is the reference that makes that loop produce tests worth keeping: what a good test is, where tests go, the anti-patterns, and the steps of the loop. Every section applies on every cycle: consult them before and during the loop, not after.

Before the first test, read the project's testing doc. Find each Project doc by its name, as `${CLAUDE_PLUGIN_ROOT}/references/project-docs.md` says. It gives the layers, the seam each layer tests at, what the project mocks, and how the loop runs one test file and the package's typecheck. Where it and [mocking.md](mocking.md) disagree, the testing doc wins. Run its commands as `${CLAUDE_PLUGIN_ROOT}/references/project-commands.md` says: when the loop's commands are missing or no longer run, that reference's fallback asks the dev, and every commit goes through the project's hooks.

When exploring the codebase, read `GLOSSARY.md` (if it exists) so test names and interface vocabulary match the project's domain language, and respect ADRs in the area you're touching.

## What a good test is

Tests verify behavior through public interfaces, not implementation details. Code can change entirely; tests shouldn't. A good test reads like a specification: "user can checkout with valid cart" tells you exactly what capability exists, and it survives refactors because it doesn't care about internal structure.

See [tests.md](tests.md) for examples and [mocking.md](mocking.md) for mocking guidelines.

## Seams: where tests go

A **seam** is the public boundary you test at: the interface where you observe behavior without reaching inside. Tests live at seams, never against internals. You can't test everything, so agreeing the seams up front is how testing effort lands on the critical paths and complex logic instead of every edge case.

Every seam you test at is one of three kinds:

- **Pre-agreed**: the ticket's `Seams:` line or its parent spec names it.
- **Existing**: tests already call this interface, such as a module's `index.ts` that a test file imports. Reusing it needs no approval, even when the ticket adds a function to it.
- **New**: an interface no test calls yet, such as that of a module the ticket creates, even when the testing doc's layers name its kind. A new seam is a new public interface, so the dev approves it before any test is written there.

When the shape of that interface is itself in question (how deep the module is, where the seam belongs, what the interface should expose), call the Skill tool with "kstack:codebase-design" for the vocabulary. It is the shared source of the module, interface, depth, seam, adapter, leverage and locality terms, and it is a reference to consult, not a session to run.

### A new seam waits for the dev

Propose it: the interface, what it catches and what it misses, and the existing seam you'd use instead with what that one would miss. Then the loop waits for an explicit yes. Once the dev approves, post the seam on the ticket as a comment, so a later session finds it pre-agreed.

Who answers depends on how you were started. Your prompt says when `kstack:effort` started you; otherwise the dev did.

- **By the dev**: ask in this session and wait.
- **Under `kstack:effort`**: the approval is a gate, asked through the Runner. Under Orca it's an `orchestration ask`, which waits for the answer. Under `claude -p` it's a comment on the ticket that starts `**Gate: New seam**`, with the question, then exit; the dev's answer resumes the session.
- **Under `kstack:effort --unattended`**: no one answers, so decide. Pick the seam with `kstack:codebase-design` and post it on the ticket as a comment that starts `**Seam decided unattended**`: the seam, what it catches and misses, and why you picked it. Then carry on, and list it again in the ticket's closing comment under **Seams decided unattended**.

## Anti-patterns

- **Implementation-coupled**: mocks internal collaborators, tests private methods, or verifies through a side channel (querying the database instead of using the interface). The tell: the test breaks when you refactor but behavior hasn't changed.
- **Tautological**: the assertion recomputes the expected value the way the code does (`expect(add(a, b)).toBe(a + b)`, a snapshot derived by hand the same way, a constant asserted equal to itself), so it passes by construction and can never disagree with the code. Expected values must come from an independent source of truth: a known-good literal, a worked example, the spec.
- **Horizontal slicing**: writing all tests first, then all implementation. Bulk tests verify _imagined_ behavior: you test the _shape_ of things rather than user-facing behavior, the tests go insensitive to real changes, and you commit to test structure before understanding the implementation. Work in **vertical slices** instead: one test → one implementation → repeat, each test a **tracer bullet** that responds to what the last cycle taught you.

## The loop

1. **Seams.** In the session, before the first test, list the seams under test, each with what it catches, what it misses and its kind. **Done when** every seam is pre-agreed, existing, approved or decided unattended. Come back to this step whenever a slice reaches for a seam that isn't on the list.
2. **Red.** Write one test, at one seam, for the next slice of behavior. Run its test file alone, bare, and read the full output before writing any code: a `grep`, `tail` or `head` on the output can hide whether it failed, or why. **Done when** it fails for the intended reason: its assertion fails, or the function it calls doesn't exist yet. Any other failure proves nothing yet, so fix the test or its setup and run it again. A test that passes at once pins nothing new: if the behavior already exists, move to the next slice; if not, the test is wrong, so correct it.
3. **Green.** Write only enough code to pass that test. Don't anticipate future tests or add speculative features. When the test and the implementation disagree, change the implementation, unless the ticket says the test is wrong. **Done when** the test file and the package's typecheck both pass.
4. **Next slice.** Back to step 2 with one more slice. **Done when** every behavior the ticket asks for that the seams can catch has a test that went red, then green.
5. **Report**: the seams and their kinds, with any decided unattended; each test with the failure its red run printed; and a **Not done** list: each behavior left untested and each step skipped or done differently, with why. **Done when** each test's red reason is quoted from its run.

**Refactoring is not part of the loop.** It belongs to the review stage (see the `kstack:code-review` skill), not the red → green implementation cycle.

## Fail, never skip

A test that can't reach what it needs, such as a database that isn't running, fails with a message saying what to start. It stays in the run and stays real: keep it out of `.skip`, early returns and fakes standing in for the service. When you write setup that reaches a service, write it to fail that way.

A red run that names a stopped service failed for the wrong reason. Start what it names with the command the testing doc gives, in the background, wait until it's healthy, and run the test again. If the service still won't start, stop the loop and report it blocked, quoting the message.
