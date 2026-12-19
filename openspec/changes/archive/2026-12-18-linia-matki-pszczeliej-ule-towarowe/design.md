# Design: Linia matki pszczeliej w ulach towarowych

## Kontekst architektoniczny

- `Types.Hive.Queen` (`frontend/src/Types/Hive.elm`) ma pola `hasOpalit`, `color`, `number` oraz `breedLine : String` (dodane w tej zmianie) i jest częścią rekordu `Hive`.
- `UserSettings.breedLines` (`frontend/src/Types/Core.elm`) oraz `model.breedLines` są już wczytywane z ustawień użytkownika (`UserSettingsReceived`) i używane w modalu ulików weselnych (`UpdateModalBreedLine`, `I18n.Settings.breedLines`).
- Nowy ul towarowy tworzony jest modalem `showNewHiveModal` (`frontend/src/Views/Modals.elm`) i zapisywany przez `SubmitCreateHive` → `jsCreateHive` (`frontend/src/Update/Hive.elm`). Ładunek `jsCreateHive` zawiera teraz `queen.breedLine` (`frontend/src/Ports.elm`, `frontend/src/js/hives.mjs`).
- Edycja pól uła towarowego obsługiwana jest przez `UpdateHiveField` (`frontend/src/Update/Hive.elm`) z case'ami per pole (np. `queen.hasOpalit`, `queen.color`, `queen.number`).
- Karta uła towarowego w pasieczysku renderowana jest w `hiveCardView` (`frontend/src/Views/PasieczyskoTowarowe.elm`), gdzie wyświetlany jest opalitek matki.

## Projektowane rozwiązanie

### 1. Model danych

- `Types.Hive.Queen`: dodać pole `breedLine : String`.
- Dekoder uła (Types.Decoders lub analogiczne miejsce dekodowania `Hive`): pole `breedLine` opcjonalne; brakujące dekoduje się do `""`, bez migracji istniejących dokumentów w Firestore.
- `Types.Core.Model`: stan nowego uła zawiera `newHiveBreedLine : String` (z `__custom__` jako znacznikiem wyboru) oraz `newHiveCustomBreedLine : String` dla wpisanej wartości.

### 2. Komunikaty i handlery

- `Msg`: dodać `UpdateNewHiveBreedLine String` (zmiana selektora, w tym wybór „Własna”) oraz ewentualnie `UpdateNewHiveCustomBreedLine String` (wpis we własnym polu tekstowym).
- `SubmitCreateHive`: dodano `queen = { hasOpalit = False, color = "", number = "", breedLine = <wybrana lub własna linia> }` do ładunku `jsCreateHive` (zaimplementowano w `frontend/src/Ports.elm` i `frontend/src/js/hives.mjs`).
- `UpdateHiveField`: dodać case `"queen.breedLine"` aktualizujący `hive.queen.breedLine`.
- Walidacja: jeśli zaznaczona opcja „Własna” i pole własnej linii jest puste po trimie — błąd walidacji, brak zapisu, komunikat w modalu.

### 3. Widok

- `frontend/src/Views/Modals.elm` (`showNewHiveModal`): po polach ramki dodać sekcję „Linia matki pszczelnej”:
  - `<select>` z opcjami z `model.breedLines` plus opcja specjalna (np. „Własna linia…” / wartość `__custom__`).
  - Gdy wybrana opcja własna: pole tekstowe `input type="text"` z podpowiedzią, wpisywane do stanu własnej linii.
  - Etykieta, `aria-label`, `data-testid`, styl ciemny/jasny zgodnie z resztą modalu.
- `frontend/src/Views/PasieczyskoTowarowe.elm` (`hiveCardView`): obok istniejącego wiersza „Matka: Opalitek ...” dodać wyświetlanie linii matki, np. „Linia: <breedLine>” tylko gdy `breedLine /= ""`, z etykietą PL/EN.
- Etykiety i komunikaty walidacji w `I18n` (PL/EN), np. w `I18n.Modals` lub nowym module `I18n.CommercialHives` — zgodnie z konwencją projektu; `translationValues` uzupełnić o nowe napisy jeśli moduł tego wymaga.

### 4. Dane, uprawnienia i wydajność

- Brak nowych kolekcji, dokumentów, indeksów ani zmian w `firestore.rules`. Pole `queen.breedLine` jest częścią istniejącego dokumentu uła.
- Zapisy tylko przez istniejące ścieżki: `jsCreateHive` przy tworzeniu, `jsUpdateHive` / `UpdateHiveField` przy edycji. Brak zapisów przy samym otwieraniu selektora ani wyborze z listy.
- Brak nowych odczytów: `model.breedLines` już w modelu.

### 5. Przypadki brzegowe i błędy

- Pusta lista `breedLines`: selektor pokazuje pusty placeholder oraz opcję „Własna linia”; nie blokuje tworzenia uła, jeśli użytkownik wpisze własną linię (pusty placeholder też jest dozwolony).
- Własna linia pusta: blokada zapisu z komunikatem błędu.
- Brakujące pole w istniejącym ulu: wyświetlanie pomija linię (napis pusty).
- Zmiana linii na istniejącym ulu przez `UpdateHiveField`: zapis po potwierdzeniu, bez dodatkowego potwierdzenia poza standardowym flow.
- Tryb ciemny i responsywność: zgodne z `Ui.*` i istniejącymi klasami, cel aktywnego obszaru ≥ 44 px, fokus klawiatury.

### 6. Dostępność i i18n

- Nowe etykiety: „Linia matki pszczelnej”, „Wybierz linię…”, „Własna linia”, pole „Wpisz własną linię”, komunikat „Linia matki jest wymagana” — PL/EN.
- `select` z `aria-label`, opcje z `value`, pole tekstowe powiązane z etykietą.
- Obsługa klawiatury (Enter/Space na selektorze, fokus na polu własnym po wyborze opcji własnej).

### 7. Ryzyka i zależności

- Rozwiązane: `Ports.elm` i `js/hives.mjs` przyjmują `queen.breedLine` w ładunku `jsCreateHive`; nowe porty nie były potrzebne.
- Zmiana `Types.Hive.Queen` wymaga aktualizacji wszystkich miejsc konstruujących `Queen` (np. domyślna queen przy tworzeniu uła, dekoder) — kompilator Elm wskaże miejsca.
- Nie koliduje z `polawianie-pylku-ule-towarowe` (pole `pollenTrap` niezależne) ani z zaimplementowanymi zakładkami ustawień pasieczysk.

## Strategia weryfikacji

- `make elm_test` dla walidacji własnej linii (pusta blokuje), wyboru z listy i dekodowania brakującego pola.
- `make e2e_test` dla przepływu: tworzenie uła towarowego z wyborem linii z listy, tworzenie z własną linią, edycja linii na istniejącym ulu, wyświetlanie linii na karcie uła w pasieczysku.
- `make test_openspec` (strict) dla walidacji specyfikacji; `make all_test` po implementacji.
