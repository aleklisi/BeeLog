# Notatki i pytania — link NFC dla pasieczyska

## Potwierdzone decyzje

- `Apiary` otrzymuje `nfcLink : String` (nie `Maybe String`); brak pola w Firestore dekodujemy jako `""`, spójnie z `Hive` i `UlikWeselny`.
- Link domyślny jest wyliczany jako `baseUrl + '#apiary/' + apiary.id` i **nie** jest zapisywany przy samym odczycie. Zapis następuje tylko po jawnej akcji użytkownika (przypisanie lub wyczyszczenie).
- Wyczyszczenie zapisuje `nfcLink = ""`; interfejs nadal pokazuje wyliczony link domyślny.
- Link jest przycinany przed zapisem i porównaniem.
- Unikalność obowiązuje wśród pasieczysk jednego użytkownika i blokuje duplikat. Kolizja z ulem, ulikiem lub ramką hodowlaną tylko ostrzega.
- Deep link `#apiary/{apiaryId}` jest obsługiwany w `index.js` (hashchange) i w `Main.elm` (`init` + `HashChanged`), z nowym wariantem `PendingApiary` i obsługą po zalogowaniu.
- Zewnętrzne adresy i identyfikatory tagów są przechowywane bez zmian; aplikacja nie nawiguje do nich jako do widoków BeeLog.
- Edycja wyłącznie dla właściciela; istniejące reguły `pasieczyska/{id}` wystarczają, o ile nie zmieniamy schematu uprawnień.
- Akcje NFC używają `Ui.Nfc` / `ui-btn-nfc`, zgodnie z `openspec/specs/nfc-and-data/spec.md`.
- Brak nowych zależności npm; Web NFC przez `NDEFReader` i porty Elm ↔ JS.

## Rozstrzygnięte pytania

1. **Czy „otwórz link” ma być osobnym przyciskiem?** Wymagania dopuszczają kopiowanie i otwarcie w nowej karcie, ale nie przesądzają, czy UI potrzebuje przycisku „Otwórz”. Rekomendacja: pominąć go w MVP i zostawić kopiowanie + skanowanie NFC; dodać później, jeśli pojawi się potrzeba.
2. **Czy skan NFC ma akceptować wyłącznie rekordy URL/text?** Rekomendacja: tak — odczytywać pierwszy rekord `text` lub `url`; inne typy ignorować z komunikatem „Tag nie zawiera linku tekstowego”. Do potwierdzenia przy implementacji.
3. **Czy link NFC pasieczyska ma domyślnie wskazywać publiczną stronę pasieki, gdy jest opublikowana?** Obecna decyzja: nie — domyślnie `#apiary/{id}`. Publiczna strona jest osobną funkcją (`apiary-public-page-and-directory`) i może być wybrana ręcznie.
4. **Czy unikalność ma ignorować wielkość liter?** Rekomendacja: porównywać dokładnie po `trim`, bez normalizacji wielkości liter, ponieważ adresy URL mogą być wrażliwe na wielkość liter w ścieżce. Do potwierdzenia, jeśli pojawią się fałszywe duplikaty.

Rozstrzygnięcia: w MVP pomijamy osobny przycisk „Otwórz”; skaner przyjmuje pierwszy rekord URL lub text, a inne typy zgłasza jako nieobsługiwane. Link domyślny pozostaje `#apiary/{id}`, niezależnie od publikacji profilu. Unikalność porównuje wartości po `trim`, z rozróżnianiem wielkości liter.

## Notatki implementacyjne

- Miejsca w kodzie:
  - `frontend/src/Types/Core.elm` — pole `nfcLink` w `Apiary`, wariant `PendingApiary` w `PendingDeepLink`.
  - `frontend/src/Types/Decoders.elm` — dekoder `Apiary` z `nfcLink` domyślnie `""`.
  - `frontend/src/index.js` — odczyt `pasieczyska` (dodać `nfcLink`), zapis linku, obsługa `hashchange` dla `#apiary/`, porty Web NFC.
  - `frontend/src/Main.elm` — `init`, `HashChanged`, akcje zapisu/kopiowania/czyszczenia, obsługa `PendingApiary` po zalogowaniu.
  - `frontend/src/Views/ApiaryList.elm` / `frontend/src/Views/Settings.elm` — UI edycji; sprawdzić, gdzie obecnie znajduje się modal edycji pasieczyska (`showEditApiaryModal`).
  - `frontend/src/I18n.elm` — wszystkie nowe teksty PL/EN.
- Wzorce do naśladowania:
  - Domyślny link ula: `frontend/src/index.js` (`baseUrl + '#hive/' + apiaryId + '/' + hiveId`).
  - Deep link ula/ulika: `Main.elm` (`PendingHive`, `PendingUlik`, `jsLoadHives`, `jsLoadUliki`).
  - Stylizacja NFC: `Ui.buttonClass Ui.Nfc` → `ui-btn ui-btn-nfc`.
- Uwaga: obecny kod nie ma jeszcze zapisu Web NFC — trzeba dodać porty i sprawdzić, czy `NDEFReader` jest dostępny tylko w Chrome Android. W testach E2E przeglądarka prawdopodobnie nie wspiera Web NFC, więc ścieżka „brak wsparcia” musi być testowalna.
- Nie dodawać `nfcLink` do publicznego katalogu pasiek ani do odpowiedzi publicznych.
- Testy reguł: rozszerzyć `scripts/firestore-rules-test.mjs` o przypadek zapisu `nfcLink` przez właściciela i odmowę dla obcego użytkownika.
