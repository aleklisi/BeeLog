# Spec Delta: lighthouse-audit-fixes

## Purpose

Ensures BeeLog meets Lighthouse 13.5.0 best practices across Performance, Accessibility, Best Practices, SEO, and Agentic Browsing by configuring caching and security headers, lazy-loading map assets, adding a `<main>` landmark, providing SEO metadata and static crawler/agent manifests (`robots.txt`, `llms.txt`, `ai-catalog.json`), and reducing layout shifts.

## ADDED Requirements

### Requirement: Long-term cache headers for hashed assets
Firebase Hosting MUST serve hashed bundle assets under `/assets/**` with an immutable long-term `Cache-Control` header (`public, max-age=31536000, immutable`).

#### Scenario: Fetching hashed JS or CSS asset
- **WHEN** a client requests `/assets/index-<hash>.js` or `/assets/index-<hash>.css`
- **THEN** the response includes `Cache-Control: public, max-age=31536000, immutable`

### Requirement: Lazy-loading map library and stylesheet
The application MUST NOT load Leaflet JS or `leaflet.css` on routes that do not render a map, and MUST load them dynamically only when a map view is initialized.

#### Scenario: Visiting a non-map route
- **WHEN** a user loads `/panel/hodowla` or `/todo`
- **THEN** neither `leaflet` JS nor `leaflet.css` is downloaded or blocks initial rendering

#### Scenario: Visiting a map route
- **WHEN** a user navigates to a view that renders the apiary map
- **THEN** `leaflet` JS and `leaflet.css` are loaded dynamically and the map renders normally

### Requirement: Preconnect hints for critical third-party origins
The entry HTML document MUST include `<link rel="preconnect">` hints (at most 4) for critical third-party origins used during startup.

#### Scenario: Inspecting entry HTML head
- **WHEN** `index.html` is parsed by the browser
- **THEN** up to 4 `<link rel="preconnect">` tags are present for critical origins (such as `https://firebase.googleapis.com` and `https://accounts.google.com`)

### Requirement: Layout shift mitigation for Google Sign-In container and avatars
The Google Sign-In button container MUST reserve explicit minimum height (`44px`), and first-party avatar/thumbnail `<img>` elements MUST declare explicit `width` and `height` attributes matching their rendered dimensions.

#### Scenario: Google Sign-In button loads asynchronously
- **WHEN** the login view renders before the Google Identity Services iframe finishes loading
- **THEN** the `#google-signin-button` container reserves at least `44px` height so surrounding content does not shift

### Requirement: Main landmark for accessibility
Every rendered page view in the application MUST be wrapped in a single `<main>` HTML5 landmark element.

#### Scenario: Checking document landmarks on any route
- **WHEN** any application route (public or authenticated) is rendered
- **THEN** the DOM contains exactly one `<main>` landmark wrapping the active page content

### Requirement: Security headers for XSS, clickjacking, and origin isolation
Firebase Hosting MUST serve responses with `Cross-Origin-Opener-Policy`, `X-Frame-Options`, and an enforced `Content-Security-Policy` (including `frame-ancestors 'self'`, without `require-trusted-types-for 'script'`) compatible with Elm, Firebase Auth, Google Sign-In, Analytics, and Leaflet/OSM.

#### Scenario: Inspecting HTTP response headers on page load
- **WHEN** a client requests an application route
- **THEN** the response includes `Cross-Origin-Opener-Policy: same-origin-allow-popups`, `X-Frame-Options: SAMEORIGIN`, and an enforced `Content-Security-Policy` header without blocking Elm, Firebase, GSI, GTM, or Leaflet

### Requirement: Source maps for first-party production bundles
The Vite build MUST generate source maps for first-party JavaScript bundles so production debugging and Lighthouse diagnostics can map minified code.

#### Scenario: Building production or dev bundle
- **WHEN** `npm run build` or `npm run build:prod` completes
- **THEN** `.js.map` files are generated alongside the built first-party `.js` assets in `dist/assets/`

### Requirement: SEO meta description
The entry HTML document MUST include a non-empty `<meta name="description">` tag summarizing BeeLog.

#### Scenario: Inspecting entry HTML metadata
- **WHEN** a crawler or browser fetches `index.html`
- **THEN** `<head>` contains `<meta name="description" content="...">` with a concise summary of BeeLog

### Requirement: Valid static robots.txt
The hosted site MUST serve a valid `text/plain` `robots.txt` at `/robots.txt` instead of falling back to `index.html`, allowing public pages and disallowing authenticated panel routes (`/panel/`, `/ustawienia`, `/todo`, `/wydajnosc`).

#### Scenario: Requesting /robots.txt
- **WHEN** a crawler requests `/robots.txt`
- **THEN** the server responds with HTTP 200, `Content-Type: text/plain`, and valid `robots.txt` directives (not HTML)

### Requirement: Valid static llms.txt and ai-catalog.json for agentic browsing
The hosted site MUST serve a valid Markdown `llms.txt` (containing at least one `# ` H1 heading) at `/llms.txt` and a valid JSON `ai-catalog.json` manifest at `/ai-catalog.json`, instead of falling back to `index.html`.

#### Scenario: Requesting /llms.txt
- **WHEN** an AI agent or validator requests `/llms.txt`
- **THEN** the server responds with valid Markdown starting with an `# ` H1 heading (not HTML)

#### Scenario: Requesting /ai-catalog.json
- **WHEN** an AI agent or validator requests `/ai-catalog.json`
- **THEN** the server responds with valid `application/json` conforming to the ARD catalog schema (not HTML)
