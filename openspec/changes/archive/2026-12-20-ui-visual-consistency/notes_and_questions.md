# Notes and questions

## Potwierdzone decyzje — konsolidacja interakcji

5. **Podział ekranów i nawigacja pozostają bez zmian.** Użytkownik potwierdził 2026-12-20, że konsolidacja dotyczy wspólnych komponentów i układów na istniejących widokach.
6. **Zmiana kolejności uli towarowych.** Karta ula ma być przeciągana bez widocznego uchwytu z sześcioma kropkami, zgodnie ze wzorcem karty pasieczyska. Zachowujemy klawiaturowe strzałki oraz niezależne akcje karty.
7. **Zakres bezpieczeństwa.** Reorder nie zmienia danych ani trasy; kolejność nadal zapisuje istniejąca ścieżka. Usuwanie i otwieranie szczegółów muszą pozostać niezależne od przeciągania.

## Przegląd Grill me i aktualizacja do codebase (2026-12-20)

### Status
- **GOTOWE PO GRILL ME** — decyzje produktowe potwierdzone przez użytkownika (patrz „Decyzje (potwierdzone)”). Codebase i artefakty porównano ponownie 2026-12-20; `#TO_REVIEW` nie występuje, brak pytań blokujących.

### Zweryfikowane fakty z repozytorium (AI-resolvable)
1. **Istniejący wspólny moduł:** `frontend/src/Ui/Components.elm` eksportuje role i rozmiary przycisków, wspólne kontenery i pola, sekcje, modale, zakładki, puste stany, badge oraz elementy tabel/list.
2. **Klasy wspólne:** `frontend/src/styles.css` definiuje wspólne klasy komponentów i odpowiedniki dark mode, plus legacy aliasy potrzebne selektorom i kompatybilności.
3. **Legacy klasy:** część nazw historycznych nadal występuje w CSS i jest emitowana przez `Ui.Components`; widoki korzystają z modułu wspólnego. Globalny fallback `button:not(...)` nadal chroni wyjątki domenowe.
4. **Pokrycie widoków:** każdy plik Elm w `frontend/src/Views/**` importuje `Ui.Components` (sprawdzono przez `rg`). Test E2E komponentów jest w `e2e/cross-cutting/component-standards.spec.js`.
5. **Istniejące specy:** `openspec/specs/ui-component-standards/spec.md` (role przycisków, wymiary, dostępność), `ui-theme-colors` (paleta, kolory ról), `ui-responsive-layout` (telefon/laptop, 44px), `ui-ux-*` per widok oraz `app-branding`; nowa specyfikacja musi być z nimi spójna i nie zmieniać przypisania kolorów.
6. **Brak zmian danych:** ujednolicenie jest wyłącznie w warstwie widoku/CSS; nie dotyka `firestore.rules`, indeksów, portów JS ani routingu.

### Niejednoznaczności, założenia i ryzyka
- **Niejednoznaczność 1 (rozwiązana):** zakres widoków — użytkownik wybrał wszystkie widoki łącznie z publicznymi (1A).
- **Niejednoznaczność 2 (rozwiązana):** podejście techniczne — użytkownik wybrał rozszerzenie istniejącego `Ui.Components` i `.ui-*` zamiast nowego design-systemu (2A).
- **Niejednoznaczność 3 (rozwiązana):** zakres elementów — użytkownik wybrał wszystkie powtarzające się elementy (3A).
- **Niejednoznaczność 4 (rozwiązana):** granice zmian wizualnych — użytkownik wybrał zachowanie palety i ról kolorów oraz `data-testid`/zachowania, ujednolicenie wymiarów, odstępów, typografii, promieni, cieni i stanów (4A).
- **Założenie robocze:** test strażniczy będzie prostym testem statycznym/Elm sprawdzającym importy i brak zakazanych klas; dokładna forma (test Elm vs skrypt w `make`) do ustalenia przy implementacji, nie wpływa na wymagania.
- **Ryzyko 1:** konflikty merge'owe z aktywnymi zmianami w widokach (`linia-matki-pszczeliej-ule-towarowe`, `komory-ulikow-weselnych`, `refactor-model-by-views`) — mitygacja: etapowa migracja i rebase.
- **Ryzyko 2:** istniejące testy E2E mogą zależeć od legacy klas lub stylów inline — mitygacja: inwentaryzacja `e2e/` przed usuwaniem klas, tymczasowe aliasy.
- **Ryzyko 3:** przypadkowe naruszenie speców kolorów (`ui-theme-colors`, kolory stanów ulików, branding) — mitygacja: zachowanie klas ról domenowych i testy kolorów.
- **Ryzyko 4:** duży rozmiar zmiany — mitygacja: podział na etapy w `tasks.md` z zielonymi testami po każdym etapie.

