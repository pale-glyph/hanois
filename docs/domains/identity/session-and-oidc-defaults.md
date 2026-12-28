# Identity: Redis session and OIDC defaults

Status: V1 default configuration for review. Use supported, established libraries; implementation must verify behaviour against the chosen versions and Google configuration. These defaults do not change the separate Google Health consent requirement.

## Redis session

- Use a cryptographically random opaque browser credential with at least 256 bits of entropy. Store a one-way SHA-256 digest as the lookup suffix under a namespaced Redis key, for example `hanois:identity:session:<digest>`; never store or log the raw credential. Session data contains the user ID, creation time, absolute expiry and last activity; no provider tokens or health data.
- Absolute expiry is 30 days from creation. Idle expiry is seven days from the latest accepted activity, capped by the absolute expiry. Validate both deadlines on protected requests. Set Redis TTL to the remaining time until the earlier deadline.
- Refresh idle expiry atomically only if the session exists and remains valid. A refresh must neither recreate a deleted session nor extend its absolute expiry. Sign-out deletes the current Redis record and clears the browser cookie. Redis unavailability fails protected requests closed; losing Redis signs users out.
- Resolve the current user status and role server-side when authorising a request; do not rely solely on potentially stale role information in a cookie or cached session. User-wide revocation remains a future lifecycle requirement, not a V1 interface.
- Do not claim durable storage for Redis sessions. Avoid putting credentials, tokens or personal-health content in logs or metrics.

## Browser cookie and CSRF

- Default application session cookie: host-only `__Host-hanois-session`, `Secure`, `HttpOnly`, `Path=/`, no `Domain`, `SameSite=Lax`. It carries only the opaque credential. Its lifetime must not exceed the server's absolute session expiry; Redis remains authoritative for validity.
- Protect state-changing BFF requests with the framework's antiforgery mechanism: issue a request token bound to the browser's session context and require it on unsafe methods. Validate a trusted origin as an additional control where applicable. SameSite alone is not the CSRF defense. State changes must not use GET.
- This default assumes a same-origin BFF and frontend over HTTPS. Trust forwarded scheme/host information only from configured proxies; configure explicit public origin and callback URIs.
- OIDC correlation and nonce cookies are separate from the application session cookie. Let the chosen OIDC handler apply appropriate settings, and test the real callback mode; do not blindly force the session cookie's SameSite policy onto protocol cookies.

## Google OIDC

- Use a supported ASP.NET Core OpenID Connect handler or equivalent established implementation, in authorization-code flow with PKCE using S256. The BFF is a confidential client; provide client ID and secret through deployment secrets, never frontend code or logs.
- Request only `openid`, `profile` and `email` for sign-in. Google Health permissions are requested separately during its connection flow.
- Use the configured trusted Google issuer/discovery and library-managed signing key rotation. Validate the ID token signature, allowed issuer, audience/client ID, expiry and applicable OIDC claims. Validate state, correlation, nonce and PKCE through the handler; reject missing, expired, mismatched or replayed callbacks.
- Default authentication-attempt lifetime: 10 minutes. Attempt state must be protected and bound to the initiating browser and consumed once. The exact implementation may use the handler's protected state and correlation/nonce cookies or a short-lived shared store; verify replay behaviour rather than assuming cookie deletion alone prevents replay.
- Use only an explicitly registered HTTPS callback and an allowlist of local return paths to prevent open redirects. Resolve identity by the verified issuer and subject. For initial bootstrap, a verified email must match the configured secret under the agreed comparison rule.
- No automatic linking by email. Do not expose provider tokens to frontend JavaScript; avoid retaining sign-in tokens after validation unless a documented need arises. Health Data owns separately consented Google Health credentials.
- In a multi-replica deployment, any shared data-protection key material required by the selected handler must be available to all replicas, durable across restarts for its intended lifetime and protected at rest and in access. The storage and rotation mechanism remain to be chosen; ephemeral Redis alone must not be assumed durable.

## Verification scenarios

- A request after seven idle days or 30 total days cannot authenticate; idle refresh cannot extend the absolute deadline.
- A sign-out racing with refresh cannot recreate a session. Redis outage does not grant access.
- Cookies have the intended scope and attributes; unsafe requests without valid antiforgery proof fail.
- Valid Google sign-in succeeds through the configured proxy and callback; invalid state, nonce, PKCE, issuer, audience, signature, expiry and replay fail.
- Missing bootstrap email, unverified email and a mismatching email cannot create the initial account. Concurrent bootstrap yields only one administrator.
- All replicas can validate in-flight sign-in state, including across restarts, under the selected protected key-ring strategy.

## Open implementation choices

- Exact .NET and library versions, shared data-protection key-ring storage and key rotation.
- One-time authentication-attempt storage mechanism and concurrency-safe consumption.
- Session invalidation and atomic refresh implementation, trusted proxy configuration and rate limiting.
- Production cookie and antiforgery settings must be verified end-to-end against Google callback behaviour.

References: [Google OpenID Connect](https://developers.google.com/identity/openid-connect/openid-connect), [ASP.NET Core OIDC](https://learn.microsoft.com/en-us/aspnet/core/security/authentication/configure-oidc-web-authentication), and [ASP.NET Core SameSite](https://learn.microsoft.com/en-us/aspnet/core/security/samesite).
