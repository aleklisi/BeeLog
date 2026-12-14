# Design: Progi bezpieczeństwa porażenia warrozą

## Overview
Progi to dane referencyjne, nie pomiary. Trzymamy je w ustawieniach użytkownika (globalnie), edytujemy w istniejącej sekcji „Monitorowanie warrozy” (`Views/Settings.elm`, `SectionMonitorowanieWarrozy`), a wykres (`Varroa/Chart.elm`) rysuje je dla metody bieżącej pasieki. Dzięki temu zmiana metody pasieki automatycznie przełącza zestaw progów bez konwersji jednostek.

## Data model

### Firestore
```text
users/{uid}
  varroaThresholds: {
    version: 1,
    osyp:         { safe: [9 x number], alarm: [9 x number] },
    na100pszczol: { safe: [9 x number], alarm: [9 x number] }
  }
```
- Indeks `0` = marzec, `8` = listopad.
- `version` umożliwi przyszłą migrację; na razie tylko zapis.
- Brak pola / uszkodzona lista / wartość ujemna / `NaN` → wartość domyślna dla danego indeksu. Dekoder nie odrzuca całego rekordu ustawień.
- Bez nowej kolekcji, indeksu i zmian reguł Firestore — dokument użytkownika jest już chroniony regułami.

### Wartości domyślne
| Miesiąc | Osyp safe | Osyp alarm | Pudrowy safe | Pudrowy alarm |
|---------|-----------|------------|--------------|---------------|
| III | 0,5 | 1 | 1 | 1 |
| IV | 0,5 | 1 | 1 | 1 |
| V | 0,5 | 1 | 1 | 1 |
| VI | 2 | 3 | 2 | 3 |
| VII | 2 | 3 | 2 | 3 |
| VIII | 2 | 3 | 2 | 3 |
| IX | 0,5 | 1 | 1 | 2 |
| X | 0,5 | 1 | 1 | 2 |
| XI | 0,5 | 1 | 1 | 2 |

Źródło: wytyczne przekazane przez użytkownika (wczesna wiosna <1% / osyp 0–0,5; pełnia sezonu 2–3% / osyp 2–3; późne lato 2–3% / osyp 2–3; jesień <1% / osyp 0–0,5). Marzec i listopad to ekstrapolacja sąsiednich okresów — do potwierdzenia eksperckiego (patrz `notes_and_questions.md`). Wartości są domyślne i w pełni edytowalne.

### Elm
Nowy moduł `Varroa/Thresholds.elm`:
```elm
type alias Thresholds =
    { osyp : { safe : List Float, alarm : List Float }
    , na100pszczol : { safe : List Float, alarm : List Float }
    }

defaults : Thresholds
levelsFor : String -> Thresholds -> { safe : List Float, alarm : List Float }
monthValue : String -> Int -> String -> Float   -- metoda, poziom, miesiąc 3..11
decode : Decode.Value -> Thresholds             -- tolerancyjny, per pole
encode : Thresholds -> Encode.Value
parseDraft : String -> Result String Float      -- kropka/przecinek, nieujemne
validate : Thresholds -> Result (List String) Thresholds
```
`Types/Core.elm`: nowe pola modelu:
- `varroaThresholds : Varroa.Thresholds.Thresholds`
- `varroaThresholdDraft : List Varroa.Thresholds.DraftRow`
- `varroaThresholdError : Maybe String`
- `varroaThresholdNotice : Maybe String`

`DraftRow = { month : Int, osypSafe : String, osypAlarm : String, powderSafe : String, powderAlarm : String }` (teksty, żeby nie tracić wpisywanego przecinka).

Nowe komunikaty: `UpdateVarroaThresholdDraft Int String String String` (miesiąc, metoda, poziom, tekst), `SaveVarroaThresholds`, `RestoreDefaultVarroaThresholds`.

`ModelSync.saveSettings` i port `jsSaveUserSettings` dostają pole `varroaThresholds` (nested record z czterema listami); `userSettingsReceived` zwraca ten sam kształt, a `Types/Decoders.elm` dekoduje go tolerancyjnie przez `Varroa.Thresholds.decode`. Draft jest inicjalizowany przy `UserSettingsReceived` i po zapisie.

## Settings UI
- Blok renderowany w `Views/Settings.elm` w istniejącej sekcji `SectionMonitorowanieWarrozy`, pod przełącznikiem.
- Dwie niezależnie zwijane tabele (osyp, test pudrowy), domyślnie zwinięte; stan rozwinięcia trzymany w modelu jako lista kluczy metod (`varroaThresholdTablesExpanded : List String`) i resetowany przy ponownym wejściu do Ustawień.
- Każda tabela ma nagłówek-przycisk z nazwą metody i jednostką oraz trzy kolumny: „Miesiąc”, „Poziom bezpieczny”, „Poziom alarmowy”; dziewięć wierszy III–XI.
- Pola `type="text" inputmode="decimal"` (nie `number`, żeby akceptować przecinek i nie blokować walidacji przeglądarki); walidacja w Elm.
- Przyciski: „Zapisz progi” (walidacja + jeden `saveSettings`), „Przywróć domyślne” (tylko szkic). Potwierdzenie „Zapisano progi.” przy sukcesie.
- Pola `disabled`, gdy `not model.enableVarroaMonitoring` albo `not model.enablePasieczyskaTowarowe`; pomoc „Włącz monitorowanie warrozy, aby edytować progi.”
- `data-testid`: `varroa-thresholds-editor`, `varroa-thresholds-toggle-osyp`, `varroa-thresholds-toggle-pudrowy`, `varroa-threshold-input-{osyp|pudrowy}-{safe|alarm}-{3..11}`, `varroa-thresholds-save`, `varroa-thresholds-reset`, `varroa-thresholds-error`, `varroa-thresholds-saved`.
- Responsywność: tabele w kontenerze `overflow-x: auto` z `min-width` tylko na tabeli (strona bez przewijania); na 375 px dopuszczalne przewijanie samej tabeli.
- Dark mode: tła nagłówków i wierszy oraz obramowania jak istniejące listy ustawień (`#2d2d2d` / `#f8f9fa`).

