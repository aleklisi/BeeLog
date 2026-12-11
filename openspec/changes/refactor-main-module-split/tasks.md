# Tasks

## Faza 0: Porty do osobnego modułu

- [ ] 0.1 Utworzyć `frontend/src/Ports.elm` (`port module Ports exposing (..)`) i przenieść wszystkie deklaracje portów OUT (`js*`) oraz IN (`*Received`/`*Changed`/`authStateChanged` itd.) z `Main.elm` bez zmiany nazw, typów i payloadów; w `Main.elm` usunąć deklaracje i dodać `import Ports exposing (..)`. Nie modyfikować `frontend/src/index.js`. Zweryfikować: `make elm_test && make e2e_test && make build`.
- [ ] 0.2 Sprawdzić, czy żaden moduł poza `Main` nie importuje `Ports` w sposób tworzący cykl (docelowo: tylko `Main` przed fazą 2). Zweryfikować kompilacją `make elm_test`.

## Faza 1: Widoki z Main do Views/*

- [ ] 1.1 Utworzyć `Views/Header.elm` (`headerView`) i `Views/Notifications.elm` (`notificationsView`) z sygnaturami `Translations -> Model -> Html Msg`; usunąć definicje z `Main.elm`. Zweryfikować `make elm_test && make e2e_test` (nawigacja, powiadomienia błędów/sukcesu).
- [ ] 1.2 Utworzyć `Views/Login.elm` (`loginView`), `Views/PrivacyPolicy.elm` (`privacyPolicyView`), `Views/ConsentBanner.elm` (`consentBannerView`); `Main.view` deleguje do nich. Zweryfikować E2E logowania, polityki prywatności i zgód (`make e2e_test`).
- [ ] 1.3 Utworzyć `Views/PublicProfile.elm` (`publicProfileView`), `Views/PublicDirectory.elm` (`publicDirectoryView`), `Views/PublicHeader.elm` (`publicHeaderView`); `Main.view` deleguje do nich. Zweryfikować E2E publicznych tras i katalogu.
- [ ] 1.4 Utworzyć `Views/Modals.elm` (`modalsView`) z wszystkimi modalami z `Main.elm` (nowa/edytuj/usuń pasieka, nowy ul, nowy ulik, rename/delete/move ul/ulik, modal ulika weselnego); jeśli przekroczy 700 linii, podzielić na `Views/Modals/ApiaryModals.elm`, `HiveModals.elm`, `UlikModals.elm`. Zweryfikować E2E tworzenia/edycji/usuwania encji i modalu ulika.
- [ ] 1.5 Uprościć `view` w `Main.elm` do dyspozytora po `authState`/`viewState` delegującego do `Views/*` (kolejność: header, notifications, widok bieżący, baner zgody, modale — jak przed refaktorem). Zweryfikować `make elm_test && make e2e_test` oraz ręcznie landing/login/listę pasiek.

## Faza 2: Helpery czyste i podfunkcje modelu

- [ ] 2.1 Utworzyć `frontend/src/Navigation.elm` (`viewSectionInfo`, `maxNavigationHistory`, `NavigationHistoryMode`, `isRecordableView`, `recordHistory`, `applyNavigation`) i `frontend/src/Analytics.elm` (`trackSectionViewCmd`, `trackFeatureUsedCmd`, `analyticsUserPropertiesCmd`); usunąć definicje z `Main.elm`, zaktualizować wywołania we wrapperze `update`. Zweryfikować `NavigationTest` przez `make elm_test` i E2E nawigacji.
- [ ] 2.2 Utworzyć `frontend/src/ModelSync.elm` (`isPublicView`, `savePublicProfile`, `syncApiaryContents`, `refreshTodo`, `applyUlikStateDelta`, `evaluateModelUliki`, `openApiaryDeepLink`, `saveSettings`); helpery formularzy queen (`queenFormValue`, `clearQueenResourceForm`, `queenResourceFields`) przenieść do `Update.QueenRearing` albo `QueenRearing/Forms.elm` w fazie 3 — nie zostawiać ich w `Main`. Zweryfikować `make elm_test && make e2e_test`.
- [ ] 2.3 Utworzyć `frontend/src/Hive/Korpus.elm` (operacje korpusów: `addKorpusAbove/Below/Between`, `createKorpus`, `insertKorpusBefore/After`, `moveKorpusBefore/After`, `deleteKorpus`, `toggleKorpusQueen/Excluder/Foil/Entrance`, `updateKorpusyForHive`) i `frontend/src/Hive/Snapshot.elm` (`hiveSnapshotText`, `snapshotKorpusText`, `ulikSnapshotText`, `encodeUlikFields`, `encodeUlikHistoryEntry`); zaktualizować importy w `ApiaryTest.elm`. Zweryfikować `make elm_test` (w szczególności `ApiaryTest`, `WorkFrameTest`).
- [ ] 2.4 Utworzyć `frontend/src/Ordering.elm` (`OrderDrop`, `reorderDraggedItem`, `findIndex`, `moveById`, `splitBeforeId`, `replaceVisibleItems`, `normalizeOrder`, `isUlikVisible`, `isApiaryVisible`); przenieść `decodeOrderCollection`/`decodeOrderDrop` do `Types/Decoders.elm`, a `periodFromString` do istniejącego `Performance.elm`; zaktualizować importy w `OrderTest.elm`. Zweryfikować `make elm_test` i E2E przeciągania/kolejności.
- [ ] 2.5 Zawęzić `Main exposing` docelowo do `(Flags, init, main, update)` po zakończeniu fazy 3 (w fazie 2 tylko importy testów na nowe moduły). Zweryfikować kompilacją i `make elm_test`.

