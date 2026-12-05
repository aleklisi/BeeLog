# Proposal: Mapa pasiek na podstawie adresu w widoku „Nasze pasieki”

## Why
Użytkownicy BeeLog chcą w publicznym katalogu „Nasze pasieki” zobaczyć mapę z lokalizacjami pasiek. Ponieważ profil publiczny nie przechowuje współrzędnych geograficznych (decyzja 17 z `apiary-public-page-and-directory`), lokalizacja na mapie ma być wyznaczana na podstawie pola `addressText` (geokodowanie adresu).

## What Changes
- Dodanie mapy (Leaflet/OpenStreetMap) w widoku katalogu „Nasze pasieki”, z markerami dla profili mających `addressText`.
- Geokodowanie adresu po stronie klienta (lub usługi) do współrzędnych, z cache.
- Obsługa profili bez adresu / bez wyniku geokodowania (pomijane na mapie, widoczne na liście).

## Capabilities
### New Capabilities
- `apiary-map-from-address`: mapa pasiek geokodowanych z adresu w katalogu „Nasze pasieki”.

### Modified Capabilities
- `apiary-public-page-and-directory`: katalog zyskuje mapę i geokodowanie adresu.

## Impact
- Affected specs: `apiary-map-from-address`, `apiary-public-page-and-directory`
- Affected code: `frontend/src/Views/` (widok katalogu), `frontend/src/index.js` (Leaflet, geokodowanie), `package.json`.

## Decisions
#TO_REVIEW

## Pytania i odpowiedzi
#TO_REVIEW
