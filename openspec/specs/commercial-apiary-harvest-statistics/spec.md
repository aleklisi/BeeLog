# commercial-apiary-harvest-statistics Specification

## Purpose

Provides a harvest statistics chart in the commercial apiary view showing honey frames collected per hive, with a toggle between discrete daily events and cumulative seasonal totals, reusing existing "Miodobranie" action notes as the data source.

## Requirements

### Requirement: Zbiór tab in commercial apiary view
The commercial apiary view SHALL display a tab labeled "Zbiór" (PL) / "Harvest" (EN) in the tab bar after the "Ustawienia" tab. The tab SHALL be always visible when the commercial apiary feature is enabled, independent of pollen trapping or varroa monitoring settings.

#### Scenario: Zbiór tab visible in tab bar
- **WHEN** user opens a commercial apiary view
- **THEN** tab bar shows tabs in order: "Ule", "Monitorowanie warrozy" (if enabled), "Poławianie pyłku" (if enabled for apiary), "Ustawienia", "Zbiór"
- **AND** "Zbiór" tab is clickable and not disabled

#### Scenario: Zbiór tab label in Polish
- **WHEN** application language is Polish
- **THEN** tab label reads "Zbiór"

#### Scenario: Zbiór tab label in English
- **WHEN** application language is English
- **THEN** tab label reads "Harvest"

### Requirement: Harvest chart with events and cumulative modes
The "Zbiór" tab SHALL render a chart showing honey frames collected per hive in the apiary, with a global toggle between two modes: "Wydarzenia" (Events) showing daily frame counts as bars, and "Skumulowane" (Cumulative) showing running seasonal total as a line/area chart. Default mode SHALL be "Skumulowane".

#### Scenario: Default mode is Skumulowane
- **WHEN** user opens the "Zbiór" tab
- **THEN** chart displays in "Skumulowane" mode
- **AND** toggle shows "Skumulowane" as active

#### Scenario: Toggle to Wydarzenia mode
- **WHEN** user clicks "Wydarzenia" toggle option
- **THEN** chart switches to bar chart showing daily frame counts per hive
- **AND** toggle shows "Wydarzenia" as active

#### Scenario: Toggle back to Skumulowane mode
- **WHEN** user clicks "Skumulowane" toggle option
- **THEN** chart switches to line/area chart showing running total from season start
- **AND** toggle shows "Skumulowane" as active

### Requirement: Data source from Miodobranie action notes
The chart SHALL use existing "Miodobranie" action notes from `hives/{hiveId}/notes` (marker `[BeeLog akcja ula]`, key `[AKCJA] Miodobranie`, key `[RAMEK]` for frame count) as the data source. No new data collections or fields SHALL be created.

#### Scenario: Chart loads data from Miodobranie notes
- **WHEN** "Zbiór" tab is opened for an apiary
- **THEN** system loads notes with `[AKCJA] Miodobranie` from all hives in the apiary
- **AND** extracts date and `[RAMEK]` value from each note

#### Scenario: Note without RAMEK is ignored
- **WHEN** a "Miodobranie" note has no `[RAMEK]` key
- **THEN** that note is not included in chart data
- **AND** no error is shown

#### Scenario: Non-Miodobranie notes are ignored
- **WHEN** loading harvest data
- **THEN** notes with other `[AKCJA]` types (e.g., "Odkład bez matki", "Zsyaniec") are not included

### Requirement: Season definition is calendar year
The season for cumulative calculation SHALL be the calendar year (January 1 – December 31 of the current year). The chart SHALL show data from Jan 1 of the current year to today.

#### Scenario: Cumulative chart starts at Jan 1
- **WHEN** viewing "Skumulowane" mode in July 2026
- **THEN** chart X-axis starts at 2026-01-01
- **AND** running total begins at zero on 2026-01-01

#### Scenario: Events chart shows full year range
- **WHEN** viewing "Wydarzenia" mode
- **THEN** chart X-axis spans Jan 1 to Dec 31 of current year
- **AND** bars only appear on dates with harvest events

### Requirement: Daily aggregation of multiple events
Multiple "Miodobranie" notes on the same calendar day for the same hive SHALL be aggregated into a single daily sum for both chart modes.

#### Scenario: Two harvests same day aggregated in Wydarzenia
- **WHEN** hive has two "Miodobranie" notes on 2026-07-15 with 5 and 3 frames
- **THEN** "Wydarzenia" chart shows one bar on 2026-07-15 with value 8

#### Scenario: Two harvests same day aggregated in Skumulowane
- **WHEN** hive has two "Miodobranie" notes on 2026-07-15 with 5 and 3 frames
- **THEN** "Skumulowane" running total increases by 8 on 2026-07-15

### Requirement: All hives displayed with legend and filtering
The chart SHALL display all hives in the apiary simultaneously, each with a distinct color series. A legend SHALL allow toggling visibility of each hive's series by clicking the hive name (like varroa monitoring chart).

#### Scenario: All hives shown on chart
- **WHEN** apiary has 3 hives with harvest data
- **THEN** chart shows 3 series with different colors
- **AND** legend shows 3 hive names with color markers

#### Scenario: Click legend to filter hive
- **WHEN** user clicks a hive name in the legend
- **THEN** that hive's series is hidden from the chart
- **AND** legend shows the hive name in a disabled/muted style
- **AND** clicking again restores the series

### Requirement: Read-only view, no data entry
The "Zbiór" tab SHALL be read-only. New harvest entries SHALL be added via the existing "Miodobranie" action in the hive detail view ("Szybka notatka" section). The tab SHALL NOT contain forms, input fields, or save actions.

#### Scenario: No form in Zbiór tab
- **WHEN** user opens "Zbiór" tab
- **THEN** no input fields, date pickers, or save buttons are present
- **AND** only chart, toggle, legend, and info text are visible

#### Scenario: Info text explains data source
- **WHEN** user opens "Zbiór" tab
- **THEN** an info tooltip/text explains: "Wykres zbiera zbiory miodu z akcji „Miodobranie” we wszystkich ulach tej pasieki. Nowy zbiór dodasz w karcie ula, w sekcji „Szybka notatka”."

### Requirement: Chart info and accessibility
The chart SHALL have an info icon with tooltip explaining the data source and chart behavior. The chart SHALL be keyboard accessible, have visible focus states, and work in both light and dark modes.

#### Scenario: Info icon shows explanation
- **WHEN** user hovers/focuses the info icon
- **THEN** tooltip shows explanation in current language

#### Scenario: Chart accessible in dark mode
- **WHEN** application is in dark mode
- **THEN** chart colors, axes, grid, and text have sufficient contrast

#### Scenario: Chart responsive on narrow screens
- **WHEN** viewport width is 375px
- **THEN** chart fits without horizontal overflow
- **AND** legend wraps or scrolls if needed
