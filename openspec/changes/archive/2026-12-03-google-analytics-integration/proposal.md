# Proposal: Google Analytics Integration

## Why
Enable optional Google Analytics (Firebase Analytics) telemetry to understand usage patterns while strictly adhering to user privacy preferences and consent management.

## What Changes
- Initialize Firebase Analytics in the frontend bootstrap (`src/firebase.js` or `frontend/src/index.js`).
- Connect analytics collection state (`setAnalyticsCollectionEnabled`) with user consent (`consentAnalytics`).
- Ensure analytics telemetry is active only when the user explicitly grants consent for analytics in the privacy banner or settings toggle.

## Capabilities

### Modified Capabilities
- `privacy-and-consent`: Integration of optional Google Analytics telemetry with user consent toggles.

## Impact
`src/firebase.js`, `frontend/src/index.js`, privacy and consent specification.
