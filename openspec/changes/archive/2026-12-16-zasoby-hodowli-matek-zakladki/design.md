# Design: Zakładki w widoku Zasobów hodowli matek

## Kontekst architektoniczny

- Widok **Zasoby hodowli matek** (`frontend/src/Views/QueenRearingResources.elm`) jest osobnym `ViewState` (`QueenRearingResourcesView`) i ma własny widok szczegółów (`QueenResourceDetailView { kind, id }`). Przycisk powrotu ze szczegółów prowadzi do `QueenRearingResourcesView` (linia ~340).
- Cztery sekcje zasobów są dziś renderowane funkcją `sectionCard` (linie 30–120) i kartami `card` (linie 466–519). Rozwinięcie sekcji jest przechowywane w globalnym `model.expandedSettingsSections` i przełączane wiadomością `ToggleSettingsSection` (obsługa w `Update/Settings.elm`, używana też przez widok Ustawień).
- Wzorzec docelowy istnieje w widoku **Hodowla matek** (`frontend/src/Views/QueenRearing.elm`, linie 89–175): pasek `qr-view-switcher`, przyciski `qr-custom-btn`, aktywna zakładka w kolorze `emerald-700`, warianty `dark:` i przełączanie przez `SetQueenRearingSubView` → pole `model.queenRearingSubView` (`QRSubViewList` itd.). Stan jest sesyjny, bez zapisu.
- Komunikaty zasobów (`SaveQueenResource`, `EditQueenResource`, `DeleteQueenResource`, `QueenRearingInput`, `CancelQueenResourceEdit`) są obsługiwane w `frontend/src/Update/QueenRearing.elm`.
- Testy E2E zasobów (`e2e/views/queen-rearing/resources.spec.js`, `export.spec.js`) klikają dziś `qr-resource-toggle-<kind>` i sczytują zawartość z `qr-resource-section-<kind>`.

## Projektowane rozwiązanie

### 1. Model i komunikaty (`Types/Core.elm`)

- Dodać typ:
  ```elm
  type QueenRearingResourcesTab
      = QRResourcesTabBreederQueens
      | QRResourcesTabStarters
      | QRResourcesTabFinishers
      | QRResourcesTabBreedingFrames
  ```
- Dodać pole `queenRearingResourcesTab : QueenRearingResourcesTab` do `Model` i zainicjalizować `QRResourcesTabBreederQueens` w `frontend/src/Main.elm`.
- Dodać wiadomość `SetQueenRearingResourcesTab QueenRearingResourcesTab`.
- Nie dodawać pól do dokumentów Firestore, dekoderów ani portów.

### 2. Obsługa przełączania (`Update/QueenRearing.elm`)

- Obsłużyć `SetQueenRearingResourcesTab tab` przez `( { model | queenRearingResourcesTab = tab }, Cmd.none )`.
- Przełączanie zakładki nie może wywoływać portów, zapisów, ładowania danych ani trackingu; stan jest wyłącznie w pamięci sesji.
- Nie zmieniać istniejących handlerów formularzy, zapisu, edycji i usuwania zasobów.

### 3. Widok (`Views/QueenRearingResources.elm`)

- Zastąpić `sectionCard` paskiem zakładek wzorowanym na `Views/QueenRearing.elm`:
  - kontener `data-testid="qr-resources-view-switcher"` z klasą `flex flex-wrap gap-2 mb-4`;
  - cztery przyciski z etykietami „Matki reproduktorki”, „Startery”, „Finishery”, „Ramki hodowlane” (PL/EN) i licznikiem pozycji;
  - `data-testid` kolejno: `qr-resources-tab-breederQueens`, `qr-resources-tab-starterColonies`, `qr-resources-tab-finisherColonies`, `qr-resources-tab-breedingFrames`;
  - aktywna zakładka: `bg-emerald-700 text-white shadow-sm`; nieaktywna: wariant jasny/ciemny jak w widoku Hodowli matek;
  - `aria-pressed` zgodne ze stanem, widoczny fokus, zawijanie bez poziomego przewijania, cele dotykowe ≥ 44 px.
