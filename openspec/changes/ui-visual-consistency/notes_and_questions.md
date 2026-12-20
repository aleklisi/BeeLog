# Notes and questions

## Potwierdzone decyzje — konsolidacja interakcji

5. **Podział ekranów i nawigacja pozostają bez zmian.** Użytkownik potwierdził 2026-12-20, że konsolidacja dotyczy wspólnych komponentów i układów na istniejących widokach.
6. **Zmiana kolejności uli towarowych.** Karta ula ma być przeciągana bez widocznego uchwytu z sześcioma kropkami, zgodnie ze wzorcem karty pasieczyska. Zachowujemy klawiaturowe strzałki oraz niezależne akcje karty.
7. **Zakres bezpieczeństwa.** Reorder nie zmienia danych ani trasy; kolejność nadal zapisuje istniejąca ścieżka. Usuwanie i otwieranie szczegółów muszą pozostać niezależne od przeciągania.

## Przegląd Grill me (2026-12-18)

### Status
- **GOTOWE PO GRILL ME** — decyzje produktowe potwierdzone przez użytkownika (patrz „Decyzje (potwierdzone)”). `#TO_REVIEW` nie jest umieszczany w `spec.md` (brak otwartych pytań blokujących). Walidacja `make test_openspec` (strict) do potwierdzenia po utworzeniu artefaktów.

### Zweryfikowane fakty z repozytorium (AI-resolvable)
1. **Istniejący wspólny moduł:** `frontend/src/Ui/Components.elm` eksportuje `ButtonRole`, `actionButton`, `actionGroup`, `backButton`, `buttonClass`, `card`, `compactButton`, `compactButtonClass`, `collapsibleSection`, `fieldLabel`, `formActions`, `inputClass`, `itemActions`, `modalView`, `pageHeader`, `selectClass`, `subcard`, `textareaClass`.
2. **Istniejące klasy wspólne:** `frontend/src/styles.css` definiuje `.ui-btn*`, `.ui-input`, `.ui-select`, `.ui-textarea`, `.ui-label`, `.ui-field`, `.ui-card`, `.ui-subcard`, `.ui-page-header`, `.ui-section-header`, `.ui-action-group`, `.ui-form-actions`, `.ui-item-actions`, `.ui-modal-backdrop`, `.ui-modal-panel` oraz odpowiedniki `.dark`.
3. **Legacy klasy i wyjątki:** w `styles.css` nadal występują `settings-primary-action`, `settings-secondary-action`, `settings-preference-action`, `settings-icon-destructive-action`, `settings-section-toggle`, `save-action`, `secondary-action`, `destructive-action`, `qr-custom-btn`, `ui-btn-nfc`, `ui-btn-voice`, `mating-state-*` i selektory `button:not(...)`; część widoków używa ich bezpośrednio.
4. **Pokrycie widoków:** większość widoków importuje `Ui.Components`, ale `PublicDirectory.elm`, `PublicProfile.elm`, `PublicHeader.elm`, `PrivacyPolicy.elm`, `NotFound.elm`, `Access.elm`, `ConsentBanner.elm` oraz część `QueenRearing/*.elm` nie importuje modułu (do zweryfikowania w implementacji).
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
- [x] `make test_openspec` w trybie strict przechodzi (81 passed, 0 failed).
- [x] `#TO_REVIEW` nie występuje w `spec.md` (zdjęty/w nieumieszczony po spełnieniu DoD).
