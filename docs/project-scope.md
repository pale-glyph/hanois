# Hanois project scope

Status: working draft

## Vision

Hanois is an open-source, self-hosted health data platform. It aims to give people control over their health data, bringing it together for use without relying exclusively on closed ecosystems.

The long-term vision combines a health data hub with a dashboard: people can store and explore their data and use it outside Hanois.

## Application approach

Hanois will start as a web application with routine synchronisation. Developing a dedicated Android app is deferred for later consideration.

Health Connect is an on-device Android data store accessed through Android APIs. A web application or server alone is not a direct Health Connect client. A suitable existing bridge or another data source must be investigated to support routine sync without developing an Android app. The integration approach and whether it can satisfy the first-release goals remain open.

Reference: [Health Connect architecture](https://developer.android.com/health-and-fitness/health-connect/architecture).

## First release

The first release should support an end-to-end journey:

1. Import available historical data from Android Health Connect.
2. Keep the Hanois copy in sync as new data becomes available in Health Connect.
3. View the data and changes over time in a dashboard.
4. Export data held by Hanois for use elsewhere.

Health Connect is a priority integration. People can continue using the devices and apps that contribute data to it while Hanois maintains its own copy of the data made available through the integration.

### Initial data and dashboard

- Weight.
- Waist measurements.
- Steps.
- Workouts.

The exact data available from Health Connect, including historical data and specific measurements, must be verified. The scope may need adjustment based on platform capabilities and permissions.

## Open questions

- Can an existing Android bridge synchronise Health Connect data to Hanois, or is another source needed?
- What permissions and platform restrictions apply, including access to historical data?
- How should synchronisation handle offline periods, retries, updates and deletions?
- Which data sources, units and workout details should be supported initially?
- How will manual entry work when a measurement is unavailable through Health Connect?
- What export format and level of detail will the first release support?
- What are the requirements for deployment, privacy, security and backups?
- Which dashboard views and time ranges are needed for the first release?

These questions are unresolved; this document does not prescribe an implementation or guarantee integration capabilities.
