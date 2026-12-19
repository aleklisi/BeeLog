# Design: Komory ulików weselnych

## Kontekst architektoniczny

- `Types.Ulik.UlikWeselny` reprezentuje obecnie jeden ulik weselny z jednym stanem i jedną matką (`frontend/src/Types/Ulik.elm:36-50`).
- Widok detali ulika (`Views.UlikDetail`) pokazuje pojedynczy stan i matkę.
- Ustawienia trutowisk w `Views.Settings` (sekcja „Trutowiska") zarządzają `ulikTypes` (`Types.Core.elm:45`, `Settings.elm:570-584`).
- Zakładki podwidoków są wzorcem z `CommercialHiveSubView` i `MatingSubView` (`Types.Core.elm:114-123`).

## Projektowane rozwiązanie

### 1. Modele danych

- `Types.Ulik.elm`: dodać do `UlikWeselny` pole komór, np. `chambers : List Chamber` gdzie `Chamber = { id : String, label : String, state : String, queen : Maybe UlikQueen, expectedHatchDate : String, expectedMatingDate : String, history : List UlikHistoryEntry }` — każda komora jako lekki ulik z niezależnym stanem.
- Domyślnie jedna komora „Komora A"; liczba komór 1-4 z etykietami A, B, C, D.
- `Types.Core.elm`: nowe pole w `UserSettings` lub modelu, np. `defaultUlikChambers : Int` (1-4), oraz stan aktywnej komory w modelu (`activeUlikChamber : Maybe String` lub podobne).

### 2. Widok detali ulika

- `Views.UlikDetail.elm`: dodać pasek zakładek komór nad treścią detali. Przy jednej komorze pasek ukryty (po prostu „Komora A"). Przy wielu komorach zakładki A, B, C, D.
- Przełączanie zakładek zmieniane jest stanem sesyjnym (bez zapisu), aktywna komora renderuje swój własny stan, matkę i oś czasu jak osobny ulik weselny.

### 3. Ustawienia → Trutowiska

- `Views.Settings.elm`: dodać ustawienie „Liczba komór uлика weselnego" (select 1-4, domyślnie 1) w sekcji Trutowiska obok `ulikTypes`.
- Nowy typ uлика w `ulikTypes` lub osobne ustawienie liczby komór domyślnej.

### 4. Tworzenie ulika

- `Views.Modals.elm`: modal tworzenia ulika weselnego z wyborem liczby komór (1-4) lub użycie ustawienia domyślnego.

### 5. Dane i zapisy

- Brak nowych kolekcji Firestore; komory przechowywane jako pola dokumentu ulika lub powiązane dokumenty; zapis przez istniejące ścieżki (`jsCreateUlik`, `UpdateUlikField`).

### 6. i18n i dostępność

- Nowe etykiety PL/EN: „Komora A/B/C/D", „Liczba komór uлика weselnego", zakładki.
- Zakładki z `aria-pressed`/`aria-selected`, cel ≥ 44 px, obsługa klawiatury.

## Strategia weryfikacji

- `make elm_test` dla logiki komór i przełączania zakładek.
- `make e2e_test` dla tworzenia ulika z komorami, przełączania zakładek, niezależnych stanów.
- `make test_openspec` dla walidacji specyfikacji; `make all_test` po implementacji.
