# Conceptual data model

Status: initial working draft. This describes domain ownership and conceptual relationships, not final database tables or schemas. Each domain owns its own PostgreSQL database; cross-domain identifiers and snapshots are integration data, not cross-database foreign keys.

## Versioned documents

Weekly templates, applied weekly plans, workout routines, meals and timeline data are to be stored as versioned JSON documents. Distinguish a document's schema version from its content revision: schema versions identify structure; revisions track changes to content. PostgreSQL representation, version metadata, update and query patterns remain to be designed. Document versions must support copied snapshots and preserve historical records as specified. Timeline documents are derived projections; source domains remain authoritative. Food and exercise catalogue lists are intended to use tabular data. Workout sessions are JSON documents without retained content revision history, since they change frequently. Active-session saves still use an optimistic concurrency version field; that token does not imply retaining prior document revisions. Queryable metadata and the representation of other entities remain to be determined.

## Identity and Access

- **User:** Hanois account with an identity and role. The first user is an administrator.
- **Identity link:** association between a Hanois user and a sign-in provider identity; Google is the initial provider.

## Planning

- **Weekly template:** a user's reusable arrangement of planned items across a week. A user can maintain multiple templates, each private to its creator.
- **Weekly plan:** a user's plan for a particular week, created from a template and editable independently.
- **Planned item:** an ordered item in a plan or template, with an optional broad timebox and a type such as meal, workout, cardio, sport or measurement. It stores the relevant snapshot when using versioned content.
- **Plan completion:** records a user's confirmation for a planned item, with links to associated records where applicable. A completed planned item can be moved to correct its date; its associated record's date is also corrected.
- **Supplement confirmation:** a single user confirmation for a given day.

The exact relationship between templates, weekly plans and planned item copies remains to be designed.

## Workouts

- **Exercise:** shared catalogue item with versions and creator ownership; it can be archived.
- **Routine:** a private, user-owned, named and ordered workout definition containing copies of exercises, planned sets, reps, optional weights and rest durations.
- **Workout session:** a user's performance of a routine, stored as a JSON document with start and end times, status and recorded exercise order; prior content revisions are not retained. A partial session is retained.
- **Recorded set:** checked-off reps and optional weight. Unchecked sets are not recorded as performed.

The model must allow the same exercise to appear more than once in a routine.

## Nutrition

- **Food:** shared, versioned catalogue item with required energy, protein, carbohydrate and fat values per 100 g or 100 ml; creator or administrator can edit or archive it.
- **Food unit:** a food-specific serving label and its equivalent quantity in grams or millilitres.
- **Meal:** shared, versioned recipe with ingredient snapshots, quantities and number of servings.
- **Food log entry:** a tabular record of a food or meal consumed, with numeric calorie and macro totals in columns and details in a `json_metadata` column. The recorded quantity and snapshot details preserve what was logged; exact metadata fields remain to be designed.
- **Nutrition targets:** a user's daily calorie deficit and target macro composition.

Historical entries retain their values when source foods or meals change. Meal logs default to one serving, adjustable at logging time.

## Health Data

- **Provider connection:** a user's Google Health connection and sync state; credential handling is open.
- **Imported health record:** provider identity, original provider data and Hanois representation for a measurement, steps, calorie burn or activity. Source revisions and deletions are reflected on sync.
- **Sync job:** a per-user job with status, retry and issue state; at most one pending or running job per user.

The exact split between records, daily aggregations and provider-specific data remains open.

## Timeline

- **Timeline entry:** a derived, user-scoped projection of a planned item, recorded action or imported activity/measurement, identified by its source and source item ID.
- **Activity group:** a projected grouping of related Hanois and Google Health entries; matching rules remain open.
- **Projection metadata:** information needed to apply versioned source events idempotently, including removals.

Timeline owns its PostgreSQL projection; source domains remain authoritative. Event contracts and rebuild details are described in [timeline design](timeline.md).

## Cross-domain questions

- Which aggregate boundaries and invariants apply within each domain?
- How are document schema versions and content revisions represented, and which other entities should be documents or tabular records?
- What exact identity and version information travels in copies and integration events?
- How should a planned item refer to multiple related records, corrections and grouped activities?
- How are date, time zone and ordering represented consistently across domains?
- Which account, source and item data should be retained or removed on deletion or revocation?

See [domain boundaries](domains.md) and the product specifications in `docs/specification/`.
