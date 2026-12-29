# Design: Kontekst pogodowy przy przeglądach i osypie warrozy (`weather-context-for-inspections`)

## Architecture

1. **Rozwiązywanie współrzędnych pasieki:**
   - Wspólny, czysty moduł `frontend/src/js/geocodeCache.mjs` (używany przez `apiaryMap.mjs` i `weather.mjs`) obsługuje cache `beelog_geocode_cache_v1` (sukces 30 dni, błąd 24 h, limit 1 req/s, timeout).
   - Adres pochodzi z profilu publicznego właściciela (`publicProfile.addressText`), ładowanego także w widoku karty ula.
   - Jeśli adres ma już zgeokodowane współrzędne w cache, używamy `lat`/`lon` bez żądania do Nominatim. Jeśli nie — geokodujemy zgodnie z istniejącym limitem 1 req/s i timeoutem; błąd geokodowania zwraca nieblokujący komunikat.
2. **Moduł `frontend/src/js/weather.mjs` (ładowany leniwie):**
   - Funkcja `fetchWeatherForCoords(lat, lon, dateIso)`:
     - Dla dzisiejszej daty: `https://api.open-meteo.com/v1/forecast?latitude=...&longitude=...&current=temperature_2m,precipitation,wind_speed_10m,weather_code&timezone=auto`.
     - Dla przeszłej daty: `https://api.open-meteo.com/v1/forecast?latitude=...&longitude=...&start_date=YYYY-MM-DD&end_date=YYYY-MM-DD&daily=temperature_2m_mean,precipitation_sum,wind_speed_10m_max,weather_code&timezone=auto`.
   - Timeout 8000 ms (`AbortController`).
   - Cache w `localStorage` pod kluczem `beelog_weather_cache_v1`:
     - klucz: `lat.toFixed(2)|lon.toFixed(2)|dateIso`
     - TTL: 30 min dla dzisiaj, 30 dni dla dat przeszłych.
   - Zwraca do Elm znormalizowany wynik: `Ok { tempC, windKmh, precipMm, code, summary }` albo `Err reason`.
3. **Integracja w Elm:**
   - Porty: `jsFetchWeather` (wyjście) i `weatherReceived` (wejście).
   - Przycisk „Dodaj pogodę” (ikona/tekst `Ui.Components.compactButton`) w formularzu notatki ula (`Views/HiveNotes.elm`) i w formularzu pomiaru warrozy (`Views/VarroaPanel.elm`).
   - Kliknięcie dopisuje lub aktualizuje wiersz `[POGODA] Kraków: 19.4°C, wiatr 11 km/h, opady 0.0 mm` (PL) / `[WEATHER] Kraków: ...` (EN) w polu treści notatki; nazwa miejscowości pochodzi z odpowiedzi Nominatim (`addressdetails=1`) albo jest wyodrębniana z adresu profilu publicznego i zapisywana w cache geokodowania — użytkownik może go edytować lub usunąć przed zapisem. W pomiarze warrozy wiersz jest edytowalny w panelu i dołączany do zapisywanej notatki (dla osypu z datą wyjęcia, dla testu pudrowego z datą włożenia; w razie braku daty — dzień bieżący).
4. **Offline i błędy:**
   - W trybie offline najpierw sprawdzamy cache; jeśli brak wpisu w cache, zwracamy czytelny błąd `offline` i **nie blokujemy** zapisu notatki.
5. **Security & CSP:**
   - Rozszerzenie `connect-src` w `firebase.json` wyłącznie o `https://api.open-meteo.com`.
   - Nie wysyłamy adresu e-mail, UID, nazwy użytkownika ani nazwy pasieki — wyłącznie zaokrąglone współrzędne `lat`/`lon` i datę.
   - Aktualizacja treści `Views/PrivacyPolicy.elm`.

## Testing Strategy

- **Testy JS (`make test_js`):** parsowanie odpowiedzi Open-Meteo, klucze i TTL cache, zaokrąglanie współrzędnych, obsługa timeout/błędu sieci.
- **Testy Elm (`make elm_test`):** formatowanie linii `[POGODA]`/`[WEATHER]`, brak duplikowania przy ponownym kliknięciu, obsługa stanu ładowania/błędu.
- **Testy E2E (`make e2e_test`):** mockowanie odpowiedzi `api.open-meteo.com` przez `page.route(...)`, kliknięcie „Dodaj pogodę”, sprawdzenie wstawienia wartości i zachowania zapisu przy błędzie 500/offline.
