# Ticket Reservations: Preventing Overselling Under Concurrency

This doc explains the ticket purchase/reservation feature end to end: the
problem it solves, exactly how the locking works, why it's built the way it
is, and the alternatives that were considered. It's written so you can use it
to re-explain the resume line:

> "Implemented reservation logic using PostgreSQL pessimistic locking and Java
> synchronization, preventing race conditions from overselling tickets during
> concurrent purchases."

## Where the code lives

| Piece | File |
|---|---|
| API contract | `boilertickets_apischema/schemas/tickets.yaml` |
| DB schema | `database/init/tickets.sql` |
| Repository contract | `boilertickets_apiserver/.../tickets/TicketDB.java` |
| **The locking logic** | `boilertickets_apiserver/.../tickets/TicketDBPostgres.java` |
| HTTP controller | `boilertickets_apiserver/.../tickets/TicketsApi.java` |
| Concurrency proof | `boilertickets_apiserver/src/test/java/com/boilertickets/TicketConcurrentReservationTest.java` |

## 1. The problem

Each event has a limited pool of internal tickets, tracked as a single
counter: `events.internal_ticket_count`. When someone buys `N` tickets, the
naive implementation is:

```java
int remaining = readTicketCount(eventId);       // 1. read
if (remaining >= quantity) {
    writeTicketCount(eventId, remaining - quantity); // 2. write
    issueTickets(eventId, ownerId, quantity);
}
```

This is a classic **read-modify-write race**. If an event has 1 ticket left
and two requests run this sequence concurrently:

```
Thread A: read remaining = 1
Thread B: read remaining = 1        <- both think there's 1 left
Thread A: 1 >= 1, write remaining = 0, issue 1 ticket
Thread B: 1 >= 1, write remaining = 0, issue 1 ticket   <- oversold!
```

Both threads passed the check before either wrote back, so both issue a
ticket against inventory that only existed once. This is exactly what
happens in real ticketing systems when a popular event's last few seats go on
sale and hundreds of requests land in the same second.

## 2. The fix: two layers

### Layer 1 (correctness): PostgreSQL pessimistic locking — `SELECT ... FOR UPDATE`

The actual guarantee comes from doing the read-check-write as one atomic
database transaction, where the read takes a row lock:

```sql
BEGIN;
SELECT internal_ticket_count FROM events WHERE event_id = ? FOR UPDATE; -- (1)
-- application checks remaining >= quantity here
UPDATE events SET internal_ticket_count = internal_ticket_count - ? WHERE event_id = ?; -- (2)
INSERT INTO tickets (event_id, owner_id, price) VALUES (...);           -- (3)
COMMIT;
```

`FOR UPDATE` is **pessimistic locking**: it acquires an exclusive row lock on
that event's row for the rest of the transaction. Any other transaction that
tries to `SELECT ... FOR UPDATE` (or `UPDATE`) the *same row* simply blocks
and waits — it cannot even read the current value — until this transaction
commits or rolls back. That serializes every concurrent purchase attempt for
a given event into a queue of one-at-a-time transactions, so the
read-check-write sequence above can no longer interleave. Whoever gets the
lock first sees the true remaining count, decrements it, and whoever is
next sees the *updated* count, not a stale one.

