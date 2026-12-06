# firebase-usage-analytics Specification

## Purpose
Defines consent-gated Google Firebase Analytics usage and geographic telemetry for BeeLog across Queen Rearing, Mating Hives Management, Commercial Hives Management, and Settings, with strict PII exclusion and graceful degradation when analytics is unsupported or blocked.

## Requirements

### Requirement: Measure user geographic origin and language via Firebase Analytics
When analytics consent is granted (`consentAnalytics: true`), the application SHALL enable Firebase Analytics geographic reporting (country, region, and city derived by Google Analytics from request metadata without storing raw IP addresses or requesting browser GPS permissions) and SHALL record the user's active application language (`pl` or `en`) as a non-identifying analytics user property (`app_language`).

#### Scenario: Geographic and language telemetry active with consent
- **GIVEN** the user has granted optional analytics consent (`consentAnalytics: true`)
- **AND** Firebase Analytics is supported in the current browser
- **WHEN** the application initializes or the user switches the application language
- **THEN** Firebase Analytics collection is enabled so GA4 records standard country/region/city dimensions
- **AND** the application sets the `app_language` user property to `"pl"` or `"en"`

#### Scenario: Geographic and language telemetry suppressed without consent
- **GIVEN** the user has not granted analytics consent or has revoked it (`consentAnalytics: false`)
- **WHEN** the application initializes or the user switches the application language
- **THEN** the application MUST NOT invoke `logEvent` or `setUserProperties`
- **AND** Firebase Analytics collection remains disabled

### Requirement: Track usage of core application sections
When analytics consent is granted, the application SHALL emit section-view analytics events (`app_section_view` / `screen_view`) whenever the user navigates to a primary functional area, distinguishing **Queen Rearing** (`queen_rearing`), **Mating Hives Management** (`mating_hives`), **Commercial Hives Management** (`commercial_hives` / *ule towarowe*), and **Settings** (`settings`).

#### Scenario: User navigates to Queen Rearing
- **GIVEN** analytics consent is granted and Queen Rearing is enabled
- **WHEN** the user opens the Queen Rearing view
- **THEN** the application logs a section-view event with `section: "queen_rearing"`

#### Scenario: User navigates to Mating Hives Management
- **GIVEN** analytics consent is granted and Mating Apiaries is enabled
- **WHEN** the user opens Mating Apiaries (`trutowisko`) or a mating apiary's hive list
- **THEN** the application logs a section-view event with `section: "mating_hives"`

#### Scenario: User navigates to Commercial Hives Management (Ule Towarowe)
- **GIVEN** analytics consent is granted and Commercial Apiaries is enabled
- **WHEN** the user opens Commercial Apiaries (`towarowe`) or a commercial apiary's hive list
- **THEN** the application logs a section-view event with `section: "commercial_hives"`

#### Scenario: Repeated state updates do not duplicate section views
- **GIVEN** the user is already viewing Commercial Hives Management
- **WHEN** an unrelated state update occurs without changing the active view
- **THEN** the application MUST NOT emit a duplicate section-view event

### Requirement: Track key feature actions within each beekeeping module
When analytics consent is granted, the application SHALL emit `feature_used` events with `section` and `action` parameters for key domain workflows in Queen Rearing, Mating Hives Management, and Commercial Hives Management, and SHALL record which modules are enabled for the session (`uses_queen_rearing`, `uses_mating_hives`, `uses_commercial_hives`).

#### Scenario: Queen Rearing action is tracked
- **GIVEN** analytics consent is granted
- **WHEN** the user creates a rearing batch, updates a batch stage, manages rearing resources, or exports a batch schedule
- **THEN** the application logs `feature_used` with `section: "queen_rearing"` and the corresponding normalized `action` name

#### Scenario: Mating Hives Management action is tracked
- **GIVEN** analytics consent is granted
- **WHEN** the user creates a mating apiary, adds a mating hive, logs an inspection, or updates a queen status
- **THEN** the application logs `feature_used` with `section: "mating_hives"` and the corresponding normalized `action` name

#### Scenario: Commercial Hives Management action is tracked
- **GIVEN** analytics consent is granted
- **WHEN** the user creates a commercial apiary, adds a commercial hive, logs an inspection, or reorders commercial hives
- **THEN** the application logs `feature_used` with `section: "commercial_hives"` and the corresponding normalized `action` name

#### Scenario: Module enablement snapshot is recorded on session load
- **GIVEN** analytics consent is granted and an authenticated user's settings load
- **WHEN** the enabled modules configuration is applied
- **THEN** the application updates analytics user properties `uses_queen_rearing`, `uses_mating_hives`, and `uses_commercial_hives` to `"true"` or `"false"`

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

### Requirement: Exclude PII and fail gracefully when analytics is unavailable
All Firebase Analytics event payloads and user properties MUST exclude personally identifiable information (user IDs, email addresses, apiary names, hive names, inspection notes, NFC identifiers, or GPS coordinates), and unsupported browsers or blocked network requests MUST NOT disrupt application behavior.

#### Scenario: Event payloads contain no PII
- **GIVEN** analytics consent is granted
- **WHEN** the user creates or inspects a hive named `"Pasieka Jana #12"`
- **THEN** the emitted `feature_used` event contains only normalized `section` and `action` identifiers and MUST NOT include `"Pasieka Jana #12"`, user email, or UID

#### Scenario: Analytics unsupported or blocked
- **GIVEN** `isSupported()` resolves to `false` or Firebase Analytics throws an error
- **WHEN** the user navigates or performs actions in any module
- **THEN** the application silently ignores the telemetry failure and completes the user action normally
