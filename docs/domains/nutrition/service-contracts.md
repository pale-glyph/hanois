# Nutrition API and domain interface

Status: proposed contract design for review. Common rules are in [service contracts](../../architecture/service-contracts.md).

| Operation | Result / constraint |
| --- | --- |
| Search/read foods; create/edit/archive custom foods | Shared catalogue; creator/admin controls changes. Calories and macros are required for use. |
| Create, read, list, edit and archive meals | Shared versioned recipes with copied ingredient values and serving yield. |
| Log, correct or remove a food or meal entry | User-owned entry with quantity, numeric totals and metadata snapshot; historical values do not change when source content changes. |
| Read daily totals; read/update targets | Calories and protein, carbohydrate and fat; user-set deficit and macro composition. |
| Read Timeline source items | Internal service contract for a specified user and calendar day. |

Open: ownership and error handling of completing a planned meal and linking the resulting Nutrition log to Planning.
