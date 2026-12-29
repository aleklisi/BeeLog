module Navigation exposing (maxNavigationHistory, NavigationHistoryMode(..), isRecordableView, recordHistory, applyNavigation, pushPathCmd, navigateToView, loadVarroaTreatmentsCmds, dataLoadCommandsForView, postAuthViewForUrl)

import ModelUpdate
import Browser.Navigation as Nav
import Dict
import List exposing (..)
import Maybe exposing (..)
import Ports exposing (..)
import Route
import Types.Core exposing (..)
import Types.User exposing (..)
import ModelSync exposing (syncApiaryContents, refreshTodo)

import Url


postAuthViewForUrl : Url.Url -> ViewState
postAuthViewForUrl url =
    case Route.fromUrl url of
        Route.Landing ->
            TodoView

        Route.Login ->
            TodoView

        Route.PublicDirectory ->
            TodoView

        Route.PublicProfile _ ->
            TodoView

        Route.NotFound ->
            TodoView

        route ->
            Route.viewStateForRoute route


dataLoadCommandsForView : ViewState -> Model -> Cmd Msg
dataLoadCommandsForView state model =
    let
        apiariesViewCommands =
            case model.shell.authState of
                LoggedIn user ->
                    Cmd.batch
                        [ jsSetActiveView [ "apiaries" ]
                        , jsLoadApiaries user.uid
                        ]

                LoggedOut ->
                    jsSetActiveView []

        queenRearingCommands =
            case model.shell.authState of
                LoggedIn user ->
                    Cmd.batch
                        [ jsSetActiveView []
                        , if not model.data.queenRearingLoaded then
                            jsLoadQueenRearing user.uid

                          else
                            Cmd.none
                        ]

                LoggedOut ->
                    jsSetActiveView []
        apiariesIfNeeded =
            case model.shell.authState of
                LoggedIn user ->
                    if not model.data.apiariesLoaded then
                        jsLoadApiaries user.uid

                    else
                        Cmd.none

                LoggedOut ->
                    Cmd.none
    in
    case state of
        ApiariesView ->
            apiariesViewCommands

        MatingApiariesView ->
            apiariesViewCommands

        CommercialApiariesView ->
            apiariesViewCommands

        TodoView ->
            case model.shell.authState of
                LoggedIn user ->
                    Cmd.batch
                        [ jsSetActiveView [ "apiaries", "apiaries-details" ]
                        , if not model.data.apiariesLoaded then
                            jsLoadApiaries user.uid

                          else
                            Cmd.none
                        , jsLoadApiariesDetails ()
                        , loadVarroaTreatmentsCmds model
                        , if not model.data.queenRearingLoaded then
                            jsLoadQueenRearing user.uid

                          else
                            Cmd.none
                        ]

                LoggedOut ->
                    Cmd.none

        QueenRearingView ->
            queenRearingCommands

        QueenRearingBatchView _ ->
            queenRearingCommands

        QueenRearingResourcesView ->
            queenRearingCommands

        QueenResourceDetailView _ ->
            queenRearingCommands

        SettingsView ->
            case model.shell.authState of
                LoggedIn user ->
                    Cmd.batch
                        [ jsSetActiveView []
                        , jsLoadOwnerPublicProfile user.uid
                        ]

                LoggedOut ->
                    jsSetActiveView []

        HiveListView { apiaryId } ->
            Cmd.batch
                [ jsSetActiveView [ "hives:" ++ apiaryId ]
                , apiariesIfNeeded
                , jsLoadHives { apiaryId = apiaryId, deepLinkId = "" }
                , jsLoadVarroaTreatments { apiaryId = apiaryId }
                ]

        UlikListView { apiaryId } ->
            Cmd.batch
                [ jsSetActiveView [ "uliki:" ++ apiaryId ]
                , apiariesIfNeeded
                , jsLoadUliki { apiaryId = apiaryId, deepLinkId = "" }
                ]

        HiveDetailView { apiaryId, hiveId } ->
            let
                ownerProfileCmd =
                    case model.shell.authState of
                        LoggedIn user ->
                            jsLoadOwnerPublicProfile user.uid

                        LoggedOut ->
                            Cmd.none
            in
            Cmd.batch
                [ jsSetActiveView [ "notes:" ++ hiveId, "hives:" ++ apiaryId ]
                , apiariesIfNeeded
                , jsLoadHives { apiaryId = apiaryId, deepLinkId = "" }
                , jsLoadNotes { apiaryId = apiaryId, hiveId = hiveId }
                , ownerProfileCmd
                ]

        UlikDetailView { apiaryId } ->
            if apiaryId /= "" then
                Cmd.batch
                    [ jsSetActiveView [ "uliki:" ++ apiaryId ]
                    , apiariesIfNeeded
                    , jsLoadUliki { apiaryId = apiaryId, deepLinkId = "" }
                    ]

            else
                Cmd.none

        PerformanceView ->
            case model.shell.authState of
                LoggedIn user ->
                    Cmd.batch
                        [ jsSetActiveView [ "apiaries-details" ]
                        , if not model.data.apiariesLoaded then
                            jsLoadApiaries user.uid

                          else
                            Cmd.none
                        , jsLoadApiariesDetails ()
                        ]

                LoggedOut ->
                    jsSetActiveView []

        _ ->
            jsSetActiveView []


