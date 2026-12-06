# Spec Delta

## MODIFIED Requirements

### Requirement: Mating Hive States and Lifecycle
Mating hives SHALL track queen development states and support transitions.

#### Scenario: State Transitions and Automation
- **WHEN** a mating hive transitions through states: Empty `(P)`, Bezmatek `(B)`, Z matecznikiem `(M)`, Matka wygryziona `(N)`, Potencjalnie nieunasienniona `(PNU)`, Matka unasienniona `(UNC)`, and Potencjalnie unasieniona czerwiąca `(PUNC)`
- **THEN** the system MUST prompt for required details (expected hatching date, breed/line, optional queen marking/opalitkowanie with color and number), automatically calculate expected mating date using configuration settings, and record state changes in a history log.

## ADDED Requirements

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