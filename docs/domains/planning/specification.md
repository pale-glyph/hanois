# V1 specification: planning

Status: working draft. This specification describes agreed product behaviour; open questions are not implementation requirements.

## Purpose

Help users plan meals and activity for a week, see what is planned for a day, and record what they actually do.

## Weekly templates and plans

- A user can create multiple reusable weekly templates containing planned meals, workout routines, cardio and sport sessions. Templates are private to their creator.
- A user can apply a template to a particular week. If that week already has a plan, Hanois asks for confirmation before the newly applied template replaces it. If the user cancels, the existing plan remains unchanged. Existing food logs and workout records are preserved.
- The resulting week's plan can be changed without changing the template. A user can move a planned workout, meal, cardio activity or sport session to another day in that week, including after completion, to correct a recording mistake. Moving a completed item also updates the date of its associated record; its recorded results and nutrition values remain unchanged.
- Plans use copies of versioned content. A change to a shared source does not silently change an existing plan. When an updated version is available, the plan can offer the user a choice to use it.
- Apart from correcting the date when a completed item is moved, editing or removing a planned item does not change existing food logs or workout records.

## Daily view

- Show the selected day's meals and activities in an ordered timeline, such as breakfast, gym, lunch and dinner. Items may use a fixed list of broad timeboxes, such as morning, lunch, dinner or evening. Timeboxes are optional guidance, not enforced schedules; exact scheduled times are not required. Users can manually reorder items within the day.
- Let the user open a timeline item to act on it; opening a workout gives access to its exercises and lets the user check them off.
- Provide an ad hoc + action for adding a meal, workout or other activity to the day.
- Support measuring as a timeline activity that can be planned and completed. A user must explicitly confirm completion; a synchronised reading does not automatically complete it. Body measurements are synchronised from Google Health; manual entry of body metrics is out of scope for V1.
- Show activities synchronised from Google Health, such as detected walks or strength sessions, on the timeline when available. Related Hanois and Google Health activities are automatically grouped together, with their respective details available. A detected activity never automatically completes planned cardio or sport; the user must explicitly confirm completion.
- Let the user mark supplements as taken using a single daily button. Individual supplement tracking is out of scope.
- Do not record an uncompleted planned meal as missed at the end of the day.

## Meals

- A planned meal offers three responses: “Yes, I ate this”, “No, I skipped it”, and “No, I ate something else”.
- Confirming the planned meal creates a food log entry and includes its nutrition in the daily totals.
- Skipping the meal does not log it as eaten or count it as a failure.
- If the user ate something else, they can log the food or meal actually eaten instead.
- The user can choose the portion eaten without changing the saved meal.
- A user can log a different meal or food without first changing the plan. Daily nutrition reflects actual logged consumption.
- Historical food logs retain their original nutrition values when a meal or its ingredients change.

## Workouts

- A user can start a workout session from a planned routine.
- Finishing the session marks the planned workout complete, including when the user saves it as partial.
- A partial session remains identified as partial in workout history. Only checked sets are recorded as performed; unchecked sets are not recorded as performed even if they display default values.
- Session results do not automatically change routine targets.
- The user checks off sets as they complete them. Checking off a set records the reps and weight currently shown: the routine values if unchanged, or the user's edited values. An exercise is complete when all of its sets are complete.

## Cardio and sport

- A planned cardio activity has a target duration. The user can record an actual duration and mark it complete even when it differs from the target.
- A user can plan a sport session, such as a class or match, and mark that it happened. Further sport-session details are out of scope for V1.

## Open questions

- How are a planned item and its completion displayed after the plan is edited or the linked log is corrected or removed?
- What are the full fixed timebox options?
- What matching rules should determine automatic activity grouping, and how should uncertain matches be handled?
- Which item types can be added using the ad hoc action, and what happens when adding one for a previous day?
- How are confirmed measurement activities associated with synchronised measurements?
- How are available source updates presented and applied to existing templates and weekly plans?

## Related scope

See [project scope](../../project-scope.md) for the overall V1 boundary, workout details, nutrition, sharing and Google Health integration.
