# Health Data API and worker contracts

Status: proposed contract design for review. Common rules are in [service contracts](../../architecture/service-contracts.md).

| Operation | Result / constraint |
| --- | --- |
| Connect, reconnect and read connection status | Separate user consent for Google Health data. Revocation stops sync but preserves previously imported data for now. |
| Request a user sync | Queue or coalesce a user's sync; at most one pending or running sync per user. Expose accepted/coalesced and status. |
| Request scheduled syncs | Kubernetes CronJob calls an internal API every 15 minutes; API queues eligible users. Authentication, batching and response details remain open. |
| Process sync job | Standalone worker reads provider data and writes Health Data's database with its own write-capable user. Reflect source revisions and deletions; retain source and Hanois representations. |
| Report/retry failure | Requeue failed attempts up to a maximum; raise an issue after exhaustion. Alert delivery is out of scope. Retry policy and issue representation remain open. |
| Read measurements, burn, steps and activity | User-scoped reads; expose data freshness and fallback step goal where applicable. |
| Read Timeline source items | Internal service contract for a specified user and calendar day. |

Job identity, duplicate delivery, recovery after worker failure, credential storage and per-user uniqueness enforcement require detailed design.
