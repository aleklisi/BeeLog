# Notatki i pytania — link NFC dla pasieczyska

## Potwierdzone decyzje

- **Decyzja 1 (2026-12-04):** link pasieki ma być stały, nieedytowalny i wyliczany z `baseUrl#apiary/{id}`. Można go skopiować i zapisać na tagu; nie można czyścić ani wczytać innej wartości z tagu. Starsze zapisane wartości są ignorowane. Zastępuje wcześniejsze wymagania o przypisywaniu i czyszczeniu linku.
- `Apiary` otrzymuje `nfcLink : String` (nie `Maybe String`); brak pola w Firestore dekodujemy jako `""`, spójnie z `Hive` i `UlikWeselny`.
- Link jest wyliczany jako `baseUrl + '#apiary/' + apiary.id`, pozostaje tylko do odczytu i nie jest zapisywany w Firestore.
- Użytkownik potwierdził 2026-12-04, że link pasieki nie powinien być edytowalny. Usuwamy czyszczenie, odczyt tagu i zapis linku niestandardowego; zostawiamy kopiowanie oraz zapis wygenerowanego linku na tagu.
- Wcześniejsze pole Firestore `nfcLink` jest ignorowane, aby istniejące wartości niestandardowe nie naruszały stałego formatu.
- Deep link `#apiary/{apiaryId}` jest obsługiwany w `index.js` (hashchange) i w `Main.elm` (`init` + `HashChanged`), z nowym wariantem `PendingApiary` i obsługą po zalogowaniu.
- Link nie przyjmuje zewnętrznych adresów ani identyfikatorów tagów.
- Link jest widoczny w modalnym widoku edycji; zapis nazwy pozostaje ograniczony istniejącymi regułami `pasieczyska/{id}`.
- Akcje NFC używają `Ui.Nfc` / `ui-btn-nfc`, zgodnie z `openspec/specs/nfc-and-data/spec.md`.
- Brak nowych zależności npm; zapis tagu używa Web NFC przez `NDEFReader` i porty Elm ↔ JS. Odczyt tagu nie jest potrzebny, bo link nie jest edytowalny.

## Grill me — przegląd decyzji z 2026-12-04

- **Zachowanie i UX:** decyzja użytkownika rozstrzyga stały link; pole tylko do odczytu, kopiowanie i zapis na tagu zostają. Czyszczenie i odczyt tagu są usunięte.
- **Model i Firestore:** link wyliczany z `baseUrl` i id; nowe zapisy do pola `nfcLink` nie są wykonywane. Stare pole jest ignorowane.
- **Uprawnienia:** brak zmiany reguł; nadal obowiązuje dostęp do dokumentu pasieki. Zapis fizycznego taga wymaga uprawnień przeglądarki/urządzenia.
- **Przypadki brzegowe:** deep link niezmieniony; brak Web NFC pokazuje ręczne kopiowanie; błąd zapisu taga nie zmienia linku.
- **Offline/PWA/mobilne/ciemny motyw:** zapis taga wymaga obsługującej przeglądarki i urządzenia; kopiowanie pozostaje fallbackiem. Istniejące style i układ responsywny pozostają.
- **Wydajność/koszt:** usunięcie zapisu `nfcLink` zmniejsza liczbę operacji Firestore; bez dodatkowych odczytów.
- **Testy i kryteria:** E2E sprawdza `readonly`, brak akcji wyczyszczenia/odczytu i brak zapisu pola linku podczas zapisu nazwy; testy deep linku pozostają.
- **Otwarte decyzje blokujące:** brak. Potwierdzona zmiana jest źródłem prawdy dla tej iteracji.

## Rozstrzygnięte pytania

- Osobny przycisk „Otwórz” nie jest potrzebny; kopiowanie wystarcza.
- Link nie wskazuje strony publicznej, tylko `#apiary/{id}`.
- Wymagania o odczycie tagu, edycji linku i unikalności wartości są zastąpione Decyzją 1 powyżej.

## Notatki implementacyjne

- Miejsca w kodzie:
  - `frontend/src/Types/Core.elm` — pole `nfcLink` w `Apiary`, wariant `PendingApiary` w `PendingDeepLink`.
  - `frontend/src/Types/Decoders.elm` — dekoder `Apiary` z `nfcLink` domyślnie `""`.
  - `frontend/src/index.js` — odczyt pasieczysk, obsługa `hashchange` dla `#apiary/`, porty Web NFC.
  - `frontend/src/Main.elm` — `init`, `HashChanged`, kopiowanie/zapis tagu, obsługa `PendingApiary` po zalogowaniu.
  - `frontend/src/Views/ApiaryList.elm` / `frontend/src/Views/Settings.elm` — UI edycji; sprawdzić, gdzie obecnie znajduje się modal edycji pasieczyska (`showEditApiaryModal`).
  - `frontend/src/I18n.elm` — wszystkie nowe teksty PL/EN.
- Wzorce do naśladowania:
  - Domyślny link ula: `frontend/src/index.js` (`baseUrl + '#hive/' + apiaryId + '/' + hiveId`).
  - Deep link ula/ulika: `Main.elm` (`PendingHive`, `PendingUlik`, `jsLoadHives`, `jsLoadUliki`).
  - Stylizacja NFC: `Ui.buttonClass Ui.Nfc` → `ui-btn ui-btn-nfc`.
- Uwaga: obecny kod nie ma jeszcze zapisu Web NFC — trzeba dodać porty i sprawdzić, czy `NDEFReader` jest dostępny tylko w Chrome Android. W testach E2E przeglądarka prawdopodobnie nie wspiera Web NFC, więc ścieżka „brak wsparcia” musi być testowalna.
- Nie dodawać `nfcLink` do publicznego katalogu pasiek ani do odpowiedzi publicznych.
- Testy reguł: sprawdzić, że właściciel może aktualizować pasiekę, a obcy użytkownik nie.
