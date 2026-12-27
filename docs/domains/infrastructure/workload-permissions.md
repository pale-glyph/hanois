# V1 workload identities and permissions

Status: proposed permission inventory for review. Names below are logical identities, not final Kubernetes resource names. Hanois API permissions, Kubernetes RBAC, database privileges and JetStream permissions are separate controls.

## Main API permissions

| Workload identity | Allowed Hanois API capability | Scope and constraints |
| --- | --- | --- |
| Timeline worker | Read timeline source items from Planning, Workouts, Nutrition and Health Data. | A specified user and calendar day, for rebuilding that day's projection. This is privileged cross-user access for this capability, not a human user session. No general-purpose user data access or writes are implied. |
| Google Health sync scheduler (CronJob) | Request scheduled syncs for eligible connected users. | Invoke the scheduling operation only; do not grant individual user-data reads, interactive user sync or other domain operations. Batching and response details remain open. |
| Google Health worker | No main API operation identified at present. | It consumes JetStream jobs and writes Health Data's database directly. Add API permissions only if a specific need is agreed. |
| Kubernetes authentication service | No Hanois domain API operation identified at present. | It validates workload tokens for the API. The separate API-to-auth-service permission and channel must still be designed. |

Default deny: an authenticated service account receives only explicitly mapped capabilities. The API must not treat the caller's ability to name a user as permission to use unrelated user-facing operations. Namespace and service-account mappings, exact API routes and policy configuration are open.

## Other access boundaries

| Workload identity | Required access outside main API | Open details |
| --- | --- | --- |
| Timeline worker | Consume relevant JetStream events; read/write Timeline's projection database and its rebuild locks. | Precise subjects, consumer permissions, database role and recovery. No direct access to other domain databases. |
| Google Health worker | Consume sync jobs; access Google Health using each authorised connection; write Health Data's database with its own write-capable user. | JetStream subjects, database privileges, credential handling and safe retry. |
| Sync scheduler | Reach the scheduling API. | Service account projection, API audience and internal network access. |
| Kubernetes authentication service | Call Kubernetes TokenReview. | Restrict Kubernetes RBAC to the required TokenReview operation; decide how API callers authenticate to the service. |

The main API must reach the authentication service over a protected, authenticated internal channel but must not require Kubernetes API credentials or permissions for this authentication flow. Exact database permissions, outbox publisher identity and other background workloads have not yet been specified; do not grant them permissions by implication.

## Validation and unresolved decisions

- Define the concrete Hanois capability names, route mappings and namespace/service-account allowlists.
- Verify the Timeline worker can read only the intended source operations and that scheduler identity cannot invoke interactive or unrelated operations.
- Define service-to-service authentication, transport and network isolation for the authentication service.
- Define JetStream subject and database privileges, including which process publishes outbox events.
- Establish how workload identity is provisioned and tested in development and during credential rotation.

See [Kubernetes authentication service](kubernetes-auth.md), [Timeline contracts](../timeline/service-contracts.md) and [Health Data contracts](../health-data/service-contracts.md).
