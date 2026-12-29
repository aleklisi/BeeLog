# Design: Lighthouse v3 Mobile Performance Fixes

## Context

Raport `lighthouse performence mobiel v3.pdf` (Lighthouse 13.5.0 mobile, `https://beelog-4ec14.web.app/panel/ustawienia`) jest kontynuacją zmian v1/v2. Poprzednie zmiany usunęły statyczne `<script src=".../gsi/client">`, dodały lazy-loading modułów portów i odroczyły Trello, ale pomiar v3 nadal pokazuje:

- `auth/iframe.js` + `relyingparty/getProjectConfig` na ścieżce krytycznej (1,7 s) — źródło: domyślny `browserPopupRedirectResolver` w `getAuth()` (resolver `_shouldInitProactively` na mobile).
- GSI ładujące się mimo zalogowania, bo `LoginView` z `#google-signin-button` renderuje się, zanim Firebase Auth zdąży oddać stan `LoggedIn`; `auth.mjs` reaguje na `MutationObserver` i `renderGoogleSignInButton()`.
- `AuthStateUpdated` w `Update/Data.elm` zawsze ustawia `viewState = TodoView` i emituje wszystkie porty ładowania danych, niezależnie od trasy `/panel/ustawienia`.
- `syncAnalyticsConsent` w `auth.mjs` wywoływane na poziomie modułu od razu ładuje `gtag/js`.
- Monolityczny `src/firebase.js` importuje statycznie Auth, Firestore i Analytics; `frontend/src/index.js` importuje `auth.mjs` i Elm synchronicznie.
- `public/.well-known/ai-catalog.json` ma względny URL i typ `text/html`; standard ARD wymaga `/.well-known/ard.json` (lub innego standardowego odkrywania) i poprawnego schematu.

## Goals / Non-Goals

**Goals:**
- Osiągnąć progi z decyzji 4 na `/panel/ustawienia` dla zalogowanego użytkownika: Performance ≥ 90, LCP ≤ 2,5 s, TBT ≤ 200 ms, Best Practices = 100, Agentic = 4/4.
- Usunąć z krytycznej ścieżki startu `gsi/client`, `auth/iframe.js`, `apis.google.com/js/api.js`, `getProjectConfig`, `gtag/js` oraz zbędne listenery Firestore.
- Zachować pełną funkcjonalność logowania Google (GSI credential), emulatorowego logowania hasłem, wylogowania, allowlisty dostępu, analityki z zgodą i wszystkich tras panelu/publicznych.

**Non-Goals:**
- Zmiana `robots.txt` / indeksowanie `/panel/` (SEO 63 jest zamierzone).
- bfcache (świadomie pominięte — Q7 C).
- Zmiana schematu Firestore, reguł bezpieczeństwa lub logiki biznesowej widoków.
- Trusted Types / zmiany CSP.
- Ograniczanie GTM po idle kosztem zgody lub kompletności zdarzeń.

## Decisions

### 1. Auth gate i GSI (Q1, spójne z wymaganiem v2)

- W modelu (`Types/Core.elm` / `Main.elm`) dodać jawny stan „auth jeszcze nierozstrzygnięty” (np. `authResolved : Bool` w `shell`, początkowo `False`, ustawiane na `True` przy `AuthStateUpdated`, `AccessDeniedReceived` i `AccessConfigErrorReceived`). Nie mylić z `LoggedOut`, który obecnie pełni podwójną rolę „jeszcze nie wiemy” i „wylogowany”.
- `view`/`pageForModel` dla prywatnych tras (`/panel...`, `/panel/ustawienia`, `/todo`, `/ustawienia`, `/wydajnosc`, itp.) przy `not authResolved` renderuje lekki placeholder (np. istniejący kontener/szkielet w `<main>`, bez `#google-signin-button`, bez przycisku Google, bez `LoginView`). Publiczne trasy (`PublicLandingView`, `PublicDirectoryView`, `PublicProfileView`) renderują treść od razu i nie zależą od auth gate.
- `auth.mjs`:
  - nie wywołuje `renderGoogleSignInButton()` na starcie modułu;
  - `MutationObserver` reaguje na pojawienie się `#google-signin-button`, ale ładuje GSI/renderuje przycisk tylko gdy `authReady && !isFirebaseAuthenticated` (stan znany z pierwszego `onAuthStateChanged` / `auth.authStateReady()`);
  - przy zalogowaniu usuwa/przestaje renderować przycisk i nie ładuje `gsi/client`;
  - po wylogowaniu (`signOut` / `onAuthStateChanged(null)`) dopiero wtedy renderuje się `LoginView` z `#google-signin-button` i ładuje GSI.
  - dodać bezpieczny fallback, gdy `auth.authStateReady()` / pierwszy callback nie nadejdzie lub rzuci błąd: placeholder nie może zostać na zawsze; przejście do stanu wylogowanego/ekranu błędu logowania bez GSI na prywatnym widoku.