maxNavigationHistory : Int
maxNavigationHistory =
    20


loadVarroaTreatmentsCmds : Model -> Cmd Msg
loadVarroaTreatmentsCmds model =
    Cmd.batch
        (model.data.apiaries
            |> List.filter (\apiary -> apiary.apiaryType /= "trutowisko")
            |> List.map (\apiary -> jsLoadVarroaTreatments { apiaryId = apiary.id })
        )


pushPathCmd : Model -> String -> Cmd Msg
pushPathCmd model path =
    case model.shell.key of
        Just key ->
            Nav.pushUrl key path

        Nothing ->
            Cmd.none


navigateToView : ViewState -> Model -> ( Model, Cmd Msg )
navigateToView state model =
    let
        ( navModel, navCmd ) =
            applyNavigation RecordView state model

        resetModel =
            case state of
                HiveListView { apiaryId } ->
                    (ModelUpdate.updateMatingApiary (\sliceMatingApiaryUpdate6 -> { sliceMatingApiaryUpdate6 | matingApiarySubView = MatingSubViewUliki }) (ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate6 -> { sliceCommercialHiveUpdate6 | commercialHiveSubView = CHSubViewHives, varroaSelectedHiveId = Nothing, varroaChartDateFrom = "", varroaChartDateTo = "", varroaLoadedApiaryId = Nothing }) (ModelUpdate.updateApiaryList (\sliceApiaryListUpdate6 -> { sliceApiaryListUpdate6 | showEditApiaryModal = Nothing, editApiaryNameInput = "", editApiaryVarroaMethodInput = "osyp", editApiaryPollenBottomInput = "", editApiaryPollenTopInput = "", editApiaryPollenTrappingEnabled = False, editApiaryPollenError = Nothing, editApiaryBulkPollenTrapInput = "", bulkPollenTrapConfirm = Nothing }) (navModel))))

                UlikListView { apiaryId } ->
                    (ModelUpdate.updateMatingApiary (\sliceMatingApiaryUpdate5 -> { sliceMatingApiaryUpdate5 | matingApiarySubView = MatingSubViewUliki }) (ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate5 -> { sliceCommercialHiveUpdate5 | commercialHiveSubView = CHSubViewHives }) (ModelUpdate.updateApiaryList (\sliceApiaryListUpdate5 -> { sliceApiaryListUpdate5 | showEditApiaryModal = Nothing, editApiaryNameInput = "", editApiaryVarroaMethodInput = "osyp", editApiaryPollenBottomInput = "", editApiaryPollenTopInput = "", editApiaryPollenTrappingEnabled = False, editApiaryPollenError = Nothing, editApiaryBulkPollenTrapInput = "", bulkPollenTrapConfirm = Nothing }) (navModel))))

                _ ->
                    navModel
    in
    ( resetModel, navCmd )


type NavigationHistoryMode
    = RecordView
    | KeepHistory
    | ReplaceCurrent


isRecordableView : ViewState -> Bool
isRecordableView state =
    case state of
        LoginView ->
            False

        PublicLandingView ->
            False

        PublicProfileView _ ->
            False

        PublicDirectoryView ->
            False

        _ ->
            True


recordHistory : Model -> List ViewState
recordHistory model =
    if isRecordableView model.shell.viewState then
        List.take maxNavigationHistory (model.shell.viewState :: model.shell.viewHistory)

    else
        model.shell.viewHistory


