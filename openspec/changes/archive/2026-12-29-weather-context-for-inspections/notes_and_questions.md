# Grill me — notatki i pytania (`weather-context-for-inspections`)

## Fakty AI-resolvable (zweryfikowane w repozytorium)

- `frontend/src/js/apiaryMap.mjs` już implementuje geokodowanie adresów przez Nominatim i zapisuje wyniki w `localStorage` pod kluczem `beelog_geocode_cache_v1` (TTL sukcesu: 30 dni).
- `firebase.json` posiada ścisły `Content-Security-Policy`, który nie zawiera jeszcze `https://api.open-meteo.com` w `connect-src`.
- `lighthouse-v2-audit-fixes` wymaga leniwego ładowania modułów portów JS w `frontend/src/index.js`.

## Ocena obszarów checklisty Grill me

- **Zachowanie produktu i przepływ użytkownika:** opisane (przycisk w notatce/warrozie, brak blokowania zapisu).
- **Model danych oraz Cloud Firestore:** bez zmian schematu; tekst dopisany do treści notatki.
- **Uprawnienia i bezpieczeństwo:** brak klucza API, brak przesyłania danych osobowych (tylko zaokrąglone współrzędne), rozszerzenie CSP wyłącznie o `https://api.open-meteo.com`.
- **Przypadki brzegowe i stany błędów:** brak adresu pasieki, offline, timeout 8 s, błąd HTTP 500, brak duplikowania linii.
- **Offline, PWA, mobile, `dark:`:** czyta cache offline, nie blokuje zapisu, `Ui.Components` / `dark:`.
- **Wydajność i koszt:** darmowe Open-Meteo, leniwy import `weather.mjs`, cache TTL 30 min / 30 dni.
- **Testy i kryteria akceptacji:** JS, Elm, Playwright (`page.route` mock).

## Decyzje (potwierdzone) i status pytań

Wszystkie pytania blokujące zostały rozstrzygnięte na etapie implementacji (2026-12-29); `#TO_REVIEW` zdjęte ze `spec.md`.

1. **Automatyczne vs ręczne pobieranie — decyzja: wyłącznie ręczne pobieranie przyciskiem „Dodaj pogodę” w notatce ula i pomiarze warrozy.** Bez automatycznego pobierania przy otwieraniu formularza i bez globalnego przełącznika w Ustawieniach. Blokuje: nie.
2. **Wykorzystanie na wykresie warrozy — decyzja: odłożone do kolejnej iteracji.** Nie blokuje wdrożenia. Blokuje: nie.
