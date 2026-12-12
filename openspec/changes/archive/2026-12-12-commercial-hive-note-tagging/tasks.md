# Tasks — Commercial Hive Note Tagging (korekta 2026-12-11: bez tagów własnych i „Inne”, kolory, picker `#`)

## 1. Model danych i dekodery

- [x] 1.1 Dodać `tags : List String` do typu `Note` w `Types/Core.elm` (bez usuwania ani zmiany znaczenia istniejących pól).
- [x] 1.2 Zaktualizować dekoder notatek (`decodeNote`/`decodeNotes`): brakujące pole `tags` dekoduje się do `[]`; istniejące dane zachowują porządek listy.
- [x] 1.3 Dodać do `Model` pola `noteTagFilter : Maybe String` i `noteTagPickerNoteId : Maybe String` z inicjalizacją w `init`.
- [x] 1.4 Test jednostkowy: dekodowanie starego JSON-a bez `tags` daje `[]`; dekodowanie z `tags` zachowuje listę.

## 2. Czysta logika tagów (`Notes/Tags.elm`)

- [x] 2.1 Zdefiniować `predefinedTags` jako pięć kluczy (`warroza`, `karmienie`, `matka`, `przeglad`, `leczenie`) oraz mapowanie etykiet PL/EN i kolorów (klasa CSS per klucz).
- [x] 2.2 Zaimplementować `normalize` (trim, pojedyncze spacje, małe litery) i `resolveTag` ograniczony do pięciu tagów standardowych (legacy spoza listy → `Nothing`).
- [x] 2.3 Zaimplementować `addTag`: przyjmuje tylko tagi standardowe (etykieta legacy → klucz stabilny), odrzuca nieznane/duplikaty/limit 5; `removeTag`, `togglePredefinedTag` i `sortTags` (standardowe w stałej kolejności).
- [x] 2.4 Zaimplementować pomocniki filtra: `distinctTags` (kanoniczne, bez duplikatów) i `filterNotes` (zero lub jeden filtr).
- [x] 2.5 Testy jednostkowe: normalizacja, rozwiązywanie etykiet PL/EN, odrzucanie nieznanego tagu, limit, usuwanie, kolejność, filtrowanie.

## 3. Porty i subskrypcja (`index.js`)

- [x] 3.1 Rozszerzyć `jsSaveNote` o `tags` (przy tworzeniu formularz przekazuje `[]`) i dopisać `tags` w dokumencie Firestore oraz w stanie E2E.
- [x] 3.2 Rozszerzyć `jsUpdateNote` o `tags` obok `text` (zapis pełnej listy przy dodawaniu/usuwaniu tagów z karty) w Firestore i w stanie E2E.
- [x] 3.3 W `subscribeNotes` (Firestore) oraz `jsLoadNotes` (E2E) wysyłać `tags` (`[]` przy braku pola) i potwierdzić brak błędu dekodowania dla starych dokumentów.
- [x] 3.4 Scenariusz E2E: zapis i ponowne wczytanie tagu przeżywa przeładowanie sekcji.

## 4. Picker tagów na karcie notatki

- [x] 4.1 W `noteItemView` dodać przyciski chipów tagów notatki (kolorowe wg tagu, `aria-label` usuwania) — kliknięcie usuwa tag i zapisuje zmianę przez `jsUpdateNote`.
- [x] 4.2 Dodać przycisk `#` (`aria-expanded`) otwierający picker tylko dla tej notatki; picker pokazuje tagi standardowe jeszcze nieobecne na notatce oraz przycisk `X` zamykający listę; kliknięcie opcji dodaje tag od razu i usuwa ją z pickera, picker zostaje otwarty do `X`.
- [x] 4.3 Usunąć edytor tagów z formularza nowej notatki i z trybu edycji tekstu; tworzenie notatki nie pokazuje kontrolek tagów, edycja tekstu nie zmienia tagów.
- [x] 4.4 Obsłużyć w `update`: otwarcie/zamknięcie pickera (`ToggleNoteTagPicker`), dodanie (`AddTagToNote`) i usunięcie (`RemoveTagFromNote`) z aktualizacją optymistyczną `model.notes`/`notesByHive` oraz komendą `jsUpdateNote`; reset pickera przy nawigacji.
- [x] 4.5 Scenariusze E2E: dodanie tagów przez `#`+picker, zamknięcie przez `X`, usunięcie kliknięciem chipa, brak edytora przy tworzeniu/edycji, brak opcji po dodaniu wszystkich pięciu.

## 5. Wyświetlanie tagów i filtrowanie listy

- [x] 5.1 Renderować chipy tagów pod tekstem notatki w kolorze tagu (`noteTagLabel` PL/EN + klasa koloru), zachowując porządek stałej listy; tagi legacy spoza listy pokazać neutralnie.
- [x] 5.2 Dodać pasek filtrów („Filtruj:”, „Wszystkie”, jeden chip na odrębny kanoniczny tag z wczytanych notatek, `aria-pressed`), widoczny tylko gdy są tagi w wczytanych notatkach albo filtr jest aktywny.
- [x] 5.3 Filtrować listę w pamięci przed renderem; przy pustym wyniku pokazać „Brak notatek z tym tagiem” z możliwością wyczyszczenia filtra; przycisk „Pokaż więcej” zachowuje aktywny filtr.
- [x] 5.4 Resetować `noteTagFilter` przy wejściu do innej karty ula (w tym przez `applyNavigation`/głęboki link).
- [x] 5.5 Scenariusze E2E: filtr po chipie paska, czyszczenie przez „Wszystkie” i ponowne kliknięcie, stan pusty po usunięciu jedynego pasującego tagu, integracja z „Pokaż więcej”, reset przy zmianie ula.

## 6. i18n, dostępność i style

- [x] 6.1 Dodać teksty PL/EN: etykiety 5 tagów, „Dodaj tag”, „Zamknij listę tagów”, „Usuń tag”, „Filtruj:”, „Wszystkie”, „Brak notatek z tym tagiem”, „Wszystkie tagi dodane”; usunąć teksty edytora tagów własnych.
- [x] 6.2 Style chipów per tag (czerwony/c. zielony/j. niebieski/żółty/niebieski), pickera i przycisków `#`/`X` w `styles.css` z wariantami trybu ciemnego; chipy małe i zgrabne (małe paddingi wokół napisów, brak zbędnych marginesów), zawijanie bez poziomego overflow przy 375 px.
- [x] 6.3 Kontrola klawiatury i `aria-pressed`/`aria-expanded`/`aria-label` w E2E oraz wizualna kontrola trybu ciemnego.
