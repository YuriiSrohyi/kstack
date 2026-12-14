# Axis briefs

The prompts for `code-review`'s three axes. Each subagent sees only what its prompt carries, so paste each section named below in full.

Every brief opens with its axis's **leaf line**:

> You are the <axis> reviewer. Do this review yourself and return your report: don't invoke the `kstack:code-review` skill or spawn further agents.

Every brief locates each ticket or spec it names, as [project-docs.md](../../references/project-docs.md)'s Briefing a subagent says, and carries that section's tracker-call line. Each axis gets the contract's text in full, when step 2 found one: Standards judges its Correctness lens and Stale docs against it.

Every finding in every report carries: its location (`file:line` or the symbol), what's wrong, the evidence (the call chain or hunk that shows it), and the fix. Say "no findings" when there are none: an empty review is a valid outcome.

## Standards

The prompt carries:

- the leaf line;
- the diff command and the commit list;
- the contract from step 2, fetched in full, when step 2 found one;
- the standards sources from step 3, and **The bar**, **Stale docs**, **The smell baseline**, **Structural fixes** and **Lenses** below, pasted in full;
- when the diff has `.ts` or `.tsx` files: "Load the `kstack:typescript-best-practices` skill and review against it too.";
- when the dependency branch applies: **Dependency upgrades** below, with the reference paths from step 3;
- when the diff has a migration or a contract change and Risk doesn't run: "Load the `kstack:deprecation-and-migration` skill and review the migration or contract change against it too.";
- the brief: "Report, per file and hunk: (a) every place the diff breaks a documented standard, citing the file and the rule; (b) every move that lowers the bar; (c) every doc the diff made wrong; (d) any baseline smell, named, with the hunk quoted; (e) any correctness or root-cause problem from the lenses, with the execution path that shows it; (f) for upgrades, each dependency rule broken. A documented standard can be a hard violation; a smell is always a judgement call, and a documented standard overrides the baseline. Skip what tooling enforces. A structural finding names its structural fix. Under 600 words."

### The bar

Watch for the moves that lower the project's quality bar. Raising the bar passes quietly; lowering it is always a finding.

1. **A threshold moved**: a budget lowered, a severity dropped, a check removed from a script, CI or the fast stage.
2. **A test got easier**: `.skip` added (or `.only`, which skips the rest), a test file deleted, assertions pulled out of tests that stayed.
3. **A checker got silenced**: a new `@ts-expect-error`, `@ts-ignore`, lint disable or `as any`. Four switch off a check you rely on: `istanbul ignore` drops code from coverage instead of testing it, `Stryker disable` hides a surviving mutant, `nosemgrep` and `gitleaks:allow` do it for security findings. A new install-script allowlist entry counts here too.
4. **Work left unfinished**: a stub that throws, an empty `catch` turning a failure into silence, a `TODO` standing where the implementation should be.
5. **A new exception**: a new entry in a list of allowed violations nobody discussed.

### Stale docs

Find every doc the diff made wrong: a README, a doc under `docs/`, `CLAUDE.md`, the glossary, a doc comment, a comment above changed code, or a doc that names a file, command, flag, route or text the diff renamed, removed or changed. Grep the docs for each name the diff changed. A doc that's now wrong is a finding; one that's merely incomplete for new behaviour is a finding only when the contract asked for the doc.

### The smell baseline

Fowler code smells (_Refactoring_, ch. 3) that apply even when a repo documents nothing. The repo overrides: where a documented standard endorses something a smell would flag, drop the smell. Each smell is a judgement call ("possible Feature Envy"), never a hard violation.

Each reads _what it is_ → _how to fix_:

- **Mysterious Name**: a function, variable, or type whose name doesn't reveal what it does or holds. → rename it; if no honest name comes, the design's murky.
- **Duplicated Code**: the same logic shape appears in more than one hunk or file in the change. → extract the shared shape, call it from both.
- **Feature Envy**: a method that reaches into another object's data more than its own. → move the method onto the data it envies.
- **Data Clumps**: the same few fields or params keep travelling together (a type wanting to be born). → bundle them into one type, pass that.
- **Primitive Obsession**: a primitive or string standing in for a domain concept that deserves its own type. → give the concept its own small type.
- **Repeated Switches**: the same `switch`/`if`-cascade on the same type recurs across the change. → replace with polymorphism, or one map both sites share.
- **Shotgun Surgery**: one logical change forces scattered edits across many files in the diff. → gather what changes together into one module.
- **Divergent Change**: one file or module is edited for several unrelated reasons. → split so each module changes for one reason.
- **Speculative Generality**: abstraction, parameters, or hooks added for needs the spec doesn't have. → delete it; inline back until a real need shows.
- **Message Chains**: long `a.b().c().d()` navigation the caller shouldn't depend on. → hide the walk behind one method on the first object.
- **Middle Man**: a class or function that mostly just delegates onward. → cut it, call the real target direct.
- **Refused Bequest**: a subclass or implementer that ignores or overrides most of what it inherits. → drop the inheritance, use composition.