- Renderować tylko treść aktywnej zakładki: `editor kind` + lista wierszy danego typu, opakowane w `data-testid="qr-resource-section-<kind>"` (kontener bez zwijania). Pozostałe typy zasobów nie są renderowane.
- Usunąć z widoku: nagłówek sekcji, chevron/`aria-expanded`, przycisk `ToggleSettingsSection` oraz odwołania do `model.expandedSettingsSections`. Nie usuwać samego `ToggleSettingsSection` ani konstruktorów `SettingsSection` — nadal używa ich widok Ustawień (`Views/Settings.elm`, `Update/Settings.elm`).
- Zachować w zakładce dotychczasowe elementy: licznik w etykiecie zakładki, formularz (pola zależne od typu), przyciski „Dodaj”/„Zapisz zmiany”/„Anuluj”, listę wierszy z otwieraniem szczegółów, usuwanie, puste stany „Brak zasobów.”.
- Nagłówek widoku („Zasoby hodowli matek” + „← Hodowla matek”) pozostaje bez zmian nad paskiem zakładek.
- Szczegóły zasobu (`QueenResourceDetailView`) pozostają bez zmian; powrót „← Zasoby” wraca do widoku zasobów z tą samą aktywną zakładką, bo stan siedzi w modelu.

### 4. i18n

- Etykiety zakładek: „Matki reproduktorki” / „Breeder queens”, „Startery” / „Starter colonies”, „Finishery” / „Finisher colonies”, „Ramki hodowlane” / „Breeding frames”. Wykorzystać istniejące funkcje `tr` w widoku; jeśli etykiety są już w tłumaczeniach, nie duplikować ich w nowych modułach.
- Licznik pozycji w etykiecie zakładki: ten sam tekst liczbowy co dotychczas, bez nowych komunikatów.

### 5. Tryb ciemny, dostępność i responsywność

- Kolory aktywnej/nieaktywnej zakładki zgodne z `Views/QueenRearing.elm` (emerald + slate, warianty `dark:`).
- Przyciski zakładek: `aria-pressed` lub `role="tab"` + `aria-selected` (spójnie z istniejącym paskiem podwidoków), obsługa Enter/Space przez natywny `button`.
- Na ekranie 375 px pasek zawija się do wielu wierszy bez poziomego przewijania; treść zakładki zachowuje dotychczasowe responsywne klasy formularzy i list.

### 6. Dane, uprawnienia, wydajność

- Brak zmian w Firestore: żadnych nowych kolekcji, pól, indeksów, reguł ani portów.
- Brak dodatkowych odczytów/zapisów: dane zasobów są już w `model.queenRearingData`; przełączanie zakładek nie wykonuje I/O.
- Brak zmian zachowania zapisu: `SaveQueenResource`, `DeleteQueenResource`, `EditQueenResource` działają jak dotychczas.

### 7. Przypadki brzegowe

- Pusta lista w aktywnej zakładce: dotychczasowy komunikat „Brak zasobów.”.
- Formularz wypełniony i przełączenie zakładki: szkic formularza pozostaje w `model.queenRearingForm` (jak dziś przy zwijaniu sekcji); brak zapisu.
- Powrót ze szczegółów zasobu: ta sama aktywna zakładka.
- Ponowne uruchomienie aplikacji: domyślna zakładka „Matki reproduktorki”.
- Nieznany/nieobsługiwany typ zasobu w szczegółach: dotychczasowe zachowanie widoku szczegółów bez zmian.

## Strategia weryfikacji

- `make elm_test`: testy renderowania czterech zakładek, domyślnej zakładki, przełączania `SetQueenRearingResourcesTab`, widoczności tylko aktywnej treści, liczników i powrotu do zakładki po szczegółach (jeśli test modelu na to pozwala).
- `make e2e_test`: aktualizacja `e2e/views/queen-rearing/resources.spec.js` i `export.spec.js` — kliknięcia zakładek zamiast `qr-resource-toggle-*`, asercje widoczności formularzy/list, brak zwijanych nagłówków, powrót ze szczegółów do tej samej zakładki.
- `make test_openspec` (strict) dla delty specyfikacji; docelowo `make test_all`.
- Ręczna weryfikacja trybu ciemnego i szerokości 375 px.
