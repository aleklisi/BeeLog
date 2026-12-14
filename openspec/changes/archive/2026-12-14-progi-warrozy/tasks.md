# Tasks

## 1. Model danych i dekodowanie
- [x] 1.1 Dodać moduł `frontend/src/Varroa/Thresholds.elm` z typem `Thresholds`, `DraftRow`, wartościami domyślnymi (9 miesięcy × 2 metody × 2 poziomy z `design.md`), `monthValue`, `levelsFor`, `parseDraft`, `validate`, `decode` i `encode`; dekoder tolerancyjny per pole (brak/uszkodzona wartość → domyślna).
- [x] 1.2 Dodać pola modelu `varroaThresholds`, `varroaThresholdDraft`, `varroaThresholdError`, `varroaThresholdNotice`, `varroaThresholdTablesExpanded` w `Types/Core.elm` (lub plastrze ustawień, jeśli `refactor-model-by-views` będzie już zaimplementowany) i komunikaty `UpdateVarroaThresholdDraft`, `SaveVarroaThresholds`, `RestoreDefaultVarroaThresholds` oraz `ToggleVarroaThresholdTable`.
- [x] 1.3 Rozszerzyć `jsSaveUserSettings`/`userSettingsReceived` (`Ports.elm`), `frontend/src/js/settings.mjs` (zapis i odczyt `varroaThresholds`, także w `window.__E2E__`) oraz dekoder `Types/Decoders.elm` o `varroaThresholds` z fallbackiem do wartości domyślnych.
- [x] 1.4 Inicjalizować szkic progów przy `UserSettingsReceived` i po poprawnym zapisie; `ModelSync.saveSettings` ma wysyłać zapisane progi, a nie szkic.

## 2. Ustawienia — edytor progów
- [x] 2.1 W `Views/Settings.elm`, w sekcji `SectionMonitorowanieWarrozy`, dodać blok „Bezpieczne progi porażenia na kolejne miesiące” pod przełącznikiem, z informacją o wspólnych wartościach i orientacyjnym charakterze.
- [x] 2.2 Dodać dwie niezależnie zwijane tabele (osyp, test pudrowy), domyślnie zwinięte, z nagłówkiem-przyciskiem (nazwa metody + jednostka, `aria-expanded`) i trzema kolumnami: „Miesiąc”, „Poziom bezpieczny”, „Poziom alarmowy”; 9 wierszy III–XI.
- [x] 2.3 Dodać pola tekstowe `inputmode="decimal"` z `aria-label` zawierającym metodę, miesiąc i poziom oraz `data-testid` zgodne z `design.md`; pola i przyciski nieaktywne przy wyłączonym monitorowaniu lub module towarowym, z wyjaśnieniem.
- [x] 2.4 Dodać przyciski „Zapisz progi” (walidacja całego szkicu → jeden zapis) i „Przywróć domyślne” (tylko szkic), komunikaty błędu przy tabeli/polu i potwierdzenie „Zapisano progi.”.
- [x] 2.5 Zapewnić responsywność 375 px (przewijanie tylko tabeli) i kontrast w trybie ciemnym.
- [x] 2.6 Dodać teksty PL/EN w `I18n/Settings.elm` (nagłówek bloku, nazwy metod/poziomów, przyciski, błędy, potwierdzenie, pomoc) i wpisy w `frontend/tests/LanguageTest.elm`.

## 3. Wykres — linie progowe i strefy
- [x] 3.1 Rozszerzyć `ChartModel` o `method` i `thresholds`; przekazać je z `Views/PasieczyskoTowarowe.elm` na podstawie `varroaMonitoringMethod` pasieki i modelu użytkownika.
- [x] 3.2 Dodać obliczanie linii łamanej progów: kotwice na 1. dzień każdego miesiąca III–XI, interpolacja liniowa między kolejnymi miesiącami, wartość marcowa od 1 stycznia do 1 marca i listopadowa od 1 listopada do 31 grudnia, przejście granicy roku, przycinanie do zakresu X.
- [x] 3.3 Rysować trzy zacieniowane strefy (jasnozielona poniżej `safe`, żółta `safe`–`alarm`, czerwona powyżej `alarm`) w `clipPath`, z granicami zgodnymi z liniami łamanymi i pominięciem żółtej przy pokrywających się liniach; kolory i tryb ciemny zgodnie z `design.md`.
- [x] 3.4 Uwzględnić najwyższy widoczny próg alarmowy w `yMax` (obok najwyższego pomiaru); progi nie mogą wpływać na serie, trendy, czas podwojenia, tabelę danych, `ignoredCount` ani legendę uli.
- [x] 3.5 Dodać wpisy legendy: linie „Bezpieczny próg porażenia”/„Próg alarmowy” (`varroa-legend-threshold-safe`, `varroa-legend-threshold-alarm`) i próbki stref „Strefa bezpieczna”/„Strefa ostrzegawcza”/„Strefa ryzyka” (`varroa-legend-zone-safe`, `varroa-legend-zone-warning`, `varroa-legend-zone-danger`) oraz zdanie o progach w opisie wykresu; ukrywać wpisy w stanie pustym.
- [x] 3.6 Dodać teksty PL/EN wykresu (`I18n/Common.elm`) i wpisy w `LanguageTest.elm`.

## 4. Testy
- [x] 4.1 Dodać `frontend/tests/Varroa/ThresholdsTest.elm`: domyślne wartości i długości list, dekoder uszkodzonych danych, przecinek/kropka, walidacja zakresów i `safe <= alarm`, `monthValue`, linia łamana (kotwice, interpolacja, przedłużenia, granica roku, przycinanie).
- [x] 4.2 Rozszerzyć `VarroaTest`: `yMax` uwzględnia alarm; progi nie zmieniają serii/trendów/`ignoredCount`; legenda linii i stref obecna przy danych, ukryta w stanie pustym.
- [x] 4.3 Dodać `e2e/views/settings/varroa-thresholds.spec.js`: zwijane tabele, wartości domyślne, edycja i zapis, przeładowanie, walidacja (puste, tekst, zakres, `safe > alarm`), „Przywróć domyślne”, blokada przy wyłączonym monitorowaniu, PL/EN, 375 px.
- [x] 4.4 Rozszerzyć `e2e/views/commercial/varroa.spec.js`: linie i strefy dla metody pasieki, interpolacja między miesiącami, zmiana metody przełącza progi, oś Y obejmuje alarm, wpisy legendy linii i stref oraz opisu.

## 5. Dokumentacja i domknięcie
- [x] 5.1 Zaktualizować `openspec/specs/varroa-monitoring/spec.md` i `openspec/specs/settings-and-user/spec.md` po implementacji (synchronizacja delt).
- [x] 5.2 Zaktualizować `README.md` (opis monitorowania warrozy: progi bezpieczeństwa/alarmowe, edycja w Ustawieniach) po wdrożeniu funkcji.
- [x] 5.3 Zaktualizować kolejkę `SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md` (status, zależności, kolejność) po implementacji lub archiwizacji.
- [x] 5.4 Uruchomić `make elm_test`, `make e2e_test`, `make test_openspec` i doprowadzić do zielonego stanu.
