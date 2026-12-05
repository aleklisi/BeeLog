# Design

## Context

See `proposal.md` for motivation and `specs/commercial-hives-button-colors/spec.md` for the required roles and scenarios. Shared roles already exist in `Ui.Components.ButtonRole`; local view classes and global button rules may still produce inconsistent states.

## Goals / Non-Goals

**Goals:**

- Reuse existing button roles and shared components across the listed views.
- Preserve the current action layout and behavior while improving semantic distinction and accessibility.
- Keep reordering usable by touch and keyboard.

**Non-Goals:**

- Add a palette or role to the shared component system.
- Change action order, business behavior, or unrelated screens.

## Decisions

1. **Map actions to existing roles.** Primary/save, destructive, secondary/neutral, NFC, and voice roles already express the needed intent; adding a new role would duplicate the current system.
2. **Use consistent roles in mating-hive views.** Ordinary actions specific to mating hives use the existing primary or secondary role. Controls that transition between mating-hive states retain the existing `MatingState` role because `ui-theme-colors` requires their colors to match the timeline.
3. **Keep keyboard reorder and expose the drag handle.** Focusable drag handles support Up/Down keyboard reordering without showing arrow buttons, consistent with `commercial-hive-ordering`.
4. **Use text for loading feedback.** A concise label such as “Zapisywanie…” communicates progress without requiring animation; the same state disables repeated activation and exposes `aria-disabled` as required.
5. **Fix shared style conflicts centrally.** If global `button` styles override semantic classes, adjust the shared stylesheet with a narrow exception for `ui-btn-*` roles instead of adding local inline styles.

## Risks / Trade-offs

- **Global styles can override role classes** → Check computed styles in both themes and correct the shared rule at its source.
- **Color alone may not communicate intent** → Preserve text labels, icons, position, focus indicators, and accessible names.
- **Drag affordance may conflict with keyboard controls** → Keep existing arrow controls and verify both reorder paths remain available.
