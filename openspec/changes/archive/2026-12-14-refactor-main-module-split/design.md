# Design: Refactor modułu Main — wydzielenie widoków, handlerów update i helperów

## Context

Stan obecny (pomiary z `frontend/src/Main.elm`, 7001 linii):

| Sekcja | Linie | Zawartość |
|--------|-------|-----------|
| Nagłówek + `OrderDrop` + `main` | 1–71 | `port module Main exposing (Flags, addKorpusAbove, …, update)` |
| `init` | 72–318 (246) | rekord `Model`, komendy startowe |
| Helpery modelu | 319–558 (224) | `isPublicView`, `savePublicProfile`, `syncApiaryContents`, `refreshTodo`, `applyUlikStateDelta`, `evaluateModelUliki`, `openApiaryDeepLink` |
| Porty OUT + IN | 559–901 (343) | ok. 91 deklaracji `port js*` / `port *Received` |
| Helpery komunikatów + analityki + nawigacji | 902–1326 (425) | `saveSettings`, helpery formularzy queen, `viewSectionInfo`, `track*Cmd`, historia nawigacji, `applyNavigation` |
| `update` (wrapper) | 1327–1381 (55) | analityka zmiany sekcji i właściwości użytkownika |
| `updateModel` | 1382–5161 (3780) | ok. 231 ramion `case msg` |
| `subscriptions` | 5162–5350 (189) | wiring portów IN + dekodery payloadów inline (m.in. Trello) |
| Widoki w Main | 5351–6431 (~1080) | `view` (dyspozytor), `publicProfileView`, `publicDirectoryView`, `publicHeaderView`, `headerView`, `notificationsView`, `loginView`, `privacyPolicyView`, `consentBannerView`, `modalsView` (408 linii, 11 modali) |
| Czyste helpery na końcu pliku | 6432–7001 (570) | snapshotek/encode, korpusy, ordering, `updateKorpusyForHive` |

Fakty kształtujące rozwiązanie:

- Widoki domenowe są już wydzielone do `frontend/src/Views/*.elm` o sygnaturach `Translations -> Model -> Html Msg` (lub z `User`/rekordem informacji), a `Msg`/`Model` mieszkają w `frontend/src/Types/Core.elm` — wydzielenie kolejnych widoków jest przeniesieniem 1:1.
- Ramiona `updateModel` wołają porty (`jsSaveNote`, `jsUpdateHive`, …). Porty wolno deklarować tylko w modułach portów, a Elm nie pozwala na cykle importów.
- Testy jednostkowe importują helpery z `Main`: `ApiaryTest` (korpusy + `init`/`update`), `OrderTest` (`moveById`, `normalizeOrder`, `replaceVisibleItems`), `NavigationTest`/`NoteTagsTest`/`PrivacyConsentTest`/`WorkFrameTest` (`Flags, init, update`).
- Aplikacja Elm 0.19.1 (`frontend/elm.json`, `type: application`); wiele modułów portów jest legalnych, a nazwy portów są częścią kontraktu z `frontend/src/index.js` (3459 linii, bez zmian w tej zmianie).

## Goals / Non-Goals

**Goals:**

- Zejść z `Main.elm` poniżej ~1500 linii; każdy nowy moduł ≤ ~700 linii.
- Przenieść funkcje generujące HTML dla widoków wciąż mieszkających w `Main` do `Views/*` i podfunkcje `updateModel` do `Update/*` — bez zmiany zachowania.
- Zachować kontrakt portów 1:1 i kompilację/testy zielone po każdej fazie.

**Non-Goals:**

- Zmiany UI, tekstów, `Model`, `Msg`, Firestore i reguł. (W fazie 10 `index.js` jest dzielony na moduły, ale bez zmiany zachowania, nazw portów i gałęzi E2E.)
- Migracja do architektury Tea z własnymi `Msg` per domena.
- Podział modułów poniżej budżetu (~700 linii) wymienionych na końcu sekcji faz 5–11 — świadomie zostają w obecnej formie.

## Decisions

### 1. Faza 0: `port module Ports` przed handlerami

Wszystkie deklaracje portów (OUT: `jsLogout`…`jsTrackAnalyticsEvent`; IN: `authStateChanged`…`trelloExportCompleted`) przechodzą do `frontend/src/Ports.elm` z nagłówkiem `port module Ports exposing (..)`. `Main`, handlery, `ModelSync`, `Analytics`, `Navigation`, `Ordering` importują potrzebne porty z `Ports`. Nazwy, typy i kolejność argumentów bez zmian; `index.js` nietknięty. Weryfikacja fazy: `make elm_test` + `make e2e_test` + build (`make build`) — porty są widoczne dopiero przy pełnym buildzie, więc sam `elm-test` nie wystarczy.

