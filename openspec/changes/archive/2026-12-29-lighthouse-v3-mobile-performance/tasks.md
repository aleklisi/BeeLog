# Tasks: Lighthouse v3 Mobile Performance Fixes

## 1. Auth gate i warunkowe GSI

- [x] 1.1 Dodać w modelu/shell jawny stan `authResolved` (początkowo `False`; `True` po `AuthStateUpdated`, `AccessDeniedReceived`, `AccessConfigErrorReceived`) i bramkę w `Main.elm`: prywatne trasy przed rozstrzygnięciem auth renderują lekki placeholder bez `#google-signin-button`; publiczne trasy renderują treść od razu.
- [x] 1.2 Obsłużyć błąd/timeout rozstrzygania auth (`auth.authStateReady()`/pierwszy `onAuthStateChanged`): placeholder nie może zostać na stałe; przejście do logowania/ekranu błędu bez GSI na prywatnym widoku.
- [x] 1.3 Zmienić `frontend/src/js/auth.mjs`: usunąć startowe `renderGoogleSignInButton()`; ładować `gsi/client` i renderować przycisk tylko gdy auth jest rozstrzygnięte jako wylogowane i `#google-signin-button` jest w DOM; po zalogowaniu nie renderować/nie ładować GSI; po wylogowaniu załadować GSI dopiero z ekranem logowania.
- [x] 1.4 Zaktualizować/dodać testy (Elm + E2E): placeholder na `/panel/ustawienia` przed auth, brak `#google-signin-button` i `gsi/client` dla zalogowanego, ładowanie GSI dopiero po wylogowaniu/ekranie logowania; dostosować `e2e/helpers/session.js` i testy logowania do nowej bramki.

## 2. Firebase Auth bez auth iframe i modułowy Firebase

- [x] 2.1 Rozdzielić `src/firebase.js` na moduły: core (app/config), auth (`initializeAuth` z persistence, bez `browserPopupRedirectResolver`), firestore (dynamiczny loader), analytics (dynamiczny import); zachować `connectAuthEmulator` i emulatorowy `signInWithEmailAndPassword` (`window.__beelogEmulatorSignIn`).
- [x] 2.2 Usunąć nieużywane eksporty/importy (`signInWithPopup`, zbędne funkcje) z grafu startowego; przenieść `GoogleAuthProvider`/`signInWithCredential` do modułu auth.
- [x] 2.3 Dodać dynamiczne importy Firestore w modułach portów oraz tak, aby `auth.mjs` ładował Firestore dopiero po stronie wywołania sprawdzenia dostępu dla zalogowanego użytkownika (nie w entry ani dla publicznego `/` bez potrzeby); zweryfikować brak cykli importów.
- [x] 2.4 Dostosować `frontend/src/index.js` i `frontend/src/js/subscriptions.mjs` do nowych modułów; upewnić się, że entry nie importuje statycznie Firestore/Analytics, a istniejące lazy porty działają bez gubienia komunikatów.
- [x] 2.5 Zaktualizować `vite.config.mjs` (grupy chunków / dynamiczne importy) i zweryfikować w buildzie, że entry oraz chunk auth nie zawierają Firestore/Analytics, a `firebase-firestore`/`firebase-auth`/`firebase-analytics` są osobnymi chunkami.
- [x] 2.6 Dodać/utrzymać testy logowania (GSI credential, emulator hasło, logout, delete account) oraz test sieci/build potwierdzający brak `__/auth/iframe`, `apis.google.com/js/api.js`, `relyingparty/getProjectConfig` na `/panel/ustawienia`.

## 3. Route-aware dane i zachowanie trasy

- [x] 3.1 W `Update/Data.elm` (`AuthStateUpdated`) zachować prywatną trasę z URL (np. `/panel/ustawienia` → `SettingsView`, `/panel` → `ApiariesView`), z fallbackiem `TodoView` dla `/`, `/login`, tras publicznych i nieznanych; nie resetować `/panel/ustawienia` do `TodoView`.
- [x] 3.2 Wydzielić wspólną funkcję mapującą `ViewState` → komendy ładowania danych używającą istniejących portów i użyć jej w `AuthStateUpdated`, `applyNavigation` i innych miejscach ładowania po nawigacji, tak aby na `SettingsView` ładować tylko `jsLoadUserSettings`, `jsLoadOwnerPublicProfile` i `jsSetActiveView []` (bez `jsLoadApiaries`, `jsLoadApiariesDetails`, `jsLoadQueenRearing`).
- [x] 3.3 Upewnić się, że wejście na `TodoView`/widoki pasieczysk nadal ładuje wymagane dane (apiaries/details/queen rearing/varroa), a przejście do Ustawień zwalnia niepotrzebne listenery przez `jsSetActiveView []`.
- [x] 3.4 Dodać/aktualizować testy Elm: `AuthStateUpdated` z URL `/panel/ustawienia` zachowuje `SettingsView` i nie ładuje apiaries/queen; `/` i `/login` nadal `TodoView`; nawigacja na Todo/Apiaries ładuje wymagane dane; zaktualizować testy zakładające sztywny `TodoView` (np. `NavigationTest`, `AccessControlTest`, testy E2E).
- [x] 3.5 Dodać test E2E dla zalogowanego `/panel/ustawienia`: brak zapytań/listenerów `pasieczyska`, braku subskrypcji queen rearing i braku `jsLoadApiariesDetails`, przy zachowaniu odczytów ustawień użytkownika i profilu publicznego (oraz istniejącego sprawdzenia dostępu).

