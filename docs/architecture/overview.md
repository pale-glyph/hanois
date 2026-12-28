# Architecture overview

Status: working draft.

## Direction

Hanois is a C# application with a SolidJS frontend. It follows domain-driven design and hexagonal architecture, with clear boundaries and explicit interfaces between domains. It follows microservice principles without requiring every domain to be deployed as a separate service: domains may run in the same process where appropriate.

The intended deployment environment is Kubernetes. Hosting and ingress configuration are managed separately and remain outside V1 product scope.

## Processes

- **Frontend:** SolidJS application for the Hanois user experience.
- **Application:** C# process hosting the API and exposing domain capabilities, including Timeline queries, to the frontend. It validates Kubernetes workload tokens locally using operator-provisioned public keys; see [Kubernetes workload authentication](../domains/infrastructure/kubernetes-auth.md). See the skeleton layout below.
- **Timeline worker:** standalone event-consuming process that maintains the Timeline domain's PostgreSQL projection. Timeline queries are served by the API in the main application process.
- **Sync scheduler:** a Kubernetes CronJob calls an API to queue Google Health sync jobs on the agreed 15-minute schedule.
- **Google Health worker:** separate, queue-driven process responsible for Google Health integration work. Multiple worker instances can run in parallel. The worker is part of the Health Data domain despite running as a separate process. It accesses that domain's PostgreSQL database directly using its own write-capable database user. Jobs are delivered through NATS JetStream. Each user can have at most one pending or running sync job; scheduled and manual duplicate requests are coalesced. If a worker fails during a sync, discard the failed attempt and requeue the user's job for retry, up to a maximum retry count. When retries are exhausted, raise an issue; alert delivery is out of scope. The retry count, issue representation, enforcement and failure detection remain to be designed.

## Persistence and messaging

- One PostgreSQL server hosts a separate database for each domain requiring durable storage, including Timeline. Each domain owns its database; Infrastructure's persistence needs are open.
- NATS JetStream provides durable asynchronous messaging for work including Google Health synchronisation.
- Redis is ephemeral infrastructure available for caching or other non-durable uses; the Timeline projection is stored in PostgreSQL.
- Use a transactional outbox when a database change must reliably trigger a message: persist the change and its outgoing message in the same transaction in the owning domain's database, then publish asynchronously. A single outbox transaction must not be assumed to span separate domain databases.
- Design publishing and consumption to tolerate retries and duplicate delivery. Worker operations must be idempotent or otherwise protect against duplicate effects.
- Exact stream and consumer configuration, ordering, retry, failure handling, and outbox dispatch remain to be specified.

Workers run as standalone processes. The exact deployment and scaling of each worker remain to be designed.

## Domain communication

Domains communicate through direct interfaces for operations requiring an immediate response. Use NATS JetStream for asynchronous work that must survive process restarts. Durable messages triggered by a domain database change use that domain's transactional outbox. Individual contracts, error handling and delivery semantics remain to be designed.

## Architecture principles

- Model domains around the product's language and responsibilities; establish boundaries before making service deployment decisions.
- Keep domain logic independent of transport, persistence and external providers through explicit ports and adapters.
- Treat Google Health as an external integration behind an appropriate boundary.
- Design domain interactions so that in-process execution does not depend on shared internal implementation details.
- Support independent scaling of the Google Health worker while preserving correctness under concurrent and repeated job processing.
- Preserve user and data isolation, versioned copies, and agreed history behaviour across process boundaries.

## Domain boundaries

The agreed domains are:

- Infrastructure.
- Identity and access.
- Planning.
- Timeline (event-driven PostgreSQL projection).
- Workouts and exercise catalogue.
- Nutrition, food catalogue and meals.
- Health data and Google Health integration.

Their detailed ownership and interactions remain to be designed; see [domain boundaries](domains.md).

## Open design questions

- What detailed ownership boundaries best fit the agreed domains?
- What data does each domain own, and how are access boundaries and database permissions enforced across domain databases and processes?
- What are the sync API and application-to-worker contracts, outbox dispatch, retry, ordering and idempotency requirements?
- How is per-user sync uniqueness enforced across queued, running and retried jobs, and how are worker failure and requeueing handled?
- What is the maximum retry count, and how is an exhausted-retry issue represented?
- How are Google Health credentials and per-user sync jobs managed securely?
- Which specific interactions need durable asynchronous messaging, and where else is ephemeral Redis useful?
- What deployment units, operational observability and failure recovery does V1 require?
- Which C# runtime and frontend/API interaction approach should be used?

See [project scope](../project-scope.md) and the [planning](../domains/planning/specification.md), [workouts](../domains/workouts/specification.md), [nutrition](../domains/nutrition/specification.md) and [Google Health](../domains/health-data/specification.md) specifications.

## Issue 6 implementation

Hanois.slnx groups seven independent src/ libraries with no outgoing project references. Api composes all seven. GoogleHealth references HealthData and Infrastructure. Projection references Timeline and Infrastructure. SmokeTests references the three hosts. Keep domain ports in their owning module and wire external adapters at host boundaries. The empty module markers reserve namespaces. The workers currently wait for shutdown. Only GET /api/health is mapped. The SolidJS shell in apps/web uses a same-origin proxy. See [development](../development.md) and [deployment](../deployment.md).
