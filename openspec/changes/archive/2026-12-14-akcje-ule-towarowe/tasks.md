# Tasks

## 1. Model danych i komunikaty
- [x] 1.1 Dodać typ `HiveAction = OdkladBezMatki | OdkladZMatka | Zsyaniec | ScinanieMatecznikow | Miodobranie` w `Types/Core.elm`.
- [x] 1.2 Dodać stan popupu akcji w `Model` w `Types/Core.elm` (np. `actionPopup : Maybe ( HiveAction, String )` lub osobne pola `showingActionPopup`, `pendingAction`, `frameCountInput`).
- [x] 1.3 Dodać komunikaty `Msg`: `OpenActionPopup HiveAction`, `CloseActionPopup`, `UpdateFrameCount String`, `SaveAction`, `ActionSaved Result`.
- [x] 1.4 Ustawić wartości początkowe nowych pol w rekordzie `Model` (inicjalizacja).
- [x] 1.5 Zaktualizować `index.js`: porty lub stan E2E relacionado z akcjami, jeśli wymagane.

## 2. Tłumaczenia (I18n)
- [x] 2.1 Dodać pola do rekordu `Translations` w `I18n.elm` (etykiety akcji, tytuły popupów, pole ramek, przyciski Zapisz/Anuluj, komunikaty błędów) dla PL i EN.
- [x] 2.2 Uzupełnić `allTranslationValues` w obu wersjach językowych.

## 3. UI – sekcja Akcje i popup
- [x] 3.1 W `Views/HiveDetail.elm` dodać sekcję „Akcje” w karcie ula towarowego, widoczną tylko dla uli towarowych, z pięcioma przyciskami akcji i atrybutami `data-testid`.
- [x] 3.2 Dodać popup modalny (`role="dialog"`) z polem liczby ramek, przyciskami Zapisz/Anuluj, zamknięciem Escape i powrotem fokusu.
- [x] 3.3 Popup wyświetlany tylko dla Odkład bez matki, Odkład z matką i Miodobranie; brak popupu dla Zsyaniec i Ścinanie mateczników.
- [x] 3.4 Obsługa ciemnego motywu, obszaru aktywacji ≥ 44 px i obsługi klawiatury.

## 4. Zapis notatki i walidacja
- [x] 4.1 Dodać obsługę komunikatów `Msg` w `update` w `Main.elm`, w tym budowanie tekstu notatki ze znacznikiem `[BeeLog akcja ula]` i kluczami `[AKCJA]`, `[DATA]`, `[RAMEK]` (gdy dotyczy), `[AUTOR]`.
- [x] 4.2 Wywołać istniejący port `jsSaveNote` z bieżącym użytkownikiem jako autorem po kliknięciu Zapisz.
- [x] 4.3 Walidacja liczby ramek: wymagana, liczba całkowita ≥ 1; komunikat błędu inline i blokada zapisu przy nieprawidłowej wartości.
- [x] 4.4 Każdy zapis to nowa notatka; brak nadpisywania w miejscu; błąd zapisu zachowuje otwarty popup i pokazuje komunikat.

## 5. Weryfikacja i dokumentacja
- [x] 5.1 Skomplikować front-end (`elm make` / `make elm_test`) i usunąć błędy kompilacji.
- [x] 5.2 Dodać testy Elm dla typów akcji, walidacji ramek, formatu notatki i otwarcia/zamknięcia popupu.
- [x] 5.3 Dodać testy E2E dla widoczności sekcji Akcje, popupów z ramkami, braku popupu dla dwóch akcji, zapisu notatki, ciemnego motywu i obsługi klawiatury.
- [x] 5.4 Uruchomić `make test_openspec` w trybie strict i doprowadzić do stanu zielonego.
- [x] 5.5 Uzupełnić `CHANGELOG.md` oraz zweryfikować `README.md`.
