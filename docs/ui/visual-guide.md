# Hanois: visual and theming guide

Status: first visual proposal for review. Dark mode, Tailwind and Google Fonts are requested; the specific palette and type choices below are proposals, not final brand decisions.

## Brand direction

Hanois should feel calm, capable and personal: a practical place to plan and record health-related activity. The interface should support a user on a difficult day without judgement or language of failure. Use plain language, concise labels and numbers with context; avoid medical claims, guilt, streak pressure and gamified decoration.

Proposed visual character: dark charcoal surfaces, restrained sea-glass accents, subtle outlines, generous spacing and a touch of warmth. Use accent colour to guide action and draw attention to meaningful information, not as a score of personal worth. Hanois is a wordmark for now; logo, symbol and imagery are not yet defined.

## Colour tokens

These are starting values to validate in rendered UI, not a claim that every possible combination meets contrast requirements.

| Semantic token | Hex | Intended use |
| --- | --- | --- |
| `canvas` | `#10151B` | Page background |
| `surface` | `#1A242D` | Cards and navigation |
| `surface-raised` | `#26333E` | Menus and elevated controls |
| `border` | `#526574` | Visible boundaries; validate component contrast |
| `text-primary` | `#E8EDF2` | Primary text |
| `text-secondary` | `#AAB8C4` | Supporting text |
| `text-on-accent` | `#091719` | Text on the accent fill |
| `accent` | `#7ED6C3` | Primary actions, links and focus emphasis |
| `positive` | `#9DDBB9` | Confirmed or completed status |
| `warning` | `#F1C577` | Caution or stale data |
| `danger` | `#FFB4AB` | Errors and destructive actions |

Use semantic tokens in components rather than scattering literal colours. Pair status colour with text or an icon. Do not assume accent or status colours are accessible on every surface: validate each foreground/background pairing, borders and focus states. As an initial check, primary text on canvas is approximately 15.6:1, secondary text on canvas 9.1:1 and text-on-accent on accent 10.7:1. Actual controls, hover states, opacity and all other combinations require testing.

## Typography

- **Primary proposal: Inter**, a Google Fonts family, for interface text, forms and headings. It is designed for screens and supports tabular numbers. Use a system sans-serif fallback.
- Use one family in V1 unless visual testing demonstrates a need for a second. Use weight and size for hierarchy rather than decorative display text.
- Body: 16 px / 1.5 as a starting point. Supporting labels: 14 px minimum in normal use. Page title: approximately 28–32 px; section headings: 18–22 px. Adjust responsively.
- Use tabular figures for workout sets, nutrition totals, timers and trend data. Always show units and avoid relying on colour to convey a value's meaning.
- Prefer locally served Google Fonts font files and suitable fallbacks for a self-hosted installation; font delivery is an implementation choice to confirm. Account for font licensing and offline behaviour.

References: [Inter on Google Fonts](https://fonts.google.com/specimen/Inter), [Inter metadata](https://github.com/google/fonts/blob/main/ofl/inter/METADATA.pb), and [Inter description](https://github.com/google/fonts/blob/main/ofl/inter/DESCRIPTION.en_us.html).

## Iconography

Use Iconify with Material icons where available. Choose a consistent Material icon set and style across the application; avoid mixing visual weights or styles without a purpose. Icons support labels rather than replacing them for primary actions, and icon-only controls need accessible names. Confirm the exact icon set, delivery method and applicable licences during implementation.

## Layout, shape and motion

- Start mobile-first: daily planning, logging and workouts must work comfortably one-handed on a phone. Expand into a wider desktop layout without hiding capabilities on mobile.
- Use an 8 px spacing rhythm with 4 px increments for smaller gaps. Prefer readable content widths and consistent alignment.
- Suggested corners: 8 px for controls and 12 px for cards. Use borders and surface contrast more than heavy shadows.
- Use subtle transitions only when they clarify state. Respect reduced-motion preferences; timer and completion feedback must remain understandable without animation or sound.

## Tailwind and theme architecture

- Use Tailwind utility classes backed by named semantic design tokens; maintain component-level consistency in reusable SolidJS primitives.
- V1 uses a dark theme as the default. A light theme and theme selector are not specified; keep token naming compatible with adding themes later.
- Define the token mapping in the Tailwind setup chosen for the project's actual version. Do not lock the project to a Tailwind version through this guide. Native form controls should use an appropriate dark colour scheme.
- Ensure keyboard focus is clearly visible and distinct from hover, error and selection. Verify text contrast of at least 4.5:1 for normal text and 3:1 for large text; test non-text component and focus contrast against applicable accessibility requirements.

## Open decisions

- Confirm the accent palette and overall visual character with a rendered prototype.
- Confirm font selection and delivery: Google Fonts-hosted versus self-hosted font assets.
- Choose the exact Material icon set and delivery method, mobile navigation and chart styling when those components are specified.
- Test all semantic colour combinations, component states and contrast in actual rendering.

See [UI specification](specification.md), [planning](../domains/planning/specification.md), [workouts](../domains/workouts/specification.md) and [nutrition](../domains/nutrition/specification.md).