- `__E2E__` musi respektować nową bramkę: helper `signIn` wysyła `authStateChanged` (co ustawia `authResolved = True`). Testy startujące na `/` nadal widzą landing→login zachowanie; testy logowania czekają na `#google-signin-button` po potwierdzeniu wylogowania.

### 2. Firebase Auth bez popup/redirect iframe (Q6)

- Obecnie `getAuth(app)` w `src/firebase.js` instaluje `browserPopupRedirectResolver`, który na mobile/Safari/IOS inicjalizuje proactively iframe (`__/auth/iframe.js` + `getProjectConfig`). Aplikacja używa wyłącznie:
  - `signInWithCredential(auth, GoogleAuthProvider.credential(credential))` (GSI),
  - `signInWithEmailAndPassword` w opcjonalnym hooku emulatora (`frontend/src/js/counters.mjs`),
  - `signOut`, `deleteUser`, `onAuthStateChanged`.
- Zastąpić `getAuth` przez `initializeAuth(app, { persistence: [indexedDBLocalPersistence, browserLocalPersistence, browserSessionPersistence] })` (importy z `firebase/auth`) bez `popupRedirectResolver`. Zachować `connectAuthEmulator` w trybie emulatora.
- Usunąć z `src/firebase.js` nieużywany `signInWithPopup` i zbędne eksporty; `GoogleAuthProvider` potrzebne tylko w `auth.mjs` do `GoogleAuthProvider.credential` (może być importowane z `firebase/auth` w module auth).
- Testy: logowanie przez GSI credential (mock w E2E), emulatorowy login hasłem (`window.__beelogEmulatorSignIn`), logout, delete account. W dokumentacji/notatce zapisać, że przyszłe logowanie popup/redirect wymaga świadomego dodania resolvera (inaczej iframe wróci).

### 3. Route-aware dane i zachowanie trasy (Q2)

- `AuthStateUpdated` dla `uid /= ""`:
  - zamiast na sztywno `viewState = TodoView`, wyznaczyć docelowy widok z bieżącego URL/trasy, jeśli jest to prywatna trasa panelu (np. `Route.fromUrl model.shell.url` → `Settings` → `SettingsView`; `/panel` → `ApiariesView`; `/panel/todo` → `TodoView`; itp.). Dla wejścia z `/`, `/login`, tras publicznych lub nieznanej trasy zachować dotychczasowe domyślne `TodoView` (kompatybilność z obecnymi testami i logowaniem).
  - Wyemitować tylko komendy wymagane przez wybrany widok (wspólna funkcja mapująca `ViewState -> Cmd Msg`, używana przez `AuthStateUpdated`, `applyNavigation` i ewentualnie `UrlChanged`, aby uniknąć rozjazdu logiki).
  - Dla `SettingsView`: `jsLoadUserSettings` (zawsze potrzebne do configu i UI), `jsLoadOwnerPublicProfile` (potrzebne dla domyślnej zakładki `TabPublicProfile`) i `jsSetActiveView []` (brak listenerów apiaries/queen). Nie emitować `jsLoadApiaries`, `jsLoadApiariesDetails`, `jsLoadQueenRearing` dla Ustawień.
  - Dla `TodoView`: obecny zestaw (`apiaries-details`, apiaries gdy niezaładowane, varroa treatments, queen rearing gdy niezaładowane).
  - Dla `ApiariesView` / `MatingApiariesView` / `CommercialApiariesView`: `apiaries` listener + `jsLoadApiaries`; szczegóły/queen dopiero w widokach wymagających.
  - Dla pozostałych widoków zachować istniejące komendy z `applyNavigation`.
