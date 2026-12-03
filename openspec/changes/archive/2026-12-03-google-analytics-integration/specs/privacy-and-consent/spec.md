# Capability Specification: Privacy and Consent (Google Analytics)

## ADDED Requirements

### Requirement: Conditional Firebase Analytics initialization and collection gating
THE APPLICATION SHALL initialize Firebase Analytics telemetry and enable data collection only when the user has granted optional analytics consent (`consentAnalytics: true`). When analytics consent is false, denied, or revoked, THE APPLICATION SHALL ensure that analytics collection is disabled (`setAnalyticsCollectionEnabled(false)`).

#### Scenario: Analytics collection enabled on consent
- **WHEN** user grants analytics consent via the consent banner or Settings toggle
- **THEN** Firebase Analytics initializes if needed and enables collection via `setAnalyticsCollectionEnabled(analytics, true)`

#### Scenario: Analytics collection disabled when consent is withheld or revoked
- **WHEN** user chooses essential-only cookies or revokes analytics consent in Settings
- **THEN** analytics collection remains disabled or is immediately disabled via `setAnalyticsCollectionEnabled(analytics, false)`
