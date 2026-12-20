# Design: Ujednolicenie wyglądu elementów UI

## Cel architektoniczny

Jeden katalog komponentów (`frontend/src/Ui/Components.elm`) i jeden zestaw klas `.ui-*` w `frontend/src/styles.css` jako jedyne źródło wyglądu powtarzających się elementów UI. Widoki nie definiują własnych wariantów przycisków, pól, kart ani nagłówków sekcji — składają je z komponentów wspólnych i ról semantycznych.

## Warstwy

1. **Tokeny CSS (w `styles.css`):** skala odstępów, promieni, cieni, wysokości kontrolek i typografii oparta na istniejących wartościach (np. `min-height: 44px`, `border-radius: 0.375rem`/`0.5rem`, paleta zieleni z `ui-theme-colors`). Tokeny są zmiennymi CSS lub klasami pomocniczymi używanymi przez `.ui-*`; nie zmieniają palety kolorów.
2. **Klasy komponentów `.ui-*`:** `ui-btn` + role (`ui-btn-primary`, `ui-btn-secondary`, `ui-btn-neutral`, `ui-btn-destructive`, `ui-btn-nfc`, `ui-btn-voice`, `mating-state-*`), `ui-btn-sm`, `ui-input`, `ui-select`, `ui-textarea`, `ui-label`, `ui-field`, `ui-card`, `ui-subcard`, `ui-page-header`, `ui-section-header`, `ui-action-group`, `ui-form-actions`, `ui-item-actions`, `ui-modal-backdrop`/`ui-modal-panel`, `ui-tabs`/`ui-tab`, `ui-empty-state`, `ui-badge`, `ui-table`/`ui-list`.
3. **Moduł Elm `Ui.Components` (wdrożone API):** przyciski (`actionButton`, `compactButton`, `buttonClass`, `buttonSizeClass`, `backButton`), pola (`fieldLabel`, `inputClass`, `selectClass`, `textareaClass`), kontenery (`card`, `subcard`, `pageHeader`, `actionGroup`, `formActions`, `itemActions`), sekcje (`collapsibleSection`, `sectionHeader`), modale (`modalView`), zakładki (`tabs`, `tab`), puste stany (`emptyState`), badge (`badge`) i elementy tabel/list (`table`, `tableHeader`, `tableRow`, `tableCell`, `listItem`, `listItemContent`, `listItemActions`). API jest dostępne i objęte testami Elm.
4. **Widoki:** importują `Ui.Components` i używają funkcji/klas wspólnych. Wyjątki domenowe (NFC, Voice, MatingState, Korpus, tagi notatek, przyciski z kolorem tła inline) zachowują swoją rolę kolorystyczną, ale dziedziczą wymiary, promień, odstępy i stany fokusu z warstwy wspólnej.

## Migracja legacy klas

- Klasy `settings-primary-action`, `settings-secondary-action`, `settings-preference-action`, `save-action`, `secondary-action`, `destructive-action`, `settings-icon-destructive-action`, `qr-custom-btn` zostają zastąpione odpowiednimi rolami `ui-btn-*` (lub aliasowane w CSS na czas przejściowy, z celem usunięcia aliasów).
- Globalny fallback `button:not(...)` pozostaje w CSS ze względu na przyciski domenowe i niezmigrowane kontrakty stylów. Widoki korzystają z komponentów wspólnych; jego dalsze uproszczenie wymaga osobnego przeglądu wyjątków.
- Style inline (`style "background"`, `style "padding"`, itp.) w widokach są przenoszone do klas `.ui-*`, z wyjątkiem dynamicznych wartości zależnych od danych (np. kolor stanu ulika, szerokość paska postępu).

## Wymiary i typografia

- Wysokość minimalna kontrolek: 44px (zgodnie z `ui-responsive-layout` i obecnym `min-h-11`), pola formularzy 44px, przyciski kompaktowe (`ui-btn-sm`) dopuszczalne tylko dla akcji ikonowych/wierszowych z zachowaniem min. 44px celu dotykowego lub odpowiedniego odstępu.
- Odstępy: sekcje `1.25rem`, grupy akcji `0.625rem`/`0.75rem`, pola formularzy `0.875rem` — wartości wynikają z obecnego `styles.css`, ujednolicone jako tokeny.
- Typografia: nagłówki stron i sekcji, etykiety pól i tekst pomocniczy mają jedną skalę rozmiarów i wag w całej aplikacji.

## Stany i dostępność

- Wspólne `hover`, `focus-visible`, `active`, `disabled`, `aria-expanded`/`aria-pressed`/`aria-selected` dla wszystkich komponentów interaktywnych.
- Tryb ciemny: każda klasa `.ui-*` ma odpowiednik `.dark`; nowe komponenty nie mogą wprowadzać kolorów tylko dla jednego motywu.
- Responsywność: grupy akcji zawijają się, zakładki przewijają się poziomo na wąskich ekranach, modale są przewijalne wewnętrznie.

## Wpływ na dane, bezpieczeństwo i wydajność

- Brak zmian w modelu danych, Cloud Firestore, regułach, indeksach i portach JS.
- Brak nowych odczytów/zapisów; zmiana wyłącznie w warstwie widoku i CSS.
- Brak zmian w routingu i stanie aplikacji; wszystkie komunikaty `Msg` i `data-testid` pozostają bez zmian.

## Testy i kryteria akceptacji (stan codebase)

- Test strażniczy E2E w `e2e/cross-cutting/component-standards.spec.js` pokrywa kontrakty komponentów i zachowanie kart; wszystkie pliki widoków importują `Ui.Components`. Legacy aliasy emitowane przez moduł współdziałają z CSS, dlatego guard bada bezpośrednie użycie w widokach, a nie występowanie ich nazw w wygenerowanych klasach.
- Testy Elm jednostkowe dla nowych funkcji `Ui.Components` (generowane klasy ról, rozmiary, nagłówki, zakładki, puste stany).
- Testy E2E/DOM: na reprezentatywnych widokach (lista pasieczysk, karta ula, ustawienia, hodowla matek, zadania, katalog publiczny, landing) przyciski o tej samej roli mają wspólną klasę `ui-btn-*`, pola mają `ui-input`/`ui-select`/`ui-textarea`, a karty `ui-card`.
- E2E sprawdza kontrast jasny/ciemny dla ról domenowych oraz responsywne zawijanie i brak przepełnienia na telefonie i desktopie.
- `make test_all` (lub co najmniej `make elm_test`, `make e2e_test`, `make test_openspec`) przechodzi.

## Ryzyka i mitygacje

- **Konflikty z równoległymi zmianami w widokach** (`linia-matki-pszczeliej-ule-towarowe`, `komory-ulikow-weselnych`, `refactor-model-by-views`): migrować widoki etapami, zaczynając od komponentów wspólnych, i rebase'ować przed każdym etapem.
- **Regresje wyglądu specyficznych ról** (kolory stanów ulików, NFC, Voice, branding): zachować istniejące klasy ról i testy kolorów; nowe komponenty tylko dziedziczą wymiary/stany.
- **Ukryte zależności od legacy klas w testach E2E**: przed usunięciem klasy sprawdzić `e2e/` i testy Elm; utrzymać aliasy do końca migracji.
- **Rozmiar zmiany**: realizować w etapach z `tasks.md`; każdy etap osobno przechodzi testy.
