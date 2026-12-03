# Proposal: Google Firebase Analytics for User Geography and Feature Usage

## Why

BeeLog currently initializes Google Firebase Analytics behind user consent (`consentAnalytics`), but does not emit structured screen, section, or feature-usage events. To understand where BeeLog users are located (country/region/locale) and which core parts of the application they actively use—**Queen Rearing**, **Mating Hives Management** (Mating Apiaries / `trutowisko`), and **Commercial Hives Management** (Commercial Apiaries / `towarowe` / *ule towarowe*)—we need a clear, privacy-compliant telemetry specification before implementing event logging.

## What Changes

- Define a new `firebase-usage-analytics` capability that builds on the existing `privacy-and-consent` gating (`consentAnalytics: true`).
- Specify geographic and locale measurement using Firebase Analytics / GA4 automatic geo-derivation (country, region, city without storing raw IPs or PII) paired with non-identifying app locale/language context (`pl` / `en`).
- Specify section-level navigation and usage tracking (`screen_view` / `app_section_view` and `feature_used` events) across the three core functional areas:
  - **Queen Rearing** (`queen_rearing`): viewing the module, managing rearing batches/series, and using rearing resources/exports.
  - **Mating Hives Management** (`mating_hives` / `mating_apiaries`): viewing mating apiaries, managing mating hives/nuclei, logging inspections, and updating queen statuses.
  - **Commercial Hives Management** (`commercial_hives` / `commercial_apiaries` — *ule towarowe*): viewing commercial apiaries, managing commercial hives, logging inspections, and reordering hives.
- Define strict PII-exclusion rules (never log user IDs, emails, apiary names, hive names, notes, or coordinates) and offline/unsupported-browser resilience.

## Capabilities

### New Capabilities
- `firebase-usage-analytics`: Consent-gated Google Firebase Analytics event tracking for user geographic distribution and core module usage (Queen Rearing, Mating Hives Management, Commercial Hives Management).

### Modified Capabilities
- None (relies on existing `privacy-and-consent` consent gating).

## Impact

- `src/firebase.js`: export `logEvent` and `setUserProperties` from `firebase/analytics`.
- `frontend/src/index.js`: add consent-checked analytics event helper wired to Elm ports / navigation & action hooks.
- `frontend/src/Main.elm` (and relevant view/port modules): emit analytics port messages on primary view changes and key domain actions without including PII.
- `e2e/` & `frontend/tests/`: add verification that events are emitted only when `consentAnalytics` is enabled and omitted when disabled.
