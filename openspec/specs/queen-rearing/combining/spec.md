# queen-rearing/combining Specification

## Purpose

Enables beekeepers to combine queen cells from multiple same-day breeding series into fewer frames during the starter/finisher stages, optimizing frame capacity usage while maintaining an audit trail of all combine operations as clickable series links.

## Requirements

### Requirement: Combine button placement for same-day series in starter
The system SHALL display a "Skomasuj" (Combine) button next to the "Przenieś do finishera" (Move to finisher) button in the **W_STARTERZE** detail section when at least one other series exists with the same graft date (`graftedAt` day) that is in **W_STARTERZE** or **W_FINISHERZE** status.

#### Scenario: Combine button appears next to Move to finisher
- **WHEN** a series has status **W_STARTERZE** and another series exists with the same graft date day in **W_STARTERZE** or **W_FINISHERZE**
- **THEN** the "Skomasuj" button is visible next to "Przenieś do finishera" in the series detail view

#### Scenario: Combine button appears for series in starter with same-day peer in starter
- **WHEN** a series has status **W_STARTERZE** and another series exists with the same graft date day in **W_STARTERZE**
- **THEN** the "Skomasuj" button is visible on the first series

#### Scenario: Combine button appears for series in starter with same-day peer in finisher
- **WHEN** a series has status **W_STARTERZE** and another series exists with the same graft date day in **W_FINISHERZE**
- **THEN** the "Skomasuj" button is visible on the first series

#### Scenario: Combine button does not appear when no same-day peer exists
- **WHEN** a series has status **W_STARTERZE** but no other series shares its graft date day in **W_STARTERZE** or **W_FINISHERZE**
- **THEN** the "Skomasuj" button is not visible

#### Scenario: Combine button does not appear for series not in starter
- **WHEN** a series has status **ZAPLANOWANA**, **W_FINISHERZE**, **W_CIEPLARCE**, or **ZAKONCZONA**
- **THEN** the "Skomasuj" button is not visible regardless of same-day peers

### Requirement: Combine popup lists eligible target series and asks for accepted cells
The system SHALL present a popup listing all eligible target series when "Skomasuj" is clicked, where eligible series share the same graft date day and are in **W_STARTERZE** or **W_FINISHERZE** status, excluding the source series itself. The popup SHALL ask for the number of accepted queen cells in the source series.

#### Scenario: Popup shows same-day series in starter and finisher
- **WHEN** user clicks "Skomasuj" on a series in **W_STARTERZE**
- **THEN** popup lists all other series with same graft date day in **W_STARTERZE** or **W_FINISHERZE**

#### Scenario: Popup excludes the source series
- **WHEN** user clicks "Skomasuj" on a series
- **THEN** the source series does not appear in the target selection list

#### Scenario: Popup excludes series in other statuses
- **WHEN** user clicks "Skomasuj" and same-day series exist in **ZAPLANOWANA**, **W_CIEPLARCE**, or **ZAKONCZONA**
- **THEN** those series do not appear in the target selection list

#### Scenario: Popup asks for accepted cells in the source series
- **WHEN** user opens the combine popup
- **THEN** the popup shows an input for the number of accepted queen cells in the source series

#### Scenario: Confirm requires a valid accepted cell count
- **WHEN** the accepted cell count is empty, not a number, below 0, or above the source series' graft count
- **THEN** the combine confirmation button is not available and a validation message is shown

### Requirement: Combined accepted cell count calculation
The system SHALL set the target series' `acceptedCount` to the sum of the accepted cells already recorded on the target series and the accepted cell count entered in the combine form for the source series. The target series' `graftCount` SHALL remain unchanged unless the new `acceptedCount` exceeds it, in which case `graftCount` SHALL be raised to the new `acceptedCount`.

#### Scenario: Target in finisher combines with source count from the form
- **WHEN** target series has `acceptedCount` 10 and the form reports 8 accepted cells for the source series
- **THEN** target series `acceptedCount` becomes 18

#### Scenario: Target in starter combines with source count from the form
- **WHEN** target series has no recorded `acceptedCount` and the form reports 6 accepted cells for the source series
- **THEN** target series `acceptedCount` becomes 6

#### Scenario: Graft count is raised when the sum exceeds it
- **WHEN** target series has `graftCount` 10 and the new `acceptedCount` is 18
- **THEN** target series `graftCount` becomes 18

#### Scenario: Multiple combine operations accumulate correctly
- **WHEN** combining series A (5 accepted cells) into B (5 accepted cells) → B becomes 10, then combining C (5 accepted cells) into B (10 accepted cells) → B becomes 15
- **THEN** final `acceptedCount` equals the sum of all combined series

### Requirement: Source series transitions to completed state
The system SHALL transition the source series to **ZAKONCZONA** status upon successful combine, as if its queens had already emerged, and SHALL record a reference to the target series in `combinedInto`.

#### Scenario: Source series status becomes ZAKONCZONA after combine
- **WHEN** user confirms combine of source series into target series
- **THEN** source series status changes to **ZAKONCZONA**

#### Scenario: Source series records the target series
- **WHEN** source series is combined into target series "2026/02"
- **THEN** source series `combinedInto` references the target series ID and number

#### Scenario: Source series resources are released
- **WHEN** source series transitions to **ZAKONCZONA** via combine
- **THEN** its starter and finisher colony assignments are released (available for other series)

#### Scenario: Source series completed-series counter increments
- **WHEN** source series transitions to **ZAKONCZONA** via combine
- **THEN** the starter colony's `completedSeries` counter increments by 1

### Requirement: Clickable combine audit trail
The system SHALL record combine relationships in the structured `combinedFrom` field on the target series and the `combinedInto` field on the source series. The series detail view SHALL display "Skomasowano z serią {NumerSerii}" for each `combinedFrom` entry and "Skomasowano do serii {NumerSerii}" for `combinedInto`, where the series number is a clickable link that navigates to the referenced series. The system SHALL NOT append these lines to the user-editable notes field.

#### Scenario: Target series shows clickable source series
- **WHEN** target series "2026/02" is combined with source series "2026/01"
- **THEN** target series detail view shows "Skomasowano z serią 2026/01" with "2026/01" as a clickable series link

#### Scenario: Source series shows clickable target series
- **WHEN** source series "2026/01" is combined into target series "2026/02"
- **THEN** source series detail view shows "Skomasowano do serii 2026/02" with "2026/02" as a clickable series link

#### Scenario: Clicking the linked number opens the other series
- **WHEN** user clicks the linked series number in the combine record
- **THEN** the app navigates to the detail view of the referenced series

#### Scenario: Multiple combines create multiple links
- **WHEN** target series undergoes combines with series "2026/05", then "2026/06", then "2026/07"
- **THEN** its detail view shows three "Skomasowano z serią" links in chronological order

#### Scenario: Combine record is not duplicated in notes
- **WHEN** a combine operation is confirmed
- **THEN** the target and source notes fields are left unchanged

### Requirement: Notes field editable by user
The system SHALL allow users to view and edit the notes field in the series detail view independently of the combine audit trail.

#### Scenario: Notes displayed in series detail
- **WHEN** user opens detail view of a series with notes
- **THEN** notes are visible in the detail view

#### Scenario: User can edit notes
- **WHEN** user modifies notes in series detail and saves
- **THEN** updated notes persist to the series
