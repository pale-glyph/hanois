# Planning API and domain interface

Status: proposed contract design for review. Common rules are in [service contracts](../../architecture/service-contracts.md).

| Operation | Result / constraint |
| --- | --- |
| Create, list, read and edit weekly templates | Private to the user; template content is versioned. |
| Apply a template to a week | Creates the user's weekly plan. Existing plans require explicit replacement confirmation; existing food logs and workout records are preserved. |
| Read and edit an applied week | Change, order, add or remove planned items without changing the template or rewriting history. |
| Move a planned item | Move within the week; if completed, correct the associated record date without changing its results. Cross-domain coordination and failure recovery require design. |
| Record a planned-item response | Support meal responses, sport and cardio completion, measurement confirmation and workout completion. Responses must not implicitly log a skipped meal or mark detected activity complete. |
| Record daily supplement confirmation | One daily completion control; individual supplements are out of scope. |
| Read Timeline source items | Internal service contract for a specified user and calendar day; returns current relevant planning entries. |

Creating a food log or completing a workout may span Planning and another domain. Which domain coordinates each operation, idempotency keys, response status and recovery are open decisions.
