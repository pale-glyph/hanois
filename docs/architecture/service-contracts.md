# V1 service contracts

Status: proposed contract design for review. Operation names describe capabilities, not final HTTP routes, C# interfaces or event schemas. Requirements already agreed are identified in the linked specifications; unapproved choices remain proposals.

## Boundaries

The SolidJS client accesses application capabilities through a Backend for Frontend (BFF) hosted by the main C# application. Human users authenticate with OAuth using Google as the initial provider; Kubernetes-hosted service callers use Kubernetes service accounts. API keys are out of scope for now. BFF session handling and exact endpoint boundaries remain to be designed. Domain capabilities are exposed through their owning domains. Immediate cross-domain requests use interfaces; durable asynchronous work uses JetStream. Each domain owns its database and transaction boundary. The standalone Google Health worker writes within Health Data's boundary; the standalone Timeline worker reads source data through the main API and writes Timeline's projection database.

## Common contract rules

- User-facing operations derive the acting user from the authenticated session; an arbitrary user ID supplied by a client must not grant access to another user's records.
- Workers and other Kubernetes-hosted service callers use service-account identity with explicit Hanois authorisation appropriate to their purpose. Internal timeline source requests identify the target user and day. Service-account mappings and permissions remain to be designed.
- Commands return a clear success or failure result. Where work is asynchronous, acceptance means queued or coalesced, not completed. User-visible sync status exposes the last successful sync and errors.
- Propose stable identifiers, an operation/correlation ID for tracing, and explicit validation, unauthenticated, forbidden, not-found, conflict and transient-failure outcomes. Transport mapping remains to be designed.
- Mutable versioned definitions and active workout sessions need concurrency checks. A stale workout save must not silently overwrite: the user can explicitly choose overwrite or discard. Retried commands that create records need a defined idempotency strategy.
- There is no cross-domain database transaction. Where an operation spans domains, its contract must define retries, duplicate protection, partial failure and reconciliation rather than reporting a complete outcome prematurely.
- Dates, time-zone semantics, pagination and exact versioning of contracts remain open.

## Kubernetes service identity

Kubernetes-hosted workers use service-account identity. The proposed mechanism is projected, short-lived ServiceAccount tokens with a Hanois-specific audience. The API would validate the token (for example through Kubernetes TokenReview), check its audience, map the verified service account to Hanois permissions, and authorise each operation. Kubernetes RBAC permissions alone do not grant permissions in Hanois. Token rotation, TokenReview access and availability, and development setup require decisions. API keys are out of scope for now.

