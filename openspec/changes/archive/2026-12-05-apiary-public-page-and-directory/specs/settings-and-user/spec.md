# Spec Delta: Settings and User

## MODIFIED Requirements

### Requirement: Sectioned Settings and Feature Toggles
Settings SHALL be organized into sections including General, Commercial Apiaries, Mating Apiaries, Queen Rearing, and Public Beekeeper Profile, with information tooltips, user email, feature toggles, and queen-rearing defaults. All sections SHALL be independently collapsible, and the Public Beekeeper Profile section SHALL be expanded by default. All headings, labels, button text, and tooltips SHALL use the selected language.

#### Scenario: Configuration and Sections
- **WHEN** a user accesses settings
- **THEN** options MUST be grouped into sections: General, Commercial Apiaries, Mating Apiaries, Queen Rearing, and Public Beekeeper Profile, with information tooltips, independent optional feature toggles, user email display, the existing parameters for hatching-to-mating days (1-30) and max history events (10-60), and queen-rearing defaults for graft count, starter duration (1-10 days), isolation day, and emergence day.
- **AND** the Public Beekeeper Profile section MUST expose its own collapse/expand control before the General section.

#### Scenario: Public profile section is collapsible
- **WHEN** a user toggles the Public Beekeeper Profile section header
- **THEN** only that section's content hides or shows
- **AND** the toggle reports `aria-expanded="true"` when expanded and `"false"` when collapsed

#### Scenario: Persist queen-rearing visibility
- **GIVEN** queen rearing is available
- **WHEN** a user enables or disables its setting and signs in again
- **THEN** the selected value is restored for that user and does not change the mating-apiary or commercial-apiary settings

#### Scenario: Load settings created before the queen-rearing option
- **GIVEN** a user has saved settings that do not contain a queen-rearing value
- **WHEN** the application loads those settings
- **THEN** queen rearing defaults to disabled and the existing settings are preserved

#### Scenario: Disable a module without deleting its data
- **GIVEN** an optional module has saved user data
- **WHEN** the user disables that module
- **THEN** the module is hidden from primary navigation and its saved data remains available if the module is re-enabled

#### Scenario: Settings screen in English
- **GIVEN** the language is set to English
- **WHEN** a user opens Settings
- **THEN** all section titles, field labels, button labels, placeholder text, and tooltip strings MUST appear in English

#### Scenario: Settings screen in Polish
- **GIVEN** the language is set to Polish
- **WHEN** a user opens Settings
- **THEN** all section titles, field labels, button labels, placeholder text, and tooltip strings MUST appear in Polish

### Requirement: Collapsible Settings Sections
Each settings section SHALL be independently collapsible and expandable by the user.

#### Scenario: Default State — All Sections Expanded
- **WHEN** a user opens the Settings screen
- **THEN** all settings sections, including the Public Beekeeper Profile section, MUST be expanded and their content MUST be visible.

#### Scenario: Collapsing a Section
- **WHEN** a user clicks the toggle button (∧) of an expanded section
- **THEN** that section's content MUST be hidden and the button icon MUST change to ∨.

#### Scenario: Expanding a Collapsed Section
- **WHEN** a user clicks the toggle button (∨) of a collapsed section
- **THEN** that section's content MUST become visible and the button icon MUST change to ∧.

#### Scenario: Section Header Accessibility
- **WHEN** a section header button is rendered
- **THEN** it MUST carry an `aria-expanded` attribute set to `"true"` when expanded and `"false"` when collapsed.