## 4. Odroczona analityka z kolejką zdarzeń

- [x] 4.1 Przebudować `syncAnalyticsConsent` w `auth.mjs`: nie inicjalizować Analytics/GTM na starcie modułu; buforować zdarzenia i właściwości użytkownika; inicjalizować po pierwszym renderze w `requestIdleCallback` (fallback `setTimeout`) tylko gdy zgoda = `true`.
- [x] 4.2 Po inicjalizacji zastosować najnowsze właściwości i wysłać zakolejkowane zdarzenia w kolejności (bez duplikatów); przy wycofaniu zgody przed idle nie ładować skryptu i wyczyścić kolejkę; po inicjalizacji natychmiast reagować na zmianę zgody (enable/disable).
- [x] 4.3 Zachować kompatybilność `window.__beelogAnalyticsState`, `window.__beelogAnalyticsEvents`, `window.__beelogAnalyticsUserProperties`; dodać testy JS/E2E, że przed pierwszym renderem/idle nie ma `googletagmanager.com/gtag/js` i zdarzenia nie giną, a po idle są dostarczone.
- [x] 4.4 Zaktualizować istniejące testy zgody/analityki (`e2e/cross-cutting/consent.spec.js`, `analytics.spec.js`) do asynchronicznej inicjalizacji (oczekiwanie na stan po idle, bez zmiany oczekiwanych wyników).

## 5. Manifest ARD i preconnecty

- [x] 5.1 Dodać generator manifestu ARD (plugin Vite lub skrypt build) tworzący `dist/.well-known/ard.json`, `dist/.well-known/ai-catalog.json` i `dist/ai-catalog.json` z absolutnym URL zależnym od środowiska (`https://beelog-4ec14.web.app/nasze-pasieki` dla dev, `https://bee-log-prod.web.app/nasze-pasieki` dla prod), poprawnym identyfikatorem `urn:air:...`, 2–5 `representativeQueries` i typem `application/*` (nie `text/html`).
- [x] 5.2 Podpiąć generator w `package.json`/`vite.config.mjs` dla `build`/`build:dev`/`build:prod` (po przeniesieniu `dist/frontend/*` do `dist/` lub w odpowiednim hooku) i usunąć/oznaczyć źródłowe pliki statyczne tak, aby nie nadpisywały wygenerowanego manifestu.
- [x] 5.3 Dodać test JS/build sprawdzający poprawność i absolutny URL manifestu dla dev i prod oraz identyczność aliasów; zaktualizować testy OpenSpec/e2e jeśli sprawdzają ARD.
- [x] 5.4 Zweryfikować/usunąć nieużywany `<link rel="preconnect" href="https://firestore.googleapis.com" ...>` w `frontend/index.html` i pozostawić wyłącznie aktywne originy z poprawnym `crossorigin`; potwierdzić brak ostrzeżenia „Unused preconnect” w Lighthouse.

## 6. Testy, pomiar i domknięcie

- [x] 6.1 Uruchomić `make all_test` (`elm_test`, `e2e_test`, `test_openspec`, `test_js`) i doprowadzić do zielonego wyniku.
- [x] 6.2 Uruchomić `make build-dev` i sprawdzić: manifest ARD na `/.well-known/ard.json` i aliasach, brak Firestore/Analytics w entry, osobne chunki Firebase, brak `gsi`/auth iframe/GTM przed pierwszym renderem/idle na `/panel/ustawienia`.
- [ ] 6.3 Wdrożyć na dev (`make deploy-dev`) i wykonać co najmniej jeden pełny audyt Lighthouse 13.5.0 mobile dla zalogowanego `/panel/ustawienia`; potwierdzić Performance ≥ 90, LCP ≤ 2,5 s, TBT ≤ 200 ms, Best Practices = 100, Agentic 4/4, CLS ≤ 0,1 oraz brak `gsi/client`, `auth/iframe.js`, `apis.google.com/js/api.js`, `getProjectConfig` i `gtag/js` przed pierwszym renderem/idle. Zapisać raport/wyniki w notatkach change'a.
- [x] 6.4 Zaktualizować lokalną kolejkę `SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md` (oznaczenie postępu/archiwizacji), dopisać wpis w `CHANGELOG.md` po implementacji oraz zweryfikować `README.md` pod kątem zmian widocznych dla użytkownika (manifesty ARD, logowanie/wydajność) i zaktualizować go tylko jeśli to konieczne.
