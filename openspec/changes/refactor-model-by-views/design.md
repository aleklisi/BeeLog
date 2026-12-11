# Design: Model Elm poukładany według widoków

## Context

Zobacz `proposal.md` — motywacja i decyzje potwierdzone w grill-me. Stan faktyczny (2026-12-11): `Model` to płaski rekord o **167 polach** w `frontend/src/Types/Core.elm:285-453`; `Main.elm` ma 7130 linii i jeden gigantyczny literał `Model` w `init` (linie 136–~320), ~258 aktualizacji `{ model | … }` oraz dyspozytor `view` (linia 5438) przekazujący cały `Model` do każdego widoku. Widoki w `frontend/src/Views/*.elm` mają sygnatury `Translations -> Model -> Html Msg` (miejscami z `User`/rekordem info) i sięgają po pola o dowolnych prefiksach. Aktywna zmiana `refactor-main-module-split` (fazy 0–3: `Ports`, `Views/*`, pomocniki, handlery `Update/*`) zakazuje zmian pól `Model` — niniejsza zmiana startuje dopiero po jej fazach 0–3, więc ścieżki dostępu zmienia się już w małych modułach właścicieli, a nie w monolitycznym `Main`.

Własność pól ustalono z faktycznych użyć (inspekcja `model.<pole>` we wszystkich plikach `frontend/src/**/*.elm`): pola formularzy/modali są używane niemal wyłącznie przez `Main` (który po splicie renderuje je przez `Views/Modals`) i widok-właściciela; pola `frameTypes`/`breedLines`/`enable*`/czasów hodowli edytuje widok ustawień, ale czytają je też listy i detale; `queenRearingData` czytają widoki hodowli, To-Do i Performance. To uzasadnia trójpodział `shell`/`data`/`config` + plastry per widok.

## Goals / Non-Goals

**Goals:**
- `Model` = kompozycja 13 nazwanych plastrów; każde z 167 dotychczasowych pól należy do dokładnie jednego plastra (mapa niżej).
- Jeden kanoniczny cache danych współdzielonych (`data`) — zero kopii per widok, zachowana semantyka `cross-view-data-sync`/`syncApiaryContents`/`refreshTodo`.
- Granica własności egzekwowana przeglądem: widok czyta stan efemeryczny wyłącznie z własnego plastra (+ jawne wyjątki `shell`/`data`/`config`).
- Migracja fazami per plaster, każda samodzielnie merge'owalna i zielona (`make elm_test` + `make e2e_test`).

**Non-Goals:**
- Brak podmodeli TEA, pod-`Msg`, `Html.map`, zmian sygnatur widoków/handlerów i konstruktorów `Msg`.
- Brak zmian w JS/portach, Firestore, regułach, indeksach, tekstach UI i `data-testid`.
- Brak przenoszenia typów plastrów do osobnych plików (to faza 11 splitu `Types/Core`) i brak przemianowywania pól *wewnątrz* plastrów (zob. decyzja 3) — osobna, opcjonalna kosmetyka poza zakresem.
- Brak bibliotek lensów/optyk do aktualizacji zagnieżdżonych rekordów; idiomatyka `{ model | performance = { model.performance | tab = … } }` wystarcza.

## Decisions

1. **Plastry jako nazwane rekordy-aliasy w `Types/Core.elm`** (`ShellModel`, `DataModel`, `ConfigModel`, `PerformanceModel`, …), a `Model` staje się rekordu kompozycji `{ shell : ShellModel, data : DataModel, … }`. Alternatywa „anonimowe rekordy inline w `Model`” odrzucona: brak nazwanych typów utrudnia sygnatury helperów w `Update/*` po splicie i testach. Alternatywa „osobny plik per plaster od razu” odrzucona: to zakres fazy 11 splitu `Types/Core`, a zmiana ma iść po fazach 0–3 splitu, nie po 11.
2. **Nazwy pól wewnątrz plastrów bez zmian w tej migracji** (np. `model.performance.performanceTab`). Ścieżki zmieniają się mechanicznie doklejając prefiks plastra; compiler Elm łapie każde przeoczone odwołanie, bo pole zniknęło z poziomu głównego. Skracanie nazw (`.tab`) jest kosmetyką o zerowej wartości funkcjonalnej, a podwaja ryzyko konfliktów merge przy równoległych zmianach funkcjonalnych — odłożone poza zakres (spec dopuszcza obie formy).
3. **Własność pola = widok/obszar, który je głównie czyta i zapisuje**; pola modali/formularzy przypisano widokowi inicjującemu operację, nie globalnemu agregatorowi `modalsView`. Wyjątki przekrojowe jawnie: `config` (lustro `UserSettings` edytowane w ustawieniach, czytane wszędzie), `shell.currentDate/currentEpoch` (zegar czytany przez To-Do/Performance/hodowlę/detale), `shell.expandedHiveSections` (używany przez obie karty detali), `shell.draggedOrderItem` (drag kolejności na trzech listach), `data.queenRearingLoaded` (czytany przez widok To-Do), `settings.expandedSettingsSections` (czytany też przez zasoby hodowli).
4. **Kolejność faz: fundament → listy → detale → przekrojowe → ustawienia/profile → strażnik.** Najpierw `shell`+`data`+`config`, bo ich pola dotykają `init`, `syncApiaryContents`, `refreshTodo` i niemal każdego handlera; potem plastry list (małe, z modalami), detali (notatki/ramka pracy/korpus), następnie `queenRearing`+`todo`+`performance`, na końcu `publicProfile`+`settings`. Stan pośredni w trakcie fazy jest dopuszczalny tylko wewnątrz jednej fazy (kompilacja musi być zielona na jej końcu).
5. **Aktualizacje zagnieżdżone bez helperów abstrakcji:** handlery `Update/*` (po splicie) nadal zwracają cały `Model`; wewnątrz handlera domeny przepisywany jest jej plaster. Wrapper `update` w `Main` (analityka) niezmieniony poza ścieżkami `shell.viewState`.
6. **Strażnik końcowy** to powtarzalne sprawdzenie grep/kompilator: (a) brak odwołań `model.<dawnePole>` na poziomie głównym, (b) w plikach `Views/<Widok>.elm` brak odwołań do pól cudzego plastra poza wyjątkami z decyzji 3. Nie wprowadzamy nowego narzędzia — komendy lądują w `tasks.md` jako kroki weryfikacji fazy 6.

