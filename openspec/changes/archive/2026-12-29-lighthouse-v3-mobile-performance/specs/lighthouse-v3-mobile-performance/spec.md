# Spec Delta: Lighthouse v3 Mobile Performance Fixes

## Purpose

Ensure BeeLog's authenticated `/panel/ustawienia` load meets Lighthouse 13.5.0 mobile performance and best-practices targets by gating Firebase Auth and Google Sign-In, removing the auth popup/redirect iframe, loading only route-specific data, deferring analytics until idle, splitting and lazily loading Firebase SDKs, serving a valid standard ARD manifest, and keeping preconnect hints accurate.

## ADDED Requirements

### Requirement: Auth-resolution placeholder on private routes
Until Firebase reports the initial authentication state (`authStateReady` or the first `onAuthStateChanged` callback), the system SHALL render a lightweight loading placeholder on private routes that contains no `#google-signin-button` and triggers no Google Sign-In script or iframe requests. Public routes SHALL render their content without waiting for authentication. The auth gate SHALL resolve to login/error state rather than an infinite placeholder if auth initialization fails or times out.

#### Scenario: Authenticated user loads `/panel/ustawienia`
- **WHEN** an authenticated user loads `/panel/ustawienia` directly
- **THEN** while authentication is still resolving the page shows a loading placeholder without `#google-signin-button`
- **AND** no request to `https://accounts.google.com/gsi/client` is made before or after auth resolves
- **AND** after authentication resolves the Settings view renders instead of resetting to the To-Do view

#### Scenario: Unauthenticated user opens a private route
- **WHEN** an unauthenticated user opens `/panel/ustawienia`
- **THEN** a loading placeholder is shown until the initial auth state resolves to logged out
- **AND** only after the login view with `#google-signin-button` is rendered does the system load `https://accounts.google.com/gsi/client`

#### Scenario: Public route renders without auth gate
- **WHEN** any visitor loads `/` or `/nasze-pasieki`
- **THEN** the public page content renders without waiting for Firebase auth state
- **AND** no `#google-signin-button` or `gsi/client` request occurs

#### Scenario: Auth initialization fails
- **WHEN** initial auth resolution rejects or does not complete
- **THEN** the placeholder is replaced by the login or access error screen rather than remaining indefinitely
- **AND** GSI is loaded only when the login view is actually shown

### Requirement: Firebase Auth starts without popup/redirect iframe
The system SHALL initialize Firebase Auth with the persistence used by the application and without eagerly loading the browser popup/redirect resolver, so that the critical startup path does not request `__/auth/iframe.js`, `apis.google.com/js/api.js`, or `relyingparty/getProjectConfig`. Existing sign-in flows (`signInWithCredential` for Google Identity Services credentials, emulator email/password sign-in, sign-out, account deletion) SHALL continue to work.

#### Scenario: Authenticated startup on mobile
- **WHEN** an authenticated user loads `/panel/ustawienia` on a mobile browser
- **THEN** the network trace contains no request to `__/auth/iframe.js`, `https://apis.google.com/js/api.js`, or `relyingparty/getProjectConfig`
- **AND** no `accounts.google.com` third-party cookies or GSI-related DevTools issues are produced by the page

#### Scenario: Google and emulator sign-in still work
- **WHEN** an unauthenticated user completes Google Sign-In through the rendered GSI button, or the emulator hook calls `window.__beelogEmulatorSignIn`
- **THEN** the corresponding Firebase credential/password sign-in succeeds and the user reaches the application authenticated state

#### Scenario: Sign-out shows GSI only on login
- **WHEN** an authenticated user signs out
- **THEN** the login view with `#google-signin-button` is shown and only then is `gsi/client` loaded or rendered
- **AND** authenticated private routes do not retain or render the Google sign-in button

### Requirement: Post-auth route preservation
After authentication resolves for a signed-in user, the system SHALL retain a private target route from the current URL instead of unconditionally resetting to `TodoView`. Entry through `/`, `/login`, public routes, or unknown routes SHALL retain the existing default To-Do view behavior.

