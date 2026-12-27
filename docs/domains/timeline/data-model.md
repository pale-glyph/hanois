# Timeline: data model

Status: initial working draft. See [cross-domain data model](../../architecture/data-model.md) for common document rules and open questions.

- **Timeline entry:** a derived, user-scoped projection of a planned item, recorded action or imported activity/measurement, identified by its source and source item ID.
- **Activity group:** a projected grouping of related Hanois and Google Health entries; matching rules remain open.
- **Projection metadata:** information needed to apply versioned source events idempotently, including removals.

Timeline owns its PostgreSQL projection; source domains remain authoritative. Event contracts and rebuild details are described in [timeline design](architecture.md).
