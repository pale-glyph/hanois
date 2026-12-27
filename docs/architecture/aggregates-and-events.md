# Aggregate boundaries and Timeline contracts

Status: proposed design for review. Names and storage layouts are not final.

## Aggregate boundaries

An aggregate owns its invariants and is changed through its owning domain. Each aggregate has an opaque stable ID and is scoped to a user or installation as appropriate. A write is atomic within its domain database; references across domains are identifiers and copied data, not foreign keys or distributed transactions.

| Domain | Aggregate | Boundary and responsibility |
| --- | --- | --- |
| Identity | User | Identity links, account and role. |
| Planning | Weekly template | One user's reusable week and ordered planned-item definitions. |
| Planning | Weekly plan | One user's applied week, ordered items, their completion state and copies of referenced content. |
| Planning | Daily supplement confirmation | One user's confirmation for a calendar day. |
| Workouts | Exercise | Shared catalogue exercise, ownership, archive state and versions. |
| Workouts | Routine | One user's ordered routine and exercise snapshots, planned sets and rest settings. |
| Workouts | Workout session | One user's in-progress or finished session, exercise order, checked sets, timing and partial/completed status. |
| Nutrition | Food | Shared food, nutrition values, units, ownership, archive state and versions. |
| Nutrition | Meal | Shared recipe, ingredient snapshots, yield, ownership, archive state and versions. |
| Nutrition | Food log entry | One consumed food or meal, amount and immutable-at-creation nutrition snapshot; explicit corrections remain possible. |
| Nutrition | Nutrition targets | One user's deficit and macro composition settings. |
| Health Data | Provider connection | One user's connection, authorisation status and sync state. Credential representation remains open. |
| Health Data | Sync job | Per-user queued/running work and retry state; at most one active job per user. |
| Health Data | Imported record | Source-identified original payload and Hanois representation. Granularity of aggregated records is open. |
| Timeline | Timeline projection entry | Derived source-scoped item, its version and timeline fields; source domain remains authoritative. |

Aggregate boundaries are provisional; high-frequency workout edits and weekly-plan size need validation. A projection entry is a read-model record, not a claim that Timeline owns the originating domain aggregate.

## Document metadata

Templates, applied plans, routines, meals and timeline data use JSON documents; food and exercise catalogues are tabular. Workout sessions use JSON without retained content revision history, but have an optimistic-concurrency version. Food logs are tabular with numeric totals and JSON metadata.

Proposed document envelope, independent of JSON storage layout:

- Stable document ID and owning user or installation scope.
- Document type and schema version, identifying how to interpret its structure.
- Content revision for versioned definitions. Retain the current revision and retain non-current revisions for 90 days; copies remain self-contained after an older source revision expires.
- Created/updated timestamps and, where appropriate, creator and archive state.
- Source ID and revision on copied content, plus a self-contained snapshot. Copies do not silently update with their source.
- An optimistic-concurrency token for mutable documents where needed. A token prevents stale writes; it is not itself a retained revision history.

Timeline documents are derived, not historical source versions. Their projection revision supports rebuild coordination; retention of historical Timeline documents is not implied. Exact PostgreSQL columns, JSON representation, retention cleanup and migration strategy remain open.

## Timeline integration contract

Each source publishes through its own transactional outbox. A versioned envelope includes event ID, event type and schema version, source domain, source item ID, owning user ID, monotonic source-item version and occurrence time. Events affecting timeline entries include dates needed to handle movement.

| Source | Event family | Timeline-facing payload |
| --- | --- | --- |
| Planning | Item added, updated or removed | Item type, date, order, optional timebox, display summary, completion state and relevant record links. |
| Workouts | Session started, updated or finished | Session ID, routine summary, date, start/end, status and display summary. |
| Nutrition | Food log added, corrected or removed | Log ID, date, food/meal summary, amount and nutrition totals needed for display. |
| Health Data | Measurement or activity added, updated or removed | Provider record ID, type, date/times and display/grouping summary. |

Payloads are proposals; exact fields and privacy needs require review. Update events carry the current timeline-facing snapshot, while removal events carry the source item identity, version and affected date information.

For V1, each relevant event triggers a rebuild of the affected user's daily timeline from current source-domain data; moving an item between days rebuilds both affected days. Timeline commits the rebuilt projection before acknowledging the JetStream message. Duplicate events may trigger additional rebuilds. Rebuilds use an atomic per-user, per-day lock held through projection commit; events received during a rebuild must still result in a subsequent rebuild. Lock recovery and source consistency remain to be designed. Grouping is derived and never confirms planned activity automatically.

## Open decisions

- Are the proposed aggregate boundaries and document envelopes right for V1?
- How are non-current revisions pruned after 90 days, including for archived shared items?
- How do Timeline bootstrap and rebuild safely while events continue and removals occur?
- What are the exact event schemas, stable source-item version semantics and retention policies?
- How are plan completion and associated cross-domain records reconciled on partial failures?
- Which timezone and date semantics apply to planned items, recorded sessions and imported records?

See [data model](data-model.md), [Timeline design](../domains/timeline/architecture.md), and [domain boundaries](domains.md).
