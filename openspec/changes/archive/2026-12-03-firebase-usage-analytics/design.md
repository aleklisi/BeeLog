# Design: Google Firebase Analytics for User Geography and Feature Usage

## Context

BeeLog already includes:
- Firebase configuration with `measurementId` in `src/firebase.js`.
- Consent-gated analytics initialization in `frontend/src/index.js` (`syncAnalyticsConsent`, `isSupported()`, `getAnalytics`, `setAnalyticsCollectionEnabled`), governed by `openspec/specs/privacy-and-consent/spec.md`.
- Three primary beekeeping domains in `frontend/src/Main.elm` and `frontend/src/Views/`:
  1. **Queen Rearing** (`queen_rearing`)
  2. **Mating Apiaries / Mating Hives Management** (`mating_apiaries`, apiary type `trutowisko`)
  3. **Commercial Apiaries / Commercial Hives Management** (`commercial_apiaries`, apiary type `towarowe` / *ule towarowe*)

Currently, no custom `logEvent` calls are sent, so Firebase Analytics only records minimal automatic session hits when enabled and cannot distinguish which modules beekeepers use most or correlate module adoption with user region/language.

## Goals / Non-Goals

**Goals:**
- Measure **where users are from** (country, region, city) via Firebase Analytics / GA4's built-in IP-to-geo processing (which discards raw IPs) plus an `app_language` user property (`pl` | `en`).
- Measure **which parts of the application users use** by logging standardized section view and action events for:
  - Queen Rearing (`queen_rearing`)
  - Mating Hives Management (`mating_hives`)
  - Commercial Hives Management (`commercial_hives`, *ule towarowe*)
- Enforce strict consent gating: zero `logEvent` or `setUserProperties` calls when `consentAnalytics` is `false` or analytics is unsupported.
- Guarantee zero PII in telemetry payloads (no `uid`, email, apiary/hive names, notes, NFC tags, or GPS coordinates).

**Non-Goals:**
- Custom geolocation prompts or browser GPS tracking for analytics.
- Storing raw IP addresses or user-level analytics profiles in Firestore.
- Modifying the existing consent UI or GDPR policy (already covered by `privacy-and-consent`).

## Decisions

1. **Geographic Measurement via GA4 Standard Processing + `app_language` Property**
   - Firebase Analytics (GA4) automatically derives Country, Region, and City from the request IP at ingestion time without storing raw IPs.
   - Complement this with `setUserProperties(analytics, { app_language: lang })` (updated on startup and language change when consent is active) to understand Polish vs. English usage by region.

2. **Unified Event Taxonomy (`app_section_view` and `feature_used`)**
   - **`screen_view` / `app_section_view`**: emitted when navigating to a primary view or detail screen with `{ section: "queen_rearing" | "mating_hives" | "commercial_hives" | "settings" | "auth", screen_name: "<normalized_screen>" }`.
   - **`feature_used`**: emitted on meaningful domain actions with `{ section: "queen_rearing" | "mating_hives" | "commercial_hives", action: "<action_name>" }`, for example:
     - `queen_rearing`: `view_batches`, `create_batch`, `update_batch_stage`, `export_calendar`, `manage_resources`
     - `mating_hives`: `view_apiaries`, `create_apiary`, `create_mating_hive`, `log_inspection`, `update_queen_status`
     - `commercial_hives`: `view_apiaries`, `create_apiary`, `create_commercial_hive`, `log_inspection`, `reorder_hives`
   - Also emit `enabled_modules_snapshot` (or user properties `uses_queen_rearing`, `uses_mating_hives`, `uses_commercial_hives` as `"true"`/`"false"`) on authenticated session load when consent is granted, so adoption of each module can be segmented in Firebase Analytics even before an action is taken.

3. **Elm-to-JS Port Boundary**
   - Elm sends lightweight, structured analytics payloads via a single outgoing port (e.g. `trackAnalyticsEvent : Encode.Value -> Cmd msg`) and/or `setAnalyticsContext`.
   - `frontend/src/index.js` acts as the single enforcement gate: if `!latestAnalyticsConsent || !analyticsInstance`, it drops the event immediately without throwing.
   - Expose a test hook on `window.__beelogAnalyticsState` (e.g., `lastEvents` in test/dev or mockable wrapper) so Playwright E2E tests can assert consent gating and event payloads deterministically without hitting live Google servers.

## Risks / Trade-offs

- **Ad blockers / Safari ITP / unsupported environments**: `isSupported()` may resolve to `false` or network requests to GA may be blocked. Mitigation: wrap all `logEvent` / `setUserProperties` calls in `try/catch` and check `analyticsInstance` before calling.
- **Duplicate `screen_view` emissions on re-renders**: Elm `update` must emit section view events only on actual view transitions (when the active view/route changes), not on unrelated model updates.
