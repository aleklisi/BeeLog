# Notes and Questions — `lighthouse-audit-fixes`

## Fakty AI-resolvable (zweryfikowane w repozytorium)

1. **`robots.txt`, `llms.txt`, `ai-catalog.json` zwracały HTML:** `firebase.json` zawiera regułę `"rewrites": [{ "source": "**", "destination": "/index.html" }]`, a w `dist/` nie ma tych plików statycznych — stąd Lighthouse otrzymał 23-liniowy `index.html` dla `/robots.txt`, `/llms.txt` i `/ai-catalog.json`. (Źródło: `firebase.json`, `lighthouse report.pdf` s. 31–35).
2. **Brak nagłówków `Cache-Control` i bezpieczeństwa:** `firebase.json` nie ma sekcji `hosting.headers`, przez co Firebase Hosting ustawia domyślny TTL `1h` na `/assets/**` i nie wysyła nagłówków `CSP`, `COOP`, `X-Frame-Options`. (Źródło: `firebase.json`, `lighthouse report.pdf` s. 2, 25–26).
3. **Brak `<main>` landmarku:** `frontend/src/Main.elm` (`view`, linie 996–1003) renderuje `pageView` bezpośrednio w `div`, bez elementu `<main>`. (Źródło: `frontend/src/Main.elm#L996-L1003`, `lighthouse report.pdf` s. 14).
4. **Eager import Leaflet:** `frontend/src/index.js` importuje `'leaflet/dist/leaflet.css'` na starcie, a `frontend/src/js/apiaryMap.mjs` statycznie importuje `L from 'leaflet'`, mimo że mapa jest używana wyłącznie w widokach katalogu/mapy pasiek. (Źródło: `frontend/src/index.js#L3`, `frontend/src/js/apiaryMap.mjs#L2`).
5. **Brak `<meta name="description">` i `<link rel="preconnect">`:** `frontend/index.html` nie zawiera tych tagów. (Źródło: `frontend/index.html`, `lighthouse report.pdf` s. 4, 31).
6. **CLS na przycisku Google Sign-In:** `frontend/src/Views/Login.elm` renderuje `#google-signin-button` bez zadeklarowanego `min-height`. (Źródło: `frontend/src/Views/Login.elm#L47`, `lighthouse report.pdf` s. 5).
7. **Brak source map:** `vite.config.mjs` nie ustawia `build.sourcemap`. (Źródło: `vite.config.mjs`, `lighthouse report.pdf` s. 25).

## Pokrycie obszarów Grill me

- **Zachowanie produktu i przepływ użytkownika:** Bez zmian funkcjonalnych dla użytkownika końcowego; poprawki dotyczą nagłówków, metadanych, dostępności (`<main>`) i leniwego ładowania mapy.
- **Model danych oraz Cloud Firestore:** Brak zmian modelu, kolekcji, indeksów ani `firestore.rules`.
- **Uprawnienia i bezpieczeństwo:** Dotyczy nagłówków `CSP`, `COOP` i `X-Frame-Options` w `firebase.json` — otwarte pytanie decyzyjne poniżej (Pytanie 1).
- **Przypadki brzegowe i stany błędów:** Obsługa asynchronicznego ładowania Leaflet (`apiaryMapGeneration` guard przy nawigacji w trakcie ładowania chunka).
- **Offline, PWA, urządzenia mobilne i tryb ciemny (`dark:`):** Brak regresji trybu ciemnego; zmniejszenie CLS i rozmiaru startowego JS poprawia działanie na wolnym 4G (mobile).
- **Wydajność oraz koszt odczytów i zapisów:** Brak dodatkowych odczytów/zapisów Firestore; poprawa FCP/LCP/caching.
- **Testy i kryteria akceptacji:** `make elm_test`, `make e2e_test`, `make test_openspec`, `make test_js` oraz weryfikacja Lighthouse po deployu na dev.

## Otwarte pytania (Grill me — do decyzji użytkownika)

_(Brak — wszystkie pytania decyzyjne zostały rozstrzygnięte.)_

## Decyzje (potwierdzone)

1. **Polityka CSP i Trusted Types (`firebase.json`):** Wybrano opcję **A** — wymuszane `Content-Security-Policy` z jawnie dozwolonymi domenami dla Elm, Firebase, Google Sign-In, GTM oraz Leaflet/OSM i `frame-ancestors 'self'`, bez `require-trusted-types-for 'script'`.
2. **Source maps (`vite.config.mjs`):** Wybrano opcję **A** — włączenie `build.sourcemap: true`.
3. **Polityka indeksowania (`public/robots.txt`):** Wybrano opcję **A** — `Allow: /` dla stron publicznych oraz `Disallow` dla tras wymagających logowania (`/panel/`, `/ustawienia`, `/todo`, `/wydajnosc`).
