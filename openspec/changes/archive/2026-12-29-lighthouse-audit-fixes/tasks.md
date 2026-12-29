# Tasks: Lighthouse Audit Fixes

## 1. Accessibility & HTML Metadata (`frontend/src/Main.elm`, `frontend/index.html`)

- [x] 1.1 Wrap `pageView` in a single `<main>` landmark (`Html.main_ [ id "main-content" ] [ pageView ]`) in `frontend/src/Main.elm`, and verify with an E2E assertion that every visited route renders exactly one `<main>` element.
- [x] 1.2 Add `<meta name="description" content="...">` and up to 4 `<link rel="preconnect">` hints (e.g. `https://firebase.googleapis.com`, `https://accounts.google.com`, `https://beelog-4ec14.firebaseapp.com`, `https://www.googletagmanager.com`) to `frontend/index.html`, and verify they appear in the built `dist/index.html`.
- [x] 1.3 Reserve `min-height: 44px` on `#google-signin-button` in `frontend/src/Views/Login.elm` and add explicit `width`/`height` attributes to thumbnail `<img>` tags in `frontend/src/Views/PublicDirectory.elm` and `frontend/src/Views/Settings.elm`; verify `make elm_test` and `make e2e_test` pass.

## 2. Performance — Lazy-Load Leaflet (`frontend/src/index.js`, `frontend/src/js/apiaryMap.mjs`)

- [x] 2.1 Remove the eager `import 'leaflet/dist/leaflet.css'` from `frontend/src/index.js` and static `import L from 'leaflet'` from `frontend/src/js/apiaryMap.mjs`, replacing them with a memoized dynamic `loadLeaflet()` helper (`await import('leaflet')` and `await import('leaflet/dist/leaflet.css')`) invoked only when a map is rendered.
- [x] 2.2 Verify via `npm run build` that `leaflet` is split into an on-demand chunk not preloaded/executed on `/panel/hodowla`, and verify public directory map E2E tests pass (`make e2e_test`).

## 3. SEO & Agentic Browsing Static Files (`public/`)

- [x] 3.1 Create `public/robots.txt` with valid crawler directives (`User-agent`, `Allow` / `Disallow`), and verify `npm run build` copies it to `dist/robots.txt`.
- [x] 3.2 Create `public/llms.txt` starting with an `# ` H1 heading and concise BeeLog overview, and verify `npm run build` copies it to `dist/llms.txt`.
- [x] 3.3 Create `public/ai-catalog.json` conforming to the ARD catalog JSON schema, and verify `npm run build` copies valid JSON to `dist/ai-catalog.json`.

## 4. Hosting Headers & Source Maps (`firebase.json`, `vite.config.mjs`)

- [x] 4.1 Add `Cache-Control: public, max-age=31536000, immutable` header for `/assets/**` in `firebase.json` (`hosting.headers`), and verify `firebase.json` parses as valid JSON.
- [x] 4.2 Add security headers (`Cross-Origin-Opener-Policy: same-origin-allow-popups`, `X-Frame-Options: SAMEORIGIN`, and `Content-Security-Policy` with `frame-ancestors 'self'` and allowlisted Firebase/GSI/GTM/OSM origins) to `firebase.json`, and verify via E2E/dev deploy that Elm, Firebase Auth, Firestore, GTM, and Leaflet work without CSP violations.
- [x] 4.3 Enable `build.sourcemap` in `vite.config.mjs` per the Grill Me decision, and verify `npm run build` outputs `.js.map` files in `dist/assets/`.

## 5. Final Verification & Documentation

- [x] 5.1 Run `make test_all` (`elm_test`, `e2e_test`, `test_openspec`, `test_js`) and `make build-dev`, confirming all checks pass and updating `CHANGELOG.md` and `README.md` if applicable.

## Workflow follow-up

- Complete the Grill Me review (`openspec/templates/grill-me.md`) and remove `#TO_REVIEW` from `specs/lighthouse-audit-fixes/spec.md` before implementation.
- After implementation and `make deploy-dev`, re-run Lighthouse on `https://beelog-4ec14.web.app/panel/hodowla` to confirm score improvements, then archive the change with `openspec archive`.
