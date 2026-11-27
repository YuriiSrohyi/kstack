# Idempotency

For an operation that can run more than once: a background job, a retried mutation, a webhook handler, a step that can crash halfway. An **idempotent** operation **converges**: it reaches the same end state however many times it runs and wherever the previous run stopped.

Whether a retry is safe is part of the module's **interface** ([SKILL.md](SKILL.md)): a caller has to know it, so the design states it.

## The test

Ask of every state-changing operation in the design:

1. What happens if it runs twice in a row?
2. What happens if the previous run crashed between any two of its effects?
3. What happens if two runs overlap?

An operation passes when every answer is "it converges to the same end state". "It depends on what the last run left behind" means the operation needs a reconciliation step. The design is done when it gives each operation's answer to all three.

## Converge on the state that exists

Derive each step from the state that exists, not from what the previous run meant to do. Read the current state, compare it to the goal, and apply only the difference. A repeat of such a step finds nothing left to do.

- **Write the target, not the change.** Set `status = 'closed'`, upsert on the natural key, delete what may already be gone. An increment or an append needs a guard.
- **Make the write conditional on the state it expects**, as in `UPDATE … SET status = 'closed' WHERE status = 'open'`. A repeat or an overlapping run changes zero rows, and the count tells it so.
- **Leave only leftovers the next run can judge.** A lock, a temporary file, a half-written record or a claimed job must be recognisable as stale by evidence that holds wherever the previous run could have stopped. Write to a temporary path and rename it into place. Compare artifacts by content, not by creation order.

## Background jobs: delivery is at-least-once

Treat every queue as at-least-once. The queue's acknowledgement and the handler's effect are rarely one transaction, and never when the effect leaves the database. A handler runs again when the worker dies after the effect and before the acknowledgement, when a slow run outlives the job's timeout, and when the same job was enqueued twice. Duplicates are correlated: retries peak while a dependency is degraded, which is when a duplicate costs most.

- **Enqueue with the write.** Enqueue in the transaction of the write that implies the job. When the queue lives in another store, write an outbox row in that transaction and relay it. The job then exists exactly when the write commits.
- **Carry identity, not a snapshot.** The payload names the row, and the handler reads the current state and decides from it. A late or repeated run acts on what is true now.
- **Claim the work in the database.** A scheduler that finds due work marks each row and enqueues its job in one transaction, with the mark as the condition of the next scan. A handler that changes state uses a conditional write.
- **Guard an effect outside the database**, such as an email, a charge or a webhook call. The effect and its record can't be made atomic, so pick the failure the product can take, and write the pick into the design:
  - **At most once**: claim, then act. The claim is a row under a unique constraint, or a conditional update that sets `sent_at`. A crash between the two loses the effect.
  - **At least once**: act, then record. A crash between the two repeats the effect.
  - Where the provider takes an idempotency key, pass one derived from the job's intent. At-least-once is then safe for as long as the provider remembers the key.
- **A deduplicating enqueue is an optimisation.** A deduplication key or a unique job id cuts duplicates and guards nothing, so the handler passes the test without it.

## Retried mutations

A client retries when it can't tell what happened: a timeout, a dropped connection, a double click, a tab reloaded mid-request. Every call has three outcomes: success, failure and **unknown**. A timeout says nothing about whether the effect applied.

- **Idempotent by shape** comes first: a mutation that writes the target, as in Converge on the state that exists.
- **An idempotency key** covers what shape can't: a mutation that creates a new thing on each call, charges or sends.
- **The interface says which.** Every state-changing procedure is idempotent by shape, honours a key, or is documented as unsafe to retry.

## Idempotency keys

Accepting a key is the contract, and honouring it is the implementation. A key the server accepts and handles carelessly is worse than no key, because the client now believes a retry is safe.

**Derive the key from the intent, not the attempt.** It is stable across the retries of one intent and differs between intents. It comes from the client or the event that started the work, never from the layer that retries.

```typescript
crypto.randomUUID()                    // ✗ a new key per attempt: every retry is a new charge
`${userId}:${amount}`                  // ✗ two real $50 charges collapse into one
`${orderId}:${Date.now()}`             // ✗ a timestamp is a new key per attempt too

req.headers['idempotency-key']         // ✓ the client generates it once and reuses it on retry
`charge:v1:${orderId}`                 // ✓ derived from an immutable identifier
```

**Claim atomically.** A check followed by an act is a race, so the unique constraint picks the winner. A store that can't enforce uniqueness in one operation can't back a key.

```typescript
// ✗ two concurrent retries both read "not seen", and both charge
if (!(await db.exists(key))) {
  await chargeCard(amount);
  await db.insert(key);
}

// ✓ the insert is the claim
try {
  await db.insert({ key, state: 'in_progress', requestHash });
} catch (e) {
  if (isUniqueViolation(e)) return replayOrReject(key);
  throw e;
}
const result = await chargeCard(amount);
await db.update({ key, state: 'succeeded', response: result });
```

**Guard the payload.** The same key with a different body is a client bug. Fail it loudly, in place of serving the first response to a second request.

```typescript
if (existing.requestHash !== hash(req.body)) {
  return res.status(422).json({
    error: { code: 'IDEMPOTENCY_KEY_REUSED', message: 'Idempotency key reused with a different payload' },
  });
}
```

**Decide what an in-flight duplicate gets.** The second request often arrives while the first is still running.

| Strategy | Response | Use when |
|---|---|---|
| Reject | `409 Conflict` | The client can retry later. The simplest and safest. |
| Wait | Block for the result, with a bound | The caller needs the result in this call. |
| Return pending | `202` and a status URL | The effect runs long. |

A first attempt that seems stuck keeps its claim: its fate is unknown, which is when a duplicate costs most.

**Record the intent before calling out.** A crash between the call and its response then leaves evidence that something has to resolve, in place of a silently repeated charge.

**Set retention from the longest retry chain**, not from disk cost. A key outlives every path that can deliver the same intent again, including a dead-letter queue replayed a week later and a provider's dispute window.