Odrzucona alternatywa: porty zostają w `Main`, a do `Update/*` trafiają tylko ramiona bez wywołań portów. Problem: większość ramion woła porty (zapisy pól, CRUD, Trello, queen rearing), więc podział byłby arbitralny i zostawiłby w `Main` większość `updateModel`.

### 2. Widoki: moduł per widok, dyspozytor zostaje

Przenoszone funkcje zachowują sygnatury (`Translations -> Model -> Html Msg`); `modalsView` (408 linii) jako jeden moduł `Views/Modals.elm` — podział na modale per encję dopiero gdy przekroczy budżet. `view` w `Main` kurczy się do `case authState/viewState` delegującego do `Views/*` oraz złożenia `[headerView, notificationsView, <widok>, consentBannerView?, modalsView]` w dotychczasowej kolejności. Uwaga: `Views/PublicProfile.elm` (widok) i istniejący `PublicProfile.elm` (helpery danych profilu publicznego) to różne moduły — pełne nazwy się nie kolidują.

### 3. Handlery: router `Maybe` w `Main`

Każdy moduł `Update/<domena>.elm` eksponuje:

```elm
update<Domena> : Msg -> Model -> Maybe ( Model, Cmd Msg )
```

`Main.updateModel` próbuje handlery w stałej kolejności i na końcu ma jawny fallback. Konstruktory `Msg` są rozłączne per domena, więc kolejność nie wpływa na wynik; fallback z `Cmd.none` jest osiągalny tylko przy błędzie mapowania i jest wychwytywany przez kompilator (niewyczerpane ramiona w żadnym handlerze) oraz testy E2E.

Mapa domen (grupowanie semantyczne; przy przenoszeniu wolno zachować pierwotną kolejność ramion wewnątrz modułu, by diff był czytelny):

