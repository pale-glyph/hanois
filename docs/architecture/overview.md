# Architecture overview

Status: working draft.

## Direction

Hanois is a C# application with a SolidJS frontend. It follows domain-driven design and hexagonal architecture, with clear boundaries and explicit interfaces between domains. It follows microservice principles without requiring every domain to be deployed as a separate service: domains may run in the same process where appropriate.

The intended deployment environment is Kubernetes. Hosting and ingress configuration are managed separately and remain outside V1 product scope.

## Processes

- **Frontend:** SolidJS application for the Hanois user experience.
- **Application:** C# process exposing application capabilities to the frontend. Its internal domain boundaries and deployment shape remain to be designed.
- **Google Health worker:** separate, queue-driven process responsible for Google Health integration work. Multiple worker instances can run in parallel. Jobs are delivered through NATS JetStream. Job ownership and concurrency controls remain open.

## Persistence and messaging

- One PostgreSQL server hosts a separate database for each domain. Each domain owns its database; the domains and their exact data boundaries remain to be designed.
- NATS JetStream provides durable asynchronous messaging for work including Google Health synchronisation.
- Use a transactional outbox when a database change must reliably trigger a message: persist the change and its outgoing message in the same transaction in the owning domain's database, then publish asynchronously. A single outbox transaction must not be assumed to span separate domain databases.
- Design publishing and consumption to tolerate retries and duplicate delivery. Worker operations must be idempotent or otherwise protect against duplicate effects.
- Exact stream and consumer configuration, ordering, retry, failure handling, and outbox dispatch remain to be specified.

## Architecture principles

- Model domains around the product's language and responsibilities; establish boundaries before making service deployment decisions.
- Keep domain logic independent of transport, persistence and external providers through explicit ports and adapters.
- Treat Google Health as an external integration behind an appropriate boundary.
- Design domain interactions so that in-process execution does not depend on shared internal implementation details.
- Support independent scaling of the Google Health worker while preserving correctness under concurrent and repeated job processing.
- Preserve user and data isolation, versioned copies, and agreed history behaviour across process boundaries.

## Candidate domain boundaries

These are starting points for discussion, not a final bounded-context model:

- Identity and access.
- Planning and daily timeline.
- Workouts and exercise catalogue.
- Nutrition, food catalogue and meals.
- Health data and Google Health integration.

The ownership of shared content, targets and measurements, as well as the relationships between these candidates, remain open.

## Open design questions

- Which bounded contexts and domain ownership boundaries best fit the workflows?
- What data does each domain own, and how are access boundaries enforced across domain databases?
- What are the application-to-worker contracts, scheduling, outbox dispatch, retry, ordering and idempotency requirements?
- How are Google Health credentials and per-user sync jobs managed securely?
- How will domains communicate in-process, and which interactions need durable asynchronous messaging?
- What deployment units, operational observability and failure recovery does V1 require?
- Which C# runtime and frontend/API interaction approach should be used?

See [project scope](../project-scope.md) and the [planning](../specification/planning.md), [workouts](../specification/workouts.md), [nutrition](../specification/nutrition.md) and [Google Health](../specification/google-health.md) specifications.
