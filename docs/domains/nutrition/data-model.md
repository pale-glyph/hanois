# Nutrition: data model

Status: initial working draft. See [cross-domain data model](../../architecture/data-model.md) for common document rules and open questions.

- **Food:** shared, versioned catalogue item with required energy, protein, carbohydrate and fat values per 100 g or 100 ml; creator or administrator can edit or archive it.
- **Food unit:** a food-specific serving label and its equivalent quantity in grams or millilitres.
- **Meal:** shared, versioned recipe with ingredient snapshots, quantities and number of servings.
- **Food log entry:** a tabular record of a food or meal consumed, with numeric calorie and macro totals in columns and details in a `json_metadata` column. The recorded quantity and snapshot details preserve what was logged; exact metadata fields remain to be designed.
- **Nutrition targets:** a user's daily calorie deficit and target macro composition.

Historical entries retain their values when source foods or meals change. Meal logs default to one serving, adjustable at logging time.
