# Proposal: Szybkie notatki dopisują tekst i tagi do niezapisanej notatki (`quick-notes-accumulate`)

## Decisions

1. Szybkie akcje dopisują do istniejącej treści formularza, zachowując obecny format wielowierszowego bloku akcji wymagany przez statystyki miodobrania.
2. Akcje związane z matką (odkłady, zsyaniec, ścinanie mateczników) dodają tag `matka`; miodobranie dodaje `przeglad`. Tagi są deduplikowane.
3. Pogoda dodaje tag `pogoda` (alias angielski `weather`) i aktualizuje istniejącą linię pogodową w szkicu.
4. Szybkie pobranie pyłku pozostaje zapisem rekordu zbioru pyłku; nie jest zwykłą akcją notatkową.

## Why

Obecne „szybkie notatki” (np. „Odkład”, „Bez matki”) zapisują od razu gotową notatkę z jednym tagiem. Przez to nie można łączyć kilku szybkich notatek (np. „Odkład” + „Dodaj pogodę”) w jedną notatkę — każda akcja nadpisuje/zapisuje osobno. Użytkownik chce najpierw zbudować treść notatki (wiele linii) i tagi, a dopiero kliknięciem „Zapisz notatkę” zapisać całość.

## What Changes

- Szybkie notatki przestają zapisywać notatkę natychmiast. Zamiast tego dopisują linię tekstu (i odpowiadający tag) do roboczej, niezapisanej notatki w formularzu.
- „Dodaj pogodę” staje się jedną z szybkich notatek i dopisuje linię `[POGODA] ...` (EN `[WEATHER] ...`) do tej samej roboczej notatki, zamiast aktualizować już zapisaną notatkę w miejscu.
- Mechanizm przypisywania tagów do niezapisanej notatki: przy każdej szybkiej notatce dodawany jest odpowiedni tag do listy tagów roboczych; przy zapisie tagi są zapisywane razem z notatką.
- Zapis następuje dopiero po kliknięciu „Zapisz notatkę”, sumując wszystkie dopisane linie i tagi.

Poza zakresem:
- Zmiany w Firestore, regułach i indeksach.
- Automatyczne zapisywanie w tle.
- Zmiana istniejących zapisanych notatek.

## Capabilities

### New Capabilities

- `quick-notes-accumulate`: szybkie notatki dopisują tekst i tagi do roboczej, niezapisanej notatki zamiast zapisywać osobno.

### Modified Capabilities

- `hive-note-tagging`: tagi mogą być przypisywane do roboczej notatki przed zapisem.
- `weather-context-for-inspections`: „Dodaj pogodę” działa jak szybka notatka dopisująca linię do roboczej notatki.

## Impact

- Pliki: `Views/HiveNotes.elm` / `Update/HiveNotes.elm` (lub odpowiedniki), `Types/Core.elm`, `I18n/*`, testy Elm.
- Brak nowych kolekcji, indeksów ani zmian w `firestore.rules`.
