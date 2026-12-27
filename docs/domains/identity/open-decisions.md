# Identity and Access: open decisions

These decisions remain open. V1 requirements and agreed policies are in the [Identity specification](specification.md) and [data model](data-model.md).

## Bootstrap and recovery

- What is the exact operator recovery procedure and email comparison policy?
- How are bootstrap email secret rotation and administrator recovery handled without transferring the existing account automatically?

## Sessions and browser security

- What Redis key and credential-verifier design should sessions use?
- How are the seven-day inactivity timeout, 30-day maximum and Redis expiry implemented, including user-wide revocation?
- What exact cookie configuration, CSRF implementation and libraries should V1 use?
- Where is short-lived authentication-attempt state stored, and how are callback correlation, replay prevention and redirect allowlisting implemented?

## Account and profile

- How are missing or changed Google profile claims handled, and how long is profile data retained after account removal?
- For a future release, what are account disablement and deletion policies, including session revocation, shared-content ownership and cross-domain notification?

## Integrations and events

- How will future sign-in providers and account linking be supported without unsafe implicit linking? Can a user unlink the last identity?
- How are sign-in identities and Health Data provider connections associated without implicit health-data access?
- Which Identity events are necessary, if any, and what are their privacy and delivery requirements?

Additional-user onboarding, invitations, and user deletion and disablement interfaces are deferred from V1.