| Moduł | Komunikaty (przykłady/zakresy z obecnego `updateModel`) |
|-------|----------------------------------------------------------|
| `Update.Public` | `LinkClicked`, `UrlChanged` (dawniej roboczo `PathChanged`), `NavigatePublicPath`, `*PublicProfile*`, `*PublicDirectory*`, `ApiaryMapLocationsReceived`, `CopyPublicProfileLink`, `DeletePublicProfile` |
| `Update.Auth` | `ClickLogout`, `OpenPrivacyPolicy`/`ClosePrivacyPolicy`, `SetConsent`, `ToggleConsentAnalytics`, `OpenAccountDeletion`/`CloseAccountDeletion`, `UpdateDeletionPhrase`, `SubmitAccountDeletion`, `AccountDeletionFinished` |
| `Update.Settings` | `ToggleDarkMode`, `ChangeLanguage`, `ToggleEnableTrutowiska`, `ToggleEnablePasieczyskaTowarowe`, `ToggleEnableQueenRearing`, `ToggleEnableBreedingEvaluation`, `ToggleEnableVarroaMonitoring`, `ToggleMainMenu`, `ToggleSettingsSection`, `ToggleHiveSection`, `UpdateQueenSetting`, listy ustawień (`Add/RemoveFrameType`, `Add/RemoveUlikType`, `Add/RemoveBreedLine`, `UpdateNew*Input`, `UpdateHatchingToMatingDaysInput`, `UpdateMaxUlikHistoryLimitInput`), `UpdateTrelloSetting` należy do `Update.Trello` |
| `Update.Data` | `AuthStateUpdated`, `LoadApiariesData/Details`, `*HasMoreChanged`, `LoadMoreHives/Uliki/Notes`, `UserSettingsReceived`, `HashChanged`, `ApiariesDecoded`, `HivesDecoded`, `UlikiDecoded`, `NotesDecoded`, `CurrentDateReceived`, `CurrentEpochReceived`, `SuccessMessageReceived`, `HandleError`, `ClearMessages`, `NoOp`, `WebNfcSupportChanged`, `NfcOperationChanged` |
| `Update.QueenRearing` | `QueenRearingDataReceived`, `QueenRearingInput`, `Save/Edit/Cancel/DeleteQueenResource`, `CreatePlannedRearingBatch`, `Start/Assign/Transition/DeleteRearingBatch`, `SaveBatchNotes` (helpery formularzy `queenFormValue`, `clearQueenResourceForm`, `queenResourceFields` w `QueenRearing/Forms.elm`) |
| `Update.QueenRearingFilters` | `SetQueenRearingSubView`, kalendarz (`Change/ResetQueenRearingCalendarWeek`), filtry batchy i analytics, dostępność (`SetQueenRearingAvailability*`, `ToggleQueenRearingAvailability*`), combine popup + `CombineBatches`, `ExportQueenRearing*` — wydzielone w fazie 3, bo pełny handler queen przekraczał budżet 700 linii (zadanie 3.8) |
| `Update.BreedingEvaluation` | `BreedingEvaluation*`, `SaveBreedingEvaluation`, `*BreedingHoneyFlow*`, `Open/Update/Close/ConfirmBreedingExport`, `BreedingExportNotesReceived` (domena dodana po napisaniu specyfikacji) |
| `Update.Varroa` | `ToggleVarroaSubView`, `VarroaMeasurementsReceived`, `VarroaLoadMeasurements*`, formularz pomiaru (`UpdateVarroaForm*`), `SelectVarroaHive`, `ClearVarroaSelection`, zakres wykresu (`UpdateVarroaChartDate*`, `ClearVarroaChartDateRange`), `SaveVarroaMeasurement`, `VarroaMeasurementSaved`, `RefreshVarroaMeasurements`, `SetApiaryVarroaMethod` (domena dodana po napisaniu specyfikacji) |
| `Update.Apiary` | `NavigateTo`, `NavigateBack`, `OpenNewApiaryModal`/`Close*`, `UpdateNewApiaryName/Type`, `SubmitCreateApiary`, `OpenEditApiaryModal`/`SubmitUpdateApiary`, `OpenDeleteApiaryModal`/`SubmitDeleteApiary`, `CopyApiaryNfcLink`, `WriteApiaryNfcLink`, `SetApiaryFilter` |
| `Update.Hive` | `OpenNewHiveModal`/`Close*`, `UpdateNewHive*`, `SubmitCreateHive`, `UpdateHiveField`, `OpenRenameHiveModal`/`SubmitRenameHive`, `OpenDeleteHiveModal`/`SubmitDeleteHive`, `UpdatePollenTrap`, `SubmitHiveSnapshot` |
| `Update.Korpus` | `AddKorpusAbove/Below/Between`, `DeleteKorpus`, `MoveKorpusByKeyboard`, `ToggleKorpusQueen/Excluder/Foil/Entrance`, `StartKorpusDrag`, `DropKorpusOn/After`, `EndKorpusDrag`, `KorpusDropReceived`, `StartOrderDrag`, `MoveCommercialHiveByKeyboard`, `OrderDragOver`, `EndOrderDrag`, `OrderDropReceived` |
| `Update.Ulik` | `OpenNewUlikModal`/`Close*`, `UpdateNewUlik*`, `SubmitCreateUlik`, `UpdateUlikField`, `UpdateUlikQueenIntroducedAt`, `OpenUlikModal`/`CloseUlikModal`, `UpdateModal*`, zapotrzebowanie (`*Zapotrzebowanie*`), `SubmitUlikModal`, `TransitionUlikState`, `OpenRenameUlikModal`/`SubmitRenameUlik`, `OpenDeleteUlikModal`/`SubmitDeleteUlik`, `OpenMoveUlikModal`/`SubmitMoveUlik`, `SetUlikFilter`, `ToggleUlikActionRequiredOnly` |
| `Update.Notes` | `UpdateNewNoteText`, speech (`StartSpeechDictation`, `SpeechResultReceived`, `SpeechRecognitionEnded`), `SubmitSaveNote`, `StartEditNote`/`CancelEditNote`/`UpdateEditNoteText`/`SubmitUpdateNote`, `SubmitDeleteNote`, tagi (`ToggleNoteTagPicker`, `AddTagToNote`, `RemoveTagFromNote`, `SetNoteTagFilter`), ramka pracy (`ToggleWorkFrame`, `UpdateWorkFrameCutDate`, `UpdateWorkFrameSection`, `CutWorkFrameSection`, `WorkFrameCutSaved`) |
| `Update.Trello` | `UpdateTrelloSetting`, `FetchTrelloBoards`, `TrelloBoardsReceived`, `TrelloListsReceived`, `ExportBatchToTrello`, `TrelloExportResult` |
| `Update.System` | `OpenPerformance`, `SetPerformanceTab`, `SetPerformancePeriod`, `ExportPerformanceCsv`, `NavigateCard`, `ResetCardClickSuppression`, `CopyText` oraz ewentualne resztki — mały moduł „zbiorczy”, dopuszczalne wchłonięcie przez `Update.Data` przy implementacji, jeśli mapa powyżej się nie sprawdzi |

`periodFromString` trafia do istniejącego modułu `Performance.elm`; `isUlikVisible`/`isApiaryVisible` — do `Ordering.elm` (filtrowanie pozycji listy) albo `Types/Helpers.elm` przy implementacji.

