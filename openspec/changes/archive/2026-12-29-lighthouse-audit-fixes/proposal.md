# Proposal: Lighthouse Audit Fixes

## Why

The Lighthouse audit (`lighthouse report.pdf`, v13.5.0 on `/panel/hodowla`) scored **Performance 64**, **Accessibility 98**, **Best Practices 77**, **SEO 82**, and **Agentic Browsing 2/4**. Key issues include missing cache headers for hashed Vite assets, render-blocking and unused Leaflet CSS/JS on non-map routes, missing `<main>` landmark, missing security headers (CSP, COOP, frame-ancestors), missing `<meta name="description">`, and SPA fallback (`index.html`) being served for `/robots.txt`, `/llms.txt`, and `/ai-catalog.json`.

## What Changes

- **Hosting & Caching (`firebase.json`)**:
  - Add `Cache-Control: public, max-age=31536000, immutable` header for `/assets/**` hashed bundles.
  - Add security headers: `Cross-Origin-Opener-Policy: same-origin-allow-popups` (compatible with Google Sign-In / Firebase Auth popups), `X-Frame-Options: SAMEORIGIN`, and `Content-Security-Policy` (enforced, with `frame-ancestors 'self'` and required origins for Firebase, Google Sign-In, Google Analytics/GTM, Leaflet/OSM/Nominatim).
- **SEO & Agentic Discoverability (`frontend/public/`, `frontend/index.html`)**:
  - Add static `robots.txt` so crawlers receive valid directives instead of HTML fallback.
  - Add static `llms.txt` (with H1 heading and concise app summary) and `ai-catalog.json` (valid ARD manifest JSON) so agentic-browsing audits pass instead of receiving HTML fallback.
  - Add `<meta name="description" ...>` to `frontend/index.html`.
- **Accessibility (`frontend/src/Main.elm`)**:
  - Wrap the active page view (`pageView`) in a single `<main>` landmark (`Html.main_`).
- **Performance & Bundle Optimization (`frontend/index.html`, `frontend/src/index.js`, `frontend/src/js/apiaryMap.mjs`, `vite.config.mjs`)**:
  - Lazy-load `leaflet` and `leaflet/dist/leaflet.css` dynamically inside `apiaryMap.mjs` instead of eagerly importing them at startup.
  - Add `<link rel="preconnect">` hints (up to 4 critical origins) in `frontend/index.html`.
  - Add explicit `width` and `height` attributes on user avatar images (`lh3.googleusercontent.com`) and reserve container height for the Google Sign-In button (`gsi`) to reduce CLS.
  - Enable `build.sourcemap: true` (or hidden/standard per decision) in `vite.config.mjs` for large first-party JS bundles.

## Capabilities

### New Capabilities
- `lighthouse-audit-fixes`: Web performance, caching, security headers, accessibility landmark, SEO metadata, and agentic-browsing static manifests (`robots.txt`, `llms.txt`, `ai-catalog.json`) addressing the Lighthouse 13.5.0 audit findings.

### Modified Capabilities
- None (no existing spec-level requirements are modified).

## Impact

- **Hosting config**: `firebase.json` (headers for `/assets/**` and `/**`).
- **HTML & Static assets**: `frontend/index.html`, `frontend/public/robots.txt`, `frontend/public/llms.txt`, `frontend/public/ai-catalog.json` (or `public/` copied into `dist/`).
- **Build config**: `vite.config.mjs` (public dir / sourcemap configuration).
- **Frontend JS/Elm**: `frontend/src/index.js`, `frontend/src/js/apiaryMap.mjs`, `frontend/src/Main.elm`, and avatar/GSI view rendering.
- **No data model or Firestore changes**: No new collections, fields, indexes, or `firestore.rules` changes.

## Decisions

1. **CSP i Trusted Types (`firebase.json`)**: Wdrożyć wymuszane `Content-Security-Policy` z jawnie dozwolonymi domenami dla Elm, Firebase, Google Sign-In, GTM oraz Leaflet/OSM i `frame-ancestors 'self'`, bez `require-trusted-types-for 'script'`.
2. **Source maps (`vite.config.mjs`)**: Włączyć `build.sourcemap: true` dla bundli JS, aby ułatwić diagnostykę i spełnić audyt Lighthouse.
3. **Polityka indeksowania (`public/robots.txt`)**: Zezwalać na indeksowanie stron publicznych (`Allow: /`) i blokować trasy wymagające logowania (`Disallow: /panel/`, `/ustawienia`, `/todo`, `/wydajnosc`).
