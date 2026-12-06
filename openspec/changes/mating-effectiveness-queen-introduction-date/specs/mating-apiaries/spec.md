# Spec Delta

## MODIFIED Requirements

### Requirement: Mating Hive States and Lifecycle
Mating hives SHALL track queen development states and support transitions, including the date when a queen was introduced to the mating hive.

#### Scenario: State Transitions and Automation
- **WHEN** a mating hive transitions through states: Empty `(P)`, Bezmatek `(B)`, Z matecznikiem `(M)`, Matka wygryziona `(N)`, and Matka unasienniona `(UNC)`
- **THEN** the system MUST prompt for required details (expected hatching date, breed/line, optional queen marking/opalitkowanie with color and number), automatically calculate expected mating date using configuration settings, and record state changes in a history log.

#### Scenario: Record queen introduction date
- **WHEN** a user introduces a queen to a mating hive (transitions from Empty (P) or Bezmatek (B) to Z matecznikiem (M))
- **THEN** the system MUST record the introduction date in the `queenIntroducedAt` field of the mating hive
- **AND** the date MUST be editable by the user in the mating hive detail view

#### Scenario: Queen introduction date is optional for existing hives
- **WHEN** viewing an existing mating hive without a recorded introduction date
- **THEN** the system MUST allow setting the introduction date retroactively
- **AND** if not set, the system MAY use expectedHatchDate or state transition date to M as fallback for calculations

### Requirement: Timeline and History
The system MUST visualize time progression and maintain historical state changes for mating hives, including the queen introduction date on the timeline.

#### Scenario: Timeline Axis and History Log
- **WHEN** viewing a mating hive
- **THEN** an interactive timeline axis MUST highlight key periods (now to hatching, hatching to mating, and post-mating danger zone) in distinct colors, and a timestamped history log MUST display state transitions sorted from newest to oldest up to the configured maximum history limit.

#### Scenario: Timeline color legend explains expected queen status
- **WHEN** a user views the mating-hive list timeline and opens its information control
- **THEN** a legend MUST explain that the pre-hatching yellow period means a queen is expected to emerge, the hatching-to-expected-mating yellow period means she is expected to mature and mate, the green period means she should already be mated, and the red period means mating has been overdue beyond the 30-day post-hatching deadline.

#### Scenario: Timeline information is available without opening the legend
- **WHEN** a user views the mating-hive list timeline
- **THEN** an information control labelled for assistive technology MUST be visible beside its heading and MUST reveal or hide the color legend when activated.

#### Scenario: Timeline shows queen introduction date
- **WHEN** viewing a mating hive timeline
- **THEN** the timeline MUST display a marker for the queen introduction date (queenIntroducedAt)
- **AND** the period from introduction to expected mating date MUST be visually distinct

## ADDED Requirements

### Requirement: Insemination Effectiveness Metrics
The system SHALL calculate and display insemination effectiveness metrics based on the queen introduction date.

#### Scenario: Calculate insemination success rate by time since introduction
- **GIVEN** mating hives with recorded queen introduction dates and current states
- **WHEN** calculating insemination effectiveness metrics
- **THEN** the system MUST group hives by time elapsed since queen introduction (0-7 days, 7-14 days, 14-21 days, 21-30 days, 30+ days)
- **AND** for each group, calculate the insemination success rate as: (hives in UNC state) / (hives in M, N, UNC states) * 100
- **AND** hives without a recorded introduction date MUST be excluded from time-based grouping but included in overall rate

#### Scenario: Calculate average time to insemination
- **GIVEN** mating hives that have reached UNC state with recorded introduction dates
- **WHEN** calculating average time to insemination
- **THEN** the system MUST compute the average number of days from queenIntroducedAt to the date of transition to UNC state
- **AND** hives without introduction date or not yet inseminated MUST be excluded from this calculation

#### Scenario: Display insemination distribution over time
- **GIVEN** mating hives with recorded introduction dates
- **WHEN** displaying the performance view for mating apiaries
- **THEN** the system MUST show a distribution chart/table of insemination events by days since introduction
- **AND** the visualization MUST distinguish between successful inseminations (UNC) and overdue/unsuccessful (M, N past 30 days)

### Requirement: CSV Export Includes Introduction Date Metrics
CSV export of mating apiary performance SHALL include the new insemination effectiveness metrics based on introduction date.

#### Scenario: Export CSV with introduction date columns
- **WHEN** exporting mating apiary performance to CSV
- **THEN** the CSV MUST include columns for: queen introduction date, days since introduction, insemination status by time bucket
- **AND** the export MUST include summary rows with time-based success rates

### Requirement: Queen Introduction Date Field
Mating hives SHALL have an optional field to record the date when a queen was introduced to the mating hive.

#### Scenario: Set queen introduction date during state transition
- **WHEN** a user transitions a mating hive to Z matecznikiem (M) state
- **THEN** the system SHOULD prompt for the queen introduction date (defaulting to today)
- **AND** the date MUST be stored in ISO 8601 format (YYYY-MM-DD)

#### Scenario: Edit queen introduction date
- **WHEN** a user edits a mating hive details
- **THEN** the system MUST allow viewing and modifying the queen introduction date
- **AND** clearing the date MUST be allowed (setting to empty/null)

#### Scenario: Introduction date validation
- **WHEN** setting a queen introduction date
- **THEN** the date MUST not be in the future relative to current date
- **AND** the date MUST not be before the mating hive creation date (if known)