# V1 specification: planning

Status: working draft. This specification describes agreed product behaviour; open questions are not implementation requirements.

## Purpose

Help users plan meals and activity for a week, see what is planned for a day, and record what they actually do.

## Weekly templates and plans

- A user can create a reusable weekly template containing planned meals, workout routines, cardio and sport sessions.
- A user can apply a template to a particular week. If that week already has a plan, Hanois asks for confirmation before the newly applied template replaces it. If the user cancels, the existing plan remains unchanged. Existing food logs and workout records are preserved.
- The resulting week's plan can be changed without changing the template. A user can move a planned workout, meal, cardio activity or sport session to another day in that week, including after completion, to correct a recording mistake. Moving a completed item also updates the date of its associated record; its recorded results and nutrition values remain unchanged.
- Plans use copies of versioned content. A change to a shared source does not silently change an existing plan. When an updated version is available, the plan can offer the user a choice to use it.
- Apart from correcting the date when a completed item is moved, editing or removing a planned item does not change existing food logs or workout records.

## Daily view

- Show the meals and activities planned for the selected day.
- Let the user mark supplements as taken using a single daily button. Individual supplement tracking is out of scope.
- Do not record an uncompleted planned meal as missed at the end of the day.

## Meals

- A user can mark a planned meal as eaten. This creates a food log entry and includes its nutrition in the daily totals.
- The user can choose the portion eaten without changing the saved meal.
- A user can log a different meal or food without first changing the plan. Daily nutrition reflects actual logged consumption.
- Historical food logs retain their original nutrition values when a meal or its ingredients change.

## Workouts

- A user can start a workout session from a planned routine.
- Finishing the session marks the planned workout complete, including when the user saves it as partial.
- A partial session remains identified as partial in workout history.
- Session results do not automatically change routine targets.

## Cardio and sport

- A planned cardio activity has a target duration. The user can record an actual duration and mark it complete even when it differs from the target.
- A user can plan a sport session, such as a class or match, and mark that it happened. Further sport-session details are out of scope for V1.

## Open questions

- How are a planned item and its completion displayed after the plan is edited or the linked log is corrected or removed?
- How are planned meals presented when the user logs a different food instead?
- How are available source updates presented and applied to existing templates and weekly plans?

## Related scope

See [project scope](../project-scope.md) for the overall V1 boundary, workout details, nutrition, sharing and Google Health integration.
