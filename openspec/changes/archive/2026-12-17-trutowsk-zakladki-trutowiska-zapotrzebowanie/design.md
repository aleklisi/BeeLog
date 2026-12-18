# Projekt techniczny: Zakładki Trutowiska / Zapotrzebowanie w widoku trutowsk

## Przegląd zmian UI
W widoku listy pasieczysk (`Views/ApiaryList.elm`, `apiariesView`) zawartość dzieli się na dwie zakładki renderowane warunkowo w zależności od `model.trutowskActiveTab` przez `trutowskoTabs` w `Views/Trutowisko.elm`:
- `TrutowiskaTab` — karty pasieczysk ze stanami ładowania/pustym (dotychczasowa zawartość listy pasieczysk w `apiariesView`; nagłówek i przycisk „Dodaj pasieczysko” pozostają nad paskiem zakładek). `ulikListView` (lista ulików pojedynczego trutowiska) pozostaje bez zmian i bez zakładek.
- `ZapotrzebowanieTab` — formularz zapotrzebowania z wynikami (dotychczasowa zawartość `zapotrzebowanieSection`, bez otoczki `collapsibleSection`).

## Szczegóły implementacji

### 1. Model (`Types/Core.elm`)
- Nowe pole `trutowskActiveTab : String` (wartości: `"trutowiska"` / `"zapotrzebowanie"`), inicjalizowane na `"trutowiska"` w `Main.elm` initial model.
- Brak nowych pól Firestore, dekoderów ani portów.

### 2. Wiadomości (`Update/Ulik.elm`)
- Nowa wiadomość `SetTrutowskActiveTab String` — przełącza aktywną zakładkę.
- Istniejące wiadomości zapotrzebowania (`UpdateZapotrzebowanieLiczbaMatek`, `SetZapotrzebowanieTryb`, `ToggleZapotrzebowanieGrupa`, `ToggleZapotrzebowaniePunc`, `ZapotrzebowanieSearch`) zostają.
- `ToggleZapotrzebowanieSection` / `zapotrzebowanieExpanded` zostały usunięte wraz ze zwijaniem sekcji (decyzja nieblokująca, patrz `notes_and_questions.md`).

### 3. Widok (`Views/Trutowisko.elm`)
- Pasek zakładek nad zawartością: dwa przyciski/etykiety klikalne „Trutowiska” i „Zapotrzebowanie”, aktywna zakładka wyróżniona (podkreślenie / kolor akcentu), `data-testid="trutowsk-tab-trutowiska"` i `data-testid="trutowsk-tab-zapotrzebowanie"`.
- `Views/ApiaryList.elm` buduje zawartość listy pasieczysk (nagłówek i przycisk „Dodaj pasieczysko” nad paskiem, a filtrowane karty/puste/ładowanie w treści) i przekazuje jako `listContent` do `trutowskoTabs`; `ulikListView` nie jest modyfikowany i nie renderuje zakładek.
- `zapotrzebowanieSection` (bez `collapsibleSection`, bez chevrona) renderowana tylko gdy `activeTab == "zapotrzebowanie"`.
- `Views/ApiaryList.elm` wywołuje `trutowskoTabs` z `Views.Trutowisko` bez zmian w sygnaturze `apiariesView`; zakładki obsługiwane wewnątrz `Views.Trutowisko`.

### 4. Tryb ciemny / dostępność
- Zakładki wspierają `darkMode` (kolory akcentu, tła) zgodnie z resztą widoku.
- Etykiety zakładek z `role="tab"`, `aria-selected`, obsługa klawiatury (Enter/Space).

### 5. Testy
- Elm (`frontend/tests/`): renderowanie zakładek, przełączanie przez `SetTrutowskActiveTab`, zawartość zależna od aktywnej zakładki.
- E2E (`make e2e_test`, `e2e/views/mating/`): scenariusz przełączania zakładek, widoczność kart pasieczysk w zakładce „Trutowiska”, widoczność formularza zapotrzebowania w zakładce „Zapotrzebowanie” i zachowanie wyników po przełączeniu, nawigacja z wyniku zapotrzebowania do `UlikDetailView`.
- Bramki: `make elm_test`, `make e2e_test`, `make test_openspec`, docelowo `make test_all`.
