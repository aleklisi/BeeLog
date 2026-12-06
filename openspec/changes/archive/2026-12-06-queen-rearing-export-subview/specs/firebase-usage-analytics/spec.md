# Spec Delta

## ADDED Requirements

### Requirement: Track queen rearing export subview visits
When analytics consent is granted, selecting the Queen Rearing „Eksport” subview SHALL emit a `feature_used` event with `section: "queen_rearing"` and `action: "view_export"`. Selecting other Queen Rearing subviews SHALL NOT emit `view_export`.

#### Scenario: Export subview selection is tracked
- **GIVEN** analytics consent is granted
- **WHEN** the user selects the „Eksport” subview in Queen Rearing
- **THEN** the application logs `feature_used` with `section: "queen_rearing"` and `action: "view_export"`

#### Scenario: Other subviews do not emit the export action
- **GIVEN** analytics consent is granted
- **WHEN** the user selects the „Lista serii”, „Kalendarz prac” or „Zestawienia” subview
- **THEN** the application does not log `feature_used` with `action: "view_export"`

#### Scenario: No export tracking without consent
- **GIVEN** analytics consent is not granted
- **WHEN** the user selects the „Eksport” subview in Queen Rearing
- **THEN** the application does not emit the `feature_used` event
