# Notatki i pytania — podwidok „Eksport” w hodowli matek

## Potwierdzone decyzje

1. Eksport CSV jest dostępny jako czwarty podwidok hodowli matek, wybierany przyciskiem „Eksport” w istniejącym przełączniku podwidoków, po „Zestawieniach”.
2. Sekcja eksportu zostaje przeniesiona w całości: nagłówek „Eksport”, opis oraz akcje „Serie matek CSV” i „Zasoby hodowlane CSV”.
3. Sekcja eksportu nie jest już wyświetlana nad przełącznikiem podwidoków ani w szczegółach serii; domyślnym podwidokiem pozostaje „Lista serii”.
4. Działanie generatorów CSV, nazwy plików, stany braku danych, obsługa klawiatury i tryb ciemny pozostają bez zmian.
5. Wejście w podwidok „Eksport” emituje `feature_used` z `section: "queen_rearing"` i `action: "view_export"`. Kliknięcia przycisków CSV nie są osobnymi zdarzeniami.
6. Przyciski „Zasoby” i „Wydajność” oraz eksport serii do Trello pozostają bez zmian.

## Fakty rozstrzygnięte przez AI (ze źródłami)

- **Obecne miejsce sekcji eksportu:** `frontend/src/Views/QueenRearing.elm` renderuje `section (tr "Export" "Eksport")` przed `case detailId of` oraz przed przełącznikiem `qr-view-switcher`, więc sekcja jest widoczna w każdym podwidoku i w szczegółach serii.
- **Model podwidoków:** `frontend/src/Types/Core.elm` definiuje `QueenRearingSubView` z wariantami `QRSubViewList`, `QRSubViewCalendar` i `QRSubViewAnalytics`; brakuje wariantu dla eksportu.
- **Przełącznik podwidoków:** `frontend/src/Views/QueenRearing.elm` zawiera trzy przyciski z `data-testid` `qr-view-list`, `qr-view-calendar` i `qr-view-analytics`; przycisk eksportu powinien otrzymać `qr-view-export`.
- **Obsługa wyboru podwidoku:** `frontend/src/Main.elm` (`SetQueenRearingSubView`) ustawia `queenRearingSubView` i wysyła telemetrię dla `QRSubViewAnalytics` (`view_analytics`) oraz `QRSubViewCalendar` (`view_calendar`); nowy wariant wymaga gałęzi `view_export`.
- **Stan początkowy:** `frontend/src/Main.elm` inicjalizuje `queenRearingSubView = QRSubViewList` w stanie początkowym i przy przejściach do widoku hodowli; zmiana nie zmienia tego domyślnego zachowania.
- **Akcje eksportu:** `frontend/src/Views/QueenRearing.elm` definiuje `ExportQueenRearingSeries` i `ExportQueenRearingResources` z `data-testid` `qr-export-series` i `qr-export-resources`; logika pozostaje w `Main.elm` i `QueenRearing/Csv.elm`.
- **Istniejąca specyfikacja:** `openspec/specs/queen-rearing-csv-export/spec.md` wymaga sekcji „Eksport” w widoku hodowli matek i scenariusza jej widoczności; wymaganie wymaga modyfikacji, bo zmienia się miejsce prezentacji.
- **Istniejąca telemetria:** `openspec/specs/firebase-usage-analytics/spec.md` śledzi akcje modułu przez `feature_used`; `e2e/firebase-usage-analytics.spec.js` sprawdza `view_analytics`, więc `view_export` powinno być pokryte analogicznie.
- **Istniejące testy E2E:** `e2e/queen-rearing.spec.js` po wejściu w hodowlę matek od razu sprawdza i klika `qr-export-series` / `qr-export-resources`; testy wymagają wcześniejszego kliknięcia `qr-view-export`.
- **Brak zmian danych:** eksport czyta istniejące `queenRearingData`; przeniesienie sekcji nie dodaje kolekcji, dokumentów, odczytów ani zapisów Firestore.
- **Tryb ciemny i dostępność:** istniejące klasy `dark:` oraz style przycisków pozostają bez zmian; nowy przycisk podwidoku używa tych samych klas co pozostałe.

## Przegląd Grill me — 2026-12-05

- **Zachowanie produktu i przepływ:** użytkownik jawnie wskazał przeniesienie całej sekcji eksportu do osobnego podwidoku i dodanie czwartego przycisku. Kolejność „Lista serii”, „Kalendarz prac”, „Zestawienia”, „Eksport” zachowuje obecny porządek i dodaje nową pozycję na końcu. Brak sprzeczności z `queen-rearing-csv-export`, po aktualizacji wymagania o miejsce prezentacji.
- **Model danych i Firestore:** bez zmian. Eksport korzysta z istniejących danych w pamięci; brak nowych kolekcji, dokumentów, indeksów i zapisów.
- **Uprawnienia i bezpieczeństwo:** bez zmian. Podwidok jest widoczny wyłącznie w module hodowli matek, a eksport nadal pobiera dane lokalnie po stronie klienta.
- **Przypadki brzegowe i stany błędów:** brak danych nadal wyłącza odpowiedni przycisk i pokazuje przyczynę; nowy podwidok pozostaje dostępny, więc użytkownik może zobaczyć wyjaśnienie. Brak daty nadal blokuje eksport.
- **Offline, PWA, urządzenia mobilne i tryb ciemny:** brak nowego mechanizmu offline; podwidok działa na istniejących danych. Czwarty przycisk korzysta z istniejących klas i musi zawijać się bez poziomego przewijania na wąskich ekranach.
- **Wydajność i koszt odczytów i zapisów:** brak dodatkowych odczytów i zapisów; zmiana jest czysto prezentacyjna.
- **Testy i kryteria akceptacji:** E2E nawiguje do nowego podwidoku, sprawdza brak sekcji eksportu w pozostałych podwidokach i szczegółach serii oraz ponownie weryfikuje pobieranie CSV i stan pustych danych. Test analityki sprawdza `view_export`.

## Otwarte pytania

- Brak pytań blokujących.
- **Odroczone, nieblokujące:** czy wybrany podwidok ma być zapamiętywany po przeładowaniu lub udostępniany jako deep link? Obecne podwidoki nie mają takiego zachowania; właściciel: produkt; wpływ: poza zakresem tej zmiany, ewentualna osobna propozycja.
