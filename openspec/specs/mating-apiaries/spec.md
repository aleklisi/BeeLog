# Mating Apiaries

## Purpose
Manages mating apiaries (trutowiska) and mating hives (uliki weselne), their lifecycle states, timelines, tracking, and history.

## Requirements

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

### Requirement: Moving Mating Hives
Users SHALL be able to relocate mating hives between mating apiaries.

#### Scenario: Relocation and Back Navigation
- **WHEN** a mating hive is moved from Mating Apiary A to Mating Apiary B
- **THEN** it MUST be reassigned to Apiary B and the back button navigation MUST correctly return to the current apiary view.

#### Scenario: Back Navigation from an Existing NFC Link
- **WHEN** a user opens a mating hive through its existing NFC link after it has been moved to another apiary
- **THEN** the detail view MUST use the apiary where the hive currently resides, and the back button MUST return to that apiary.

### Requirement: Korpusowy Mating Hives
Mating hives SHALL support marking a mating hive as korpusowy and tracking its number of korpusy.

#### Scenario: Configure Korpusowy Status and Count
- **WHEN** a user creates or edits a mating hive
- **THEN** they MUST be able to toggle whether the hive is korpusowy and configure its number of korpusy.
- **AND** when the hive is korpusowy, it MUST have at least one korpus and its current korpus count MUST be visible in the hive details, similarly to frame counts for leżak hives.
- **AND** a mating hive of type "Mini plus" MUST default to korpusowy.

### Requirement: Identify mating hives requiring attention
The mating-apiary hive list SHALL show a red exclamation mark on the right side of each hive row when that hive requires attention, and the mark SHALL reveal the reason on hover or keyboard focus. When more than one attention condition is met simultaneously, all reasons SHALL be shown together (separated by " / ") in the tooltip and accessible label.

#### Scenario: Hive without a queen requires attention
- **GIVEN** a hive is in the Bezmatek state
- **WHEN** the user views the mating-apiary hive list
- **THEN** the hive row shows a red exclamation mark whose explanation says that the hive has no queen

#### Scenario: Expected emergence due today or overdue requires attention
- **GIVEN** a hive is in the Matecznik state and its expected emergence date is today or earlier
- **WHEN** the user views the mating-apiary hive list
- **THEN** the hive row shows a red exclamation mark whose explanation asks the user to check whether the queen emerged

#### Scenario: Expected mating due today or overdue requires attention
- **GIVEN** a hive is in the Matka wygryziona state and its expected mating date is today or earlier
- **WHEN** the user views the mating-apiary hive list
- **THEN** the hive row shows a red exclamation mark whose explanation says the expected mating date has passed

#### Scenario: Overdue 30-day insemination deadline requires attention
- **GIVEN** a hive is in the Matecznik (M) or Matka wygryziona (N) state
- **AND** more than 30 days have passed since the expected emergence date
- **WHEN** the user views the mating-apiary hive list
- **THEN** the hive row shows a red exclamation mark whose explanation says the 30-day insemination deadline has passed and the queen is still uninseminated

#### Scenario: Multiple conditions show all reasons
- **GIVEN** a hive meets more than one attention condition simultaneously (e.g. overdue expected mating date AND past 30-day insemination deadline)
- **WHEN** the user views the mating-apiary hive list
- **THEN** the hive row shows a single red exclamation mark whose tooltip and accessible label contain all applicable reasons joined by " / "

#### Scenario: Hive without a due or overdue condition has no attention mark
- **GIVEN** a hive is not in the Bezmatek state and any applicable expected date is after today
- **WHEN** the user views the mating-apiary hive list
- **THEN** the hive row does not show an attention mark

### Requirement: Mating apiary indicates hives requiring immediate attention
The mating-apiary card SHALL show a red exclamation mark when at least one mating hive in that apiary has an active attention condition, and the mark SHALL expose the names of all such hives on hover or keyboard focus.

#### Scenario: Apiary with one attention-required hive
- **GIVEN** a mating apiary contains a hive whose existing attention rules require action
- **WHEN** the user views the apiary list
- **THEN** the apiary card shows one red exclamation mark and its tooltip and accessible label contain the name of that hive

#### Scenario: Apiary with multiple attention-required hives
- **GIVEN** a mating apiary contains multiple hives whose existing attention rules require action
- **WHEN** the user hovers over or focuses the apiary alert
- **THEN** the tooltip and accessible label contain every affected hive name in the apiary's current hive-list order

#### Scenario: Apiary without attention-required hives
- **GIVEN** no hive in a mating apiary has an active attention condition
- **WHEN** the user views the apiary list
- **THEN** the apiary card does not show the red exclamation mark

#### Scenario: Alert is available by keyboard
- **GIVEN** a mating apiary has at least one attention-required hive
- **WHEN** the user moves keyboard focus to the apiary alert
- **THEN** the same affected-hive name list is available through the alert's accessible name and native tooltip without opening the apiary

#### Scenario: Commercial apiaries are unaffected
- **GIVEN** a commercial apiary is shown on the apiary list
- **WHEN** the user views the commercial apiary card
- **THEN** the card does not show a mating-hive attention alert

### Requirement: Mating-hive list can show only hives requiring action
The mating-apiary hive list SHALL provide an unchecked `Tylko wymagające akcji` checkbox that filters the visible hives by the existing attention rules when selected.

#### Scenario: Default list shows all hives
- **WHEN** the user opens a mating-apiary hive list
- **THEN** the checkbox is unchecked and the list shows the same hives as the current view, subject only to any existing state filter

