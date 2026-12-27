# Workouts: data model

Status: initial working draft. See [cross-domain data model](../../architecture/data-model.md) for common document rules and open questions.

- **Exercise:** shared catalogue item with versions and creator ownership; it can be archived.
- **Routine:** a private, user-owned, named and ordered workout definition containing copies of exercises, planned sets, reps, optional weights and rest durations.
- **Workout session:** a user's performance of a routine, stored as a JSON document with start and end times, status and recorded exercise order; prior content revisions are not retained. A partial session is retained.
- **Recorded set:** checked-off reps and optional weight. Unchecked sets are not recorded as performed.

The model must allow the same exercise to appear more than once in a routine.
