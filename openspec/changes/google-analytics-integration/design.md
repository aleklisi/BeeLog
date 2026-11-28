# Design: Google Analytics Integration

## Context
BeeLog includes privacy and consent management allowing users to opt-in or opt-out of optional analytics (`consentAnalytics`). Firebase Analytics SDK is included in project dependencies and configured with a measurement ID, but is not yet initialized or gated by user consent.

## Goals / Non-Goals

**Goals:**
- Initialize Firebase Analytics respecting the user's initial consent state (`consentAnalytics`).
- Dynamically enable or disable analytics collection (`setAnalyticsCollectionEnabled`) when the user toggles analytics consent in settings or the initial consent banner.
- Ensure no telemetry data is sent when analytics consent is denied or not decided.

## Decisions

- Use Firebase Analytics (`getAnalytics`, `setAnalyticsCollectionEnabled`) initialized with the existing Firebase app configuration.
- Gate analytics initialization and collection state updates based on `consent.analytics` from `localStorage` (`beelog_consent`).
- When `ToggleConsentAnalytics` or consent decision is saved, update `setAnalyticsCollectionEnabled(analyticsAuthInstance, newConsent)`.

## Risks / Trade-offs

- Privacy compliance: Must ensure collection is disabled by default (opt-in) and immediately disabled if user revokes consent.

## Migration Plan
Optional telemetry; disabled by default for existing and new users until explicit opt-in.
