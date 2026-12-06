# Spec Delta

## Purpose

Provides a collapsible "Zapotrzebowanie" section in the trutowsk (mating hive) view where beekeepers can calculate queen demand by entering the number of mated queens needed, optionally filtering by queen line, and optionally grouping results by mating hives.

## ADDED Requirements

### Requirement: Collapsible Zapotrzebowanie section in trutowsk view
The trutowsk view SHALL display a collapsible section labeled "Zapotrzebowanie" with a chevron indicator, using the same visual style as the "Ustawienia" section.

#### Scenario: Section is visible in trutowsk view
- **WHEN** user opens the trutowsk view
- **THEN** a collapsible section "Zapotrzebowanie" is rendered alongside other sections

#### Scenario: Section can be expanded and collapsed
- **WHEN** user clicks the "Zapotrzebowanie" header
- **THEN** the section toggles between expanded and collapsed state
- **AND** the chevron indicator rotates to reflect the state

### Requirement: Queen demand search with required queen count
The "Zapotrzebowanie" section SHALL provide an input field for the number of queens (liczba matek) which is required for the search.

#### Scenario: Search with valid queen count
- **WHEN** user enters a positive integer in the "liczba matek" field and triggers search
- **THEN** the system calculates and displays the demand result

#### Scenario: Search rejects empty queen count
- **WHEN** user triggers search without entering a value in "liczba matek"
- **THEN** the system shows a validation error indicating the field is required

#### Scenario: Search rejects non-positive queen count
- **WHEN** user enters zero or a negative number in "liczba matek" and triggers search
- **THEN** the system shows a validation error requiring a positive integer

### Requirement: Optional queen line filter
The "Zapotrzebowanie" section SHALL provide an optional input field for queen line (linia matek) to filter the demand calculation.

#### Scenario: Search with queen line filter
- **WHEN** user enters a value in "linia matek" field and triggers search with a valid queen count
- **THEN** the demand calculation filters results by the specified queen line

#### Scenario: Search without queen line filter
- **WHEN** user leaves "linia matek" empty and triggers search with a valid queen count
- **THEN** the demand calculation includes all queen lines

### Requirement: Optional grouping by mating hives
The "Zapotrzebowanie" section SHALL provide an optional checkbox "grupuj po trutowiskach" to group the demand results by mating hives.

#### Scenario: Search with grouping enabled
- **WHEN** user checks "grupuj po trutowiskach" and triggers search with a valid queen count
- **THEN** the demand results are grouped by mating hive (trutowisko)

#### Scenario: Search with grouping disabled
- **WHEN** user leaves "grupuj po trutowiskach" unchecked and triggers search with a valid queen count
- **THEN** the demand results are displayed as a flat list without grouping

### Requirement: Demand calculation results display
The "Zapotrzebowanie" section SHALL display the calculated demand results after a successful search.

#### Scenario: Results shown after successful search
- **WHEN** user triggers search with valid inputs
- **THEN** the demand results are rendered within the expanded "Zapotrzebowanie" section

#### Scenario: Results update on new search
- **WHEN** user modifies inputs and triggers search again
- **THEN** the displayed results are replaced with the new calculation