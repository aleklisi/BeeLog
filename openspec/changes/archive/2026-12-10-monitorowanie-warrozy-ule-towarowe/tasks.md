# Tasks

## 1. Model danych i ustawienia
- [ ] 1.1 Dodać typ `VarroaMethod = TestPudrowy | NaturalnyOsyp` w `Types/Core.elm`.
- [ ] 1.2 Dodać pola `enableVarroaMonitoring : Bool` i `varroaMonitoringMethod : Maybe VarroaMethod` do `UserSettings` w `Types/Core.elm`.
- [ ] 1.3 Dodać pola modelu (`enableVarroaMonitoring`, `varroaMonitoringMethod`, pola formularza: data, liczba pszczół, liczba roztoczy, daty wkladki) w `Model` w `Types/Core.elm`.
- [ ] 1.4 Dodać komunikaty `Msg`: `ToggleEnableVarroaMonitoring`, `SetVarroaMonitoringMethod VarroaMethod`, `UpdateVarroaDate`, `UpdateVarroaBeesAmount`, `UpdateVarroaMitesCount`, `UpdateVarroaBoardInserted`, `UpdateVarroaBoardRemoved`, `SaveVarroaMonitoring`.
- [ ] 1.5 Rozszerzyć `decodeUserSettings` w `Types/Decoders.elm` o nowe pola z wartościami domyślnymi.
- [ ] 1.6 Zaktualizować `index.js`: domyślne wartości i odczyt/zapis `enableVarroaMonitoring`, `varroaMonitoringMethod` w `jsLoadUserSettings` i `jsSaveUserSettings`.
- [ ] 1.7 Zaktualizować `saveSettings` w `Main.elm` o nowe pola portu.
- [ ] 1.8 Dodać obsługę nowych komunikatów `Msg` w `update` w `Main.elm`, w tym budowanie tekstu notatki i wywołanie `jsSaveNote`.
- [ ] 1.9 Ustawić wartości początkowe nowych pol w rekordzie `Model` (inicjalizacja).

## 2. Tłumaczenia (I18n)
- [ ] 2.1 Dodać pola do rekordu `Translations` w `I18n.elm` (etykiety, pomoc, metody, pola formularzy) dla PL i EN.
- [ ] 2.2 Uzupełnić `allTranslationValues` w obu wersjach językowych.

## 3. UI – ustawienia pasieczysk towarowych
- [ ] 3.1 W `Views/Settings.elm`, w sekcji Pasieczyska towarowe, dodać tick „Włącz monitorowanie warrozy”.
- [ ] 3.2 Dodać select wyboru metody monitorowania warrozy, widoczny po włączeniu ticka.

## 4. UI – karta ula towarowego (zakładka monitorowania)
- [ ] 4.1 W `Views/HiveDetail.elm` dodać zakładkę/sekcję „Monitorowanie warrozy” w sekcji Ustawienia, widoczną tylko gdy monitorowanie włączone.
- [ ] 4.2 Formularz testu pudrowego: data, liczba pszczół (select), liczba roztoczy, przycisk Zapisz.
- [ ] 4.3 Formularz naturalnego osypu: data wsadzenia wkladki, data wyjęcia wkladki, liczba roztoczy, przycisk Zapisz.
- [ ] 4.4 Walidacja pól (np. data wyjęcia >= wsadzenia, conajmniej 1 dzień, niepuste wymagane pola).
- [ ] 4.5 Wyświetlanie komunikatu potwierdzenia po zapisie notatki.

## 5. Weryfikacja i dokumentacja
- [ ] 5.1 Skompilować front-end (`elm make` / `make elm_test`) i usunąć błędy kompilacji.
- [ ] 5.2 Uruchomić `make test_openspec` w trybie strict i doprowadzić do stanu zielonego.
- [ ] 5.3 Uzupełnić `CHANGELOG.md` oraz zweryfikować `README.md`.