## Faza 3: Handlery update per domena

- [ ] 3.1 Wprowadzić w `Main.elm` router `updateModel` próbujący kolejno handlery `Maybe` z jawnym fallbackiem `(model, Cmd.none)`; przenieść najpierw najmniejsze domeny: `Update/System.elm` (performance, `CopyText`) i `Update/Trello.elm`. Po każdej domenie: `make elm_test && make e2e_test`.
- [ ] 3.2 Przenieść `Update/Public.elm` (trasy publiczne, profil publiczny, katalog, mapy lokacji) i `Update/Auth.elm` (wylogowanie, zgody, polityka prywatności, usuwanie konta). Zweryfikować E2E publicznych tras, prywatności/zgód i usuwania konta.
- [ ] 3.3 Przenieść `Update/Settings.elm` (tryb ciemny, język, przełączniki modułów, sekcje ustawień, listy typów/ras i limity) oraz `Update/Data.elm` (`AuthStateUpdated`, ładowania i dekodowania danych, `HashChanged`, błędy/komunikaty). Zweryfikować E2E ustawień i synchronizacji danych.
- [ ] 3.4 Przenieść `Update/Apiary.elm` (nawigacja do pasiek, CRUD pasieki, modal pasieki, NFC pasieki, filtr pasiek) i `Update/Hive.elm` (tworzenie ula, `UpdateHiveField`, rename/delete ula, pułapka pyłkowa, snapshot ula). Zweryfikować E2E pasiek i uli towarowych.
- [ ] 3.5 Przenieść `Update/Korpus.elm` (korpusy i kolejność/przeciąganie) korzystając z `Hive.Korpus` i `Ordering`. Zweryfikować E2E korpusów, kolejności i przeciągania.
- [ ] 3.6 Przenieść `Update/Notes.elm` (notatki, mowa, tagi, ramka pracy). Zweryfikować E2E notatek, tagowania i ramki pracy.
- [ ] 3.7 Przenieść `Update/Ulik.elm` (tworzenie ulika, `UpdateUlikField`, modal ulika, zapotrzebowanie na matki, tranzycje stanu, rename/delete/move ulika, filtry ulików). Zweryfikować E2E ulików weselnych i zapotrzebowania.
- [ ] 3.8 Przenieść `Update/QueenRearing.elm` (zasoby, batche, combine, filtry, kalendarz, dostępność, eksporty) wraz z helperami formularzy; jeśli przekroczy 700 linii, wydzielić `QueenRearing/Forms.elm` i/lub `Update/QueenRearingFilters.elm`. Zweryfikować `make elm_test` (`QueenRearingTest`, `QueenRearingCsvTest`) i E2E hodowli matek.
- [ ] 3.9 Zweryfikować mapę komunikatów: każdy konstruktor `Msg` obsługiwany przez dokładnie jedną domenę (przegląd listy z `design.md` wobec `case msg` po refaktorze); usunąć martwe importy z `Main.elm`. Zweryfikować `wc -l frontend/src/Main.elm` < 1500 i `make elm_test && make e2e_test && make build`.

## Faza 4: Opcjonalna (osobno zatwierdzana)

- [ ] 4.1 Przenieść dekodery payloadów portów z `subscriptions` w `Main.elm` (m.in. Trello) do `Types/Decoders.elm`, jeśli nie wydłuża to niepotrzebnie recenzji. Zweryfikować `make elm_test && make e2e_test`.
- [ ] 4.2 Podzielić `Views/Modals.elm`, jeśli przekroczył budżet 700 linii w fazie 1. Zweryfikować E2E modali.

## Faza 5: QueenRearing/Domain.elm → moduły warstwowe (osobno zatwierdzana)

