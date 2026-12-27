# Timeline projection design

Status: proposed design for review.

## Ownership

Timeline owns an event-driven PostgreSQL projection in its own domain database for the daily view. Planning, Workouts, Nutrition and Health Data retain authoritative records. Timeline accepts contributions from future sources through the same integration boundary.

## Integration events

Each contributing domain publishes timeline-relevant integration events using its own transactional outbox. Events carry an event ID, event type and schema version, source domain, source item ID, owning user ID, source item version, occurrence time, and the affected timeline date or dates. Update events contain the current timeline-facing snapshot; removal events identify the item to remove. Fields needed for display and grouping are defined per item type. Private health details are included only where needed for the projection.

Timeline identifies entries by source domain and source item ID, scoped to the user. It applies updates idempotently and ignores older item versions. A date change removes the previous day's entry and updates the new day. Removal must retain enough version information to prevent an older event resurrecting an entry. Automatic grouping is a Timeline projection concern and does not itself confirm planned activity completion.

## Initial event families

| Source domain | Timeline-relevant events |
| --- | --- |
| Planning | Planned item added, changed or removed. |
| Workouts | Workout session started, updated or finished. |
| Nutrition | Food or meal logged, corrected or removed. |
| Health Data | Measurement or activity imported, changed or removed. |

Update events carry the timeline-facing snapshot, so Timeline need not call the source domain for every update. Exact event types, fields and schemas remain to be designed. Removal events identify the item and carry the version needed for safe processing.

## Consumption and delivery

Timeline consumes events from JetStream with a durable consumer. Apply the projection changes, item versions and any processed-event markers in a single PostgreSQL transaction. Acknowledge an event only after the transaction commits. Delivery may be repeated; a failure is retried according to the consumer policy. Event versions, per-item version checks and idempotent application protect against duplicates and out-of-order events. Retry limits, failure visibility and grouping rules remain to be specified.

## Rebuilding the projection

The PostgreSQL projection is durable, but source domains remain authoritative. Rebuild the projection from source-domain snapshots, not by assuming JetStream retains all events forever. Each source domain exposes a paginated way to enumerate its current timeline-relevant items for a user and date range, including source item versions. The scope and scheduling of rebuilds remain open; normal event consumption can continue.

To avoid a snapshot racing with incoming changes, apply both snapshots and events with the same per-item version checks. A rebuild must not replace a whole day blindly: merge individual items, and account for deletions via versioned removal information or a replay/catch-up barrier. A specific rebuild protocol and source consistency guarantees must be chosen before implementation. If reconstruction is incomplete, do not present a partially rebuilt view as complete.

## Open decisions

- What are the exact event types, timeline-facing fields and schemas for each event family?
- How are removal versions retained long enough to protect against delayed events and rebuild races?
- What exact snapshot, catch-up and readiness protocol ensures a correct rebuild, including deleted items?
- What date ranges and user data are rebuilt eagerly or on demand?
- What matching and grouping rules apply to Google Health activities and Hanois records?
- How are projection failures and exhausted retries surfaced? Alert delivery is outside V1 scope.

See [domain boundaries](domains.md) and [architecture overview](overview.md).
