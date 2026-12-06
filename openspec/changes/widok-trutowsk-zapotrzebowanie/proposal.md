# Proposal

## Why

In the trutowsk (mating hive) view, beekeepers need a way to calculate and visualize the demand for mated queens based on the number of queens needed, optionally filtered by queen line, and optionally grouped by mating hives. This helps with planning queen rearing and mating operations. Additionally, the mating nuclei (uliki weselne) list should be sorted chronologically by queen emergence date to provide a clearer timeline.

## What Changes

- Add a new collapsible section "Zapotrzebowanie" in the trutowsk view with search functionality for queen demand
- Input fields in the section:
  - Number of queens (required)
  - Queen line (optional)
  - Checkbox "grupuj po trutowiskach" (optional)
- Sort mating nuclei (uliki weselne) from oldest to newest based on queen emergence date (dzień wygryzienia matki)

## Capabilities

### New Capabilities

- `trutowsk-zapotrzebowanie`: Collapsible demand calculation section in trutowsk view with queen demand search by count, optional line filter, and optional grouping by mating hives
- `uliki-weselne-sorting`: Chronological sorting of mating nuclei by queen emergence date (oldest first)

### Modified Capabilities

- `collapsible-hive-settings`: The trutowsk view may already have collapsible sections; this adds a new "Zapotrzebowanie" collapsible section alongside existing "Ustawienia"

## Impact

- Affected code: Trutowsk view component, mating nuclei list display logic
- New UI component for demand calculation
- Sorting logic change for ulki weselne list
- No API changes expected - client-side calculation and display