# Design: Vertical Queen Rearing Work Calendar Layout

## Context

See [proposal.md](./proposal.md) for motivation. Previously, `frontend/src/Views/QueenRearing.elm` rendered the 7-day calendar week using a horizontal grid on medium and larger viewports (`grid grid-cols-1 md:grid-cols-7 gap-3 mt-4`) with `min-h-[160px]` day cards.

## Goals / Non-Goals

**Goals:**
- Display the 7 consecutive days of the week in a single vertical stack across all viewport sizes.
- Display tasks/events within each day as a vertical stack (one event under another) with consistent spacing.
- Keep day cards compact when empty while preserving today highlighting, timing color distinctions, and navigation.

**Non-Goals:**
- Changing schedule or week calculation logic in `QueenRearing/Domain.elm`.
- Adding new calendar views (such as monthly or agenda views) or modifying event card data fields.

## Decisions

- **Vertical day container (`flex flex-col gap-3`)**: Replaced `grid grid-cols-1 md:grid-cols-7 gap-3 mt-4` on `qr-calendar-week-grid` with `flex flex-col gap-3 mt-4` instead of keeping a multi-column breakpoint. This ensures consistent top-to-bottom scanning on both mobile and desktop viewports.
- **Vertical event stack (`flex flex-col gap-1.5`)**: Replaced `flex-1 space-y-1` on the daily events wrapper with `flex flex-col gap-1.5` and removed `my-1.5` from event buttons (`qr-custom-btn`) so spacing between events is uniform and controlled solely by flex gap.
- **Compact day cards**: Removed `min-h-[160px]` from day cards, aligned day name and date inline (`flex items-baseline gap-2`), and reduced empty-state padding (`py-2`) so days without tasks do not create excessive vertical scrolling.

## Risks / Trade-offs

- **Increased vertical page height on desktop** → Mitigated by compact day headers and reduced padding on days with no scheduled tasks.
