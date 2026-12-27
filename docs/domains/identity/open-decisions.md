# Identity and Access: outstanding work

Status: work checklist. Agreed product requirements are in the [specification](specification.md); [design proposals](design-proposals.md) offer concrete starting points and are not decisions.

## V1 decisions and design

- [x] **Bootstrap email comparison:** compare the configured address and verified email case-insensitively without stripping dots or plus-tags. Changing the bootstrap secret must not transfer the existing account.
- [x] **Session storage and expiry:** use an opaque browser credential and derived Redis lookup key; expire after seven days idle or 30 days absolute. Sign-out deletes the record, and concurrent refresh must not recreate it.
- [x] **Session defaults:** documented Redis key/verifier, expiry, atomic refresh and sign-out behaviour in [Redis session and OIDC defaults](session-and-oidc-defaults.md).
- [ ] **Session implementation:** choose and verify atomic refresh and future user-wide revocation mechanisms.
- [x] **BFF and OIDC defaults:** documented cookie, CSRF, code flow, PKCE and callback validation defaults in [Redis session and OIDC defaults](session-and-oidc-defaults.md).
- [ ] **BFF implementation:** choose library versions, callback state and replay handling, durable shared data-protection key storage, and verify callback and proxy behaviour.
- [x] **Profile handling:** retain existing display name or email when a later sign-in omits the corresponding claim.
- [x] **Google Health connection:** the connection must use the same Google identity as sign-in; Health Data owns credentials and consent is separate.
- [ ] **Connection identity verification:** define how verified identity is compared and how mismatches are handled.
- [x] **Identity events:** no Identity integration events in V1.
- [ ] **Finalize contracts and data model:** confirm proposed tables and indexes, exact session representation, error outcomes, concurrency semantics and domain actor context.
- [ ] **Acceptance and verification:** turn the scenarios in [design proposals](design-proposals.md) into testable acceptance criteria and resolve dependencies on session storage and provider configuration.

## Deferred beyond V1

- [ ] Administrator recovery and replacement identity relinking.

- [ ] Invitation and additional-user onboarding.
- [ ] User deletion and disablement interfaces, cross-domain cleanup and shared-content ownership on account removal.
- [ ] Multi-provider account linking and unlinking, including protection against losing the last sign-in method.

These deferred capabilities must not be enabled implicitly through email-based account linking.
