# Notatki i pytania — mapa pasiek z adresu

## Fakty ustalone przez agenta (AI-resolvable)

- Katalog `/nasze-pasieki` pobiera maksymalnie 100 opublikowanych profili przez port `jsLoadPublicDirectory` i sortuje po `updatedAt` malejąco. Źródło: `frontend/src/index.js` (`jsLoadPublicDirectory`), `frontend/src/Main.elm`.
- Publiczny profil zawiera `slug`, `displayName`, `descriptionMarkdown`, `photoDataUrl`, `addressText`, `phone`, `published`; brak współrzędnych. Źródło: `frontend/src/Types/Core.elm`, `openspec/specs/apiary-public-page-and-directory/spec.md`.
- Widok katalogu `publicDirectoryView` nie przyjmuje obiektu tłumaczeń; używa lokalnej zmiennej `english`. Źródło: `frontend/src/Main.elm`.
- Projekt nie ma zależności Leaflet ani geokodowania. Źródło: `package.json`, `frontend/src/index.js`.
- Test E2E katalogu obecnie wymaga braku mapy (`public-directory-map` ma count 0) i będzie wymagał aktualizacji. Źródło: `e2e/public-profiles.spec.js`.
- Tryb E2E opiera się na `window.__E2E__` i `localStorage['__E2E_STATE__']`. Źródło: `frontend/src/index.js`, `e2e/public-profiles.spec.js`.
- Testy uruchamiane są wyłącznie przez `make` (`make elm_test`, `make e2e_test`, `make test_openspec`). Źródło: `AGENTS.md`, `Makefile`.
- Polityka Nominatim: maksymalnie 1 zapytanie na sekundę i zakaz masowego geokodowania; wymagana identyfikacja aplikacji przez Referer/User-Agent oraz atrybucja OSM. Źródło: <https://operations.osmfoundation.org/policies/nominatim/>.

## Decyzje (potwierdzone)

1. [2026-12-08] Przywrócenie funkcji do realizacji; Leaflet + OpenStreetMap, bez Google Maps i bez zmian modelu danych.
2. [2026-12-08] Geokodowanie po stronie klienta przez Nominatim, sekwencyjnie co najmniej 1 s między żądaniami, z progresywnymi markerami.
3. [2026-12-08] Mapa nad listą, zawsze widoczna także przy braku markerów, z komunikatem stanu.
4. [2026-12-08] Cache w `localStorage`: sukces 30 dni, brak wyniku/błąd 1 dzień; informacja o przetwarzaniu adresów i atrybucja OSM pod mapą.

## Przegląd obszarów (Grill me)

- **Zachowanie produktu i przepływ użytkownika:** katalog pozostaje listą; mapa jest dodatkiem nad listą. Profil bez markera nie znika. Decyzja 3.
- **Model danych i Firestore:** bez zmian; współrzędne żyją tylko w pamięci i `localStorage`. Decyzja 1.
- **Uprawnienia i bezpieczeństwo:** geokodowane są wyłącznie publiczne adresy; brak nowych zapisów i reguł Firestore. Link w dymku budowany przez DOM API, bez wstrzykiwania HTML.
- **Przypadki brzegowe i stany błędów:** pusty adres, brak wyniku, błąd HTTP, niepoprawny JSON, timeout, uszkodzony cache, brak `localStorage` — wszystkie prowadzą do braku markera lub braku cache, bez blokowania listy. Decyzja 4.
- **Offline, PWA, urządzenia mobilne i tryb ciemny:** brak kafli lub sieci nie blokuje listy ani markerów z cache; mapa ma stałą wysokość responsywną i style `dark:`. Decyzja 4.
- **Wydajność i koszt:** maksymalnie 100 adresów, jeden request na sekundę, cache 30 dni, brak zapytań w E2E; brak kosztu API.
- **Testy i kryteria akceptacji:** testy jednostkowe Elm dla filtrowania, scalania i komunikatów; E2E z deterministycznymi współrzędnymi i bez sieci. Decyzja 4.

## Pytania otwarte

Brak. `#TO_REVIEW` zdjęty po sesji Grill me 2026-12-08.