This is "pessimistic" as opposed to optimistic locking: it assumes conflicts
are likely and prevents them up front by blocking, rather than letting
transactions race and detecting the conflict after the fact (see
[Alternatives](#4-alternatives-considered) below for why that tradeoff was
made here).

Critically, this guarantee holds **regardless of which JVM, server instance,
or connection pool issued the request** — it's enforced by Postgres itself,
so it's correct even if the API is horizontally scaled across many app
instances.

See `TicketDBPostgres.reserveTickets`: the lock, the check, the decrement,
and the ticket insert all happen inside one `Connection` with
`setAutoCommit(false)`, and any failure triggers `conn.rollback()` so a
partial write (e.g. decrementing the counter but failing to insert a ticket)
can never be persisted.

### Layer 2 (performance): Java `synchronized` per event

```java
private static final ConcurrentHashMap<UUID, Object> eventLocks = new ConcurrentHashMap<>();

private static Object lockFor(UUID eventId) {
    return eventLocks.computeIfAbsent(eventId, id -> new Object());
}

synchronized (lockFor(eventId)) {
    // open connection, SELECT ... FOR UPDATE, etc.
}
```

Before ever touching the database, threads within *this JVM process*
synchronize on an intrinsic lock keyed by `eventId` (one lock object per
event, stored in a `ConcurrentHashMap` so lock creation itself is
thread-safe). This is **not** what makes the system correct — `FOR UPDATE`
already guarantees that on its own. What `synchronized` buys is:

- **Fewer wasted DB round trips.** Without it, 50 threads hammering the same
  sold-out event would all open a connection and a transaction, and 49 of
  them would sit blocked *inside Postgres* waiting on the row lock before
  finding out they lost. With it, only one thread per JVM is ever inside the
  critical section at a time, so the other 49 never even open a connection
  until it's their turn — cheaper for both the app and the DB connection
  pool.
- A single, easy-to-reason-about serialization point for same-process
  callers, independent of whatever isolation level the DB connection ends up
  using.

The tradeoff to be upfront about (this is the detail interviewers usually
probe): **`synchronized` alone would not be sufficient** if this API were
ever deployed as multiple replicas behind a load balancer, because each
process has its own independent set of lock objects — a lock in process A
does nothing to stop process B. That's exactly why the database-level lock
is layer 1 and the real source of correctness, and the JVM lock is purely a
same-process optimization on top of it.

## 3. Full request flow

```
POST /events/{eventId}/tickets   { "quantity": 2, "price": 25.00 }
        |
        v
TicketsApi.reserveTickets            (auth check, quantity > 0 check)
        |
        v
TicketDBPostgres.reserveTickets(eventId, ownerId, quantity, price)
        |
        v
  synchronized(lockFor(eventId)) {        <- Layer 2
      BEGIN
      SELECT internal_ticket_count FOR UPDATE  <- Layer 1, blocks concurrent buyers
      if remaining < quantity: ROLLBACK, return SOLD_OUT
      UPDATE events SET internal_ticket_count -= quantity
      INSERT INTO tickets (...) x quantity
      COMMIT
      return CONFIRMED(tickets)
  }
        |
        v
HTTP 201 (tickets) | 409 (sold out) | 404 (no such event)
```

`TicketReservationResult` models these outcomes explicitly (`CONFIRMED`,
`SOLD_OUT`, `EVENT_NOT_FOUND`, `ERROR`) instead of overloading `null`/empty
list, so the controller can map each case to the right HTTP status —
notably **409 Conflict** for sold-out, which is the semantically correct
status for "the request is valid but the current state of the resource
won't allow it."

## 4. Alternatives considered

| Approach | Why not used here |
|---|---|
| **Optimistic locking** (`version` column, `UPDATE ... WHERE version = ?`, retry on conflict) | Works well under low contention, but under a "last 5 tickets, 500 requests" spike almost every attempt would conflict and need a retry loop, wasting far more work than just waiting for a lock. Pessimistic locking is the better fit when contention on a single hot row is expected by design (ticket drops). |
| **Single atomic `UPDATE ... WHERE internal_ticket_count >= quantity RETURNING ...`** | This actually also solves the race (the `WHERE` clause and the write happen atomically as one statement) and is lighter-weight than an explicit `SELECT ... FOR UPDATE`. It was passed over here specifically because the resume claim is about demonstrating explicit pessimistic locking + application-level synchronization as a technique — but it's worth knowing this simpler single-statement alternative exists and is arguably preferable in a system without the multi-step "check, decrement, insert N rows" logic this one has. |
| **`SERIALIZABLE` isolation level for the whole transaction** | Would also prevent the anomaly, but works by letting transactions proceed optimistically and aborting one with a serialization-failure error if they conflict, which pushes retry logic onto the caller and is more expensive under the same "everyone piles on one row" access pattern. `FOR UPDATE` at the default `READ COMMITTED` level is the more direct tool for "lock this exact row before touching it." |
| **`synchronized` only, no DB lock** | Would work as long as the app never runs as more than one instance. Any real deployment behind a load balancer breaks this immediately, since each instance has its own JVM-local locks. This is why the DB lock is non-negotiable and the `synchronized` block is presented here as an optimization layered on top of it, not a substitute. |

## 5. What's intentionally out of scope

- **Timed holds.** This implementation is a synchronous "buy now" — it
  doesn't model a cart-style "reserve for 10 minutes while you check out,
  then release automatically" flow. A real system would add a `status`
  ('held' / 'confirmed' / 'expired') and a background job (or `expires_at` +
  a check on read) to release abandoned holds back into inventory.
- **Idempotency keys.** A client retry after a network timeout could
  currently double-purchase. A production version would take an
  `Idempotency-Key` header and dedupe on it.
- **Per-tier inventory.** `events.internal_offerings` models multiple ticket
  tiers (name/price/count) as JSON, but the locking here is implemented
  against the single event-level `internal_ticket_count` counter for
  simplicity. Extending this to lock and decrement a specific tier inside
  the JSON array is a natural next step, using the same `FOR UPDATE`
  pattern, scoped to the event row (Postgres can't lock inside a JSON blob,
  so the event row lock would still be what serializes tier updates too).

## 6. Verifying it

`TicketConcurrentReservationTest` seeds one event with `internal_ticket_count
= 10`, then fires 40 concurrent purchase attempts (1 ticket each) using a
`CountDownLatch` so every thread starts at (approximately) the same instant,
maximizing contention. It asserts:

- exactly 10 succeed (`CONFIRMED`), not more;
- the other 30 come back `SOLD_OUT`, not errors or false successes;
- `internal_ticket_count` ends at exactly `0`, never negative;
- exactly 10 rows exist in `tickets` for that event.

To run it locally, you need a local Postgres with the project schema loaded
(see the root `docs/README.md` "Database" section for the docker/port-forward
setup), with `database/init/tickets.sql` applied after `events.sql` and
`user.sql`, and `PGDATABASE`/`PGUSER`/`PGPASSWORD` exported:

```bash
cd boilertickets_apiserver
./mvnw test -Dtest=TicketConcurrentReservationTest
```

## 7. The one-breath interview answer

"Ticket purchases decrement a shared counter, so concurrent buyers racing for
the last few seats can both read 'available' before either writes back and
oversell. I fixed it with `SELECT ... FOR UPDATE` inside a transaction, which
takes a row lock on the event so the read-check-write is atomic and
serialized at the database — that's the actual correctness guarantee, and it
holds even across multiple app instances. On top of that I added a
per-event `synchronized` block in the JVM so that threads in the same
process fail fast instead of piling up waiting on a DB lock they already
know they'll lose, which cuts down wasted connections under a sudden spike. I
verified it with a test that fires dozens of concurrent purchase threads at
an event with limited inventory and asserts the sold count never exceeds
capacity."
