# Kubernetes authentication service

Status: initial design for review.

## Purpose and boundary

The Infrastructure domain defines Kubernetes workload authentication. The recommended V1 approach validates tokens locally in the API using operator-provisioned public keys, without Kubernetes API access. A standalone internal TokenReview service remains an alternative if bound-object validation is required. Hanois authorises verified identities for specific operations.

## Validation alternatives

A separate TokenReview wrapper is not required to validate Kubernetes service-account tokens. Two options remain open:

- **Dedicated internal TokenReview service:** the service has restricted Kubernetes API access; the public API delegates validation over an authenticated, protected channel. This checks bound-object validity but introduces another trust boundary, credential handling, runtime dependency and failure mode.
- **Local OIDC token validation:** the API validates projected tokens using trusted issuer metadata and signing keys without TokenReview permissions. Signature, issuer, intended audience and lifetime must be validated, with a trusted approach to key provisioning and rotation. Unlike TokenReview, offline validation cannot detect deletion of a bound Pod or ServiceAccount before token expiry. Discovery or key retrieval may still require network access to an issuer or a separately provisioned trusted key source.

Either approach still requires Hanois to authorise the verified service-account identity for the specific operation. The dedicated service is an alternative if immediate bound-object validation is required; the provisioned-key design below is the recommended V1 approach.

## Recommended V1: provisioned verification keys

The Hanois API validates projected workload tokens locally using a trusted issuer, Hanois-specific audience and public signing keys supplied in a mounted, operator-managed ConfigMap. The API pod does not need a Kubernetes API credential, TokenReview permission or network access to the Kubernetes API for this flow. The ConfigMap's integrity is security-sensitive: restrict who can modify it. Public signing keys do not need to be secret.

The cluster operator obtains issuer metadata and the signing JWKS from the trusted cluster issuer and provisions them to the ConfigMap through the existing operational workflow. Do not infer a trusted issuer or key URL from an unverified incoming token. The API uses an established JWT validation library to verify signature, allowed algorithm, issuer, audience and token lifetime, then applies the Hanois service-account permission mapping. Token verification establishes identity, not permission.

Key rotation is an operational dependency: publish old and new verification keys together before issuing tokens with the new signing key; remove retired keys only after tokens signed by them can no longer be valid, allowing for configured clock skew. Mount the ConfigMap as a volume without a subPath mount. V1 must either safely reload changed key material or require a documented rolling restart; the choice remains open. Unknown keys or invalid key configuration fail closed, and no token or private key belongs in the ConfigMap.

This approach intentionally accepts that local verification does not immediately detect deletion of a bound pod or ServiceAccount. A token can remain valid until expiry. It also requires the operator to keep the supplied key set current. If those trade-offs are unacceptable, use a separately secured TokenReview-based service instead.

## Proposed flow (dedicated service)

1. A worker or CronJob uses a projected short-lived ServiceAccount token intended for the Hanois internal API audience.
2. The workload presents its token to the Hanois API when calling a service operation.
3. The API requests authentication from the internal Infrastructure service over an authenticated and protected service-to-service channel. The exact protocol, client authentication and transport remain open.
4. The Infrastructure service calls Kubernetes TokenReview with the expected audience and verifies the response, including the returned audience and authenticated identity. The service account has only the Kubernetes permissions necessary for that operation.
5. The service returns a trusted identity or authentication failure to the API. The API maps the verified identity, including namespace and service account, to Hanois permissions and authorises the requested operation. It does not trust identity headers supplied by external clients.

The API must treat an unavailable or indeterminate authentication service as authentication failure for protected workload operations. Do not log or return bearer tokens. Token rotation, expiry, result caching, policy configuration and service-to-service protection are unresolved.

## Dedicated service: deployment and security boundaries

- Only the Infrastructure authentication service needs Kubernetes TokenReview access for this flow; the internet-facing API pod does not receive Kubernetes API credentials or Kubernetes API permissions for workload authentication.
- The service is internal and is not exposed through the public ingress. Restrict access to authorised callers and protect token-bearing traffic. The concrete enforcement mechanism remains to be designed.
- Separate workload identities are used for workers and the scheduler; their Hanois permissions are limited to required operations. Kubernetes RBAC and Hanois authorisation are separate.
- Service accounts authenticate Kubernetes workloads; user sign-in remains the BFF's Google OAuth flow. API keys remain out of scope.

## Open questions

- Which channel authentication and transport protect the API-to-auth-service call, and how is the service exposed only internally?
- How are TokenReview RBAC, audience and identity-to-permission mappings configured and tested?
- What happens during Kubernetes API unavailability, including timeouts and any safe validation caching?
- How are independently rotated tokens read by workers and how is the service exercised in development?
- What Infrastructure services, if any, require durable state or their own database?

References: [Kubernetes service accounts](https://kubernetes.io/docs/concepts/security/service-accounts/) and [service account administration](https://kubernetes.io/docs/reference/access-authn-authz/service-accounts-admin/).
