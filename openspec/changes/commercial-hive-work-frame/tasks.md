# Tasks

## 1. Model danych i porty
- [x] 1.1 Dodać pola `usesWorkFrame`, `workFrameEnabledAt`, `lastWorkFrameSection`, `lastWorkFrameCutDate` do `Hive` w `frontend/src/Types/Core.elm` oraz — jeśli zmiana `commercial-hive-note-tagging` nie wdrożyła go wcześniej — pole `tags` do `Note`; zweryfikować kompilacją `make elm_test`.
- [x] 1.2 Rozszerzyć `decodeHives` i dekoder notatek w `frontend/src/Types/Decoders.elm` o nowe pola z wartościami domyślnymi (`False`, `""`, `0`, `[]`); zweryfikować testami dekoderów w `make elm_test`.
- [x] 1.3 Rozszerzyć port `jsSaveNote` (`Main.elm`, `frontend/src/index.js`) o pole `tags` z zapisem do Firestore i obsługą stanu E2E; zweryfikować ręcznie zapisem zwykłej notatki w trybie E2E.
- [x] 1.4 Obsłużyć pola ramki pracy w `jsUpdateHive` i E2E (`index.js`), w tym typ `Bool` i `Int` dla `lastWorkFrameSection`; zweryfikować aktualizacją pola przez formularz w trybie E2E.

## 2. Logika cyklu sekcji i wycięcia
- [x] 2.1 Dodać czystą funkcję kolejnej sekcji (`0 -> 1`, inaczej `n % 3 + 1`) dla cyklu 1, 2, 3; zweryfikować unit testami `make elm_test` (1→2→3→1).
- [x] 2.2 Dodać komunikat `CutWorkFrameSection` w `Main.elm` z walidacją daty (niepusta, nieprzyszła) i sekcji (1–3); zweryfikować unit testami walidacji.
- [x] 2.3 Po skutecznym zapisie notatki aktualizować `lastWorkFrameSection` i `lastWorkFrameCutDate` ula; przy błędzie zachować szkic i stan; zweryfikować testami `update` w `make elm_test`.
- [x] 2.4 Dodać komunikat przełączania `usesWorkFrame` zapisujący `workFrameEnabledAt` przy pierwszym włączeniu bez wycięć; zweryfikować unit testami w `make elm_test`.

## 3. Teksty i UI karty ula
- [x] 3.1 Dodać tłumaczenia PL/EN w `frontend/src/I18n.elm` (checkbox, panel, przyciski, komunikaty walidacji/alertu); zweryfikować kompletnością pól w obu językach przez kompilację.
- [x] 3.2 W `frontend/src/Views/HiveDetail.elm` dodać checkbox „Używa ramki pracy” w sekcji „Ustawienia”; zweryfikować testem widoku w `make elm_test`.
- [x] 3.3 Dodać panel „Ramka pracy” poza zwijanymi Ustawieniami (podpowiedź sekcji, wybór 1–3, data, przycisk wycięcia) widoczny tylko przy włączonej fladze; zweryfikować manualnie w trybie jasnym i ciemnym.
- [x] 3.4 Zweryfikować, że chip tagu „Ramka pracy” pokazuje się na liście notatek (mechanizm chipów z zmiany `commercial-hive-note-tagging`); zweryfikować testem `noteItemView` w `make elm_test`.

## 4. Alert To-Do
- [x] 4.1 Dodać regułę ramki pracy w `frontend/src/Todo/Rules.elm` (pozycja `Critical`, id `work-frame-overdue`, termin odniesienie + 7 dni, opis z kolejną sekcją), przekazując `currentDate` do reguł uli; zweryfikować unit testami reguły (>7 dni, dokładnie 7 dni, brak dat).
- [x] 4.2 Zweryfikować znikanie alertu po wycięciu sekcji i po wyłączeniu flagi testami w `frontend/tests/TodoTest.elm` przez `make elm_test`.

## 5. Testy E2E i weryfikacja integracji
- [x] 5.1 Dodać scenariusz E2E: włączenie ramki, wycięcie sekcji 1, notatka z tagiem „Ramka pracy” i podpowiedź sekcji 2; zweryfikować przez `make e2e_test`.
- [x] 5.2 Zweryfikować reguły Firestore bez zmian zakresu dostępu dla nowych pól i notatek przez `make rules_test`.
- [x] 5.3 Uruchomić `make test_openspec` (strict), `make elm_test` i `make e2e_test`; doprowadzić do stanu zielonego.
- [x] 5.4 Uzupełnić `CHANGELOG.md` i zweryfikować `README.md` (plany: oznaczyć funkcję jako planowaną do implementacji albo przenieść do dostępnych po wdrożeniu).
