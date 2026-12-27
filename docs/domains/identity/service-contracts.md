# Main application API: identity and access

Status: proposed contract design for review. Common rules are in [service contracts](../../architecture/service-contracts.md).

| Operation | Result / constraint |
| --- | --- |
| Start and complete Google sign-in | Establish a Hanois session; the first user becomes administrator. Health-data authorisation is separate. |
| Get current user / sign out | Return the current account and role, or end its application session. |
| Authorise shared-content changes | Creator or administrator may edit or archive shared foods, meals and exercises. |

Invitation and additional-user onboarding are out of scope for V1; multi-user ownership and isolation remain requirements.
