# Hanois — Agent and contributor instructions

## Project

Hanois is an open-source, self-hosted health data platform. Prioritise user ownership, privacy, data portability and provider independence.

Read [the documentation index](docs/README.md), the relevant domain specification and [architecture overview](docs/architecture/overview.md) before implementing changes. Treat working drafts, proposals and open decisions as such; do not silently turn them into architectural commitments.

## Repository structure

Current repository layout:

| Path | Purpose |
| --- | --- |
| `src/` | Production hosts, web frontend and smoke tests. |
| `src/poc/` | Google Health integration proof of concept, using ASP.NET Core (.NET 10), static browser assets and deployment scripts. Experimental code, not the production architecture. |
| `docs/` | Project scope, milestones and specifications. |
| `docs/architecture/` | Cross-domain architecture, boundaries, contracts, data model and implementation proposals. |
| `docs/domains/` | Domain-specific specifications for Identity, Planning, Workouts, Nutrition, Health Data, Timeline and Infrastructure. |
| `docs/ui/` | Frontend specification and visual/theming guidance. |

The production skeleton comprises a C# application hosting the API and domain modules, standalone C# workers for Google Health synchronisation and Timeline projection, and a SolidJS/TypeScript frontend. For future additions consult [the implementation plan](docs/architecture/implementation-plan.md) before creating new projects. Do not assume that planned components already exist.

Keep project documentation in `docs/` as Markdown. Keep this repository-wide agent instruction file at the root. Update relevant documentation when implementation or agreed decisions change.

## Architecture and general engineering

- Follow domain-driven design and hexagonal architecture. Organise business logic around domain responsibilities, not infrastructure technologies.
- Keep domain logic independent of HTTP, persistence, messaging and external providers. Use explicit ports and adapters and respect domain ownership.
- Prefer direct interfaces for immediate domain interactions and NATS JetStream for durable asynchronous work. Use a transactional outbox when a domain database change must reliably publish a message.
- Preserve domain-owned PostgreSQL databases; do not bypass another domain's ownership boundary. Treat Redis as ephemeral infrastructure.
- Make retryable operations idempotent and handle duplicate delivery, concurrency and partial failure explicitly.
- Prefer small, cohesive modules, descriptive names and simple, composable code. Avoid speculative abstractions, unnecessary interfaces, frameworks and dependencies.
- Keep changes focused; follow existing conventions where they do not conflict with this file. Do not reformat or refactor unrelated code.
- Comments should explain intent, constraints or non-obvious decisions rather than restating the code.
- Validate untrusted input at system boundaries; preserve useful error context without exposing sensitive data.
- Do not introduce new architecture, public contracts or significant dependencies without checking the relevant specifications and documenting the decision.

## C#

- Use idiomatic modern C# supported by the target project's configured SDK and language version.
- Use PascalCase for types, public members and methods; camelCase for parameters and locals; prefix interfaces with `I`. Follow existing conventions for private fields.
- Enable nullable reference types in new projects. Model absence explicitly; avoid null-forgiving operators and unchecked casts.
- Prefer immutable values where practical, records for value-like data, and domain types that enforce invariants. Keep transport DTOs separate from domain models where their responsibilities differ.
- Prefer explicit constructor dependencies and use dependency injection at composition boundaries. Do not use service locators or global mutable state.
- Use `async`/`await` for asynchronous I/O, propagate `CancellationToken`, and avoid blocking on tasks or using fire-and-forget operations without supervision.
- Dispose owned resources correctly; use `using` or `await using` as appropriate. Use structured logging.
- Keep endpoint handlers and infrastructure adapters focused on translation and orchestration; do not place business rules in transport or persistence code.
- Use exceptions for exceptional failures, not routine control flow. Handle expected validation, conflict and not-found outcomes explicitly.
- Format C# with **csharpify** using the repository's configuration when available. Do not substitute a different formatter or impose manual formatting rules that conflict with it.

## TypeScript and SolidJS

- Use TypeScript for new production frontend code, with strict type checking enabled. The existing proof of concept uses plain JavaScript.
- Use PascalCase for types and SolidJS components, camelCase for functions and variables, and descriptive names for files and exports consistent with their package.
- Prefer inference when types are obvious and explicit types at public boundaries. Avoid `any`, unsafe assertions and non-null assertions; use `unknown` plus validation for untrusted data.
- Model distinct states with discriminated unions where helpful. Keep API contracts explicit and validate external data at the boundary.
- Follow SolidJS reactivity: use signals, memos and resources appropriately, preserve reactive reads and avoid unnecessary effects or duplicated derived state. Clean up subscriptions and other side effects.
- Keep components cohesive and accessible. Separate API access, reusable logic and presentation where this improves clarity, without creating unnecessary layers.
- Follow the [UI specification](docs/ui/specification.md) and [visual guide](docs/ui/visual-guide.md), including semantic Tailwind tokens, keyboard operation and responsive layouts.
- Represent loading, missing, stale, disconnected, conflict and error states explicitly. Do not treat missing measurements as zero or silently overwrite user data.
- Format TypeScript, TSX and related frontend files with **Prettier** using the repository's configuration.

## Formatting and verification

- csharpify and Prettier are the formatting authorities for their respective languages. Use checked-in configurations and project scripts once available; do not invent formatter commands or replace tooling when configuration is missing.
- Inspect project manifests and existing scripts for supported build, test, type-check, lint and formatting commands.
- For the current proof of concept, build with `dotnet build src/poc/Hanois.csproj` using the .NET 10 SDK. Refer to its [README](src/poc/README.md) for local development and deployment.
- Run the relevant formatter, build, type checks and tests before completing a code change, when tooling is available. Report checks that were not run or could not pass.
- Add or update tests for changed behaviour, especially domain invariants, authorisation, data isolation, source imports, concurrency, error handling and message retries.
- Prefer deterministic tests with synthetic data. Do not require real provider accounts or shared live infrastructure for unit tests.
- Do not commit generated build output, local configuration, secrets or real health records.

## Security and health data

- Enforce authentication, authorisation and user/data isolation at server-side boundaries; never rely solely on the frontend.
- Apply least privilege to database accounts, workload identities and provider scopes. Keep secrets and OAuth tokens out of source control, client bundles, logs and error responses.
- Preserve measurement source, timestamp, units and provenance. Distinguish original records, normalised values, estimates and other derived data.
- Preserve agreed historical records and versioned snapshots; do not silently replace them.
- Use synthetic or anonymised fixtures, never private health data in examples, tests or screenshots. Do not introduce medical or diagnostic claims outside the agreed scope.
- Prefer self-hostable, documented interfaces and avoid locking core features to a single provider.

## Working on a change

1. Read relevant documentation and inspect the affected code and configuration.
2. Identify agreed constraints and surface any consequential unresolved decisions.
3. Make the smallest complete change that meets the request.
4. Update tests and documentation as appropriate, format and verify.
5. Summarise the changes, checks performed and remaining limitations.

Hanois.slnx contains three independent production hosts under src/ (Api, GoogleHealth and Projection) and one SmokeTests project. Organise API modules by folder and namespace. Keep worker jobs in their respective hosts and the PoC separate. See [development](docs/development.md) for restore, format, build, run and test commands. The skeleton pins CSharpier provisionally because csharpify could not be located. Use dotnet csharpier format src/{Api,GoogleHealth,Projection,SmokeTests} and npm run format in src/web. Run Helm checks for deploy/hanois per [deployment](docs/deployment.md).
