# Identity and Access: data model

Status: detailed proposal for review. Names, PostgreSQL types and lifecycle choices are not final. Identity owns its PostgreSQL database. References to users in other domains are opaque identifiers, not cross-database foreign keys.

## Scope and boundaries

Identity owns Hanois user accounts, external sign-in identity links, application roles and BFF session state. Google Health data access, provider refresh credentials and sync state belong to Health Data. Kubernetes service-account validation and operator-provisioned workload permission mappings are Infrastructure concerns. Domain content ownership is represented by a Hanois user ID and enforced by the owning domain using the actor's verified identity and role.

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

Proposed invariants: the role is required; disabled accounts cannot establish or use sessions; provider profile changes do not change the Hanois user ID. A single-user initial rollout does not justify a global singleton-user schema.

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

Unique constraint on `(issuer, subject)` prevents one provider identity linking to multiple users. Provider identity is resolved only from successfully validated sign-in claims. Link/unlink and email update policies remain open. Google Health provider credentials are not stored here.

## BFF session

Proposed table: `sessions`, if durable PostgreSQL-backed sessions are selected; storage mechanism remains open.

| Field | Proposed type | Constraints and purpose |
| --- | --- | --- |
| `id` | UUID | Internal session identifier. |
| `user_id` | UUID | Required foreign key to Identity's `users` table. |
| `credential_hash` | binary or text | Unique lookup verifier for the opaque browser session credential; do not persist the raw credential. |
| `created_at` | timestamp with time zone | Session issuance. |
| `expires_at` | timestamp with time zone | Absolute expiry. |
| `last_seen_at` | nullable timestamp with time zone | Optional idle-timeout support; retention/write frequency open. |
| `revoked_at` | nullable timestamp with time zone | Revocation marker if retaining revoked rows; deletion is an alternative. |

The browser receives only an opaque session credential in a secure, HTTP-only cookie with an appropriate SameSite policy; session records are invalid after expiration, revocation or user disablement. Cookie settings, CSRF protections, session duration, idle expiry and logout propagation remain design decisions. Browser cookies must not carry Google Health access or refresh tokens. No personal-health details belong in session state.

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
3. Identity resolves the existing link, or creates the initial user and link under the configured bootstrap policy.
4. An active user receives an application session. Google Health authorisation is a separate flow and does not follow automatically from sign-in.

Bootstrap must be atomic: concurrent first sign-ins cannot create multiple initial administrators. **Open security decision:** how to authorize the initial provider identity before assigning administrator and how unknown identities are rejected after bootstrap. Do not deploy a public first-visitor-wins flow as an assumed solution.

## Indexes and integrity to consider

- Unique `external_identities(issuer, subject)`; index `external_identities(user_id)`.
- Unique session credential verifier; index sessions by user and expiry for revocation and cleanup.
- Enforce user role/status values and required foreign keys within Identity's database.
- Ensure bootstrap checks and creation are protected by a database transaction and appropriate concurrency controls.

## Open decisions

- How is the initial administrator identity securely pre-authorized and recovered?
- What are the explicit account lifecycle and deletion policies, and how are other domains notified?
- Which session store, durations, expiry, cookie and CSRF controls apply?
- Which user profile attributes are needed and how are they updated and retained?
- Can one user link multiple identities or unlink the last identity, and how are additional providers introduced?
- How are signing-in identities and Health Data provider connections associated without implicit access?
- Which Identity events are necessary, if any, and what are their privacy and delivery requirements?

See [Identity specification](specification.md), [service contracts](service-contracts.md), [workload authentication](../infrastructure/kubernetes-auth.md) and [cross-domain data model](../../architecture/data-model.md).