applyNavigation : NavigationHistoryMode -> ViewState -> Model -> ( Model, Cmd Msg )
applyNavigation historyMode state model =
    let
        nextFilter =
            case state of
                MatingApiariesView ->
                    "trutowisko"

                CommercialApiariesView ->
                    "towarowe"

                _ ->
                    model.apiaryList.apiaryFilter

        nextHistory =
            case historyMode of
                RecordView ->
                    if state == model.shell.viewState then
                        model.shell.viewHistory

                    else
                        recordHistory model

                KeepHistory ->
                    model.shell.viewHistory

                ReplaceCurrent ->
                    List.drop 1 model.shell.viewHistory

        cmds =
            dataLoadCommandsForView state model

        syncedApiaries =
            syncApiaryContents model

        cachedHives apiaryId =
            syncedApiaries
                |> List.filter (\a -> a.id == apiaryId)
                |> List.head
                |> Maybe.map .hives
                |> Maybe.withDefault []

        cachedUliki apiaryId =
            syncedApiaries
                |> List.filter (\a -> a.id == apiaryId)
                |> List.head
                |> Maybe.map .uliki
                |> Maybe.withDefault []

        nextHives =
            case state of
                HiveListView { apiaryId } ->
                    cachedHives apiaryId

                HiveDetailView { apiaryId, hiveId } ->
                    cachedHives apiaryId
                        |> List.filter (\h -> h.id == hiveId)

                _ ->
                    []

        nextUliki =
            case state of
                UlikListView { apiaryId } ->
                    cachedUliki apiaryId

                UlikDetailView { apiaryId, ulikId } ->
                    cachedUliki apiaryId
                        |> List.filter (\u -> u.id == ulikId)

                _ ->
                    []

        nextHivesHasMore =
            case ( state, model.shell.viewState ) of
                ( HiveListView { apiaryId }, HiveListView current ) ->
                    apiaryId == current.apiaryId && model.data.hivesHasMore

                ( HiveListView { apiaryId }, HiveDetailView current ) ->
                    apiaryId == current.apiaryId && model.data.hivesHasMore

                _ ->
                    False

        nextUlikiHasMore =
            case ( state, model.shell.viewState ) of
                ( UlikListView { apiaryId }, UlikListView current ) ->
                    apiaryId == current.apiaryId && model.data.ulikiHasMore

                ( UlikListView { apiaryId }, UlikDetailView current ) ->
                    apiaryId == current.apiaryId && model.data.ulikiHasMore

                _ ->
                    False

        baseModel =
            (ModelUpdate.updateData (\sliceDataUpdate19 -> { sliceDataUpdate19 | apiaries = syncedApiaries, hives = nextHives, uliki = nextUliki, hivesHasMore = nextHivesHasMore, ulikiHasMore = nextUlikiHasMore }) (ModelUpdate.updateShell (\sliceShellUpdate44 -> { sliceShellUpdate44 | viewState = state, expandedHiveSections = [], menuExpanded = False, previousPrimaryView = if state == SettingsView then
                        Just model.shell.viewState

                    else
                        Nothing, viewHistory = nextHistory }) ((ModelUpdate.updateMatingApiary (\sliceMatingApiaryUpdate3 -> { sliceMatingApiaryUpdate3 | matingApiarySubView = MatingSubViewUliki }) (ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate3 -> { sliceCommercialHiveUpdate3 | commercialHiveSubView = CHSubViewHives }) (ModelUpdate.updateSettings (\sliceSettingsUpdate1 -> { sliceSettingsUpdate1 | activeSettingsTab = TabPublicProfile }) (ModelUpdate.updatePerformance (\slicePerformanceUpdate1 -> { slicePerformanceUpdate1 | performanceCacheKey = "" }) (ModelUpdate.updateUlikDetail (\sliceUlikDetailUpdate1 -> { sliceUlikDetailUpdate1 | ulikDetailTab = UlikMainTab }) (ModelUpdate.updateUlikList (\sliceUlikListUpdate1 -> { sliceUlikListUpdate1 | ulikFilter = "all", ulikActionRequiredOnly = False }) (ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate1 -> { sliceHiveDetailUpdate1 | hiveDetailTab = StateTab, hiveSpecialNotesHiveId = "", hiveSpecialNotesKind = Nothing, hiveSpecialNotesStatus = SpecialNotesNotLoaded, breedingEvaluationForm = Dict.empty, breedingEvaluationHoneyFlows = [], breedingEvaluationErrors = Dict.empty, breedingEvaluationSaving = False, breedingExportDialog = Nothing, breedingExportBusy = False, noteTagFilter = Nothing, noteTagPickerNoteId = Nothing, workFrameCutDate = "", workFrameSelectedSection = 0, workFrameError = Nothing, workFrameSaving = False }) (ModelUpdate.updateApiaryList (\sliceApiaryListUpdate3 -> { sliceApiaryListUpdate3 | apiaryFilter = nextFilter, newApiaryType = nextFilter, showEditApiaryModal = Nothing, editApiaryNameInput = "", editApiaryVarroaMethodInput = "osyp", editApiaryPollenBottomInput = "", editApiaryPollenTopInput = "", editApiaryPollenTrappingEnabled = False, editApiaryPollenError = Nothing, editApiaryBulkPollenTrapInput = "", bulkPollenTrapConfirm = Nothing }) (model))))))))))))
    in
    let
        urlCmd =
            case model.shell.key of
                Nothing ->
                    Cmd.none

                Just key ->
                    let
                        targetPath =
                            Route.toPath (Route.routeForViewState state)
                    in
                    if targetPath == model.shell.url.path then
                        Cmd.none

                    else
                        case historyMode of
                            ReplaceCurrent ->
                                Nav.replaceUrl key targetPath

                            _ ->
                                Nav.pushUrl key targetPath

        batchCmds =
            Cmd.batch [ cmds, urlCmd ]
    in
    case state of
        TodoView ->
            ( refreshTodo baseModel
            , batchCmds
            )

        _ ->
            ( baseModel, batchCmds )
