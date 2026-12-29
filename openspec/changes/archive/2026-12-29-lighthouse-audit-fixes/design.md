# Design: Lighthouse Audit Fixes

## Context

See `proposal.md` for motivation and Lighthouse 13.5.0 findings. Currently:
- `firebase.json` has a catch-all SPA rewrite (`"**" -> "/index.html"`) and no `headers` block.
- `vite.config.mjs` uses `root: '.'`, `build.outDir: 'dist'`, and `package.json` copies `dist/frontend/*` to `dist/`. There is no `public/` directory at root or `frontend/public/` configured for static root files.
- `frontend/src/index.js` eagerly imports `leaflet/dist/leaflet.css`, and `frontend/src/js/apiaryMap.mjs` statically imports `L from 'leaflet'`.
- `frontend/src/Main.elm` renders `pageView` inside a generic `div` without a `<main>` landmark.
- `frontend/index.html` lacks `<meta name="description">` and `<link rel="preconnect">` hints.
- `frontend/src/Views/Login.elm` renders `#google-signin-button` without a reserved `min-height`.

## Goals / Non-Goals

**Goals:**
- Resolve all actionable Lighthouse 13.5.0 Performance, Accessibility, Best Practices, SEO, and Agentic Browsing issues.
- Keep existing auth flows (Google Sign-In / Firebase popup), Firestore real-time sync, Google Analytics/GTM (consent-gated), and Leaflet maps working without regressions.

**Non-Goals:**
- Replacing Google Identity Services (`gsi/client`) to eliminate third-party cookies set by `accounts.google.com` (out of scope; inherent to Google Sign-In).
- Enforcing `require-trusted-types-for 'script'` if third-party scripts (GSI, GTM, Firebase) or Elm 0.19.1 runtime are incompatible without a risky DOMPurify/default policy (tracked as a Grill Me decision).
- Refactoring Firestore long-polling (`Listen/channel`) or Elm core bundle size beyond lazy-loading Leaflet.

## Decisions

1. **Static files (`robots.txt`, `llms.txt`, `ai-catalog.json`) placement**:
   - Place them in `public/` at the repository root (Vite's default `publicDir` when `root: '.'`), so `vite build` copies them directly to `dist/robots.txt`, `dist/llms.txt`, and `dist/ai-catalog.json`. Firebase Hosting serves existing static files in `dist/` before applying the `"**"` rewrite to `/index.html`.
   - Alternative: `frontend/public/` would require changing `publicDir` in `vite.config.mjs` and adjusting the `cp -r dist/frontend/* dist/` build script. Root `public/` works out of the box with `root: '.'`.

2. **Lazy-loading Leaflet in `apiaryMap.mjs`**:
   - Remove `import 'leaflet/dist/leaflet.css'` from `frontend/src/index.js` and `import L from 'leaflet'` from `frontend/src/js/apiaryMap.mjs`.
   - Use dynamic `await import('leaflet')` and `await import('leaflet/dist/leaflet.css')` inside a memoized `loadLeaflet()` helper in `apiaryMap.mjs`, called only when rendering a map.
   - Alternative: Keeping CSS in `index.html` with `media="print"` hack; dynamic `import()` in Vite cleanly splits both JS and CSS into an on-demand chunk.

3. **Security Headers in `firebase.json`**:
   - `Cross-Origin-Opener-Policy: same-origin-allow-popups` (instead of `same-origin`, which breaks Firebase Auth / Google Sign-In popups).
   - `X-Frame-Options: SAMEORIGIN`.
   - `Content-Security-Policy` tailored for Elm (no `unsafe-eval` needed by Elm, though Firebase/GSI/GTM script-src and connect-src origins must be explicitly allowlisted).

4. **`<main>` Landmark in `Main.elm`**:
   - Wrap `pageView` in `Html.main_ [] [ pageView ]` inside `Main.elm:view` so every route has a single `<main>` landmark.

## Risks / Trade-offs

- **CSP breaking third-party scripts (Firebase, GSI, GTM, Leaflet tiles, Nominatim)** → Mitigation: Carefully enumerate all required `script-src`, `style-src`, `img-src`, `connect-src`, `frame-src`, `font-src` origins and verify with E2E tests and dev deploy (`make deploy-dev`).
- **Source maps exposing original JS/Elm-compiled JS in `dist/`** → Mitigation: `hidden` vs `true` sourcemap option (to be confirmed in Grill Me review).
- **Dynamic Leaflet import race condition** → Mitigation: Memoize the `loadLeaflet()` promise in `apiaryMap.mjs` and guard against stale `apiaryMapGeneration` after `await`.
