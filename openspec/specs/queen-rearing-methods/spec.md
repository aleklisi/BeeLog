# Queen Rearing Methods Specification

## Purpose

Defines the queen-rearing method choices available in Settings (Starter – Finisher, W bezmatku, Doolittle / Prata), their descriptions, and the resource requirements enforced for each method.

## Requirements

### Requirement: Configure queen rearing method in settings MUST be supported
In Settings under the Queen Rearing section, users SHALL be able to choose an active rearing method from:
- Starter – Finisher
- W bezmatku
- Doolittle / Prata

The chosen method MUST be saved to user settings and persisted across sessions.

#### Scenario: Select rearing method in settings
- **WHEN** user opens Queen Rearing settings and selects Starter – Finisher, W bezmatku, or Doolittle / Prata
- **THEN** the selected method becomes active in settings
- **AND** the choice is saved to user settings and retained across sessions

### Requirement: Short description of rearing method MUST be available via info icon
An informational icon/button `(i)` SHALL provide a concise description explaining the resource requirements for the rearing methods:
- Starter – Finisher requires both a starter and a finisher.
- W bezmatku requires only a starter before cell transfer to the incubator.
- Doolittle / Prata requires only a finisher.

#### Scenario: Read rearing method description from info icon
- **WHEN** user activates the `(i)` info icon in the Queen Rearing settings
- **THEN** a short description explains the required resources (starter, finisher, or incubator transfer)

### Requirement: Resource validation MUST match the active rearing method
The application SHALL enforce resource requirements according to the selected rearing method:
- Starter – Finisher requires both a starter and a finisher colony.
- W bezmatku requires a starter colony and does not require a finisher.
- Doolittle / Prata requires a finisher colony and does not require a starter.

#### Scenario: Resource requirements for W bezmatku
- **WHEN** the active rearing method is W bezmatku
- **THEN** a starter is required and no finisher is required

#### Scenario: Resource requirements for Doolittle / Prata
- **WHEN** the active rearing method is Doolittle / Prata
- **THEN** a finisher is required and no starter is required

#### Scenario: Resource requirements for Starter – Finisher
- **WHEN** the active rearing method is Starter – Finisher
- **THEN** both a starter and a finisher are required
