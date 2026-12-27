# Hanois V1 project plan

Status: proposed milestone plan. Milestones describe usable outcomes, not estimates or committed release dates. Their order and boundaries can change as the specification develops.

## Milestone 1: Plan and view a sport session

**Use case:** A user signs in, creates a weekly template with a sport session, applies it to a week and sees it on their daily timeline.

- Google sign-in and initial administrator account.
- Private weekly templates and applied weekly plans.
- Planned sport sessions and timeline ordering.
- Planning persistence, transactional outbox, JetStream and standalone Timeline worker.
- Daily Timeline projection, source API and SolidJS view.

**Outcome:** A planned session appears in the appropriate daily timeline. This is a narrow first slice; it does not imply all planning features are complete.

## Milestone 2: Execute and adjust a daily plan

**Use case:** A user manages their day, marks a sport or cardio session complete and records what they actually did.

- Add ad hoc activities; reorder and move planned items.
- Record and complete cardio with planned and actual duration.
- Mark sport sessions and supplements complete.
- Confirm before replacing an existing weekly plan; preserve historical records.
- Correct the date of completed planned items and associated records.

**Outcome:** The daily plan can be adjusted and used to record activity without penalising an incomplete day.

## Milestone 3: Create and perform workouts

**Use case:** A user builds a routine, follows it at the gym and reviews what they did last time.

- Shared exercise catalogue and private routines.
- Set rows, optional weight, completion and session reordering.
- Previous performance, manually started rest timer and sound.
- Save completed or partial sessions and retain history.
- Local draft recovery and optimistic concurrency conflict handling.
- Record session start and end times.

**Outcome:** A user can follow a routine and record a complete or partial workout.

## Milestone 4: Plan and log nutrition

**Use case:** A user creates a meal, puts it in their plan and logs what they actually ate, then sees daily calories and macros.

- Import the agreed Open Food Facts CSV; shared foods and meals, custom foods and versioned snapshots.
- Ingredient quantities, serving units, recipe yield and meal portions.
- Log planned meals or individual foods, including corrections to previous days.
- Daily nutrition totals and manually entered macro composition and deficit targets.
- Planned-meal responses: ate, skipped or ate something else.

**Outcome:** The user can plan meals and track actual intake with calories and macronutrients. Burn-based targets depend on Milestone 5.

## Milestone 5: Connect Google Health

**Use case:** A user connects Google Health and sees synchronised health data and activities alongside their Hanois records.

- Separate Google Health authorisation; historical import and routine sync.
- Queue-driven standalone worker and scheduled and manual sync.
- Sync status, retry handling, issue on exhausted retries and reconnect flow.
- Weight, measurements, calorie burn, steps and available activity data.
- Estimated daily intake from recent burn and the user's deficit target; manual step-goal fallback if needed.
- Automatically group related activities while requiring user confirmation for planned activity completion.

**Outcome:** Supported Google Health data is visible and refreshed; integration coverage and access constraints must be verified.

## Milestone 6: V1 integration and hardening

**Use case:** A user can rely on the combined daily plan, workouts, nutrition and synced health data as one system.

- Exercise end-to-end flows, ownership and multi-user isolation.
- Verify versioned snapshots, archiving and historical record preservation.
- Verify retry, duplicate handling, projection rebuild and recovery.
- Resolve V1 security, privacy, operational and accessibility requirements.
- Review open specification and architecture decisions; document remaining limitations.

**Outcome:** The combined V1 journeys meet agreed acceptance criteria and are ready for the intended self-hosted use.

## Deferred from V1

Shopping guides, gamification, data export, invitations and additional-user onboarding, manual body-metric entry, timed workout sets and a dedicated Android app. Infrastructure hosting and ingress are managed separately.

## Notes and dependencies

- Milestones are capability groupings, not a mandate to delay foundational design until a later stage. Shared contracts and security needed by an earlier slice belong in that slice.
- Google Health API coverage, OAuth access and Open Food Facts import/licensing details remain to be verified.
- See [project scope](project-scope.md), [specifications](specification/) and [architecture](architecture/) for details and open questions.
