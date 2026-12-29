# Proposal: Lighthouse v2 Audit Fixes

## Why

After implementing `lighthouse-audit-fixes`, a follow-up Lighthouse 13.5.0 audit on `https://beelog-4ec14.web.app/panel/ustawienia` (`lighthouse report desktop v2.pdf` and `lighthouse rpeort v2 mobile.pdf`) still reports:
- **Mobile Performance 66** (FCP 2.6 s, LCP 9.2 s, TBT 270 ms; Desktop Performance is 100) due to eager loading of Google Sign-In (`/gsi/client`), eager Trello API requests on `/panel/ustawienia`, unused `<link rel="preconnect">` hints, eager bundling of all route-specific JS port modules into the entry chunk, and render-blocking CSS / main-thread JS execution.
- **Best Practices 77** (Desktop & Mobile) due to 18 third-party cookies and Chrome DevTools Issues triggered by loading `https://accounts.google.com/gsi/client` unconditionally on every page load (even when the user is already authenticated).
- **Agentic Browsing 2/4** (Desktop & Mobile) because `public/llms.txt` uses backticked route paths instead of Markdown links (`File does not appear to contain any links`) and `/.well-known/ai-catalog.json` is missing (falling back to `index.html` via Firebase Hosting SPA rewrite, causing `Malformed JSON in manifest`).
- **SEO 63** on `/panel/ustawienia` because `/robots.txt` intentionally blocks `/panel/` (`Disallow: /panel/`).

## What Changes

- **Agentic Browsing manifests (`public/llms.txt`, `public/.well-known/ai-catalog.json`)**:
  - Update `public/llms.txt` to use valid Markdown links (`[Label](url)`) for public routes so the Lighthouse `llms.txt` audit passes.
  - Serve `ai-catalog.json` at `/.well-known/ai-catalog.json` (in addition to `/ai-catalog.json`) so the ARD manifest audit receives valid JSON instead of the SPA HTML fallback.
- **Conditional Google Sign-In loading (`frontend/index.html`, `frontend/src/js/auth.mjs`)**:
  - Remove the unconditional `<script src="https://accounts.google.com/gsi/client" async defer></script>` tag from `frontend/index.html`.
  - Dynamically load `https://accounts.google.com/gsi/client` in `auth.mjs` only when `#google-signin-button` is present in the DOM and the user is not authenticated. This eliminates 18 third-party cookies, DevTools Issues, `auth/iframe.js` (94 KiB), `fonts.gstatic.com` font-display warnings, and ~200 KiB of unused 3rd-party JS/network requests on authenticated routes.
- **Preconnect hints (`frontend/index.html`)**:
  - Replace unused `<link rel="preconnect">` origins (`accounts.google.com`, `beelog-4ec14.firebaseapp.com`, `www.googletagmanager.com`, `firebase.googleapis.com`) with active critical origins (`https://firestore.googleapis.com`, `https://www.googleapis.com`, `https://identitytoolkit.googleapis.com`).
- **Route-level JS code-splitting & deferred Trello fetch (`frontend/src/index.js`, `frontend/src/js/trello.mjs`, `frontend/src/Views/Settings.elm`)**:
  - Lazy-load route/feature JS port modules (`notes.mjs`, `queenRearing.mjs`, `hives.mjs`, `apiaries.mjs`, `uliki.mjs`, `trello.mjs`, `publicProfile.mjs`, `settings.mjs`) dynamically instead of bundling all of them eagerly into the main entry chunk, reducing unused JS (currently 112.9 KiB in `index-*.js`) and main-thread execution time on mobile.
  - Defer Trello API requests (`api.trello.com/.../lists`, `/members/me/boards`) on `/panel/ustawienia` until the user explicitly opens/interacts with the Trello integration section or triggers a refresh, removing the 2.2–2.6 s critical request chain from initial page load.
- **SEO & CSP scope confirmation**:
  - Retain `Disallow: /panel/` in `public/robots.txt` (authenticated routes are intentionally excluded from search indexing; public routes `/`, `/nasze-pasieki`, `/:slug` remain indexable).
  - Retain the enforced `Content-Security-Policy` in `firebase.json` without `require-trusted-types-for 'script'` (unscored in Lighthouse; Trusted Types would risk breaking Elm/third-party DOM sinks without dedicated policy testing).

## Capabilities

### New Capabilities
- `lighthouse-v2-audit-fixes`: Agentic-browsing manifest fixes (`llms.txt` Markdown links, `/.well-known/ai-catalog.json`), conditional Google Sign-In script loading, active preconnect optimization, route-level JS code-splitting, and deferred Trello API fetching.

### Modified Capabilities
- None (no existing spec-level requirements are modified).

## Impact

- **Static public files**: `public/llms.txt`, `public/.well-known/ai-catalog.json`.
- **HTML & entry bundle**: `frontend/index.html`, `frontend/src/index.js`.
- **JS modules**: `frontend/src/js/auth.mjs`, `frontend/src/js/trello.mjs` (and dynamic registration of feature modules).
- **Elm views/update (if Trello fetch is deferred)**: `frontend/src/Views/Settings.elm` / `frontend/src/Main.elm` (or settings update module).
- **No Firestore data model or security rules changes**.

## Decisions

1. **Warunkowe ładowanie Google Sign-In (`frontend/index.html`, `frontend/src/js/auth.mjs`)**: Ładować `https://accounts.google.com/gsi/client` dynamicznie tylko wtedy, gdy użytkownik nie jest zalogowany i w DOM znajduje się kontener `#google-signin-button`, zamiast globalnego tagu `<script>` w `index.html`.
2. **Ścieżka `ai-catalog.json` (`public/.well-known/ai-catalog.json`)**: Udostępnić manifest ARD pod `/.well-known/ai-catalog.json` (z zachowaniem `/ai-catalog.json`), aby uniknąć fallbacku SPA do `index.html`.
3. **Polityka indeksowania (`public/robots.txt`) oraz CSP/Trusted Types (`firebase.json`)**: Zachować `Disallow: /panel/` w `robots.txt` (niski wynik SEO na `/panel/ustawienia` jest zamierzony dla tras prywatnych) oraz zachować obecne CSP bez `require-trusted-types-for 'script'` (audyty CSP/Trusted Types są Unscored w Lighthouse 13.5, a włączenie Trusted Types wymagałoby osobnych testów kompatybilności z Elm i zewnętrznymi skryptami).
