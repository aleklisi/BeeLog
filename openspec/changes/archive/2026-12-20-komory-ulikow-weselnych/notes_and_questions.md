# Notes and questions

## Przegląd Grill me (rozpoczęty 2026-12-18)

### Status
- **ZAKOŃCZONE (2026-12-20)** — przegląd Grill me domknięty; decyzje zapisane w `proposal.md` (`## Decisions`) i w tej notatce; `#TO_REVIEW` zdjęty ze `spec.md`; `make test_openspec` (strict) przechodzi (84/84).
- **Zakres:** wdrożenie komór 1–4 (A–D) w widoku detali, liście ulików w trutowisku i wierszu ustawień; per typ ulika i per ulik; bez nowych kolekcji/indeksów/reguł.

### Zweryfikowane fakty z repozytorium (AI-resolvable)
1. **`Types.Ulik.UlikWeselny`** ma pola `id`, `apiaryId`, `name`, `hiveType`, `hasQueen`, `queen`, `state`, `expectedHatchDate`, `expectedMatingDate`, `queenIntroducedAt`, `nfcLink`, `order`, `history` — Źródło: `frontend/src/Types/Ulik.elm:36-50`.
2. **`UserSettings.ulikTypes : List String`** istnieje w `Types.Core.elm:45` i jest edytowane w `Views.Settings.elm:570-584`.
3. **Zakładki podwidoków** (`CommercialHiveSubView`, `MatingSubView`) w `Types.Core.elm:114-123` są wzorcem dla zakładek komór.
4. **`Views.UlikDetail.elm`** renderuje dettagi jednego ulika (stan, matka, oś czasu).

### Niejednoznaczności, założenia i ryzyka
- **Niejednoznaczność 1 (rozstrzygnięta):** komory przechowywane są jako pola dokumentu ulika (`chambers : List Chamber`), nie jako osobne dokumenty powiązane z ulikiem. Właściciel: implementacja; wpływ: migracja dokumentów bez `chambers`; nieblokujące.
- **Niejednoznaczność 2 (rozstrzygnięta):** liczba komór jest ustawieniem per typ ulika w `ulikTypes` (`UlikType.chambers`) i per ul (`chambersCount` w `UlikWeselny`); globalne `defaultUlikChambers` zostało usunięte. Właściciel: implementacja; wpływ: migracja starych ustawień; nieblokujące.
- **Założenie zrealizowane:** jedna komora domyślnie („Komora A", brak paska zakładek); 2–4 komory pokazują zakładki A, B, C, D; lista ulików i wiersz ustawień renderują wszystkie komory inline.
- **Ryzyko 1 (mitygowane):** zmiana `UlikWeselny` wymaga aktualizacji wszystkich konstrukcji i dekoderów — kompilator Elm wskaże miejsca; wszystkie miejsca zaktualizowane i kompilują.
- **Ryzyko 2 (mitygowane):** oś czasu i stan komory renderowane są niezależnie per komora w jednym widoku.

### Decyzje (potwierdzone)
1. **Liczba komór (1A):** 1 (domyślnie) do 4, oznaczone A, B, C, D.
2. **Etykieta jednej komory (2A):** „Komora A" bez paska zakładek.
3. **Wielokrotne komory (3A):** pasek zakładek A, B, C, D; przełączanie stanem sesyjnym bez zapisu.
4. **Niezależne stany (4A):** każda komora ma własny stan, matkę, termin wygryzienia/unasiennienia, historię.
5. **Ustawienie (5A):** liczba komór w Ustawieniach → Trutowiska, domyślnie 1.
6. **Zapisy (6A):** istniejące ścieżki (`jsCreateUlik` / `UpdateUlikField`); bez nowych kolekcji/reguł.
7. **Lista i ustawienia (7A):** lista ulików w trutowisku i wiersz ustawień renderują wszystkie komory inline z etykietami i niezależnym stanem/osią czasu; jedna komora — kompaktowy widok.
8. **Zgodność wsteczna (8A):** dokument bez `chambers` uzyskuje `chambersCount = length chambers`; brak obu pól pozostawia ich brak; liczba komór jest per typ (`UlikType.chambers`) i per ul (`chambersCount`), bez globalnego `defaultUlikChambers`.

### Pytania rozstrzygnięte (bez otwartych blokujących)
1. Komory jako `List Chamber` w dokumencie ulika, nie osobne dokumenty. (właściciel: implementacja; wpływ: migracja dokumentów bez `chambers`; nieblokujące)
2. Liczba komór per typ ulika (`UlikType.chambers`) i per ul (`chambersCount`), nie globalne ustawienie; globalne `defaultUlikChambers` usunięte. (właściciel: implementacja; wpływ: migracja starych ustawień; nieblokujące)

### Zakres obszarów z checklisty Grill me (ocena wstępna)
- **Zachowanie produktu i przepływ użytkownika:** opisane w `spec.md`; komory A-D, zakładki, niezależne stany, ustawienie liczby komór.
- **Model danych oraz Cloud Firestore:** komory w dokumencie ulika lub powiązane; brak nowych kolekcji/indeksów/migracji.
- **Uprawnienia i bezpieczeństwo:** dziedziczone z istniejących ścieżek zapisu ulika.
- **Przypadki brzegowe i stany błędów:** jedna komora (brak zakładek), maksymalnie 4 komory, pusta matka w komorze, tryb ciemny.
- **Offline, PWA, urządzenia mobilne i tryb ciemny (`dark:`):** brak nowych ścieżek offline; zachowanie zgodne z istniejącymi komponentami; cel aktywnego obszaru ≥ 44 px.
- **Wydajność oraz koszt odczytów i zapisów:** brak nowych odczytów; zapis przez istniejące ścieżki.
- **Testy i kryteria akceptacji:** testy Elm/E2E w `tasks.md` i `spec.md` (Requirement: Testy akceptacyjne).

### Definition of done
- [x] Każde wymaganie ma scenariusz WHEN/THEN/AND (spełnione w `spec.md`).
- [x] Brak sprzeczności z istniejącymi specami (`mating-apiaries`, `uliki-weselne-sorting`, `trutowsk-zapotrzebowanie`).
- [x] Pytania rozstrzygnięte lub oznaczone jako nieblokujące (brak blokujących).
- [x] Obszary checklisty pokryte z uzasadnieniem (powyżej).
- [x] `make test_openspec` w trybie strict przechodzi.
- [x] `#TO_REVIEW` zdjęte ze `spec.md` po powyższym.
