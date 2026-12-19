# Notes and questions

## Przegląd Grill me (rozpoczęty 2026-12-18)

### Status
- **W TOKU** — specyfikacja przygotowana; `#TO_REVIEW` pozostaje na `spec.md` do czasu przejścia `make test_openspec` (strict) i potwierdzenia Definition of done.

### Zweryfikowane fakty z repozytorium (AI-resolvable)
1. **`Types.Ulik.UlikWeselny`** ma pola `id`, `apiaryId`, `name`, `hiveType`, `hasQueen`, `queen`, `state`, `expectedHatchDate`, `expectedMatingDate`, `queenIntroducedAt`, `nfcLink`, `order`, `history` — Źródło: `frontend/src/Types/Ulik.elm:36-50`.
2. **`UserSettings.ulikTypes : List String`** istnieje w `Types.Core.elm:45` i jest edytowane w `Views.Settings.elm:570-584`.
3. **Zakładki podwidoków** (`CommercialHiveSubView`, `MatingSubView`) w `Types.Core.elm:114-123` są wzorcem dla zakładek komór.
4. **`Views.UlikDetail.elm`** renderuje dettagi jednego ulika (stan, matka, oś czasu).

### Niejednoznaczności, założenia i ryzyka
- **Niejednoznaczność 1 (otwarta, nieblokująca):** czy komory przechowywane są jako pola dokumentu ulika (`chambers : List Chamber`) czy jako osobne dokumenty powiązane z ulikiem. Do zweryfikowania przy implementacji.
- **Niejednoznaczność 2 (otwarta, nieblokująca):** czy liczba komór jest ustawieniem globalnym (UserSettings) czy per-typ-ulika w `ulikTypes`. Projekt zakłada ustawienie globalne w Ustawieniach → Trutowiska.
- **Założenie robocze:** jedna komora domyślnie („Komora A", brak paska zakładek); 2-4 komory pokazują zakładki A, B, C, D.
- **Ryzyko 1:** zmiana `UlikWeselny` wymaga aktualizacji wszystkich konstrukcji i dekoderów — kompilator Elm wskaże miejsca.
- **Ryzyko 2:** oś czasu i stan komory muszą być renderowane niezależnie per komora w jednym widoku.

### Decyzje (potwierdzone)
1. **Liczba komór (1A):** 1 (domyślnie) do 4, oznaczone A, B, C, D.
2. **Etykieta jednej komory (2A):** „Komora A" bez paska zakładek.
3. **Wielokrotne komory (3A):** pasek zakładek A, B, C, D; przełączanie stanem sesyjnym bez zapisu.
4. **Niezależne stany (4A):** każda komora ma własny stan, matkę, termin wygryzienia/unasiennienia, historię.
5. **Ustawienie (5A):** liczba komór w Ustawieniach → Trutowiska, domyślnie 1.
6. **Zapisy (6A):** istniejące ścieżki (`jsCreateUlik` / `UpdateUlikField`); bez nowych kolekcji/reguł.

### Otwarte pytania
1. Czy komory jako `List Chamber` w dokumencie ulika czy osobne dokumenty? (właściciel: implementacja; nieblokujące)
2. Czy ustawienie liczby komór jest globalne (UserSettings) czy per `ulikTypes`? (właściciel: implementacja; nieblokujące)

### Zakres obszarów z checklisty Grill me (ocena wstępna)
- **Zachowanie produktu i przepływ użytkownika:** opisane w `spec.md`; komory A-D, zakładki, niezależne stany, ustawienie liczby komór.
- **Model danych oraz Cloud Firestore:** komory w dokumencie ulika lub powiązane; brak nowych kolekcji/indeksów/migracji.
- **Uprawnienia i bezpieczeństwo:** dziedziczone z istniejących ścieżek zapisu ulika.
- **Przypadki brzegowe i stany błędów:** jedna komora (brak zakładek), maksymalnie 4 komory, pusta matka w komorze, tryb ciemny.
- **Offline, PWA, urządzenia mobilne i tryb ciemny (`dark:`):** brak nowych ścieżek offline; 스타 zgodne z istniejącymi komponentami; cel aktywnego obszaru ≥ 44 px.
- **Wydajność oraz koszt odczytów i zapisów:** brak nowych odczytów; zapis przez istniejące ścieżki.
- **Testy i kryteria akceptacji:** testy Elm/E2E w `tasks.md` i `spec.md` (Requirement: Testy akceptacyjne).

### Definition of done
- [ ] Każde wymaganie ma scenariusz WHEN/THEN/AND (spełnione w `spec.md`).
- [ ] Brak sprzeczności z istniejącymi specami (`mating-apiaries`, `uliki-weselne-sorting`, `trutowsk-zapotrzebowanie`).
- [ ] Pytania rozstrzygnięte lub oznaczone jako nieblokujące (brak blokujących).
- [ ] Obszary checklisty pokryte z uzasadnieniem (powyżej).
- [ ] `make test_openspec` w trybie strict przechodzi.
- [ ] `#TO_REVIEW` zdjęte ze `spec.md` dopiero po powyższym.
