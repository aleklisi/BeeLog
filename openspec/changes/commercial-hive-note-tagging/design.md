# Commercial Hive Note Tagging — Design

## Context

Notatki uli mają kształt `{ id, text, authorId, authorEmail, timestamp, ... }`, zapisywane przez `jsSaveNote`, odczytywane przez `subscribeNotes` (Firestore, limit 50, `orderBy timestamp desc` po stronie klienta) oraz edytowane przez `jsUpdateNote`. Sekcja „Notatki” w `HiveDetail.elm` renderuje listę przez `noteItemView` i przycisk „Pokaż więcej” (`notesHasMore`, `LoadMoreNotes`). Korekta z 2026-12-11 usuwa edytor formularzowy i tagi własne; tagowanie odbywa się wyłącznie na istniejącej karcie notatki.

## Goals / Non-Goals

**Goals:**

- Opcjonalna lista maksymalnie pięciu tagów standardowych na notatce ula towarowego.
- Dodawanie tagu przyciskiem `#` z pickerem na istniejącej notatce; usuwanie kliknięciem chipa.
- Kolor każdego tagu standardowego niezależnie od trybu jasnego/ciemnego.
- Opcjonalny filtr listy po jednym tagu standardowym.
- Brak nowej kolekcji, brak migracji, brak zmian reguł Firestore.

**Non-Goals:**

- Tagi własne i tag „Inne”.
- Tagi na innych encjach, wyszukiwarka pełnotekstowa, filtry wielotagowe, `contains`-filtering.

## Definitions

- Klucze stabilne (zapisywane w `tags`): `warroza`, `karmienie`, `matka`, `przeglad`, `leczenie`.
- Etykiety PL: Warroza, Karmienie, Matka, Przegląd, Leczenie; EN: Varroa, Feeding, Queen, Inspection, Treatment.
- Kolory: Warroza czerwony, Karmienie ciemnozielony, Matka jasnoniebieski, Przegląd żółty, Leczenie niebieski.
- Normalizacja porównawcza: trim, zredukowanie wielokrotnych spacji do jednej, małe litery (tylko do porównań i rozpoznawania etykiet legacy, np. `Varroa` → `warroza`).

## 1. Model danych (bez migracji)

- `Note.tags : List String` w `Types.Core`; dekoder z brakującym polem zwraca `[]`.
- W Firestore pole `tags` w dokumencie notatki, zapisywane przez `jsSaveNote` (zawsze `[]` przy tworzeniu) i `jsUpdateNote` (aktualny stan tagów notatki przy dodawaniu/usuwaniu).
- Brak nowej kolekcji/reguł/indeksów; notatki bez `tags` działają bez zmian.

## 2. Moduł `Notes/Tags.elm`

Czyste funkcje bez efektów; jedyne miejsce logiki tagów:

- `predefinedTags` — stała lista pięciu kluczy w kolejności warroza, karmienie, matka, przeglad, leczenie.
- `normalize`/`resolveTag` — rozpoznawanie klucza po etykietach PL/EN (tylko odczyt danych legacy); `canonicalTag` — klucz kanoniczny do porównań.
- `addTag(tagi_do_dodania, aktualne)` — przyjmuje wyłącznie tagi standardowe (po rozpoznaniu etykiety zapisuje klucz); odrzuca nieznane (`unknown`), duplikaty i przekroczenie limitu 5 (kod błędu `limit`). Dodawanie z pickera zawsze wysyła klucz standardowy.
- `removeTag`, `togglePredefinedTag`, `sortTags` (standardowe w stałej kolejności, pozostałe legacy na końcu), `distinctTags` (do paska filtrów), `filterNotes` (zero lub jeden filtr kanoniczny).

## 3. Interakcja na karcie notatki (picker)

