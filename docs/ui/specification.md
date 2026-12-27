# Hanois: V1 UI specification

Status: working draft. Product behaviour is defined in domain specifications; layout and component choices here are initial proposals.

## Purpose and principles

The SolidJS frontend is a responsive, dark-themed interface to Hanois through its BFF. Prioritise the daily plan and quick, low-friction logging. Use Tailwind-backed semantic tokens from the [visual guide](visual-guide.md), with Iconify and Material icons where available. The UI must distinguish plans, actual records and estimated or synchronised data.

## Application areas

| Area | User purpose |
| --- | --- |
| Today / timeline | See the day's ordered plan, actual activities and daily calorie information; add an ad hoc item. |
| Weekly planning | Create and edit private templates, apply a template to a week and adjust that week. |
| Workouts | Manage routines and shared exercises; perform a session and review history. |
| Nutrition | Manage shared foods and meals; log consumption and view daily totals and targets. |
| Settings | Manage sign-in, Google Health connection and sync status, and user-configurable targets. |

Navigation layout is a proposal to validate; no particular router, component library or exact screen placement is mandated.

## Daily timeline and dashboard

- Show the selected day's ordered plan and available synced activities. Broad, optional timeboxes provide context without enforcing a schedule. Allow reordering and an ad hoc add action.
- Show calories consumed, Google Health burn, estimated intake target derived from the user's deficit and available burn history, macros, steps and the available step goal. Label estimates, missing values and stale sync data clearly; avoid presenting unavailable information as zero.
- A planned meal offers **Yes, I ate this**, **No, I skipped it**, and **No, I ate something else**. Logging reflects actual consumption and supports the agreed portion behaviour. Skipping is not presented as failure.
- A planned workout opens its session view. Cardio and sport actions support the domain specifications. Measurement and detected activities require the user's confirmation to complete the planned activity.
- Group related Hanois and Google Health activities automatically while keeping each source's details available. Matching rules remain open.
- Show a single daily **Taken supplements** action. Show last successful Google Health sync, errors, reconnect when applicable and **Sync now**.
- Empty, loading, stale, error and disconnected states must explain what is available and provide relevant actions without blocking unrelated workflows.

## Workout session

- Present routine targets, previous performance and editable values for the current session in a compact layout that remains legible on a phone.
- A row represents a set with reps, optional weight and completion control. Allow rows to be added or removed and exercises reordered or skipped.
- Check-off records displayed values; only checked sets are recorded as performed. The user can finish or save a partial session.
- Provide a manually started rest timer with exercise-specific default, +10 / -10 second controls and a completion sound. Provide visible feedback as well so the timer is usable when audio is unavailable.
- Keep a recoverable local draft and present the specified overwrite-or-discard choice on a version conflict. Do not silently overwrite.

## Nutrition and planning

- Food search and entry must distinguish shared catalogue items from user-owned logs. Required nutrition values, serving units and recipe yield follow the Nutrition domain specification.
- The daily log supports individual foods and meals, historical corrections, portions and totals. Macro composition is shown against the user's configured target; deficit and burn estimates must be labelled as estimates.
- Weekly template application requires confirmation before replacing an existing plan. Changing a week's plan does not change the template or silently rewrite historical logs.
- Show source-content update prompts without silently changing copied content.

## Shared component inventory

- **App shell and navigation:** responsive navigation, page heading and current-user access.
- **Timeline entry:** title, type, status and optional timebox; expandable actions and associated source information.
- **Metric display:** value, unit, label, target or comparison and freshness/estimate where relevant.
- **Buttons and icon buttons:** primary, secondary, quiet and destructive variants; accessible labels for icons.
- **Inputs and selectors:** labels, units, validation messages, keyboard support and clear disabled states.
- **Set row and exercise section:** target, previous result, current values and completion state.
- **Timer:** remaining time, start and adjustment controls, visible completion and sound.
- **Dialog and confirmation:** keyboard accessible, focus-managed and explicit about effects.
- **Status and feedback:** loading, empty, success, stale, disconnected, conflict and error states with text and actions where needed.

## Accessibility and interaction

- Use semantic controls and accessible names. Provide complete keyboard operation, visible focus, sensible focus order and status announcements for asynchronous updates.
- Do not rely on colour, animation or sound alone. Respect reduced-motion settings.
- Design touch targets for mobile use, avoid horizontal scrolling for primary tasks and support zoom and text enlargement.
- Validate contrast for the actual text, surfaces, controls, chart marks and all interactive states. Test the interface with keyboard and screen-reader workflows.

## Open questions

- Confirm visual direction, palette, fonts and the exact Material icon set in a rendered prototype.
- Decide exact mobile and desktop navigation, dashboard hierarchy and timebox labels.
- Define timeline matching presentation and how linked activities and corrections are shown.
- Clarify how nutrition totals and partial synchronisation are presented when source data is incomplete.

See [planning](../domains/planning/specification.md), [workouts](../domains/workouts/specification.md), [nutrition](../domains/nutrition/specification.md), and [Google Health](../domains/health-data/specification.md).
