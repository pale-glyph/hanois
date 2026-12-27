# Workouts API and domain interface

Status: proposed contract design for review. Common rules are in [service contracts](../../architecture/service-contracts.md).

| Operation | Result / constraint |
| --- | --- |
| List/read exercises; create/edit/archive custom exercises | Shared catalogue; creator/admin editing and archiving. |
| Create, list, read and edit routines | Private ordered routines with exercise snapshots, set targets and rest durations. |
| Start, read and update a session | Initialise from a routine; persist and recover an active session with optimistic concurrency. Session changes do not silently update routine targets. |
| Complete a set; finish or save partial | Record displayed values for checked sets; unchecked sets are not performed. A partial planned workout still counts towards the plan. |
| Read workout history / previous exercise performance | Expose prior recorded sets, including gaps from a partial session. |
| Read Timeline source items | Internal service contract for a specified user and calendar day. |
