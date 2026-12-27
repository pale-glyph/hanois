# Timeline API and worker contracts

Status: proposed contract design for review. Common rules are in [service contracts](../../architecture/service-contracts.md).

| Operation | Result / constraint |
| --- | --- |
| Read daily timeline | Return the user's persisted day projection with planned, recorded and imported items; grouping does not automatically confirm completion. |
| Read domain source items | Timeline worker calls each domain's main-API source interface for the relevant user and day. Exact request, response, paging and consistency semantics are open. |
| Consume a relevant domain event | Trigger a rebuild for the affected user/day; moving an item requires rebuilding both days. |
| Rebuild and commit | Acquire an atomic PostgreSQL lock for user/day; use a unique ownership token, 30-second timeout and maximum runtime. Atomically validate current ownership and commit the projection; release only the owned lock. |
| Acknowledge event | Acknowledge only after the relevant rebuilds commit. Failure is retried; events received during a rebuild must still cause a subsequent rebuild. |
