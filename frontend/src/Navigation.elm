module Navigation exposing (maxNavigationHistory, NavigationHistoryMode(..), isRecordableView, recordHistory, applyNavigation, pushPathCmd, navigateToView, loadVarroaTreatmentsCmds)

import Browser.Navigation as Nav
import Dict
import List exposing (..)
import Maybe exposing (..)
import Ports exposing (..)
import Route
import Types.Core exposing (..)
import Types.User exposing (..)
import ModelSync exposing (syncApiaryContents, refreshTodo)

maxNavigationHistory : Int
maxNavigationHistory =
    20


loadVarroaTreatmentsCmds : Model -> Cmd Msg
loadVarroaTreatmentsCmds model =
    Cmd.batch
        (model.apiaries
            |> List.filter (\apiary -> apiary.apiaryType /= "trutowisko")
            |> List.map (\apiary -> jsLoadVarroaTreatments { apiaryId = apiary.id })
        )


pushPathCmd : Model -> String -> Cmd Msg
pushPathCmd model path =
    case model.key of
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
                    { navModel
                        | commercialHiveSubView = CHSubViewHives
                        , matingApiarySubView = MatingSubViewUliki
                        , showEditApiaryModal = Nothing
                        , editApiaryNameInput = ""
                        , editApiaryVarroaMethodInput = "osyp"
                        , editApiaryPollenBottomInput = ""
                        , editApiaryPollenTopInput = ""
                        , editApiaryPollenTrappingEnabled = False
                        , editApiaryPollenError = Nothing
                        , editApiaryBulkPollenTrapInput = ""
                        , bulkPollenTrapConfirm = Nothing
                        , varroaSelectedHiveId = Nothing
                        , varroaChartDateFrom = ""
                        , varroaChartDateTo = ""
                        , varroaLoadedApiaryId = Nothing
                    }

                UlikListView { apiaryId } ->
                    { navModel
                        | matingApiarySubView = MatingSubViewUliki
                        , commercialHiveSubView = CHSubViewHives
                        , showEditApiaryModal = Nothing
                        , editApiaryNameInput = ""
                        , editApiaryVarroaMethodInput = "osyp"
                        , editApiaryPollenBottomInput = ""
                        , editApiaryPollenTopInput = ""
                        , editApiaryPollenTrappingEnabled = False
                        , editApiaryPollenError = Nothing
                        , editApiaryBulkPollenTrapInput = ""
                        , bulkPollenTrapConfirm = Nothing
                    }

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
    if isRecordableView model.viewState then
        List.take maxNavigationHistory (model.viewState :: model.viewHistory)

    else
        model.viewHistory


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
                    model.apiaryFilter

        nextHistory =
            case historyMode of
                RecordView ->
                    if state == model.viewState then
                        model.viewHistory

                    else
                        recordHistory model

                KeepHistory ->
                    model.viewHistory

                ReplaceCurrent ->
                    List.drop 1 model.viewHistory

        cmds =
            case state of
                ApiariesView ->
                    apiariesViewCommands

                MatingApiariesView ->
                    apiariesViewCommands

                CommercialApiariesView ->
                    apiariesViewCommands

                TodoView ->
                    case model.authState of
                        LoggedIn user ->
                            Cmd.batch
                                [ jsSetActiveView [ "apiaries-details" ]
                                , if not model.apiariesLoaded then
                                    jsLoadApiaries user.uid

                                  else
                                    Cmd.none
                                , jsLoadApiariesDetails ()
                                , loadVarroaTreatmentsCmds model
                                , if not model.queenRearingLoaded then
                                    jsLoadQueenRearing user.uid

                                  else
                                    Cmd.none
                                ]

                        LoggedOut ->
                            Cmd.none

                HiveListView { apiaryId } ->
                    Cmd.batch
                        [ jsSetActiveView [ "hives:" ++ apiaryId ]
                        , jsLoadHives { apiaryId = apiaryId, deepLinkId = "" }
                        , jsLoadVarroaTreatments { apiaryId = apiaryId }
                        ]

                UlikListView { apiaryId } ->
                    Cmd.batch
                        [ jsSetActiveView [ "uliki:" ++ apiaryId ]
                        , jsLoadUliki { apiaryId = apiaryId, deepLinkId = "" }
                        ]

                HiveDetailView { apiaryId, hiveId } ->
                    Cmd.batch
                        [ jsSetActiveView [ "notes:" ++ hiveId, "hives:" ++ apiaryId ]
                        , jsLoadHives { apiaryId = apiaryId, deepLinkId = "" }
                        , jsLoadNotes { apiaryId = apiaryId, hiveId = hiveId }
                        ]

                UlikDetailView { apiaryId } ->
                    if apiaryId /= "" then
                        Cmd.batch
                            [ jsSetActiveView [ "uliki:" ++ apiaryId ]
                            , jsLoadUliki { apiaryId = apiaryId, deepLinkId = "" }
                            ]

                    else
                        Cmd.none

                PerformanceView ->
                    Cmd.batch
                        [ jsSetActiveView [ "apiaries-details" ]
                        , jsLoadApiariesDetails ()
                        ]

                _ ->
                    jsSetActiveView []

        apiariesViewCommands =
            case model.authState of
                LoggedIn user ->
                    Cmd.batch
                        [ jsSetActiveView [ "apiaries" ]
                        ,                         jsLoadApiaries user.uid
                        ]

                LoggedOut ->
                    jsSetActiveView []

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
            case ( state, model.viewState ) of
                ( HiveListView { apiaryId }, HiveListView current ) ->
                    apiaryId == current.apiaryId && model.hivesHasMore

                ( HiveListView { apiaryId }, HiveDetailView current ) ->
                    apiaryId == current.apiaryId && model.hivesHasMore

                _ ->
                    False

        nextUlikiHasMore =
            case ( state, model.viewState ) of
                ( UlikListView { apiaryId }, UlikListView current ) ->
                    apiaryId == current.apiaryId && model.ulikiHasMore

                ( UlikListView { apiaryId }, UlikDetailView current ) ->
                    apiaryId == current.apiaryId && model.ulikiHasMore

                _ ->
                    False

        baseModel =
            { model
                | apiaries = syncedApiaries
                , hives = nextHives
                , uliki = nextUliki
                , hivesHasMore = nextHivesHasMore
                , ulikiHasMore = nextUlikiHasMore
                , viewState = state
                , expandedHiveSections = []
                , hiveDetailTab = StateTab
                , ulikDetailTab = UlikMainTab
                , hiveSpecialNotesHiveId = ""
                , hiveSpecialNotesKind = Nothing
                , hiveSpecialNotesStatus = SpecialNotesNotLoaded
                , breedingEvaluationForm = Dict.empty
                , breedingEvaluationHoneyFlows = []
                , breedingEvaluationErrors = Dict.empty
                , breedingEvaluationSaving = False
                , breedingExportDialog = Nothing
                , breedingExportBusy = False
                , noteTagFilter = Nothing
                , noteTagPickerNoteId = Nothing
                , workFrameCutDate = ""
                , workFrameSelectedSection = 0
                , workFrameError = Nothing
                , workFrameSaving = False
                , apiaryFilter = nextFilter
                , newApiaryType = nextFilter
                , commercialHiveSubView = CHSubViewHives
                , matingApiarySubView = MatingSubViewUliki
                , activeSettingsTab = TabPublicProfile
                , showEditApiaryModal = Nothing
                , editApiaryNameInput = ""
                , editApiaryVarroaMethodInput = "osyp"
                , editApiaryPollenBottomInput = ""
                , editApiaryPollenTopInput = ""
                , editApiaryPollenTrappingEnabled = False
                , editApiaryPollenError = Nothing
                , editApiaryBulkPollenTrapInput = ""
                , bulkPollenTrapConfirm = Nothing
                , ulikFilter = "all"
                , ulikActionRequiredOnly = False
                , menuExpanded = False
                , previousPrimaryView =
                    if state == SettingsView then
                        Just model.viewState

                    else
                        Nothing
                , viewHistory = nextHistory
                , performanceCacheKey = ""
            }
    in
    let
        urlCmd =
            case model.key of
                Nothing ->
                    Cmd.none

                Just key ->
                    let
                        targetPath =
                            Route.toPath (Route.routeForViewState state)
                    in
                    if targetPath == model.url.path then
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
