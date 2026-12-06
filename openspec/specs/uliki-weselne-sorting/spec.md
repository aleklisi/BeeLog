# uliki-weselne-sorting Specification

## Purpose
Ensures mating nuclei (uliki weselne) in the trutowsk view are displayed sorted chronologically from oldest to newest based on the queen's emergence date (dzień wygryzienia matki).

## Requirements

### Requirement: Uliki weselne sorted by queen emergence date
The trutowsk view SHALL display the list of mating nuclei (uliki weselne) sorted in ascending order by the queen's emergence date (dzień wygryzienia matki), with the oldest (earliest date) first.

#### Scenario: List shows oldest nuclei first
- **WHEN** user views the trutowsk view with multiple uliki weselne having different queen emergence dates
- **THEN** the uliki are ordered from earliest emergence date to latest emergence date

#### Scenario: Nuclei with same emergence date maintain stable order
- **WHEN** multiple uliki weselne have the same queen emergence date
- **THEN** their relative order is stable (e.g., by creation date or ID as a tiebreaker)

#### Scenario: Nuclei without emergence date are handled consistently
- **WHEN** an ulik weselny has no queen emergence date recorded
- **THEN** it is placed at the end of the list (after all dated nuclei)
