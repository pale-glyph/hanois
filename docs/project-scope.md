# Hanois project scope

Status: working draft

## Vision

Hanois is an open-source, self-hosted health data platform. It aims to give people control over their health data, bringing it together for use without relying exclusively on closed ecosystems.

The vision combines a health data hub and dashboard with first-party workout and nutrition features: people can store and explore their data, manage workouts and nutrition, and use their data outside Hanois.

## Product direction

Hanois should support a plan-and-execute workflow, helping users make plans, follow through and see their progress. The first release focuses on the core platform and its planning and tracking workflows. Gamification is deferred.

## Weekly planning

Users create reusable meals and workout routines, then arrange them in a reusable weekly plan template. A template can be applied to a particular week; changes to that week's plan do not change the template. A plan can include different workout days and cardio days, such as a push/pull/legs routine with two cardio days. Cardio can be planned as an activity with a target duration; users can record the actual duration and mark it complete even when it differs from the target. Users can also plan sport sessions, such as classes or matches, and mark that they happened; no further sport-session details are required for V1. Users also plan meals across the week. The daily view helps them see the plan for the day and mark activities and meals as completed. Marking a planned meal complete also logs it as eaten and includes it in the daily nutrition totals. When a user eats something different from the plan, they can log what was actually eaten without needing to swap the planned meal. Uncompleted planned meals are not recorded as missed at the end of the day. Nutrition success is assessed using actual calories consumed and burned and macronutrients, rather than completion of planned meals. Finishing a workout session started from a planned workout marks that daily-plan item complete, including when the session is saved as partial. The session remains identified as partial in workout history. A single daily button lets the user mark supplements as taken; individual supplement lists and tracking are out of scope for now.

The weekly plan's remaining completion behaviour remains an open question.

## Application approach

Hanois will start as a web application with scheduled Google Health synchronisation every 15 minutes and a manual “Sync now” action. The dashboard shows the last successful sync time and displays an error when a sync fails. Developing a dedicated Android app is deferred for later consideration.

Health Connect is an on-device Android data store accessed through Android APIs. A web application or server alone is not a direct Health Connect client. The Google Health API is the intended initial source for synchronised weight, body measurements and baseline calorie data. The project creator has already proven access to weight and measurements in a proof of concept. Exact data coverage, sync behaviour and access requirements still need to be established.

