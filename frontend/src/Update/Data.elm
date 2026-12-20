module Update.Data exposing (updateData)

import Dict
import ModelSync exposing (..)
import Navigation exposing (NavigationHistoryMode(..), applyNavigation, loadVarroaTreatmentsCmds)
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
                    ( { model
                        | authState = LoggedOut
                        , viewState =
                            if isPublicView model.viewState then
                                model.viewState

                            else
                                LoginView
                        , apiaries = []
                        , notes = []
                        , notesByHive = Dict.empty
                        , viewHistory = []
                        , accessEmail = ""
                        , accessAdminEmail = ""
                      }
                    , Cmd.none
                    )

                 else
                    let
                        user =
                            { uid = uid, email = email }

                        pendingCmd =
                            case model.pendingDeepLink of
                                Just (PendingHive { apiaryId, hiveId }) ->
                                    jsLoadHives { apiaryId = apiaryId, deepLinkId = hiveId }

                                Just (PendingUlik { apiaryId, ulikId }) ->
                                    jsLoadUliki { apiaryId = apiaryId, deepLinkId = ulikId }

                                _ ->
                                    Cmd.none
                    in
                    ( { model
                        | authState = LoggedIn user
                        , viewState = TodoView
                        , apiaries = []
                        , notes = []
                        , notesByHive = Dict.empty
                        , apiariesLoaded = False
                        , todoItems = []
                        , todoTotalCount = 0
                        , todoUrgentCount = 0
                        , todoLoaded = False
                        , viewHistory = []
                        , queenRearingLoaded = False
                        , accessEmail = ""
                        , accessAdminEmail = ""
                      }
                    , Cmd.batch
                        [ jsSetActiveView [ "apiaries", "apiaries-details" ]
                        , jsLoadApiaries uid
                        , jsLoadUserSettings { uid = uid, email = email }
                        , jsLoadApiariesDetails ()
                        , jsLoadQueenRearing uid
                        , jsLoadOwnerPublicProfile uid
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
                ( { model | hivesHasMore = hasMore }, Cmd.none )

        UlikiHasMoreChanged hasMore ->
            Just
                ( { model | ulikiHasMore = hasMore }, Cmd.none )

        NotesHasMoreChanged hasMore ->
            Just
                ( { model | notesHasMore = hasMore }, Cmd.none )

        LoadMoreHives ->
            Just
                (case model.viewState of
                    HiveListView { apiaryId } ->
                        ( model, jsLoadMoreHives { apiaryId = apiaryId } )

                    _ ->
                        ( model, Cmd.none )
                )

        LoadMoreUliki ->
            Just
                (case model.viewState of
                    UlikListView { apiaryId } ->
                        ( model, jsLoadMoreUliki { apiaryId = apiaryId } )

                    _ ->
                        ( model, Cmd.none )
                )

        LoadMoreNotes ->
            Just
                (case model.viewState of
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
                                { model
                                    | frameTypes = settings.frameTypes
                                    , ulikTypes = settings.ulikTypes
                                    , breedLines = settings.breedLines
                                    , darkMode = settings.darkMode
                                    , language = settings.language
                                    , hatchingToMatingDays = settings.hatchingToMatingDays
                                    , maxUlikHistoryLimit = settings.maxUlikHistoryLimit
                                    , enableTrutowiska = settings.enableTrutowiska
                                    , enablePasieczyskaTowarowe = settings.enablePasieczyskaTowarowe
                                    , enableQueenRearing = settings.enableQueenRearing
                                    , enableBreedingEvaluation = settings.enableBreedingEvaluation
                                    , enableVarroaMonitoring = settings.enableVarroaMonitoring
                                    , enablePollenTrapping = settings.enablePollenTrapping
                                    , varroaThresholds = settings.varroaThresholds
                                    , varroaThresholdDraft = VarroaThresholds.draftFromThresholds (settings.language == EN) settings.varroaThresholds
                                    , varroaThresholdError = Nothing
                                    , varroaThresholdNotice = Nothing
                                    , varroaThresholdTablesExpanded = []
                                    , defaultGraftCount = settings.defaultGraftCount
                                    , starterDurationDays = settings.starterDurationDays
                                    , isolationDay = settings.isolationDay
                                    , emergenceDay = settings.emergenceDay
                                    , trelloApiKey = settings.trelloApiKey
                                    , trelloToken = settings.trelloToken
                                    , trelloBoardUrl = settings.trelloBoardUrl
                                    , trelloBoardId = settings.trelloBoardId
                                    , trelloListId = settings.trelloListId
                                    , trelloListStarterId = settings.trelloListStarterId
                                    , trelloListFinisherId = settings.trelloListFinisherId
                                    , trelloListIncubatorId = settings.trelloListIncubatorId
                                    , trelloListCompletedId = settings.trelloListCompletedId
                                }

                            autoFetchCmd =
                                if settings.trelloApiKey /= "" && settings.trelloToken /= "" then
                                    if settings.trelloBoardId /= "" then
                                        Cmd.batch
                                            [ jsFetchTrelloBoards { apiKey = settings.trelloApiKey, token = settings.trelloToken }
                                            , jsFetchTrelloLists { apiKey = settings.trelloApiKey, token = settings.trelloToken, boardId = settings.trelloBoardId }
                                            ]

                                    else
                                        jsFetchTrelloBoards { apiKey = settings.trelloApiKey, token = settings.trelloToken }

                                else
                                    Cmd.none
                        in
                        ( refreshTodo nextModel, autoFetchCmd )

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
                            case model.authState of
                                LoggedIn _ ->
                                    ( { model | pendingDeepLink = Just (PendingHive { apiaryId = apiaryId, hiveId = hiveId }) }
                                    , jsLoadHives { apiaryId = apiaryId, deepLinkId = hiveId }
                                    )

                                LoggedOut ->
                                    ( { model | pendingDeepLink = Just (PendingHive { apiaryId = apiaryId, hiveId = hiveId }) }, Cmd.none )

                        _ ->
                            ( model, Cmd.none )

                 else if String.startsWith "#ulik/" hash then
                    let
                        parts =
                            String.split "/" hash
                    in
                    case ( List.head (List.drop 1 parts), List.head (List.drop 2 parts) ) of
                        ( Just apiaryId, Just ulikId ) ->
                            case model.authState of
                                LoggedIn _ ->
                                    ( { model | pendingDeepLink = Just (PendingUlik { apiaryId = apiaryId, ulikId = ulikId }) }
                                    , jsLoadUliki { apiaryId = apiaryId, deepLinkId = ulikId }
                                    )

                                LoggedOut ->
                                    ( { model | pendingDeepLink = Just (PendingUlik { apiaryId = apiaryId, ulikId = ulikId }) }, Cmd.none )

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
                        case model.authState of
                            LoggedIn _ ->
                                if model.apiariesLoaded then
                                    openApiaryDeepLink apiaryId model

                                else
                                    ( { model | pendingDeepLink = Just (PendingApiary apiaryId) }, Cmd.none )

                            LoggedOut ->
                                ( { model | pendingDeepLink = Just (PendingApiary apiaryId) }, Cmd.none )

                 else if String.startsWith "#breeding-frame/" hash then
                    let
                        frameKey =
                            String.dropLeft (String.length "#breeding-frame/") hash
                    in
                    if String.trim frameKey == "" then
                        ( model, Cmd.none )

                    else
                        case model.authState of
                            LoggedIn _ ->
                                let
                                    target =
                                        case Batches.resolveBreedingFrameNfcTarget frameKey model.queenRearingData.breedingFrames model.queenRearingData.rearingBatches of
                                            Batches.TargetBatch batchId ->
                                                QueenRearingBatchView batchId

                                            Batches.TargetSeriesList ->
                                                QueenRearingView
                                in
                                applyNavigation RecordView
                                    target
                                    { model
                                        | queenRearingSubView = QRSubViewList
                                        , pendingDeepLink = Nothing
                                    }

                            LoggedOut ->
                                ( { model | pendingDeepLink = Just (PendingBreedingFrame frameKey) }, Cmd.none )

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
                                            | nfcLink = model.baseUrl ++ "#apiary/" ++ inc.id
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
                                mergeApiaries model.apiaries apiaries

                            loadedModel =
                                refreshTodo
                                    { model
                                        | apiaries = ownedWithLinks
                                        , apiariesLoaded = True
                                    }
                        in
                        case model.pendingDeepLink of
                            Just (PendingApiary apiaryId) ->
                                openApiaryDeepLink apiaryId loadedModel

                            _ ->
                                if model.viewState == TodoView then
                                    ( loadedModel, loadVarroaTreatmentsCmds loadedModel )

                                else
                                    ( loadedModel, Cmd.none )

                    Err err ->
                        ( { model | apiariesLoaded = True, errorMessage = Just ("Błąd dekodowania pasieczysk: " ++ err) }, Cmd.none )
                )

        WebNfcSupportChanged supported ->
            Just
                ( { model | webNfcSupported = supported }, Cmd.none )

        NfcOperationChanged operation ->
            Just
                ( { model | nfcOperation = operation }, Cmd.none )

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
                                        case model.viewState of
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
                                    model.apiaries

                            ( updatedModel, extraCmd ) =
                                case ( model.authState, model.pendingDeepLink ) of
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
                                        ( { model | hives = list, apiaries = updatedApiaries, performanceCacheKey = "", pendingDeepLink = Nothing, noteTagFilter = Nothing, noteTagPickerNoteId = Nothing, viewState = HiveDetailView { apiaryId = actualApiaryId, hiveId = hiveId, hiveName = hiveName } }
                                        , jsLoadNotes { apiaryId = actualApiaryId, hiveId = hiveId }
                                        )

                                    _ ->
                                        ( { model | hives = list, apiaries = updatedApiaries, performanceCacheKey = "" }, Cmd.none )
                        in
                        ( refreshTodo updatedModel, extraCmd )

                    Err err ->
                        ( { model | errorMessage = Just ("Błąd dekodowania uli: " ++ err) }, Cmd.none )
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
                                        case model.viewState of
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
                                    model.apiaries

                            ( updatedModel, extraCmd ) =
                                case ( model.authState, model.pendingDeepLink ) of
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
                                        ( { model | uliki = list, apiaries = updatedApiaries, performanceCacheKey = "", pendingDeepLink = Nothing, viewState = UlikDetailView { apiaryId = actualApiaryId, ulikId = ulikId, ulikName = ulikName } }
                                        , Cmd.none
                                        )

                                    _ ->
                                        ( { model | uliki = list, apiaries = updatedApiaries, performanceCacheKey = "" }, Cmd.none )

                            ( evaluatedModel, autoCmd ) =
                                evaluateModelUliki updatedModel
                        in
                        ( refreshTodo evaluatedModel, Cmd.batch [ extraCmd, autoCmd ] )

                    Err err ->
                        ( { model | errorMessage = Just ("Błąd dekodowania ulików weselnych: " ++ err) }, Cmd.none )
                )

        CurrentDateReceived dateStr ->
            Just
                (evaluateModelUliki (refreshTodo { model | currentDate = dateStr }))

        CurrentEpochReceived epoch ->
            Just
                ( refreshTodo { model | currentEpoch = epoch }, Cmd.none )

        NoOp ->
            Just
                ( model, Cmd.none )

        NotesDecoded result ->
            Just
                (case result of
                    Ok loaded ->
                        ( refreshTodo { model | notes = loaded.notes, notesByHive = Dict.insert loaded.hiveId loaded.notes model.notesByHive, performanceCacheKey = "" }, Cmd.none )

                    Err err ->
                        ( { model | errorMessage = Just ("Błąd dekodowania notatek: " ++ err) }, Cmd.none )
                )

        HandleError err ->
            Just
                (let
                    recoveryCmd =
                        case model.viewState of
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
                 ( { model
                    | nfcOperation = ""
                    , workFrameSaving = False
                    , breedingEvaluationSaving = False
                    , breedingExportBusy = False
                    , errorMessage =
                        Just
                            (if err == "Enter a valid graft date." && model.language == PL then
                                "Wprowadź prawidłową datę przekładania larw."

                             else if String.startsWith "Invalid document reference. Document references must have an even number of segments" err && model.language == PL then
                                "Nieprawidłowe odwołanie do dokumentu. Ścieżka dokumentu musi zawierać parzystą liczbę segmentów."

                             else
                                err
                            )
                   }
                 , recoveryCmd
                 )
                )

        SuccessMessageReceived successText ->
            Just
                ( { model | successMessage = Just successText }, Cmd.none )

        ClearMessages ->
            Just
                ( { model | errorMessage = Nothing, successMessage = Nothing }, Cmd.none )

        _ ->
            Nothing
