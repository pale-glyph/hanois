# Timeline projection design

Status: proposed design for review.

## Ownership

Timeline owns an event-driven PostgreSQL projection in its own domain database for the daily view. Planning, Workouts, Nutrition and Health Data retain authoritative records. Timeline accepts contributions from future sources through the same integration boundary.

## Integration events

Each contributing domain publishes timeline-relevant integration events using its own transactional outbox. Events carry an event ID, event type and schema version, source domain, source item ID, owning user ID, source item version, occurrence time, and the affected timeline date or dates. Update events contain the current timeline-facing snapshot; removal events identify the item to remove. Fields needed for display and grouping are defined per item type. Private health details are included only where needed for the projection.

## Rebuilding on events

For V1, every relevant event triggers a rebuild of the affected user's daily timeline from current data in the owning domains. The projection and rebuild boundary is one user and one calendar day. If an item moves between days, rebuild both affected days. This includes deletion events. Timeline stores the resulting derived view in its PostgreSQL database; source domains remain authoritative. Each contributing domain exposes a timeline source interface to return its relevant items for a user and calendar day. The standalone Timeline worker calls the main application's API to access these interfaces; it does not directly read the other domains' databases. The contracts should allow domains to move to separate services later. Calendar-day time zone semantics, consistency guarantees and presentation while rebuilding remain open.

Timeline consumes events from JetStream using a durable consumer and acknowledges an event after the corresponding rebuild is successfully committed. Failed rebuilds are retried. Duplicate events may cause additional rebuilds. Automatic activity grouping is part of the projection and never confirms a planned activity by itself.

A delete event causes a fresh rebuild rather than an individual projection deletion. Rebuilds acquire an atomic per-user, per-day PostgreSQL lock before reading source data and hold it until the rebuilt projection is committed, preventing overlapping rebuilds for the same user's day. The lock timeout and maximum rebuild runtime are both 30 seconds for now. A worker abandons generation if it exceeds the limit. Each acquisition has a unique worker-generated ownership token. Before committing the projection, the worker must atomically verify that the token still owns an unexpired lock as part of the same database transaction as the projection write; a standalone check followed by a separate write is insufficient. A worker may release only its own lock. Failure or process loss must allow the lock to expire and the rebuild to be retried. An expired lock must not allow an old worker to overwrite a newer rebuild. Events arriving during a rebuild must still cause a subsequent rebuild. The exact PostgreSQL lock representation, clock semantics, source consistency and recovery protocol remain to be designed.

## Open decisions

- What are the exact event types, timeline-facing fields and schemas for each event family?
- How is the atomic per-user PostgreSQL lock represented and enforced, including its 30-second timeout, maximum runtime and stale-worker fencing?
- What consistency and catch-up protocol for timeline source reads ensures a correct rebuild, including changes and deletions during a rebuild?
- How is a user's calendar day and time zone determined?
- What matching and grouping rules apply to Google Health activities and Hanois records?
- How are projection failures and exhausted retries surfaced? Alert delivery is outside V1 scope.

See [domain boundaries](../../architecture/domains.md) and [architecture overview](../../architecture/overview.md).