**Delegacje wewnątrz-domenowe i helpery (rozstrzygnięte w fazie 3, 2026-12-13):** pierwotne `updateModel` zawierało cztery miejsca wołające wrapper `update`/`updateModel` zamiast własnego ciała. Po splicie żaden handler nie importuje `Main` ani innego `Update/*`: `NavigatePublicPath` (gdy ścieżka się nie zmienia) rekurencyjnie woła `updatePublic (UrlChanged …)`; `SpeechRecognitionEnded` woła rekurencyjnie `updateNotes (SubmitSaveNote …)`; `KorpusDropReceived` woła rekurencyjnie `updateKorpus (DropKorpusOn/After …)`; `NavigateCard`, które delegowało do `NavigateTo`, używa współdzielonego `Navigation.navigateToView` (ciało byłego ramienia `NavigateTo`: `applyNavigation RecordView` + reset stanu warrozy i subwidoku ula przy `HiveListView`) i dokłada komendy analityczne wrappera dla przekierowanej zmiany widoku — dzięki temu zewnętrzny `Main.update` dokłada swoją komendę sekcji dokładnie jak przed refaktorem. Pozostałe helpery dawniej w `Main`: `pushPathCmd → Navigation`, `applyHiveFrameTypeDelta → ModelSync` (obok `applyUlikStateDelta`), helpery formularzy queen → `QueenRearing/Forms`.

### 4. Helpery czyste przed handlerami

`Navigation`, `Analytics`, `ModelSync`, `Hive/Korpus`, `Hive/Snapshot`, `Ordering` nie zależą od portów poza `ModelSync`/`Analytics`/`Navigation` (komendy) — po fazie 0 importują `Ports`. Wydzielenie ich przed fazą 3 zmniejsza `updateModel` o wywołania pośrednie i daje mały, testowalny krok (istniejące testy `OrderTest`/`ApiaryTest` przechodzą na nowe importy).

### 5. Importy testów i lista `exposing`

`frontend/tests/OrderTest.elm` importuje z `Ordering`; `ApiaryTest.elm` z `Hive.Korpus` (+ `Main` tylko dla `init`/`update`/`Flags`); pozostałe testy bez zmian importów. `Main exposing` kurczy się do `(Flags, init, main, update)`. Re-eksport shimów odrzucony: ukryłby prawdziwe położenie funkcji i zostawił martwe API.

### 6. Bramki per faza

Po każdej fazie: `make elm_test && make e2e_test` (oraz `make build` po fazie 0). Faza nie jest „skończona” przy czerwonym E2E — poprawki w tej samej fazie. Przed archiwizacją: `make all_test`.

## Fazy 5–11: podział pozostałych dużych modułów (opisane w tej zmianie, realizowane etapami)

Każda faza poniżej jest niezależna, osobno zatwierdzana przed startem i merge'owalna samodzielnie; ukończenie faz 0–3 nie wymaga ich wykonania. Bramki jak w sekcji 6, faza 10 dodatkowo pełne E2E po każdej domenie JS. Poniższe zakresy linii to stan na 2026-12-11 i punkt orientacyjny przy przenoszeniu (granice wyznacza się po funkcjach, nie po liniach).

### Faza 5: `frontend/src/QueenRearing/Domain.elm` (2523 linie) → `QueenRearing/*`

Importowany dziś przez 9 plików w `src` (m.in. `Main`, `Performance.elm`, `QueenRearing/Csv.elm`, `Todo/Rules.elm`, widoki queen) i 4 pliki testowe (`QueenRearingTest`, `QueenRearingCsvTest`, `PerformanceTest`, `TodoTest`), wszędzie jako `import QueenRearing.Domain as Domain`. Po podziale `Domain.elm` znika, a miejsca wywołania importują nowe moduły (aliasy `as Domain` zastępują importy właściwych modułów); testy aktualizują importy bez zmiany asercji.

Warstwy zależności (bez cykli): `Dates` ← `Schedule` ← `Batches` ← `Occupancy`/`Analytics`/`Availability`/`Trello`; `Csv.elm` importuje wyłącznie to, czego używa (`Batches`/`Trello`).

