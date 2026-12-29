# Tasks: Kontekst pogodowy przy przeglądach i osypie warrozy (`weather-context-for-inspections`)

## 1. Konfiguracja i moduł JS

- [x] 1.1 Dodać `https://api.open-meteo.com` do `connect-src` w `firebase.json`.
- [x] 1.2 Utworzyć leniwie ładowany moduł `frontend/src/js/weather.mjs` z wywołaniem Open-Meteo, timeoutem 8 s i cache `localStorage` (`beelog_weather_cache_v1`).
- [x] 1.3 Wyeksportować/ponownie użyć odczyt współrzędnych z cache geokodowania w `frontend/src/js/apiaryMap.mjs`.
- [x] 1.4 Podpiąć `weather.mjs` w `frontend/src/index.js` z leniwym importem.

## 2. Integracja Elm i UI

- [x] 2.1 Dodać porty `jsFetchWeather` / `weatherReceived` i stan ładowania/błędu w modelu.
- [x] 2.2 Dodać przycisk „Dodaj pogodę” w formularzu notatki ula (`Views/HiveNotes.elm`) i pomiaru warrozy (`Views/VarroaPanel.elm`), wstawiający edytowalny wiersz `[POGODA]` / `[WEATHER]`.
- [x] 2.3 Dodać tłumaczenia PL/EN oraz informację o Open-Meteo w `Views/PrivacyPolicy.elm`.
- [x] 2.4 Dodać nazwę miejscowości (miasta) do wiersza pogodowego na podstawie adresu z profilu publicznego lub Nominatim.

## 3. Testy i weryfikacja

- [x] 3.1 Dodać testy JS (`make test_js`) dla parsera Open-Meteo, cache TTL i błędów sieci.
- [x] 3.2 Dodać testy Elm (`make elm_test`) dla formatowania wiersza pogodowego i obsługi błędów.
- [x] 3.3 Dodać test E2E (`make e2e_test`) z mockowanym `api.open-meteo.com` i scenariuszem offline/500.
- [x] 3.4 Zweryfikować `make all_test`.