## Mapa pól Model → plaster (stan wyjściowy pomiaru)

Każde pole występuje dokładnie raz. Nazwy po lewej to pola sprzed migracji (`Types/Core.elm:285-453`).

### `shell` — stan globalny aplikacji (21)
`authState`, `viewState`, `draggedOrderItem`, `suppressCardClick`, `errorMessage`, `successMessage`, `darkMode`, `language`, `showPrivacyPolicy`, `consentDecided`, `consentAnalytics`, `pendingDeepLink`, `webNfcSupported`, `baseUrl`, `nfcOperation`, `currentDate`, `currentEpoch`, `menuExpanded`, `previousPrimaryView`, `viewHistory`, `expandedHiveSections`

### `data` — kanoniczny cache współdzielony (11)
`apiaries`, `apiariesLoaded`, `hives`, `hivesHasMore`, `ulikiHasMore`, `notesHasMore`, `uliki`, `notes`, `notesByHive`, `queenRearingData`, `queenRearingLoaded`

### `config` — lustro `UserSettings` (21)
`frameTypes`, `ulikTypes`, `breedLines`, `hatchingToMatingDays`, `maxUlikHistoryLimit`, `enableTrutowiska`, `enablePasieczyskaTowarowe`, `enableQueenRearing`, `defaultGraftCount`, `starterDurationDays`, `isolationDay`, `emergenceDay`, `trelloApiKey`, `trelloToken`, `trelloBoardUrl`, `trelloBoardId`, `trelloListId`, `trelloListStarterId`, `trelloListFinisherId`, `trelloListIncubatorId`, `trelloListCompletedId`

### `apiaryList` — lista pasiek (7)
`showNewApiaryModal`, `newApiaryName`, `newApiaryType`, `showEditApiaryModal`, `editApiaryNameInput`, `showDeleteApiaryModal`, `apiaryFilter`

### `hiveList` — lista uli towarowych / `PasieczyskoTowarowe` (15)
`showNewHiveModal`, `newHiveName`, `newHiveType`, `newHiveFrameType`, `newHiveBroodFrameType`, `newHiveBroodFrameCount`, `newHiveMaxBroodFrames`, `newHiveHasSuper`, `newHiveSuperFrameType`, `newHiveSuperCount`, `newHiveSuperFrameCount`, `newHiveMaxSuperFrames`, `showRenameHiveModal`, `renameHiveInput`, `showDeleteHiveModal`

### `hiveDetail` — karta ula: notatki, tagi, dyktowanie, ramka pracy, korpusy (12)
`draggedKorpusId`, `newNoteText`, `noteTagFilter`, `noteTagPickerNoteId`, `workFrameCutDate`, `workFrameSelectedSection`, `workFrameError`, `workFrameSaving`, `isDictating`, `dictationContext`, `editingNoteId`, `editNoteText`

### `ulikList` — lista ulików / `Trutowisko` + zapotrzebowanie matek (18)
`showNewUlikModal`, `newUlikName`, `newUlikHiveType`, `showRenameUlikModal`, `renameUlikInput`, `showDeleteUlikModal`, `showMoveUlikModal`, `moveUlikTargetApiaryId`, `ulikFilter`, `ulikActionRequiredOnly`, `zapotrzebowanieLiczbaMatek`, `zapotrzebowanieTryb`, `zapotrzebowanieGrupa`, `zapotrzebowaniePunc`, `zapotrzebowanieExpanded`, `zapotrzebowanieWynik`, `zapotrzebowanieSearched`, `zapotrzebowanieBlad`