#### Scenario: Action-only filter is enabled
- **WHEN** the user checks `Tylko wymagające akcji`
- **THEN** the list shows only hives whose current state or dates require action according to the existing attention rules
- **AND** hives that do not require action are hidden

#### Scenario: Due today is included
- **GIVEN** a hive has an applicable expected hatching or mating date equal to the current date
- **WHEN** the action-only filter is checked
- **THEN** that hive is shown as requiring action

#### Scenario: Overdue hives are included
- **GIVEN** a hive has an applicable expected hatching or mating date before the current date
- **WHEN** the action-only filter is checked
- **THEN** that hive is shown as requiring action

#### Scenario: Queenless hive is included
- **GIVEN** a hive is in the `Bezmatek` state
- **WHEN** the action-only filter is checked
- **THEN** that hive is shown as requiring action regardless of missing dates

#### Scenario: Action-only filter combines with state filter
- **GIVEN** the user has selected both an action-only filter and a specific hive state
- **WHEN** the list is rendered
- **THEN** only hives matching both conditions are shown

#### Scenario: Turning the filter off restores the list
- **WHEN** the user unchecks `Tylko wymagające akcji`
- **THEN** the list again shows all hives allowed by the selected state filter, including hives with future dates

### Requirement: Automatic entry into Potentially Unmated (PNU)
When a mating hive is in the Matecznik `(M)` state and the expected hatching date is reached, the system SHALL automatically transition the hive into the Potentially Unmated `(PNU)` state and record the change in the history log.

#### Scenario: Hatching term reached while in Matecznik
- **GIVEN** a mating hive is in the Matecznik `(M)` state with an expected hatching date
- **WHEN** the current date reaches or passes the expected hatching date
- **THEN** the hive automatically enters the Potentially Unmated `(PNU)` state and a timestamped history entry is recorded

#### Scenario: Hatching term not yet reached
- **GIVEN** a mating hive is in the Matecznik `(M)` state with an expected hatching date after the current date
- **WHEN** the state is evaluated
- **THEN** the hive remains in the Matecznik `(M)` state

### Requirement: Automatic entry into Potentially Mated Laying (PUNC)
When a mating hive is in the Matka wygryziona `(N)`, Matecznik `(M)`, or Potentially Unmated `(PNU)` state and the expected mating date is reached, the system SHALL automatically transition the hive into the Potentially Mated Laying `(PUNC)` state and record the change in the history log.

#### Scenario: Mating term reached from an eligible state
- **GIVEN** a mating hive is in the Matka wygryziona `(N)`, Matecznik `(M)`, or Potentially Unmated `(PNU)` state with an expected mating date
- **WHEN** the current date reaches or passes the expected mating date
- **THEN** the hive automatically enters the Potentially Mated Laying `(PUNC)` state and a timestamped history entry is recorded

#### Scenario: Mating term not yet reached
- **GIVEN** a mating hive is in an eligible state with an expected mating date after the current date
- **WHEN** the state is evaluated
- **THEN** the hive remains in its current state

### Requirement: Transitions from Potentially Unmated (PNU)
From the Potentially Unmated `(PNU)` state the system SHALL allow every transition available from the Matka wygryziona `(N)` state, and SHALL additionally allow confirming the queen as `(N)`.

#### Scenario: Confirm the queen emerged
- **GIVEN** a mating hive is in the Potentially Unmated `(PNU)` state
- **WHEN** the user confirms the queen emerged
- **THEN** the hive transitions to Matka wygryziona `(N)` and the change is recorded in the history log

#### Scenario: Queen mated
- **GIVEN** a mating hive is in the Potentially Unmated `(PNU)` state
- **WHEN** the user records that the queen mated
- **THEN** the hive transitions to Matka unasienniona `(UNC)` and the change is recorded in the history log

#### Scenario: Queen failed or hive emptied
- **GIVEN** a mating hive is in the Potentially Unmated `(PNU)` state
- **WHEN** the user records that the queen failed or empties the hive
- **THEN** the hive transitions to Bezmatek `(B)` or Empty `(P)` respectively and the change is recorded in the history log

### Requirement: Transitions from Potentially Mated Laying (PUNC)
From the Potentially Mated Laying `(PUNC)` state the system SHALL allow every transition available from the Matka unasienniona `(UNC)` state, and SHALL additionally allow confirming the queen as `(UNC)`.

#### Scenario: Confirm the queen is mated and laying
- **GIVEN** a mating hive is in the Potentially Mated Laying `(PUNC)` state
- **WHEN** the user confirms the queen is mated and laying
- **THEN** the hive transitions to Matka unasienniona `(UNC)` and the change is recorded in the history log

#### Scenario: Queen removed or hive emptied
- **GIVEN** a mating hive is in the Potentially Mated Laying `(PUNC)` state
- **WHEN** the user removes the queen or empties the hive
- **THEN** the hive transitions to Bezmatek `(B)` or Empty `(P)` respectively and the change is recorded in the history log

### Requirement: Existing manual transitions are preserved
The manual state-transition actions available before this change SHALL remain available alongside the new `(PNU)` and `(PUNC)` states.

#### Scenario: Manual transitions still offered
- **WHEN** the user views a mating hive in the Matecznik `(M)` or Matka wygryziona `(N)` state
- **THEN** the previously available manual transition actions are still presented in addition to any automatic transitions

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