| Moduł | Przenoszone definicje (obecne linie w `Domain.elm`) | Uwagi |
|-------|--------------------------------------------------------|-------|
| `QueenRearing/Dates.elm` | `DateParts`, `dateToDays` (269), `daysToDate` (287), `addCalendarDays` (341), `dayOfWeekFromDate` (359), `formatDate` (561), `parseDate` (611), `isValidDateStr` (625) | **Nie scalać** z `Types/Helpers.elm`: tam `parseDate`/`daysToDate` zwracają krotki `(Int,Int,Int)`, tu `DateParts` — scalenie wymagałoby zmiany sygnatur u setek wywołań |
| `QueenRearing/Schedule.elm` | typy `Schedule`, `DateRange`, `CalendarStage`/`EventTiming`/`CalendarEvent`/`CalendarDay`/`CalendarWeek` (104–173), `QueenRearingDefaults`+`defaultSettings`/`validDefaults`/`validAcceptedCount`/`validEmergenceCount` (96–221), `eligibleTransition` (222), `calculateSchedule`/`daysInMonthList` (247), `stageLabel` (384), `classifyEventTiming` (416), `calculateBatchEvents` (428), `resolveMilestoneDate` (459), `stageOrder` (477), `calculateCalendarEvents`/`compareCalendarEvent`/`getCalendarWeek` (493–560) | Fundament używany przez resztę warstw |
| `QueenRearing/Occupancy.elm` | `OccupancyPeriod`, `ColonyAvailability` (117–137), `starterOccupancyPeriod` (793), `finisherOccupancyPeriod` (841), `periodsConflict` (870), `isHandover` (875), `ColonyAssignmentCheck`, `colonyOccupancyPeriods` (887), `isBatchReservingStage` (924), `checkColonyAssignment` (933), `isColonyAvailableForPeriod` (982) | |
| `QueenRearing/Batches.elm` | `BatchStatus`, `Urgency`, `ActionAlert`, `SortableBatch` (125–193), `classifyUrgency` (570), `sortBatches`/`compareBatch`/`compareSeriesNumber` (587), `nextAction` (630), `isActionAlertDue`/`batchActionAlert`/`formatActionAlert` (662), filtr statusu (`batchStatusFrom/ToFilterString`, 706), `matchesSearch`/`matchesStatus`/`filterBatches` (747–792), `isActiveBatchStatus` + unikalność ramki hodowlanej i NFC (1419–1537), `eligibleCombineTargets`/`calculateCombinedAcceptedCount`/`validateCombine` (2461–2523) | Największy moduł fazy — jeśli >700 linii, wydzielić `QueenRearing/BatchAlerts.elm` (urgency/nextAction/alerty) |
| `QueenRearing/Analytics.elm` | `AnalyticsFilter`, `OutcomeRate`, `OutcomeSummary` (1006–1030), `filterCompletedBatchesForAnalytics` (1031), `calculateOutcomeSummary` (1083), `formatPercentage` (1183) | |
| `QueenRearing/Trello.elm` | `TrelloResourceAssignment`, `TrelloBatchExport` (1202–1228), `batchStatusLabel`, `buildTrelloBatchExport` (1229–1413), `TrelloSettings`/`TrelloChecklistItem`/`TrelloLabelSpec`/`TrelloCardPayload` (1538–1575), `formatTrelloChecklistDate` (1576), `resolveTrelloTargetListId` (1601), `buildTrelloCardPayload` (1630), `extractTrelloBoardIdFromUrl` (1925) | Osobny moduł, bo eksport Trello jest niezależną integracją (używany też przez `Update.Trello` z fazy 3) |
| `QueenRearing/Availability.elm` | `AvailabilityKind`/`AvailabilityCountSource`/`AvailabilityEmptyReason`/`Availability*` (1960–2017), `clamps`, `normalizeAvailabilityRange` (2020), `resolveAvailabilityCount` (2079), `resolveEmergedFallback` (2099), `resolveVirginDate` (2116), `resolveMatedDate` (2160), `queenLineLabel` (2201), `calculateLineAvailability` (2224–2460) | `calculateLineAvailability` to jedna funkcja ~236 linii — zostaje w całości, nie ciąć w połowie |

### Faza 6: `frontend/src/Views/QueenRearing.elm` (1647 linii) → `Views/QueenRearing/*`

Jedyna funkcja `queenRearingView` (linie 17–1580) zawiera let-związania `calendarSection` (680–931) i `analyticsSection` (932–~1182), przełącznik podwidoków (1184–1270) oraz `case model.queenRearingSubView` (1271+): lista/serie, kalendarz, analityka, dostępność (już osobny `QueenAvailability.queenAvailabilityView`), eksport; na końcu pliku pomocnicze `batchTimeline` (1581), `dateOrdinal` (1623), `remainingText` (1637).

| Moduł | Zakres | Sygnatura / uwagi |
|-------|--------|-------------------|
| `Views/QueenRearing.elm` | dyspozytor: przełącznik `qr-view-*` + `case` podwidoku (jak `Main.view`) | Sygnatura `queenRearingView : Translations -> User -> Model -> Html Msg` bez zmian |
| `Views/QueenRearing/BatchList.elm` | lista serii, filtry, szczegół batcha i formularze z let-związań przed `calendarSection` (ok. 52–679) | `sortedBatches`/`filteredBatches` liczy dyspozytor i przekazuje argumentami albo podmoduł przelicza z `Model` — jedna z tych dróg, bez duplikacji; `detailId` przechodzi jak dziś |
| `Views/QueenRearing/BatchTimeline.elm` | `batchTimeline`, `dateOrdinal`, `remainingText` (1581–1647) | Czyste pomocnicze, osobny mały moduł |
| `Views/QueenRearing/Calendar.elm` | `calendarSection` (680–931) | |
| `Views/QueenRearing/Analytics.elm` | `analyticsSection` (932–~1182) | Nazwa koliduje konceptualnie z `QueenRearing/Analytics.elm` (logika) — różne przestrzenie nazw (`Views.QueenRearing.Analytics` vs `QueenRearing.Analytics`), świadomie OK |
| `Views/QueenRearing/Export.elm` | gałąź `QRSubViewExport` (przyciski CSV serii/zasobów) | Korzysta z `QueenRearing/Csv.elm` jak dziś |

