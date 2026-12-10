# Design: Tagowanie notatek uli

## Context

See `proposal.md` for motivation and `specs/hive-note-tagging/spec.md` for requirements.

Obecny stan, który kształtuje rozwiązanie:

- `Note` jest zdefiniowany w `frontend/src/Types/Core.elm` i ma pola `id`, `text`, `authorId`, `authorEmail`, `timestamp`, `timestampEpoch`, `timestampDate`.
- Notatki są dekodowane przez `decodeNotes` w `frontend/src/Types/Decoders.elm` (`Decode.map7 Note`).
- Sekcja „Notatki” znajduje się w `frontend/src/Views/HiveDetail.elm`. Ten sam widok obsługuje wszystkie ule, które korzystają z istniejącej karty ula.
- Zapis nowej notatki idzie przez port `jsSaveNote`, edycja przez `jsUpdateNote`, a odczyt przez `subscribeNotes` i port `notesReceived` w `frontend/src/index.js`. Tryb E2E trzyma notatki w `state.notes` w `localStorage`.
- Lista notatek jest paginowana przez `jsLoadMoreNotes` i `notesHasMore`. Nie ma osobnego zapytania filtrującego.
- Reguły Firestore pozwalają właścicielowi pasieki na zapis istniejącej podkolekcji `hives/{hiveId}/notes`; tagi nie zmieniają ścieżki dokumentu.

## Goals / Non-Goals

**Goals:**

- Dodać tagi do istniejącego modelu notatki bez nowej kolekcji i bez migracji.
- Udostępnić stałą listę tagów oraz tagi własne.
- Pozwolić dodawać, usuwać i edytować tagi przy tworzeniu i edycji notatki.
- Filtrować listę notatek po jednym tagu, z czytelnym stanem pustym i resetem przy zmianie ula.
- Zachować i18n PL/EN, tryb ciemny, dostępność i responsywność.

**Non-Goals:**

- Globalne zarządzanie tagami, kolory tagów i tagi współdzielone między użytkownikami.
- Wyszukiwanie tagów między ulami, statystyki i raporty.
- Automatyczne tagowanie notatek ani migracja istniejących treści.
- Zmiana reguł Firestore, indeksów lub Cloud Functions.

## Decisions

### 1. Model i kompatybilność

- `Note` zyskuje `tags : List String`.
- `decodeNotes` używa `Decode.field "tags" (Decode.list Decode.string) |> Decode.maybe |> Decode.map (Maybe.withDefault [])`. Dzięki temu stare notatki bez pola działają bez migracji.
- Tagi standardowe są zapisywane jako stabilne klucze: `warroza`, `karmienie`, `matka`, `przeglad`, `leczenie`, `inne`. Etykiety są generowane przez `I18n`.
- Tagi własne są zapisywane jako przycięty tekst wpisany przez użytkownika, bez prefiksu. Na liście tagów nie ma duplikatów; porównanie odbywa się po normalizacji (trim + lowercase).
- Pusta lista oznacza brak tagów. Notatki tworzone przez inne funkcje pozostają bez tagów.

### 2. Normalizacja i walidacja

- Czysty moduł `frontend/src/Notes/Tags.elm` zawiera:
  - `predefinedTags : List String`,
  - `normalize : String -> String` (trim, zamiana wielokrotnych spacji, lowercase do porównań),
  - `resolveTag : String -> Maybe String` (mapowanie kluczy i etykiet PL/EN na klucz standardowy),
  - `addTag : String -> List String -> Result String (List String)`,
  - `removeTag : String -> List String -> List String`,
  - `filterNotes : Maybe String -> List Note -> List Note`.
- `addTag` odrzuca pusty tag, tekst dłuższy niż 24 znaki, duplikat i szósty tag. Standardowe etykiety są zamieniane na klucz, więc `Warroza` i `Varroa` nie tworzą osobnych tagów.
- Walidacja jest niezależna od UI i testowana jednostkowo.

### 3. Stan formularza

- `Model` zyskuje:
  - `newNoteTags : List String`,
  - `customTagInput : String`,
  - `noteTagError : Maybe String`,
  - `editingNoteTags : List String`,
  - `noteTagFilter : Maybe String`.
- `UpdateNewNoteText` nadal aktualizuje tekst. Nowe komunikaty obsługują zaznaczenie tagu standardowego, dodanie tagu własnego, usunięcie tagu, zmianę pola własnego tagu i wybór filtra.
- Po udanym zapisie `newNoteText`, `newNoteTags`, `customTagInput` i `noteTagError` są czyszczone.
- `StartEditNote` kopiuje `note.tags` do `editingNoteTags`; `CancelEditNote` czyści je bez zapisu. `SubmitUpdateNote` wysyła tekst i tagi.
- `noteTagFilter` jest resetowany przy wejściu do innej karty ula. Nie jest zapisywany w `localStorage` ani Firestore.

### 4. Porty i zapis

