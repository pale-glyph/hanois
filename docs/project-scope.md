# Hanois project scope

Status: working draft

## Vision

Hanois is an open-source, self-hosted health data platform. It aims to give people control over their health data, bringing it together for use without relying exclusively on closed ecosystems.

The vision combines a health data hub and dashboard with first-party workout and nutrition features: people can store and explore their data, manage workouts and nutrition, and use their data outside Hanois.

## Application approach

Hanois will start as a web application with routine synchronisation. Developing a dedicated Android app is deferred for later consideration.

Health Connect is an on-device Android data store accessed through Android APIs. A web application or server alone is not a direct Health Connect client. The Google Health API is the intended initial source for synchronised weight, body measurements and baseline calorie data. The project creator has already proven access to weight and measurements in a proof of concept. Exact data coverage, sync behaviour and access requirements still need to be established.

References: [Health Connect architecture](https://developer.android.com/health-and-fitness/health-connect/architecture), [Google Health API overview](https://developers.google.com/health/about), and [Google's integration guidance](https://developer.android.com/health-and-fitness/health-connect/migration/fit).

## Users and data ownership

A self-hosted Hanois installation supports multiple users. Each user has their own account and private health data; one user's data must not be accessible to another user by default. The first user to register becomes the installation administrator. Additional users join by invitation, keeping registration private by default. The details of invitations, administration and any optional sharing remain open questions.

## Authentication and data access

Google will be the first authentication provider for signing in to Hanois. The authentication design should leave room for additional providers in future; no additional provider is committed for the first release.

Signing in to Hanois and authorising access to Google Health data are distinct permissions and flows, even if both use a Google account. Users should be able to understand what health data access is requested and consent to it. The exact account linking, consent experience and self-hosted setup remain to be designed.

## First release

The first release should support an end-to-end journey:

1. Import available historical health data from Google Health.
2. Keep the Hanois copy in sync as new data becomes available.
3. View the data and changes over time in a dashboard.
4. Provide first-party workout and nutrition features; their initial capabilities remain to be defined.
5. Export data held by Hanois for use elsewhere.

People should be able to continue using their existing devices and apps while Hanois maintains its own copy of available data. Weight, measurements and baseline calorie data are intended to come from Google Health. Workouts and nutrition are first-party Hanois features.

### Out of scope for the first release

Manual entry of weight or other body metrics is out of scope. First-party workout and nutrition functionality remains in scope, with the exact features to be defined.

### Initial data and dashboard

- Weight.
- Waist measurements.
- Steps.
- Baseline calorie data.
- Workouts and nutrition; details to be defined.

The exact available data, historical coverage and sync behaviour remain to be confirmed.

## Workouts

Users plan and create named workouts in advance, choosing their own exercises and setting initial sets, repetitions and weights rather than relying on automatically selected exercises. Hanois provides a built-in exercise list and allows users to create their own exercises. Custom exercises are private to their creator. On a given day, they start and perform a session of a chosen workout. Hanois should provide simple controls to:

- Increase each set's weight by one available weight step and reduce its reps by one, with a minimum of one rep.
- Increase repetitions by one per set.
- Deload each set by one available weight step, keeping reps unchanged.

During a workout, default each exercise's sets, repetitions and weights to the user's most recent performance of that exercise, and allow the user to override the numbers performed. This default is based on the exercise, including when it appears in another workout. When an exercise has no previous performance, use the values entered while planning as the starting point; the user can edit them during the session. Each row represents one set, with editable fields for repetitions and weight; users can add or remove set rows. Include a cooldown/rest timer that the user starts manually.

Users configure their gym's available weights separately for different equipment, since weight sequences differ between equipment and gyms. A weight bump uses the next configured weight step for the relevant equipment; how exercises map to equipment remains to be defined.

These progression and deload amounts are provisional defaults and can be tuned later. The timer's remaining behaviour is not yet defined. Workout creation and history need further scoping, including the persistence of adjustments.

## Nutrition

Users can create meals composed of ingredients and mark a meal as eaten. Users can also log individual food items without creating a meal, specifying the amount consumed. Users can add or correct food and meal logs for previous days. A meal's nutrition comes from its ingredients. When marking a meal as eaten, users can choose the portion consumed without changing the saved meal; the logged nutrition reflects that portion. Historical meal logs retain their original nutrition values when the saved meal is edited later. Hanois will import a known CSV dataset from [Open Food Facts](https://uk.openfoodfacts.org/) and let users define custom foods. Custom foods and meals are private to the user who created them for now. Initial nutrition figures are calories, protein, carbohydrates and fat, with room to add more later. A daily nutrition view shows totals for those figures alongside the individual foods and meals logged for the day. Users enter their own daily calorie and macronutrient targets and compare their daily totals against them. Automatic target recommendations are deferred.

The precise CSV format and import process, applicable licensing obligations, ingredient quantities, nutrition calculation details and meal logging workflow remain to be defined.

## Open questions

- Which baseline calorie and activity data are available from Google Health, and what historical coverage and sync behaviour apply?
- What should workout creation, execution and history include, and how should weight, repetition and deload adjustments work?
- Which Open Food Facts CSV export and fields will be imported, and what licensing obligations apply?
- How should ingredient quantities, portions and nutrition totals work?
- How should meal consumption be recorded, edited or deleted?
- How should users create and manage their custom foods?
- How should Hanois handle workouts available from Google Health alongside first-party workouts?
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
