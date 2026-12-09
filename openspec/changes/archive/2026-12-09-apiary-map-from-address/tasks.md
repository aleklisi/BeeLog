# Tasks

## 1. Zależność mapy i styl bazowy

- [x] 1.1 Dodać `leaflet` do `dependencies` w `package.json`, zaimportować `leaflet/dist/leaflet.css` w `frontend/src/index.js` i zweryfikować powodzenie `npm install` oraz `make build`.
- [x] 1.2 Dodać w `frontend/src/styles.css` style kontenera `.leaflet-container` (wysokość, obramowanie, `z-index: 0`, tło dla trybu ciemnego) i zweryfikować, że `make build` nadal przechodzi.

## 2. Model i logika pomocnicza mapy w Elm

- [x] 2.1 Utworzyć `frontend/src/ApiaryMap.elm` z typami `MapLocation` i `GeocodeCandidate`, filtrowaniem profili po niepustym `addressText` oraz scalaniem lokalizacji bez duplikatów; zweryfikować testami jednostkowymi w `frontend/tests/ApiaryMapTest.elm`.
- [x] 2.2 Dodać w `ApiaryMap.elm` funkcje tekstów stanu mapy (ładowanie, liczba zlokalizowanych, brak adresów, brak wyników) dla PL/EN; zweryfikować testami jednostkowymi scenariuszy językowych i brzegowych.
- [x] 2.3 Rozszerzyć `Model` w `frontend/src/Main.elm` o lokalizacje, licznik oczekujących i nieudanych oraz dodać dekoder portu `apiaryMapLocationsReceived`; zweryfikować przez `make elm_test` i kompilację `make build`.

## 3. Geokodowanie i cache w JavaScript

- [x] 3.1 Zaimplementować w `frontend/src/index.js` port `jsGeocodeApiaryAddresses` z sekwencyjną kolejką co najmniej 1 s, obsługą błędów HTTP/JSON/timeout i generacjami anulującymi nieaktualne wyniki; zweryfikować testem E2E, że katalog z wieloma adresami nie wykonuje zapytań równoległych.
- [x] 3.2 Zaimplementować wersjonowany cache `localStorage` (sukces 30 dni, brak wyniku 1 dzień) odporny na uszkodzone dane i błędy zapisu; zweryfikować testem E2E, że powtórne otwarcie katalogu korzysta z cache bez sieci.
- [x] 3.3 Dodać deterministyczne geokodowanie w trybie `window.__E2E__` (bez Nominatim i bez kafli) oraz wysyłanie snapshotu przez port `apiaryMapLocationsReceived`; zweryfikować testem E2E, że markery pojawiają się bez żądań sieciowych.

## 4. Widok mapy i integracja z katalogiem

- [x] 4.1 Dodać porty `jsInitApiaryMap`, `jsUpdateApiaryMap` i `jsClearApiaryMap`, tworzenie/aktualizację/usuwanie mapy Leaflet oraz markery z dymkiem (nazwa, adres, link do profilu); zweryfikować testem E2E liczby markerów i linku w dymku.
- [x] 4.2 Wyświetlić mapę nad listą w `publicDirectoryView` wraz z atrybucją OSM, informacją o geokodowaniu, komunikatami stanu PL/EN i dostępną nazwą; zweryfikować testem E2E widoczności mapy, atrybucji i komunikatów.
- [x] 4.3 Zapewnić responsywność i tryb ciemny mapy oraz wywoływanie geokodowania po pobraniu katalogu i czyszczenie mapy przy zmianie widoku; zweryfikować testem E2E na wąskim viewportcie i po nawigacji wstecz/dalej.

## 5. Testy integracyjne i dokumentacja

- [x] 5.1 Zaktualizować `e2e/public-profiles.spec.js` (mapa istnieje, profile bez adresu pozostają na liście) i dodać test katalogu z adresami oraz pustej mapy; zweryfikować przez `make e2e_test`.
- [x] 5.2 Uzupełnić `README.md` o mapę pasiek i geokodowanie oraz dopisać wpis w `CHANGELOG.md`; zweryfikować, że opis zgadza się z zachowaniem aplikacji.
- [x] 5.3 Uruchomić `make test_openspec`, `make elm_test`, `make e2e_test` i `make build`, doprowadzić do zielonego wyniku i potwierdzić zgodność z `openspec/changes/apiary-map-from-address/specs/`.

## Workflow follow-up

- Po spełnieniu wymagań przeglądu zarchiwizować zmianę zgodnie z workflow OpenSpec.
