# Spec Delta

## Purpose

Enables beekeepers to combine queen cells from multiple same-day breeding series into fewer frames during the starter/finisher stages, optimizing frame capacity usage while maintaining an audit trail of all combine operations.

## ADDED Requirements

### Requirement: Combine button visibility for same-day series in starter
The system SHALL display a "Skomasuj" (Combine) button on a series in **W_STARTERZE** status when at least one other series exists with the same graft date (`graftedAt` day) that is in **W_STARTERZE** or **W_FINISHERZE** status.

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

### Requirement: Combine popup lists eligible target series
The system SHALL present a popup listing all eligible target series when "Skomasuj" is clicked, where eligible series share the same graft date day and are in **W_STARTERZE** or **W_FINISHERZE** status, excluding the source series itself.

#### Scenario: Popup shows same-day series in starter and finisher
- **WHEN** user clicks "Skomasuj" on a series in **W_STARTERZE**
- **THEN** popup lists all other series with same graft date day in **W_STARTERZE** or **W_FINISHERZE**

#### Scenario: Popup excludes the source series
- **WHEN** user clicks "Skomasuj" on a series
- **THEN** the source series does not appear in the target selection list

#### Scenario: Popup excludes series in other statuses
- **WHEN** user clicks "Skomasuj" and same-day series exist in **ZAPLANOWANA**, **W_CIEPLARCE**, or **ZAKONCZONA**
- **THEN** those series do not appear in the target selection list

### Requirement: Combined graft count calculation
The system SHALL set the target series' `graftCount` to the maximum of: (a) the breeding frame's `larvaeCount` (frame capacity) and (b) the sum of `graftCount` from both the source and target series.

#### Scenario: Sum of graft counts exceeds frame capacity
- **WHEN** combining two series with `graftCount` 10 each, frame `larvaeCount` 24
- **THEN** target series `graftCount` becomes 24 (max of 24 and 20)

#### Scenario: Sum of graft counts within frame capacity
- **WHEN** combining two series with `graftCount` 5 each, frame `larvaeCount` 24
- **THEN** target series `graftCount` becomes 10 (max of 24 and 10)

#### Scenario: Multiple combine operations accumulate correctly
- **WHEN** combining series A (5) into B (5) → B becomes 10, then combining C (5) into B (10) → B becomes 15
- **THEN** final `graftCount` equals sum of all combined series, capped at frame capacity

### Requirement: Source series transitions to completed state
The system SHALL transition the source series to **ZAKONCZONA** status upon successful combine, as if its queens had already emerged.

#### Scenario: Source series status becomes ZAKONCZONA after combine
- **WHEN** user confirms combine of source series into target series
- **THEN** source series status changes to **ZAKONCZONA**

#### Scenario: Source series resources are released
- **WHEN** source series transitions to **ZAKONCZONA** via combine
- **THEN** its starter and finisher colony assignments are released (available for other series)

#### Scenario: Source series completed-series counter increments
- **WHEN** source series transitions to **ZAKONCZONA** via combine
- **THEN** the starter colony's `completedSeries` counter increments by 1

### Requirement: Audit trail in notes field
The system SHALL append a note "Skomosaowano z serią {NumerSerii}" to the target series' notes field on each combine operation, preserving existing notes.

#### Scenario: Note appended on first combine
- **WHEN** target series has empty notes and combine occurs with source series "2026/05"
- **THEN** target notes become "Skomosaowano z serią 2026/05"

#### Scenario: Note appended to existing notes
- **WHEN** target series has notes "Initial note" and combine occurs with source series "2026/05"
- **THEN** target notes become "Initial note\nSkomosaowano z serią 2026/05"

#### Scenario: Multiple combines create multiple note lines
- **WHEN** target series undergoes combines with series "2026/05", then "2026/06", then "2026/07"
- **THEN** notes contain three "Skomosaowano z serią" lines in chronological order

### Requirement: Notes field editable by user
The system SHALL allow users to view and edit the notes field in the series detail view.

#### Scenario: Notes displayed in series detail
- **WHEN** user opens detail view of a series with notes
- **THEN** notes are visible in the detail view

#### Scenario: User can edit notes
- **WHEN** user modifies notes in series detail and saves
- **THEN** updated notes persist to the series