#### Scenario: Direct authenticated load of `/panel/ustawienia`
- **WHEN** an authenticated user loads `/panel/ustawienia`
- **THEN** the active view remains the Settings view after auth resolves

#### Scenario: Entry through `/` or `/login`
- **WHEN** authentication resolves after entering through `/` or `/login`
- **THEN** the user lands on the existing default To-Do view
- **AND** required To-Do data loads are still issued

### Requirement: Route-specific post-auth data loading
After authentication resolves, the system SHALL load only data required by the active route and its active tab. On `/panel/ustawienia`, after the existing access-control check, it SHALL load user settings and the owner's public profile and SHALL NOT start apiaries, apiary-details, queen-rearing, or varroa loading commands.

#### Scenario: Data loads on direct Settings load
- **WHEN** an authenticated user loads `/panel/ustawienia`
- **THEN** the system issues only the user-settings and owner-public-profile loads required for Settings (in addition to the existing access-control check)
- **AND** no `pasieczyska` query/listener, no `jsLoadApiariesDetails` load, and no queen-rearing collection listeners are started

#### Scenario: Navigating from Settings to data views
- **WHEN** the user navigates from `/panel/ustawienia` to the To-Do or apiaries view
- **THEN** the system loads the apiaries/details/queen-rearing/varroa data required by that destination view
- **AND** the previous Settings view starts no extra apiaries or queen-rearing listeners

#### Scenario: Switching Settings tabs
- **WHEN** the user switches between Settings tabs on `/panel/ustawienia`
- **THEN** no apiaries or queen-rearing Firestore listeners are started
- **AND** Trello boards/lists are fetched only after the user opens/interacts with the Trello section

### Requirement: Analytics initialization deferred until idle
When analytics consent is granted, the system SHALL NOT initialize Firebase Analytics or request `googletagmanager.com/gtag/js` before the first render/first paint; initialization SHALL be deferred to `requestIdleCallback` (with a `setTimeout` fallback) after first render. Events and user properties recorded before initialization SHALL be queued and delivered in order once analytics is initialized, and consent changes before or after initialization SHALL be honored.

#### Scenario: Stored analytics consent is true
- **WHEN** `beelog_consent.analytics` is `true` and the user loads `/panel/ustawienia`
- **THEN** no `googletagmanager.com/gtag/js` or analytics network request is made before first render/idle
- **AND** after the deferred idle callback analytics initializes and collection is enabled
- **AND** events and user properties queued before initialization are delivered once, in order, after initialization

#### Scenario: Analytics consent is false or undecided
- **WHEN** analytics consent is false or has not been granted
- **THEN** no `gtag/js` request or analytics initialization occurs
- **AND** recorded events are not sent

#### Scenario: Consent is revoked before deferred initialization
- **WHEN** analytics consent is revoked after startup but before the deferred initialization runs
- **THEN** analytics is not initialized and no `gtag/js` request is made
- **AND** queued events are discarded

#### Scenario: Consent is toggled after page render
- **WHEN** the user enables or disables analytics consent in Settings after the page has rendered
- **THEN** enabling initializes analytics (if needed) and enables collection immediately, and disabling stops collection immediately
- **AND** existing analytics test observability (`__beelogAnalyticsState`, events, user properties) remains consistent after initialization completes

### Requirement: Firebase SDKs and route port modules are lazily split
The production build SHALL emit separate chunks for Firebase core/auth, Firestore, and Analytics, and the entry chunk SHALL NOT statically contain Firestore or Analytics SDK code. Firestore SHALL be loaded only when a route or data operation actually requires it, and Analytics only during the deferred initialization; non-required route feature modules SHALL remain lazy-loaded.

#### Scenario: Initial entry and public landing load
- **WHEN** the production build is inspected and `/` is loaded
- **THEN** the initial entry chunk contains no Firestore or Analytics SDK code
- **AND** neither the Firestore chunk nor the Analytics chunk is requested before it is needed (Analytics only after idle when consent is granted)

