# Design: Model Elm poukładany według widoków

## Context

Zobacz `proposal.md` — motywacja i decyzje potwierdzone w grill-me. Stan historyczny (2026-12-11): `Model` miał 167 pól. Stan przed implementacją (2026-12-20): `Model` był płaskim rekordem z 251 polami. Stan po implementacji: alias `Model` składa się z 15 nazwanych plastrów, których pola są wymienione w mapie poniżej. `Main.elm` jest po wydzieleniu handlerów i widoków, więc migracja może być prowadzona w małych modułach `Views/*` i `Update/*`. Widoki w `frontend/src/Views/*.elm` mają sygnatury `Translations -> Model -> Html Msg` (miejscami z `User`/rekordem info) i sięgają po pola o dowolnych prefiksach. Zarchiwizowana zmiana `refactor-main-module-split` ukończyła fazy 0–3 (`Ports`, `Views/*`, pomocniki, handlery `Update/*`) — niniejsza zmiana startuje po tych fazach, więc ścieżki dostępu zmienia się już w małych modułach właścicieli, a nie w monolitycznym `Main`.

Własność pól ustalono z faktycznych użyć (inspekcja `model.<pole>` we wszystkich plikach `frontend/src/**/*.elm`): pola formularzy/modali są używane niemal wyłącznie przez `Main` (który po splicie renderuje je przez `Views/Modals`) i widok-właściciela; pola `frameTypes`/`breedLines`/`enable*`/czasów hodowli edytuje widok ustawień, ale czytają je też listy i detale; `queenRearingData` czytają widoki hodowli, To-Do i Performance. To uzasadnia trójpodział `shell`/`data`/`config` + plastry per widok.

## Goals / Non-Goals

**Goals:**
- `Model` = kompozycja 15 nazwanych plastrów; każde z 251 pól bieżącego `Model` należy do dokładnie jednego plastra (mapa niżej).
- Jeden kanoniczny cache danych współdzielonych (`data`) — zero kopii per widok, zachowana semantyka `cross-view-data-sync`/`syncApiaryContents`/`refreshTodo`.
- Granica własności egzekwowana przeglądem: widok czyta stan efemeryczny wyłącznie z własnego plastra (+ jawne wyjątki `shell`/`data`/`config`).
- Migracja fazami per plaster, każda samodzielnie merge'owalna i zielona (`make elm_test` + `make e2e_test`).

**Non-Goals:**
- Brak podmodeli TEA, pod-`Msg`, `Html.map`, zmian sygnatur widoków/handlerów i konstruktorów `Msg`.
- Brak zmian w JS/portach, Firestore, regułach, indeksach, tekstach UI i `data-testid`.
- Brak przenoszenia typów plastrów do osobnych plików (to faza 11 splitu `Types/Core`) i brak przemianowywania pól *wewnątrz* plastrów (zob. decyzja 3) — osobna, opcjonalna kosmetyka poza zakresem.
- Brak bibliotek lensów/optyk. Elm nie pozwala użyć zagnieżdżonej ścieżki jako bazy rekordu aktualizacji, więc moduł `ModelUpdate` udostępnia jawne `update<Slice> : (SliceModel -> SliceModel) -> Model -> Model`; przykładowo `ModelUpdate.updateData (\data -> { data | hives = updated }) model`.

## Decisions