### Decyzje (potwierdzone)
1. **Zakres widoków (1A):** wszystkie widoki aplikacji łącznie z publicznymi i powierzchniami wspólnymi.
2. **Podejście techniczne (2A):** rozszerzyć istniejący `Ui.Components` i klasy `.ui-*`/`styles.css`, następnie zmigrować widoki; bez nowej biblioteki.
3. **Zakres elementów (3A):** wszystkie powtarzające się elementy UI — przyciski, pola formularzy, karty/sekcje, nagłówki stron, zakładki, paski akcji, modale, tabele/listy, puste stany, badge.
4. **Granice zmian wizualnych (4A):** zachować obecną paletę i role kolorów oraz `data-testid`/zachowanie; ujednolicić wymiary, odstępy, typografię, promienie, cienie, strukturę i stany interakcji.

### Otwarte pytania
*(Brak pytań blokujących. Forma testu strażniczego jest decyzją implementacyjną AI-resolvable i nie blokuje specyfikacji.)*

### Zakres obszarów z checklisty Grill me
- **Zachowanie produktu i przepływ użytkownika:** bez zmian funkcjonalnych; wymaganie „Zachowanie funkcjonalności i kontraktów testowych” oraz scenariusze zachowania `data-testid`/etykiet. Decyzje 1–4.
- **Model danych oraz Cloud Firestore:** brak zmian; jawnie wyłączone w wymaganiu i `design.md`.
- **Uprawnienia i bezpieczeństwo:** brak zmian; brak nowych ścieżek zapisu/odczytu, brak zmian w `firestore.rules`.
- **Przypadki brzegowe i stany błędów:** długie etykiety, zawijanie grup akcji, puste listy (wspólny pusty stan), brak danych, wąskie ekrany, disabled/focus; opisane w wymaganiach i `design.md`.
- **Offline, PWA, urządzenia mobilne i tryb ciemny (`dark:`):** brak zmian offline; każdy komponent `.ui-*` ma odpowiednik `.dark`, min. 44px cele dotykowe i responsywne zawijanie; wymagania i scenariusze.
- **Wydajność oraz koszt odczytów i zapisów:** zero nowych odczytów/zapisów; zmiana tylko CSS/HTML.
- **Testy i kryteria akceptacji:** testy jednostkowe Elm, test strażniczy, testy E2E/DOM, weryfikacja jasny/ciemny i telefon/laptop, `make test_all`.

### Definition of done
- [x] Każde wymaganie ma scenariusz WHEN/THEN/AND (spełnione w `spec.md`).
- [x] Brak sprzeczności z istniejącymi specami; nowa specyfikacja uszczegóławia `ui-component-standards`, `ui-theme-colors` i `ui-responsive-layout`.
- [x] Wszystkie pytania rozstrzygnięte lub oznaczone jako nieblokujące (brak blokujących).
- [x] Obszary checklisty pokryte z uzasadnieniem (powyżej).
- [x] `make elm_test` przechodzi: 626/626.
- [x] `make e2e_test` przechodzi: 254/254.
- [x] `make test_openspec` w trybie strict przechodzi: 80/80.
- [x] `#TO_REVIEW` nie występuje w `spec.md` (zdjęty/w nieumieszczony po spełnieniu DoD).
