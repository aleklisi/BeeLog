# Design: Moduł karmienia i zimowli (`feeding-and-wintering`)

## Data Format (Structured Hive Notes)

Analogicznie do `[BeeLog akcja ula]` (miodobranie) i `[BeeLog leczenie v1]` (zwalczanie warrozy), każdy wpis jest zapisywany jako standardowa notatka ula w istniejącej kolekcji notatek:

### Wpis karmienia
```text
[BeeLog karmienie v1]
[DATA] 2026-09-10
[TYP] Syrop 3:2
[ILOSC] 5
[JEDNOSTKA] l
[SEZON] 2026
[UWAGI] Karmienie jesienne
```
- Tag notatki: `karmienie` (istniejący tag w `hive-note-tagging`).
- Walidacja formularza: niepusta data `YYYY-MM-DD`, typ z listy, `ilosc > 0`, jednostka `l` albo `kg`.

### Wpis zimowli
```text
[BeeLog zimowla v1]
[DATA] 2026-03-18
[SEZON] 2025/2026
[STATUS] przezimowala
[SILA] 4
[OBLOT] 2026-03-15
[PRZYCZYNA]
[UWAGI] Łagodny start wiosenny
```
- Dozwolone wartości `[STATUS]`: `przygotowanie`, `obserwowana`, `przezimowala`, `strata_zimowa`.
- `[SILA]` opcjonalne (`1`–`5`).
- `[PRZYCZYNA]` opcjonalne (np. `głód`, `warroza`, `brak matki`, `osłabienie`, `inne`).

## Pure Elm Modules

- `frontend/src/Feeding/Record.elm`:
  - `parseFeedingNote : String -> Maybe FeedingRecord`
  - `parseWinteringNote : String -> Maybe WinteringRecord`
  - `formatFeedingNote : FeedingRecord -> String`
  - `formatWinteringNote : WinteringRecord -> String`
  - `aggregateByHive : DateRange -> List ( HiveId, List FeedingRecord ) -> List HiveFeedingSummary` (osobno `totalLiters : Float`, `totalKg : Float`, `count : Int`)
  - `winteringStats : String -> List ( HiveId, List WinteringRecord ) -> WinteringSummary` (bierze najnowszy wpis per ul w danym sezonie; liczy `survived`, `lost`, `lossPercent`, `totalEvaluated`).
- Brak nowych portów Firestore do zapisu — używamy istniejącej ścieżki zapisu notatki ula.
- Na poziomie pasieki wykorzystujemy istniejący mechanizm wczytywania notatek dla uli pasieki (jak w zakładce „Zbiór” / „Monitorowanie warrozy”).

## UI Integration

- **Karta ula towarowego (`Views/HiveDetail.elm`):**
  - Nowa zakładka `Karmienie i zimowla` (PL) / `Feeding & wintering` (EN) z dwoma czytelnymi sekcjami: „Karmienie” i „Zimowla”.
  - Po zapisaniu `strata_zimowa` wyświetlamy krótką podpowiedź z przyciskiem „Oznacz ul jako nieaktywny” (który używa istniejącej logiki `isActive = false`, nigdy bez zgody użytkownika).
- **Widok pasieki towarowej (`Views/PasieczyskoTowarowe.elm`):**
  - Nowa zakładka lub podwidok `Karmienie i zimowla` (tylko do odczytu): filtr sezonu/zakresu dat, wykres słupkowy SVG lub tabela per ul, karty statystyk zimowli (`Przezimowało`, `Straty`, `% strat`), przycisk eksportu CSV.
- **Dostępność i motywy:** komponenty z `Ui.Components`, pełne wsparcie `dark:`, cele dotykowe ≥ 44 px.

## Performance & Cost

- Zapis: 1 standardowy zapis dokumentu notatki (zero dodatkowych operacji).
- Odczyt: w karcie ula wykorzystuje już załadowane notatki ula (0 dodatkowych odczytów). W podwidoku pasieki wczytywane są notatki tylko po wejściu w zakładkę (leniwe ładowanie jak dla zbioru miodu).

## Testing Strategy

- **Elm (`make elm_test`):** round-trip parser/formatter dla obu typów notatek, ignorowanie luźnych notatek z tagiem `Karmienie`, agregacja osobno `l` i `kg`, obsługa pustych danych i dzielenia przez 0 w `% strat`, walidacja `ilosc <= 0`.
- **E2E (`make e2e_test`):** dodanie karmienia i statusu zimowli w karcie ula, widoczność w notatkach z tagiem `Karmienie`, podsumowanie i % strat na poziomie pasieki, przełączanie PL/EN.
