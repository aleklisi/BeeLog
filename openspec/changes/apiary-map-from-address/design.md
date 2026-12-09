# Design: Mapa pasiek z adresu

## Context
Katalog „Nasze pasieki” pobiera do 100 opublikowanych profili przez `jsLoadPublicDirectory` i renderuje listę w `publicDirectoryView` (`frontend/src/Main.elm`). Publiczny profil zawiera wyłącznie `addressText`; nie ma współrzędnych ani pola `location` (decyzja 17 archiwalnej zmiany `apiary-public-page-and-directory`). Aplikacja to Elm + Vite, a integracje przeglądarkowe (Firebase, porty) żyją w `frontend/src/index.js`. Patrz `proposal.md` — Why.

## Goals / Non-Goals

**Goals:**
- Pokazać mapę nad listą katalogu z markerami wyznaczonymi z `addressText`.
- Geokodować adresy po stronie klienta bez klucza API, z poszanowaniem limitu Nominatim.
- Utrzymać listę profili bez zmian, także dla adresów bez wyniku.
- Zachować PL/EN, tryb ciemny, mobile i dostępność.

**Non-Goals:**
- Zapisywanie współrzędnych w Firestore lub zmiana modelu publicznego profilu.
- Backendowy proxy, klucze API, Google Maps.
- Klastrowanie markerów (limit katalogu to 100).
- Dokładna lokalizacja pasieki; adres jest geokodowany do przybliżonego punktu.

## Decisions

### Leaflet + OpenStreetMap zamiast Google Maps
Leaflet 1.9 i kafle OSM nie wymagają klucza API ani konta rozliczeniowego. Google Maps odrzucono już w decyzji 1/2 proposal. Leaflet jest importowany z npm (`leaflet`), a jego CSS z `leaflet/dist/leaflet.css`. Kafle ładują się z `https://tile.openstreetmap.org/{z}/{x}/{y}.png` z wymaganą atrybucją.

### Geokodowanie po stronie klienta przez Nominatim
`fetch` do `https://nominatim.openstreetmap.org/search?format=jsonv2&limit=1&q=...`. Brak klucza API, wysyłane są wyłącznie publiczne adresy. Kolejka jest sekwencyjna z odstępem 1100 ms między startami żądań, aby spełnić politykę „maksymalnie 1 zapytanie na sekundę”. Alternatywy: proxy Firebase (dodatkowy koszt i backend) oraz ręczne współrzędne (zmiana modelu danych) — odrzucone.

### Cache w localStorage z TTL
Klucz `beelog_geocode_cache_v1` przechowuje mapę znormalizowany adres → `{ lat, lng, cachedAt, found }`. Sukces ważny 30 dni, negatywny wynik 1 dzień. Cache współdzieli wyniki dla identycznych adresów i czyni powtórne wejścia natychmiastowymi. Uszkodzony JSON jest ignorowany i nadpisywany; błędy zapisu (tryb prywatny, quota) są połykane, a mapa działa dalej.

### Elm zarządza stanem, JS imperatywną mapą
Elm przechowuje `publicDirectoryMapLocations`, `publicDirectoryMapPending`, `publicDirectoryMapFailed` i wysyła port `jsGeocodeApiaryAddresses` z kandydatami po pobraniu katalogu. JS prowadzi kolejkę, cache i wysyła z powrotem pełny snapshot przez port `apiaryMapLocationsReceived`. Elm renderuje `<div id="public-directory-map">`; port `jsInitApiaryMap` tworzy `L.map`, a `jsUpdateApiaryMap` odświeża warstwę markerów. `jsClearApiaryMap` usuwa instancję przy wyjściu z widoku. Dzięki temu Elm nie importuje Leaflet, a cykl życia mapy jest jawny.

### Progresywne markery i stabilność widoku
Każdy wynik (z cache lub sieci) natychmiast aktualizuje snapshot, więc markery dodają się stopniowo. Każde wywołanie geokodowania otrzymuje numer generacji; wyniki starej generacji są ignorowane po zmianie widoku. Dopasowanie widoku (`fitBounds`) wykonuje się tylko przy pierwszym niepustym zestawie lub zmianie liczby markerów, żeby nie przeskakiwać mapy przy każdej aktualizacji.

### Deterministyczny tryb E2E
Gdy `window.__E2E__` jest prawdziwe, geokodowanie nie wykonuje żądań sieciowych: współrzędne są wyliczane stabilnym hashem z adresu, opóźnienie kolejki wynosi 0, a warstwa kafli nie jest dodawana. Dzięki temu testy Playwright są szybkie, offline i nie obciążają Nominatim. Markery są raportowane w `window.__E2E_MAP__` oraz przez `data-testid` na elementach Leaflet.

## Risks / Trade-offs

- **Limit i dostępność Nominatim** → kolejka 1 req/s, cache 30 dni, negatywny cache, brak zapytań w E2E; przy niedostępności usługi lista nadal działa.
- **Jakość adresów** → geokodowanie może wskazać przybliżony punkt lub nic; UI wyraźnie mówi, że lokalizacja pochodzi z adresu, a markery są przybliżone.
- **Prywatność** → adresy są publiczne w profilu, ale trafiają do OSM; pod mapą widnieje informacja o geokodowaniu i cache.
- **Wydajność zimnego cache** → do 100 sekund na pełny zestaw; progresywne markery i natychmiastowe wyniki z cache łagodzą odczucie.
- **Leaflet a style Tailwind** → `leaflet-container` dostaje `z-index: 0`, wysokość i obramowanie w `styles.css`, aby nie przykrywać modali.
- **localStorage niedostępny** → zapis i odczyt w `try/catch`, brak cache nie blokuje mapy.

## Migration Plan
1. `npm install` dodaje `leaflet` do zależności.
2. Wdrożenie statycznego frontendu; brak migracji danych i zmian w Firestore.
3. Rollback: usunięcie portów/komponentu mapy i zależności `leaflet`; dane profili pozostają nietknięte.

## Open Questions
Brak.