1. **Plastry jako nazwane rekordy-aliasy w `Types/Core.elm`** (`ShellModel`, `DataModel`, `ConfigModel`, `PerformanceModel`, …), a `Model` staje się rekordu kompozycji `{ shell : ShellModel, data : DataModel, … }`. Alternatywa „anonimowe rekordy inline w `Model`” odrzucona: brak nazwanych typów utrudnia sygnatury helperów w `Update/*` po splicie i testach. Alternatywa „osobny plik per plaster od razu” odrzucona: to zakres fazy 11 splitu `Types/Core`, a zmiana ma iść po fazach 0–3 splitu, nie po 11.
2. **Nazwy pól wewnątrz plastrów bez zmian w tej migracji** (np. `model.performance.performanceTab`). Ścieżki zmieniają się mechanicznie doklejając prefiks plastra; compiler Elm łapie każde przeoczone odwołanie, bo pole zniknęło z poziomu głównego. Skracanie nazw (`.tab`) jest kosmetyką o zerowej wartości funkcjonalnej, a podwaja ryzyko konfliktów merge przy równoległych zmianach funkcjonalnych — odłożone poza zakres (spec dopuszcza obie formy).
3. **Własność pola = widok/obszar, który je głównie czyta i zapisuje**; pola modali/formularzy przypisano widokowi inicjującemu operację, nie globalnemu agregatorowi `modalsView`. Wyjątki przekrojowe jawnie: `config` (lustro `UserSettings` edytowane w ustawieniach, czytane wszędzie), `shell.currentDate/currentEpoch` (zegar czytany przez To-Do/Performance/hodowlę/detale), `shell.expandedHiveSections` (używany przez obie karty detali), `shell.draggedOrderItem` (drag kolejności na trzech listach), `data.queenRearingLoaded` (czytany przez widok To-Do), `settings.expandedSettingsSections` (czytany też przez zasoby hodowli).
4. **Kolejność faz: fundament → listy → detale → przekrojowe → ustawienia/profile → strażnik.** Najpierw `shell`+`data`+`config`, bo ich pola dotykają `init`, `syncApiaryContents`, `refreshTodo` i niemal każdego handlera; potem plastry list (małe, z modalami), detali (notatki/ramka pracy/korpus), następnie `queenRearing`+`todo`+`performance`, dalej `commercialHive`+`matingApiary`, na końcu `publicProfile`+`settings`. Stan pośredni w trakcie fazy jest dopuszczalny tylko wewnątrz jednej fazy (kompilacja musi być zielona na jej końcu).
5. **Aktualizacje plastrów przez jawne helpery:** `ModelUpdate` aktualizuje pojedynczy plaster funkcją transformującą. Handlery `Update/*` nadal zwracają cały `Model`, a helper nie wprowadza zależności zewnętrznej ani lensów. Wrapper `update` w `Main` (analityka) niezmieniony poza ścieżkami `shell.viewState`.
6. **Strażnik końcowy** to powtarzalne sprawdzenie grep/kompilator: (a) brak odwołań `model.<dawnePole>` na poziomie głównym, (b) w plikach `Views/<Widok>.elm` brak odwołań do pól cudzego plastra poza wyjątkami z decyzji 3. Nie wprowadzamy nowego narzędzia — komendy lądują w `tasks.md` jako kroki weryfikacji fazy 6.

## Mapa pól `Model` → plaster (stan bieżący)

Źródło: `frontend/src/Types/Core.elm`, alias `Model` (251 pól na 2026-12-20). Każde pole przypisano dokładnie raz; klasyfikacja opiera się na faktycznych właścicielach w `Views/*`, handlerach `Update/*` i ustawieniach.

### `shell` — stan globalny aplikacji i uwierzytelnienia (25)
`authState`, `viewState`, `key`, `url`, `draggedOrderItem`, `suppressCardClick`, `errorMessage`, `successMessage`, `darkMode`, `language`, `showPrivacyPolicy`, `consentDecided`, `consentAnalytics`, `pendingDeepLink`, `webNfcSupported`, `baseUrl`, `nfcOperation`, `currentDate`, `currentEpoch`, `menuExpanded`, `previousPrimaryView`, `viewHistory`, `expandedHiveSections`, `accessEmail`, `accessAdminEmail`

### `data` — kanoniczny współdzielony cache danych (11)
`apiaries`, `apiariesLoaded`, `hives`, `hivesHasMore`, `ulikiHasMore`, `notesHasMore`, `uliki`, `notes`, `notesByHive`, `queenRearingData`, `queenRearingLoaded`

### `config` — konfiguracja użytkownika i modułów (25)
`frameTypes`, `ulikTypes`, `breedLines`, `hatchingToMatingDays`, `maxUlikHistoryLimit`, `enableTrutowiska`, `enablePasieczyskaTowarowe`, `enableQueenRearing`, `enableBreedingEvaluation`, `defaultGraftCount`, `starterDurationDays`, `isolationDay`, `emergenceDay`, `trelloApiKey`, `trelloToken`, `trelloBoardUrl`, `trelloBoardId`, `trelloListId`, `trelloListStarterId`, `trelloListFinisherId`, `trelloListIncubatorId`, `trelloListCompletedId`, `enableVarroaMonitoring`, `enablePollenTrapping`, `varroaThresholds`