#### Scenario: Authenticated `/panel/ustawienia` chunk requests
- **WHEN** an authenticated user loads `/panel/ustawienia`
- **THEN** the Firestore chunk is loaded only for the current route's data needs and the Analytics chunk only for deferred idle initialization
- **AND** unrelated feature chunks (`queenRearing`, `apiaries`, `hives`, `notes`, `uliki`, `trello`) are not requested during initial startup

#### Scenario: Built chunk structure
- **WHEN** `make build-dev` runs
- **THEN** separate `firebase-firestore`, `firebase-auth`, and `firebase-analytics` chunks exist in `dist/assets/`
- **AND** the entry chunk and auth chunk do not include Firestore or Analytics SDK signatures

### Requirement: Standard ARD manifest with environment-specific absolute URL
The build SHALL generate a valid ARD manifest at `/.well-known/ard.json` and valid legacy aliases at `/.well-known/ai-catalog.json` and `/ai-catalog.json`, all served as JSON rather than the SPA HTML fallback. Each entry SHALL have a `urn:air:...` identifier, a valid `application/*` media type (not `text/html`), 2–5 `representativeQueries`, and an absolute URL matching the target environment's host. Standard well-known discovery SHALL be used without a legacy-only warning.

#### Scenario: Dev build manifest
- **WHEN** `make build-dev` produces `dist/`
- **THEN** `dist/.well-known/ard.json`, `dist/.well-known/ai-catalog.json`, and `dist/ai-catalog.json` exist and contain valid JSON
- **AND** the entry URL is `https://beelog-4ec14.web.app/nasze-pasieki` and the entry type is a valid `application/*` media type

#### Scenario: Prod build manifest
- **WHEN** the production build runs with `VITE_FIREBASE_ENV=prod` configuration
- **THEN** the generated manifest entry URL is `https://bee-log-prod.web.app/nasze-pasieki`
- **AND** `/.well-known/ard.json` and the legacy aliases contain the same valid manifest

#### Scenario: Lighthouse Agentic validation
- **WHEN** Lighthouse 13.5.0 runs on the deployed `/panel/ustawienia`
- **THEN** the ARD manifest is discovered through `/.well-known/ard.json` and validated with no schema errors
- **AND** no warning is reported for `text/html` media type or legacy-only `ai-catalog.json` discovery

### Requirement: Preconnect hints target active startup origins
The document `<head>` SHALL include `<link rel="preconnect">` hints only for cross-origin Firebase/auth origins actually requested during the initial startup path, with the correct `crossorigin` attribute where required, and SHALL NOT include hints that Lighthouse flags as unused.

#### Scenario: Initial `/panel/ustawienia` load with updated startup
- **WHEN** `/panel/ustawienia` is loaded in Lighthouse mobile after the startup changes
- **THEN** preconnect hints target only origins used during startup and no "Unused preconnect" warning is emitted for `https://firestore.googleapis.com`
- **AND** no more than 4 preconnect hints are present in the document head

### Requirement: Mobile Lighthouse acceptance thresholds
After implementation and deployment to the dev preview, an authenticated mobile Lighthouse 13.5.0 audit of `/panel/ustawienia` SHALL report Performance ≥ 90, LCP ≤ 2.5 s, TBT ≤ 200 ms, CLS ≤ 0.1, Best Practices = 100, and Agentic Browsing = 4/4. The critical path before first render/idle SHALL NOT contain `gsi/client`, `auth/iframe.js`, `apis.google.com/js/api.js`, `relyingparty/getProjectConfig`, or `gtag/js`.

#### Scenario: Deployed authenticated mobile audit
- **WHEN** an authenticated user's `/panel/ustawienia` is audited with Lighthouse 13.5.0 mobile settings
- **THEN** Performance is at least 90, LCP is at most 2.5 s, TBT is at most 200 ms, CLS is at most 0.1, Best Practices is 100, and Agentic Browsing is 4/4
- **AND** no `gsi/client`, `auth/iframe.js`, `apis.google.com/js/api.js`, `relyingparty/getProjectConfig`, or `gtag/js` request occurs on the critical path before first render/idle
- **AND** any `gtag/js` request occurs only after the deferred idle initialization described in the analytics requirement