Kolejność względem fazy 5: faza 6 po fazie 5, żeby widoki importowały już nowe moduły domenowe; dopuszczalna też przed nią (wtedy importy poprawiane dwukrotnie — niezalecane).

### Faza 7: `frontend/src/Views/HiveDetail.elm` (689 linii)

| Moduł | Zakres | Uwagi |
|-------|--------|-------|
| `Views/HiveDetail.elm` | `hiveDetailView` (15–278) — szkielet karty ula towarowego | Zostaje jedynym punktem wejścia dla `Main` |
| `Views/HiveNotes.elm` | `noteTagLabel` (279), `noteTagPickerView` (304), `noteTagFilterBar` (342), `noteItemView` (386–452) | Sygnatury bez zmian (`noteItemView : Translations -> String -> String -> Model -> Note -> Html Msg`) |
| `Views/WorkFramePanel.elm` | `workFramePanel` (453–567) | Używany też przez testy/soW ramki pracy — sprawdzić importy testów przy przenoszeniu |
| `Views/KorpusItem.elm` | `korpusItemView` (568–689) | Dane korpusów z `Hive.Korpus` (faza 2), czysty widok |

### Faza 8: `frontend/src/Todo/Rules.elm` (725 linii) → `Todo/*Rules.elm`

`Todo/Rules.elm` zostaje agregatorem: typy `TodoInput`/`TodoResult` (19–36), `todoItems`/`todoResult` (44–96) oraz scalanie/grupowanie (`mergeById` 97, `deduplicateItems` 109, `sortItems`/`compareTodoItems` 123, `groupItemsBySeverity`/`severityGroupTitle` 160–204). Moduły reguł importują wyłącznie `Types.*` i `Types/Helpers.elm` (po fazie 5 także `QueenRearing/*`), nigdy agregatora — brak cykli.

| Moduł | Zakres |
|-------|--------|
| `Todo/HiveRules.elm` | `hiveRules` (205–399), `noteDateString` (400–414) |
| `Todo/UlikRules.elm` | `ulikRules` (415–527), `isStrictlyAfter` (528–540) |
| `Todo/QueenRearingRules.elm` | `queenRearingRules` (541–558), `batchRules` (559–702), `dateDiffDays` (703), `epochMsToDateString` (713) |

`TodoTest.elm` importuje dziś `Todo.Rules as Rules` i `QueenRearing.Domain as Domain` — po fazach 5 i 8 importuje reguły z nowych modułów i agregatora. Helpery dat (`dateDiffDays` itd.) zostają przy regułach queen, dopóki testy nie dowiodą równoważności z `Types/Helpers.elm`.

### Faza 9: `frontend/src/I18n.elm` (551 linii) → `I18n/*`

> **Zastąpiona 2026-12-13:** tej fazy nie realizuje się w tej zmianie; podział `I18n.elm` realizuje osobna zmiana `split-i18n-by-view` (plastry per widok zamiast podziału per język). Poniższy opis zachowano jako historię decyzji.

Struktura dziś: alias `Translations` (6–134, ponad 120 pól), `translationsFor` (135–143) z dwoma jednolinijkowymi rekordami PL/EN, `localizeText` (144–416), `translatePolishError` (417–495) i warianty prefiksów (496–551). Bezpośrednie `I18n/Polish.elm` importujące typ z `I18n.elm` stworzyłoby cykl, dlatego typ najpierw trafia do własnego modułu:

| Moduł | Zawartość |
|-------|-----------|
| `I18n/Translations.elm` | wyłącznie `type alias Translations` |
| `I18n/Polish.elm` | `polish : Translations` — rekord PL przeniesiony verbatim |
| `I18n/English.elm` | `english : Translations` — rekord EN przeniesiony verbatim |
| `I18n/Errors.elm` | `localizeText`, `translatePolishError`, `translatePolishErrorPrefix`, `translateErrorPrefix` — importuje tylko `Types.Core.Language`, bez zależności od rekordów |
| `I18n.elm` | fasada: `module I18n exposing (Translations, translationsFor, localizeText, allTranslationValues)`; `translationsFor` wybiera `Polish.polish`/`English.english`, API i teksty bez zmian |

Nigdy nie formatować jednolinijkowych rekordów ręcznie przy przenoszeniu (diff nieczytelny) — formatowanie to osobny, późniejszy krok. Weryfikacja: `LanguageTest`, `TrutowiskoTest`, `PrivacyConsentTest` + E2E w obu językach.

### Faza 10: `frontend/src/index.js` (3459 linii) → `frontend/src/js/*.mjs`

