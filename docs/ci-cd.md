# CI/CD specification

Status: proposed V1 delivery workflow for implementation and review.

## Scope and constraints

- GitHub (`pale-glyph/hanois`) is the public source repository; GitHub Actions already verifies the skeleton.
- AWS Elastic Container Registry (ECR) is the container registry for deployed application images.
- The target is an existing private Kubernetes cluster, not assumed to be EKS. Its API and administration interfaces must remain private.
- Helm remains the application packaging mechanism. The existing local `deploy.sh` and local image-loading workflow must continue to work independently.
- Cluster provisioning, ingress, TLS, PostgreSQL, NATS JetStream, Redis and production secret management are operator responsibilities, not provisioned by application CI.
- The Google Health proof of concept is excluded from the release pipeline.

## Proposed delivery architecture

Use GitHub-hosted runners for verification and image publishing. Use pull-based GitOps for deployment to the private cluster, with Git as the source of desired release state. Flux is the proposed Helm-capable reconciler if there is not already an equivalent operator-managed controller.

The controller runs in the private cluster and needs outbound access to its Git source. Kubernetes nodes need outbound access to ECR and the services required to retrieve images. GitHub Actions needs no kubeconfig, private network connectivity, inbound webhook to the cluster or cluster administrator access.

Keep environment-specific desired state in an operator-controlled private deployment repository. The public application repository contains the reusable Helm chart, workflows and non-sensitive examples. Do not attach a persistent self-hosted runner with private-network access to the public repository. A different delivery mechanism requires review and must preserve the same trust boundary.

```mermaid
flowchart LR
    PR[Branch / pull request] --> CI[GitHub-hosted verification]
    M[Protected main] --> CI
    CI -->|Verified main commit only| P[Build and publish release]
    P --> ECR[(AWS ECR)]
    P --> R[Release manifest]
    R --> Q[Promotion PR in private deployment repo]
    Q -->|Approved / merged| G[Desired state in Git]
    G -->|Outbound pull| F[Private cluster GitOps controller]
    F --> H[Helm release]
    ECR -->|Authenticated image pull| H
```

## Continuous integration

Run on pull requests and pushes; preserve the existing verification coverage in `.github/workflows/verify.yml`.

1. Restore pinned .NET tools and locked NuGet dependencies; run the configured C# formatter check, build and tests.
2. Restore frontend dependencies with `npm ci`; run Prettier checks, TypeScript checks, tests and the production build.
3. Lint and render the Helm chart with the local example and a non-secret ECR/digest configuration fixture. Validate the expected Kubernetes resources, secret references, image references and suspended scheduler.
4. Build all four production container images using the existing Dockerfiles. Test container startup and API/frontend connectivity where practical; do not request genuine provider credentials.
5. Report failure as a failed check. Require successful verification before merging protected `main` and before publishing a release from that exact commit.

Pull requests and non-release branch builds use GitHub-hosted runners with read-only repository access and no AWS, deployment or private-cluster credentials. Do not run untrusted PR content in a privileged `pull_request_target` workflow or reuse untrusted artifacts in a privileged publication job. Pin third-party actions to reviewed commit SHAs and maintain them.

## Image publishing

### Build and publish triggers

- A successful verification of a protected `main` commit triggers the release job. Manual retry of a trusted commit is supported; it must verify the selected source revision, not accept arbitrary untrusted refs.
- The release process builds the production images from that exact commit, using the same Dockerfiles, lockfiles and build parameters as CI. Prefer to reuse the verified image build outputs within the trusted workflow rather than rebuilding for deployment.
- Releasing an older version is promotion of existing artifacts, not rebuilding source. Publishing must not deploy an incomplete release.

### ECR repositories and identity

Proposed repository naming, configurable for the operator's existing ECR namespace:

| Component | ECR repository | Build source |
| --- | --- | --- |
| API | `hanois/api` | `src/Dockerfile`, PROJECT=Api |
| Web | `hanois/web` | `src/web/Dockerfile` |
| Google Health worker | `hanois/googlehealth` | `src/Dockerfile`, PROJECT=GoogleHealth |
| Timeline worker | `hanois/projection` | `src/Dockerfile`, PROJECT=Projection |

