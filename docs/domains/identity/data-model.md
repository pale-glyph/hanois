# Identity and Access: data model

Status: detailed proposal for review. Names, PostgreSQL types and lifecycle choices are not final. Identity owns its PostgreSQL database. References to users in other domains are opaque identifiers, not cross-database foreign keys.

## Scope and boundaries

Identity owns Hanois user accounts, external sign-in identity links and application roles in PostgreSQL, and BFF session state in ephemeral Redis. Google Health data access, provider refresh credentials and sync state belong to Health Data. Kubernetes service-account validation and operator-provisioned workload permission mappings are Infrastructure concerns. Domain content ownership is represented by a Hanois user ID and enforced by the owning domain using the actor's verified identity and role.

## Relationship overview

- A **User** has one or more **External identity links** over its lifetime; V1 supports Google as the initial provider.
- A **User** has zero or more active **BFF sessions**.
- A **User** has one application role in the initial proposal.
- An **Authentication attempt** is short-lived and may exist before a session or user is resolved.

The first user becomes an administrator. V1 is used by one person initially but data and authorization must support multiple users; invitations and additional-user onboarding are out of scope.

## User

Proposed table: `users`.

| Field | Proposed type | Constraints and purpose |
| --- | --- | --- |
| `id` | UUID | Primary key; stable opaque Hanois user ID shared with other domains. |
| `role` | constrained text | `administrator` or `user`; domain role, not a provider role. |
| `status` | constrained text | Proposed `active` or `disabled`; lifecycle and reactivation policy open. |
| `display_name` | nullable text | Presentation only; not a unique identity or authorization key. |
| `created_at` | timestamp with time zone | Account creation time. |
| `updated_at` | timestamp with time zone | Last account change. |
| `last_sign_in_at` | nullable timestamp with time zone | Optional operational metadata; privacy and retention need review. |

User deletion and disablement interfaces are out of scope for V1. Proposed invariants: the role is required; disabled accounts cannot establish or use sessions; provider profile changes do not change the Hanois user ID. A single-user initial rollout does not justify a global singleton-user schema.

## External identity link

Proposed table: `external_identities`.

| Field | Proposed type | Constraints and purpose |
| --- | --- | --- |
| `id` | UUID | Primary key. |
| `user_id` | UUID | Required foreign key to Identity's `users` table. |
| `issuer` | text | Validated provider issuer identifier. |
| `subject` | text | Validated provider subject. Together with issuer, uniquely identifies a provider identity. |
| `provider` | text | Provider classification, initially Google; not a replacement for issuer and subject. |
| `email` | nullable text | Optional profile attribute; not the primary identity key and not sufficient for automatic account linking. |
| `email_verified` | nullable boolean | Provider claim if present; not a standalone authorization decision. |
| `created_at` | timestamp with time zone | Link creation time. |
| `last_authenticated_at` | nullable timestamp with time zone | Optional operational metadata. |

Unique constraint on `(issuer, subject)` prevents one provider identity linking to multiple users. Provider identity is resolved only from successfully validated sign-in claims. The V1 profile contains display name and email, refreshed from Google at sign-in. Link/unlink and missing-claim handling remain open. Google Health provider credentials are not stored here.

## BFF session

BFF sessions are stored in Redis as keyed records, not in PostgreSQL. Redis is ephemeral: losing session data signs affected users out and does not delete their user accounts or Health Data connections.

Proposed keyed session record:

| Field | Purpose |
| --- | --- |
| Session key | Opaque lookup identifier or derived verifier; the browser credential must not be stored or logged in plaintext. The exact key design remains open. |
| User ID | Stable Hanois user ID used to resolve the current account and role. |
| Created and expiry times | Session lifecycle: absolute expiry is 30 days; inactivity expiry is seven days, whichever occurs first. |
| Last-seen time | Used to enforce the seven-day inactivity timeout; update strategy remains open. |

The browser receives an opaque session credential in a secure, HTTP-only cookie scoped to the Hanois site with an appropriate SameSite policy. State-changing browser requests are protected against CSRF. Sign-out removes or invalidates the Redis record. Expired sessions and sessions belonging to disabled accounts cannot authorize requests. Exact cookie and CSRF configuration, library selection and Redis expiry implementation remain open. Google Health access or refresh tokens and personal-health details do not belong in session state.

## Authentication attempt

Proposed short-lived server-side record or equivalent protected flow state; its store is undecided. It correlates a sign-in initiation and callback, includes expiry and one-time-use state, and stores any protocol-specific correlation material required by the chosen established OIDC implementation. It must not contain raw user passwords. Replay, expired and mismatched callbacks are rejected. Account linking and redirect allowlisting require explicit design.

## Authorization and ownership

- Human requests resolve to a stable Hanois user and role. Other domains use that actor context when authorizing access.
- Personal templates, routines, plans, sessions, food logs and health records are user-scoped. Supplying a user ID alone never grants access.
- Shared foods, meals and exercises can be edited or archived by their creator or an administrator. The content's owning domain owns and checks creator attribution.
- Service-account identities are distinct from human users. Their validation and capability mapping belong to Infrastructure; a workload's ability to act on behalf of a user is limited to its explicit capability.

## Account creation and sign-in

1. The user begins Google sign-in through the BFF.
2. The callback is validated through the selected OIDC implementation; only verified issuer and subject identify the provider account.
3. Identity resolves the existing link, or creates the initial administrator and link only when the provider's verified email matches the initial administrator email supplied as a Kubernetes Secret to the pod.
4. An active user receives an application session. Google Health authorisation is a separate flow and does not follow automatically from sign-in.

Bootstrap must be atomic: concurrent first sign-ins cannot create multiple initial administrators. Only a validated provider identity with a verified email matching the injected bootstrap email can create the first administrator. Unknown identities after bootstrap are rejected until onboarding is defined. After linking, the account is identified by provider issuer and subject, not email. Changing the secret does not transfer or change the administrator account. Recovery is an explicit operator action rather than a new first-user signup. Exact email comparison and recovery procedure remain to be specified; never log the secret.

## Indexes and integrity to consider

- Unique `external_identities(issuer, subject)`; index `external_identities(user_id)`.
- Define Redis key naming, expiry, session invalidation and user-wide revocation strategy.
- Enforce user role/status values and required foreign keys within Identity's database.
- Ensure bootstrap checks and creation are protected by a database transaction and appropriate concurrency controls.

## Open decisions

- What is the exact operator recovery procedure and email comparison policy?
- For a future release, what are account lifecycle and deletion policies, and how are other domains notified?
- What Redis session key design, expiry implementation, cookie and CSRF controls apply?
- How are missing profile claims handled and profile data retained after account removal?
- Can one user link multiple identities or unlink the last identity, and how are additional providers introduced?
- How are signing-in identities and Health Data provider connections associated without implicit access?
- Which Identity events are necessary, if any, and what are their privacy and delivery requirements?

See [Identity specification](specification.md), [service contracts](service-contracts.md), [workload authentication](../infrastructure/kubernetes-auth.md) and [cross-domain data model](../../architecture/data-model.md).
