## Przegląd Grill me (rozpoczęty 2026-12-19)

### Status
- **W TOKU** — artefakty propozycji (proposal, design, spec, tasks, notatki) utworzone; `#TO_REVIEW` pozostaje na `spec.md` do czasu przejścia `make test_openspec` (strict) i potwierdzenia Definition of done.

### Zweryfikowane fakty z repozytorium (AI-resolvable)
1. `Views.UlikDetail.elm` renderuje oś czasu, stan/akcje, podsumowanie operacyjne, historię oraz jedną zwijaną sekcję „Ustawienia" (`Ui.collapsibleSection` z kluczem `"ulik-section-settings"` i `ToggleHiveSection "settings"`) — źródło: `frontend/src/Views/UlikDetail.elm:161`.
2. `HiveDetailView` ma pasek zakładek z wzorcem `HiveDetailTab` (`StateTab`, `QueenTab`, ..., `SettingsTab`), pole `hiveDetailTab` w modelu, komunikat `SetHiveDetailTab` i reset zakładki przy ponownym otwarciu karty — źródło: `frontend/src/Types/Core.elm:125,329-330,581-582`, `frontend/src/Views/HiveDetail.elm:103-228`, `frontend/src/Update/Hive.elm:357-400`.
3. Spec `commercial-hive-detail-tabs` definiuje pasek zakładek karty ula towarowego z domyślną zakładką, sesyjnym stanem, renderowaniem tylko aktywnej treści i wymaganiami dostępności/i18n — źródło: `openspec/specs/commercial-hive-detail-tabs/spec.md`.
4. Spec `collapsible-hive-settings` definiuje jedną zwijaną sekcję „Ustawienia" dla `UlikDetailView` — źródło: `openspec/specs/collapsible-hive-settings/spec.md`.

### Niejednoznaczności, założenia i ryzyka
- **Założenie robocze (rozstrzygnięte przez analogię do ula towarowego):** dwie zakładki — „Widok główny" (domyślna) i „Ustawienia"; nie wszystkie zakładki funkcyjne z ula towarowego.
- **Niejednoznaczność (otwarta, nieblokująca):** czy nowy typ zakładki to `UlikDetailTab = MainTab | SettingsTab` czy ponowne użycie `HiveDetailTab` z filtrami per typ widoku. Do ustalenia przy implementacji; nie blokuje specyfikacji.
- **Ryzyko 1:** usunięcie zwijanej sekcji ustawień koliduje ze specem `collapsible-hive-settings` — wymaga zsynchronizowania delty do głównego specu po implementacji.
- **Ryzyko 2:** stan zakładki musi być resetowany w tym samym miejscu co dla ula towarowego (`Update/Hive.elm` przy otwarciu szczegółów ułika), inaczej utrwala się stara zakładka.

### Decyzje (potwierdzone)
1. **Liczba zakładek (1A):** dwie — „Widok główny" (domyślna) i „Ustawienia".
2. **Domyślna zakładka i reset (2A):** „Widok główny"; reset przy ponownym otwarciu karty ułika.
3. **Stan sesyjny (3A):** brak zapisu w Firestore/`localStorage` przy przełączaniu.
4. **Zakres ustawień (4A):** wszystkie dotychczasowe pola konfiguracyjne ułika w zakładce „Ustawienia"; podsumowanie operacyjne w widoku głównym.
5. **Brak zmian danych (5A):** bez nowych pól modelu, kolekcji, indeksów ani zmian w `firestore.rules`.

### Otwarte pytania
1. Czy typ zakładki to osobny `UlikDetailTab` czy ponowne użycie `HiveDetailTab`? (właściciel: implementacja; nieblokujące)

### Zakres obszarów z checklisty Grill me (ocena wstępna)
- **Zachowanie produktu i przepływ użytkownika:** pasek zakładek, domyślny widok główny, zakładka ustawień, reset przy ponownym otwarciu.
- **Model danych oraz Cloud Firestore:** brak nowych pól/kolekcji/indeksów/reguł; zapis przez istniejące ścieżki.
- **Uprawnienia i bezpieczeństwo:** dziedziczone z istniejących ścieżek zapisu ułika.
- **Przypadki brzegowe i stany błędów:** przełączanie zakładek bez treści nieaktywnej, reset przy otwarciu, brak daty wygryzienia w osi czasu (obsługiwane już w obecnym widoku).
- **Offline, PWA, urządzenia mobilne i tryb ciemny (`dark:`):** brak nowych ścieżek offline; zgodność z istniejącymi komponentami i trybem ciemnym; cel ≥ 44 px.
- **Wydajność oraz koszt odczytów i zapisów:** brak nowych odczytów/zapisów; przełączanie nie wywołuje zapisu.
- **Testy i kryteria akceptacji:** scenariusze WHEN/THEN/AND w `spec.md`; testy Elm/E2E w `tasks.md`.

### Definition of done
- [ ] Każde wymaganie ma scenariusz WHEN/THEN/AND (w `spec.md`).
- [ ] Brak sprzeczności z istniejącymi specami (`collapsible-hive-settings`, `commercial-hive-detail-tabs`, `ui-ux-mating-hive-detail`).
- [ ] Pytania rozstrzygnięte lub oznaczone jako nieblokujące (brak blokujących).
- [ ] Obszary checklisty pokryte z uzasadnieniem (powyżej).
- [ ] `make test_openspec` w trybie strict przechodzi.
- [ ] `#TO_REVIEW` zdjęte ze `spec.md` dopiero po powyższym.