### Structural fixes

A structural finding names the move, not only the problem. Prefer the one that removes moving pieces over one that spreads the same complexity around:

- replace a chain of conditionals with a typed model or an explicit dispatcher;
- collapse duplicate branches into one clearer flow;
- separate orchestration from business logic;
- move feature-specific logic out of a shared module into the module that owns the concept;
- reuse the canonical helper instead of a near-duplicate;
- make a type boundary explicit so downstream branching disappears;
- delete a pass-through wrapper;
- extract a helper, or split a large file into focused modules.

### Lenses

**Correctness**: does the code do what the contract says?

- Edge cases: empty inputs, null or undefined, boundary values, concurrent access.
- Error handling: are errors caught, propagated, or silently swallowed?
- Off-by-one, type coercion, integer overflow, string encoding.
- State management: race conditions, stale closures, dangling references.
- Do both the happy path and the sad path work?
- **Idempotency**: what happens if this runs twice, or a previous run crashed halfway? If the answer is "it depends on what state was left behind", a reconciliation step is missing.
- **Concurrency**: when several actors can touch the same state, is access serialized by structure (a transaction, a lock, a unique constraint, one owner), or by a convention that won't hold?

For a potential bug, trace the execution path and show the call chain that reaches it.

**Root causes over symptoms**: is the change fixing the real problem or papering over it? Read the callers, callees and types around the change before judging.

- A guard clause that masks a broken invariant.
- Retry logic that hides a broken contract.
- A type cast that silences a modelling error.
- A workaround: why is it needed? What would a proper fix look like?
- A fix in module A that belongs in module B's contract.
- A comment or convention that says "don't do X" where a type, lint rule or runtime check could make X impossible.

### Dependency upgrades

The diff changes the lockfile or a pin. Read the references from step 3; where the project's dependencies doc and the shared one disagree, the project doc wins. Then:

1. **Changelogs**: for each dependency whose version changed directly, read its changelog or release notes for the range, through `gh` or the package's repo. Name each behaviour change that reaches code this repo calls.
2. **One dependency per change**: each commit bumps one dependency or one release family (packages released together under one version). A commit that bumps two unrelated dependencies is a finding.
3. **Batching**: majors and fix-forward-only upgrades have their own Effort; patches and minors batch together.
4. **The lockfile diff**: read it, not only the manifest. List the transitive packages that changed and flag any new package, a second copy of a version, or a change no direct bump explains.
5. **The guard**: a version younger than the minimum release age is a finding unless it's a security override scoped to that one package, and the PR or ticket says so.

## Spec

The prompt carries:

- the leaf line;
- the diff command and the commit list;
- the contract from step 2, fetched in full (the ticket and its spec);
- the brief: "Report: (a) requirements the spec asked for that are missing or partial; (b) behaviour in the diff that wasn't asked for (scope creep); (c) requirements that look implemented but where the implementation looks wrong. Quote the spec line for each finding. Under 400 words."

## Risk

The prompt carries:

- the leaf line;
- the diff command, and nothing about the commits beyond it: no `git log` messages, no PR body, no summary;
- the contract, fetched in full;
- the risk-list items the diff touches, with the files;
- the skills to load first: "Load the `kstack:security-and-hardening` and `kstack:blast-radius` skills and follow them for this diff.", and, for a migration or a contract change (step 3 of `SKILL.md` defines it), "Load `kstack:deprecation-and-migration` too.";
- the brief: "Find what this diff could break at the boundaries listed, and for deployed code and data. Read the code, not the commit messages. For each finding, give the boundary, the execution path or the case that breaks, and the rung of `blast-radius`'s certainty ladder it reached. Under 400 words."