- `applyNavigation` dla `SettingsView` powinien wywołać `jsSetActiveView []` (obecnie wpada w `_ -> jsSetActiveView []`, co jest OK) i nie ładować apiaries; upewnić się, że wejście w Ustawienia z innego widoku zwalnia niepotrzebne listenery przez `jsSetActiveView []`.
- `jsLoadOwnerPublicProfile` i `jsLoadUserSettings` pozostają równoległe; UI Ustawień nie może czekać na profil publiczny, żeby wyrenderować podstawowy widok (patrz strategia wydajności).
- Pamiętać o istniejącym sprawdzeniu dostępu w `auth.mjs` (`config/accessControl`, opcjonalnie `allowedEmails/{email}`) — to nie jest „ładowanie danych widoku”, ale nadal musi się zakończyć przed `authStateChanged`/`deliverAccessDecision`.
- Testy Elm: `AuthStateUpdated` na URL `/panel/ustawienia` ustawia `SettingsView` i nie resetuje do `TodoView`; na `/` i `/login` nadal `TodoView`; `NavigationTest`/`AccessControlTest` zaktualizować, jeśli zakładały sztywny `TodoView` dla każdego URL.

### 4. Analityka odroczona do idle (Q3)

- `auth.mjs` rozdziela odczyt zgody od inicjalizacji:
  - `savedConsent` / `consentDecided` / `consentAnalytics` nadal eksportowane synchronicznie dla flag Elm (bez zmian).
  - `syncAnalyticsConsent(enabled)` nie inicjalizuje od razu Analytics/`getAnalytics`. Zapisuje `latestAnalyticsConsent`, aktualizuje kolejkę właściwości/użytkownika.
  - `trackAnalyticsEvent` i `setAnalyticsUserProperties` przed inicjalizacją buforują dane w kolejce (bounded/rozsądny limit lub zachowanie istniejącej logiki: zdarzenia trafiają do `analyticsEventsLog` dopiero po `logEvent`; żeby nie zgubić, kolejka do flush).
  - Po pierwszym renderze (`requestAnimationFrame` + `requestIdleCallback` z fallbackiem `setTimeout(…, 1)` lub analogicznym mechanizmem) uruchomić `ensureAnalyticsInitializedOnlyIfConsentAllowed()`.
  - Przy `shouldEnable && consent still true`: dynamiczny import Analytics SDK (patrz §5), `isSupported()`, `getAnalytics(firebaseApp)`, `setAnalyticsCollectionEnabled`, zastosować najnowsze właściwości i opróżnić kolejkę zdarzeń w kolejności (bez duplikatów), zaktualizować `window.__beelogAnalyticsState`.
  - Gdy użytkownik wyłączy zgodę przed idle: nie inicjalizować, wyczyścić kolejkę, nie ładować skryptu.
  - Po inicjalizacji zmiany zgody działają natychmiast (obecne testy `consent.spec.js` / `analytics.spec.js`); zdarzenia po `setCollectionEnabled(false)` nie są wysyłane.
- `window.__beelogAnalyticsEvents` i `window.__beelogAnalyticsUserProperties` muszą pozostać kompatybilne z istniejącymi testami E2E (poll czeka na init). Dodać test, że przed idle `__beelogAnalyticsState.initialized === false`, a po idle zdarzenia z kolejki są w logu.
- Ładowanie `googletagmanager.com/gtag/js` zapewnia Firebase Analytics SDK; dopóki nie wywołamy `getAnalytics(firebaseApp)`, skrypt nie powinien być wstawiany. Zweryfikować w E2E/sieci, że przed pierwszym renderem/idle nie ma `gtag/js`, a po idle.init pojawia się zgodnie z decyzją.

### 5. Modułowe Firebase i lazy-loading (Q6)

Obecnie `src/firebase.js` miesza konfigurację i wszystkie SDK. Proponowany podział:

