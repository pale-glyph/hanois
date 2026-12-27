# V1 specification: nutrition

Status: working draft.

## Foods and meals

- Users can create meals from ingredients and define custom foods. Meals and custom foods are shared across the installation; their creator or an administrator can edit or archive them.
- Hanois imports a known Open Food Facts CSV as a food data source.
- Foods have nutrition values per 100 g or per 100 ml. Users enter the quantity used in a meal or eaten, and nutrition is calculated proportionally. Foods also support convenient food-specific units such as one egg or one slice. The food's creator or an administrator can define each unit's equivalent in grams or millilitres.
- A meal's nutrition comes from its ingredients. The user specifies how many servings the whole recipe makes; Hanois calculates nutrition per serving from the recipe total. Meals retain copied ingredient nutrition values rather than changing automatically when a source food changes.
- When required nutritional values are missing from a food's data, Hanois asks the user to provide them. The food's creator or an administrator can supply values to update the shared food as a new version; existing snapshots and historical logs remain unchanged. Other users cannot update the shared food. Calories, protein, carbohydrates and fat are required before a food can be used.

## Logging and targets

- Users can log meals or individual foods and specify the amount consumed. Meal logging defaults to one serving, which the user can change, including to a fractional amount. Specifying a planned serving quantity is out of scope for V1; the amount is chosen when logging. They can add or correct logs for past days.
- Logging a planned meal adds it to the daily nutrition totals. Users can log something else without changing the plan.
- A historical log retains the nutrition values recorded at the time, even if the source meal or food later changes.
- The daily view shows consumed calories, protein, carbohydrates and fat, alongside logged foods and meals.
- Users set a calorie deficit target and target macro composition as percentages. Calculate actual composition from each macro's share of the calories contributed by protein, carbohydrate and fat, and compare it with the target composition. Hanois estimates daily burn from the previous seven days of Google Health data and uses that estimate with the deficit target to estimate intake.

## Open questions

- How should users without permission request completion of an incomplete shared food?
- How are incomplete, missing or delayed calorie-burn data handled?

See [project scope](../../project-scope.md) and [planning](../planning/specification.md) for related decisions.
