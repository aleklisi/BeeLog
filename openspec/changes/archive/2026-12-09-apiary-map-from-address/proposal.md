# Proposal: Mapa pasiek na podstawie adresu w widoku „Nasze pasieki”

## Why
Użytkownicy BeeLog chcą w publicznym katalogu „Nasze pasieki” zobaczyć mapę z lokalizacjami pasiek. Ponieważ profil publiczny nie przechowuje współrzędnych geograficznych (decyzja 17 z `apiary-public-page-and-directory`), lokalizacja na mapie ma być wyznaczana na podstawie pola `addressText` (geokodowanie adresu).

## What Changes
- Dodanie mapy (Leaflet/OpenStreetMap) w widoku katalogu „Nasze pasieki”, nad listą profili, z markerami dla profili mających `addressText`.
- Geokodowanie adresu po stronie klienta przez publiczny Nominatim/OpenStreetMap, sekwencyjnie (maks. 1 zapytanie na sekundę), z progresywnym dodawaniem markerów i cache w `localStorage`.
- Obsługa profili bez adresu / bez wyniku geokodowania (pomijane na mapie, widoczne na liście) oraz stanu pustej mapy z komunikatem.
- Informacja o geokodowaniu przez OpenStreetMap i atrybucja „© OpenStreetMap contributors”; wszystkie teksty w PL/EN.

## Capabilities
### New Capabilities
- `apiary-map-from-address`: mapa pasiek geokodowanych z adresu w katalogu „Nasze pasieki”.

### Modified Capabilities
- `apiary-public-page-and-directory`: katalog zyskuje mapę i geokodowanie adresu.

## Impact
- Affected specs: `apiary-map-from-address`, `apiary-public-page-and-directory`
- Affected code: `frontend/src/Views/` (widok katalogu), `frontend/src/Main.elm` (stan i porty mapy), `frontend/src/index.js` (Leaflet, geokodowanie, cache), `frontend/src/ApiaryMap.elm` (funkcje pomocnicze), `package.json`.
- Bez zmian modelu danych i reguł Firestore: współrzędne nie są zapisywane w profilu.

## Decisions
1. [2026-12-06] Funkcja mapy pasiek (`apiary-map-from-address`) odroczona na później — nie wdrażamy obecnie.
   - Rozważano Google Maps (Maps JavaScript API + Geocoding API): odrzucone z powodu wymagania klucza API, konta rozliczeniowego Google Cloud, kosztów po wyczerpaniu darmowego poziomu oraz wysyłania adresów do Google.
   - Propozycja zakładała Leaflet + OpenStreetMap (darmowe, bez klucza API), ale całą funkcjonalność wstrzymano na czas nieokreślony.
   - **Zastąpiona decyzją 2 (2026-12-08): funkcję przywrócono do realizacji.**
2. [2026-12-08, Grill me] Funkcja zostaje przywrócona do realizacji w wersji Leaflet + OpenStreetMap. Google Maps pozostaje odrzucone z powodów z decyzji 1. Nie zmieniamy modelu danych ani reguł Firestore.
3. [2026-12-08, Grill me] Geokodowanie odbywa się po stronie klienta przez publiczny Nominatim/OpenStreetMap, bez klucza API, sekwencyjnie z odstępem co najmniej 1 sekundy. Markery pojawiają się progresywnie; wyniki trafiają do cache w `localStorage` (sukces: 30 dni, brak wyniku/błąd: 1 dzień).
4. [2026-12-08, Grill me] Mapa jest wyświetlana nad listą profili także wtedy, gdy nie ma żadnego geokodowalnego adresu — wtedy pokazuje komunikat stanu. Profile bez markera pozostają na liście bez zmian.
5. [2026-12-08, Grill me] Pod mapą widnieje atrybucja „© OpenStreetMap contributors” oraz informacja o geokodowaniu adresów przez OpenStreetMap/Nominatim i zapisie w pamięci przeglądarki. Teksty są dostępne w PL i EN, a mapa ma dostępną nazwę i obsługę klawiatury.

## Pytania i odpowiedzi
Brak otwartych pytań blokujących. Szczegóły w `notes_and_questions.md`.
