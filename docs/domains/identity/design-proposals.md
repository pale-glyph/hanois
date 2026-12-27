# Identity: V1 design proposals

Status: proposals for review; these do not supersede agreed requirements. Open policy decisions are tracked in [open decisions](open-decisions.md).

## Bootstrap and recovery

- Compare the configured bootstrap email with the validated provider's verified email under an explicit, conservative comparison policy. Do not infer account equivalence by stripping dots or plus tags. Treat the provider's issuer and subject as the stable identity after bootstrap.
- Use a database-protected singleton bootstrap state so the no-user check, administrator creation, provider link and bootstrap completion commit atomically. A failed or concurrent attempt must not create another account or leave partial state.
- Fail closed if the bootstrap secret is absent or invalid before bootstrap. After bootstrap, changing it does not modify the existing account.
- Recovery is an explicit operator-controlled procedure that preserves the existing user ID, role and domain data. The precise operator authorization, verification, auditing and identity-relinking procedure must be approved before it is implemented; never silently relink by email.

## BFF sessions

- Generate an unpredictable opaque browser session credential using the platform's established secure primitives. Use a derived verifier as the Redis lookup key; never log or store the raw credential in Redis.
- Store user ID, creation, absolute expiry and last activity in the record. Validate both seven-day inactivity and 30-day absolute expiry on access; set Redis expiry no later than the earlier deadline. Refreshing inactivity must never extend the absolute deadline. Update record and expiry atomically to avoid reviving a signed-out or expired session.
- On each protected request, resolve current account status and role rather than trusting stale privilege claims in a browser cookie. Define a safe invalidation strategy if caching is later introduced.
- Sign-out invalidates the current Redis record and clears its cookie. Redis loss signs the user out. A user-wide revocation mechanism is needed for account recovery or future disablement; its index and atomicity need design.
- Use Secure and HttpOnly cookies and a SameSite policy compatible with the actual OIDC callback. Apply CSRF protection to state-changing requests and constrain cookie scope. Exact cookie policy and cross-origin behaviour need validation against the selected OIDC/BFF library.

## Sign-in attempt and profile

- Keep short-lived authentication attempt state in Redis or an equivalent server-side store. The OIDC integration must use the library's correlation, state, nonce and PKCE protections as applicable; reject expired, mismatched or replayed callbacks. Use an explicit allowlist for return paths and do not log credentials.
- Create/update profile fields from validated claims when present. Proposed fallback: retain the previously stored value when an optional claim is absent; do not erase it silently. The verified email requirement for first bootstrap still applies. Do not use refreshed profile email to switch account ownership.
- Proposed V1 minimisation: store only issuer, subject, display name, email and required lifecycle metadata. Omit optional last-authentication timestamps unless a clear operational need is agreed.

## Identity and Health Data

- Associate an explicit Health Data connection with the signed-in Hanois user ID. Initiating a connection requires the authenticated user and separate provider consent; matching email does not create a connection or link accounts.
- Health Data owns provider credentials and connection lifecycle. Identity sign-out ends the Hanois session but does not revoke the Health Data connection. Handling a connection belonging to a different Google identity remains a product decision.

## Events and scope

- Proposed V1: do not publish speculative Identity events. Add events only when a documented consumer requires durable notification, using the Identity outbox with minimal payload. Authorization remains enforced by the owning domain and current actor context.
- Multi-provider linking, invitation, account deletion/disablement interfaces and cross-domain deletion are deferred. They must not be silently implemented through email-based account linking.

## Verification scenarios

- Simultaneous valid initial logins produce one administrator, one link and no partial bootstrap state; wrong or unverified email cannot bootstrap.
- Changing the bootstrap secret after setup neither transfers the user nor permits another initial administrator.
- A copied, revoked, expired or unknown session credential cannot authenticate; idle refresh never extends the absolute 30-day boundary.
- Sign-out and an overlapping session refresh cannot recreate the signed-out session. Redis loss signs the user out without deleting domain data.
- CSRF attempts, replayed or mismatched OIDC callbacks and unapproved return paths are rejected; the legitimate Google callback works with the chosen cookie policy.
- An absent optional profile claim does not erase existing profile data under the proposed policy; a changed email cannot implicitly relink another account.
- Sign-in alone never connects Google Health; a human and a workload identity cannot impersonate one another.
