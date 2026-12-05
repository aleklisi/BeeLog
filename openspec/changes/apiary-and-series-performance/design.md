# Design

## Context

See `proposal.md` and `specs/apiary-and-series-performance/spec.md`. The performance view uses the currently loaded Elm model and must not add Firestore reads or subscriptions. Notes are not globally loaded, so related metrics must remain visibly partial.

## Goals / Non-Goals

**Goals:** Keep metric calculation pure and testable, keep rendering responsive, and make data completeness and metric definitions visible.

**Non-Goals:** New persistence, analytics, backend aggregation, extra Firestore reads, or a charting dependency.

## Decisions

- Implement pure metric functions in `Performance.elm`, receiving dates and typed data explicitly. Use an epoch timestamp retained by the note decoder rather than parsing the locale-formatted display string.
- For MVP, calculate note counts and last-note dates only for mating apiaries and only from notes already present in the model; mark these metrics “dane częściowe” and do not fetch other hives' notes. Commercial-apiary note and overdue-inspection metrics are out of scope.
- Use calendar year in the local timezone for “current season”; include the current day in 30/90-day ranges. Count empty mating hives in the insemination denominator, as defined in the spec.
- Count queen presence from `korpusy[].hasQueen`. Calculate series metrics using known accepted/emerged values only; expose data gaps rather than treating missing values as zero.
- Memoize against a deterministic data fingerprint plus tab, period, and language. Use CSS bars and tables so the view has no chart-library dependency. CSV is available only through the shared export utility, for the current tab and period.
- Keep tab/filter state in memory and default to 90 days. The view is reachable from the main menu and relevant headers without adding a route.

## Risks / Trade-offs

- **Partial notes may be mistaken for apiary-wide totals** → show them only for mating apiaries, label partial metrics, and omit missing values rather than showing zero.
- **Locale timestamps are not safely comparable** → retain a numeric timestamp in the note model and test period boundaries with fixed dates.
- **A global navigation item differs from current module gating** → update the main-navigation spec when syncing/archiving this change.