Stan dziś: jeden moduł ES ładowany z `frontend/index.html:12`; sekcje: Google sign-in (1–47), stan E2E (`getE2EState`/`saveE2EState`, 48–67), paginacja/listenery i metryki load-testów (68–149), liczniki denormalizowane i historia (150–331), motyw/język/zgody/analityka i `Elm.Main.init` (331–426), profil publiczny i markdown (427–544 oraz ~828+), mapa pasiek/geokodowanie Nominatim/Leaflet (545–827), dalej handlery CRUD pasiek/uli/ulików/notatek/ustawień/queen/Trello. Łącznie 68 rejestracji `app.ports.*.subscribe` i 56 odwołań do `window.__E2E__`.

Zasady podziału:

- `index.js` zostaje cienkim bootstrapem: inicjalizuje `Elm.Main.init`, tworzy wspólny kontekst (`app`, getter `currentUid`, stan E2E, liczniki) i woła funkcje `register*(ctx)` z modułów domenowych. Żaden moduł domenowy nie tworzy własnej instancji Elma ani nie importuje bootstrapu (brak cykli i TDZ).
- Jeden stan E2E: `getE2EState`/`saveE2EState` w `js/e2eState.mjs` zwracają ten sam obiekt; moduły nigdy nie kopiują stanu snapshotem (dziś gałęzie `__E2E__` czytają żywy `window.__E2E__`).
- Kolejność kroków: najpierw wydzielić bloki niehandlerowe (`e2eState`, `subscriptions`, `counters`, `apiaryMap`, `publicProfile`, `auth`), na końcu handlery CRUD (`apiaries`, `hives`, `uliki`, `notes`, `settings`, `queenRearing`, `trello`) — po jednej domenie, po każdej pełne `make e2e_test` i `make build`.
- Nazwy portów, payloady, klucze `localStorage`, stałe paginacji (`beelog_listPageSize`) i flagi load-testów bez zmian. `vite.config.mjs` bez zmian (entry nadal `index.js`).

| Moduł | Odpowiedzialność |
|-------|------------------|
| `js/e2eState.mjs` | `getE2EState`, `saveE2EState` |
| `js/subscriptions.mjs` | `activeSubscriptions`, `subscribe`/`release*`, `setActiveViewKeys`, paginacja list, metryki `trackReads`/`trackWrite` |
| `js/counters.mjs` | `statsUpdate`, `historyKey`, `takeNewHistoryEntries`, `writtenHistoryKeys` |
| `js/apiaryMap.mjs` | cache geokodowania, Nominatim (limit 1/s), Leaflet markery/popupy (obecnie 545–827) |
| `js/publicProfile.mjs` | ładowanie profilu/katalogu, markdown, zapis/usuwanie/kopiowanie linku profilu |
| `js/auth.mjs` | przycisk Google, `authStateChanged`, `applyDarkMode`, zgody, `jsTrackAnalyticsEvent`/`jsSetAnalyticsUserProperties` |
| `js/apiaries.mjs`, `js/hives.mjs`, `js/uliki.mjs`, `js/notes.mjs` (w tym mowa), `js/settings.mjs`, `js/queenRearing.mjs`, `js/trello.mjs` | handlery portów per domena, 1:1 z fazą 3 Elm (`Update/*`) |

### Faza 11: `frontend/src/Types/Core.elm` (696 linii) → typy domenowe + hub (ostatnia, osobno zatwierdzana)

Grupy typów dziś: `User`/`PublicProfile`/`ApiaryMapLocation`/`ApiaryMapSnapshot` (9–41), `Language` + `languageFrom/ToString` (42–65), `Queen`/`Korpus`/`Hive` (66–107), `UlikState`/`UlikQueen`/`UlikHistoryEntry`/`UlikWeselny` (108–156), `Note` (157–168), `Apiary` (169–184), `OrderCollection` (185–190), `UserSettings` (191–217), enumy stanu (`AuthState`, `ViewState`, `QueenRearingSubView`, `UlikModalType`, `PendingDeepLink`, `SettingsSection`, 218–284), `Model` (285–455), `ZapotrzebowanieEntry` (456–464), `Msg` (465–696).

Docelowo: pliki domenowe (`Types/Language.elm`, `Types/Apiary.elm`… — dokładne nazwy przy implementacji, warstwowo: `Language` i encje ← `UserSettings`/`Model`/`Msg`), a `Types/Core.elm` zostaje hubem: importuje typy i re-eksportuje je w liście `exposing` (Elm pozwala re-eksportować zaimportowane nazwy wraz z konstruktorami enumów przez `Language(..)` itd.), a `Model` i `Msg` — jako węzły z największą liczbą zależności — zostają w `Core`. Dzięki temu żadne z 35 plików importujących `Types.Core` nie zmienia importów; zmieniają się tylko testy/importy w nowych plikach. Faza realizowana dopiero po fazach 5–10 i za osobną zgodą, bo zysk jest najmniejszy, a promień błędu największy.

