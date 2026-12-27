# Domain boundaries

Status: the five domain boundaries are agreed. Each domain owns its PostgreSQL database. Detailed ownership and interactions remain to be designed.

| Domain | Responsibilities | Initial ownership |
| --- | --- | --- |
| Identity and access | Sign-in, users, roles and authorisation of shared-content changes. | Users, identity provider links, roles. |
| Planning | Weekly templates and applied plans, daily timeline, planned activities and completion state. | Plan templates, weekly plans, planned item snapshots, completion state. |
| Workouts | Exercise catalogue, routines, workout sessions, sets and rest settings. | Exercises and versions, routines and exercise snapshots, sessions and recorded sets. |
| Nutrition | Food and meal catalogue, ingredient nutrition, food logging, macro and deficit targets. | Foods and versions, meals and ingredient snapshots, food logs and nutrition targets. |
| Health data | Imported measurements, calorie burn, steps and detected activities; Google Health sync and connection state. | Original provider data and a Hanois representation of imported readings and activities, per-user sync state, and connection metadata. Credential storage approach remains open. |

Health Data retains the original Google Health data alongside its Hanois representation. Source revisions and deletions are reflected in Hanois as specified by the integration behaviour. The exact retained payload, mapping and storage model remain to be designed.

## Cross-domain interactions to design

- Planning copies a versioned meal or routine into a plan; Nutrition and Workouts own the respective source content.
- Logging a planned meal creates a Nutrition record; completing a planned workout creates or completes a Workouts session. Planning reflects completion without owning the underlying records.
- Planning owns planned items and their completion state. A composed read view in ephemeral Redis presents the daily timeline using data from Planning, Workouts, Nutrition and Health data without taking ownership of their underlying records. It must be rebuildable from the owning domains if Redis is cleared and should allow entries from additional systems in future. For the initial implementation, relevant domain changes invalidate the affected user's cached timeline, which is rebuilt from owning domains on the next request. The invalidation transport, matching and grouping mechanisms remain to be designed.
- Nutrition and dashboard views need health data such as calorie burn and steps without assuming a cross-database transaction or direct ownership of another domain's database.
- When a sync changes health data, Health Data commits the changes and an outbox event in the same database transaction. The published event invalidates the affected user's timeline cache; the view is rebuilt on the next request.
- Each domain uses its own transaction boundary and outbox when durable messages are needed. Interfaces, integration events, projections and failure handling remain open.

## Questions

- How do other domain changes invalidate timeline entries, and how do additional systems contribute entries?
- Where do dashboard composition and calorie-target calculations belong?

See [architecture overview](overview.md) and [planning specification](../specification/planning.md).