- [ ] 5.1 Utworzyć `QueenRearing/Dates.elm` (typy i funkcje dat z `Domain.elm`: `DateParts`, `dateToDays`, `daysToDate`, `addCalendarDays`, `dayOfWeekFromDate`, `formatDate`, `parseDate`, `isValidDateStr`) bez scalania z `Types/Helpers.elm`. Zweryfikować `make elm_test`.
- [ ] 5.2 Utworzyć `QueenRearing/Schedule.elm` (typy harmonogramu/kalendarza, defaults i walidacje, `eligibleTransition`, `calculateSchedule`, etapy i zdarzenia kalendarza, `getCalendarWeek`). Zweryfikować `make elm_test` (`QueenRearingTest`).
- [ ] 5.3 Utworzyć `QueenRearing/Batches.elm` (statusy i urgency, sortowanie i filtrowanie batchy, akcje/alerty, unikalność ramki hodowlanej i NFC, łączenie batchy); jeśli >700 linii, wydzielić `QueenRearing/BatchAlerts.elm`. Utworzyć `QueenRearing/Occupancy.elm` (okresy zajętości startera/finiszerza, sprawdzanie przydziałów kolonii). Zweryfikować `make elm_test`.
- [ ] 5.4 Utworzyć `QueenRearing/Analytics.elm` (`filterCompletedBatchesForAnalytics`, `calculateOutcomeSummary`, `formatPercentage`), `QueenRearing/Trello.elm` (eksport batchy, payload karty, checklisty) i `QueenRearing/Availability.elm` (zakresy, resolvery dat, `calculateLineAvailability` w całości). Zweryfikować `make elm_test` (`QueenRearingTest`, `QueenRearingCsvTest`, `PerformanceTest`, `TodoTest`).
- [ ] 5.5 Zaktualizować importy `QueenRearing.Domain` w `frontend/src` (`Main`, `Performance`, `QueenRearing/Csv`, `Todo/Rules`, widoki queen) i testach na nowe moduły, usunąć `QueenRearing/Domain.elm`, zweryfikować brak importów starego modułu (`grep`) oraz `make elm_test && make e2e_test`.

## Faza 6: Views/QueenRearing.elm → podwidoki (osobno zatwierdzana)

- [ ] 6.1 Utworzyć `Views/QueenRearing/BatchList.elm` (lista serii, filtry, szczegół i formularze batchy) i `Views/QueenRearing/BatchTimeline.elm` (`batchTimeline`, `dateOrdinal`, `remainingText`) z `Views/QueenRearing.elm`; ustalić jedno źródło `sortedBatches`/`filteredBatches` (przekazywane z dyspozytora albo liczone z `Model` w podmodule). Zweryfikować `make elm_test && make e2e_test` (szczegóły batcha, oś czasu).
- [ ] 6.2 Utworzyć `Views/QueenRearing/Calendar.elm` (`calendarSection`) i `Views/QueenRearing/Analytics.elm` (`analyticsSection`) oraz `Views/QueenRearing/Export.elm` (gałąź `QRSubViewExport`). Zweryfikować E2E kalendarza prac, zestawień i eksportu CSV.
- [ ] 6.3 Sprowadzić `queenRearingView` w `Views/QueenRearing.elm` do przełącznika `qr-view-*` i `case` po podwidokach (dostępność nadal przez `Views.QueenAvailability`); żaden moduł nie przekracza 700 linii. Zweryfikować `make elm_test && make e2e_test`.

## Faza 7: Views/HiveDetail.elm → sekcje (osobno zatwierdzana)

- [ ] 7.1 Utworzyć `Views/HiveNotes.elm` (`noteTagLabel`, `noteTagPickerView`, `noteTagFilterBar`, `noteItemView`) i podpiąć w szkielet `hiveDetailView`. Zweryfikować E2E notatek i tagowania.
- [ ] 7.2 Utworzyć `Views/WorkFramePanel.elm` (`workFramePanel`) i `Views/KorpusItem.elm` (`korpusItemView`); zaktualizować ewentualne importy testów ramki pracy. Zweryfikować `make elm_test && make e2e_test` (ramka pracy, korpusy, dodawanie/usuwanie).

## Faza 8: Todo/Rules.elm → reguły per encja (osobno zatwierdzana)

- [ ] 8.1 Utworzyć `Todo/HiveRules.elm` (`hiveRules`, `noteDateString`), `Todo/UlikRules.elm` (`ulikRules`, `isStrictlyAfter`) i `Todo/QueenRearingRules.elm` (`queenRearingRules`, `batchRules`, `dateDiffDays`, `epochMsToDateString`); żaden moduł reguł nie importuje agregatora. Zweryfikować kompilacją.
- [ ] 8.2 Sprowadzić `Todo/Rules.elm` do agregatora (typy `TodoInput`/`TodoResult`, `todoItems`, scalanie/deduplikacja/sortowanie/grupowanie); zaktualizować importy `TodoTest.elm`. Zweryfikować `make elm_test` (`TodoTest`, `WorkFrameTest`) i E2E widoku To-Do.

