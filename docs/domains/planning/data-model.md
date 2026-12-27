# Planning: data model

Status: initial working draft. See [cross-domain data model](../../architecture/data-model.md) for common document rules and open questions.

- **Weekly template:** a user's reusable arrangement of planned items across a week. A user can maintain multiple templates, each private to its creator.
- **Weekly plan:** a user's plan for a particular week, created from a template and editable independently.
- **Planned item:** an ordered item in a plan or template, with an optional broad timebox and a type such as meal, workout, cardio, sport or measurement. It stores the relevant snapshot when using versioned content.
- **Plan completion:** records a user's confirmation for a planned item, with links to associated records where applicable. A completed planned item can be moved to correct its date; its associated record's date is also corrected.
- **Supplement confirmation:** a single user confirmation for a given day.

The exact relationship between templates, weekly plans and planned item copies remains to be designed.