## Chart rendering
`Views/PasieczyskoTowarowe.elm` przekazuje do `ChartModel`: `method` (z `varroaMonitoringMethod` pasieki) oraz `thresholds` (z modelu). `unit` pozostaje bez zmian.

### Curve geometry
Dla każdego roku w zakresie osi X budujemy linię łamaną z punktami-kotwicami (dzień, wartość):
- 1 stycznia → wartość marcowa,
- 1 marca → wartość marcowa,
- 1 kwietnia → wartość kwietniowa,
- …,
- 1 listopada → wartość listopadowa,
- 31 grudnia → wartość listopadowa.

Odcinki między kotwicami są interpolowane liniowo (odcinek marca łączy wartość marcową z kwietniową itd.). Na granicy lat linia przeskakuje z wartości listopadowej starego roku do marcowej nowego roku. Punkty są przycinane do `[xMin, xMax]`; poza zakresem X nic nie rysujemy. Wartości progów nie są zaokrąglane do liczb całkowitych — jednostka wynika z metody.

### Zones
Trzy ścieżki (polygony) przycięte istniejącym `clipPath varroa-clip`, których granice to te same linie łamane co progi:
- jasnozielona: od dołu wykresu do linii `safe`;
- żółta: między linią `safe` i `alarm` (pomijana, gdy `safe == alarm` w danym miesiącu, czyli linie się pokrywają);
- czerwona: od linii `alarm` do góry wykresu.
Tylko w widocznym zakresie X. Kolory: jasnozielony `#bbf7d0`, żółty `#fde68a`, czerwony `#fecaca` z alfą 0,35 w trybie jasnym; w trybie ciemnym odpowiednio `#14532d`, `#78350f`, `#7f1d1d` z alfą 0,35. Linie: bezpieczeństwo `#16a34a`, alarm `#dc2626` (w trybie ciemnym `#4ade80` i `#f87171`).

### Y axis
`yMax = niceCeil(max(najwyższy pomiar, najwyższy widoczny alarm))`. Gdy w widocznym zakresie nie ma sezonu, `yMax` liczone wyłącznie z pomiarów (zachowanie bez zmian).

### Legend and description
- `varroa-line-legend` dostaje wpisy: `varroa-legend-threshold-safe` (zielona próbka linii), `varroa-legend-threshold-alarm` (czerwona próbka linii) oraz `varroa-legend-zone-safe`, `varroa-legend-zone-warning`, `varroa-legend-zone-danger` (próbki kolorów stref z podpisami „Strefa bezpieczna”, „Strefa ostrzegawcza”, „Strefa ryzyka”).
- Opis `varroa-chart-description` dostaje zdanie o progach z Ustawień (wspólne dla pasieczysk) i interpolacji między miesiącami.
- Progi nie trafiają do `series`, `hiddenDataTable`, trendów, `ignoredCount` ani legendy uli.

## Edge cases
- `safe > alarm` w zapisanych danych: dekoder przyjmuje wartości, ale wykres traktuje `alarm` jako górną granicę strefy żółtej, a `safe` jako początek; przy takim stanie rysuje strefę czerwoną od `alarm` (nie crashuje). UI nie pozwala zapisać takiego stanu.
- Wartości ujemne z Firestore → domyślne.
- Zakres X bez żadnego pełnego miesiąca (np. jeden dzień) → linia i strefy są przycinane do widocznego fragmentu; brak danych → stan pusty bez legendy progów.
- Brak pomiarów → istniejący stan pusty; progi nie są rysowane (brak osi).
- Zmiana metody pasieki → natychmiastowa zmiana zestawu progów na wykresie; szkic w Ustawieniach bez zmian.
- 375 px, tryb ciemny, język EN — patrz delta `settings-and-user`.

## Testing
- Elm (`Varroa.ThresholdsTest`): domyślne wartości i długości list, dekodowanie uszkodzonych danych, parsowanie przecinka/kropki, walidacja `safe <= alarm`, zakresy, `monthValue`, generowanie linii łamanej (kotwice miesięcy, interpolacja, przedłużenia styczeń–marzec i listopad–grudzień, przejście granicy roku, przycinanie do zakresu).
- Elm (rozszerzenie `VarroaTest`): `yMax` uwzględnia alarm; progi nie zmieniają serii/trendów/`ignoredCount`; legenda progów i stref obecna przy danych, ukryta w stanie pustym.
- E2E (`e2e/views/settings/varroa-thresholds.spec.js`): zwijane tabele, wartości domyślne, edycja i zapis, przeładowanie, walidacja (puste, tekst, zakres, `safe > alarm`), „Przywróć domyślne”, blokada przy wyłączonym monitorowaniu, PL/EN, 375 px.
- E2E (`e2e/views/commercial/varroa.spec.js`): linie i strefy dla metody pasieki, interpolacja między miesiącami, przełączenie metody pasieki, oś Y obejmuje alarm, wpisy legendy linii i stref oraz opisu.
- `make test_openspec` w trybie strict.

## Out of scope
- Progi per pasieka (możliwe rozszerzenie modelu w przyszłości).
- Automatyczne zalecenia leczenia, powiadomienia i wpisy To-Do na podstawie przekroczenia progu.
- Konwersja jednostek między metodami.
- Edycja progów z karty ula lub z podwidoku wykresu.
- Migracja zapisanych ustawień (domyślne wartości są liczone w locie).
