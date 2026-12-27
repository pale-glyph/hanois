# Conceptual data model

Status: initial working draft. This describes domain ownership and conceptual relationships, not final database tables or schemas. Each domain owns its own PostgreSQL database; cross-domain identifiers and snapshots are integration data, not cross-database foreign keys.

## Versioned documents

Weekly templates, applied weekly plans, workout routines, meals and timeline data are to be stored as versioned JSON documents. Distinguish a document's schema version from its content revision: schema versions identify structure; revisions track changes to content. PostgreSQL representation, version metadata, update and query patterns remain to be designed. Document versions must support copied snapshots and preserve historical records as specified. Timeline documents are derived projections; source domains remain authoritative. Food and exercise catalogue lists are intended to use tabular data. Workout sessions are JSON documents without retained content revision history, since they change frequently. Active-session saves still use an optimistic concurrency version field; that token does not imply retaining prior document revisions. Queryable metadata and the representation of other entities remain to be determined.

## Identity and Access

See [Identity and Access data model](../domains/identity/data-model.md).

## Planning

See [Planning data model](../domains/planning/data-model.md).

## Workouts

See [Workouts data model](../domains/workouts/data-model.md).

## Nutrition

See [Nutrition data model](../domains/nutrition/data-model.md).

## Health Data

See [Health Data data model](../domains/health-data/data-model.md).

## Timeline

See [Timeline data model](../domains/timeline/data-model.md).

## Cross-domain questions

- Which aggregate boundaries and invariants apply within each domain?
- How are document schema versions and content revisions represented, and which other entities should be documents or tabular records?
- What exact identity and version information travels in copies and integration events?
- How should a planned item refer to multiple related records, corrections and grouped activities?
- How are date, time zone and ordering represented consistently across domains?
- Which account, source and item data should be retained or removed on deletion or revocation?

See [domain boundaries](domains.md) and the product specifications in `docs/domains/`.