- `jsSaveNote` przyjmuje dodatkowo `tags : List String` i zapisuje `tags` w dokumencie notatki.
- `jsUpdateNote` przyjmuje `tags` i aktualizuje zarówno `text`, jak i `tags`.
- `subscribeNotes` odczytuje `data.tags` (domyślnie `[]`) i dołącza je do obiektu wysyłanego przez `notesReceived`.
- Gałąź E2E `jsSaveNote` i `jsUpdateNote` zapisuje tagi w `state.notes[hiveId]`, aby testy widziały je po ponownym wczytaniu.
- Brak zmian w regułach Firestore: zapis odbywa się w istniejącym dokumencie notatki.

### 5. Edytor tagów

- Pod textarea notatki znajduje się sekcja „Tagi (opcjonalnie)”:
  - sześć przycisków standardowych tagów, przełączanych klawiszem Enter/Space, z `aria-pressed`,
  - pole tekstowe „Własny tag” i przycisk „Dodaj tag”,
  - lista wybranych tagów jako chipy z przyciskiem usunięcia,
  - licznik `N/5` i komunikat błędu przy polu.
- Standardowe tagi są pokazywane w kolejności stałej listy, a własne po nich.
- Ten sam edytor jest używany w formularzu nowej notatki i w trybie edycji istniejącej notatki.
- Na karcie notatki tagi są chipami pod metadanymi. Kliknięcie chipu ustawia filtr; przycisk usunięcia jest tylko w edytorze, nie na karcie.

### 6. Pasek filtrów i filtrowanie

- Nad listą notatek znajduje się pasek: „Filtruj:” + „Wszystkie” + chipy tagów występujących w aktualnie wczytanych notatkach.
- Filtr jest pojedynczy (`Maybe String`). Wybranie tagu ustawia `noteTagFilter`; ponowne kliknięcie tego samego tagu albo „Wszystkie” ustawia `Nothing`.
- Filtrowanie odbywa się po stronie klienta na `model.notes`. Nie zmienia zapytania Firestore, więc nie wymaga indeksu.
- „Pokaż więcej” nadal doładowuje notatki; po doładowaniu filtr jest stosowany ponownie.
- Gdy filtr nie pasuje do żadnej wczytanej notatki, widok pokazuje stan pusty „Brak notatek z tym tagiem” i nadal pozwala wyczyścić filtr albo wczytać więcej.
- Filtr resetuje się przy przejściu do innej karty ula, aby nie przenosił się między ulami.

### 7. i18n, dostępność i wygląd

- Standardowe tagi mają etykiety PL/EN w `I18n.elm`; własne tagi są wyświetlane bez tłumaczenia.
- Wszystkie nowe komunikaty (limit, duplikat, za długi tag, pusty tag, brak wyników filtra) są w PL/EN.
- Chipy i przyciski mają widoczny fokus, `aria-pressed` albo równoważny stan oraz etykiety dla czytników ekranu.
- Na telefonie chipy zawijają się, a elementy dotykowe mają co najmniej 44 px wysokości. Na laptopie pasek filtrów i edytor wykorzystują szerokość treści.
- Kolory chipów i stanów aktywnych korzystają z istniejących tokenów motywu i mają czytelny kontrast w trybie jasnym i ciemnym.

### 8. Testy

- Testy jednostkowe Elm obejmują normalizację, mapowanie etykiet standardowych, limit 5 tagów, duplikaty, za długi tag, dekoder starych notatek i filtrowanie.
- Testy E2E obejmują dodanie tagów do nowej notatki, edycję i usunięcie tagów, filtr, czyszczenie filtra, stan pusty, „Pokaż więcej”, reset przy zmianie ula, tryb ciemny i widok 375 px.
- `make rules_test` potwierdza, że tagi nie rozszerzają dostępu poza istniejące uprawnienia właściciela.

## Risks / Trade-offs

- **Filtr obejmuje tylko wczytane notatki.** → Interfejs jawnie oferuje „Pokaż więcej”, a filtr działa po każdym doładowaniu. Zapytanie serwerowe z `array-contains` wymagałoby osobnego strumienia i obsługi paginacji; to poza zakresem.
- **Tagi własne mogą się różnić pisownią.** → Normalizacja bez wielkości liter i przycinanie ograniczają duplikaty; użytkownik nadal może wprowadzić dwa różne warianty semantyczne.
- **Zmiana etykiet standardowych wymaga aktualizacji i18n.** → Klucze w danych są stabilne, więc zmiana etykiety nie zmienia zapisanych notatek.
- **Starsze notatki nie mają tagów.** → Dekoder zwraca pustą listę; użytkownik może dodać tagi przez edycję.
- **Brak globalnego zarządzania tagami.** → Lista standardowa jest stała, a tagi własne są per notatka; to ogranicza złożoność i koszt.

## Migration Plan

- Brak migracji danych. Notatki bez pola `tags` dekodują się jako pusta lista.
- Wdrożenie może być stopniowe: najpierw model i porty, potem edytor tagów, na końcu filtr.
- Rollback polega na ukryciu edytora i filtra; zapisane tagi pozostają w dokumentach notatek i nie przeszkadzają w ich wyświetlaniu.
- Nowe pole nie wymaga zmian reguł ani indeksów Firestore.
