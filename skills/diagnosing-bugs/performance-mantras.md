# Performance mantras

Read when the bug is a slowdown, before the first fix. The baseline and the confirmed hypothesis tell you where the time goes, and the mantras give the order to try fixes in.

Try them in order, cheapest first:

1. **Don't do it.** Stop work whose result nothing uses rather than cheapening it.
2. **Do it, but don't do it again.**
3. **Do it less.**
4. **Do it later.**
5. **Do it when the user isn't waiting.**
6. **Do it concurrently.**
7. **Do it cheaper.**

Take each mantra in turn. Where it fits the hypothesis, make that one change, measure it the same way as the baseline, and vet the number with `kstack:benchmark-checklist`. Each attempt ends in **Keep** or **Revert**, from the checklist's keep-or-revert reference. If a kept fix still falls short of the target, try the next mantra on top of it. Once a fix meets the target, stop: the later mantras stay untried.

Before the first fix, write the walk as the `## Mantra walk` section of `diagnosis.md`, and tell the user it's there: each mantra in order, up to the one you try first, with why each earlier one doesn't fit. The report repeats it, with each attempt's number and its Keep or Revert.