- Przy tworzeniu notatki i w trybie edycji tekstu nie ma edytora tagów; nowa notatka powstaje bez tagów.
- Karta istniejącej notatki pokazuje chipy jej tagów (kolorowe dla standardowych, neutralne dla legacy) oraz przycisk `#` (`aria-expanded`, etykieta „Dodaj tag”).
- Kliknięcie `#` otwiera pod kartą picker: przyciski standardowych tagów jeszcze nieobecnych na notatce oraz przycisk `X` („Zamknij listę tagów”). Kliknięcie opcji dodaje tag od razu (aktualizacja optymistyczna modelu + `jsUpdateNote` z pełną listą) i opcja znika z pickera; picker zostaje otwarty do kliknięcia `X`. Ponowne kliknięcie `#` zamyka picker. Otwarcie pickera na innej notatce zamyka poprzedni.
- Kliknięcie chipa tagu na karcie usuwa tag od razu (aktualizacja optymistyczna + `jsUpdateNote`); chipy są przyciskami z etykietą `aria-label` „Usuń tag: …”.
- Przy braku dostępnych opcji picker pokazuje tekst „Wszystkie tagi dodane” i przycisk `X`.

## 4. Filtr listy

- Model: `noteTagFilter : Maybe String`; `SetNoteTagFilter` przy kliknięciu paska filtrów.
- Pasek filtrów nad listą, widoczny gdy wczytane notatki mają tagi lub filtr jest aktywny: przycisk „Wszystkie” plus chipy odrębnych tagów z wczytanych notatek (kanoniczne), `aria-pressed` na aktywnym.
- Filtrowanie wyłącznie w pamięci na wczytanych notatkach (`filterNotes`); „Pokaż więcej” pozostaje widoczny, zakres filtra rozszerza się z kolejnymi stronami; filtr resetuje się przy wejściu do innej karty ula.
- Wynik pusty przy aktywnym filtrze: komunikat „Brak notatek z tym tagiem” i przycisk czyszczenia filtra.

## 5. Porty i subskrypcja

- `jsSaveNote` zapisuje `tags` (przy tworzeniu zawsze lista przekazana przez Elm; formularz nowej notatki przekazuje `[]`).
- `jsUpdateNote` zapisuje `text` i `tags`; dodawanie/usuwanie tagów z karty używa tego samego portu z tekstem notatki bez zmian.
- `subscribeNotes` (Firestore) i tryb E2E w `jsLoadNotes` wysyłają `tags` (brak pola → `[]`).
- Frontend E2E aktualizuje/usuwa `tags` w `state.notes[hiveId]`.

## 6. i18n

Wszystkie napisy przez `t.localize` (PL/EN): etykiety tagów, „Dodaj tag”, „Zamknij listę tagów”, „Usuń tag”, „Filtruj:”, „Wszystkie”, „Brak notatek z tym tagiem”, „Wszystkie tagi dodane”. Wartość tagu w danych (klucz/legacy) nigdy nie jest tłumaczona inaczej niż przez mapowanie etykiet standardowych.

## 7. Dostępność i responsywność

- `#`, `X`, opcje pickera, chipy tagów i przyciski filtra to natywne `<button>` z celem dotykowym ≥ 44 px wysokości, rzędami zawijającymi się do pełnej szerokości; długie etykiety legacy zawijają się w chipie; brak poziomego przewijania przy 375 px.
- `aria-expanded` na `#`, `aria-pressed` na chipach filtra i aktywnych chipach, `aria-label` usuwania na chipach, widoczny obrys fokusu.
- Kolory standardowe działają w trybie ciemnym (stałe tła z czytelnym tekstem); stan aktywny filtra dodatkowo pierścieniem obrysu.

## 8. Ryzyka i decyzje

- **Brak** migracji, nowej kolekcji, reguł, indeksów, zapytań (filtrowanie w pamięci).
- Filtrowanie tylko wczytanych notatek jest świadome; komunikowane przez przycisk „Pokaż więcej”.
- **Korekta 2026-12-11:** usunięto tagi własne, tag „Inne” i edytory formularzowe; dodano kolory i picker `#`. Dane legacy z tagami własnymi/`inne` pozostają czytelne i usuwalne kliknięciem chipa.
- Zapis dodawania/usunięcia tagu używa `jsUpdateNote` (pełna lista) — idempotentny przy ponownym wysłaniu; subskrypcja Firestore jest źródłem prawdy po zapisie.
