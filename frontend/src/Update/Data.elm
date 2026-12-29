module Update.Data exposing (updateData)

import ModelUpdate
import Dict
import ModelSync exposing (..)
import Navigation exposing (NavigationHistoryMode(..), applyNavigation, dataLoadCommandsForView, loadVarroaTreatmentsCmds, postAuthViewForUrl)
import Ports exposing (..)
import QueenRearing.Batches as Batches
import Types.Core exposing (..)
import Types.Language exposing (..)
import Types.User exposing (..)
import Varroa.Thresholds as VarroaThresholds


updateData : Msg -> Model -> Maybe ( Model, Cmd Msg )
updateData msg model =
    case msg of
        AuthStateUpdated { uid, email } ->
            Just
                (if uid == "" then
                    ( (ModelUpdate.updateData (\sliceDataUpdate349 -> { sliceDataUpdate349 | apiaries = [], notes = [], notesByHive = Dict.empty }) (ModelUpdate.updateShell (\sliceShellUpdate818 -> { sliceShellUpdate818 | authState = LoggedOut, authResolved = True, viewState = if isPublicView model.shell.viewState then
                                model.shell.viewState

                            else
                                LoginView, viewHistory = [], accessEmail = "", accessAdminEmail = "" }) (model)))
                    , Cmd.none
                    )

                 else
                    let
                        user =
                            { uid = uid, email = email }

                        targetView =
                            postAuthViewForUrl model.shell.url

                        nextModel =
                            ModelUpdate.updateData (\sliceDataUpdate348 -> { sliceDataUpdate348 | apiaries = [], notes = [], notesByHive = Dict.empty, apiariesLoaded = False, queenRearingLoaded = False })
                                (ModelUpdate.updateShell (\sliceShellUpdate817 -> { sliceShellUpdate817 | authState = LoggedIn user, authResolved = True, viewState = targetView, previousPrimaryView = Nothing, viewHistory = [], accessEmail = "", accessAdminEmail = "" })
                                    (ModelUpdate.updateTodo (\sliceTodoUpdate11 -> { sliceTodoUpdate11 | todoItems = [], todoTotalCount = 0, todoUrgentCount = 0, todoLoaded = False }) model)
                                )

                        pendingCmd =
                            case model.shell.pendingDeepLink of
                                Just (PendingHive { apiaryId, hiveId }) ->
                                    jsLoadHives { apiaryId = apiaryId, deepLinkId = hiveId }

                                Just (PendingUlik { apiaryId, ulikId }) ->
                                    jsLoadUliki { apiaryId = apiaryId, deepLinkId = ulikId }

                                _ ->
                                    Cmd.none
                    in
                    ( nextModel
                    , Cmd.batch
                        [ jsLoadUserSettings { uid = uid, email = email }
                        , dataLoadCommandsForView targetView nextModel
                        , pendingCmd
                        ]
                    )
                )

        LoadApiariesData uid ->
            Just
                ( model
                , jsLoadApiaries uid
                )

        LoadApiariesDetails ->
            Just
                ( model, jsLoadApiariesDetails () )

        HivesHasMoreChanged hasMore ->
            Just
                ( (ModelUpdate.updateData (\sliceDataUpdate346 -> { sliceDataUpdate346 | hivesHasMore = hasMore }) (model)), Cmd.none )

        UlikiHasMoreChanged hasMore ->
            Just
                ( (ModelUpdate.updateData (\sliceDataUpdate343 -> { sliceDataUpdate343 | ulikiHasMore = hasMore }) (model)), Cmd.none )

        NotesHasMoreChanged hasMore ->
            Just
                ( (ModelUpdate.updateData (\sliceDataUpdate339 -> { sliceDataUpdate339 | notesHasMore = hasMore }) (model)), Cmd.none )

        LoadMoreHives ->
            Just
                (case model.shell.viewState of
                    HiveListView { apiaryId } ->
                        ( model, jsLoadMoreHives { apiaryId = apiaryId } )

                    _ ->
                        ( model, Cmd.none )
                )

        LoadMoreUliki ->
            Just
                (case model.shell.viewState of
                    UlikListView { apiaryId } ->
                        ( model, jsLoadMoreUliki { apiaryId = apiaryId } )

                    _ ->
                        ( model, Cmd.none )
                )

        LoadMoreNotes ->
            Just
                (case model.shell.viewState of
                    HiveDetailView { apiaryId, hiveId } ->
                        ( model, jsLoadMoreNotes { apiaryId = apiaryId, hiveId = hiveId } )

                    _ ->
                        ( model, Cmd.none )
                )

        UserSettingsReceived result ->
            Just
                (case result of
                    Ok settings ->
                        let
                            nextModel =
                                (ModelUpdate.updateConfig (\sliceConfigUpdate417 -> { sliceConfigUpdate417 | frameTypes = settings.frameTypes, ulikTypes = settings.ulikTypes, breedLines = settings.breedLines, hatchingToMatingDays = settings.hatchingToMatingDays, maxUlikHistoryLimit = settings.maxUlikHistoryLimit, enableTrutowiska = settings.enableTrutowiska, enablePasieczyskaTowarowe = settings.enablePasieczyskaTowarowe,                                  enableQueenRearing = settings.enableQueenRearing, enableBreedingEvaluation = settings.enableBreedingEvaluation, enableFeedingWintering = settings.enableFeedingWintering, enableVarroaMonitoring = settings.enableVarroaMonitoring, enablePollenTrapping = settings.enablePollenTrapping, varroaThresholds = settings.varroaThresholds, defaultGraftCount = settings.defaultGraftCount, starterDurationDays = settings.starterDurationDays, isolationDay = settings.isolationDay, emergenceDay = settings.emergenceDay, trelloApiKey = settings.trelloApiKey, trelloToken = settings.trelloToken, trelloBoardUrl = settings.trelloBoardUrl, trelloBoardId = settings.trelloBoardId, trelloListId = settings.trelloListId, trelloListStarterId = settings.trelloListStarterId, trelloListFinisherId = settings.trelloListFinisherId, trelloListIncubatorId = settings.trelloListIncubatorId, trelloListCompletedId = settings.trelloListCompletedId }) (ModelUpdate.updateShell (\sliceShellUpdate809 -> { sliceShellUpdate809 | darkMode = settings.darkMode, language = settings.language }) ((ModelUpdate.updateSettings (\sliceSettingsUpdate247 -> { sliceSettingsUpdate247 | varroaThresholdDraft = VarroaThresholds.draftFromThresholds (settings.language == EN) settings.varroaThresholds, varroaThresholdError = Nothing, varroaThresholdNotice = Nothing, varroaThresholdTablesExpanded = [] }) (model)))))

                        in
                        ( refreshTodo nextModel, Cmd.none )

                    Err _ ->
                        ( model, Cmd.none )
                )

        HashChanged hash ->
            Just
                (if String.startsWith "#hive/" hash then
                    let
                        parts =
                            String.split "/" hash
                    in
                    case ( List.head (List.drop 1 parts), List.head (List.drop 2 parts) ) of
                        ( Just apiaryId, Just hiveId ) ->
                            case model.shell.authState of
                                LoggedIn _ ->
                                    ( (ModelUpdate.updateShell (\sliceShellUpdate806 -> { sliceShellUpdate806 | pendingDeepLink = Just (PendingHive { apiaryId = apiaryId, hiveId = hiveId }) }) (model))
                                    , jsLoadHives { apiaryId = apiaryId, deepLinkId = hiveId }
                                    )

                                LoggedOut ->
                                    ( (ModelUpdate.updateShell (\sliceShellUpdate802 -> { sliceShellUpdate802 | pendingDeepLink = Just (PendingHive { apiaryId = apiaryId, hiveId = hiveId }) }) (model)), Cmd.none )

                        _ ->
                            ( model, Cmd.none )

                 else if String.startsWith "#ulik/" hash then
                    let
                        parts =
                            String.split "/" hash
                    in
                    case ( List.head (List.drop 1 parts), List.head (List.drop 2 parts) ) of
                        ( Just apiaryId, Just ulikId ) ->
                            case model.shell.authState of
                                LoggedIn _ ->
                                    ( (ModelUpdate.updateShell (\sliceShellUpdate797 -> { sliceShellUpdate797 | pendingDeepLink = Just (PendingUlik { apiaryId = apiaryId, ulikId = ulikId }) }) (model))
                                    , jsLoadUliki { apiaryId = apiaryId, deepLinkId = ulikId }
                                    )

                                LoggedOut ->
                                    ( (ModelUpdate.updateShell (\sliceShellUpdate791 -> { sliceShellUpdate791 | pendingDeepLink = Just (PendingUlik { apiaryId = apiaryId, ulikId = ulikId }) }) (model)), Cmd.none )

                        _ ->
                            ( model, Cmd.none )

                 else if String.startsWith "#apiary/" hash then
                    let
                        apiaryId =
                            String.dropLeft (String.length "#apiary/") hash
                    in
                    if String.trim apiaryId == "" || String.contains "/" apiaryId then
                        ( model, Cmd.none )

                    else
                        case model.shell.authState of
                            LoggedIn _ ->
                                if model.data.apiariesLoaded then
                                    openApiaryDeepLink apiaryId model

                                else
                                    ( (ModelUpdate.updateShell (\sliceShellUpdate784 -> { sliceShellUpdate784 | pendingDeepLink = Just (PendingApiary apiaryId) }) (model)), Cmd.none )

                            LoggedOut ->
                                ( (ModelUpdate.updateShell (\sliceShellUpdate776 -> { sliceShellUpdate776 | pendingDeepLink = Just (PendingApiary apiaryId) }) (model)), Cmd.none )

                 else if String.startsWith "#breeding-frame/" hash then
                    let
                        frameKey =
                            String.dropLeft (String.length "#breeding-frame/") hash
                    in
                    if String.trim frameKey == "" then
                        ( model, Cmd.none )

                    else
                        case model.shell.authState of
                            LoggedIn _ ->
                                let
                                    target =
                                        case Batches.resolveBreedingFrameNfcTarget frameKey model.data.queenRearingData.breedingFrames model.data.queenRearingData.rearingBatches of
                                            Batches.TargetBatch batchId ->
                                                QueenRearingBatchView batchId

                                            Batches.TargetSeriesList ->
                                                QueenRearingView
                                in
                                applyNavigation RecordView
                                    target
                                    (ModelUpdate.updateShell (\sliceShellUpdate767 -> { sliceShellUpdate767 | pendingDeepLink = Nothing }) ((ModelUpdate.updateQueenRearing (\sliceQueenRearingUpdate58 -> { sliceQueenRearingUpdate58 | queenRearingSubView = QRSubViewList }) (model))))

                            LoggedOut ->
                                ( (ModelUpdate.updateShell (\sliceShellUpdate757 -> { sliceShellUpdate757 | pendingDeepLink = Just (PendingBreedingFrame frameKey) }) (model)), Cmd.none )

                 else
                    ( model, Cmd.none )
                )

        ApiariesDecoded result ->
            Just
                (case result of
                    Ok apiaries ->
                        let
                            -- Payloads from the counters-based apiary list carry
                            -- empty child lists; preserve the cached children so
                            -- cross-view navigation keeps the current model data
                            -- until the child listener delivers its snapshot.
                            keepOrReplace current replacement =
                                if List.isEmpty replacement then
                                    current

                                else
                                    replacement

                            mergeApiaries current incoming =
                                List.map
                                    (\inc ->
                                        let
                                            existing =
                                                current
                                                    |> List.filter (\a -> a.id == inc.id)
                                                    |> List.head
                                        in
                                        { inc
                                            | nfcLink = model.shell.baseUrl ++ "#apiary/" ++ inc.id
                                            , uliki =
                                                case existing of
                                                    Just e ->
                                                        keepOrReplace e.uliki inc.uliki

                                                    Nothing ->
                                                        inc.uliki
                                            , hives =
                                                case existing of
                                                    Just e ->
                                                        keepOrReplace e.hives inc.hives

                                                    Nothing ->
                                                        inc.hives
                                        }
                                    )
                                    incoming

                            ownedWithLinks =
                                mergeApiaries model.data.apiaries apiaries

                            loadedModel =
                                refreshTodo
                                    (ModelUpdate.updateData (\sliceDataUpdate289 -> { sliceDataUpdate289 | apiaries = ownedWithLinks, apiariesLoaded = True }) (model))
                        in
                        case model.shell.pendingDeepLink of
                            Just (PendingApiary apiaryId) ->
                                openApiaryDeepLink apiaryId loadedModel

                            _ ->
                                if model.shell.viewState == TodoView then
                                    ( loadedModel, loadVarroaTreatmentsCmds loadedModel )

                                else
                                    ( loadedModel, Cmd.none )

                    Err err ->
                        ( (ModelUpdate.updateData (\sliceDataUpdate283 -> { sliceDataUpdate283 | apiariesLoaded = True }) (ModelUpdate.updateShell (\sliceShellUpdate735 -> { sliceShellUpdate735 | errorMessage = Just ("Błąd dekodowania pasieczysk: " ++ err) }) (model))), Cmd.none )
                )

        WebNfcSupportChanged supported ->
            Just
                ( (ModelUpdate.updateShell (\sliceShellUpdate723 -> { sliceShellUpdate723 | webNfcSupported = supported }) (model)), Cmd.none )

        NfcOperationChanged operation ->
            Just
                ( (ModelUpdate.updateShell (\sliceShellUpdate710 -> { sliceShellUpdate710 | nfcOperation = operation }) (model)), Cmd.none )

        HivesDecoded result ->
            Just
                (case result of
                    Ok list ->
                        let
                            targetApiaryId =
                                case List.head list of
                                    Just hive ->
                                        hive.apiaryId

                                    Nothing ->
                                        case model.shell.viewState of
                                            HiveListView info ->
                                                info.apiaryId

                                            HiveDetailView info ->
                                                info.apiaryId

                                            _ ->
                                                ""

                            updatedApiaries =
                                List.map
                                    (\apiary ->
                                        if apiary.id == targetApiaryId then
                                            { apiary | hives = list }

                                        else
                                            apiary
                                    )
                                    model.data.apiaries

                            ( updatedModel, extraCmd ) =
                                case ( model.shell.authState, model.shell.pendingDeepLink ) of
                                    ( LoggedIn _, Just (PendingHive { apiaryId, hiveId }) ) ->
                                        let
                                            maybeHive =
                                                List.head (List.filter (\h -> h.id == hiveId) list)

                                            hiveName =
                                                Maybe.withDefault "" (Maybe.map .name maybeHive)

                                            actualApiaryId =
                                                case maybeHive of
                                                    Just h ->
                                                        if h.apiaryId /= "" then
                                                            h.apiaryId

                                                        else
                                                            apiaryId

                                                    Nothing ->
                                                        apiaryId
                                        in
                                        ( (ModelUpdate.updateData (\sliceDataUpdate262 -> { sliceDataUpdate262 | hives = list, apiaries = updatedApiaries }) (ModelUpdate.updateShell (\sliceShellUpdate696 -> { sliceShellUpdate696 | pendingDeepLink = Nothing, viewState = HiveDetailView { apiaryId = actualApiaryId, hiveId = hiveId, hiveName = hiveName } }) ((ModelUpdate.updatePerformance (\slicePerformanceUpdate164 -> { slicePerformanceUpdate164 | performanceCacheKey = "" }) (ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate486 -> { sliceHiveDetailUpdate486 | noteTagFilter = Nothing, noteTagPickerNoteId = Nothing }) (model))))))
                                        , jsLoadNotes { apiaryId = actualApiaryId, hiveId = hiveId }
                                        )

                                    _ ->
                                        ( (ModelUpdate.updateData (\sliceDataUpdate254 -> { sliceDataUpdate254 | hives = list, apiaries = updatedApiaries }) ((ModelUpdate.updatePerformance (\slicePerformanceUpdate163 -> { slicePerformanceUpdate163 | performanceCacheKey = "" }) (model)))), Cmd.none )
                        in
                        ( refreshTodo updatedModel, extraCmd )

                    Err err ->
                        ( (ModelUpdate.updateShell (\sliceShellUpdate666 -> { sliceShellUpdate666 | errorMessage = Just ("Błąd dekodowania uli: " ++ err) }) (model)), Cmd.none )
                )

        UlikiDecoded result ->
            Just
                (case result of
                    Ok list ->
                        let
                            targetApiaryId =
                                case List.head list of
                                    Just ulik ->
                                        ulik.apiaryId

                                    Nothing ->
                                        case model.shell.viewState of
                                            UlikListView info ->
                                                info.apiaryId

                                            UlikDetailView info ->
                                                info.apiaryId

                                            _ ->
                                                ""

                            updatedApiaries =
                                List.map
                                    (\apiary ->
                                        if apiary.id == targetApiaryId then
                                            { apiary | uliki = list }

                                        else
                                            apiary
                                    )
                                    model.data.apiaries

                            ( updatedModel, extraCmd ) =
                                case ( model.shell.authState, model.shell.pendingDeepLink ) of
                                    ( LoggedIn _, Just (PendingUlik { apiaryId, ulikId }) ) ->
                                        let
                                            maybeUlik =
                                                List.head (List.filter (\u -> u.id == ulikId) list)

                                            ulikName =
                                                Maybe.withDefault "" (Maybe.map .name maybeUlik)

                                            actualApiaryId =
                                                case maybeUlik of
                                                    Just u ->
                                                        if u.apiaryId /= "" then
                                                            u.apiaryId

                                                        else
                                                            apiaryId

                                                    Nothing ->
                                                        apiaryId
                                        in
                                        ( (ModelUpdate.updateData (\sliceDataUpdate236 -> { sliceDataUpdate236 | uliki = list, apiaries = updatedApiaries }) (ModelUpdate.updateShell (\sliceShellUpdate650 -> { sliceShellUpdate650 | pendingDeepLink = Nothing, viewState = UlikDetailView { apiaryId = actualApiaryId, ulikId = ulikId, ulikName = ulikName } }) ((ModelUpdate.updatePerformance (\slicePerformanceUpdate161 -> { slicePerformanceUpdate161 | performanceCacheKey = "" }) (model)))))
                                        , Cmd.none
                                        )

                                    _ ->
                                        ( (ModelUpdate.updateData (\sliceDataUpdate226 -> { sliceDataUpdate226 | uliki = list, apiaries = updatedApiaries }) ((ModelUpdate.updatePerformance (\slicePerformanceUpdate158 -> { slicePerformanceUpdate158 | performanceCacheKey = "" }) (model)))), Cmd.none )

                            ( evaluatedModel, autoCmd ) =
                                evaluateModelUliki updatedModel
                        in
                        ( refreshTodo evaluatedModel, Cmd.batch [ extraCmd, autoCmd ] )

                    Err err ->
                        ( (ModelUpdate.updateShell (\sliceShellUpdate616 -> { sliceShellUpdate616 | errorMessage = Just ("Błąd dekodowania ulików weselnych: " ++ err) }) (model)), Cmd.none )
                )

        CurrentDateReceived dateStr ->
            Just
                (evaluateModelUliki (refreshTodo (ModelUpdate.updateShell (\sliceShellUpdate598 -> { sliceShellUpdate598 | currentDate = dateStr }) (model))))

        CurrentEpochReceived epoch ->
            Just
                ( refreshTodo (ModelUpdate.updateShell (\sliceShellUpdate579 -> { sliceShellUpdate579 | currentEpoch = epoch }) (model)), Cmd.none )

        NoOp ->
            Just
                ( model, Cmd.none )

        NotesDecoded result ->
            Just
                (case result of
                    Ok loaded ->
                        let
                            baseModel =
                                refreshTodo (ModelUpdate.updateData (\sliceDataUpdate182 -> { sliceDataUpdate182 | notes = loaded.notes, notesByHive = Dict.insert loaded.hiveId loaded.notes model.data.notesByHive }) ((ModelUpdate.updatePerformance (\slicePerformanceUpdate154 -> { slicePerformanceUpdate154 | performanceCacheKey = "" }) (model))))

                            feedingModel =
                                if model.commercialHive.feedingNotesLoadedApiaryId == Just loaded.apiaryId then
                                    let
                                        hiveIds =
                                            model.data.hives
                                                |> List.filter (\hive -> hive.apiaryId == loaded.apiaryId)
                                                |> List.map .id

                                        newIds =
                                            List.foldl
                                                (\id acc ->
                                                    if List.member id acc then
                                                        acc

                                                    else
                                                        acc ++ [ id ]
                                                )
                                                model.commercialHive.feedingLoadedHiveIds
                                                [ loaded.hiveId ]

                                        allLoaded =
                                            List.all (\id -> List.member id newIds) hiveIds
                                    in
                                    ModelUpdate.updateCommercialHive (\slice -> { slice | feedingLoadedHiveIds = newIds, feedingNotesLoading = not allLoaded }) baseModel

                                else
                                    baseModel
                        in
                        ( feedingModel, Cmd.none )

                    Err err ->
                        ( (ModelUpdate.updateShell (\sliceShellUpdate539 -> { sliceShellUpdate539 | errorMessage = Just ("Błąd dekodowania notatek: " ++ err) }) (model)), Cmd.none )
                )

        HandleError err ->
            Just
                (let
                    recoveryCmd =
                        case model.shell.viewState of
                            HiveListView { apiaryId } ->
                                jsLoadHives { apiaryId = apiaryId, deepLinkId = "" }

                            HiveDetailView { apiaryId, hiveId } ->
                                jsLoadHives { apiaryId = apiaryId, deepLinkId = hiveId }

                            UlikListView { apiaryId } ->
                                jsLoadUliki { apiaryId = apiaryId, deepLinkId = "" }

                            UlikDetailView { apiaryId, ulikId } ->
                                jsLoadUliki { apiaryId = apiaryId, deepLinkId = ulikId }

                            _ ->
                                Cmd.none
                 in
                 ( (ModelUpdate.updateShell (\sliceShellUpdate518 -> { sliceShellUpdate518 | nfcOperation = "", errorMessage = Just
                            (if err == "Enter a valid graft date." && model.shell.language == PL then
                                "Wprowadź prawidłową datę przekładania larw."

                             else if String.startsWith "Invalid document reference. Document references must have an even number of segments" err && model.shell.language == PL then
                                "Nieprawidłowe odwołanie do dokumentu. Ścieżka dokumentu musi zawierać parzystą liczbę segmentów."

                             else
                                err
                            ) }) ((ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate481 -> { sliceHiveDetailUpdate481 | workFrameSaving = False, breedingEvaluationSaving = False, breedingExportBusy = False }) (model))))
                 , recoveryCmd
                 )
                )

        SuccessMessageReceived successText ->
            Just
                ( (ModelUpdate.updateShell (\sliceShellUpdate496 -> { sliceShellUpdate496 | successMessage = Just successText }) (model)), Cmd.none )

        ClearMessages ->
            Just
                ( (ModelUpdate.updateShell (\sliceShellUpdate473 -> { sliceShellUpdate473 | errorMessage = Nothing, successMessage = Nothing }) (model)), Cmd.none )

        _ ->
            Nothing
