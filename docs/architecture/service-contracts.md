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

See [identity service contracts](../domains/identity/service-contracts.md).

## Planning API and domain interface

See [planning service contracts](../domains/planning/service-contracts.md).

## Workouts API and domain interface

See [workouts service contracts](../domains/workouts/service-contracts.md).

## Nutrition API and domain interface

See [nutrition service contracts](../domains/nutrition/service-contracts.md).

## Health Data API and worker contracts

See [health-data service contracts](../domains/health-data/service-contracts.md).

## Timeline API and worker contracts

See [timeline service contracts](../domains/timeline/service-contracts.md).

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

See [domain boundaries](domains.md), [aggregate boundaries](aggregates-and-events.md), [timeline design](../domains/timeline/architecture.md) and [project plan](../project-plan.md).
