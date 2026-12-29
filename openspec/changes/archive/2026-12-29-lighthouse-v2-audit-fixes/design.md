# Design: Lighthouse v2 Audit Fixes

## Context

See `proposal.md` for motivation and exact Lighthouse 13.5.0 Desktop & Mobile scores on `/panel/ustawienia`.

## Goals / Non-Goals

**Goals:**
- Fix both Agentic Browsing failures (`llms.txt` missing Markdown links; `/.well-known/ai-catalog.json` returning SPA HTML fallback) to reach 4/4.
- Eliminate the 18 third-party cookies and Chrome DevTools Issues on authenticated pages by loading Google Sign-In (`/gsi/client`) dynamically only when `#google-signin-button` is rendered for unauthenticated users, raising Best Practices from 77 toward 100.
- Improve Mobile Performance (from 66) by removing `/gsi/client` + `api.trello.com` from the critical path, replacing unused `<link rel="preconnect">` hints with active Firestore/Google API origins, and code-splitting feature JS modules out of the entry bundle.

**Non-Goals:**
- Changing `public/robots.txt` to allow indexing of private `/panel/`, `/ustawienia`, `/todo`, or `/wydajnosc` routes.
- Enabling `require-trusted-types-for 'script'` in `firebase.json` CSP without dedicated Elm/3rd-party Trusted Types policy verification.
- Changing Firestore schema, security rules, or backend Cloud Functions.

## Decisions

1. **Dynamic GSI script injection (`frontend/index.html`, `frontend/src/js/auth.mjs`)**:
   - Remove `<script src="https://accounts.google.com/gsi/client" async defer></script>` from `frontend/index.html`.
   - In `auth.mjs`, when `renderGoogleSignInButton()` detects `#google-signin-button` and `!isFirebaseAuthenticated`, inject the `<script>` tag once (idempotent promise/flag) and render the button on `load`.
   - *Alternative considered*: Keeping `<script>` in `index.html` with `defer`. Rejected because even deferred, it executes on every authenticated page load, sets 18 third-party cookies, triggers DevTools Issues, and adds ~200 KiB of network/JS overhead.

2. **ARD manifest path (`public/.well-known/ai-catalog.json`)**:
   - Place `ai-catalog.json` at `public/.well-known/ai-catalog.json` (and keep `public/ai-catalog.json` for backwards compatibility).
   - *Alternative considered*: Adding a Firebase Hosting rewrite for `/.well-known/ai-catalog.json` -> `/ai-catalog.json`. Copying/placing the static file in `public/.well-known/ai-catalog.json` works identically in both Vite dev/preview and Firebase Hosting without extra rewrite rules.

3. **Markdown links in `public/llms.txt`**:
   - Replace backticked route paths (`` `/` ``) with standard Markdown links (`[Strona główna](https://beelog-4ec14.web.app/)` or relative `[Strona główna](/)`) so Lighthouse's `llms.txt` link detector finds valid links.

4. **Preconnect hints (`frontend/index.html`)**:
   - Update `<link rel="preconnect">` tags to `https://firestore.googleapis.com`, `https://www.googleapis.com`, and `https://identitytoolkit.googleapis.com` (with `crossorigin`), removing unused `accounts.google.com`, `beelog-4ec14.firebaseapp.com`, and `www.googletagmanager.com`.

5. **Route/feature JS code-splitting (`frontend/src/index.js`)**:
   - Replace eager top-level imports of heavy feature modules (`queenRearing.mjs`, `notes.mjs`, `hives.mjs`, `apiaries.mjs`, `uliki.mjs`, `trello.mjs`, `publicProfile.mjs`, `settings.mjs`) with lazy `import(...)` triggered when needed (e.g., via route change or first port subscription/call, or post-mount idle/on-demand loading) while ensuring all Elm ports are registered before messages are dispatched.

6. **Deferring Trello API calls (`frontend/src/js/trello.mjs`, `frontend/src/Views/Settings.elm`)**:
   - Do not auto-fetch `api.trello.com` boards/lists on initial `/panel/ustawienia` mount; trigger the fetch only when the user expands/opens the Trello integration panel or clicks "Odśwież".

## Risks / Trade-offs

- **Lazy-loading port modules vs. Elm port timing** → Ensure `Elm.Main.init` does not drop outgoing port commands if a JS module hasn't finished dynamic `import()` yet (e.g., register lightweight port forwarders or queue calls until the module's `import()` resolves).
- **Dynamic GSI script load latency** → Unauthenticated users on the login page may see a brief (~100–200 ms) delay before the Google Sign-In button renders; mitigated by reserving the `#google-signin-button` container height (`min-h-[44px]`).
