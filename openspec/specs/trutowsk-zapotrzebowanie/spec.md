# trutowsk-zapotrzebowanie Specification

## Purpose
Provides the mating apiaries list view split into two tabs: "Trutowiska" (list of mating apiary cards) and "Zapotrzebowanie" (queen demand calculator with search form and results), replacing the former collapsible "Zapotrzebowanie" section. The single mating apiary detail view SHALL NOT display these tabs or the demand section.

## Requirements

### Requirement: Trutowiska / Zapotrzebowanie tabs on mating apiaries list
The mating apiaries list view SHALL display two tabs labeled "Trutowiska" and "Zapotrzebowanie" directly below the page header. The "Trutowiska" tab shows the mating apiary cards; the "Zapotrzebowanie" tab shows the queen demand search form and results. The tabs replace the former collapsible "Zapotrzebowanie" section.

#### Scenario: Two tabs visible on mating apiaries list
- **WHEN** user opens the mating apiaries list view
- **THEN** two tabs "Trutowiska" and "Zapotrzebowanie" are rendered (`data-testid="trutowsk-tab-trutowiska"` and `"trutowsk-tab-zapotrzebowanie"`)
- **AND** no collapsible `collapsibleSection` "Zapotrzebowanie" is rendered

#### Scenario: Default active tab is Trutowiska
- **WHEN** user opens the mating apiaries list view
- **THEN** the "Trutowiska" tab is active and the list of mating apiary cards is displayed
- **AND** the "Zapotrzebowanie" tab content is hidden

#### Scenario: Switching to Zapotrzebowanie tab
- **WHEN** user clicks the "Zapotrzebowanie" tab
- **THEN** the "Zapotrzebowanie" tab becomes active and the demand search form (queen count, search mode, search button) is displayed
- **AND** the list of mating apiary cards is hidden

#### Scenario: Switching back to Trutowiska tab
- **WHEN** user switches to the "Zapotrzebowanie" tab and then clicks the "Trutowiska" tab
- **THEN** the "Trutowiska" tab becomes active and the list of mating apiary cards is displayed
- **AND** the demand form is hidden

### Requirement: Trutowiska tab content
The "Trutowiska" tab SHALL display the list of mating apiary cards, including loading and empty states. The page header and the "Dodaj pasieczysko" button remain above the tab bar. This view does not include the hive state filter or "Pokaż więcej" pagination, which belong to the single mating apiary hive list.

#### Scenario: Trutowiska tab shows mating apiary cards
- **WHEN** user is on the "Trutowiska" tab
- **THEN** mating apiary cards are displayed
- **AND** the demand form is hidden

### Requirement: Queen demand search on Zapotrzebowanie tab
The "Zapotrzebowanie" tab SHALL provide an input field for the number of queens (liczba matek) which is required for the search.

#### Scenario: Search with valid queen count
- **WHEN** user enters a positive integer in the "liczba matek" field on the "Zapotrzebowanie" tab and triggers search
- **THEN** the system calculates and displays the demand result across all mating apiaries

#### Scenario: Search rejects empty queen count
- **WHEN** user triggers search without entering a value in "liczba matek"
- **THEN** the system shows a validation error indicating the field is required

#### Scenario: Search rejects non-positive queen count
- **WHEN** user enters zero or a negative number in "liczba matek" and triggers search
- **THEN** the system shows a validation error requiring a positive integer

### Requirement: Search type selector
The "Zapotrzebowanie" tab SHALL provide a required selector offering two search modes:
1. "szukamy uliki/miejsce na poddanie mateczników/matek nieunasiennionych" — find mating nuclei/places to accept queen cells or unmated queens.
2. "szukamy matek unasiennionych czerwiących do zabrania" — find mated laying queens (UNC) to take.

#### Scenario: Search mode selected
- **WHEN** user selects one of the two search modes and triggers search with a valid queen count
- **THEN** the demand calculation uses the selected search mode to determine which mating nuclei qualify

#### Scenario: Search rejected without mode
- **WHEN** user triggers search without selecting a search mode
- **THEN** the system shows a validation error requiring a search mode selection

### Requirement: Include PUNC option for UNC search
When the search mode is "szukamy matek unasiennionych czerwiących do zabrania", the "Zapotrzebowanie" tab SHALL provide an optional checkbox "uwzględnij też PUNC" to also include mating nuclei in the `punc` state in the results.

#### Scenario: PUNC included
- **WHEN** user checks "uwzględnij też PUNC" and triggers search in UNC mode
- **THEN** the demand results include both UNC (`matka_czerwi`) and PUNC (`punc`) mating nuclei

#### Scenario: PUNC excluded
- **WHEN** user leaves "uwzględnij też PUNC" unchecked and triggers search in UNC mode
- **THEN** the demand results include only UNC (`matka_czerwi`) mating nuclei

#### Scenario: PUNC option not shown for unmated search
- **WHEN** the search mode is "szukamy uliki/miejsce na poddanie mateczników/matek nieunasiennionych"
- **THEN** the "uwzględnij też PUNC" checkbox is not displayed

### Requirement: Optional grouping by mating apiary
The "Zapotrzebowanie" tab SHALL provide an optional checkbox "grupuj po trutowiskach" to group the demand results by mating apiary (`apiaryId`).

#### Scenario: Search with grouping enabled
- **WHEN** user checks "grupuj po trutowiskach" and triggers search with a valid queen count
- **THEN** the demand results are grouped by mating apiary
- **AND** each group header displays the mating apiary name directly without a "Grupa:" prefix and shows the group total

#### Scenario: Search with grouping disabled
- **WHEN** user leaves "grupuj po trutowiskach" unchecked and triggers search with a valid queen count
- **THEN** the demand results are displayed as a flat list without grouping
- **AND** each item displays the mating apiary name as `Trutowisko: <name>`

### Requirement: Demand calculation results display and navigation
The "Zapotrzebowanie" tab SHALL display the calculated demand results after a successful search without filtering by queen line. Each result item SHALL show the queen's breed and line (`Rasa i linia matki: <breedLine>`) when a queen is present (`hasQueen`), and SHALL be a clickable `ui-btn-secondary` button that navigates directly to the mating hive's detail view (`UlikDetailView`).

#### Scenario: Results show queen breed and line when present
- **WHEN** user triggers search with valid inputs and a matching mating hive has a queen with a breed/line
- **THEN** the result item displays `Rasa i linia matki: <breedLine>` alongside the mating hive name and match reason

#### Scenario: Clicking a result item navigates to mating hive detail
- **WHEN** user clicks a mating hive button in the demand results
- **THEN** the application navigates to `UlikDetailView` for that mating hive and loads its mating apiary's hives

#### Scenario: Results update on new search
- **WHEN** user modifies inputs and triggers search again
- **THEN** the displayed results are replaced with the new calculation
