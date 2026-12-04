# Design

## Context

See `proposal.md` and `specs/collapsible-hive-settings/spec.md`. `HiveDetailView` and `UlikDetailView` edit model-backed values. Existing Settings sections provide a visual and accessibility pattern. The collapse state must not change edited data or trigger a save.

## Goals / Non-Goals

**Goals:** Group configuration fields, keep active work visible, and make section toggles accessible and independent.

**Non-Goals:** Persistent expansion preferences, changing form save semantics, or collapsing notes, brood-comb work, or state history.

## Decisions

- Keep session-only expanded keys (`data`, `queen`, `nfc`, `advanced`) in the model. Start with none expanded and reset when navigating into another hive detail view; do not write to Firestore or localStorage.
- Use a shared `collapsibleSection` helper if it fits existing `Ui.Components` patterns; drive it with a pure toggle update and no command/effect.
- Keep history and current work outside the sections. Place advanced ordering there whenever that control exists. Keep any save/cancel actions outside collapsible content and reserve footer space on narrow screens.
- Use native buttons with `aria-expanded`, `aria-controls`, unique content ids, visible focus, and at least 44 px hit targets. Match Settings colors in light and dark themes.
- Default all sections collapsed as requested; a first-use hint is deferred unless usability testing shows users miss the fields.

## Risks / Trade-offs

- **Users may miss collapsed fields** → keep all section headings visible and test discoverability on mobile; a one-time hint remains a future option.
- **Shared component may not fit both views** → preserve identical interaction semantics even if the views need thin wrappers.
- **State can leak between hive views if navigation misses reset** → centralize reset at detail navigation and cover it in unit tests.