- `src/firebaseCore.js` (lub `src/firebase/app.js`): `initializeApp(firebaseConfig)`, `deploymentName`, `googleClientId`, oddzielenie konfiguracji od SDK.
- `src/firebaseAuth.mjs` / `src/firebaseAuth.js`: `initializeAuth` z persistence (bez resolvera), `GoogleAuthProvider`, `signInWithCredential`, `signInWithEmailAndPassword` (dla hooka emulatora), `signOut`, `deleteUser`, `onAuthStateChanged`, `connectAuthEmulator` (gdy emulator), `auth`.
- `src/firebaseFirestore.mjs`: dynamicznie importowany przy pierwszym użyciu (`getFirestore` + używane funkcje) — wszystkie porty, które robią zapytania, importują go dynamicznie lub przez wspólny lazy loader; uwzględnić, że `auth.mjs` potrzebuje Firestore do sprawdzenia dostępu, więc Firestore ładuje się po stronie `onAuthStateChanged` dla zalogowanego użytkownika, a nie na starcie modułu.
- `src/firebaseAnalytics.mjs`: dynamicznie importowany dopiero w odroczonej inicjalizacji analityki z §4.
- `frontend/src/index.js`: importuje tylko Elm, `auth.mjs` (które importuje core + auth, nie Firestore/Analytics statycznie) i moduły potrzebne do startu; reszta przez istniejący `lazyRegister` / dynamic `import()`. `subscriptions.mjs` importuje core/auth/firestore dynamicznie lub jest ładowany po auth.
- `vite.config.mjs`: pozostawić/rozszerzyć grupy chunków `firebase-firestore`, `firebase-auth`, `firebase-analytics`, `firebase` i sprawdzić, że entry oraz chunk auth nie zawiera Firestore/Analytics; w razie potrzeby wymusić osobne chunki przez `manualChunks`/`codeSplitting` i dynamiczne importy. Usunąć nieużywane importy (`signInWithPopup`, zbędne funcje); sprawdzić, skąd bierze się `re2js` (prawdopodobnie zależność Firebase/Auth) i ograniczyć go do ładowanego modułu.
- Krytyczne: uniknąć cyklicznych importów między core/auth/firestore; `auth.mjs` może importować lazy loader Firestore, ale nie top-level `doc/getDoc` z ciężkiego modułu, jeśli to wciąga Firestore do entry. W testach/buildzie zweryfikować rozmiar i zawartość entry (`grep`/analiza źródłowa lub test jednostkowy na `dist/assets/index-*.js` pod kątem sygnatur Firestore/Analytics).

### 6. Manifest ARD i preconnecty (Q5, raport v3)

- **ARD**:
  - `public/.well-known/ai-catalog.json` jest obecnie kopiowany statycznie; dla absolutnego URL per środowisko wygenerować manifest w buildzie (np. mały skrypt Node wywoływany w `package.json` po `vite build` albo plugin Vite w `closeBundle`/`generateBundle`), na podstawie `VITE_FIREBASE_ENV`/`VITE_FIREBASE_PROJECT_ID(_PROD)`:
    - dev (domyślnie): `https://beelog-4ec14.web.app/nasze-pasieki`
    - prod (`VITE_FIREBASE_ENV=prod`): `https://bee-log-prod.web.app/nasze-pasieki`
  - Plik `/.well-known/ard.json` z:
    ```json
    {
      "specVersion": "1.0",
      "host": { "displayName": "BeeLog" },
      "entries": [
        {
          "identifier": "urn:air:beelog:web:public-directory",
          "displayName": "BeeLog Public Apiary Directory",
          "type": "application/vnd.beelog.public-apiary-directory",
          "url": "https://<host>/nasze-pasieki",
          "representativeQueries": ["Find public apiaries in BeeLog", "Browse beekeeping apiary profiles"]
        }
      ]
    }
    ```
    (typ `application/*` własny jest dozwolony przez Lighthouse; nie używać `text/html`).
  - Wygenerować identyczną treść do `/.well-known/ai-catalog.json` i `/ai-catalog.json` (aliasy legacy), tak aby dotychczasowa walidacja v2 nadal przechodziła.
  - Nie dodawać `rel="ai-catalog"`; standardowe odkrywanie przez `/.well-known/ard.json` wystarcza i nie generuje ostrzeżenia o legacy.
- **Preconnecty**: usunąć z `frontend/index.html` `<link rel="preconnect" href="https://firestore.googleapis.com" crossorigin>`, jeśli w nowym starcie nie jest używany przed auth (lub zweryfikować, że nie generuje „Unused preconnect”); pozostawić tylko faktycznie używane originy (np. `https://identitytoolkit.googleapis.com`, `https://www.googleapis.com` jeśli używane), z poprawnym `crossorigin`. Po zmianie potwierdzić w raporcie Lighthouse brak ostrzeżenia o nieużywanym preconnect i ≤ 4 hinty.

