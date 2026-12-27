# V1 specification: workouts

Status: working draft.

## Routines and exercises

- Users create private, named routines containing an ordered list of exercises, with planned sets, repetitions, weights and a rest duration for each exercise. A routine may contain the same exercise more than once.
- The app provides a built-in exercise list and supports user-created exercises. Exercises are shared across the installation; their creator or an administrator can edit or archive them.
- A routine uses copies of versioned exercise information. Changes to the original do not silently change the routine.

## Workout sessions

- A user starts a session from a routine. The session initially follows the routine's exercise order, but the user can reorganise exercises during the session to accommodate circumstances such as equipment availability. Session reordering does not change the saved routine's order.
- Each set is a row with editable repetitions and an optional weight, allowing the same exercise to be recorded with or without added weight. Session values default to the routine's targets; the user can view their most recent performance alongside them.
- The user checks off a set to record its displayed values. An exercise is complete when all its sets are checked off.
- The user can add and remove set rows, skip an exercise entirely, finish the session, or save it as partial. Only checked sets are recorded as performed.
- Persist in-progress workout data in browser local storage so the user can resume after closing the browser or losing connectivity. Synchronise changes with the server when possible. Use optimistic concurrency with a version field to detect conflicting writes. If the server version has changed, tell the user and let them choose to overwrite the server version with the local draft or discard the local draft. Do not overwrite silently.
- Record the session start and end times, including for partial sessions. Use these times as an input when reconciling sessions with Google Health activities.
- Session results do not automatically change the saved routine's targets.
- The last-performance view shows recorded sets from the last performance, including a partial session, leaving gaps for sets that were not performed.
- Workout history lists sessions with date, routine and sets performed.

## Rest timer

- The user sets a rest duration per exercise in the routine.
- The user starts the timer manually and can adjust it by +10 or -10 seconds. It plays a sound when finished.

## Boundaries

Gym equipment configuration, timed sets and dedicated progression or deload buttons are out of scope for V1. Workout sets are repetition-based.

## Open questions

- How should exercises be reordered while creating or editing a routine?
- How should the app present local and server versions when resolving a workout conflict?
- How should session times be compared to Google Health activities when reconciling them?

See [project scope](../../project-scope.md) and [planning](../planning/specification.md).