### `apiaryList` — lista pasiek wraz z formularzami ustawień pasieki (15)
`showNewApiaryModal`, `newApiaryName`, `newApiaryType`, `newApiaryError`, `showEditApiaryModal`, `editApiaryNameInput`, `editApiaryVarroaMethodInput`, `editApiaryPollenBottomInput`, `editApiaryPollenTopInput`, `editApiaryPollenTrappingEnabled`, `editApiaryPollenError`, `editApiaryBulkPollenTrapInput`, `bulkPollenTrapConfirm`, `showDeleteApiaryModal`, `apiaryFilter`

### `hiveList` — lista uli towarowych i formularze CRUD (18)
`showNewHiveModal`, `newHiveName`, `newHiveError`, `newHiveType`, `newHiveFrameType`, `newHiveBroodFrameType`, `newHiveBroodFrameCount`, `newHiveMaxBroodFrames`, `newHiveHasSuper`, `newHiveSuperFrameType`, `newHiveSuperCount`, `newHiveSuperFrameCount`, `newHiveMaxSuperFrames`, `newHiveBreedLine`, `newHiveCustomBreedLine`, `showRenameHiveModal`, `renameHiveInput`, `showDeleteHiveModal`

### `hiveDetail` — karta ula: notatki, ramka pracy, ocena hodowlana, leczenie warrozy i szybkie akcje (31)
`draggedKorpusId`, `newNoteText`, `noteTagFilter`, `noteTagPickerNoteId`, `workFrameCutDate`, `workFrameSelectedSection`, `workFrameError`, `workFrameSaving`, `isDictating`, `dictationContext`, `editingNoteId`, `editNoteText`, `breedingEvaluationForm`, `breedingEvaluationHoneyFlows`, `breedingEvaluationErrors`, `breedingEvaluationSaving`, `breedingExportDialog`, `breedingExportBusy`, `varroaTreatmentType`, `varroaTreatmentDateFrom`, `varroaTreatmentDateTo`, `varroaTreatmentAmount`, `varroaTreatmentErrors`, `varroaTreatmentSaving`, `hiveDetailTab`, `hiveSpecialNotesHiveId`, `hiveSpecialNotesKind`, `hiveSpecialNotesStatus`, `actionPopup`, `actionError`, `actionReturnFocusTestId`

### `ulikList` — lista ulików / trutowisko i zapotrzebowanie matek (20)
`showNewUlikModal`, `newUlikName`, `newUlikError`, `newUlikHiveType`, `newUlikTypeChambers`, `showRenameUlikModal`, `renameUlikInput`, `showDeleteUlikModal`, `showMoveUlikModal`, `moveUlikTargetApiaryId`, `ulikFilter`, `ulikActionRequiredOnly`, `zapotrzebowanieLiczbaMatek`, `zapotrzebowanieTryb`, `zapotrzebowanieGrupa`, `zapotrzebowaniePunc`, `trutowskActiveTab`, `zapotrzebowanieWynik`, `zapotrzebowanieSearched`, `zapotrzebowanieBlad`

### `ulikDetail` — karta ulika i stan modala/komory (10)
`ulikDetailTab`, `activeUlikChamber`, `activeUlikModal`, `modalBreedLine`, `modalHatchDate`, `modalIntroducedDate`, `modalIsOpalitkovana`, `modalOpalitColor`, `modalOpalitNumber`, `ulikIntroDateError`

### `todo` — projekcja listy zadań (4)
`todoItems`, `todoTotalCount`, `todoUrgentCount`, `todoLoaded`

### `queenRearing` — hodowla matek: podwidoki, formularze i eksport (17)
`trelloExportingBatchId`, `queenRearingSubView`, `queenRearingResourcesTab`, `queenRearingCalendarWeekOffset`, `queenRearingBatchSearch`, `queenRearingBatchStatusFilter`, `queenRearingAnalyticsStartDate`, `queenRearingAnalyticsEndDate`, `queenRearingAnalyticsBreederId`, `queenRearingAvailabilityStartDate`, `queenRearingAvailabilityEndDate`, `queenRearingAvailabilitySelectedLines`, `queenRearingAvailabilityExpandedRows`, `queenRearingAvailabilityRangeNotice`, `queenRearingForm`, `combinePopup`, `editingQueenResource`

### `performance` — wydajność pasieki (4)
`performanceTab`, `performancePeriod`, `performanceApiaryId`, `performanceCacheKey`