### 7. Strategia osiągnięcia progów wydajności

- **Zmniejszenie ścieżki krytycznej**: brak auth iframe/getProjectConfig (Q6), brak GSI i `apis.google.com/js/api.js` na `/panel/ustawienia`, brak GTM przed idle, brak `api.trello.com` (v2), brak zbędnych listenerów Firestore (Q2).
- **Pierwszy render**: placeholder renderuje się natychmiast po inicjalizacji Elm (bez czekania na Firebase Auth). Po rozstrzygnięciu auth:
  - dla `/panel/ustawienia` wyrenderować szkielet Ustawień/tabów możliwie szybko, nie blokując głównego renderu na `jsLoadOwnerPublicProfile`; ustawienia użytkownika i profil mogą przyjść równolegle.
  - rozważyć renderowanie Ustawień z domyślnymi wartościami konfiguracji, dopóki `UserSettingsReceived` nie nadejdzie (stan ładowania zamiast pustego ekranu), ale bez zmiany logiki zapisu.
- **JS main-thread**: dynamiczne importy rozbijają Firestore/Analytics i istniejące moduły portów; usunięcie `signInWithPopup`/nieużywanych eksportów zmniejsza chunk `firebase`.
- **Pomiar**: po implementacji i wdrożeniu na dev wykonać Lighthouse 13.5.0 mobile dla zalogowanego `/panel/ustawienia` (kilka przebiegów, mediana/raport), zapisać wyniki w notatkach/tasks; jeśli któryś próg nie jest spełniony, kontynuować optymalizację (np. dalsze rozbicie Main.elm / deferencja niekrytycznych elementów), nie obniżać progów bez decyzji użytkownika.

## Risks / Trade-offs

- **Auth gate vs testy E2E**: istniejące testy wysyłają `authStateChanged` bezpośrednio i zakładają natychmiastowy widok; dodanie `authResolved` wymaga aktualizacji helperów/oczekiwań, a w `__E2E__` trzeba zachować szybkie rozstrzyganie (bez czekania na sieć Firebase).
- **`initializeAuth` bez resolvera**: jeśli w przyszłości pojawi się logowanie popup/redirect, trzeba jawnie dodać resolver; obecnie aplikacja go nie używa (potwierdzone w kodzie). Emulatorowy `signInWithEmailAndPassword` musi działać z persistence (bez resolvera).
- **Dynamiczny Firestore w `auth.mjs`**: sprawdzanie dostępu (`config/accessControl`) nadal wymaga Firestore, więc jego chunk będzie ładowany po zalogowaniu/na starcie dla zalogowanego; kluczowe jest, aby nie był w entry i nie ładował się dla wylogowanego użytkownika ani publicznego landing page bez potrzeby. Uważać na top-level importy w `subscriptions.mjs`.
- **Kolejka analityki**: opóźnienie inicjalizacji może zmienić kolejność/„czas” zdarzeń startowych; testy E2E muszą poczekać na `initialized`/flush. Zdarzenia przed idle muszą zostać zachowane, a przy wycofaniu zgody usunięte; nie może rosnąć w nieskończoność (można ograniczyć rozsądnym limitem, ale bez gubienia w normalnym starcie).
- **Generowanie manifestu ARD w buildzie**: build dev/prod musi nadpisywać statyczne pliki w `dist/` po kopiowaniu `public/`; obecny skrypt `build` przenosi `dist/frontend/*` do `dist/` — generator trzeba podpiąć w odpowiednim momencie (np. plugin Vite lub skrypt po obu krokach) i dodać test dla obu środowisk bez wymagania prawdziwych sekretów.
- **Cele wydajności**: LCP ≤ 2,5 s na Slow 4G z Firestore może być wymagające; jeśli po powyższych zmianach próg nie zostanie osiągnięty, konieczne będą dalsze optymalizacje (np. szybszy pierwszy render szkieletu, mniejsze chunki, deferencja niekrytycznego JS), a nie obniżanie progu.
- **bfcache**: świadomie pominięty (Q7 C); audyt może pozostać niebieski, ale nie jest kryterium akceptacji.
