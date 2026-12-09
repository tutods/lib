# Data integrity

## Conditional writes

Read, validate, then write unconditionally is a race: two requests pass the same check and both commit.

```ts
await this.prisma.$transaction(async tx => {
  const { count } = await tx.order.updateMany({
    where: { id, status: expectedStatus },
    data: { status: nextStatus },
  });

  if (count === 0) {
    throw new ConflictException('Order changed since it was read');
  }

  await tx.orderHistory.create({ data: { orderId: id, from: expectedStatus, to: nextStatus } });
});
```

- Apply this to any write that assumes earlier state, including child rows that are only editable while the parent is in a given state.

## No external I/O inside transactions

- No HTTP, email, SMS, queue or object storage calls inside `$transaction`. They hold locks across a round trip, and a rollback cannot undo the side effect.
- Claim work in a short transaction by marking the rows, dispatch outside it, then record each outcome.
- Give claims an expiry so a crashed worker does not strand them, and make the side effect idempotent.

## Uniqueness

- Enforce it with a database constraint. A pre-check alone loses to concurrent requests.
- Pre-check to return a specific, stable error code.
- Also map Prisma `P2002` in a global exception filter, so the race returns a conflict instead of a 500.

## Soft delete

- Every read of a soft-deletable model filters soft-deleted rows, preferably through one shared mechanism.
- A write built on an unfiltered read can revive or repopulate a removed record.

## Writes that must not be lost

- Never `void` or leave un-awaited an audit entry or other required record. Await it so failure surfaces.
- If a write may be lost, say so at the call site and still handle the rejection.

## Cron jobs

- Every instance runs `@Cron`. Claim work with a distributed lock, for example `SELECT ... FOR UPDATE SKIP LOCKED` followed by marking the rows.
- Isolate errors per item so one failure does not abort the batch.
- Bound every query with `take`.
- Set `timeZone` explicitly.