The suspended sync scheduler references the same Google Health worker image; it has no separate image.

Authenticate the GitHub-hosted publishing job to AWS using GitHub Actions OIDC and a dedicated short-lived IAM role. The trust policy must constrain the actual GitHub subject claim to the intended repository and protected branch or protected release environment and the expected STS audience. Grant only ECR authentication and the repository-specific actions required for publishing and retrieving image metadata. No static AWS publishing keys, wildcard access to unrelated repositories, repository administration, image deletion or cluster permissions. ECR repositories and the IAM/OIDC trust are provisioned separately by the operator.

AWS account, region, role ARN and repository prefix are environment configuration. The public repository must not contain credentials or private cluster addresses.

### Versioning and release manifest

- Tag images with the full Git commit SHA (for example `sha-<commit>`). Tags are immutable; never overwrite a tag with different content. Do not deploy `latest` or mutable environment tags.
- Collect and verify the registry digest of every pushed image. If an immutable tag already exists on a retry, verify its provenance and reuse the recorded image rather than replacing it. Fail on inconsistent or unverified artifacts.
- Produce a release manifest containing the source commit, workflow run identifier, four complete ECR repository/digest references, and the exact Git revision of the Helm chart (currently the same as the source commit). Include the scheduler's reference to the Google Health digest.
- Publish the manifest as a workflow artifact and expose a clear release summary. The release job succeeds only when all four images and the manifest are available.
- Configure ECR scanning and retention with the operator. Keep current and rollback releases available; do not let lifecycle policies remove their images. Record and review scan results; the vulnerability gate and retention duration are open decisions.

## Continuous delivery and deployment

### Promotion

Initially, publish every verified main revision automatically, but promote explicitly: a trusted release job opens a promotion PR against the private deployment repository, binding the release manifest to the target environment. Review and merge that PR to deploy automatically. This is continuous delivery with an approval gate, rather than unconditional production deployment on every commit.

Maintain one target environment initially. Configure the environment namespace, Helm release name, private values and desired release references separately from the application sources. Additional environments may reuse the exact image digests without rebuilding.

Use a narrowly scoped GitHub App installation credential or an equivalent approved short-lived mechanism for opening promotion PRs. Restrict it to the deployment repository; it must not bypass approval or branch protections. The deployment repository must not contain plaintext secrets. Publishing credentials and promotion credentials are separate. Serialize or otherwise coordinate promotions so a slower older workflow cannot silently supersede a newer release; intentional rollback is explicit.

### Helm release

The private deployment configuration must:

- Select the exact application Git commit for `deploy/hanois` (or an immutable chart artifact derived from that revision); never track a floating chart branch.
- Set the image registry/repository and immutable digest for each workload, including the scheduler. Extend Helm templates to accept digest references while retaining the existing local tag-based workflow.
- Reference operator-provided Kubernetes Secrets, ConfigMaps and data services. Preserve separate domain database ownership and workload ServiceAccounts.
- Keep the scheduler suspended and non-operational until its authenticated scheduling implementation is delivered.
- Reconcile one Helm release per environment with bounded readiness timeout, wait for workload readiness, run a Helm smoke test (or equivalent in-cluster check), and record the release status.
- Verify the web service, the non-sensitive API health endpoint through the web proxy, and the readiness of both worker Deployments. Fail the release on image pull, startup, readiness or smoke-test errors.
- Roll back to the last healthy release on a failed upgrade, with bounded retries. Do not automatically retry indefinitely or repeatedly fight a rollback. Revert or otherwise correct desired Git state to make the rollback durable. A failed first installation must be reported without claiming a previous release exists.

The initial private cluster deployment must be performed and verified by an authorised operator. A green publication workflow does not imply that the cluster deployment succeeded. Deployment status is obtained from the GitOps reconciler and cluster; document the commands used to inspect it. If an outbound status integration is added, associate the outcome with the exact source commit and avoid exposing private infrastructure details.

