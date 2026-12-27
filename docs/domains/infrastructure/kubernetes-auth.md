# Kubernetes workload authentication

Status: agreed V1 approach; implementation details remain open.

## Boundary

The Infrastructure domain defines Kubernetes workload authentication. The main Hanois API validates service-account tokens locally using operator-provisioned public keys. A separate TokenReview service is not part of V1. Human users sign in through the BFF using Google; API keys are out of scope.

## Validation flow

1. Each worker or CronJob uses a projected, short-lived ServiceAccount token with the Hanois internal API audience.
2. The workload sends its token to the API over a protected channel.
3. The API uses an established JWT validation library to verify the token's signature, permitted algorithm, trusted issuer, intended audience and lifetime against a configured signing-key set. Do not derive the trusted issuer or key source from an unverified token.
4. The API maps the verified service-account identity, including namespace and account, to explicitly allowed Hanois operations. Kubernetes RBAC and Hanois authorisation are separate; default deny applies.

Unknown keys, invalid tokens or invalid key configuration fail closed. Never log or return bearer tokens.

## Provisioning and rotation

The cluster operator obtains issuer metadata and signing JWKS from the trusted cluster issuer and provisions the trusted issuer, expected audience and public verification keys to the API in an operator-managed ConfigMap. The internet-facing API does not require a Kubernetes API credential, TokenReview permission or network access to the Kubernetes API for this flow. Public keys are not secret, but their integrity is security-sensitive: restrict who can modify the ConfigMap. It must not contain bearer tokens or private keys.

For signing-key rotation, publish old and new verification keys together before issuing tokens with the new key. Remove retired keys only after previously issued tokens can no longer be valid, allowing for configured clock skew. Mount the ConfigMap as a volume without a subPath mount. V1 must either safely reload changed key material or require a documented rolling restart; that choice is open.

## Accepted trade-off

Local token validation does not immediately detect deletion of a bound Pod or ServiceAccount. An issued token can remain valid until it expires. Operators must keep the verification keys current. A separately secured TokenReview-based service is an alternative for a future need for bound-object checks; it is not required by the V1 design.

## Open questions

- How are issuer, audience, service-account mappings and allowed algorithms configured and tested?
- Should key updates be reloaded or require a rolling restart?
- How are rotated workload tokens read and how is authentication exercised in development?
- What Infrastructure capabilities, if any, require durable state or their own database?

References: [Kubernetes service accounts](https://kubernetes.io/docs/concepts/security/service-accounts/) and [service account administration](https://kubernetes.io/docs/reference/access-authn-authz/service-accounts-admin/).
