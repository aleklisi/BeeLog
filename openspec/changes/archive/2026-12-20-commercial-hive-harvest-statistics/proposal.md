# Proposal

## Why

The commercial apiary view currently has a placeholder "Zbor" tab (from the recent `ustawienia-pasiek-i-trutowisk-zakladki` change) that only shows a "coming soon" message. Beekeepers need to monitor honey harvest statistics per hive in an apiary to track seasonal performance, compare hives, and make management decisions. This feature reuses existing "Miodobranie" action notes (with [RAMEK] frame counts) to provide a varroa-like monitoring chart for honey harvest.

## What Changes

- Rename the "Zbor" tab to "Zbiór" in the commercial apiary view
- Implement a harvest statistics chart per hive in the apiary, similar to the varroa monitoring chart
- Data source: existing "Miodobranie" action notes from `hives/{hiveId}/notes` with marker `[BeeLog akcja ula]` and key `[RAMEK]`
- Add a global toggle between two chart modes:
  - **Wydarzenia** (Events): bar chart showing daily sum of frames per hive (aggregated per day)
  - **Skumulowane** (Cumulative): line/area chart showing running total of frames from season start (Jan 1) to each date
- Default view: **Skumulowane** (Cumulative)
- Season definition: calendar year (Jan 1 – Dec 31)
- All hives in the apiary shown on the chart with legend and series filtering (click hive name to show/hide), like varroa chart
- Read-only view: new harvest entries are added via the existing "Miodobranie" action in hive detail, not from this tab
- Daily aggregation: multiple "Miodobranie" entries on the same day are summed into one bar/point
- No new Firestore collections, fields, indexes, or security rules

## Capabilities

### New Capabilities
- `commercial-apiary-harvest-statistics`: Harvest statistics chart per hive in commercial apiary view with events/cumulative toggle, reusing existing "Miodobranie" action notes as data source. Includes renaming the existing "Zbor" placeholder tab to "Zbiór" and replacing placeholder content with functional chart.

### Modified Capabilities
None.

## Impact

- `frontend/src/Views/PasieczyskoTowarowe.elm`: Replace `zborPlaceholderView` with `harvestView`, add tab toggle logic and chart rendering
- `frontend/src/I18n/CommercialHives.elm`: Change `zbor` label from "Zbor"/"Harvest" to "Zbiór"/"Harvest" and add new translations for chart UI
- `frontend/src/Types/Core.elm`: May need new model fields for harvest chart state (selected mode, date range, loaded apiary, etc.)
- `frontend/src/Update/Varroa.elm` or new `Update/Harvest.elm`: Handlers for loading harvest data, switching modes, date range changes
- `frontend/src/Pollen/Chart.elm` or new `frontend/src/Harvest/Chart.elm`: Chart component (bars for events, line/area for cumulative)
- `frontend/src/js/notes.mjs`: Add `jsLoadHarvestCollections` port handler to fetch and parse "Miodobranie" notes from hives
- New ports in `frontend/src/Ports.elm`: `jsLoadHarvestCollections`, `harvestCollectionsReceived`
- Tests: Elm tests for data parsing/aggregation, E2E tests for chart rendering, mode toggle, hive filtering