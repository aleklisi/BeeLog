# Projekt techniczny: Poławianie pyłku w ulu towarowym

## Architektura i model danych

### 1. Ustawienia pasieki towarowej (`Apiary`) i ula (`Hive`)
- **`Apiary`** (`Types/Core.elm`, `Types/Decoders.elm`, `Ports.elm` -> `jsUpdateApiary`, `frontend/src/js/apiaries.mjs`):
  - `pollenBottomTrapIntervalDays : Int` (domyślnie `2`, walidacja `>= 1`)
  - `pollenTopTrapIntervalDays : Int` (domyślnie `7`, walidacja `>= 1`)
  - Brak migracji Firestore: brakujące pola w istniejących dokumentach dekodują się do `2` i `7`.
  - Pola edytowalne w `Views/Modals.elm` (`showEditApiaryModal`, gdy `apiary.apiaryType /= "trutowisko"`).
- **`Hive`** (`Types/Hive.elm`, `Types/Decoders.elm`, `Update/Hive.elm`, `frontend/src/js/hives.mjs`):
  - `pollenTrapSince : String` (domyślnie `""` dla starszych uli; przy zmianie `pollenTrap` na `"powałkowy"` lub `"dennicowy"` ustawiane na `model.currentDate`, przy zmianie na `"brak"` czyszczone do `""`).
  - Opcjonalnie dla wydajności alertów na liście uli pasieki: cache daty ostatniego pobrania pyłku na ulu lub dedykowany odczyt `pollenCollection == true` przy wejściu do pasieki towarowej (analogicznie do ładowania warrozy/notatek).

### 2. Notatki poławiania pyłku i tag `pylek`
- **`Notes/Tags.elm`**:
  - Dodanie klucza `"pylek"` (7. tag predefiniowany, `maxNoteTags = 7`), aliasy `["pylek", "pyłek", "pollen"]`, klasa `.note-tag-pylek` (fioletowy w trybie jasnym i ciemnym) w `frontend/src/styles.css`.
- **Format notatki**:
  - Marker pierwszej linii: `[BeeLog pylek v1]`
  - Klucze: `[DATA] Data pobrania: YYYY-MM-DD`, `[ILOSC] Szacowana ilość: <liczba> g`, `[AUTOR] Autor: <email>`.
  - Pole pomocnicze na dokumencie notatki w `hives/{hiveId}/notes`: `pollenCollection: true` (w Firestore i w trybie E2E), automatycznie przypięty tag `["pylek"]`.
  - Szybka akcja „Pobrano pyłek” (widoczna w „Szybkiej notatce” gdy `hive.pollenTrap /= "brak"`) zapisuje ten sam format z `model.currentDate` i ilością `100` g.

### 3. Zakładka „Poławianie pyłku” w karcie ula (`PollenTab`)
- Zastępuje `pollenPlaceholderView` w `Views/HiveDetail.elm`:
  - Formularz: data pobrania (`type="date"`, domyślnie `model.currentDate`, nie późniejsza niż `currentDate`), szacowana ilość w gramach (liczba nieujemna `>= 0`, akceptująca `.` i `,`), przycisk zapisu.
  - Pod formularzem odfiltrowana lista notatek poławiania pyłku (`pollenCollection == true` lub marker `[BeeLog pylek v1]`), ze stanami ładowania, błędu z ponowieniem i stanu pustego (spójnie z `commercial-hive-detail-tabs`).

### 4. Alert `(!)` i reguły To-Do
- Czysta funkcja obliczająca zaległość opróżnienia poławiacza na podstawie: `hive.pollenTrap`, `hive.pollenTrapSince`, interwału z `Apiary` (`2` / `7`), `currentDate` oraz najnowszej daty pobrania pyłku dla ula (z notatek `pollenCollection` / `[BeeLog pylek v1]`).
- Wyświetlanie w `Views/PasieczyskoTowarowe.elm` na karcie ula (`data-testid="commercial-hive-pollen-alert"`) oraz jako reguła w `Todo/HiveRules.elm` (`TodoView`).

### 5. Podwidok „Poławianie pyłku” i wykres pasieki
- `CHSubViewPollen` w `CommercialHiveSubView` (`Types/Core.elm`), przycisk zakładki obok „Monitorowanie warrozy” w `Views/PasieczyskoTowarowe.elm`.
- Moduł wykresu SVG (`Pollen/Chart.elm`):
  - Oś X: daty pobrań; Oś Y: masa pobranego pyłku w gramach (`g`).
  - Serie per ul (stały kolor przypisany do ula) z agregacją lub punktami dla kolejnych dat.
  - Kontrolki: selektor `<select>` („Wszystkie ule” / konkretny ul), pola dat „Od” i „Do”, przycisk „Wyczyść”, przycisk „Cały sezon” ustawiający `YYYY-03-01` .. `YYYY-09-30` bieżącego roku (`model.currentDate`).
