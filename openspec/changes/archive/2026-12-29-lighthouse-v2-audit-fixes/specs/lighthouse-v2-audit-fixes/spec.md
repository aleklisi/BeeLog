# Spec Delta: Lighthouse v2 Audit Fixes (#TO_REVIEW)

## Purpose

Ensure BeeLog's static AI-agent discovery manifests (`llms.txt`, `/.well-known/ai-catalog.json`), conditional third-party script loading, preconnect hints, route-level JS code-splitting, and deferred Trello API fetching satisfy Lighthouse 13.5.0 Desktop and Mobile audits.

## ADDED Requirements

### Requirement: Agentic-browsing `llms.txt` contains valid Markdown links
The system SHALL serve `/llms.txt` as `text/plain` (or `text/markdown`) containing at least one `#` H1 heading and valid Markdown hyperlinks (`[Label](url)`) for public application routes so Lighthouse `llms.txt` validation passes.

#### Scenario: `llms.txt` includes Markdown links
- **WHEN** a client or crawler requests `/llms.txt`
- **THEN** the response has HTTP 200, contains an H1 heading, and contains valid Markdown links (`[...](...)`) to public routes such as `/` and `/nasze-pasieki`

### Requirement: ARD `ai-catalog.json` is served at `/.well-known/ai-catalog.json`
The system SHALL serve a valid ARD JSON manifest at `/.well-known/ai-catalog.json` (and `/ai-catalog.json`) with `application/json` content instead of falling back to the SPA HTML document.

#### Scenario: `/.well-known/ai-catalog.json` returns valid JSON
- **WHEN** a client or AI agent requests `/.well-known/ai-catalog.json`
- **THEN** the response has HTTP 200, parses as valid JSON, and includes `specVersion`, `host`, and `entries`

### Requirement: Google Sign-In script is loaded only when unauthenticated sign-in UI is rendered
The system SHALL NOT load `https://accounts.google.com/gsi/client` during initial page load when the user is already authenticated or when no `#google-signin-button` element is present in the DOM.

#### Scenario: Authenticated user visits `/panel/ustawienia`
- **WHEN** an authenticated user loads `/panel/ustawienia`
- **THEN** `https://accounts.google.com/gsi/client` is NOT requested, no `accounts.google.com` third-party cookies are set by the page, and no GSI DevTools cookie issues are logged

#### Scenario: Unauthenticated user views sign-in page
- **WHEN** an unauthenticated user views a page containing `#google-signin-button`
- **THEN** the system dynamically loads `https://accounts.google.com/gsi/client` and renders the Google Sign-In button inside `#google-signin-button`

### Requirement: Critical preconnect hints match active runtime origins
The document `<head>` SHALL include `<link rel="preconnect">` hints only for origins actively used during initial page load (such as `https://firestore.googleapis.com`, `https://www.googleapis.com`, and `https://identitytoolkit.googleapis.com`, up to 4 origins) and SHALL NOT include unused preconnect hints.

#### Scenario: Initial page load preconnects
- **WHEN** the application HTML document is parsed on `/panel/ustawienia`
- **THEN** `<link rel="preconnect">` hints target active Firebase/Firestore origins and no unused preconnect warnings are emitted for `accounts.google.com`, `beelog-4ec14.firebaseapp.com`, or `www.googletagmanager.com`

### Requirement: Route-specific JavaScript port modules are code-split
The frontend entry bundle SHALL lazy-load non-critical route/feature JS modules on demand rather than bundling all feature modules into the initial entry chunk.

#### Scenario: Initial load on `/panel/ustawienia`
- **WHEN** a user navigates directly to `/panel/ustawienia`
- **THEN** unrelated feature modules (such as `queenRearing.mjs`, `notes.mjs`, `hives.mjs`, `apiaries.mjs`, `uliki.mjs`, `publicProfile.mjs`) are not executed during initial startup

### Requirement: Trello API requests are deferred on `/panel/ustawienia`
The system SHALL NOT issue `api.trello.com` network requests during the initial critical render of `/panel/ustawienia`; Trello boards and lists SHALL be fetched only when the user opens or interacts with the Trello integration section.

#### Scenario: Initial render of `/panel/ustawienia` with Trello configured
- **WHEN** an authenticated user with saved Trello credentials loads `/panel/ustawienia`
- **THEN** the page renders its main content without waiting for `api.trello.com` requests on the critical path

#### Scenario: User interacts with Trello settings
- **WHEN** the user expands or triggers board/list loading in the Trello settings section
- **THEN** the system fetches boards and lists from `api.trello.com` and populates the selectors
