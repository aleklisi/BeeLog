# Design

## Context

See `proposal.md` and `specs/collapsible-hive-settings/spec.md`. `HiveDetailView` and `UlikDetailView` edit model-backed values. Existing Settings sections provide a visual and accessibility pattern. The collapse state must not change edited data or trigger a save.

## Goals / Non-Goals

**Goals:** Put every configuration field behind one accessible settings toggle while keeping active work visible.

**Non-Goals:** Persistent expansion preferences, changing form save semantics, or collapsing notes, brood-comb work, or state history.

## Decisions

- Keep only the session key `settings` in the model. Start collapsed and reset when navigating into another hive detail view; do not write to Firestore or localStorage.
- Use a shared `collapsibleSection` helper if it fits existing `Ui.Components` patterns; drive it with a pure toggle update and no command/effect.
- Place all configuration fields (hive/mating-hive data, queen, NFC, dates, and advanced options) inside the single section. Keep hive editor work, notes, and mating-hive state transitions/history outside it.
- Keep any save/cancel actions outside collapsible content and reserve footer space on narrow screens.
- Use native buttons with `aria-expanded`, `aria-controls`, unique content ids, visible focus, and at least 44 px hit targets. Match Settings colors in light and dark themes.
- Default the one settings section collapsed; a first-use hint is deferred unless usability testing shows users miss the fields.

## Risks / Trade-offs

- **Users may miss collapsed fields** → keep all section headings visible and test discoverability on mobile; a one-time hint remains a future option.
- **Shared component may not fit both views** → preserve identical interaction semantics even if the views need thin wrappers.
- **State can leak between hive views if navigation misses reset** → centralize reset at detail navigation and cover it in unit tests.
- **A single section makes all configuration visible at once when opened** → keep the heading short and leave operational workflows outside it.

## Review update — 2026-12-05

- User decision supersedes the earlier independent-section design: all settings use one shared “Ustawienia” disclosure in each detail view.
- Grill me review: the request resolves the UX decision directly. Scope is limited to presentation and session UI state; no data model, Firestore, permissions, offline/PWA, or network behavior changes. Mobile and dark-mode styling remain covered by the existing shared component. Acceptance checks are updated to require exactly one toggle and that all configuration fields appear under it.
