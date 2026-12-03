# Tasks: Google Firebase Analytics for User Geography and Feature Usage

- [x] Export `logEvent` and `setUserProperties` from `src/firebase.js` alongside `getAnalytics`, `isSupported`, and `setAnalyticsCollectionEnabled`.
- [x] Add a consent-gated analytics helper in `frontend/src/index.js` (`trackAnalyticsEvent`, `setAnalyticsUserProperties`) that drops all calls when `latestAnalyticsConsent` is `false` or `analyticsInstance` is null, and wraps Firebase calls in `try/catch`.
- [x] Set `app_language` (`"pl"` / `"en"`) and module-enablement user properties (`uses_queen_rearing`, `uses_mating_hives`, `uses_commercial_hives`) when consent is granted and settings/language load or change.
- [x] Add outgoing Elm port(s) in `frontend/src/Main.elm` (and wire in `frontend/src/index.js`) to emit `app_section_view` / `screen_view` on view transitions for `queen_rearing`, `mating_hives`, `commercial_hives`, and `settings` without duplicate emissions on unrelated updates.
- [x] Emit `feature_used` events with normalized `{ section, action }` payloads (no PII) for key workflows in Queen Rearing, Mating Hives Management, and Commercial Hives Management (*ule towarowe*).
- [x] Add Elm unit tests (where applicable) and Playwright E2E tests verifying that section/feature events are recorded when `consentAnalytics` is enabled, suppressed when disabled/revoked, and free of PII.
- [x] Run `make all_test` (`elm_test`, `e2e_test`, `test_openspec`) and update `CHANGELOG.md`.
