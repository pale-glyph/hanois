# V1 specification: nutrition

Status: working draft.

## Foods and meals

- Users can create meals from ingredients and define custom foods. Meals and custom foods are shared across the installation; their creator or an administrator can edit or archive them.
- Hanois imports a known Open Food Facts CSV as a food data source.
- A meal's nutrition comes from its ingredients. Meals retain copied ingredient nutrition values rather than changing automatically when a source food changes.
- When required nutritional values are missing from a food's data, Hanois asks the user to provide them. The food's creator or an administrator can supply values to update the shared food as a new version; existing snapshots and historical logs remain unchanged. Other users cannot update the shared food. Which values are required remains an open question.

## Logging and targets

- Users can log meals or individual foods and specify the amount consumed. They can add or correct logs for past days.
- Logging a planned meal adds it to the daily nutrition totals. Users can log something else without changing the plan.
- A historical log retains the nutrition values recorded at the time, even if the source meal or food later changes.
- The daily view shows consumed calories, protein, carbohydrates and fat, alongside logged foods and meals.
- Users set a calorie deficit target and target macro composition as percentages. Hanois estimates daily burn from the previous seven days of Google Health data and uses that estimate with the deficit target to estimate intake.

## Open questions

- Which nutrition values must be provided, and may users continue with incomplete values, including when they lack permission to update the shared food?
- How are ingredient quantities, servings and units specified and converted?
- How are macro percentages calculated and compared with targets?
- How are incomplete, missing or delayed calorie-burn data handled?

See [project scope](../project-scope.md) and [planning](planning.md) for related decisions.
