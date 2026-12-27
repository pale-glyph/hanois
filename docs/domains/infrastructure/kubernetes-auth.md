# Kubernetes authentication service

Status: initial design for review.

## Purpose and boundary

Infrastructure owns a standalone, internal Kubernetes authentication service. It validates Kubernetes workload identities on behalf of the main Hanois API, keeping Kubernetes API access and TokenReview permissions out of the internet-facing API pod. The service authenticates workloads; Hanois still authorises the verified identity for specific operations.

## Validation alternatives

A separate TokenReview wrapper is not required to validate Kubernetes service-account tokens. Two options remain open:

- **Dedicated internal TokenReview service:** the service has restricted Kubernetes API access; the public API delegates validation over an authenticated, protected channel. This checks bound-object validity but introduces another trust boundary, credential handling, runtime dependency and failure mode.
- **Local OIDC token validation:** the API validates projected tokens using trusted issuer metadata and signing keys without TokenReview permissions. Signature, issuer, intended audience and lifetime must be validated, with a trusted approach to key provisioning and rotation. Unlike TokenReview, offline validation cannot detect deletion of a bound Pod or ServiceAccount before token expiry. Discovery or key retrieval may still require network access to an issuer or a separately provisioned trusted key source.

Either approach still requires Hanois to authorise the verified service-account identity for the specific operation. The separate service remains the currently documented proposal, not a final decision.

## Proposed flow (dedicated service)

1. A worker or CronJob uses a projected short-lived ServiceAccount token intended for the Hanois internal API audience.
2. The workload presents its token to the Hanois API when calling a service operation.
3. The API requests authentication from the internal Infrastructure service over an authenticated and protected service-to-service channel. The exact protocol, client authentication and transport remain open.
4. The Infrastructure service calls Kubernetes TokenReview with the expected audience and verifies the response, including the returned audience and authenticated identity. The service account has only the Kubernetes permissions necessary for that operation.
5. The service returns a trusted identity or authentication failure to the API. The API maps the verified identity, including namespace and service account, to Hanois permissions and authorises the requested operation. It does not trust identity headers supplied by external clients.

The API must treat an unavailable or indeterminate authentication service as authentication failure for protected workload operations. Do not log or return bearer tokens. Token rotation, expiry, result caching, policy configuration and service-to-service protection are unresolved.

## Deployment and security boundaries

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
