# Design: Zwalczanie warrozy w ulu towarowym

## Kontekst architektoniczny
- Karta ula towarowego używa paska zakładek zdefiniowanego w `frontend/src/Hive/DetailTabs.elm` (`HiveDetailTab` w `frontend/src/Types/Core.elm`, renderowanie w `frontend/src/Views/HiveDetail.elm`).
- Notatki uli towarowych są przechowywane w Firestore w `hives/{hiveId}/notes` i zapisywane przez `jsSaveNote` (`frontend/src/js/notes.mjs`), który obsługuje tablicę `tags` (zawierającą już klucz `"leczenie"` z `frontend/src/Notes/Tags.elm`) oraz pola pomocnicze dla zakładek specjalnych (`specialNotesFieldByKind` w `frontend/src/js/notes.mjs`).
- Zabezpieczenia `firestore.rules` dla `hives/{hiveId}/notes` obejmują już tworzenie, odczyt i usuwanie notatek przez właściciela pasieki — przechowywanie zabiegów jako notatek nie wymaga nowych kolekcji, indeksów złożonych ani zmian w `firestore.rules`.

## Projektowane rozwiązanie
### 1. Zakładka i nawigacja (`Hive/DetailTabs.elm`, `Types/Core.elm`, `Views/HiveDetail.elm`)
- Dodanie wariantu `VarroaTreatmentTab` do `HiveDetailTab` (etykieta PL: `Zwalczanie Warrozy`, EN: `Varroa Treatment`).
- Dostępność zakładki i jej dokładna pozycja na pasku zostaną potwierdzone w przeglądzie Grill me.
- Jeśli zakładka ma własną odfiltrowaną listę notatek specjalnych, `hiveDetailTabKind` / `hiveDetailTabForKind` oraz `specialNotesFieldByKind` w `frontend/src/js/notes.mjs` otrzymają wpis dla leczenia (np. `"varroa-treatment"` -> `"varroaTreatment"`).

### 2. Stan formularza i walidacja
- Dedykowane pola formularza w `Model` (albo plastrze karty ula):
  - wybrany typ zabiegu (`Apiwarol` | `OxalicAcid` | `FormicAcid` | `Strips`),
  - `dateFrom` (używane jako pojedyncza data dla `a` i `b` oraz jako `data od` dla `c` i `d`),
  - `dateTo` (używane jako `data do` dla `c` i `d`),
  - `amount` (ilość w `g` dla `b` albo w `ml` dla `c`),
  - błędy walidacji per pole oraz stan zapisu (`saving`).
- Czysty moduł domenowy (np. `frontend/src/Varroa/TreatmentForm.elm` lub rozszerzenie `Varroa/Treatment.elm`) do:
  - walidacji wymaganych pól w zależności od wybranego wariantu zabiegu,
  - formatowania treści notatki (w tym czytelnego opisu + ewentualnego stałego markera np. `[BeeLog leczenie v1]` dla późniejszego parsowania przez `skutecznosc-leczenia-warrozy`),
  - parsowania historycznych notatek leczenia.

### 3. Zapis notatki, wyjęcie pasków i synchronizacja
- Po przejściu walidacji formularz wywołuje istniejący mechanizm zapisu notatki (`jsSaveNote` albo dedykowany wariant analogiczny do zapisu notatek specjalnych) z `tags = ["leczenie"]` (oraz polem pomocniczym `varroaTreatment = true`).
- Po zapisie notatka pojawia się natychmiast w głównej liście „Notatki” (zakładka „Stan ula i notatki”) z niebieskim chipem taga `Leczenie`, a także w historii zakładki „Zwalczanie Warrozy”.
- Dla zabiegu „Zastosowanie pasków” kliknięcie przycisku „Odnotuj wyjęcie pasków” wywołuje aktualizację dokumentu notatki w `hives/{hiveId}/notes` (`stripsRemoved: true`, `stripsRemovedDate: currentDate` + dopisek daty wyjęcia w treści/markerze). Brak pola `stripsRemoved` w istniejących dokumentach dekoduje się jako `False` bez migracji.

### 4. Alert To-Do `(!)` dla niewyjętych pasków (`Todo/HiveRules.elm`)
- `Todo.HiveRules.hiveRules` ma już dostęp do `notesByHive` i `currentDate`.
- Dla każdej notatki zabiegu „Zastosowanie pasków” ula, gdzie `not stripsRemoved` oraz `currentDate > dataDo`, generowany jest `TodoItem` o `severity = Critical` (widoczny w `TodoView` oraz jako `(!)` na karcie ula w `Views/PasieczyskoTowarowe.elm`). Po oznaczeniu `stripsRemoved = true` alert znika natychmiast.

## Obszary do doprecyzowania w Grill me
1. Warunek widoczności zakładki „Zwalczanie Warrozy” (zawsze vs flaga globalna/ula) i jej pozycja na pasku.
2. Wyświetlanie odfiltrowanej listy notatek leczenia pod formularzem oraz struktura pola pomocniczego / markera (pod `skutecznosc-leczenia-warrozy`).
3. Reguły walidacji dat (czy dopuszczalne są daty z przyszłości, np. planowane zdjęcie pasków, czy `data do >= data od`) oraz ilości środka (`> 0` vs `>= 0`).
