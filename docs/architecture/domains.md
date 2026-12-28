# Domain boundaries

Status: seven domain boundaries are identified. Domains with durable data own their PostgreSQL databases; Infrastructure's persistence needs remain to be established. Detailed ownership and interactions remain to be designed.

| Domain | Responsibilities | Initial ownership |
| --- | --- | --- |
| Infrastructure | Infrastructure capabilities, initially Kubernetes workload authentication. | Workload-authentication configuration and integration; persistence needs are open. |
| Identity and access | Sign-in, users, roles and authorisation of shared-content changes. | Users, identity provider links, roles. |
| Planning | Weekly templates and applied plans, daily timeline, planned activities and completion state. | Plan templates, weekly plans, planned item snapshots, completion state. |
| Workouts | Exercise catalogue, routines, workout sessions, sets and rest settings. | Exercises and versions, routines and exercise snapshots, sessions and recorded sets. |
| Nutrition | Food and meal catalogue, ingredient nutrition, food logging, macro and deficit targets. | Foods and versions, meals and ingredient snapshots, food logs and nutrition targets. |
| Timeline | Event-driven composition and presentation of the daily timeline. | Durable PostgreSQL timeline projection; authoritative records remain in their source domains. |
| Health data | Imported measurements, calorie burn, steps and detected activities; Google Health sync and connection state. | Original provider data and a Hanois representation of imported readings and activities, per-user sync state, and connection metadata. Credential storage approach remains open. |

Health Data retains the original Google Health data alongside its Hanois representation. Source revisions and deletions are reflected in Hanois as specified by the integration behaviour. The exact retained payload, mapping and storage model remain to be designed.

## Cross-domain interactions to design

- Planning copies a versioned meal or routine into a plan; Nutrition and Workouts own the respective source content.
- Logging a planned meal creates a Nutrition record; completing a planned workout creates or completes a Workouts session. Planning reflects completion without owning the underlying records.
- Planning owns planned items and their completion state. The Timeline domain owns an event-driven PostgreSQL projection composed from Planning, Workouts, Nutrition and Health Data; the source domains retain their authoritative records. Timeline should support future sources and must be rebuildable from source-domain data when needed. Event contracts, projection updates, rebuilding, matching and grouping remain to be designed.
- Nutrition and dashboard views need health data such as calorie burn and steps without assuming a cross-database transaction or direct ownership of another domain's database.
- When a sync changes health data, Health Data commits the changes and an outbox event in the same database transaction. Timeline consumes the published event to update its projection; the projection update and recovery strategy remain to be designed.
- Each domain uses its own transaction boundary and outbox when durable messages are needed. Interfaces, integration events, projections and failure handling remain open.

## Questions

- How does Timeline consume events, update and rebuild its PostgreSQL projection, and incorporate additional systems?
- Where do dashboard composition and calorie-target calculations belong?

See [architecture overview](overview.md) and [planning specification](../domains/planning/specification.md).
