# Domain boundaries

Status: the five domain boundaries are agreed. Each domain owns its PostgreSQL database. Detailed ownership and interactions remain to be designed.

| Domain | Responsibilities | Initial ownership |
| --- | --- | --- |
| Identity and access | Sign-in, users, roles and authorisation of shared-content changes. | Users, identity provider links, roles. |
| Planning | Weekly templates and applied plans, daily timeline, planned activities and completion state. | Plan templates, weekly plans, planned item snapshots, completion state. |
| Workouts | Exercise catalogue, routines, workout sessions, sets and rest settings. | Exercises and versions, routines and exercise snapshots, sessions and recorded sets. |
| Nutrition | Food and meal catalogue, ingredient nutrition, food logging, macro and deficit targets. | Foods and versions, meals and ingredient snapshots, food logs and nutrition targets. |
| Health data | Imported measurements, calorie burn, steps and detected activities; Google Health sync and connection state. | Imported readings and activity records, per-user sync state, connection metadata. Credential storage approach remains open. |

## Cross-domain interactions to design

- Planning copies a versioned meal or routine into a plan; Nutrition and Workouts own the respective source content.
- Logging a planned meal creates a Nutrition record; completing a planned workout creates or completes a Workouts session. Planning reflects completion without owning the underlying records.
- Planning presents a timeline that can include Health data activities. Matching and grouping Hanois and Google Health activities remain to be designed.
- Nutrition and dashboard views need health data such as calorie burn and steps without assuming a cross-database transaction or direct ownership of another domain's database.
- Each domain uses its own transaction boundary and outbox when durable messages are needed. Interfaces, integration events, projections and failure handling remain open.

## Questions

- Does Planning own the daily timeline as a persisted model, a composed view, or a mixture?
- Where do dashboard composition and calorie-target calculations belong?

See [architecture overview](overview.md) and [planning specification](../specification/planning.md).
