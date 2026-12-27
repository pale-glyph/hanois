# Health Data: data model

Status: initial working draft. See [cross-domain data model](../../architecture/data-model.md) for common document rules and open questions.

- **Provider connection:** a user's Google Health connection and sync state; credential handling is open.
- **Imported health record:** provider identity, original provider data and Hanois representation for a measurement, steps, calorie burn or activity. Source revisions and deletions are reflected on sync.
- **Sync job:** a per-user job with status, retry and issue state; at most one pending or running job per user.

The exact split between records, daily aggregations and provider-specific data remains open.
