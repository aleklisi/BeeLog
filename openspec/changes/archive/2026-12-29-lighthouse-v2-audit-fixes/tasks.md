# Tasks: Lighthouse v2 Audit Fixes

## 1. Agentic Browsing Manifests

- [x] 1.1 Update `public/llms.txt` to use valid Markdown links (`[Label](url)`) for public routes and verify `dist/llms.txt` after build.
- [x] 1.2 Add `public/.well-known/ai-catalog.json` (matching `public/ai-catalog.json`) and verify `npm run build-dev` copies it to `dist/.well-known/ai-catalog.json` as valid JSON.

## 2. Conditional Google Sign-In & Preconnect Optimization

- [x] 2.1 Remove the unconditional `<script src="https://accounts.google.com/gsi/client" async defer></script>` tag from `frontend/index.html` and update `<link rel="preconnect">` tags to target active origins (`https://firestore.googleapis.com`, `https://www.googleapis.com`, `https://identitytoolkit.googleapis.com`). Verify `frontend/index.html` build output.
- [x] 2.2 Update `frontend/src/js/auth.mjs` to dynamically inject `https://accounts.google.com/gsi/client` only when `#google-signin-button` is present and `!isFirebaseAuthenticated`, and verify login E2E / unit behavior.

## 3. Code-Splitting & Deferred Trello Fetching

- [x] 3.1 Refactor `frontend/src/index.js` to lazy-load non-critical route/feature JS modules (`queenRearing.mjs`, `notes.mjs`, `hives.mjs`, `apiaries.mjs`, `uliki.mjs`, `trello.mjs`, `publicProfile.mjs`, `settings.mjs`) without dropping Elm port calls, and verify the Vite build produces smaller entry chunks.
- [x] 3.2 Defer `api.trello.com` board/list requests on `/panel/ustawienia` until the user expands or triggers the Trello integration section, and verify Trello settings tests pass.

## 4. Integration & Verification

- [x] 4.1 Run `make all_test` (`elm_test`, `e2e_test`, `test_openspec`) and verify all suites pass.
- [x] 4.2 Build (`make build-dev`) and verify `dist/.well-known/ai-catalog.json`, `dist/llms.txt`, and Lighthouse Desktop/Mobile scores on `/panel/ustawienia` (or preview) confirm fixes.
