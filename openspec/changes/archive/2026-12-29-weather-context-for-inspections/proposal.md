# Proposal: Kontekst pogodowy przy przeglądach i osypie warrozy (`weather-context-for-inspections`)

## Why

Warunki pogodowe mają bezpośredni wpływ na zachowanie rodzin pszczelich podczas przeglądu (loty, agresja, możliwość otwarcia ula), efektywność leczenia kwasami (np. kwas mrówkowy i szczawiowy) oraz tempo osypu warrozy. Obecnie pszczelarz musi ręcznie sprawdzać prognozę lub wpisywać temperaturę z głowy.

BeeLog już geokoduje adresy pasiek przez OpenStreetMap/Nominatim i cache'uje współrzędne w przeglądarce (`frontend/src/js/apiaryMap.mjs`). Pozwala to bez klucza API i bez opłat pobierać aktualną lub historyczną pogodę z **Open-Meteo** (`https://api.open-meteo.com`).

## What Changes

- **Ręczne pobieranie na żądanie:** przycisk „Dodaj pogodę” w formularzu notatki / przeglądu i pomiaru warrozy; bez automatycznego pobierania w tle i bez globalnego przełącznika w Ustawieniach.
- **Leniwy moduł JS `frontend/src/js/weather.mjs`:**
  - Pobiera pogodę (temperatura `°C`, opady `mm`, prędkość wiatru `km/h`, kod pogody WMO) z Open-Meteo dla współrzędnych wynikających z adresu w profilu publicznym właściciela (współdzielony cache geokodowania Nominatim `beelog_geocode_cache_v1`).
  - Cache'uje wyniki w `localStorage` pod kluczem `beelog_weather_cache_v1` z TTL (30 min dla bieżącej pogody, 30 dni dla dat historycznych), z timeoutem 8 s i fallbackiem przy braku sieci/błędzie.
- **Przycisk „Dodaj pogodę” w formularzu notatki / przeglądu i pomiaru warrozy:**
  - Po kliknięciu dopisuje lub aktualizuje czytelny, edytowalny wiersz w treści notatki, np. `[POGODA] Kraków: 19.4°C, wiatr 11 km/h, opady 0.0 mm` (EN `[WEATHER] ...`), bez duplikowania przy ponownym kliknięciu; nazwa miejscowości pochodzi z adresu w profilu publicznym lub odpowiedzi Nominatim i jest cache'owana.
  - W przypadku błędu lub trybu offline aplikacja nigdy nie blokuje zapisu notatki — pokazuje nienachalny komunikat w aktywnym języku.
- **CSP w `firebase.json`:** dodanie `https://api.open-meteo.com` do dyrektywy `connect-src`.
- **Aktualizacja `Views/PrivacyPolicy.elm`:** informacja, że po kliknięciu „Dodaj pogodę” przeglądarka wysyła zaokrąglone współrzędne pasieki i wybraną datę (nie dane osobowe) do `api.open-meteo.com`.

Poza zakresem:
- Płatne API pogodowe lub przechowywanie kluczy API.
- Automatyczne wywołania w tle bez interakcji użytkownika dla wszystkich pasiek naraz.
- Zaawansowana prognoza wielodniowa lub wykresy meteorologiczne (można dodać później).
- Zmiany `firestore.rules`, kolekcji lub indeksów.

## Decisions

1. **Sposób dołączania pogody:** na kliknięcie przycisku „Dodaj pogodę” (opt-in przy wpisie), bez automatycznego pobierania w tle i bez globalnego przełącznika w Ustawieniach. Minimalizuje to niepotrzebne żądania sieciowe i szanuje prywatność. *Status: potwierdzone (wdrożone i zweryfikowane).*
2. **Dostawca danych:** Open-Meteo (`https://api.open-meteo.com/v1/forecast`), bez klucza API i bez rejestracji. *Status: potwierdzone (wdrożone i zweryfikowane).*
3. **Źródło współrzędnych:** ponowne użycie istniejącego geokodowania Nominatim (`beelog_geocode_cache_v1` z `frontend/src/js/apiaryMap.mjs`) dla adresu z profilu publicznego właściciela; gdy brak adresu lub geokodowania, przycisk jest nieaktywny z czytelną podpowiedzią, a błąd geokodowania nie blokuje zapisu. *Status: potwierdzone (wdrożone i zweryfikowane).*
4. **Format zapisu:** prosty, edytowalny tekst w notatce (`[POGODA] ...` / `[WEATHER] ...`), aktualizowany w miejscu przy ponownym kliknięciu — działa od razu w istniejących notatkach, eksporcie CSV, trybie offline i nie wymaga zmian w Firestore. *Status: potwierdzone (wdrożone i zweryfikowane).*

## Capabilities

### New Capabilities

- `weather-context-for-inspections`: pobieranie i cache'owanie pogody z Open-Meteo dla lokalizacji pasieki oraz opcjonalne dołączanie jej do notatek przeglądów i pomiarów warrozy.

### Modified Capabilities

- Brak. Uzupełnia `apiary-map-from-address`, `hive-note-tagging`, `varroa-monitoring` i `privacy-and-consent`.

## Impact

- Pliki: nowy `frontend/src/js/weather.mjs` i współdzielony `frontend/src/js/geocodeCache.mjs`, podłączenie w `frontend/src/index.js` (leniwe ładowanie zgodnie z `lighthouse-v2-audit-fixes`), porty i model (`Ports.elm`, `Types/Weather.elm`, `Weather.elm`, `Update/Weather.elm`, `Types/Core.elm`, `Main.elm`), `Views/HiveNotes.elm` / `Views/HiveDetail.elm` / `Views/VarroaPanel.elm`, `Update/Varroa.elm`, `Views/PrivacyPolicy.elm`, `I18n/HiveDetail.elm`, `firebase.json` (CSP `connect-src`).
- Brak nowych kolekcji, indeksów ani zmian w `firestore.rules`.
