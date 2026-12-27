# Hanois project scope

Status: working draft

## Vision

Hanois is an open-source, self-hosted health data platform. It aims to give people control over their health data, bringing it together for use without relying exclusively on closed ecosystems.

The long-term vision combines a health data hub with a dashboard: people can store and explore their data and use it outside Hanois.

## Application approach

Hanois will start as a web application with routine synchronisation. Developing a dedicated Android app is deferred for later consideration.

Health Connect is an on-device Android data store accessed through Android APIs. A web application or server alone is not a direct Health Connect client. The Google Health API is a candidate for server-side integration using Google OAuth. It can provide Google Health account data, but access to all data held in Health Connect, including data from third-party sources, must not be assumed. Evaluate its data coverage and access requirements before choosing the integration.

References: [Health Connect architecture](https://developer.android.com/health-and-fitness/health-connect/architecture), [Google Health API overview](https://developers.google.com/health/about), and [Google's integration guidance](https://developer.android.com/health-and-fitness/health-connect/migration/fit).

## Users and data ownership

A self-hosted Hanois installation supports multiple users. Each user has their own account and private health data; one user's data must not be accessible to another user by default. The first user to register becomes the installation administrator. Additional users join by invitation, keeping registration private by default. The details of invitations, administration and any optional sharing remain open questions.

## Authentication and data access

Google will be the first authentication provider for signing in to Hanois. The authentication design should leave room for additional providers in future; no additional provider is committed for the first release.

Signing in to Hanois and authorising access to Google Health data are distinct permissions and flows, even if both use a Google account. Users should be able to understand what health data access is requested and consent to it. The exact account linking, consent experience and self-hosted setup remain to be designed.

## First release

The first release should support an end-to-end journey:

1. Import available historical health data, with Google Health API under evaluation as a source.
2. Keep the Hanois copy in sync as new data becomes available.
3. View the data and changes over time in a dashboard.
4. Export data held by Hanois for use elsewhere.

Health Connect data remains a priority. People should be able to continue using their existing devices and apps while Hanois maintains its own copy of available data. Whether Google Health API exposes the required third-party data needs verification.

### Out of scope for the first release

Manual entry of weight or other health metrics is out of scope. Measurements and activity displayed in the first release come from supported imports or integrations. Whether each desired metric is available remains to be verified.

### Initial data and dashboard

- Weight.
- Waist measurements.
- Steps.
- Workouts.

The exact data available from Health Connect, including historical data and specific measurements, must be verified. The scope may need adjustment based on platform capabilities and permissions.

## Open questions

- Does the Google Health API expose the required measurements and activity, including data originating in Health Connect and third-party scales?
- What Google Cloud, OAuth verification, and self-hosted deployment requirements apply to sign-in and health data access?
- How should Hanois accounts, Google sign-in and Google Health data connections be linked, and what happens if access is revoked?
- How are invitations issued, accepted, expired and revoked?
- Is any sharing between users needed, and if so how is it authorised?
- If coverage is incomplete, can an existing Android bridge or another source fill the gaps?
- What permissions and platform restrictions apply, including access to historical data?
- How should synchronisation handle offline periods, retries, updates and deletions?
- Which data sources, units and workout details should be supported initially?
- What export format and level of detail will the first release support?
- What are the requirements for deployment, privacy, security and backups?
- Which dashboard views and time ranges are needed for the first release?

These questions are unresolved; this document does not prescribe an implementation or guarantee integration capabilities.