Reference: [Kubernetes service accounts](https://kubernetes.io/docs/concepts/security/service-accounts/).

## Main application API: identity and access

| Operation | Result / constraint |
| --- | --- |
| Start and complete Google sign-in | Establish a Hanois session; the first user becomes administrator. Health-data authorisation is separate. |
| Get current user / sign out | Return the current account and role, or end its application session. |
| Authorise shared-content changes | Creator or administrator may edit or archive shared foods, meals and exercises. |

Invitation and additional-user onboarding are out of scope for V1; multi-user ownership and isolation remain requirements.

## Planning API and domain interface

| Operation | Result / constraint |
| --- | --- |
| Create, list, read and edit weekly templates | Private to the user; template content is versioned. |
| Apply a template to a week | Creates the user's weekly plan. Existing plans require explicit replacement confirmation; existing food logs and workout records are preserved. |
| Read and edit an applied week | Change, order, add or remove planned items without changing the template or rewriting history. |
| Move a planned item | Move within the week; if completed, correct the associated record date without changing its results. Cross-domain coordination and failure recovery require design. |
| Record a planned-item response | Support meal responses, sport and cardio completion, measurement confirmation and workout completion. Responses must not implicitly log a skipped meal or mark detected activity complete. |
| Record daily supplement confirmation | One daily completion control; individual supplements are out of scope. |
| Read Timeline source items | Internal service contract for a specified user and calendar day; returns current relevant planning entries. |

Creating a food log or completing a workout may span Planning and another domain. Which domain coordinates each operation, idempotency keys, response status and recovery are open decisions.

## Workouts API and domain interface

| Operation | Result / constraint |
| --- | --- |
| List/read exercises; create/edit/archive custom exercises | Shared catalogue; creator/admin editing and archiving. |
| Create, list, read and edit routines | Private ordered routines with exercise snapshots, set targets and rest durations. |
| Start, read and update a session | Initialise from a routine; persist and recover an active session with optimistic concurrency. Session changes do not silently update routine targets. |
| Complete a set; finish or save partial | Record displayed values for checked sets; unchecked sets are not performed. A partial planned workout still counts towards the plan. |
| Read workout history / previous exercise performance | Expose prior recorded sets, including gaps from a partial session. |
| Read Timeline source items | Internal service contract for a specified user and calendar day. |

## Nutrition API and domain interface

| Operation | Result / constraint |
| --- | --- |
| Search/read foods; create/edit/archive custom foods | Shared catalogue; creator/admin controls changes. Calories and macros are required for use. |
| Create, read, list, edit and archive meals | Shared versioned recipes with copied ingredient values and serving yield. |
| Log, correct or remove a food or meal entry | User-owned entry with quantity, numeric totals and metadata snapshot; historical values do not change when source content changes. |
| Read daily totals; read/update targets | Calories and protein, carbohydrate and fat; user-set deficit and macro composition. |
| Read Timeline source items | Internal service contract for a specified user and calendar day. |

Open: ownership and error handling of completing a planned meal and linking the resulting Nutrition log to Planning.

## Health Data API and worker contracts

| Operation | Result / constraint |
| --- | --- |
| Connect, reconnect and read connection status | Separate user consent for Google Health data. Revocation stops sync but preserves previously imported data for now. |
| Request a user sync | Queue or coalesce a user's sync; at most one pending or running sync per user. Expose accepted/coalesced and status. |
| Request scheduled syncs | Kubernetes CronJob calls an internal API every 15 minutes; API queues eligible users. Authentication, batching and response details remain open. |
| Process sync job | Standalone worker reads provider data and writes Health Data's database with its own write-capable user. Reflect source revisions and deletions; retain source and Hanois representations. |
| Report/retry failure | Requeue failed attempts up to a maximum; raise an issue after exhaustion. Alert delivery is out of scope. Retry policy and issue representation remain open. |
| Read measurements, burn, steps and activity | User-scoped reads; expose data freshness and fallback step goal where applicable. |
| Read Timeline source items | Internal service contract for a specified user and calendar day. |

Job identity, duplicate delivery, recovery after worker failure, credential storage and per-user uniqueness enforcement require detailed design.

## Timeline API and worker contracts

| Operation | Result / constraint |
| --- | --- |
| Read daily timeline | Return the user's persisted day projection with planned, recorded and imported items; grouping does not automatically confirm completion. |
| Read domain source items | Timeline worker calls each domain's main-API source interface for the relevant user and day. Exact request, response, paging and consistency semantics are open. |
| Consume a relevant domain event | Trigger a rebuild for the affected user/day; moving an item requires rebuilding both days. |
| Rebuild and commit | Acquire an atomic PostgreSQL lock for user/day; use a unique ownership token, 30-second timeout and maximum runtime. Atomically validate current ownership and commit the projection; release only the owned lock. |
| Acknowledge event | Acknowledge only after the relevant rebuilds commit. Failure is retried; events received during a rebuild must still cause a subsequent rebuild. |

## Integration events and source snapshots

Publishing domains commit changes and outbox messages in their own database transaction. Timeline-relevant event families cover planned item changes; workout session lifecycle; food log changes; and imported measurements and activities. Proposed event envelopes include a stable event ID, event and schema version, source domain and item ID, user ID, monotonic source-item version, occurrence time, affected dates and timeline-facing snapshot for updates. Removal events carry identity, version and affected dates. Multiple deliveries are possible; handlers must tolerate retries and duplicates.

The event snapshot does not replace authoritative source reads during a V1 full-day rebuild. Exact event schemas and source-specific fields are open.

## Milestone 1: minimal contract chain

1. Sign in and create a private weekly template containing a sport session.
2. Apply the template and persist the user's planned item.
3. Commit the Planning change and outbox event atomically; publish to JetStream.
4. Timeline worker consumes the event, reads the relevant day's source items via the API and commits the rebuilt projection under the day lock.
5. The frontend reads the daily projection from the main API.

The source read and lock contracts, event envelope, authentication, and failure/retry behaviour must be specified before this is implementable. This is a proposed first slice, not an implementation claim.

## Decisions still needed

- API transport and endpoint design; BFF session handling, public/internal boundaries and Kubernetes service-account authorisation.
- Command idempotency and recovery for cross-domain completion, moves and plan replacement.
- Source-read consistency and rebuild race handling, especially changes arriving during a rebuild.
- Actual event names, schemas, subject naming, versioning and payload minimisation.
- Document revisions, metadata, schema evolution and optimistic-concurrency protocol.
- Google Health API access, data coverage and deletion detection; retry limits and issue model.
- Timeline activity-matching rules, user/day time zone handling and incomplete-source presentation.

See [domain boundaries](domains.md), [aggregate boundaries](aggregates-and-events.md), [timeline design](timeline.md) and [project plan](../project-plan.md).