## Faza 9: I18n.elm → I18n/* (osobno zatwierdzana)

- [ ] 9.1 Utworzyć `I18n/Translations.elm` z aliasem `Translations` i przenieść rekord PL do `I18n/Polish.elm` oraz rekord EN do `I18n/English.elm` verbatim (bez formatowania literalów). Zweryfikować kompilacją przez tymczasowe podpięcie w `translationsFor`.
- [ ] 9.2 Przenieść `localizeText` i funkcje błędów do `I18n/Errors.elm`; sprowadzić `I18n.elm` do fasady (`Translations`, `translationsFor`, `localizeText`, `allTranslationValues`) o niezmienionym API. Zweryfikować `make elm_test` (`LanguageTest`, `TrutowiskoTest`, `PrivacyConsentTest`) i E2E w PL i EN.

## Faza 10: index.js → moduły js/*.mjs (osobno zatwierdzana)

- [ ] 10.1 Wydzielić bloki niehandlerowe: `js/e2eState.mjs` (stan E2E), `js/subscriptions.mjs` (listenery, paginacja, metryki), `js/counters.mjs` (liczniki i historia), `js/apiaryMap.mjs` (geokodowanie i Leaflet), `js/publicProfile.mjs`, `js/auth.mjs`; `index.js` tworzy `Elm.Main.init` i rejestruje moduły przez kontekst. Zweryfikować `make e2e_test && make build` po każdym module.
- [ ] 10.2 Przenieść handlery CRUD po jednej domenie: `js/apiaries.mjs`, `js/hives.mjs`, `js/uliki.mjs`, `js/notes.mjs`, `js/settings.mjs`, `js/queenRearing.mjs`, `js/trello.mjs`; nazwy portów, payloady i gałęzie `window.__E2E__` bez zmian, stan E2E pozostaje jednym żywym obiektem. Zweryfikować pełnym `make e2e_test && make build` po każdej domenie.
- [ ] 10.3 Sprowadzić `frontend/src/index.js` do cienkiego bootstrapu (<~200 linii: init Elma, kontekst, rejestracja modułów); żaden moduł `js/*.mjs` nie importuje bootstrapu. Zweryfikować `make e2e_test && make build` oraz `grep` brakujących rejestracji (`app.ports.*.subscribe` — wszystkie dawne handlery obecne w modułach).

## Faza 11: Types/Core.elm → typy domenowe + hub (osobno zatwierdzana, realizowana jako ostatnia)

- [ ] 11.1 Uzyskać osobne zatwierdzenie fazy (poza zakresem poprzedzającym) — bez niego fazę pomijać i archiwizować zmianę bez niej.
- [ ] 11.2 Przenieść grupy typów do plików domenowych pod `frontend/src/Types/` (`Language` z konwersjami, encje pasiek/uli/ulików/notatek/queen/zapotrzebowania, `UserSettings`), warstwowo bez cykli; `Model` i `Msg` zostają w `Types/Core.elm`.
- [ ] 11.3 Ustawić `Types/Core.elm` jako hub re-eksportujący dotychczasowe API (aliasy/typy wraz z konstruktorami enumów); zweryfikować, że żaden plik importujący `Types.Core` nie zmienia importów (`grep` + kompilacja), oraz `make elm_test && make e2e_test`.

## Integracja i dokumentacja

- [ ] 12.1 Uruchomić `make all_test` i naprawić błędy; potwierdzić zielony wynik przed archiwizacją.
- [ ] 12.2 Dopisać wpis do `CHANGELOG.md` (data, tytuł refactoru, 1–3 punkty) bez modyfikowania wcześniejszych wpisów.
- [ ] 12.3 Zweryfikować `README.md`: refactor wewnętrzny nie zmienia komend, konfiguracji ani widocznych funkcji, więc nie powinien wymagać aktualizacji — potwierdzić to w podsumowaniu zadania albo zaktualizować, jeśli struktura `frontend/src` okaże się udokumentowana.
- [ ] 12.4 Zaktualizować `SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md` zgodnie z zasadą kolejki (przenieść zmianę do zakończonych po archiwizacji; w trakcie — odnotować wpływ na konflikty w `Main.elm`).

## Workflow follow-up

- Fazy 5–11 są opisane powyżej w tej zmianie; każda wymaga osobnego zatwierdzenia przed startem i jest niezależnie merge'owalna. Archiwizacja po fazach 0–3 (i opcjonalnej 4) bez faz 5–11 jest dopuszczalna — wtedy zadania faz niewykonanych należy przy archiwizacji jawnie oznaczyć jako odłożone, a nie ukończone.
- Zarchiwizować `refactor-main-module-split` po pełnej zielonej walidacji (`openspec archive`).
