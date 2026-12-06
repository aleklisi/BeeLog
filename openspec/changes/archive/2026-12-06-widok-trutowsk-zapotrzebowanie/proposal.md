# Proposal

## Why

In the trutowsk (mating hive) view, beekeepers need a way to calculate and visualize the demand for mated queens based on the number of queens needed, optionally filtered by queen line, and optionally grouped by mating hives. This helps with planning queen rearing and mating operations. Additionally, the mating nuclei (uliki weselne) list should be sorted chronologically by queen emergence date to provide a clearer timeline.

## What Changes

- Add a new collapsible section "Zapotrzebowanie" in the trutowsk view with search functionality for queen demand
- Input fields in the section:
  - Number of queens (required)
  - Queen line (optional)
  - Search type selector: either "szukamy uliki/miejsce na poddanie mateczników/matek nieunasiennionych" or "szukamy matek unasiennionych czerwiących do zabrania" (required choice)
  - Checkbox "grupuj po trutowiskach" (optional)
  - When searching for UNC mothers: optional checkbox "uwzględnij też PUNC" (include potentially mated laying queens)
- Sort mating nuclei (uliki weselne) from oldest to newest based on queen emergence date (dzień wygryzienia matki)

## Capabilities

### New Capabilities

- `trutowsk-zapotrzebowanie`: Collapsible demand calculation section in trutowsk view with queen demand search by count, optional line filter, and optional grouping by mating hives
- `uliki-weselne-sorting`: Chronological sorting of mating nuclei by queen emergence date (oldest first)

### Modified Capabilities

- `collapsible-hive-settings`: The trutowsk view may already have collapsible sections; this adds a new "Zapotrzebowanie" collapsible section alongside existing "Ustawienia"

## Decisions

1. [2026-12-06] The demand calculation is a pure client-side Elm module (`Types.TrutowskZapotrzebowanie`); no backend, Firestore, or API changes are introduced.
2. [2026-12-06] The queen count is required and must be a positive integer, but it does not cap the returned candidate list in version 1. Capping remains a product decision tracked as a non-blocking open question.
3. [2026-12-06] *(Superseded by #10)* The queen line filter uses an exact match on `queen.breedLine`; an empty field includes all lines.
4. [2026-12-06] Search mode is a required selector and starts empty so the required-field validation is reachable. PUNC is offered and applied only in the mated-laying-queen (UNC) mode.
5. [2026-12-06] *(Superseded by #11)* Grouping is performed by `apiaryId` and the apiary name is resolved from `model.apiaries`. The view loads uliki for the active trutowisko, so the grouped result normally has one group.
6. [2026-12-06] Results and the mating-hive list are sorted by `expectedHatchDate` ascending, missing dates last, with `order` and then `id` as stable tiebreakers.
7. [2026-12-06] The expanded state, inputs, and results live only in the Elm model; nothing is persisted to localStorage or Firestore.
8. [2026-12-06] A successful search with no matches shows an explicit empty-result message. A validation error clears previous results and hides the result panel.
9. [2026-12-06] *(Superseded by #12)* PUNC currently reuses the existing `pusty_ulik` state because the model has no separate PUNC state yet; the mapping will be revisited when the `mating-hive-pnu-punc-states` change lands.
10. [2026-12-06] *(User-confirmed)* The "Zapotrzebowanie" section is placed on the mating apiaries list view (`Views.ApiaryList`) directly below the "Dodaj pasieczysko" header button and above the apiary list (not inside a single trutowisko detail view), and searches across all `trutowisko` apiaries in `model.apiaries`.
11. [2026-12-06] *(User-confirmed)* Removed the queen line filter input from the form. Instead, each qualifying result item displays the queen's breed and line (`Rasa i linia matki: <breedLine>`) when `hasQueen` is true, and in the flat list displays `Trutowisko: <apiary name>`. When grouped by mating apiary, the group header displays the apiary name directly without a `Grupa: ` prefix.
12. [2026-12-06] *(User-confirmed)* PUNC uses the dedicated `"punc"` state (`mating-hive-pnu-punc-states`).
13. [2026-12-06] *(User-confirmed)* Each demand result item is rendered as a clickable `ui-btn-secondary` button that navigates to `UlikDetailView` for that mating hive, pre-populating `model.uliki` from `model.apiaries` and triggering `jsLoadUliki`.

## Impact

- Affected code: Trutowsk view component, mating nuclei list display logic
- New UI component for demand calculation
- Sorting logic change for ulki weselne list
- No API changes expected - client-side calculation and display