### `publicProfile` — profil publiczny i katalog (19)
`publicProfile`, `publicProfileSlugInput`, `publicProfileNameInput`, `publicProfileDescriptionInput`, `publicProfileAddressInput`, `publicProfilePhoneInput`, `publicProfilePublishedInput`, `publicProfileLoading`, `publicProfileError`, `publicDirectory`, `publicDirectoryLoading`, `publicDirectoryError`, `publicDirectoryMapLocations`, `publicDirectoryMapPending`, `publicDirectoryMapFailed`, `publicProfilePhotoInput`, `publicProfilePhotoChanged`, `publicProfileMarkdownHtml`, `confirmPublicProfileSlugChange`

### `settings` — stan interfejsu ustawień, progów warrozy i usuwania konta (15)
`newFrameTypeInput`, `newUlikTypeInput`, `newBreedLineInput`, `varroaThresholdDraft`, `varroaThresholdError`, `varroaThresholdNotice`, `varroaThresholdTablesExpanded`, `trelloBoards`, `trelloLists`, `trelloBusy`, `activeSettingsTab`, `showAccountDeletion`, `deletionPhrase`, `deletionError`, `deletionBusy`

### `commercialHive` — podwidoki pasieki towarowej: warroza, pyłek i zbiory (36)
`commercialHiveSubView`, `varroaSelectedHiveId`, `varroaChartDateFrom`, `varroaChartDateTo`, `varroaMeasurements`, `varroaLoading`, `varroaError`, `varroaFormInsertionDate`, `varroaFormRemovalDate`, `varroaFormMiteCount`, `varroaFormBeeCount`, `varroaFormResultPreview`, `varroaFormError`, `varroaIgnoredCount`, `varroaLoadedApiaryId`, `varroaChartMethod`, `pollenFormDate`, `pollenFormGrams`, `pollenFormError`, `pollenSaving`, `pollenSelectedHiveId`, `pollenChartDateFrom`, `pollenChartDateTo`, `pollenCollections`, `pollenLoading`, `pollenError`, `pollenLoadedApiaryId`, `harvestSelectedHiveId`, `harvestHiddenHiveIds`, `harvestChartMode`, `harvestChartDateFrom`, `harvestChartDateTo`, `harvestCollections`, `harvestLoading`, `harvestError`, `harvestLoadedApiaryId`

### `matingApiary` — podwidok trutowiska (1)
`matingApiarySubView`
## Risks / Trade-offs

- [Przeoczone odwołanie do pola] → Kompilator Elm odrzuca nieistniejące pole; faza nie jest domknięta bez zielonych `make elm_test` i `make e2e_test`.
- [Konflikty merge z aktywnymi zmianami funkcjonalnymi edytującymi `Main.elm`/`Views/*`] → start dopiero po fazach 0–3 splitu, małe fazy per plaster, jedna gałąź na fazę; zmiana funkcjonalna w trakcie fazy jest przenoszona mechanicznie.
- [Literały `Model` w testach (np. `WorkFrameTest`)] → aktualizowane w tej samej fazie co plaster; asercje bez zmian.
- [Pogłębienie zagnieżdżenia utrudnia zapis wielopolowy] → akceptowalne: handlery domenowe po splicie przepisują cały plaster; brak lensów świadomie (brak zależności).
- [Rozmyta własność pól współdzielonych (`expandedHiveSections`, `config`)] → nazwane wyjątki w decyzji 3 i scenariuszu speca; strażnik fazy 6 sprawdza listę wyjątków, nie zero wyjątków.

## Migration Plan

1. **Faza 0 — koordynacja:** potwierdzenie ukończenia faz 0–3 zarchiwizowanej zmiany `refactor-main-module-split` oraz zamrożenie bieżącej mapy 251 pól jako listy kontrolnej.
2. **Faza 1 — fundament:** plastry `shell`, `data`, `config` (+ literał `init`, `syncApiaryContents`, `refreshTodo`).
3. **Faza 2 — listy:** `apiaryList`, `hiveList`, `ulikList` wraz z ich modalami/formularzami.
4. **Faza 3 — detale:** `hiveDetail`, `ulikDetail`.
5. **Faza 4 — przekrojowe:** `queenRearing`, `todo`, `performance`.
6. **Faza 5 — ustawienia i profil:** `publicProfile`, `settings`.
7. **Faza 6 — strażnik i domknięcie:** sprawdzenia grep z zadań, pełne `make all_test`, `CHANGELOG.md`, ocena czy `README.md` wymaga zmian (przewidywane: nie — refactor wewnętrzny).

Rollback: każda faza jest osobnym PR/merge'em; cofnięcie fazy przywraca poprzedni kształt `Model` bez wpływu na dane, bo plastry nie zmieniają serializacji portów ani Firestore.
