# Keep or revert

Read when a measurement decides whether a change stays: a perf fix, an index, a tuning change. `benchmark-checklist`'s seven questions vet each number; this decides what the numbers mean for the change.

A fix is a hypothesis until you measure it again.

## Measure it the same way

Measure the result the way you measured the baseline: same command, same conditions, same fixed budget (wall-clock, sample count, or request count). A baseline taken on a cold cache against a result taken on a warm one measures the cache, not your change.

## Change one thing at a time

Three optimizations landed together produce one number, and you cannot attribute it. If they must ship together, measure each on its own first.

## Beat the variance

Compare the gap against run-to-run variance, not only the mean (question 5). A 3% gain inside ±5% variance is not a gain; it is a different sample.

## Decide

| Result against the baseline | Call |
|---|---|
| Past the variance, tests green | **Keep.** Commit with the before and after numbers in the message. |
| Inside the variance (no measurable difference) | **Revert.** |
| Worse | **Revert.** |
| Better, but a test went red | **Revert.** A regression wearing a win's clothing. |
| Inconclusive (`benchmark-checklist`'s Report) | **Revert**, or fix the gap and measure again. |

A neutral result is a revert. Name the limiter first (question 1): it tells you why the change didn't move the number, and what to try instead. The change is already written and throwing it away feels wasteful, so it lands unmeasured, and the codebase gathers complexity that bought nothing. Code you keep, you maintain forever.

**Correctness gates the number.** The suite stays green and the number moves. A change that wins by dropping work the product needed, such as a skipped validation, a cache of something that must be fresh, or a removed `await` that was load-bearing, is a regression.

## Backend notes

- **Indexes.** Read `EXPLAIN ANALYZE` before adding an index: a `Seq Scan` where you expected an index, a `rows=` estimate off by an order of magnitude, and a `Sort` above the scan each call for a different fix. A bad `rows=` estimate means stale statistics, so run `ANALYZE` rather than adding an index. Read the plan again afterwards: an index that didn't change it is a revert, since every index taxes every write.
- **Connection pools.** Keep instances × pool size under the database's connection limit. When every endpoint slows at once and the database shows mostly idle sessions, find what holds the connections; a bigger pool moves the queue into the database, where it's harder to see.
