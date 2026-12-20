# Tasks — dezaktywacja ula w ustawieniach

## 1. Model i typy

- [ ] 1.1 Dodać pole `isActive : Bool` do aliasu `Hive` w `frontend/src/Types/Hive.elm`; zweryfikować kompilację Elm
- [ ] 1.2 Zapewnić domyślną wartość `true` przy dekodowaniu hive z Firestore (brak pola = aktywny); zweryfikować testy dekoderów jeśli istnieją

## 2. Zapisy (JS + Elm)

- [ ] 2.1 Dodać `isActive: true` w obiekcie nowego ula w `jsCreateHive` w `frontend/src/js/hives.mjs` (obie ścieżki: E2E i Firestore); `node --check`
- [ ] 2.2 Obsłużyć pole `isActive` w `jsUpdateHive` w `frontend/src/js/hives.mjs` (parsowanie boolean jak `hasSuper`/`varroaMonitoringEnabled`); `node --check`
- [ ] 2.3 Dodać obsługę `isActive` w E2E state w `hives.mjs` (mapowanie pól przy aktualizacji); zweryfikować

## 3. Todo — pomijanie nieaktywnych uli

- [ ] 3.1 W `Todo.HiveRules.hiveRules` dodać na wejściu warunek `if not hive.isActive then []`; zweryfikować kompilację
- [ ] 3.2 Dodać testy Elm: nieaktywny ul nie generuje pozycji todo (brak matki, inspekcja, ramka pracy, pyłek, paski, notatka todo); aktywny ul generuje jak dotychczas; `make elm_test`

## 4. Widok listy uli — szara karta

- [ ] 4.1 W `hiveCardView` w `frontend/src/Views/PasieczyskoTowarowe.elm` dodać wizualne poszarzenie (np. `opacity-60` / jaśniejszy tekst) gdy `not hive.isActive`, przy zachowaniu `onClick` i nawigacji do karty ula
- [ ] 4.2 Zweryfikować_renderowanie w obu motywach (jasny/ciemny)

## 5. Ustawienia pasieczyska — przełącznik aktywności

- [ ] 5.1 W `apiarySettingsView` w `frontend/src/Views/PasieczyskoTowarowe.elm` dodać na końcu listę uli pasieki z przełącznikiem „Aktywny” przy każdym (checkbox + etykieta), jak inne przełączniki modułów w tej sekcji
- [ ] 5.2 Przełącznik wywołuje `UpdateHiveField apiaryId hiveId "isActive" "true"/"false"`; zapis przez istniejący port
- [ ] 5.3 Zablokować nawigację ani ukrywać kartę — ul nieaktywny nadal klikalny i dostępny do wejścia

## 6. Karta ula — opcjonalnie przełącznik w zakładce Ustawienia

- [ ] 6.1 W `settingsView` w `frontend/src/Views/HiveDetail.elm` (zakładka Ustawienia karty ula) dodać przełącznik „Aktywny” dla spójności z ustawieniami pasieczyska (opcjonalne)

## 7. i18n

- [ ] 7.1 Dodać klucze tłumaczeń PL/EN w `frontend/src/I18n/CommercialHives.elm`: etykieta przełącznika „Aktywny”, opis, ewentualnie komunikat o nieaktywnym ulu

## 8. Testy

- [ ] 8.1 Testy Elm: model `isActive`, todo pomija nieaktywne ule, ustawienia pasieczyska renderują przełączniki; `make elm_test`
- [ ] 8.2 Testy E2E w `e2e/views/commercial/`: przełącznik aktywności w ustawieniach pasieczyska, ul poszara na liście, brak todo dla nieaktywnego, ponowne aktywowanie; `make e2e_test`

## 9. Dokumentacja i finalizacja

- [ ] 9.1 Zaktualizować `CHANGELOG.md` z wpisem o tej funkcji
- [ ] 9.2 Zaktualizować `SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md` (kolejka lokalna, nie commitowana)
- [ ] 9.3 Uruchomić pełny zestaw testów: `make all_test` i zweryfikować wszystkie przechodzą
- [ ] 9.4 Uruchomić `openspec validate --all --strict` i zweryfikować specy

## Workflow follow-up

- Po implementacji: `openspec archive "dezaktywacja-ula-w-ustawieniach"`
- Ewentualnie: `openspec sync --change "dezaktywacja-ula-w-ustawieniach"` jeśli delta spec ma trafić do głównego specu