### ECR image-pull authentication

Do not assume EKS-managed image access. Configure the private cluster independently with an operator-managed, read-only AWS identity scoped to the Hanois ECR repositories. Prefer a compatible kubelet credential provider or an existing automatic registry credential mechanism. Alternatively, support an operator-managed namespace imagePullSecret that is refreshed automatically before token expiry; add configurable imagePullSecrets to the chart without committing a token.

Standard regional ECR registry authentication tokens expire after 12 hours; a one-off login or manually created secret is not a durable deployment configuration. Verify image pulls and credential renewal on the actual Kubernetes distribution, including new pods after the original credential would have expired. The node or credential refresher must have a supported way to obtain AWS credentials (prefer short-lived credentials); it must not use the publication role. Document bootstrap, renewal, expiry handling and failure recovery. Never embed AWS keys or registry passwords in public source, chart values or logs.

## Operational requirements

- Version all application and chart changes. Preserve the source-to-image-to-deployment audit trail.
- Record failures of verification, publication, promotion and deployment separately; a publication failure must not alter desired deployment state.
- Roll back by promoting the previous complete release manifest and chart revision, not by rebuilding or retagging images. Database migration compatibility, backups and recovery become release prerequisites when migrations are introduced.
- Support retries without overwriting immutable artifacts, accidental duplicate promotions or overlapping upgrades.
- Keep local development independent of AWS, provider accounts and the private cluster. Do not deploy to the actual cluster during development without operator approval.
- Never include health records, credentials or private operational details in the public repository, workflow artifacts or logs.

## Configuration and operator prerequisites

The implementation must document, rather than assume:

- ECR account, region, repository names, immutability/scanning/lifecycle settings and the publication IAM role.
- The private cluster's Kubernetes distribution, node architecture(s), network/egress requirements, ECR pull identity and credential renewal mechanism. Build for the confirmed node architecture; do not assume x86-64 or add multi-architecture builds without need.
- The existing GitOps controller, if any; otherwise confirm Flux and its installation with the operator. Scope its deployment permissions to the intended application namespace where practical.
- The private deployment repository, promotion identity, target release name/namespace and operator-supplied environment values, secrets and infrastructure endpoints.
- Branch protection and initial promotion approval policy.

These are deployment prerequisites and open implementation choices, not details already agreed. Do not create cloud resources, install a cluster controller or access the target cluster as part of writing this specification.

## Acceptance criteria

- Untrusted PRs run all checks without privileged identity or network access; failing checks prevent publishing.
- An authorised verified main revision produces four immutable ECR images and a complete, traceable release manifest using OIDC.
- The local Helm workflow still works; ECR render fixtures use valid digest references for all components including the scheduler.
- A successful promotion is reconciled inside the private cluster, with no cluster access from the public CI workflow. The four workloads become ready, the health endpoint responds via the web service, and the scheduler remains suspended.
- A new pod can pull an image after ECR credential renewal, with no manual registry login.
- A failed/incomplete publish cannot trigger a deployment. A failed upgrade is visible and the previous healthy release can be restored from Git without rebuilding images.
- Documented verification, publication, promotion, deployment, pull credential bootstrap/renewal and rollback procedures are reproducible by the operator; checks run without real health data or Google credentials.

## References

- [Existing development workflow](development.md) and [Helm deployment](deployment.md).
- [GitHub Actions OIDC with AWS](https://docs.github.com/en/actions/how-tos/secure-your-work/security-harden-deployments/oidc-in-aws)
- [GitHub Actions security guidance](https://docs.github.com/en/actions/reference/security/secure-use)
- [Amazon ECR private registry authentication](https://docs.aws.amazon.com/AmazonECR/latest/userguide/registry_auth.html)
- [Kubelet credential provider API](https://kubernetes.io/docs/reference/config-api/kubelet-credentialprovider.v1/)
- [Flux Helm controller](https://fluxcd.io/flux/components/helm/)