### `ulikDetail` — karta ulika: modal stanów (8)
`activeUlikModal`, `modalBreedLine`, `modalHatchDate`, `modalIntroducedDate`, `modalIsOpalitkovana`, `modalOpalitColor`, `modalOpalitNumber`, `ulikIntroDateError`

### `todo` — projekcja listy do zrobienia (4)
`todoItems`, `todoTotalCount`, `todoUrgentCount`, `todoLoaded`

### `queenRearing` — hodowla matek: podwidoki i formularze (16)
`queenRearingSubView`, `queenRearingCalendarWeekOffset`, `queenRearingBatchSearch`, `queenRearingBatchStatusFilter`, `queenRearingAnalyticsStartDate`, `queenRearingAnalyticsEndDate`, `queenRearingAnalyticsBreederId`, `queenRearingAvailabilityStartDate`, `queenRearingAvailabilityEndDate`, `queenRearingAvailabilitySelectedLines`, `queenRearingAvailabilityExpandedRows`, `queenRearingAvailabilityRangeNotice`, `queenRearingForm`, `combinePopup`, `editingQueenResource`, `trelloExportingBatchId`

### `performance` — wydajność pasieki (4)
`performanceTab`, `performancePeriod`, `performanceApiaryId`, `performanceCacheKey`

### `publicProfile` — profil publiczny i katalog (19)
`publicProfile`, `publicProfileSlugInput`, `publicProfileNameInput`, `publicProfileDescriptionInput`, `publicProfileAddressInput`, `publicProfilePhoneInput`, `publicProfilePublishedInput`, `publicProfileLoading`, `publicProfileError`, `publicDirectory`, `publicDirectoryLoading`, `publicDirectoryError`, `publicDirectoryMapLocations`, `publicDirectoryMapPending`, `publicDirectoryMapFailed`, `publicProfilePhotoInput`, `publicProfilePhotoChanged`, `publicProfileMarkdownHtml`, `confirmPublicProfileSlugChange`

### `settings` — edycja ustawień i usuwanie konta (11)
`newFrameTypeInput`, `newUlikTypeInput`, `newBreedLineInput`, `trelloBoards`, `trelloLists`, `trelloBusy`, `expandedSettingsSections`, `showAccountDeletion`, `deletionPhrase`, `deletionError`, `deletionBusy`

## Risks / Trade-offs

- [Przeoczone odwołanie do pola] → Kompilator Elm odrzuca nieistniejące pole; faza nie jest domknięta bez zielonych `make elm_test` i `make e2e_test`.
- [Konflikty merge z aktywnymi zmianami funkcjonalnymi edytującymi `Main.elm`/`Views/*`] → start dopiero po fazach 0–3 splitu, małe fazy per plaster, jedna gałąź na fazę; zmiana funkcjonalna w trakcie fazy jest przenoszona mechanicznie.
- [Literały `Model` w testach (np. `WorkFrameTest`)] → aktualizowane w tej samej fazie co plaster; asercje bez zmian.
- [Pogłębienie zagnieżdżenia utrudnia zapis wielopolowy] → akceptowalne: handlery domenowe po splicie przepisują cały plaster; brak lensów świadomie (brak zależności).
- [Rozmyta własność pól współdzielonych (`expandedHiveSections`, `config`)] → nazwane wyjątki w decyzji 3 i scenariuszu speca; strażnik fazy 6 sprawdza listę wyjątków, nie zero wyjątków.

## Migration Plan

1. **Faza 0 — koordynacja:** aktualizacja zmiany `refactor-main-module-split` (zniesienie zakazu zmian `Model` po jej fazach 0–3) oraz zamrożenie mapy pól powyżej jako listy kontrolnej.
2. **Faza 1 — fundament:** plastry `shell`, `data`, `config` (+ literał `init`, `syncApiaryContents`, `refreshTodo`).
3. **Faza 2 — listy:** `apiaryList`, `hiveList`, `ulikList` wraz z ich modalami/formularzami.
4. **Faza 3 — detale:** `hiveDetail`, `ulikDetail`.
5. **Faza 4 — przekrojowe:** `queenRearing`, `todo`, `performance`.
6. **Faza 5 — ustawienia i profil:** `publicProfile`, `settings`.
7. **Faza 6 — strażnik i domknięcie:** sprawdzenia grep z zadań, pełne `make all_test`, `CHANGELOG.md`, ocena czy `README.md` wymaga zmian (przewidywane: nie — refactor wewnętrzny).

Rollback: każda faza jest osobnym PR/merge'em; cofnięcie fazy przywraca poprzedni kształt `Model` bez wpływu na dane, bo plastry nie zmieniają serializacji portów ani Firestore.