Moduły świadomie **bez podziału** (poniżej budżetu lub spójne tematycznie): `Types/Helpers.elm` (327), `Types/Decoders.elm` (253 + dekodery z fazy 2/4), `Performance.elm` (615), `ApiaryMap.elm` (101), `PublicProfile.elm` (53), `Views/Settings.elm` (565), `Views/Trutowisko.elm` (566), `Views/QueenAvailability.elm` (562) i `Views/QueenRearingResources.elm` (541) — obserwować przyrost; podział dopiero po przekroczeniu ~700 linii.

## Risks

- **Pominięte ramię `Msg` w routerze:** kompilator łapie niewyczerpane `case` wewnątrz handlerów, ale nie złapie cichego `Nothing` dla całego konstruktora. Minimalizacja: checklisty mapowania powyżej, fallback wyłącznie w `Main`, E2E per domena.
- **Cykl importów przez `Types.Helpers`/`Types.Decoders`:** moduły `Update/*` importują `Ports`, `Types.*`, helpery domenowe; żaden z nich nie importuje `Update/*` ani `Main` — pilnować przy przenoszeniu (np. `ModelSync` nie może wołać handlerów). Analogiczne warstwowanie obowiązuje w fazach 5 (`QueenRearing/*`), 9 (`I18n/*`: typ przed rekordami) i 11 (`Types/*`).
- **Porty w modułach nie-`Main`:** wymaga pełnego buildu Vite do weryfikacji; `elm-test` kompiluje moduły, ale nie dowodzi kontraktu JS.
- **Rozmiar diffu:** przeniesienie ~6000 linii wygląda jak przepisanie; recenzja powinna sprawdzać `git diff -M` (wykrywanie przeniesień) i zgodność mapy komunikatów, nie każdą linię.
- **Faza 10 (JS):** wspólny stan E2E, kolejność rejestracji handlerów po `Elm.Main.init` i zmienne modulowe (`activeSubscriptions`, `writtenHistoryKeys`) — przenosić po jednej domenie z przekazaniem kontekstu, nigdy przez import zwrotny do bootstrapu; po każdej domenie pełne `make e2e_test`.

## Migration Plan

1. Faza 0: `Ports.elm` + importy w `Main`; `make elm_test && make e2e_test && make build`.
2. Faza 1: moduły `Views/*`; `Main.view` deleguje; te same bramki.
3. Faza 2: helpery (`Navigation`, `Analytics`, `ModelSync`, `Hive/*`, `Ordering`, `decodeOrder*`); aktualizacja importów testów; te same bramki.
4. Faza 3: handlery `Update/*` domenami od najmniejszej (`System`, `Trello`, `Public`, `Auth`) do największej (`QueenRearing`, `Ulik`), po każdej domenie bramki; na końcu router w `Main` i usunięcie martwych importów. **Wykonane 2026-12-13:** 15 modułów handlerów (w tym późniejsze `BreedingEvaluation`, `Varroa`, `QueenRearingFilters`), ramiona 1:1 z poprzedniego `Main.updateModel`, `Main.elm` 951 linii, `make elm_test` 317/317.
5. Faza 4 (opcjonalnie): dekodery payloadów z `subscriptions` do `Types/Decoders.elm`; podział `Views/Modals.elm` jeśli >700 linii.
6. Faza 5: `QueenRearing/Domain.elm` → `QueenRearing/{Dates,Schedule,Occupancy,Batches,Analytics,Trello,Availability}.elm`; usunięcie `Domain.elm`, aktualizacja importów w `src` i testach.
7. Faza 6: `Views/QueenRearing.elm` → dyspozytor + `Views/QueenRearing/{BatchList,BatchTimeline,Calendar,Analytics,Export}.elm`.
8. Faza 7: sekcje `HiveDetail.elm` → `Views/{HiveNotes,WorkFramePanel,KorpusItem}.elm`.
9. Faza 8: reguły `Todo/Rules.elm` → `Todo/{HiveRules,UlikRules,QueenRearingRules}.elm`, agregator zostaje.
10. Faza 9: `I18n.elm` → `I18n/{Translations,Polish,English,Errors}.elm` + fasada bez zmiany API. **Zastąpiona 2026-12-13 przez `split-i18n-by-view` — nie realizować w tej zmianie.**
11. Faza 10: `index.js` → bootstrap + `js/*.mjs` per domena, po jednej domenie z pełnym E2E.
12. Faza 11 (osobno zatwierdzana): `Types/Core.elm` → typy domenowe + hub re-eksportujący; `Model`/`Msg` zostają w hubie.
13. Rollback per faza = revert commita fazy; brak migracji danych, więc nie ma stanu do cofania.
