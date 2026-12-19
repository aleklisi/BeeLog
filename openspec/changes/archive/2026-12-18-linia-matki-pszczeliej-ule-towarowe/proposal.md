# Proposal: Linia matki pszczeliej w ulach towarowych (z listy ustawień lub własna)

## Why

W ulach towarowych (pasieczyskach towarowych) karta ula wyświetla obecnie tylko informację o opalitku matki (`hasOpalit`, kolor, numer). Nie ma możliwości przypisania do ula rasy/linii matki pszczelnej, która jest już konfigurowana w Ustawieniach jako `breedLines` (używana dotychczas wyłącznie przy obsłudze ulików weselnych w trutowiskach). Hodowcy pasieczysk towarowych potrzebują oznaczać, z której linii pochodzi matka danego ula towarowego, bezpośrednio przy tworzeniu i edycji ula, z możliwością wyboru z listy skonfigurowanych linii albo wpisania własnej wartości.

## What Changes

- W widoku pasieki towarowej (`frontend/src/Views/PasieczyskoTowarowe.elm`) dodać do karty ula towarowego informację o linii matki pszczelnej (obok istniejącego opalitka), pobieraną z nowego pola `queen.breedLine` w `Types.Hive.Queen`.
- W modalu tworzenia nowego ula towarowego (`frontend/src/Views/Modals.elm`, `showNewHiveModal`) dodać selektor linii matki: rozwijana lista z wartościami z `model.breedLines` (konfigurowane w Ustawieniach → Trutowiska → Rasy i linie matek pszczelich) plus opcja „Własna linia”, po wybraniu której pojawia się pole tekstowe do wpisania dowolnej linii. Wartość trafia do nowego pola `queen.breedLine` przy tworzeniu ula (`SubmitCreateHive` / `jsCreateHive`).
- W edycji pola ula towarowego (`UpdateHiveField`) dodać obsługę pola `queen.breedLine` umożliwiającą zmianę linii matki na już istniejącym ulu.
- Model danych: rozszerzyć `Types.Hive.Queen` o pole `breedLine : String` (dekodowanie brakującego pola w istniejących dokumentach do napisu pustego, bez migracji).
- Brak nowych kolekcji, indeksów ani zmian w `firestore.rules`; `breedLines` już istnieje w `UserSettings`/`Model` i jest wczytywane z ustawień użytkownika.
- Etykiety PL/EN dla nowego pola i selektora w `I18n` (np. `I18n.HiveDetail` lub `I18n.Modals`), obsługa trybu ciemnego i dostępności zgodnie z konwencją projektu.
- Testy: Elm i E2E dla wyboru z listy, wpisania własnej linii, walidacji (pusta własna linia blokuje zapis) oraz wyświetlania linii na karcie ula.

## Capabilities

### New Capabilities
- `linia-matki-pszczeliej-ule-towarowe`: wybór linii matki pszczelnej w ulach towarowych z listy skonfigurowanych w ustawieniach (`breedLines`) lub wpisanie własnej wartości, z zapisem w polu `queen.breedLine` i wyświetlaniem na karcie uła towarowego.

### Modified Capabilities
- `Types.Hive.Queen`: nowe pole `breedLine`.
- `SubmitCreateHive` / `jsCreateHive` oraz `UpdateHiveField`: obsługa nowego pola przy tworzeniu i edycji ula towarowego.

## Impact

- `frontend/src/Types/Hive.elm`: `Queen` z nowym polem `breedLine`.
- `frontend/src/Types/Core.elm`: `Msg` — nowe przejścia (`UpdateNewHiveBreedLine`, `UpdateNewHiveCustomBreedLine`, ewentualnie flaga własnej linii w nowym ulu).
- `frontend/src/Views/Modals.elm`: selektor linii matki w modalu nowego uła towarowego.
- `frontend/src/Views/PasieczyskoTowarowe.elm`: wyświetlanie linii matki w karcie uła towarowego.
- `frontend/src/Update/Hive.elm`: `SubmitCreateHive` (nowe pole w ładunku `jsCreateHive`) i `UpdateHiveField` (`queen.breedLine`).
- `frontend/src/js/...` (porty/dekodery) jeśli `jsCreateHive` wymaga nowego pola w kodzie JS — zweryfikować przy implementacji.
- i18n moduły dla nowych etykiet w PL/EN.
- Testy: Elm i E2E.

## Decisions

1. **Źródło linii (1A):** lista linii pochodzi z istniejącego ustawienia `breedLines` (konfigurowanego w Ustawieniach → Trutowiska), współdzielonego z ulikami weselnymi; nie tworzona osobna lista dla pasieczysk towarowych.
2. **Własna wartość (2A):** selektor zawiera opcję „Własna linia”; po jej wybraniu pojawia się pole tekstowe. Puste pole własnej linii blokuje zapis z komunikatem walidacji.
3. **Pole danych (3A):** nowy atrybut `queen.breedLine : String` w dokumencie uła towarowego; brak w danych dekoduje się do napisu pustego, bez migracji istniejących dokumentów.
4. **Miejsce w UI (4A):** selektor w modalu tworzenia uła towarowego; wyświetlanie linii w karcie uła w pasieczysku towarowym obok opalitka; edycja linii przez istniejący mechanizm `UpdateHiveField` na karcie uła.
5. **Zapisy (5A):** użycie istniejącej ścieżki `jsCreateHive` przy tworzeniu i `jsUpdateHive` / `UpdateHiveField` przy edycji; bez nowych portów, kolekcji ani reguł Firestore.
6. **i18n (6A):** nowe etykiety „Linia matki pszczelnej”, „Wybierz linię…”, „Własna linia” i komunikaty walidacji w PL/EN.

## Notes

Grill me — przegląd wykonany 2026-12-18; decyzje 1–6 potwierdzone i zaimplementowane, brak pytań blokujących. `#TO_REVIEW` zdjęty ze `spec.md`, `make test_openspec` (strict) przechodzi. Zmiana nie koliduje z istniejącym specem `polawianie-pylku-ule-towarowe` ani z zaimplementowanymi zakładkami ustawień pasieczysk.
