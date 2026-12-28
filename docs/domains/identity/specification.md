# Identity and Access: V1 specification

Status: working draft. Agreed requirements and proposed details are distinguished below.

## Responsibilities

Identity manages Hanois users, human sign-in, application sessions and roles. It supplies a verified actor identity and role to application operations. Owning domains enforce personal data ownership and creator/admin controls. Google Health authorisation and credentials belong to Health Data; Kubernetes workload identity belongs to Infrastructure.

## Agreed V1 behaviour

- Google is the initial sign-in provider. The SolidJS application uses a BFF in the main application process.
- The initial administrator's email is provided to the pod as a Kubernetes Secret. A validated Google identity with a verified matching email can create the first administrator; the bootstrap operation must be atomic. V1 is intended for one user in practice, but the platform must support multiple users with isolated personal data. Invitations and additional-user onboarding are deferred.
- The V1 user profile contains display name and email, refreshed from Google at sign-in when supplied. If a profile claim is absent, retain its previously stored value. Verified provider issuer and subject remain the account identity.
- Users own their personal plans, templates, routines, sessions, food logs and health data. Shared food, meal and exercise definitions can be edited or archived by their creator or an administrator.
- Signing in to Hanois does not itself authorise Google Health access; the user grants that separately. The Health Data connection must use the same verified Google identity as Hanois sign-in.
- User deletion and disablement interfaces are deferred from V1; future lifecycle and cross-domain effects remain to be designed.
- Identity publishes no integration events in V1.
- Workloads use Kubernetes service-account identity rather than human sessions; API keys are out of scope.

## Proposed sign-in flow

1. The browser requests sign-in through the BFF. The server creates a short-lived, correlated authentication attempt and redirects to Google.
2. The provider returns to the BFF callback. An established OIDC implementation validates the response and required correlation and replay protections.
3. Identity resolves the user using the verified provider issuer and subject. Email and display name are profile attributes rather than account-linking keys.
4. For an existing active account, the BFF establishes an application session. For initial account creation, require the verified provider email to match the email injected as a Kubernetes Secret. Reject unknown identities after bootstrap until onboarding is defined.
5. The browser uses the BFF session for subsequent requests; provider credentials do not need to be exposed to browser code.

Google Health connection remains an explicit separate action. A signed-in user can use Hanois while the Health Data connection is unavailable, subject to other product requirements.

## Proposed session and authorization behaviour

- Requests are associated with the authenticated user rather than trusting client-provided user IDs.
- Session credentials are protected in transit and stored in secure, HTTP-only cookies scoped to the Hanois site with an appropriate SameSite policy. State-changing browser requests must be protected against CSRF. The library and exact configuration remain implementation choices.
- An opaque browser credential maps to a derived Redis lookup key; the raw credential is not stored or logged. Idle refresh must not extend the 30-day absolute limit or recreate a signed-out session.
- Signing out invalidates the Hanois session. It does not automatically disconnect Google Health or delete its data.
- Disabled, expired or revoked sessions cannot access protected operations. Sessions are stored as keyed Redis records and expire after 30 days at most or seven days of inactivity, whichever comes first. Losing Redis sessions signs users out without deleting accounts or Health Data connections.
- Missing/invalid identity is distinguished from an authenticated actor lacking permission. Avoid exposing another user's data through errors.
- Initial administrator provisioning must be safe under concurrent first sign-ins. Compare the configured address and Google's verified email case-insensitively, without stripping dots or plus-tags. The configured secret and verified email gate the initial identity; a publicly reachable first-visitor-wins flow is not used. Once linked, the user is identified by the verified provider issuer and subject. Changing the bootstrap secret later does not transfer or change the existing administrator account. Administrator recovery and replacement identity relinking are out of scope for V1; changing the bootstrap secret does not trigger a new first-user signup.

## Acceptance scenarios

- A configured initial administrator signs in and receives an administrator account; a later sign-in by the same verified provider identity resolves the same user.
- Two concurrent bootstrap attempts do not create two first administrators.
- An unknown identity after bootstrap cannot create a user while onboarding is out of scope.
- A signed-in user cannot access another user's private records merely by supplying their ID.
- A creator or administrator can change an eligible shared definition; another user cannot.
- Signing out invalidates the application session but does not delete or revoke the Google Health connection.
- A workload identity cannot obtain human privileges merely by presenting a Kubernetes token.

## Open decisions

See [Identity open decisions](open-decisions.md).

See [data model](data-model.md), [service contracts](service-contracts.md) and [workload authentication](../infrastructure/kubernetes-auth.md).
