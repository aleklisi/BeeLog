# Design

## Context

See `proposal.md` and `specs/apiary-and-series-performance/spec.md`. The performance view covers mating apiaries (trutowiska) only, uses the currently loaded Elm model, and must not add Firestore reads or subscriptions. Notes are not globally loaded, so related metrics must remain visibly partial.

## Goals / Non-Goals

**Goals:** Keep metric calculation pure and testable, keep rendering responsive, make data completeness visible, and present insemination performance only for mating apiaries.

**Non-Goals:** New persistence, analytics, backend aggregation, extra Firestore reads, commercial apiary reporting, or a charting dependency.

## Decisions

- Implement pure metric functions in `Performance.elm`, receiving dates and typed data explicitly. Use an epoch timestamp retained by the note decoder rather than parsing the locale-formatted display string.
- For MVP, calculate note counts and last-note dates only for mating apiaries and only from notes already present in the model; mark these metrics “dane częściowe” and do not fetch other hives' notes. Commercial-apiary metrics are out of scope.
- Filter the apiary tab, its metrics, and CSV export to apiaries of type `trutowisko` before computing rows. Commercial apiaries never produce rows, and commercial-only columns (bodies, queen presence) are removed.
- Expose the performance action only in the mating apiary header as “Wydajność unasienniania” (EN “Mating performance”). The commercial apiary header has no action; the main menu and the “Pasieczyska” tab label stay unchanged.
- Use calendar year in the local timezone for “current season”; include the current day in 30/90-day ranges. Count empty mating hives in the insemination denominator, as defined in the spec.
- Calculate series metrics using known accepted/emerged values only; expose data gaps rather than treating missing values as zero.
- Memoize against a deterministic data fingerprint plus tab, period, and language. Use CSS bars and tables so the view has no chart-library dependency. CSV is available only through the shared export utility, for the current tab and period.
- Keep tab/filter state in memory and default to 90 days. The view is reachable from the main menu, the mating apiary header, and the queen-rearing header without adding a route.

## Risks / Trade-offs

- **Partial notes may be mistaken for apiary-wide totals** → show them only for mating apiaries, label partial metrics, and omit missing values rather than showing zero.
- **The main menu still says “Wydajność” while the report covers only mating apiaries** → keep the scope explicit in the report and its empty state, and show the action only where it applies.
- **Commercial users may look for performance in their apiary header** → they still reach the report from the main menu, and the absence of the header action avoids implying commercial metrics exist.
- **Locale timestamps are not safely comparable** → retain a numeric timestamp in the note model and test period boundaries with fixed dates.
- **A global navigation item differs from current module gating** → update the main-navigation spec when syncing/archiving this change.
