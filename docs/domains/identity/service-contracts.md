# Main application API: identity and access

Status: proposed contract design for review. Common rules are in [service contracts](../../architecture/service-contracts.md).

| Operation | Result / constraint |
| --- | --- |
| Start and complete Google sign-in | Establish a Hanois session for a verified linked identity; initial administrator bootstrap needs a secure policy. Health-data authorisation is separate. |
| Get current user / sign out | Return the current account and role, or invalidate its application session without revoking Google Health access. |
| Authorise shared-content changes | Creator or administrator may edit or archive shared foods, meals and exercises. |

Invitation and additional-user onboarding are out of scope for V1; multi-user ownership and isolation remain requirements. See the [Identity specification](specification.md) and [data model](data-model.md) for bootstrap, session and actor-context details.
