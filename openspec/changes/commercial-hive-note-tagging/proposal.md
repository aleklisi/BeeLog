# Proposal: Tagowanie notatek uli

## Why
Notatki w kartach uli są dziś płaską listą tekstów. Przy dłuższej historii trudno szybko znaleźć wpisy dotyczące konkretnego tematu, np. warrozy, karmienia albo przeglądu. Tagi pozwalają oznaczyć notatkę przy zapisie i filtrować listę bez tworzenia nowych kolekcji ani zmiany modelu uprawnień.

## What Changes
- Notatka ula zyskuje opcjonalną listę tagów (`tags`), domyślnie pustą. Stare notatki bez tego pola działają bez migracji.
- Dostępna jest stała lista tagów: **Warroza**, **Karmienie**, **Matka**, **Przegląd**, **Leczenie**, **Inne**. Etykiety są tłumaczone na PL/EN, a w danych przechowywane są stabilne klucze.
- Użytkownik może dodać własny tag obok tagów z listy. Własne tagi są przycinane, porównywane bez wielkości liter i ograniczone do 24 znaków; zduplikowanie tagu z listy jest zamieniane na tag standardowy.
- Jedna notatka może mieć do 5 tagów.
- W sekcji „Notatki” pojawia się pasek filtrów z pozycją „Wszystkie” i tagami występującymi w aktualnie wczytanych notatkach. Kliknięcie tagu filtruje listę do notatek z tym tagiem; ponowne kliknięcie albo „Wszystkie” czyści filtr.
- Tagi można dodawać i usuwać zarówno przy tworzeniu, jak i przy edycji notatki. Tagi są widoczne jako chipy na karcie notatki; kliknięcie chipu ustawia filtr.
- Zakres obejmuje wszystkie ule korzystające z istniejącego widoku notatek, nie tylko ule towarowe.
- Brak nowych kolekcji, reguł Firestore, indeksów i Cloud Functions. Tagi są zapisywane w istniejącym dokumencie notatki w `hives/{hiveId}/notes`.

## Capabilities

### New Capabilities
- `hive-note-tagging`: model tagów notatki, stała lista i tagi własne, limit tagów, zapis i edycja, filtrowanie listy notatek oraz zachowanie starych notatek bez tagów.

### Modified Capabilities
- `ui-ux-hive-detail`: pasek filtrów, chipy tagów, dostępność, responsywność i tryb ciemny w sekcji „Notatki”.

## Decisions

1. **Zakres:** tagowanie dotyczy wszystkich uli korzystających z istniejącego widoku notatek. Nazwa zmiany pozostaje `commercial-hive-note-tagging`, ale funkcja nie jest ograniczona do uli towarowych.
2. **Stała lista + tagi własne:** lista standardowa to `warroza`, `karmienie`, `matka`, `przeglad`, `leczenie`, `inne`. Własny tag jest dowolnym tekstem do 24 znaków, przechowywanym bez prefiksu; tagi standardowe są rozpoznawane po kluczu lub etykiecie PL/EN.
3. **Wiele tagów na notatkę:** limit 5 tagów na notatkę. Duplikaty (także różniące się wielkością liter i białymi znakami) są odrzucane.
4. **Filtr jednego tagu:** pasek filtrów pozwala wybrać dokładnie jeden tag albo „Wszystkie”. Filtrowanie odbywa się po stronie klienta na wczytanych notatkach; „Pokaż więcej” doładowuje kolejne notatki i ponownie stosuje filtr.
5. **Zapis:** tagi są częścią istniejącej notatki (`tags: List String`). `jsSaveNote` i `jsUpdateNote` przyjmują listę tagów, a `jsLoadNotes` zwraca ją w każdym rekordzie.
6. **Kompatybilność:** brak pola `tags` oznacza pustą listę. Notatki tworzone przez inne funkcje (np. pomiary warrozy) pozostają bez tagów, dopóki użytkownik ich nie oznaczy.
7. **Brak nowych kolekcji i reguł:** tagi nie zmieniają ścieżki dokumentu ani uprawnień. Obowiązują istniejące reguły właściciela pasieki.
8. **Poza zakresem:** globalne zarządzanie tagami, kolory tagów, tagowanie automatyczne, wyszukiwanie tagów między ulami, statystyki tagów, publiczne udostępnianie tagów i migracja starych notatek.

## Impact

- Kod: `frontend/src/Types/Core.elm` (pole `tags` i stan formularza), `frontend/src/Types/Decoders.elm` (domyślna pusta lista), `frontend/src/Main.elm` (komunikaty, walidacja i normalizacja tagów), `frontend/src/Views/HiveDetail.elm` (pasek filtrów, chipy, edytor tagów), `frontend/src/I18n.elm` (PL/EN), `frontend/src/index.js` (zapis, edycja i odczyt tagów oraz stan E2E), testy `frontend/tests/` i `e2e/`.
- Bez zmian: `firestore.rules`, `firestore.indexes.json`, Cloud Functions, publiczne widoki.
- Wymagane testy: `make elm_test`, `make e2e_test`, `make rules_test`, `make test_openspec`.