References: [Health Connect architecture](https://developer.android.com/health-and-fitness/health-connect/architecture), [Google Health API overview](https://developers.google.com/health/about), [Google Health steps guide](https://developers.google.com/health/data-types/steps), and [Google's integration guidance](https://developer.android.com/health-and-fitness/health-connect/migration/fit).

## Hosting

Infrastructure hosting, Kubernetes deployment and ingress configuration are out of scope for V1; the host environment is managed separately. Hanois remains a self-hosted application.

## Users and data ownership

A self-hosted Hanois installation supports multiple users. Each user has their own account and private health data; one user's data must not be accessible to another user by default. The first user to register becomes the installation administrator. Additional users join by invitation, keeping registration private by default. Shared exercises, meals and custom foods can be edited or archived by their creator or an administrator. The details of invitations and administration remain open questions.

## Versions and copies

Shared content is versioned. When a shared item is used in another item or plan, its relevant data is copied as a snapshot rather than dynamically changing with the source. For example, a meal copies its ingredients' nutrition values, and a plan keeps the meal version it was created with. Historical records retain the values that were used at the time. Editing or removing a planned item does not change existing food logs or workout records.

When a newer version of a planned item is available, the plan can indicate that it has changed and ask whether to use the new version. Updating is an explicit user choice. Archiving removes the shared item from the catalogue for new use, while existing copies in plans, routines and historical records continue to work. The exact scope of versioning and update prompts remain to be specified.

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

Manual entry of weight or other body metrics, shopping guides and gamification are out of scope for the first release. First-party workout and nutrition functionality remains in scope, with the exact features to be defined.

### Initial data and dashboard

The dashboard combines nutrition, activity, measurements and workouts. Daily calorie information is the primary focus: show calories consumed, calories burned synchronised from Google Health, and progress against a user-set calorie deficit target. Estimate daily calorie burn using the average from the previous seven days, and use this estimate with the deficit target to estimate daily intake. Show that it is an estimate. When there is not enough burn history, use a provisional fallback estimate based on the user's provided sex and clearly identify it as a rough estimate. The values, transition to the seven-day average, and handling of missing or delayed data remain to be defined.


- Weight.
- Waist measurements.
- Daily steps, synchronised from Google Health; show progress against a step goal. Google Health API supports step counts, but whether it exposes the user's step goal remains to be verified.
- Baseline calorie data.
- Workouts and nutrition; details to be defined.

The exact available data, historical coverage and sync behaviour remain to be confirmed.

## Workouts

Users create named routines in advance, choosing their own exercises and setting sets, repetitions and weights rather than relying on automatically selected exercises. Hanois provides a built-in exercise list and allows users to create their own exercises. Exercises, including user-created exercises, are shared with all users of the installation. On a given day, they start and perform a workout session from a chosen routine. They can finish the session normally or save it as a partial session if they stop early; partial sessions are retained in workout history. During a workout, each exercise defaults to the sets, repetitions and weights in the saved routine. The workout screen also shows what the user did the last time they performed that exercise, like a workout logbook. The user can update today's values as they go. Session edits do not automatically update the saved routine; the user edits the routine separately when they want to change its targets. If the last performance was in a partial session, show the recorded sets and leave gaps for sets that were not performed. Each row represents one set, with editable fields for repetitions and weight; users can add or remove set rows. Include a rest timer that the user starts manually. Its default duration is set for each exercise when building a routine, and the user can adjust it using +10-second and −10-second buttons. The timer plays a sound when it finishes.

Gym and equipment weight configuration and dedicated progression or deload buttons are out of scope. Users adjust reps and weight directly in the set rows.

Workout history lists past sessions with their date, routine and sets performed.

## Nutrition

Users can create meals composed of ingredients and mark a meal as eaten. Users can also log individual food items without creating a meal, specifying the amount consumed. Users can add or correct food and meal logs for previous days. A meal's nutrition comes from its ingredients. When marking a meal as eaten, users can choose the portion consumed without changing the saved meal; the logged nutrition reflects that portion. Historical meal logs retain their original nutrition values when the saved meal is edited later. Hanois will import a known CSV dataset from [Open Food Facts](https://uk.openfoodfacts.org/) and let users define custom foods. Meals and custom foods are shared with all users of the installation. Initial nutrition figures are calories, protein, carbohydrates and fat, with room to add more later. A daily nutrition view shows totals for those figures alongside the individual foods and meals logged for the day. Users set their own daily calorie deficit target and a target macronutrient composition expressed as percentages of protein, carbohydrates and fat. They can compare their daily intake against these targets. How macro percentages are calculated and displayed remains to be defined. Automatic target recommendations are deferred.

The precise CSV format and import process, applicable licensing obligations, ingredient quantities, nutrition calculation details and meal logging workflow remain to be defined.

## Open questions

- Which baseline calorie and activity data are available from Google Health, and what historical coverage and sync behaviour apply?
- Can the Google Health API provide the user's step goal? If not, decide how the goal is set.
- Which Open Food Facts CSV export and fields will be imported, and what licensing obligations apply?
- How should ingredient quantities, portions, nutrition totals and macro composition percentages be calculated and displayed?
- How should meal consumption be recorded, edited or deleted?
- How should users create and manage shared custom foods?
- Which entities are versioned, and how are snapshot update prompts presented?
- How should Hanois handle workouts available from Google Health alongside first-party workouts?
- What Google Cloud, OAuth verification, and self-hosted deployment requirements apply to sign-in and health data access?
- How should Hanois accounts, Google sign-in and Google Health data connections be linked, and what happens if access is revoked?
- How are invitations issued, accepted, expired and revoked?
- Is any sharing between users needed, and if so how is it authorised?
- If coverage is incomplete, can an existing Android bridge or another source fill the gaps?
- What permissions and platform restrictions apply, including access to historical data?
- How should synchronisation report status and handle offline periods, retries, updates and deletions?
- Which data sources, units and workout details should be supported initially?
- What export format and level of detail will the first release support?
- What are the application requirements for privacy, security and backups?
- Which dashboard views and time ranges are needed for the first release?
- How do plan edits affect the displayed completion state of planned items?
- What sex-based fallback figures should be used for insufficient burn history, when should the seven-day average replace them, and how should missing or delayed data be handled?

These questions are unresolved; this document does not prescribe an implementation or guarantee integration capabilities.
