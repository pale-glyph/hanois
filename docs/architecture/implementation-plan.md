# Solution structure and first implementation slice

Status: initial proposal for discussion.

## Solution structure

- A C# main application hosts the API and domain modules.
- Identity and Access, Planning, Workouts, Nutrition, Health Data and Timeline have explicit boundaries, with domain-owned persistence and ports for infrastructure.
- Standalone worker processes host background consumers: Google Health synchronisation and Timeline projection.
- A SolidJS frontend calls the main API.
- Infrastructure adapters provide PostgreSQL, NATS JetStream, Redis and Google Health integrations where needed. Each domain owns its database; Timeline owns its durable PostgreSQL projection.

The skeleton selects .NET 10 and the project graph in the [overview](overview.md#issue-6-implementation). See [development](../development.md) for locked dependencies and commands.

## Proposed first slice: plan to timeline

Deliver one narrow end-to-end workflow before expanding the product:

1. Identify the current user through the agreed Google authentication approach.
2. Create a private weekly template with a simple planned item and apply it to a week.
3. Persist Planning data in its domain database and publish a change via the transactional outbox and JetStream.
4. Have the standalone Timeline worker rebuild the user's affected daily projection through the main application's domain source API.
5. Show the resulting daily timeline in the SolidJS application.

This slice exercises identity, separate domain databases, asynchronous messaging and the frontend without requiring every V1 feature. Exact item type and scope are open; further specifications remain authoritative and the slice does not claim to complete V1.

## Before implementation

- Confirm the first slice and C# solution layout.
- Choose supported runtime and package versions, and establish local development and test workflows.
- Define the minimal API, source event and document envelopes for the slice.
- Specify how the Timeline worker authenticates to the internal API and how its per-user/day lock is fenced.
- Define reliable outbox delivery, retry and idempotency; verify projection correctness around concurrent changes.
- Define Google OAuth setup for development without committing secrets.

Deployment and ingress configuration are outside V1 product scope; a Kubernetes CronJob is the intended trigger for Google Health sync.
