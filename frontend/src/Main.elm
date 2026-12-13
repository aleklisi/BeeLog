module Main exposing (Flags, init, main, update)

import Browser
import Browser.Navigation as Nav
import Dict
import Html exposing (..)
import Html.Attributes exposing (..)
import Html.Events exposing (..)
import I18n exposing (Translations, translationsFor)
import ApiaryMap
import Json.Decode as Decode exposing (Value)
import Json.Encode as Encode
import QueenRearing.Domain as QueenDomain
import QueenRearing.Csv as QueenCsv
import Performance as Performance
import PublicProfile as PublicProfile
import Route
import Types.Core exposing (..)
import Types.Decoders exposing (..)
import Types.Helpers exposing (..)
import Types.TrutowskZapotrzebowanie
import Types.QueenRearing as QR
import Varroa.Measurement as VarroaMeasurement
import Views.ApiaryList exposing (apiariesView)
import Views.HiveDetail exposing (hiveDetailView)
import Views.Landing exposing (landingView)
import Views.PasieczyskoTowarowe exposing (hiveListView)
import Views.Performance exposing (performanceView)
import Views.QueenRearing exposing (queenRearingView)
import Views.QueenRearingResources exposing (queenRearingResourcesView)
import Views.Settings exposing (settingsView)
import Views.Todo exposing (todoView)
import Views.Trutowisko exposing (ulikAttentionReasons, ulikListView)
import Views.UlikDetail exposing (ulikDetailView)
import Views.Header exposing (headerView)
import Views.Notifications exposing (notificationsView)
import Views.Login exposing (loginView)
import Views.PrivacyPolicy exposing (privacyPolicyView)
import Views.ConsentBanner exposing (consentBannerView)
import Views.PublicProfile exposing (publicProfileView)
import Views.PublicDirectory exposing (publicDirectoryView)
import Views.Modals exposing (modalsView)
import Views.NotFound exposing (notFoundView)
import ModelSync exposing (..)
import Navigation exposing (applyNavigation, recordHistory, NavigationHistoryMode(..))
import Analytics exposing (..)
import Ordering exposing (..)
import Hive.Korpus exposing (..)
import Hive.BreedingEvaluation as Breeding
import Hive.Snapshot exposing (..)
import Ui.Components as Ui
import Todo.Rules as TodoRules
import Notes.Tags as NoteTags
import Ports exposing (..)
import Update.Apiary as UpdateApiary
import Update.Auth as UpdateAuth
import Update.Data as UpdateData
import Update.Hive as UpdateHive
import Update.Korpus as UpdateKorpus
import Update.Notes as UpdateNotes
import Update.QueenRearing as UpdateQueenRearing
import Update.Settings as UpdateSettings
import Update.System as UpdateSystem
import Update.Trello as UpdateTrello
import Update.Ulik as UpdateUlik
import Url




main : Program Flags Model Msg
main =
    Browser.application
        { init = initApp
        , onUrlChange = UrlChanged
        , onUrlRequest = LinkClicked
        , update = update
        , view = viewDocument
        , subscriptions = subscriptions
        }



-- MODEL


type alias Flags =
    { darkMode : Bool
    , language : String
    , baseUrl : String
    , consentDecided : Bool
    , consentAnalytics : Bool
    }


initApp : Flags -> Url.Url -> Nav.Key -> ( Model, Cmd Msg )
initApp flags url key =
    initWithKey flags url (Just key)


init : Flags -> Url.Url -> ( Model, Cmd Msg )
init flags url =
    initWithKey flags url Nothing


initWithKey : Flags -> Url.Url -> Maybe Nav.Key -> ( Model, Cmd Msg )
initWithKey flags url navKey =
    let
        hash =
            case url.fragment of
                Just fragment ->
                    "#" ++ fragment

                Nothing ->
                    ""

        initialRoute =
            Route.fromUrl url

        initialViewState =
            case initialRoute of
                Route.NotFound ->
                    PublicLandingView

                _ ->
                    Route.viewStateForRoute initialRoute

        ( pending, cmd ) =
            if String.startsWith "#hive/" hash then
                let
                    parts =
                        String.split "/" hash
                in
                case ( List.head (List.drop 1 parts), List.head (List.drop 2 parts) ) of
                    ( Just apiaryId, Just hiveId ) ->
                        ( Just (PendingHive { apiaryId = apiaryId, hiveId = hiveId })
                        , jsLoadHives { apiaryId = apiaryId, deepLinkId = hiveId }
                        )

                    _ ->
                        ( Nothing, Cmd.none )

            else if String.startsWith "#ulik/" hash then
                let
                    parts =
                        String.split "/" hash
                in
                case ( List.head (List.drop 1 parts), List.head (List.drop 2 parts) ) of
                    ( Just apiaryId, Just ulikId ) ->
                        ( Just (PendingUlik { apiaryId = apiaryId, ulikId = ulikId })
                        , jsLoadUliki { apiaryId = apiaryId, deepLinkId = ulikId }
                        )

                    _ ->
                        ( Nothing, Cmd.none )

            else if String.startsWith "#apiary/" hash then
                let
                    apiaryId = String.dropLeft (String.length "#apiary/") hash
                in
                if String.trim apiaryId /= "" && not (String.contains "/" apiaryId) then
                    ( Just (PendingApiary apiaryId), Cmd.none )
                else
                    ( Nothing, Cmd.none )

            else if String.startsWith "#breeding-frame/" hash then
                let
                    frameKey =
                        String.dropLeft (String.length "#breeding-frame/") hash
                in
                if String.trim frameKey /= "" then
                    ( Just (PendingBreedingFrame frameKey), Cmd.none )

                else
                    ( Nothing, Cmd.none )

            else
                ( Nothing, Cmd.none )
    in
    ( { authState = LoggedOut
      , viewState = initialViewState
      , key = navKey
      , url = url
      , apiaries = []
      , apiariesLoaded = False
      , hives = []
      , hivesHasMore = False
      , ulikiHasMore = False
      , notesHasMore = False
      , draggedKorpusId = Nothing
      , draggedOrderItem = Nothing
      , suppressCardClick = False
      , uliki = []
      , notes = []
      , notesByHive = Dict.empty
      , performanceTab = "apiaries"
      , performancePeriod = "last90"
      , performanceApiaryId = Nothing
      , performanceCacheKey = ""
      , errorMessage = Nothing
      , successMessage = Nothing
      , darkMode = flags.darkMode
      , language = languageFromString flags.language
      , publicProfile = Nothing
      , publicProfileSlugInput = ""
      , publicProfileNameInput = ""
      , publicProfileDescriptionInput = ""
      , publicProfileAddressInput = ""
      , publicProfilePhoneInput = ""
      , publicProfilePublishedInput = False
      , publicProfileLoading = False
      , publicProfileError = Nothing
      , publicDirectory = []
      , publicDirectoryLoading = False
      , publicDirectoryError = Nothing
      , publicDirectoryMapLocations = []
      , publicDirectoryMapPending = 0
      , publicDirectoryMapFailed = 0
      , publicProfilePhotoInput = ""
      , publicProfilePhotoChanged = False
      , publicProfileMarkdownHtml = ""
      , confirmPublicProfileSlugChange = False
      , showPrivacyPolicy = False
      , consentDecided = flags.consentDecided
      , consentAnalytics = flags.consentAnalytics
      , pendingDeepLink = pending
      , currentDate = ""
      , currentEpoch = 0
      , apiaryFilter = "all"
      , ulikFilter = "all"
      , ulikActionRequiredOnly = False
      , frameTypes = [ "Wielkopolska", "Wielkopolska 18", "Wielkopolska 1/2", "Warszawska zwykła", "MiniPlus", "Dadant" ]
      , newFrameTypeInput = ""
      , ulikTypes = [ "Mini plus", "Odkład wielkopolski", "Apidea" ]
      , newUlikTypeInput = ""
      , breedLines = [ "car. Galicja", "cau. M", "cau. KP", "cau. Woźnica", "car. Słowenka" ]
      , newBreedLineInput = ""
      , hatchingToMatingDays = 12
      , maxUlikHistoryLimit = 40
      , enableTrutowiska = True
      , enablePasieczyskaTowarowe = True
      , enableQueenRearing = False
      , enableBreedingEvaluation = False
      , enableVarroaMonitoring = False
      , defaultGraftCount = 24
      , starterDurationDays = 1
      , isolationDay = 10
      , emergenceDay = 12
      , trelloApiKey = ""
      , trelloToken = ""
      , trelloBoardUrl = ""
      , trelloBoardId = ""
      , trelloListId = ""
      , trelloListStarterId = ""
      , trelloListFinisherId = ""
      , trelloListIncubatorId = ""
      , trelloListCompletedId = ""
      , trelloBoards = []
      , trelloLists = []
      , trelloBusy = False
      , trelloExportingBatchId = Nothing
      , menuExpanded = False
      , previousPrimaryView = Nothing
      , viewHistory = []
      , todoItems = []
      , todoTotalCount = 0
      , todoUrgentCount = 0
      , todoLoaded = False
      , queenRearingData = QR.QueenRearingData [] [] [] [] []
      , queenRearingLoaded = False
      , queenRearingSubView = QRSubViewList
      , queenRearingCalendarWeekOffset = 0
      , queenRearingBatchSearch = ""
      , queenRearingBatchStatusFilter = "all"
      , queenRearingAnalyticsStartDate = ""
      , queenRearingAnalyticsEndDate = ""
      , queenRearingAnalyticsBreederId = "all"
      , queenRearingAvailabilityStartDate = ""
      , queenRearingAvailabilityEndDate = ""
      , queenRearingAvailabilitySelectedLines = []
      , queenRearingAvailabilityExpandedRows = []
      , queenRearingAvailabilityRangeNotice = Nothing
      , queenRearingForm = Dict.fromList [ ( "kind", "breederQueens" ), ( "availability", "PUSTY" ), ( "graftCount", "" ), ( "graftedAt", "" ), ( "timeZone", "Europe/Warsaw" ), ( "count", "" ), ( "starterId", "" ), ( "finisherId", "" ), ( "breedingFrameId", "" ), ( "incubatorBar", "" ) ]
      , combinePopup = Nothing
      , editingQueenResource = Nothing
      , expandedSettingsSections = [ SectionPublicProfile ]
      , expandedHiveSections = []
      , breedingEvaluationForm = Dict.empty
      , breedingEvaluationHoneyFlows = []
      , breedingEvaluationErrors = Dict.empty
      , breedingEvaluationSaving = False
      , breedingExportDialog = Nothing
      , breedingExportBusy = False
      , showAccountDeletion = False
      , deletionPhrase = ""
      , deletionError = Nothing
      , deletionBusy = False
      , showNewApiaryModal = False
      , newApiaryName = ""
      , newApiaryType = "towarowe"
      , showEditApiaryModal = Nothing
      , editApiaryNameInput = ""
      , editApiaryVarroaMethodInput = "osyp"
      , webNfcSupported = False
      , baseUrl = flags.baseUrl
      , nfcOperation = ""
      , showDeleteApiaryModal = Nothing
      , showNewHiveModal = False
      , newHiveName = ""
      , newHiveType = "korpusowy"
      , newHiveFrameType = "Wielkopolska"
      , newHiveBroodFrameType = "Wielkopolska"
      , newHiveBroodFrameCount = 10
      , newHiveMaxBroodFrames = 24
      , newHiveHasSuper = False
      , newHiveSuperFrameType = "Wielkopolska 1/2"
      , newHiveSuperCount = 1
      , newHiveSuperFrameCount = 10
      , newHiveMaxSuperFrames = 18
      , showNewUlikModal = False
      , newUlikName = ""
      , newUlikHiveType = "Mini plus"
      , newNoteText = ""
      , noteTagFilter = Nothing
      , noteTagPickerNoteId = Nothing
      , workFrameCutDate = ""
      , workFrameSelectedSection = 0
      , workFrameError = Nothing
      , workFrameSaving = False
      , isDictating = False
      , dictationContext = Nothing
      , editingNoteId = Nothing
      , editNoteText = ""
      , showRenameHiveModal = Nothing
      , renameHiveInput = ""
      , showDeleteHiveModal = Nothing
      , showRenameUlikModal = Nothing
      , renameUlikInput = ""
      , showDeleteUlikModal = Nothing
      , showMoveUlikModal = Nothing
      , moveUlikTargetApiaryId = ""
      , activeUlikModal = Nothing
      , modalBreedLine = ""
      , modalHatchDate = ""
      , modalIntroducedDate = ""
      , modalIsOpalitkovana = "Nie"
      , modalOpalitColor = "Biały"
      , modalOpalitNumber = ""
      , ulikIntroDateError = Nothing
      , zapotrzebowanieLiczbaMatek = ""
      , zapotrzebowanieTryb = ""
      , zapotrzebowanieGrupa = False
      , zapotrzebowaniePunc = False
      , zapotrzebowanieExpanded = False
      , zapotrzebowanieWynik = []
      , zapotrzebowanieSearched = False
      , zapotrzebowanieBlad = Nothing
      , commercialHiveSubView = CHSubViewHives
      , varroaSelectedHiveId = Nothing
      , varroaChartDateFrom = ""
      , varroaChartDateTo = ""
      , varroaMeasurements = []
      , varroaLoading = False
      , varroaError = Nothing
      , varroaFormInsertionDate = ""
      , varroaFormRemovalDate = ""
      , varroaFormMiteCount = ""
      , varroaFormBeeCount = 0
      , varroaFormResultPreview = ""
      , varroaFormError = Nothing
      , varroaIgnoredCount = 0
      , varroaLoadedApiaryId = Nothing
      }
    , Cmd.batch
        [ cmd
        , case initialRoute of
            Route.PublicProfile slug ->
                jsLoadPublicProfile slug

            Route.PublicDirectory ->
                Cmd.batch [ jsInitApiaryMap (), jsLoadPublicDirectory () ]

            _ ->
                Cmd.none
        ]
    )


applyHiveFrameTypeDelta : String -> String -> String -> List Apiary -> List Apiary
applyHiveFrameTypeDelta apiaryId previousFrameType nextFrameType apiaries =
    let
        change frameType amount counts =
            if frameType == "" then
                counts

            else
                Dict.update frameType
                    (\current -> Just (Basics.max 0 (Maybe.withDefault 0 current + amount)))
                    counts
    in
    List.map
        (\apiary ->
            if apiary.id == apiaryId && previousFrameType /= nextFrameType && not (Dict.isEmpty apiary.frameTypeCounts) then
                { apiary
                    | frameTypeCounts =
                        change nextFrameType 1 (change previousFrameType -1 apiary.frameTypeCounts)
                }

            else
                apiary
        )
        apiaries





































































































































-- MESSAGES
-- HELPER


queenFormValue : String -> Model -> String
queenFormValue key model =
    Dict.get key model.queenRearingForm |> Maybe.withDefault ""


queenResourceFields : String -> Bool -> Model -> Encode.Value
queenResourceFields kind _ model =
    let
        breedLine =
            queenFormValue "breederQueens.breedLine" model

        ( breed, line ) =
            case String.trim breedLine of
                "" ->
                    ( "", "" )

                bl ->
                    case String.split " " bl of
                        [ b ] ->
                            ( b, "" )

                        b :: ls ->
                            ( b, String.join " " ls )

                        _ ->
                            ( "", "" )

        pairs =
            case kind of
                "breederQueens" ->
                    [ ( "breed", Encode.string breed )
                    , ( "line", Encode.string line )
                    , ( "markingColor", Encode.string (queenFormValue "breederQueens.markingColor" model) )
                    , ( "markingCode", Encode.string (queenFormValue "breederQueens.markingCode" model) )
                    , ( "hiveNumber", Encode.string (queenFormValue "breederQueens.hiveNumber" model) )
                    ]

                "breedingFrames" ->
                    [ ( "number", Encode.string (queenFormValue "breedingFrames.number" model) )
                    , ( "larvaeCount", Encode.int (String.toInt (queenFormValue "breedingFrames.larvaeCount" model) |> Maybe.withDefault 0) )
                    , ( "nfcTagId", Encode.string (queenFormValue "breedingFrames.nfcTagId" model) )
                    ]

                _ ->
                    [ ( "hiveNumber", Encode.string (queenFormValue (kind ++ ".hiveNumber") model) )
                    , ( "name", Encode.string (queenFormValue (kind ++ ".name") model) )
                    ]
    in
    Encode.object pairs


clearQueenResourceForm : String -> Dict.Dict String String -> Dict.Dict String String
clearQueenResourceForm kind form =
    case kind of
        "breederQueens" ->
            Dict.remove "breederQueens.breedLine"
                ( Dict.remove "breederQueens.markingColor"
                ( Dict.remove "breederQueens.markingCode"
                ( Dict.remove "breederQueens.hiveNumber" form ) ))

        "breedingFrames" ->
            Dict.remove "breedingFrames.number"
                ( Dict.remove "breedingFrames.larvaeCount"
                ( Dict.remove "breedingFrames.nfcTagId" form ))

        _ ->
            Dict.remove (kind ++ ".hiveNumber")
                ( Dict.remove (kind ++ ".name") form )


update : Msg -> Model -> ( Model, Cmd Msg )
update msg model =
    let
        ( newModel, baseCmd ) =
            updateModel msg model

        viewChanged =
            newModel.viewState /= model.viewState

        sectionCmd =
            if viewChanged then
                case viewSectionInfo newModel.viewState of
                    Just info ->
                        trackSectionViewCmd info.section info.screenName

                    Nothing ->
                        Cmd.none

            else
                Cmd.none

        propsChanged =
            newModel.language
                /= model.language
                || newModel.enableQueenRearing
                /= model.enableQueenRearing
                || newModel.enableTrutowiska
                /= model.enableTrutowiska
                || newModel.enablePasieczyskaTowarowe
                /= model.enablePasieczyskaTowarowe

        isSettingsLoadedMsg =
            case msg of
                UserSettingsReceived (Ok _) ->
                    True

                SetConsent _ ->
                    True

                ToggleConsentAnalytics ->
                    True

                _ ->
                    False

        propsCmd =
            if propsChanged || isSettingsLoadedMsg then
                analyticsUserPropertiesCmd newModel

            else
                Cmd.none
    in
    ( newModel, Cmd.batch [ baseCmd, sectionCmd, propsCmd ] )


pushPathCmd : Model -> String -> Cmd Msg
pushPathCmd model path =
    case model.key of
        Just key ->
            Nav.pushUrl key path

        Nothing ->
            Cmd.none


updateModel : Msg -> Model -> ( Model, Cmd Msg )
updateModel msg model =
    case msg of
        LinkClicked urlRequest ->
            case urlRequest of
                Browser.Internal url ->
                    ( model, pushPathCmd model (Url.toString url) )

                Browser.External href ->
                    ( model, Nav.load href )

        UrlChanged url ->
            let
                route =
                    Route.fromUrl url

                urlModel =
                    { model | url = url }
            in
            case route of
                Route.NotFound ->
                    ( urlModel, Cmd.none )

                _ ->
                    let
                        target =
                            Route.viewStateForRoute route

                        ( targetModel, routeCmd ) =
                            case route of
                                Route.PublicDirectory ->
                                    ( { urlModel
                                        | publicDirectoryLoading = True
                                        , publicDirectoryError = Nothing
                                        , publicDirectoryMapLocations = []
                                        , publicDirectoryMapPending = 0
                                        , publicDirectoryMapFailed = 0
                                      }
                                    , Cmd.batch [ jsInitApiaryMap (), jsLoadPublicDirectory () ]
                                    )

                                Route.PublicProfile slug ->
                                    ( { urlModel | publicProfileLoading = True, publicProfileError = Nothing }
                                    , Cmd.batch [ jsClearApiaryMap (), jsLoadPublicProfile slug ]
                                    )

                                Route.Landing ->
                                    ( urlModel, jsClearApiaryMap () )

                                Route.Login ->
                                    ( urlModel, jsClearApiaryMap () )

                                _ ->
                                    ( urlModel, Cmd.none )

                        ( nextModel, navCmd ) =
                            if Route.sameViewTarget target model.viewState then
                                ( targetModel, Cmd.none )

                            else
                                case model.viewHistory of
                                    head :: rest ->
                                        if Route.sameViewTarget head target then
                                            applyNavigation KeepHistory target { targetModel | viewHistory = rest }

                                        else
                                            applyNavigation RecordView target targetModel

                                    [] ->
                                        applyNavigation RecordView target targetModel
                    in
                    ( nextModel, Cmd.batch [ navCmd, routeCmd ] )

        NavigatePublicPath path ->
            if path == model.url.path then
                updateModel (UrlChanged model.url) model

            else
                ( model, pushPathCmd model path )

        PublicProfileReceived result ->
            case result of
                Ok maybeProfile ->
                    ( { model | publicProfile = maybeProfile, publicProfileLoading = False, publicProfileError = Nothing, publicProfileMarkdownHtml = "" }
                    , maybeProfile |> Maybe.map (.descriptionMarkdown >> jsRenderPublicMarkdown) |> Maybe.withDefault Cmd.none
                    )

                Err error ->
                    ( { model | publicProfileLoading = False, publicProfileError = Just error }, Cmd.none )

        OwnerProfileReceived result ->
            case result of
                Ok maybeProfile ->
                    ( { model
                        | publicProfile = maybeProfile
                        , publicProfileLoading = False
                        , publicProfileError = Nothing
                        , publicProfileSlugInput = maybeProfile |> Maybe.map .slug |> Maybe.withDefault ""
                        , publicProfileNameInput = maybeProfile |> Maybe.map .displayName |> Maybe.withDefault ""
                        , publicProfileDescriptionInput = maybeProfile |> Maybe.map .descriptionMarkdown |> Maybe.withDefault ""
                        , publicProfileAddressInput = maybeProfile |> Maybe.map .addressText |> Maybe.withDefault ""
                        , publicProfilePhoneInput = maybeProfile |> Maybe.map .phone |> Maybe.withDefault ""
                        , publicProfilePublishedInput = maybeProfile |> Maybe.map .published |> Maybe.withDefault False
                        , publicProfilePhotoInput = ""
                        , publicProfilePhotoChanged = False
                      }
                    , maybeProfile |> Maybe.map (.descriptionMarkdown >> jsRenderPublicMarkdown) |> Maybe.withDefault Cmd.none
                    )

                Err error ->
                    ( { model | publicProfileLoading = False, publicProfileError = Just error }, Cmd.none )

        PublicDirectoryReceived result ->
            case result of
                Ok profiles ->
                    let
                        candidates =
                            ApiaryMap.candidatesFromProfiles profiles

                        geocodeCmd =
                            if List.isEmpty candidates then
                                Cmd.batch [ jsInitApiaryMap (), jsUpdateApiaryMap [] ]

                            else
                                Cmd.batch [ jsInitApiaryMap (), jsGeocodeApiaryAddresses candidates ]
                    in
                    ( { model
                        | publicDirectory = profiles
                        , publicDirectoryLoading = False
                        , publicDirectoryError = Nothing
                        , publicDirectoryMapLocations = []
                        , publicDirectoryMapPending = List.length candidates
                        , publicDirectoryMapFailed = 0
                      }
                    , geocodeCmd
                    )

                Err error ->
                    ( { model | publicDirectoryLoading = False, publicDirectoryError = Just error }, Cmd.none )

        ApiaryMapLocationsReceived result ->
            case result of
                Ok snapshot ->
                    ( { model
                        | publicDirectoryMapLocations = snapshot.locations
                        , publicDirectoryMapPending = snapshot.pending
                        , publicDirectoryMapFailed = snapshot.failed
                      }
                    , jsUpdateApiaryMap snapshot.locations
                    )

                Err _ ->
                    ( model, Cmd.none )

        PublicProfileInput field value ->
            let
                updated =
                    case field of
                        "slug" -> { model | publicProfileSlugInput = value }
                        "name" -> { model | publicProfileNameInput = value }
                        "description" -> { model | publicProfileDescriptionInput = value }
                        "address" -> { model | publicProfileAddressInput = value }
                        "phone" -> { model | publicProfilePhoneInput = value }
                        _ -> model
            in
            ( updated, if field == "description" then jsRenderPublicMarkdown value else Cmd.none )

        PublicProfilePublishedChanged published ->
            ( { model | publicProfilePublishedInput = published }, Cmd.none )

        PublicProfilePhotoProcessed result ->
            case result of
                Ok dataUrl -> ( { model | publicProfilePhotoInput = dataUrl, publicProfilePhotoChanged = True, publicProfileError = Nothing }, Cmd.none )
                Err error -> ( { model | publicProfileError = Just error }, Cmd.none )

        SavePublicProfile ->
            savePublicProfile model False

        ConfirmPublicProfileSlugChange ->
            savePublicProfile model True

        CancelPublicProfileSlugChange ->
            ( { model | confirmPublicProfileSlugChange = False }, Cmd.none )

        CopyPublicProfileLink ->
            ( model, jsCopyPublicProfileLink model.publicProfileSlugInput )

        DeletePublicProfile ->
            case ( model.authState, model.publicProfile ) of
                ( LoggedIn user, Just profile ) ->
                    ( { model | publicProfileLoading = True, publicProfileError = Nothing }, jsDeletePublicProfile { uid = user.uid, slug = profile.slug } )

                _ ->
                    ( { model | publicProfileError = Just (if model.language == EN then "Sign in to manage your public profile." else "Zaloguj się, aby zarządzać profilem publicznym.") }, Cmd.none )

        ClickLogout ->
            ( { model | authState = LoggedOut, viewState = LoginView, apiaries = [], notes = [], notesByHive = Dict.empty, viewHistory = [] }
            , Cmd.batch [ jsLogout (), pushPathCmd model "/login" ]
            )

        ToggleDarkMode ->
            let
                newDarkMode =
                    not model.darkMode

                newModel =
                    { model | darkMode = newDarkMode }

                cmd =
                    case model.authState of
                        LoggedIn user ->
                            saveSettings user newModel

                        _ ->
                            Cmd.none
            in
            ( newModel, cmd )

        ChangeLanguage language ->
            let
                newModel =
                    refreshTodo { model | language = language }

                cmd =
                    case model.authState of
                        LoggedIn user ->
                            saveSettings user newModel

                        _ ->
                            Cmd.none
            in
            ( newModel, cmd )

        ToggleEnableTrutowiska ->
            let
                newEnable =
                    not model.enableTrutowiska

                newFilter =
                    if not newEnable && model.apiaryFilter == "trutowisko" then
                        "all"

                    else
                        model.apiaryFilter

                disablingCurrent =
                    not newEnable && (model.viewState == MatingApiariesView || model.previousPrimaryView == Just MatingApiariesView)

                nextView =
                    if disablingCurrent then
                        if model.enablePasieczyskaTowarowe then
                            CommercialApiariesView

                        else
                            SettingsView

                    else
                        model.viewState

                fallbackFilter =
                    if disablingCurrent && model.enablePasieczyskaTowarowe then
                        "towarowe"

                    else
                        newFilter

                newModel =
                    { model
                        | enableTrutowiska = newEnable
                        , apiaryFilter = fallbackFilter
                        , viewState = nextView
                        , previousPrimaryView =
                            if disablingCurrent then
                                Nothing

                            else
                                model.previousPrimaryView
                        , viewHistory =
                            if newEnable then
                                model.viewHistory

                            else
                                []
                    }

                cmd =
                    case model.authState of
                        LoggedIn user ->
                            saveSettings user newModel

                        _ ->
                            Cmd.none
            in
            ( newModel, cmd )

        ToggleEnablePasieczyskaTowarowe ->
            let
                newEnable =
                    not model.enablePasieczyskaTowarowe

                newFilter =
                    if not newEnable && model.apiaryFilter == "towarowe" then
                        if model.enableTrutowiska then
                            "trutowisko"

                        else
                            "all"

                    else
                        model.apiaryFilter

                disablingCurrent =
                    not newEnable && (model.viewState == CommercialApiariesView || model.previousPrimaryView == Just CommercialApiariesView)

                nextView =
                    if disablingCurrent then
                        if model.enableTrutowiska then
                            MatingApiariesView

                        else
                            SettingsView

                    else
                        model.viewState

                fallbackFilter =
                    if disablingCurrent && model.enableTrutowiska then
                        "trutowisko"

                    else
                        newFilter

                newModel =
                    { model
                        | enablePasieczyskaTowarowe = newEnable
                        , apiaryFilter = fallbackFilter
                        , viewState = nextView
                        , previousPrimaryView =
                            if disablingCurrent then
                                Nothing

                            else
                                model.previousPrimaryView
                        , viewHistory =
                            if newEnable then
                                model.viewHistory

                            else
                                []
                    }

                cmd =
                    case model.authState of
                        LoggedIn user ->
                            saveSettings user newModel

                        _ ->
                            Cmd.none
            in
            ( newModel, cmd )

        ToggleEnableQueenRearing ->
            let
                enabled =
                    not model.enableQueenRearing

                disablingCurrent =
                    not enabled && (model.viewState == QueenRearingView || model.previousPrimaryView == Just QueenRearingView)

                fallback =
                    if disablingCurrent then
                        if model.enablePasieczyskaTowarowe then
                            CommercialApiariesView

                        else if model.enableTrutowiska then
                            MatingApiariesView

                        else
                            SettingsView

                    else
                        model.viewState

                fallbackFilter =
                    if disablingCurrent then
                        if model.enablePasieczyskaTowarowe then
                            "towarowe"

                        else if model.enableTrutowiska then
                            "trutowisko"

                        else
                            model.apiaryFilter

                    else
                        model.apiaryFilter

                newModel =
                    { model
                        | enableQueenRearing = enabled
                        , viewState = fallback
                        , apiaryFilter = fallbackFilter
                        , previousPrimaryView =
                            if disablingCurrent then
                                Nothing

                            else
                                model.previousPrimaryView
                        , viewHistory =
                            if enabled then
                                model.viewHistory

                            else
                                []
                    }

                cmd =
                    case model.authState of
                        LoggedIn user ->
                            saveSettings user newModel

                        _ ->
                            Cmd.none
            in
            ( newModel, cmd )

        ToggleEnableBreedingEvaluation ->
            if not model.enablePasieczyskaTowarowe then
                ( model, Cmd.none )

            else
                let
                    updated = { model | enableBreedingEvaluation = not model.enableBreedingEvaluation }
                in
                case model.authState of
                    LoggedIn user ->
                        ( updated, saveSettings user updated )

                    LoggedOut ->
                        ( updated, Cmd.none )

        ToggleMainMenu ->
            ( { model | menuExpanded = not model.menuExpanded }, Cmd.none )

        ToggleSettingsSection section ->
            let
                newExpanded =
                    if List.member section model.expandedSettingsSections then
                        List.filter (\s -> s /= section) model.expandedSettingsSections

                    else
                        section :: model.expandedSettingsSections
            in
            ( { model | expandedSettingsSections = newExpanded }, Cmd.none )

        ToggleHiveSection section ->
            ( { model | expandedHiveSections = toggleHiveSection section model.expandedHiveSections }, Cmd.none )

        BreedingEvaluationInput key value ->
            ( { model
                | breedingEvaluationForm = Dict.insert key value model.breedingEvaluationForm
                , breedingEvaluationErrors = Dict.remove key model.breedingEvaluationErrors
              }
            , Cmd.none
            )

        ToggleBreedingDisease option checked ->
            let
                current =
                    Dict.get "Q20" model.breedingEvaluationForm
                        |> Maybe.withDefault ""
                        |> String.split ","
                        |> List.map String.trim
                        |> List.filter (\value -> value /= "")

                updated =
                    Breeding.setDiseaseSelection current option checked
            in
            ( { model
                | breedingEvaluationForm = Dict.insert "Q20" (String.join ", " updated) model.breedingEvaluationForm
                , breedingEvaluationErrors = Dict.remove "Q20" model.breedingEvaluationErrors
              }
            , Cmd.none
            )

        AddBreedingHoneyFlow ->
            ( { model | breedingEvaluationHoneyFlows = model.breedingEvaluationHoneyFlows ++ [ { name = "", kg = "" } ] }, Cmd.none )

        RemoveBreedingHoneyFlow index ->
            ( { model
                | breedingEvaluationHoneyFlows =
                    List.indexedMap (\i flow -> ( i, flow )) model.breedingEvaluationHoneyFlows
                        |> List.filterMap (\( i, flow ) -> if i == index then Nothing else Just flow)
              }
            , Cmd.none
            )

        UpdateBreedingHoneyFlow index field value ->
            ( { model
                | breedingEvaluationHoneyFlows =
                    List.indexedMap
                        (\i flow ->
                            if i /= index then
                                flow

                            else if field == "name" then
                                { flow | name = value }

                            else
                                { flow | kg = value }
                        )
                        model.breedingEvaluationHoneyFlows
                , breedingEvaluationErrors = Dict.remove "Q17" model.breedingEvaluationErrors
              }
            , Cmd.none
            )

        SaveBreedingEvaluation apiaryId hiveId authorId authorEmail ->
            if model.breedingEvaluationSaving then
                ( model, Cmd.none )

            else
                let
                    effectiveForm =
                        if Dict.get "DATA" model.breedingEvaluationForm == Nothing && model.currentDate /= "" then
                            Dict.insert "DATA" model.currentDate model.breedingEvaluationForm

                        else
                            model.breedingEvaluationForm

                    errors =
                        Breeding.validateForm model.currentDate effectiveForm model.breedingEvaluationHoneyFlows
                in
                if Dict.isEmpty errors then
                    case model.authState of
                        LoggedIn _ ->
                            ( { model
                                | breedingEvaluationForm = effectiveForm
                                , breedingEvaluationErrors = Dict.empty
                                , breedingEvaluationSaving = True
                                , errorMessage = Nothing
                              }
                            , jsSaveBreedingEvaluation
                                { apiaryId = apiaryId
                                , hiveId = hiveId
                                , text = Breeding.formatNote (model.language == EN) effectiveForm model.breedingEvaluationHoneyFlows
                                , authorId = authorId
                                , authorEmail = authorEmail
                                , tags = []
                                }
                            )

                        LoggedOut ->
                            ( model, Cmd.none )

                else
                    ( { model | breedingEvaluationForm = effectiveForm, breedingEvaluationErrors = errors }, Cmd.none )

        BreedingEvaluationSaved _ ->
            let
                expanded =
                    if List.member "evaluation" model.expandedHiveSections then
                        model.expandedHiveSections

                    else
                        "evaluation" :: model.expandedHiveSections
            in
            ( { model
                | breedingEvaluationForm = Dict.empty
                , breedingEvaluationHoneyFlows = []
                , breedingEvaluationErrors = Dict.empty
                , breedingEvaluationSaving = False
                , expandedHiveSections = expanded
                , successMessage = Just (if model.language == EN then "Review saved." else "Przegląd zapisany.")
              }
            , Cmd.none
            )

        OpenBreedingExport scope apiaryId hiveId hiveName returnFocusTestId ->
            let
                ( fromDate, toDate ) =
                    if Breeding.isValidDate model.currentDate then
                        Breeding.defaultRange model.currentDate

                    else
                        ( "", "" )

                dialog =
                    { scope = scope
                    , apiaryId = apiaryId
                    , hiveId = hiveId
                    , hiveName = hiveName
                    , from = fromDate
                    , to = toDate
                    , error = Nothing
                    , returnFocusTestId = returnFocusTestId
                    }
            in
            ( { model | breedingExportDialog = Just dialog, breedingExportBusy = False }
            , jsFocusElement "evaluation-export-from"
            )

        UpdateBreedingExportDate field value ->
            ( { model
                | breedingExportDialog =
                    model.breedingExportDialog
                        |> Maybe.map
                            (\dialog ->
                                if field == "from" then
                                    { dialog | from = value, error = Nothing }

                                else
                                    { dialog | to = value, error = Nothing }
                            )
              }
            , Cmd.none
            )

        CloseBreedingExport ->
            if model.breedingExportBusy then
                ( model, Cmd.none )

            else
                let
                    focusCmd =
                        model.breedingExportDialog
                            |> Maybe.map (\dialog -> jsFocusElement dialog.returnFocusTestId)
                            |> Maybe.withDefault Cmd.none
                in
                ( { model | breedingExportDialog = Nothing, breedingExportBusy = False }, focusCmd )

        ConfirmBreedingExport ->
            case model.breedingExportDialog of
                Just dialog ->
                    case Breeding.validateRange dialog.from dialog.to of
                        Err message ->
                            ( { model | breedingExportDialog = Just { dialog | error = Just message } }, Cmd.none )

                        Ok () ->
                            ( { model | breedingExportBusy = True, breedingExportDialog = Just { dialog | error = Nothing } }
                            , jsLoadBreedingEvaluationNotes
                                { scope = dialog.scope
                                , apiaryId = dialog.apiaryId
                                , hiveId = dialog.hiveId
                                , apiaryName =
                                    model.apiaries
                                        |> List.filter (\apiary -> apiary.id == dialog.apiaryId)
                                        |> List.head
                                        |> Maybe.map .name
                                        |> Maybe.withDefault ""
                                , hiveName = dialog.hiveName
                                }
                            )

                Nothing ->
                    ( model, Cmd.none )

        BreedingExportNotesReceived result ->
            case ( result, model.breedingExportDialog ) of
                ( Ok payload, Just dialog ) ->
                    let
                        entries =
                            Breeding.exportRows dialog.from dialog.to payload.groups
                    in
                    if List.isEmpty entries then
                        ( { model
                            | breedingExportBusy = False
                            , breedingExportDialog =
                                Just
                                    { dialog
                                        | error =
                                            Just
                                                (if model.language == EN then
                                                    "No reviews in the selected range."

                                                 else
                                                    "Brak przeglądów w wybranym zakresie."
                                                )
                                    }
                          }
                        , Cmd.none
                        )

                    else
                        let
                            fileName =
                                if dialog.scope == "all" then
                                    Breeding.fileNameForAll dialog.from dialog.to

                                else
                                    Breeding.fileNameForHive dialog.hiveId dialog.from dialog.to

                            focusCmd =
                                if dialog.returnFocusTestId == "" then
                                    Cmd.none

                                else
                                    jsFocusElement dialog.returnFocusTestId
                        in
                        ( { model
                            | breedingExportDialog = Nothing
                            , breedingExportBusy = False
                            , successMessage =
                                Just
                                    (if model.language == EN then
                                        "Evaluation data exported."

                                     else
                                        "Wyeksportowano dane z oceny."
                                    )
                          }
                        , Cmd.batch
                            [ jsDownloadCsv { fileName = fileName, content = Breeding.buildCsv (model.language == EN) entries }
                            , focusCmd
                            ]
                        )

                ( Err err, Just dialog ) ->
                    ( { model
                        | breedingExportBusy = False
                        , breedingExportDialog = Just { dialog | error = Just err }
                      }
                    , Cmd.none
                    )

                ( _, Nothing ) ->
                    ( { model | breedingExportBusy = False }, Cmd.none )

        OpenPrivacyPolicy ->
            ( { model | showPrivacyPolicy = True }, Cmd.none )

        ClosePrivacyPolicy ->
            ( { model | showPrivacyPolicy = False }, Cmd.none )

        SetConsent consent ->
            ( { model | consentDecided = True, consentAnalytics = consent.analytics }
            , jsSaveConsent { necessary = consent.necessary, analytics = consent.analytics }
            )

        ToggleConsentAnalytics ->
            let
                newAnalytics =
                    not model.consentAnalytics
            in
            ( { model | consentAnalytics = newAnalytics }
            , jsSaveConsent { necessary = True, analytics = newAnalytics }
            )

        OpenAccountDeletion ->
            ( { model | showAccountDeletion = True, deletionPhrase = "", deletionError = Nothing }, Cmd.none )

        CloseAccountDeletion ->
            if model.deletionBusy then
                ( model, Cmd.none )

            else
                ( { model | showAccountDeletion = False, deletionError = Nothing }, Cmd.none )

        UpdateDeletionPhrase phrase ->
            ( { model | deletionPhrase = phrase, deletionError = Nothing }, Cmd.none )

        SubmitAccountDeletion ->
            if model.deletionBusy then
                ( model, Cmd.none )

            else if model.deletionPhrase /= "Tak, usuwam konto!" then
                ( { model | deletionError = Just "Wpisana fraza jest nieprawidłowa." }, Cmd.none )

            else
                ( { model | deletionBusy = True, deletionError = Nothing }, jsDeleteAccount model.deletionPhrase )

        AccountDeletionFinished result ->
            case result of
                Ok _ ->
                    ( { model
                        | showAccountDeletion = False
                        , deletionBusy = False
                        , authState = LoggedOut
                        , viewState = LoginView
                        , viewHistory = []
                        , successMessage =
                            Just
                                (if model.language == EN then
                                    "Your account and data were deleted."

                                 else
                                    "Konto i dane zostały usunięte."
                                )
                      }
                    , jsLogout ()
                    )

                Err err ->
                    ( { model | deletionBusy = False, deletionError = Just err }, Cmd.none )

        UpdateQueenSetting setting raw ->
            case String.toInt raw of
                Nothing ->
                    ( model, Cmd.none )

                Just parsed ->
                    let
                        candidate =
                            case setting of
                                "graft" ->
                                    { model | defaultGraftCount = Basics.max 1 parsed }

                                "starter" ->
                                    { model | starterDurationDays = clamp 1 10 parsed }

                                "isolation" ->
                                    { model | isolationDay = parsed }

                                _ ->
                                    { model | emergenceDay = parsed }

                        valid =
                            candidate.isolationDay > candidate.starterDurationDays && candidate.emergenceDay >= candidate.isolationDay

                        newModel =
                            if valid then
                                candidate

                            else
                                { candidate | errorMessage = Just "Isolation must follow starter transfer and emergence must not precede isolation." }

                        cmd =
                            if valid then
                                case model.authState of
                                    LoggedIn user ->
                                        saveSettings user newModel

                                    _ ->
                                        Cmd.none

                            else
                                Cmd.none
                    in
                    ( newModel, cmd )

        ToggleEnableVarroaMonitoring ->
            let
                newEnable =
                    not model.enableVarroaMonitoring

                newModel =
                    { model
                        | enableVarroaMonitoring = newEnable
                        , commercialHiveSubView =
                            if not newEnable && model.commercialHiveSubView == CHSubViewVarroa then
                                CHSubViewHives

                            else
                                model.commercialHiveSubView
                        , varroaSelectedHiveId =
                            if not newEnable then
                                Nothing

                            else
                                model.varroaSelectedHiveId
                        , varroaChartDateFrom =
                            if not newEnable then
                                ""

                            else
                                model.varroaChartDateFrom
                        , varroaChartDateTo =
                            if not newEnable then
                                ""

                            else
                                model.varroaChartDateTo
                    }

                cmd =
                    case model.authState of
                        LoggedIn user ->
                            saveSettings user newModel

                        _ ->
                            Cmd.none
            in
            ( newModel, cmd )

        ToggleVarroaSubView apiaryId subView ->
            if subView == CHSubViewVarroa then
                if model.varroaLoadedApiaryId == Just apiaryId && model.varroaError == Nothing then
                    ( { model | commercialHiveSubView = subView, varroaSelectedHiveId = Nothing, varroaChartDateFrom = "", varroaChartDateTo = "" }, Cmd.none )

                else
                    ( { model
                        | commercialHiveSubView = subView
                        , varroaSelectedHiveId = Nothing
                        , varroaChartDateFrom = ""
                        , varroaChartDateTo = ""
                        , varroaLoadedApiaryId = Just apiaryId
                        , varroaLoading = True
                        , varroaError = Nothing
                      }
                    , jsLoadVarroaMeasurements { apiaryId = apiaryId }
                    )

            else
                ( { model | commercialHiveSubView = subView, varroaSelectedHiveId = Nothing, varroaChartDateFrom = "", varroaChartDateTo = "" }, Cmd.none )

        VarroaLoadMeasurements ->
            ( { model | varroaLoading = True, varroaError = Nothing }, jsLoadVarroaMeasurements { apiaryId = model.varroaLoadedApiaryId |> Maybe.withDefault "" } )

        VarroaMeasurementsReceived result ->
            case result of
                Ok data ->
                    ( { model
                        | varroaMeasurements = data.hives
                        , varroaLoading = False
                        , varroaError = Nothing
                        , varroaLoadedApiaryId = Just data.apiaryId
                        , varroaIgnoredCount = data.ignoredCount
                      }
                    , Cmd.none
                    )

                Err err ->
                    ( { model | varroaLoading = False, varroaError = Just err }, Cmd.none )

        VarroaLoadMeasurementsFinished ->
            ( { model | varroaLoading = False }, Cmd.none )

        VarroaMeasurementError err ->
            ( { model | varroaError = Just err, varroaLoading = False }, Cmd.none )

        UpdateVarroaFormInsertionDate val ->
            ( { model | varroaFormInsertionDate = val, varroaFormError = Nothing }, Cmd.none )

        UpdateVarroaFormRemovalDate val ->
            ( { model | varroaFormRemovalDate = val, varroaFormError = Nothing }, Cmd.none )

        UpdateVarroaFormMiteCount val ->
            ( { model | varroaFormMiteCount = val, varroaFormError = Nothing }, Cmd.none )

        UpdateVarroaFormBeeCount val ->
            ( { model | varroaFormBeeCount = val, varroaFormError = Nothing }, Cmd.none )

        UpdateVarroaFormResultPreview val ->
            ( { model | varroaFormResultPreview = val }, Cmd.none )

        SetApiaryVarroaMethod apiaryId rawMethod ->
            let
                normalizedMethod =
                    if rawMethod == "na100pszczol" then
                        "na100pszczol"

                    else
                        "osyp"

                targetApiary =
                    List.head (List.filter (\a -> a.id == apiaryId) model.apiaries)
            in
            case targetApiary of
                Just apiary ->
                    if apiary.apiaryType == "trutowisko" then
                        ( model, Cmd.none )

                    else
                        ( { model
                            | apiaries =
                                List.map
                                    (\a ->
                                        if a.id == apiaryId then
                                            { a | varroaMonitoringMethod = normalizedMethod }

                                        else
                                            a
                                    )
                                    model.apiaries
                            , varroaFormError = Nothing
                            , varroaFormResultPreview = ""
                          }
                        , jsUpdateApiary { apiaryId = apiary.id, name = apiary.name, varroaMonitoringMethod = normalizedMethod }
                        )

                Nothing ->
                    ( model, Cmd.none )

        SelectVarroaHive hiveId ->
            ( { model | varroaSelectedHiveId = if hiveId == "" then Nothing else Just hiveId }, Cmd.none )

        ClearVarroaSelection ->
            ( { model | varroaSelectedHiveId = Nothing }, Cmd.none )

        UpdateVarroaChartDateFrom val ->
            ( { model | varroaChartDateFrom = val }, Cmd.none )

        UpdateVarroaChartDateTo val ->
            ( { model | varroaChartDateTo = val }, Cmd.none )

        ClearVarroaChartDateRange ->
            ( { model | varroaChartDateFrom = "", varroaChartDateTo = "" }, Cmd.none )

        SaveVarroaMeasurement apiaryId selectedHiveId ->
            let
                apiary =
                    List.head (List.filter (\a -> a.id == apiaryId) model.apiaries)

                method =
                    apiary |> Maybe.map .varroaMonitoringMethod |> Maybe.withDefault "osyp"

                selectedHive =
                    List.head (List.filter (\h -> h.id == selectedHiveId) model.hives)

                hiveMonitored =
                    selectedHive |> Maybe.map .varroaMonitoringEnabled |> Maybe.withDefault False
            in
            case ( apiary, selectedHive, hiveMonitored ) of
                ( Just _, Just hive, True ) ->
                    let
                        insertionDate =
                            if method == "osyp" then
                                model.varroaFormInsertionDate

                            else if String.trim model.varroaFormInsertionDate == "" then
                                model.currentDate

                            else
                                model.varroaFormInsertionDate

                        removalDate =
                            if method == "osyp" then
                                model.varroaFormRemovalDate

                            else
                                model.currentDate

                        miteCountStr =
                            String.trim model.varroaFormMiteCount

                        beeCount =
                            model.varroaFormBeeCount

                        miteCount =
                            String.toFloat (String.replace "," "." miteCountStr)
                    in
                    case ( method, miteCount, ( insertionDate, removalDate ) ) of
                        ( "osyp", Just mc, ( insDate, remDate ) ) ->
                            if mc < 0 then
                                ( { model | varroaFormError = Just (if model.language == EN then "Mite count cannot be negative." else "Liczba roztoczy nie może być ujemna.") }, Cmd.none )

                            else if String.trim insDate == "" || String.trim remDate == "" then
                                ( { model | varroaFormError = Just (if model.language == EN then "Please fill in both dates." else "Wypełnij obie daty.") }, Cmd.none )

                            else if not (isValidWorkFrameDate insDate) || not (isValidWorkFrameDate remDate) then
                                ( { model | varroaFormError = Just (if model.language == EN then "Enter valid dates." else "Podaj poprawne daty.") }, Cmd.none )

                            else if isFutureWorkFrameDate model.currentDate insDate || isFutureWorkFrameDate model.currentDate remDate then
                                ( { model | varroaFormError = Just (if model.language == EN then "Measurement dates cannot be in the future." else "Daty pomiaru nie mogą być w przyszłości.") }, Cmd.none )

                            else if remDate < insDate then
                                ( { model | varroaFormError = Just (if model.language == EN then "Removal date must not be earlier than insertion date." else "Data wyjęcia nie może być wcześniejsza niż data włożenia.") }, Cmd.none )

                            else if remDate == insDate then
                                ( { model | varroaFormError = Just (if model.language == EN then "Measurement period must be at least one day." else "Okres pomiaru musi wynosić co najmniej jeden dzień.") }, Cmd.none )

                            else
                                let
                                    days =
                                        case ( parseDate insDate, parseDate remDate ) of
                                            ( Just (iy, im, id), Just (ry, rm, rd) ) ->
                                                dateToDays ry rm rd - dateToDays iy im id

                                            _ ->
                                                1

                                    dailyDrop =
                                        VarroaMeasurement.calcOsypResult mc days

                                    resultText =
                                        if model.language == EN then
                                            String.fromFloat dailyDrop ++ " mites/day"

                                        else
                                            String.fromFloat dailyDrop ++ " roztoczy/dzień"

                                    noteText =
                                        VarroaMeasurement.formatNoteOsyp insDate remDate mc dailyDrop

                                    tags =
                                        [ "varroa" ]

                                    authorId =
                                        case model.authState of
                                            LoggedIn u ->
                                                u.uid

                                            _ ->
                                                ""

                                    authorEmail =
                                        case model.authState of
                                            LoggedIn u ->
                                                u.email

                                            _ ->
                                                ""
                                in
                                ( { model
                                    | varroaFormResultPreview = resultText
                                    , varroaFormError = Nothing
                                  }
                                , jsSaveVarroaMeasurement
                                    { apiaryId = apiaryId
                                    , hiveId = hive.id
                                    , text = noteText
                                    , authorId = authorId
                                    , authorEmail = authorEmail
                                    , tags = tags
                                    }
                                )

                        ( "na100pszczol", Just mc, _ ) ->
                            if mc < 0 then
                                ( { model | varroaFormError = Just (if model.language == EN then "Mite count cannot be negative." else "Liczba roztoczy nie może być ujemna.") }, Cmd.none )

                            else if not (isValidWorkFrameDate insertionDate) then
                                ( { model | varroaFormError = Just (if model.language == EN then "Enter a valid measurement date." else "Podaj poprawną datę pomiaru.") }, Cmd.none )

                            else if isFutureWorkFrameDate model.currentDate insertionDate then
                                ( { model | varroaFormError = Just (if model.language == EN then "The measurement date cannot be in the future." else "Data pomiaru nie może być w przyszłości.") }, Cmd.none )

                            else if beeCount <= 0 then
                                ( { model | varroaFormError = Just (if model.language == EN then "Please select a bee count." else "Wybierz liczbę pszczół.") }, Cmd.none )

                            else
                                let
                                    result =
                                        VarroaMeasurement.calcPowderResult mc beeCount

                                    resultText =
                                        String.fromFloat result ++ " %"

                                    noteText =
                                        VarroaMeasurement.formatNotePowder insertionDate beeCount mc result

                                    tags =
                                        [ "varroa" ]

                                    authorId =
                                        case model.authState of
                                            LoggedIn u ->
                                                u.uid

                                            _ ->
                                                ""

                                    authorEmail =
                                        case model.authState of
                                            LoggedIn u ->
                                                u.email

                                            _ ->
                                                ""
                                in
                                ( { model
                                    | varroaFormResultPreview = resultText
                                    , varroaFormError = Nothing
                                  }
                                , jsSaveVarroaMeasurement
                                    { apiaryId = apiaryId
                                    , hiveId = hive.id
                                    , text = noteText
                                    , authorId = authorId
                                    , authorEmail = authorEmail
                                    , tags = tags
                                    }
                                )

                        _ ->
                            ( { model | varroaFormError = Just (if model.language == EN then "Invalid measurement data." else "Nieprawidłowe dane pomiaru.") }, Cmd.none )

                ( _, _, False ) ->
                    ( { model | varroaFormError = Just (if model.language == EN then "Hive monitoring is not enabled." else "Monitorowanie ula nie jest włączone.") }, Cmd.none )

                _ ->
                    ( { model | varroaFormError = Just (if model.language == EN then "Please select a hive and apiary." else "Wybierz ul i pasiekę.") }, Cmd.none )

        VarroaMeasurementSaved { apiaryId, hiveId } ->
            ( { model
                | varroaFormInsertionDate = ""
                , varroaFormRemovalDate = ""
                , varroaFormMiteCount = ""
                , varroaFormBeeCount = 0
                , varroaFormResultPreview = ""
                , varroaFormError = Nothing
                , varroaLoadedApiaryId = Just apiaryId
                , varroaLoading = True
              }
            , Cmd.batch
                [ jsLoadVarroaMeasurements { apiaryId = apiaryId }
                , jsLoadNotes { apiaryId = apiaryId, hiveId = hiveId }
                ]
            )

        RefreshVarroaMeasurements ->
            ( { model | varroaLoading = True, varroaError = Nothing }
            , jsLoadVarroaMeasurements { apiaryId = model.varroaLoadedApiaryId |> Maybe.withDefault "" } )

        AuthStateUpdated { uid, email } ->
            if uid == "" then
                ( { model | authState = LoggedOut, viewState = if isPublicView model.viewState then model.viewState else LoginView, apiaries = [], notes = [], notesByHive = Dict.empty, viewHistory = [] }, Cmd.none )

            else
                let
                    user =
                        { uid = uid, email = email }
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
                  }
                , Cmd.batch [ jsSetActiveView [ "apiaries", "apiaries-details" ]
                            , jsLoadApiaries uid
                            , jsLoadUserSettings { uid = uid, email = email }
                            , jsLoadApiariesDetails ()
                            , jsLoadQueenRearing uid
                            , jsLoadOwnerPublicProfile uid
                            ]
                )

        LoadApiariesData uid ->
            ( model, jsLoadApiaries uid )

        LoadApiariesDetails ->
            ( model, jsLoadApiariesDetails () )

        HivesHasMoreChanged hasMore ->
            ( { model | hivesHasMore = hasMore }, Cmd.none )

        UlikiHasMoreChanged hasMore ->
            ( { model | ulikiHasMore = hasMore }, Cmd.none )

        NotesHasMoreChanged hasMore ->
            ( { model | notesHasMore = hasMore }, Cmd.none )

        LoadMoreHives ->
            case model.viewState of
                HiveListView { apiaryId } ->
                    ( model, jsLoadMoreHives { apiaryId = apiaryId } )

                _ ->
                    ( model, Cmd.none )

        LoadMoreUliki ->
            case model.viewState of
                UlikListView { apiaryId } ->
                    ( model, jsLoadMoreUliki { apiaryId = apiaryId } )

                _ ->
                    ( model, Cmd.none )

        LoadMoreNotes ->
            case model.viewState of
                HiveDetailView { apiaryId, hiveId } ->
                    ( model, jsLoadMoreNotes { apiaryId = apiaryId, hiveId = hiveId } )

                _ ->
                    ( model, Cmd.none )

        UserSettingsReceived result ->
            case result of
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

        ExportQueenRearingSeries ->
            let
                content = QueenCsv.series (model.language == EN) model.queenRearingData
            in
            if List.isEmpty model.queenRearingData.rearingBatches || model.currentDate == "" then
                ( model, Cmd.none )
            else
                ( model, jsDownloadCsv { fileName = "beelog-hodowla-matek-serie-" ++ model.currentDate ++ ".csv", content = content } )

        ExportQueenRearingResources ->
            let
                data = model.queenRearingData
                hasResources = not (List.isEmpty data.breederQueens && List.isEmpty data.starterColonies && List.isEmpty data.finisherColonies && List.isEmpty data.breedingFrames)
            in
            if not hasResources || model.currentDate == "" then
                ( model, Cmd.none )
            else
                ( model, jsDownloadCsv { fileName = "beelog-hodowla-matek-zasoby-" ++ model.currentDate ++ ".csv", content = QueenCsv.resources (model.language == EN) data } )

        ExportQueenRearingAvailability ->
            let
                english =
                    model.language == EN

                missingLineLabel =
                    if english then
                        "(no line)"

                    else
                        "(brak linii)"

                availability =
                    QueenDomain.calculateLineAvailability
                        { currentDate = model.currentDate
                        , startDate = model.queenRearingAvailabilityStartDate
                        , endDate = model.queenRearingAvailabilityEndDate
                        , hatchingToMatingDays = model.hatchingToMatingDays
                        , selectedLines = model.queenRearingAvailabilitySelectedLines
                        , missingLineLabel = missingLineLabel
                        }
                        model.queenRearingData.breederQueens
                        model.queenRearingData.rearingBatches
            in
            if List.isEmpty availability.rows || model.currentDate == "" then
                ( model, Cmd.none )

            else
                ( model, jsDownloadCsv { fileName = "beelog-dostepnosc-matek-" ++ model.currentDate ++ ".csv", content = QueenCsv.availability english availability.rows } )

        QueenRearingDataReceived result ->
            case result of
                Ok data ->
                    let
                        nextCombinePopup =
                            case model.combinePopup of
                                Just popup ->
                                    let
                                        sourceCompleted =
                                            List.any (\b -> b.id == popup.sourceBatchId && b.status == QueenDomain.Completed) data.rearingBatches
                                    in
                                    if sourceCompleted then
                                        Nothing

                                    else
                                        Just popup

                                Nothing ->
                                    Nothing

                        updatedModel =
                            refreshTodo { model | queenRearingData = data, queenRearingLoaded = True, combinePopup = nextCombinePopup }
                    in
                    case model.pendingDeepLink of
                        Just (PendingBreedingFrame frameKey) ->
                            let
                                target =
                                    case QueenDomain.resolveBreedingFrameNfcTarget frameKey data.breedingFrames data.rearingBatches of
                                        QueenDomain.TargetBatch batchId ->
                                            QueenRearingBatchView batchId

                                        QueenDomain.TargetSeriesList ->
                                            QueenRearingView
                            in
                            applyNavigation RecordView
                                target
                                { updatedModel
                                    | queenRearingSubView = QRSubViewList
                                    , pendingDeepLink = Nothing
                                }

                        _ ->
                            ( updatedModel, Cmd.none )

                Err error ->
                    ( { model | queenRearingLoaded = True, errorMessage = Just ("Queen-rearing data could not be read: " ++ error) }, Cmd.none )

        HashChanged hash ->
            if String.startsWith "#apiary/" hash then
                let
                    apiaryId = String.dropLeft (String.length "#apiary/") hash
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
                                    case QueenDomain.resolveBreedingFrameNfcTarget frameKey model.queenRearingData.breedingFrames model.queenRearingData.rearingBatches of
                                        QueenDomain.TargetBatch batchId ->
                                            QueenRearingBatchView batchId

                                        QueenDomain.TargetSeriesList ->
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

        QueenRearingInput key value ->
            let
                baseForm =
                    Dict.insert key value model.queenRearingForm

                nextForm =
                    if key == "breedingFrameId" then
                        case List.filter (\f -> f.id == value) model.queenRearingData.breedingFrames |> List.head of
                            Just frame ->
                                Dict.insert "graftCount" (String.fromInt frame.larvaeCount) baseForm

                            Nothing ->
                                baseForm

                    else
                        baseForm
            in
            ( { model | queenRearingForm = nextForm }, Cmd.none )

        SaveQueenResource kind ->
            case model.authState of
                LoggedIn user ->
                    let
                        editingId =
                            Maybe.map .id model.editingQueenResource

                        isEditing =
                            model.editingQueenResource /= Nothing

                        tr en pl =
                            if model.language == EN then
                                en

                            else
                                pl

                        validationError =
                            if kind == "breedingFrames" then
                                let
                                    frameNumber =
                                        String.trim (queenFormValue "breedingFrames.number" model)

                                    larvaeCount =
                                        String.toInt (queenFormValue "breedingFrames.larvaeCount" model) |> Maybe.withDefault 0

                                    nfcTagId =
                                        String.trim (queenFormValue "breedingFrames.nfcTagId" model)
                                in
                                if frameNumber == "" then
                                    Just (tr "Enter a breeding frame number." "Podaj numer ramki hodowlanej.")

                                else if not (QueenDomain.isBreedingFrameNumberUnique frameNumber editingId model.queenRearingData.breedingFrames) then
                                    Just (tr "A breeding frame with this number already exists." "Ramka hodowlana o tym numerze już istnieje.")

                                else if larvaeCount <= 0 then
                                    Just (tr "Enter a positive larvae count." "Podaj dodatnią liczbę larw do przełożenia.")

                                else if isEditing && nfcTagId == "" then
                                    Just (tr "Enter an NFC tag code." "Podaj kod NFC ramki.")

                                else if nfcTagId /= "" && not (QueenDomain.isBreedingFrameNfcTagUnique nfcTagId editingId model.queenRearingData.breedingFrames) then
                                    Just (tr "This NFC tag code is already assigned to another breeding frame." "Ten kod NFC jest już przypisany do innej ramki hodowlanej.")

                                else
                                    Nothing

                            else
                                Nothing
                    in
                    case validationError of
                        Just errMsg ->
                            ( { model | errorMessage = Just errMsg }, Cmd.none )

                        Nothing ->
                            let
                                fields =
                                    queenResourceFields kind isEditing model

                                command =
                                    case model.editingQueenResource of
                                        Just editing ->
                                            jsUpdateQueenResource { uid = user.uid, kind = editing.kind, id = editing.id, fields = fields }

                                        Nothing ->
                                            jsCreateQueenResource { uid = user.uid, kind = kind, fields = fields }
                            in
                            ( { model | editingQueenResource = Nothing, queenRearingForm = clearQueenResourceForm kind model.queenRearingForm }
                            , Cmd.batch [ command, trackFeatureUsedCmd "queen_rearing" "manage_resources" ]
                            )

                _ ->
                    ( model, Cmd.none )

        EditQueenResource kind id ->
            let
                pairs =
                    if kind == "breederQueens" then
                        model.queenRearingData.breederQueens
                            |> List.filter (\item -> item.id == id)
                            |> List.head
                            |> Maybe.map (\item -> [ ( "breedLine", String.join " " (List.filter (\part -> part /= "") [ item.breed, item.line ]) ), ( "markingColor", item.markingColor ), ( "markingCode", item.markingCode ), ( "hiveNumber", String.fromInt item.hiveNumber ) ])
                            |> Maybe.withDefault []

                    else if kind == "breedingFrames" then
                        model.queenRearingData.breedingFrames
                            |> List.filter (\item -> item.id == id)
                            |> List.head
                            |> Maybe.map (\item -> [ ( "number", item.number ), ( "larvaeCount", String.fromInt item.larvaeCount ), ( "nfcTagId", item.nfcTagId ) ])
                            |> Maybe.withDefault []

                    else
                        let
                            colonies =
                                if kind == "starterColonies" then
                                    model.queenRearingData.starterColonies

                                else
                                    model.queenRearingData.finisherColonies
                        in
                        colonies
                            |> List.filter (\item -> item.id == id)
                            |> List.head
                            |> Maybe.map (\item -> [ ( "hiveNumber", String.fromInt item.hiveNumber ), ( "name", item.name ) ])
                            |> Maybe.withDefault []
            in
            ( { model | editingQueenResource = Just { kind = kind, id = id }, queenRearingForm = List.foldl (\( key, value ) form -> Dict.insert (kind ++ "." ++ key) value form) model.queenRearingForm pairs }, Cmd.none )

        CancelQueenResourceEdit ->
            ( { model | editingQueenResource = Nothing, queenRearingForm = clearQueenResourceForm (Maybe.withDefault "" (Maybe.map .kind model.editingQueenResource)) model.queenRearingForm }, Cmd.none )

        DeleteQueenResource kind id ->
            case model.authState of
                LoggedIn user ->
                    if kind == "breedingFrames" && QueenDomain.isBreedingFrameInActiveBatch id model.queenRearingData.rearingBatches then
                        ( { model
                            | errorMessage =
                                Just
                                    (if model.language == EN then
                                        "A breeding frame assigned to an active batch cannot be deleted."

                                     else
                                        "Nie można usunąć ramki hodowlanej przypisanej do aktywnej serii."
                                    )
                          }
                        , Cmd.none
                        )

                    else
                        let
                            ( navigatedModel, navCmd ) =
                                case model.viewState of
                                    QueenResourceDetailView info ->
                                        if info.kind == kind && info.id == id then
                                            applyNavigation ReplaceCurrent QueenRearingResourcesView model

                                        else
                                            ( model, Cmd.none )

                                    _ ->
                                        ( model, Cmd.none )
                        in
                        ( navigatedModel
                        , Cmd.batch
                            [ navCmd
                            , jsDeleteQueenResource { uid = user.uid, kind = kind, id = id }
                            , trackFeatureUsedCmd "queen_rearing" "manage_resources"
                            ]
                        )

                _ ->
                    ( model, Cmd.none )

        CreatePlannedRearingBatch ->
            case ( model.authState, String.toInt (String.left 4 model.currentDate) ) of
                ( LoggedIn user, Just year ) ->
                    ( { model | queenRearingForm = Dict.insert "graftCount" (String.fromInt model.defaultGraftCount) model.queenRearingForm }
                    , Cmd.batch
                        [ jsCreatePlannedRearingBatch { uid = user.uid, year = String.fromInt year, fields = Encode.object [ ( "createdAt", Encode.string model.currentDate ) ] }
                        , trackFeatureUsedCmd "queen_rearing" "create_batch"
                        ]
                    )

                _ ->
                    ( { model | errorMessage = Just "Choose a breeder queen and enter a positive whole graft count." }, Cmd.none )

        StartRearingBatch batchId ->
            case model.authState of
                LoggedIn user ->
                    case ( String.toInt (queenFormValue "graftCount" model), QueenDomain.calculateSchedule { graftCount = model.defaultGraftCount, starterDurationDays = model.starterDurationDays, isolationDay = model.isolationDay, emergenceDay = model.emergenceDay } (queenFormValue "graftedAt" model) ) of
                        ( Just graftCount, Just schedule ) ->
                            let
                                maybeBatch =
                                    List.filter (\b -> b.id == batchId) model.queenRearingData.rearingBatches
                                        |> List.head

                                formStarterId =
                                    queenFormValue "starterId" model

                                starterId =
                                    if formStarterId /= "" then
                                        formStarterId

                                    else
                                        maybeBatch |> Maybe.andThen .starterColonyId |> Maybe.withDefault ""

                                formBreedingFrameId =
                                    queenFormValue "breedingFrameId" model

                                breedingFrameId =
                                    if formBreedingFrameId /= "" then
                                        formBreedingFrameId

                                    else
                                        maybeBatch |> Maybe.andThen .breedingFrameId |> Maybe.withDefault ""

                                isBreedingFrameValid =
                                    breedingFrameId /= ""
                                        && List.any (\f -> f.id == breedingFrameId) model.queenRearingData.breedingFrames

                                graftDate =
                                    String.left 10 (String.trim (queenFormValue "graftedAt" model))

                                candidatePeriod =
                                    { startDate = graftDate
                                    , endDate = schedule.starterTransferAt
                                    }

                                isStarterAvailable =
                                    QueenDomain.isColonyAvailableForPeriod starterId True (Just batchId) candidatePeriod model.queenRearingData.rearingBatches
                                        && (model.queenRearingData.starterColonies
                                                |> List.filter (\c -> c.id == starterId)
                                                |> List.all (\c -> c.activeBatchId == Nothing || c.activeBatchId == Just batchId)
                                           )
                            in
                            if graftCount <= 0 || queenFormValue "breederQueenId" model == "" || starterId == "" then
                                ( { model | errorMessage = Just "Choose a breeder queen and enter a positive whole graft count." }, Cmd.none )

                            else if not isBreedingFrameValid then
                                ( { model
                                    | errorMessage =
                                        Just
                                            (if model.language == EN then
                                                "Choose a breeding frame with an NFC tag."

                                             else
                                                "Wybierz ramkę hodowlaną z tagiem NFC."
                                            )
                                  }
                                , Cmd.none
                                )

                            else if not isStarterAvailable then
                                ( { model | errorMessage = Just "The selected starter is already reserved." }, Cmd.none )

                            else
                                ( model
                                , Cmd.batch
                                    [ jsStartRearingBatch
                                        { uid = user.uid
                                        , batchId = batchId
                                        , starterId = starterId
                                        , breederQueenId = queenFormValue "breederQueenId" model
                                        , breedingFrameId = breedingFrameId
                                        , graftCount = graftCount
                                        , graftedAt = queenFormValue "graftedAt" model
                                        , timeZone = queenFormValue "timeZone" model
                                        , starterDurationDays = model.starterDurationDays
                                        , isolationDay = model.isolationDay
                                        , emergenceDay = model.emergenceDay
                                        , schedule =
                                            Encode.object
                                                [ ( "starterTransferAt", Encode.string schedule.starterTransferAt )
                                                , ( "isolationAt", Encode.string schedule.isolationAt )
                                                , ( "emergenceAt", Encode.string schedule.emergenceAt )
                                                ]
                                        }
                                    , trackFeatureUsedCmd "queen_rearing" "start_batch"
                                    ]
                                )

                        _ ->
                            ( { model | errorMessage = Just "The queen-rearing schedule defaults are invalid." }, Cmd.none )

                _ ->
                    ( model, Cmd.none )

        AssignRearingBatchResources batchId ->
            case ( model.authState, List.filter (\b -> b.id == batchId) model.queenRearingData.rearingBatches |> List.head ) of
                ( LoggedIn user, Just batch ) ->
                    let
                        starterId =
                            Dict.get ("assignStarterId." ++ batchId) model.queenRearingForm
                                |> Maybe.withDefault (Maybe.withDefault "" batch.starterColonyId)

                        finisherId =
                            Dict.get ("assignFinisherId." ++ batchId) model.queenRearingForm
                                |> Maybe.withDefault (Maybe.withDefault "" batch.finisherColonyId)

                        breedingFrameId =
                            Dict.get ("assignBreedingFrameId." ++ batchId) model.queenRearingForm
                                |> Maybe.withDefault (Maybe.withDefault "" batch.breedingFrameId)

                        rawGraftedAt =
                            if batch.status == QueenDomain.Planned then
                                let
                                    assignGraft =
                                        queenFormValue ("assignGraftedAt." ++ batchId) model

                                    formGraft =
                                        queenFormValue "graftedAt" model
                                in
                                if QueenDomain.isValidDateStr (String.left 10 (String.trim assignGraft)) then
                                    String.left 10 (String.trim assignGraft)

                                else if QueenDomain.isValidDateStr (String.left 10 (String.trim formGraft)) then
                                    String.left 10 (String.trim formGraft)

                                else
                                    batch.graftedAt

                            else
                                batch.graftedAt

                        graftDate =
                            String.left 10 (String.trim rawGraftedAt)

                        hasValidGraftDate =
                            QueenDomain.isValidDateStr graftDate

                        transferDate =
                            if hasValidGraftDate then
                                QueenDomain.resolveMilestoneDate batch.starterTransferAt batch.starterDurationDays graftDate

                            else
                                ""

                        isolationDate =
                            if hasValidGraftDate then
                                QueenDomain.resolveMilestoneDate batch.isolationAt batch.isolationDay graftDate

                            else
                                ""

                        starterPeriod =
                            { startDate = graftDate, endDate = transferDate }

                        finisherPeriod =
                            { startDate = transferDate, endDate = isolationDate }

                        starterConflict =
                            if starterId /= "" && hasValidGraftDate then
                                not (QueenDomain.isColonyAvailableForPeriod starterId True (Just batchId) starterPeriod model.queenRearingData.rearingBatches)
                                    || (batch.status == QueenDomain.InStarter
                                            && not
                                                (model.queenRearingData.starterColonies
                                                    |> List.filter (\c -> c.id == starterId)
                                                    |> List.all (\c -> c.activeBatchId == Nothing || c.activeBatchId == Just batchId)
                                                )
                                       )

                            else
                                False

                        finisherConflict =
                            if finisherId /= "" && hasValidGraftDate then
                                not (QueenDomain.isColonyAvailableForPeriod finisherId False (Just batchId) finisherPeriod model.queenRearingData.rearingBatches)
                                    || (batch.status == QueenDomain.InFinisher
                                            && not
                                                (model.queenRearingData.finisherColonies
                                                    |> List.filter (\c -> c.id == finisherId)
                                                    |> List.all (\c -> c.activeBatchId == Nothing || c.activeBatchId == Just batchId)
                                                )
                                       )

                            else
                                False

                        scheduleValue =
                            if batch.status == QueenDomain.Planned && hasValidGraftDate then
                                case QueenDomain.calculateSchedule { graftCount = batch.graftCount, starterDurationDays = batch.starterDurationDays, isolationDay = batch.isolationDay, emergenceDay = batch.emergenceDay } graftDate of
                                    Just s ->
                                        Encode.object
                                            [ ( "starterTransferAt", Encode.string s.starterTransferAt )
                                            , ( "isolationAt", Encode.string s.isolationAt )
                                            , ( "emergenceAt", Encode.string s.emergenceAt )
                                            ]

                                    Nothing ->
                                        Encode.null

                            else
                                Encode.null
                    in
                    if starterConflict then
                        ( { model | errorMessage = Just "The selected starter is already reserved." }, Cmd.none )

                    else if finisherConflict then
                        ( { model | errorMessage = Just "The selected finisher is already reserved." }, Cmd.none )

                    else if breedingFrameId == "" || not (List.any (\f -> f.id == breedingFrameId) model.queenRearingData.breedingFrames) then
                        ( { model
                            | errorMessage =
                                Just
                                    (if model.language == EN then
                                        "Choose a breeding frame with an NFC tag."

                                     else
                                        "Wybierz ramkę hodowlaną z tagiem NFC."
                                    )
                          }
                        , Cmd.none
                        )

                    else
                        ( model
                        , Cmd.batch
                            [ jsAssignRearingBatchResources
                                { uid = user.uid
                                , batchId = batchId
                                , starterId = starterId
                                , finisherId = finisherId
                                , breedingFrameId = breedingFrameId
                                , graftedAt = rawGraftedAt
                                , schedule = scheduleValue
                                }
                            , trackFeatureUsedCmd "queen_rearing" "assign_batch_resources"
                            ]
                        )

                _ ->
                    ( model, Cmd.none )

        TransitionRearingBatch batchId action ->
            case ( model.authState, String.toInt (queenFormValue "count" model) ) of
                ( LoggedIn user, Just count ) ->
                    let
                        maybeBatch =
                            List.filter (\b -> b.id == batchId) model.queenRearingData.rearingBatches
                                |> List.head

                        finisherId =
                            if action == "toFinisher" then
                                let
                                    formFinisherId =
                                        queenFormValue "finisherId" model
                                in
                                if formFinisherId /= "" then
                                    formFinisherId

                                else
                                    maybeBatch |> Maybe.andThen .finisherColonyId |> Maybe.withDefault ""

                            else
                                ""

                        isFinisherAvailable =
                            case ( action, maybeBatch ) of
                                ( "toFinisher", Just batch ) ->
                                    let
                                        graftDate =
                                            String.left 10 (String.trim batch.graftedAt)

                                        transferDate =
                                            QueenDomain.resolveMilestoneDate batch.starterTransferAt batch.starterDurationDays graftDate

                                        isolationDate =
                                            QueenDomain.resolveMilestoneDate batch.isolationAt batch.isolationDay graftDate

                                        candidatePeriod =
                                            { startDate = transferDate
                                            , endDate = isolationDate
                                            }
                                    in
                                    QueenDomain.isColonyAvailableForPeriod finisherId False (Just batchId) candidatePeriod model.queenRearingData.rearingBatches
                                        && (model.queenRearingData.finisherColonies
                                                |> List.filter (\c -> c.id == finisherId)
                                                |> List.all (\c -> c.activeBatchId == Nothing || c.activeBatchId == Just batchId)
                                           )

                                _ ->
                                    True
                        isCountValid =
                            case maybeBatch of
                                Just b ->
                                    count >= 1 && count <= b.graftCount

                                Nothing ->
                                    True
                    in
                    if action == "toFinisher" && not isCountValid then
                        ( { model | errorMessage = Just "Accepted cell count must be between 1 and the graft count." }, Cmd.none )

                    else if action == "toFinisher" && (finisherId == "" || not isFinisherAvailable) then
                        ( { model | errorMessage = Just "The selected finisher is already reserved." }, Cmd.none )

                    else
                        ( model
                        , Cmd.batch
                            [ jsTransitionRearingBatch
                                { uid = user.uid
                                , batchId = batchId
                                , action = action
                                , colonyId = finisherId
                                , count = count
                                , incubatorBar = queenFormValue "incubatorBar" model
                                }
                            , trackFeatureUsedCmd "queen_rearing" "update_batch_stage"
                            ]
                        )

                _ ->
                    ( { model | errorMessage = Just "Enter a whole-number count for this transition." }, Cmd.none )

        DeleteRearingBatch batchId ->
            case model.authState of
                LoggedIn user ->
                    let
                        ( navigatedModel, navCmd ) =
                            if model.viewState == QueenRearingBatchView batchId then
                                applyNavigation ReplaceCurrent QueenRearingView model

                            else
                                ( model, Cmd.none )
                    in
                    ( navigatedModel
                    , Cmd.batch
                        [ navCmd
                        , jsDeleteRearingBatch { uid = user.uid, batchId = batchId }
                        ]
                    )

                _ ->
                    ( model, Cmd.none )

        ShowCombinePopup batchId ->
            ( { model | combinePopup = Just { sourceBatchId = batchId, selectedTargetId = Nothing, acceptedCountInput = "" }, errorMessage = Nothing }, Cmd.none )

        HideCombinePopup ->
            ( { model | combinePopup = Nothing }, Cmd.none )

        SelectCombineTarget targetId ->
            ( { model | combinePopup = Maybe.map (\popup -> { popup | selectedTargetId = Just targetId }) model.combinePopup }, Cmd.none )

        SetCombineAcceptedCount value ->
            ( { model | combinePopup = Maybe.map (\popup -> { popup | acceptedCountInput = value }) model.combinePopup }, Cmd.none )

        CombineBatches sourceId targetId ->
            case
                ( model.authState
                , List.filter (\b -> b.id == sourceId) model.queenRearingData.rearingBatches |> List.head
                , List.filter (\b -> b.id == targetId) model.queenRearingData.rearingBatches |> List.head
                )
            of
                ( LoggedIn user, Just sourceBatch, Just targetBatch ) ->
                    case QueenDomain.validateCombine sourceBatch targetBatch of
                        Err err ->
                            ( { model | errorMessage = Just err }, Cmd.none )

                        Ok () ->
                            let
                                acceptedCountInput =
                                    model.combinePopup
                                        |> Maybe.map .acceptedCountInput
                                        |> Maybe.withDefault ""
                            in
                            case String.toInt (String.trim acceptedCountInput) of
                                Nothing ->
                                    ( { model | errorMessage = Just "Enter the accepted cell count for the source series." }, Cmd.none )

                                Just sourceAcceptedCount ->
                                    if not (QueenDomain.validAcceptedCount sourceBatch.graftCount sourceAcceptedCount) then
                                        ( { model | errorMessage = Just "Accepted cell count must be between 0 and the graft count." }, Cmd.none )

                                    else
                                        let
                                            newAcceptedCount =
                                                QueenDomain.calculateCombinedAcceptedCount targetBatch sourceAcceptedCount

                                            newGraftCount =
                                                Basics.max targetBatch.graftCount newAcceptedCount

                                            newCombinedFrom =
                                                targetBatch.combinedFrom
                                                    ++ [ { batchId = sourceBatch.id, batchNumber = sourceBatch.number } ]

                                            newCombinedInto =
                                                { batchId = targetBatch.id, batchNumber = targetBatch.number }
                                        in
                                        ( model
                                        , Cmd.batch
                                            [ jsCombineBatches
                                                { uid = user.uid
                                                , sourceBatchId = sourceId
                                                , targetBatchId = targetId
                                                , newGraftCount = newGraftCount
                                                , newAcceptedCount = newAcceptedCount
                                                , newCombinedFrom = newCombinedFrom
                                                , newCombinedInto = newCombinedInto
                                                }
                                            , trackFeatureUsedCmd "queen_rearing" "combine_batches"
                                            ]
                                        )

                _ ->
                    ( model, Cmd.none )

        SaveBatchNotes batchId ->
            case ( model.authState, List.filter (\b -> b.id == batchId) model.queenRearingData.rearingBatches |> List.head ) of
                ( LoggedIn user, Just batch ) ->
                    let
                        notesValue =
                            Dict.get ("notes." ++ batchId) model.queenRearingForm
                                |> Maybe.withDefault batch.notes
                    in
                    if String.length notesValue > 5000 then
                        ( { model | errorMessage = Just "Notes exceed the maximum length of 5000 characters." }, Cmd.none )

                    else
                        ( { model | queenRearingForm = Dict.remove ("notes." ++ batchId) model.queenRearingForm }
                        , jsUpdateBatchNotes { uid = user.uid, batchId = batchId, notes = notesValue }
                        )

                _ ->
                    ( model, Cmd.none )

        SetQueenRearingSubView subView ->
            let
                subViewCmd =
                    case subView of
                        QRSubViewAnalytics ->
                            trackFeatureUsedCmd "queen_rearing" "view_analytics"

                        QRSubViewCalendar ->
                            trackFeatureUsedCmd "queen_rearing" "view_calendar"

                        QRSubViewList ->
                            Cmd.none

                        QRSubViewExport ->
                            trackFeatureUsedCmd "queen_rearing" "view_export"

                        QRSubViewAvailability ->
                            trackFeatureUsedCmd "queen_rearing" "view_availability"
            in
            ( { model | queenRearingSubView = subView }, subViewCmd )

        ChangeQueenRearingCalendarWeek delta ->
            ( { model | queenRearingCalendarWeekOffset = model.queenRearingCalendarWeekOffset + delta }, Cmd.none )

        ResetQueenRearingCalendarWeek ->
            ( { model | queenRearingCalendarWeekOffset = 0 }, Cmd.none )

        SetQueenRearingBatchSearch search ->
            ( { model | queenRearingBatchSearch = search }, Cmd.none )

        SetQueenRearingBatchStatusFilter statusFilter ->
            ( { model | queenRearingBatchStatusFilter = statusFilter }, Cmd.none )

        ResetQueenRearingBatchFilters ->
            ( { model | queenRearingBatchSearch = "", queenRearingBatchStatusFilter = "all" }, Cmd.none )

        SetQueenRearingAnalyticsStartDate startDate ->
            ( { model | queenRearingAnalyticsStartDate = startDate }, Cmd.none )

        SetQueenRearingAnalyticsEndDate endDate ->
            ( { model | queenRearingAnalyticsEndDate = endDate }, Cmd.none )

        SetQueenRearingAnalyticsBreederId breederId ->
            ( { model | queenRearingAnalyticsBreederId = breederId }, Cmd.none )

        ResetQueenRearingAnalyticsFilters ->
            ( { model | queenRearingAnalyticsStartDate = "", queenRearingAnalyticsEndDate = "", queenRearingAnalyticsBreederId = "all" }, Cmd.none )

        SetQueenRearingAvailabilityStartDate startDate ->
            if String.trim startDate == "" then
                ( { model | queenRearingAvailabilityStartDate = "", queenRearingAvailabilityRangeNotice = Nothing }, Cmd.none )

            else if QueenDomain.isValidDateStr model.currentDate then
                let
                    normalized =
                        QueenDomain.normalizeAvailabilityRange
                            model.currentDate
                            startDate
                            model.queenRearingAvailabilityEndDate
                in
                ( { model
                    | queenRearingAvailabilityStartDate = normalized.startDate
                    , queenRearingAvailabilityEndDate = normalized.endDate
                    , queenRearingAvailabilityRangeNotice =
                        if normalized.wasClamped || normalized.wasNormalized then
                            Just { wasClamped = normalized.wasClamped, wasNormalized = normalized.wasNormalized }

                        else
                            Nothing
                  }
                , Cmd.none
                )

            else
                ( { model | queenRearingAvailabilityStartDate = startDate, queenRearingAvailabilityRangeNotice = Nothing }, Cmd.none )

        SetQueenRearingAvailabilityEndDate endDate ->
            if String.trim endDate == "" then
                ( { model | queenRearingAvailabilityEndDate = "", queenRearingAvailabilityRangeNotice = Nothing }, Cmd.none )

            else if QueenDomain.isValidDateStr model.currentDate then
                let
                    normalized =
                        QueenDomain.normalizeAvailabilityRange
                            model.currentDate
                            model.queenRearingAvailabilityStartDate
                            endDate
                in
                ( { model
                    | queenRearingAvailabilityStartDate = normalized.startDate
                    , queenRearingAvailabilityEndDate = normalized.endDate
                    , queenRearingAvailabilityRangeNotice =
                        if normalized.wasClamped || normalized.wasNormalized then
                            Just { wasClamped = normalized.wasClamped, wasNormalized = normalized.wasNormalized }

                        else
                            Nothing
                  }
                , Cmd.none
                )

            else
                ( { model | queenRearingAvailabilityEndDate = endDate, queenRearingAvailabilityRangeNotice = Nothing }, Cmd.none )

        ToggleQueenRearingAvailabilityLine line ->
            let
                nextLines =
                    if List.member line model.queenRearingAvailabilitySelectedLines then
                        List.filter ((/=) line) model.queenRearingAvailabilitySelectedLines

                    else
                        line :: model.queenRearingAvailabilitySelectedLines
            in
            ( { model | queenRearingAvailabilitySelectedLines = nextLines }, Cmd.none )

        ClearQueenRearingAvailabilityLines ->
            ( { model | queenRearingAvailabilitySelectedLines = [] }, Cmd.none )

        ResetQueenRearingAvailabilityFilters ->
            ( { model
                | queenRearingAvailabilityStartDate = ""
                , queenRearingAvailabilityEndDate = ""
                , queenRearingAvailabilitySelectedLines = []
                , queenRearingAvailabilityExpandedRows = []
                , queenRearingAvailabilityRangeNotice = Nothing
              }
            , Cmd.none
            )

        ToggleQueenRearingAvailabilityRow rowKey ->
            let
                nextExpanded =
                    if List.member rowKey model.queenRearingAvailabilityExpandedRows then
                        List.filter ((/=) rowKey) model.queenRearingAvailabilityExpandedRows

                    else
                        rowKey :: model.queenRearingAvailabilityExpandedRows
            in
            ( { model | queenRearingAvailabilityExpandedRows = nextExpanded }, Cmd.none )

        ApiariesDecoded result ->
            case result of
                Ok list ->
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

                        apiariesWithGeneratedLinks =
                            List.map
                                (\incoming ->
                                    let
                                        existing =
                                            model.apiaries
                                                |> List.filter (\a -> a.id == incoming.id)
                                                |> List.head
                                    in
                                    { incoming
                                        | nfcLink = model.baseUrl ++ "#apiary/" ++ incoming.id
                                        , uliki =
                                            case existing of
                                                Just e ->
                                                    keepOrReplace e.uliki incoming.uliki

                                                Nothing ->
                                                    incoming.uliki
                                        , hives =
                                            case existing of
                                                Just e ->
                                                    keepOrReplace e.hives incoming.hives

                                                Nothing ->
                                                    incoming.hives
                                    }
                                )
                                list

                        loadedModel =
                            refreshTodo { model | apiaries = apiariesWithGeneratedLinks, apiariesLoaded = True }
                    in
                    case model.pendingDeepLink of
                        Just (PendingApiary apiaryId) ->
                            openApiaryDeepLink apiaryId loadedModel

                        _ ->
                            ( loadedModel, Cmd.none )

                Err err ->
                    ( { model | apiariesLoaded = True, errorMessage = Just ("Błąd dekodowania pasieczysk: " ++ err) }, Cmd.none )

        NavigateTo state ->
            let
                ( navModel, navCmd ) =
                    applyNavigation RecordView state model

                resetModel =
                    case state of
                        HiveListView { apiaryId } ->
                            { navModel
                                | commercialHiveSubView = CHSubViewHives
                                , varroaSelectedHiveId = Nothing
                                , varroaChartDateFrom = ""
                                , varroaChartDateTo = ""
                                , varroaLoadedApiaryId = Nothing
                            }

                        _ ->
                            navModel
            in
            ( resetModel, navCmd )

        NavigateBack fallback ->
            case model.viewHistory of
                next :: rest ->
                    applyNavigation KeepHistory next { model | viewHistory = rest }

                [] ->
                    applyNavigation KeepHistory fallback model

        OpenPerformance tab selectedApiary ->
            ( { model
                | viewState = PerformanceView
                , performanceTab = if tab == "series" then "series" else "apiaries"
                , performancePeriod = "last90"
                , performanceApiaryId = selectedApiary
                , performanceCacheKey = ""
                , menuExpanded = False
                , viewHistory =
                    if model.viewState == PerformanceView then
                        model.viewHistory

                    else
                        recordHistory model
              }
            , Cmd.batch
                [ jsSetActiveView [ "apiaries-details" ]
                , jsLoadApiariesDetails ()
                ]
            )

        SetPerformanceTab tab ->
            ( { model | performanceTab = if tab == "series" then "series" else "apiaries", performanceCacheKey = "" }, Cmd.none )

        SetPerformancePeriod period ->
            ( { model | performancePeriod = period, performanceCacheKey = "" }, Cmd.none )

        ExportPerformanceCsv ->
            let
                period = Performance.periodFromString model.performancePeriod
                english = model.language == EN
                csvData =
                    if model.performanceTab == "series" then
                        Performance.exportSeries english model.currentDate period model.queenRearingData
                    else
                        Performance.exportApiaries english model.currentDate period model.apiaries (Dict.toList model.notesByHive) model.performanceApiaryId
            in
            if String.isEmpty csvData || model.currentDate == "" then
                ( model, Cmd.none )
            else
                ( model, jsDownloadCsv { fileName = "beelog-performance-" ++ model.performanceTab ++ "-" ++ model.currentDate ++ ".csv", content = csvData } )

        NavigateCard state ->
            if model.suppressCardClick then
                ( { model | suppressCardClick = False }, Cmd.none )

            else
                update (NavigateTo state) model

        ResetCardClickSuppression ->
            ( { model | suppressCardClick = False }, Cmd.none )

        OpenNewApiaryModal ->
            ( { model
                | showNewApiaryModal = True
                , newApiaryName = ""
                , newApiaryType =
                    if model.viewState == MatingApiariesView then
                        "trutowisko"

                    else if model.viewState == CommercialApiariesView then
                        "towarowe"

                    else if model.enablePasieczyskaTowarowe then
                        "towarowe"

                    else
                        "trutowisko"
              }
            , Cmd.none
            )

        SetApiaryFilter filter ->
            ( { model | apiaryFilter = filter }, Cmd.none )

        SetUlikFilter filter ->
            ( { model | ulikFilter = filter }, Cmd.none )

        ToggleUlikActionRequiredOnly ->
            ( { model | ulikActionRequiredOnly = not model.ulikActionRequiredOnly }, Cmd.none )

        UpdateNewFrameTypeInput val ->
            ( { model | newFrameTypeInput = val }, Cmd.none )

        AddFrameType ft ->
            if String.trim ft /= "" && not (List.member (String.trim ft) model.frameTypes) then
                let
                    updated =
                        model.frameTypes ++ [ String.trim ft ]

                    newModel =
                        { model | frameTypes = updated, newFrameTypeInput = "" }

                    cmd =
                        case model.authState of
                            LoggedIn user ->
                                saveSettings user newModel

                            _ ->
                                Cmd.none
                in
                ( newModel, cmd )

            else
                ( { model | newFrameTypeInput = "" }, Cmd.none )

        RemoveFrameType ft ->
            let
                updated =
                    List.filter (\x -> x /= ft) model.frameTypes

                newModel =
                    { model | frameTypes = updated }

                cmd =
                    case model.authState of
                        LoggedIn user ->
                            saveSettings user newModel

                        _ ->
                            Cmd.none
            in
            ( newModel, cmd )

        UpdateNewUlikTypeInput val ->
            ( { model | newUlikTypeInput = val }, Cmd.none )

        AddUlikType ut ->
            if String.trim ut /= "" && not (List.member (String.trim ut) model.ulikTypes) then
                let
                    updated =
                        model.ulikTypes ++ [ String.trim ut ]

                    newModel =
                        { model | ulikTypes = updated, newUlikTypeInput = "" }

                    cmd =
                        case model.authState of
                            LoggedIn user ->
                                saveSettings user newModel

                            _ ->
                                Cmd.none
                in
                ( newModel, cmd )

            else
                ( { model | newUlikTypeInput = "" }, Cmd.none )

        RemoveUlikType ut ->
            let
                updated =
                    List.filter (\x -> x /= ut) model.ulikTypes

                newModel =
                    { model | ulikTypes = updated }

                cmd =
                    case model.authState of
                        LoggedIn user ->
                            saveSettings user newModel

                        _ ->
                            Cmd.none
            in
            ( newModel, cmd )

        UpdateNewBreedLineInput val ->
            ( { model | newBreedLineInput = val }, Cmd.none )

        AddBreedLine bl ->
            if String.trim bl /= "" && not (List.member (String.trim bl) model.breedLines) then
                let
                    updated =
                        model.breedLines ++ [ String.trim bl ]

                    newModel =
                        { model | breedLines = updated, newBreedLineInput = "" }

                    cmd =
                        case model.authState of
                            LoggedIn user ->
                                saveSettings user newModel

                            _ ->
                                Cmd.none
                in
                ( newModel, cmd )

            else
                ( { model | newBreedLineInput = "" }, Cmd.none )

        RemoveBreedLine bl ->
            let
                updated =
                    List.filter (\x -> x /= bl) model.breedLines

                newModel =
                    { model | breedLines = updated }

                cmd =
                    case model.authState of
                        LoggedIn user ->
                            saveSettings user newModel

                        _ ->
                            Cmd.none
            in
            ( newModel, cmd )

        UpdateHatchingToMatingDaysInput str ->
            let
                val =
                    case String.toInt str of
                        Just n ->
                            if n < 1 then
                                1

                            else if n > 30 then
                                30

                            else
                                n

                        Nothing ->
                            model.hatchingToMatingDays

                newModel =
                    { model | hatchingToMatingDays = val }

                cmd =
                    case model.authState of
                        LoggedIn user ->
                            saveSettings user newModel

                        _ ->
                            Cmd.none
            in
            ( newModel, cmd )

        UpdateMaxUlikHistoryLimitInput str ->
            let
                val =
                    case String.toInt str of
                        Just n ->
                            if n < 10 then
                                10

                            else if n > 60 then
                                60

                            else
                                n

                        Nothing ->
                            model.maxUlikHistoryLimit

                newModel =
                    { model | maxUlikHistoryLimit = val }

                cmd =
                    case model.authState of
                        LoggedIn user ->
                            saveSettings user newModel

                        _ ->
                            Cmd.none
            in
            ( newModel, cmd )

        CloseNewApiaryModal ->
            ( { model | showNewApiaryModal = False }, Cmd.none )

        UpdateNewApiaryName name ->
            ( { model | newApiaryName = name }, Cmd.none )

        UpdateNewApiaryType t ->
            ( { model | newApiaryType = t }, Cmd.none )

        SubmitCreateApiary ->
            case model.authState of
                LoggedIn user ->
                    let
                        apiarySection =
                            if model.newApiaryType == "trutowisko" then
                                "mating_hives"

                            else
                                "commercial_hives"
                    in
                    ( { model | showNewApiaryModal = False }
                    , Cmd.batch
                        [ jsCreateApiary { name = model.newApiaryName, apiaryType = model.newApiaryType, uid = user.uid }
                        , trackFeatureUsedCmd apiarySection "create_apiary"
                        ]
                    )

                _ ->
                    ( model, Cmd.none )

        OpenEditApiaryModal apiary ->
            ( { model
                | showEditApiaryModal = Just apiary
                , editApiaryNameInput = apiary.name
                , editApiaryVarroaMethodInput =
                    if apiary.varroaMonitoringMethod == "na100pszczol" then
                        "na100pszczol"

                    else
                        "osyp"
              }
            , Cmd.none
            )

        CloseEditApiaryModal ->
            ( { model | showEditApiaryModal = Nothing, editApiaryVarroaMethodInput = "osyp" }, Cmd.none )

        UpdateEditApiaryNameInput name ->
            ( { model | editApiaryNameInput = name }, Cmd.none )

        UpdateEditApiaryVarroaMethodInput method ->
            ( { model
                | editApiaryVarroaMethodInput =
                    if method == "na100pszczol" then
                        "na100pszczol"

                    else
                        "osyp"
              }
            , Cmd.none
            )

        WebNfcSupportChanged supported ->
            ( { model | webNfcSupported = supported }, Cmd.none )

        NfcOperationChanged operation ->
            ( { model | nfcOperation = operation }, Cmd.none )

        CopyApiaryNfcLink ->
            case model.showEditApiaryModal of
                Just apiary ->
                    ( model, jsCopyText (model.baseUrl ++ "#apiary/" ++ apiary.id) )

                Nothing ->
                    ( model, Cmd.none )

        WriteApiaryNfcLink ->
            case model.showEditApiaryModal of
                Just apiary ->
                    ( { model | nfcOperation = "writing" }, jsWriteNfc (model.baseUrl ++ "#apiary/" ++ apiary.id) )

                Nothing ->
                    ( model, Cmd.none )

        SubmitUpdateApiary ->
            case model.showEditApiaryModal of
                Just apiary ->
                    let
                        normalizedVarroaMethod =
                            if apiary.apiaryType == "trutowisko" then
                                if apiary.varroaMonitoringMethod == "na100pszczol" then
                                    "na100pszczol"

                                else
                                    "osyp"

                            else if model.editApiaryVarroaMethodInput == "na100pszczol" then
                                "na100pszczol"

                            else
                                "osyp"
                    in
                    ( { model
                        | showEditApiaryModal = Nothing
                        , errorMessage = Nothing
                        , successMessage = Nothing
                      }
                    , jsUpdateApiary { apiaryId = apiary.id, name = model.editApiaryNameInput, varroaMonitoringMethod = normalizedVarroaMethod }
                    )

                Nothing ->
                    ( model, Cmd.none )

        OpenDeleteApiaryModal apiary ->
            ( { model | showDeleteApiaryModal = Just apiary }, Cmd.none )

        CloseDeleteApiaryModal ->
            ( { model | showDeleteApiaryModal = Nothing }, Cmd.none )

        SubmitDeleteApiary apiaryId ->
            ( { model | showDeleteApiaryModal = Nothing }
            , jsDeleteApiary { apiaryId = apiaryId }
            )

        HivesDecoded result ->
            case result of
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
                            case model.pendingDeepLink of
                                Just (PendingHive { apiaryId, hiveId }) ->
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

        UlikiDecoded result ->
            case result of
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
                            case model.pendingDeepLink of
                                Just (PendingUlik { apiaryId, ulikId }) ->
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

        OpenNewHiveModal ->
            ( { model
                | showNewHiveModal = True
                , newHiveName = ""
                , newHiveType = "korpusowy"
                , newHiveFrameType = "Wielkopolska"
                , newHiveBroodFrameType = "Wielkopolska"
                , newHiveBroodFrameCount = 10
                , newHiveMaxBroodFrames = 24
                , newHiveHasSuper = False
                , newHiveSuperFrameType = "Wielkopolska 1/2"
                , newHiveSuperCount = 1
                , newHiveSuperFrameCount = 10
                , newHiveMaxSuperFrames = 18
              }
            , Cmd.none
            )

        CloseNewHiveModal ->
            ( { model | showNewHiveModal = False }, Cmd.none )

        UpdateNewHiveName name ->
            ( { model | newHiveName = name }, Cmd.none )

        UpdateNewHiveType ht ->
            ( { model | newHiveType = ht }, Cmd.none )

        UpdateNewHiveFrameType ft ->
            ( { model | newHiveFrameType = ft }, Cmd.none )

        UpdateNewHiveBroodFrameType bft ->
            ( { model | newHiveBroodFrameType = bft }, Cmd.none )

        UpdateNewHiveBroodFrameCount bfc ->
            ( { model | newHiveBroodFrameCount = bfc }, Cmd.none )

        UpdateNewHiveMaxBroodFrames mbf ->
            ( { model | newHiveMaxBroodFrames = mbf }, Cmd.none )

        UpdateNewHiveHasSuper hs ->
            ( { model | newHiveHasSuper = hs }, Cmd.none )

        UpdateNewHiveSuperFrameType sft ->
            ( { model | newHiveSuperFrameType = sft }, Cmd.none )

        UpdateNewHiveSuperCount sc ->
            ( { model | newHiveSuperCount = Basics.max 0 sc }, Cmd.none )

        UpdateNewHiveSuperFrameCount sfc ->
            ( { model | newHiveSuperFrameCount = sfc }, Cmd.none )

        UpdateNewHiveMaxSuperFrames msf ->
            ( { model | newHiveMaxSuperFrames = msf }, Cmd.none )

        SubmitCreateHive apiaryId ->
            ( { model | showNewHiveModal = False }
            , Cmd.batch
                [ jsCreateHive
                    { apiaryId = apiaryId
                    , name = model.newHiveName
                    , hiveType = model.newHiveType
                    , frameType = model.newHiveFrameType
                    , broodFrameType = model.newHiveBroodFrameType
                    , broodFrameCount = model.newHiveBroodFrameCount
                    , maxBroodFrames = model.newHiveMaxBroodFrames
                    , hasSuper = model.newHiveHasSuper
                    , superFrameType = model.newHiveSuperFrameType
                    , superCount = Basics.max 0 model.newHiveSuperCount
                    , superFrameCount = model.newHiveSuperFrameCount
                    , maxSuperFrames = model.newHiveMaxSuperFrames
                    }
                , trackFeatureUsedCmd "commercial_hives" "create_commercial_hive"
                ]
            )

        OpenNewUlikModal ->
            ( { model | showNewUlikModal = True, newUlikName = "", newUlikHiveType = Maybe.withDefault "Mini plus" (List.head model.ulikTypes) }, Cmd.none )

        CloseNewUlikModal ->
            ( { model | showNewUlikModal = False }, Cmd.none )

        UpdateNewUlikName name ->
            ( { model | newUlikName = name }, Cmd.none )

        UpdateNewUlikHiveType ht ->
            ( { model | newUlikHiveType = ht }, Cmd.none )

        SubmitCreateUlik apiaryId ->
            ( { model | showNewUlikModal = False }
            , Cmd.batch
                [ jsCreateUlik { apiaryId = apiaryId, name = model.newUlikName, hiveType = model.newUlikHiveType }
                , trackFeatureUsedCmd "mating_hives" "create_mating_hive"
                ]
            )

        CurrentDateReceived dateStr ->
            evaluateModelUliki (refreshTodo { model | currentDate = dateStr })

        CurrentEpochReceived epoch ->
            ( refreshTodo { model | currentEpoch = epoch }, Cmd.none )

        UpdateHiveField apiaryId hiveId field value ->
            let
                updateHiveRecord h =
                    if h.id == hiveId then
                        case field of
                            "name" ->
                                { h | name = value }

                            "hiveType" ->
                                { h | hiveType = value }

                            "frameType" ->
                                { h | frameType = value }

                            "broodFrameType" ->
                                { h | broodFrameType = value }

                            "broodFrameCount" ->
                                { h | broodFrameCount = Maybe.withDefault h.broodFrameCount (String.toInt value) }

                            "maxBroodFrames" ->
                                { h | maxBroodFrames = Maybe.withDefault h.maxBroodFrames (String.toInt value) }

                            "hasSuper" ->
                                { h | hasSuper = value == "true" }

                            "breedingEvaluationEnabled" ->
                                { h | breedingEvaluationEnabled = value == "true" }

                            "varroaMonitoringEnabled" ->
                                { h | varroaMonitoringEnabled = value == "true" }

                            "superFrameType" ->
                                { h | superFrameType = value }

                            "superCount" ->
                                { h | superCount = Maybe.withDefault h.superCount (String.toInt value) }

                            "superFrameCount" ->
                                { h | superFrameCount = Maybe.withDefault h.superFrameCount (String.toInt value) }

                            "maxSuperFrames" ->
                                { h | maxSuperFrames = Maybe.withDefault h.maxSuperFrames (String.toInt value) }

                            "pollenTrap" ->
                                { h | pollenTrap = value }

                            "queen.hasOpalit" ->
                                let
                                    q =
                                        h.queen
                                in
                                { h | queen = { q | hasOpalit = value == "true" } }

                            "queen.color" ->
                                let
                                    q =
                                        h.queen
                                in
                                { h | queen = { q | color = value } }

                            "queen.number" ->
                                let
                                    q =
                                        h.queen
                                in
                                { h | queen = { q | number = value } }

                            _ ->
                                h

                    else
                        h

                updatedHives =
                    List.map updateHiveRecord model.hives

                previousFrameType =
                    model.hives
                        |> List.filter (\h -> h.id == hiveId)
                        |> List.head
                        |> Maybe.map .frameType
                        |> Maybe.withDefault ""

                updatedFrameType =
                    updatedHives
                        |> List.filter (\h -> h.id == hiveId)
                        |> List.head
                        |> Maybe.map .frameType
                        |> Maybe.withDefault previousFrameType

            in
            ( refreshTodo
                { model
                    | hives = updatedHives
                    , apiaries = applyHiveFrameTypeDelta apiaryId previousFrameType updatedFrameType (syncApiaryContents { model | hives = updatedHives })
                    , performanceCacheKey = ""
                }
            , jsUpdateHive { apiaryId = apiaryId, hiveId = hiveId, field = field, value = value }
            )

        AddKorpusAbove apiaryId hiveId korpusId ->
            let
                maybeHive =
                    List.head (List.filter (\h -> h.id == hiveId) model.hives)

                korpusy =
                    case maybeHive of
                        Just h ->
                            h.korpusy

                        Nothing ->
                            [ { id = "1", hasQueen = False, hasExcluderAbove = False, hasFoilAbove = False, hasOpenEntrance = False } ]

                newKorpusy =
                    addKorpusAbove korpusId korpusy
            in
            updateKorpusyForHive apiaryId hiveId newKorpusy model

        AddKorpusBelow apiaryId hiveId korpusId ->
            let
                maybeHive =
                    List.head (List.filter (\h -> h.id == hiveId) model.hives)

                korpusy =
                    case maybeHive of
                        Just h ->
                            h.korpusy

                        Nothing ->
                            [ { id = "1", hasQueen = False, hasExcluderAbove = False, hasFoilAbove = False, hasOpenEntrance = False } ]

                newKorpusy =
                    addKorpusBelow korpusId korpusy
            in
            updateKorpusyForHive apiaryId hiveId newKorpusy model

        AddKorpusBetween apiaryId hiveId idx ->
            let
                maybeHive =
                    List.head (List.filter (\h -> h.id == hiveId) model.hives)

                korpusy =
                    case maybeHive of
                        Just h ->
                            h.korpusy

                        Nothing ->
                            [ { id = "1", hasQueen = False, hasExcluderAbove = False, hasFoilAbove = False, hasOpenEntrance = False } ]

                newKorpusy =
                    addKorpusBetween idx korpusy
            in
            updateKorpusyForHive apiaryId hiveId newKorpusy model

        DeleteKorpus apiaryId hiveId korpusId ->
            let
                maybeHive =
                    List.head (List.filter (\h -> h.id == hiveId) model.hives)

                korpusy =
                    case maybeHive of
                        Just h ->
                            h.korpusy

                        Nothing ->
                            [ { id = "1", hasQueen = False, hasExcluderAbove = False, hasFoilAbove = False, hasOpenEntrance = False } ]

                newKorpusy =
                    deleteKorpus korpusId korpusy
            in
            updateKorpusyForHive apiaryId hiveId newKorpusy model

        MoveKorpusByKeyboard apiaryId hiveId korpusId direction ->
            let
                maybeHive =
                    List.head (List.filter (\h -> h.id == hiveId && h.apiaryId == apiaryId) model.hives)
            in
            case maybeHive of
                Just hive ->
                    let
                        korpusy =
                            hive.korpusy

                        target =
                            findIndex (\k -> k.id == korpusId) korpusy
                                |> Maybe.andThen (\currentIndex -> List.drop (currentIndex + direction) korpusy |> List.head)

                        reordered =
                            case target of
                                Just adjacent ->
                                    if direction < 0 then
                                        moveKorpusBefore korpusId adjacent.id korpusy

                                    else
                                        moveKorpusAfter korpusId adjacent.id korpusy

                                Nothing ->
                                    korpusy
                    in
                    if reordered == korpusy then
                        ( model, Cmd.none )

                    else
                        updateKorpusyForHive apiaryId hiveId reordered model

                Nothing ->
                    ( model, Cmd.none )

        ToggleKorpusQueen apiaryId hiveId korpusId ->
            let
                maybeHive =
                    List.head (List.filter (\h -> h.id == hiveId) model.hives)

                korpusy =
                    case maybeHive of
                        Just h ->
                            h.korpusy

                        Nothing ->
                            [ { id = "1", hasQueen = False, hasExcluderAbove = False, hasFoilAbove = False, hasOpenEntrance = False } ]

                newKorpusy =
                    toggleKorpusQueen korpusId korpusy
            in
            updateKorpusyForHive apiaryId hiveId newKorpusy model

        ToggleKorpusExcluder apiaryId hiveId korpusId ->
            let
                maybeHive =
                    List.head (List.filter (\h -> h.id == hiveId) model.hives)

                korpusy =
                    case maybeHive of
                        Just h ->
                            h.korpusy

                        Nothing ->
                            [ { id = "1", hasQueen = False, hasExcluderAbove = False, hasFoilAbove = False, hasOpenEntrance = False } ]

                newKorpusy =
                    toggleKorpusExcluder korpusId korpusy
            in
            updateKorpusyForHive apiaryId hiveId newKorpusy model

        ToggleKorpusFoil apiaryId hiveId korpusId ->
            let
                maybeHive =
                    List.head (List.filter (\h -> h.id == hiveId) model.hives)

                korpusy =
                    case maybeHive of
                        Just h ->
                            h.korpusy

                        Nothing ->
                            [ { id = "1", hasQueen = False, hasExcluderAbove = False, hasFoilAbove = False, hasOpenEntrance = False } ]

                newKorpusy =
                    toggleKorpusFoil korpusId korpusy
            in
            updateKorpusyForHive apiaryId hiveId newKorpusy model

        ToggleKorpusEntrance apiaryId hiveId korpusId ->
            let
                maybeHive =
                    List.head (List.filter (\h -> h.id == hiveId) model.hives)

                korpusy =
                    case maybeHive of
                        Just h ->
                            h.korpusy

                        Nothing ->
                            [ { id = "1", hasQueen = False, hasExcluderAbove = False, hasFoilAbove = False, hasOpenEntrance = False } ]

                newKorpusy =
                    toggleKorpusEntrance korpusId korpusy
            in
            updateKorpusyForHive apiaryId hiveId newKorpusy model

        StartKorpusDrag korpusId ->
            ( { model | draggedKorpusId = Just korpusId }, Cmd.none )

        StartOrderDrag collection apiaryId id ->
            ( { model | draggedOrderItem = Just { collection = collection, apiaryId = apiaryId, id = id }, suppressCardClick = False }, Cmd.none )

        MoveCommercialHiveByKeyboard apiaryId hiveId direction ->
            let
                hivesInApiary =
                    List.filter (\hive -> hive.apiaryId == apiaryId) model.hives

                target =
                    findIndex (\hive -> hive.id == hiveId) hivesInApiary
                        |> Maybe.andThen (\currentIndex -> List.drop (currentIndex + direction) hivesInApiary |> List.head)
            in
            case target of
                Just adjacent ->
                    let
                        after =
                            direction > 0

                        modelWithDrag =
                            { model | draggedOrderItem = Just { collection = CommercialHives, apiaryId = apiaryId, id = hiveId } }
                    in
                    reorderDraggedItem CommercialHives apiaryId adjacent.id after modelWithDrag

                Nothing ->
                    ( model, Cmd.none )

        OrderDragOver _ _ _ ->
            ( model, Cmd.none )

        EndOrderDrag ->
            ( { model | draggedOrderItem = Nothing }, Cmd.none )

        OrderDropReceived payload ->
            case Decode.decodeValue decodeOrderDrop payload of
                Ok drop ->
                    let
                        dragModel =
                            { model | draggedOrderItem = Just { collection = drop.collection, apiaryId = drop.apiaryId, id = drop.draggedId } }
                    in
                    reorderDraggedItem drop.collection drop.apiaryId drop.targetId drop.after dragModel

                Err _ ->
                    ( { model | draggedOrderItem = Nothing }, Cmd.none )

        DropKorpusOn apiaryId hiveId targetKorpusId ->
            let
                maybeHive =
                    List.head (List.filter (\h -> h.id == hiveId) model.hives)
            in
            case ( model.draggedKorpusId, maybeHive ) of
                ( Just draggedKorpusId, Just hive ) ->
                    let
                        reordered =
                            moveKorpusBefore draggedKorpusId targetKorpusId hive.korpusy

                        clearedModel =
                            { model | draggedKorpusId = Nothing }
                    in
                    if reordered == hive.korpusy then
                        ( clearedModel, Cmd.none )

                    else
                        updateKorpusyForHive apiaryId hiveId reordered clearedModel

                _ ->
                    ( { model | draggedKorpusId = Nothing }, Cmd.none )

        DropKorpusAfter apiaryId hiveId targetKorpusId ->
            let
                maybeHive =
                    List.head (List.filter (\h -> h.id == hiveId) model.hives)
            in
            case ( model.draggedKorpusId, maybeHive ) of
                ( Just draggedKorpusId, Just hive ) ->
                    let
                        reordered =
                            moveKorpusAfter draggedKorpusId targetKorpusId hive.korpusy

                        clearedModel =
                            { model | draggedKorpusId = Nothing }
                    in
                    if reordered == hive.korpusy then
                        ( clearedModel, Cmd.none )

                    else
                        updateKorpusyForHive apiaryId hiveId reordered clearedModel

                _ ->
                    ( { model | draggedKorpusId = Nothing }, Cmd.none )

        EndKorpusDrag ->
            ( { model | draggedKorpusId = Nothing }, Cmd.none )

        KorpusDropReceived payload ->
            case
                Decode.decodeValue
                    (Decode.map4 (\apiaryId hiveId korpusId after -> { apiaryId = apiaryId, hiveId = hiveId, korpusId = korpusId, after = after })
                        (Decode.field "apiaryId" Decode.string)
                        (Decode.field "hiveId" Decode.string)
                        (Decode.field "korpusId" Decode.string)
                        (Decode.field "after" Decode.bool)
                    )
                    payload
            of
                Ok drop ->
                    update
                        (if drop.after then
                            DropKorpusAfter drop.apiaryId drop.hiveId drop.korpusId

                         else
                            DropKorpusOn drop.apiaryId drop.hiveId drop.korpusId
                        )
                        model

                Err _ ->
                    ( { model | draggedKorpusId = Nothing }, Cmd.none )

        NoOp ->
            ( model, Cmd.none )

        UpdateUlikField apiaryId ulikId field value ->
            let
                updatedUliki =
                    List.map
                        (\u ->
                            if u.id == ulikId then
                                if field == "expectedHatchDate" then
                                    { u | expectedHatchDate = value, expectedMatingDate = addDaysToDateString model.hatchingToMatingDays value }

                                else if field == "expectedMatingDate" then
                                    { u | expectedMatingDate = value }

                                else if field == "name" then
                                    { u | name = value }

                                else if field == "hiveType" then
                                    { u | hiveType = value }

                                else if field == "hasQueen" then
                                    { u | hasQueen = String.toLower value == "true" }

                                else if String.startsWith "queen." field then
                                    let
                                        q =
                                            u.queen

                                        qField =
                                            String.dropLeft 6 field

                                        newQ =
                                            if qField == "breedLine" then
                                                { q | breedLine = value }

                                            else if qField == "hasOpalit" then
                                                { q | hasOpalit = String.toLower value == "true" }

                                            else if qField == "color" then
                                                { q | color = value }

                                            else if qField == "number" then
                                                { q | number = value }

                                            else
                                                q
                                    in
                                    { u | queen = newQ }

                                else
                                    u

                            else
                                u
                        )
                        model.uliki

                cmds =
                    if field == "expectedHatchDate" then
                        [ jsUpdateUlik { apiaryId = apiaryId, ulikId = ulikId, field = "expectedHatchDate", value = value }
                        , jsUpdateUlik { apiaryId = apiaryId, ulikId = ulikId, field = "expectedMatingDate", value = addDaysToDateString model.hatchingToMatingDays value }
                        ]

                    else
                        [ jsUpdateUlik { apiaryId = apiaryId, ulikId = ulikId, field = field, value = value }
                        ]

                updatedModel =
                    { model | uliki = updatedUliki, apiaries = syncApiaryContents { model | uliki = updatedUliki }, performanceCacheKey = "" }
            in
            let
                ( evaluatedModel, autoCmd ) =
                    evaluateModelUliki updatedModel
            in
            ( refreshTodo evaluatedModel, Cmd.batch (trackFeatureUsedCmd "mating_hives" "update_queen_status" :: cmds ++ [ autoCmd ]) )

        UpdateUlikQueenIntroducedAt apiaryId ulikId maybeDate ->
            let
                normalizedDate =
                    case maybeDate of
                        Just d ->
                            if String.trim d == "" then
                                Nothing

                            else
                                Just (String.trim d)

                        Nothing ->
                            Nothing

                isFuture =
                    case normalizedDate of
                        Just d ->
                            model.currentDate /= "" && d > model.currentDate

                        Nothing ->
                            False
            in
            if isFuture then
                ( { model
                    | ulikIntroDateError =
                        Just
                            (if model.language == EN then
                                "Introduction date cannot be in the future"

                             else
                                "Data podłożenia nie może być w przyszłości"
                            )
                  }
                , Cmd.none
                )

            else
                let
                    timestamp =
                        if model.currentDate /= "" then
                            model.currentDate

                        else
                            "2026-11-03"

                    updateOne u =
                        if u.id == ulikId then
                            let
                                desc =
                                    case normalizedDate of
                                        Just d ->
                                            "Ustawiono datę podłożenia matki: " ++ d

                                        Nothing ->
                                            "Wyczyszczono datę podłożenia matki"

                                historyEntry =
                                    { timestamp = timestamp
                                    , prevState = u.state
                                    , state = u.state
                                    , description = desc
                                    , breedLine = u.queen.breedLine
                                    , expectedHatchDate = u.expectedHatchDate
                                    , expectedMatingDate = u.expectedMatingDate
                                    , hasOpalit = u.queen.hasOpalit
                                    , color = u.queen.color
                                    , number = u.queen.number
                                    }
                            in
                            { u
                                | queenIntroducedAt = normalizedDate
                                , history = List.take model.maxUlikHistoryLimit (historyEntry :: u.history)
                            }

                        else
                            u

                    updatedUliki =
                        List.map updateOne model.uliki

                    maybeUpdated =
                        List.head (List.filter (\u -> u.id == ulikId) updatedUliki)

                    cmds =
                        case maybeUpdated of
                            Just u ->
                                [ jsUpdateUlikFull { apiaryId = apiaryId, ulikId = ulikId, fields = encodeUlikFields u }
                                , trackFeatureUsedCmd "mating_hives" "update_queen_status"
                                ]

                            Nothing ->
                                []
                in
                ( refreshTodo { model | uliki = updatedUliki, apiaries = syncApiaryContents { model | uliki = updatedUliki }, performanceCacheKey = "", ulikIntroDateError = Nothing }, Cmd.batch cmds )

        OpenUlikModal apiaryId ulikId modalType ->
            ( { model
                | activeUlikModal = Just { apiaryId = apiaryId, ulikId = ulikId, modalType = modalType }
                , modalBreedLine = Maybe.withDefault "" (List.head model.breedLines)
                , modalHatchDate =
                    if model.currentDate /= "" then
                        model.currentDate

                    else
                        "2026-11-03"
                , modalIntroducedDate =
                    if model.currentDate /= "" then
                        model.currentDate

                    else
                        "2026-11-03"
                , modalIsOpalitkovana = "Nie"
                , modalOpalitColor = "Biały"
                , modalOpalitNumber = ""
              }
            , Cmd.none
            )

        CloseUlikModal ->
            ( { model | activeUlikModal = Nothing }, Cmd.none )

        UpdateModalBreedLine val ->
            ( { model | modalBreedLine = val }, Cmd.none )

        UpdateModalHatchDate val ->
            ( { model | modalHatchDate = val }, Cmd.none )

        UpdateModalIntroducedDate val ->
            ( { model | modalIntroducedDate = val }, Cmd.none )

        UpdateModalIsOpalitkovana val ->
            ( { model | modalIsOpalitkovana = val }, Cmd.none )

        UpdateModalOpalitColor val ->
            ( { model | modalOpalitColor = val }, Cmd.none )

        UpdateModalOpalitNumber val ->
            ( { model | modalOpalitNumber = val }, Cmd.none )

        UpdateZapotrzebowanieLiczbaMatek val ->
            ( { model | zapotrzebowanieLiczbaMatek = val, zapotrzebowanieBlad = Nothing }, Cmd.none )

        SetZapotrzebowanieTryb val ->
            ( { model
                | zapotrzebowanieTryb = val
                , zapotrzebowaniePunc = model.zapotrzebowaniePunc && val == "szukajMatkiCzerwi"
                , zapotrzebowanieBlad = Nothing
              }, Cmd.none )

        ToggleZapotrzebowanieGrupa ->
            ( { model | zapotrzebowanieGrupa = not model.zapotrzebowanieGrupa, zapotrzebowanieBlad = Nothing }, Cmd.none )

        ToggleZapotrzebowaniePunc ->
            ( { model | zapotrzebowaniePunc = not model.zapotrzebowaniePunc, zapotrzebowanieBlad = Nothing }, Cmd.none )

        ZapotrzebowanieSearch ->
            let
                t =
                    translationsFor model.language

                liczbaMatek =
                    String.trim model.zapotrzebowanieLiczbaMatek

                grupa =
                    model.zapotrzebowanieGrupa

                punc =
                    model.zapotrzebowaniePunc
            in
            case ( String.toInt liczbaMatek, Types.TrutowskZapotrzebowanie.searchModeFromString model.zapotrzebowanieTryb ) of
                ( Nothing, _ ) ->
                    ( { model | zapotrzebowanieBlad = Just (t.localize "Liczba matek jest wymagana"), zapotrzebowanieWynik = [], zapotrzebowanieSearched = False }, Cmd.none )

                ( Just n, _ ) ->
                    if n <= 0 then
                        ( { model | zapotrzebowanieBlad = Just (t.localize "Podaj liczbę większą od zera"), zapotrzebowanieWynik = [], zapotrzebowanieSearched = False }, Cmd.none )

                    else
                        case Types.TrutowskZapotrzebowanie.searchModeFromString model.zapotrzebowanieTryb of
                            Nothing ->
                                ( { model | zapotrzebowanieBlad = Just (t.localize "Wybierz tryb wyszukiwania"), zapotrzebowanieWynik = [], zapotrzebowanieSearched = False }, Cmd.none )

                            Just searchMode ->
                                let
                                    input =
                                        { liczbaMatek = n
                                        , searchMode = searchMode
                                        , grupaPoTrutowiskach = grupa
                                        , uwzglednijPunc = punc && searchMode == Types.TrutowskZapotrzebowanie.SzukajMatkiCzerwi
                                        }

                                    allTrutowiskoUliki =
                                        model.apiaries
                                            |> List.filter (\a -> a.apiaryType == "trutowisko")
                                            |> List.concatMap
                                                (\a ->
                                                    List.map
                                                        (\u ->
                                                            if u.apiaryId == "" then
                                                                { u | apiaryId = a.id }

                                                            else
                                                                u
                                                        )
                                                        a.uliki
                                                )

                                    result =
                                        Types.TrutowskZapotrzebowanie.calculateDemand input allTrutowiskoUliki

                                    entries =
                                        List.map
                                            (\entry ->
                                                { ulikId = entry.ulik.id
                                                , ulikName = entry.ulik.name
                                                , apiaryId = entry.ulik.apiaryId
                                                , reason = entry.matchReason
                                                , breedLine =
                                                    if entry.ulik.hasQueen then
                                                        String.trim entry.ulik.queen.breedLine

                                                    else
                                                        ""
                                                }
                                            )
                                            (Types.TrutowskZapotrzebowanie.flat result)
                                in
                                ( { model | zapotrzebowanieWynik = entries, zapotrzebowanieBlad = Nothing, zapotrzebowanieSearched = True }, Cmd.none )

        ToggleZapotrzebowanieSection ->
            ( { model | zapotrzebowanieExpanded = not model.zapotrzebowanieExpanded, zapotrzebowanieBlad = Nothing }, Cmd.none )

        SubmitUlikModal apiaryId ulikId modalType ->
            let
                maybeUlik =
                    List.head (List.filter (\u -> u.id == ulikId) model.uliki)
            in
            case maybeUlik of
                Just u ->
                    let
                        timestamp =
                            if model.currentDate /= "" then
                                model.currentDate

                            else
                                "2026-11-03"

                        transition =
                            case modalType of
                                ModalPoddajMatecznik ->
                                    { stateStr = "z_matecznikiem", desc = "Poddano matecznik", hasQueen = True, queen = { breedLine = model.modalBreedLine, hasOpalit = False, color = "", number = "" }, expectedHatchDate = model.modalHatchDate, expectedMatingDate = addDaysToDateString model.hatchingToMatingDays model.modalHatchDate }

                                ModalPoddajMatkeNieunasiennioną ->
                                    let
                                        hasOpalit =
                                            model.modalIsOpalitkovana == "Tak"
                                    in
                                    { stateStr = "matka_wygryziona"
                                    , desc = "Poddano matkę nieunasiennioną"
                                    , hasQueen = True
                                    , queen =
                                        { breedLine = model.modalBreedLine
                                        , hasOpalit = hasOpalit
                                        , color =
                                            if hasOpalit then
                                                model.modalOpalitColor

                                            else
                                                ""
                                        , number =
                                            if hasOpalit then
                                                model.modalOpalitNumber

                                            else
                                                ""
                                        }
                                    , expectedHatchDate = model.modalHatchDate
                                    , expectedMatingDate = addDaysToDateString model.hatchingToMatingDays model.modalHatchDate
                                    }

                                ModalZaopalitkuj ->
                                    { stateStr = u.state, desc = "Zaopalitkowano matkę", hasQueen = True, queen = { breedLine = u.queen.breedLine, hasOpalit = True, color = model.modalOpalitColor, number = model.modalOpalitNumber }, expectedHatchDate = u.expectedHatchDate, expectedMatingDate = u.expectedMatingDate }

                        historyEntry =
                            { timestamp = timestamp
                            , prevState = u.state
                            , state = transition.stateStr
                            , description = transition.desc
                            , breedLine = transition.queen.breedLine
                            , expectedHatchDate = transition.expectedHatchDate
                            , expectedMatingDate = transition.expectedMatingDate
                            , hasOpalit = transition.queen.hasOpalit
                            , color = transition.queen.color
                            , number = transition.queen.number
                            }

                        updatedUlik =
                            { u
                                | state = transition.stateStr
                                , hasQueen = transition.hasQueen
                                , queen = transition.queen
                                , expectedHatchDate = transition.expectedHatchDate
                                , expectedMatingDate = transition.expectedMatingDate
                                , queenIntroducedAt =
                                    if modalType == ModalPoddajMatecznik then
                                        if String.trim model.modalIntroducedDate == "" then
                                            Nothing

                                        else
                                            Just (String.trim model.modalIntroducedDate)

                                    else
                                        u.queenIntroducedAt
                                , history = List.take model.maxUlikHistoryLimit (historyEntry :: u.history)
                            }

                        updatedUliki =
                            List.map
                                (\x ->
                                    if x.id == ulikId then
                                        updatedUlik

                                    else
                                        x
                                )
                                model.uliki
                    in
                    ( refreshTodo { model | uliki = updatedUliki, apiaries = applyUlikStateDelta apiaryId u.state updatedUlik.state (syncApiaryContents { model | uliki = updatedUliki }), performanceCacheKey = "", activeUlikModal = Nothing }
                    , Cmd.batch
                        [ jsUpdateUlikFull { apiaryId = apiaryId, ulikId = ulikId, fields = encodeUlikFields updatedUlik }
                        , trackFeatureUsedCmd "mating_hives" "update_queen_status"
                        ]
                    )

                Nothing ->
                    ( { model | activeUlikModal = Nothing }, Cmd.none )

        TransitionUlikState apiaryId ulikId newState ->
            let
                maybeUlik =
                    List.head (List.filter (\u -> u.id == ulikId) model.uliki)
            in
            case maybeUlik of
                Just u ->
                    let
                        timestamp =
                            if model.currentDate /= "" then
                                model.currentDate

                            else
                                "2026-11-03"

                        ( updatedUlik, _ ) =
                            applyUlikTransition timestamp model.maxUlikHistoryLimit newState u

                        updatedUliki =
                            List.map
                                (\x ->
                                    if x.id == ulikId then
                                        updatedUlik

                                    else
                                        x
                                )
                                model.uliki
                    in
                    ( refreshTodo { model | uliki = updatedUliki, apiaries = applyUlikStateDelta apiaryId u.state updatedUlik.state (syncApiaryContents { model | uliki = updatedUliki }), performanceCacheKey = "" }
                    , Cmd.batch
                        [ jsUpdateUlikFull { apiaryId = apiaryId, ulikId = ulikId, fields = encodeUlikFields updatedUlik }
                        , trackFeatureUsedCmd "mating_hives" "update_queen_status"
                        ]
                    )

                Nothing ->
                    ( model, Cmd.none )

        NotesDecoded result ->
            case result of
                Ok loaded ->
                    ( refreshTodo { model | notes = loaded.notes, notesByHive = Dict.insert loaded.hiveId loaded.notes model.notesByHive, performanceCacheKey = "" }, Cmd.none )

                Err err ->
                    ( { model | errorMessage = Just ("Błąd dekodowania notatek: " ++ err) }, Cmd.none )

        UpdateNewNoteText text ->
            ( { model | newNoteText = text }, Cmd.none )

        StartSpeechDictation apiaryId hiveId authorId authorEmail ->
            if model.isDictating then
                ( model, jsStopSpeechRecognition () )

            else
                ( { model
                    | isDictating = True
                    , dictationContext = Just { apiaryId = apiaryId, hiveId = hiveId, authorId = authorId, authorEmail = authorEmail }
                  }
                , jsStartSpeechRecognition ()
                )

        SpeechResultReceived text ->
            ( { model | newNoteText = model.newNoteText ++ " " ++ text }, Cmd.none )

        SpeechRecognitionEnded ->
            let
                idleModel =
                    { model | isDictating = False, dictationContext = Nothing }
            in
            case ( model.isDictating, model.dictationContext ) of
                ( True, Just context ) ->
                    if String.trim model.newNoteText == "" then
                        ( idleModel, Cmd.none )

                    else
                        update (SubmitSaveNote context.apiaryId context.hiveId model.newNoteText context.authorId context.authorEmail) idleModel

                _ ->
                    ( idleModel, Cmd.none )

        SubmitSaveNote apiaryId hiveId text authorId authorEmail ->
            if String.isEmpty text then
                ( model, Cmd.none )

            else
                ( { model | newNoteText = "", isDictating = False, dictationContext = Nothing }
                , Cmd.batch
                    [ jsSaveNote { apiaryId = apiaryId, hiveId = hiveId, text = text, authorId = authorId, authorEmail = authorEmail, tags = [] }
                    , trackFeatureUsedCmd "commercial_hives" "log_inspection"
                    , if model.isDictating then
                        jsStopSpeechRecognition ()

                      else
                        Cmd.none
                    ]
                )

        StartEditNote note ->
            ( { model | editingNoteId = Just note.id, editNoteText = note.text, noteTagPickerNoteId = Nothing }, Cmd.none )

        CancelEditNote ->
            ( { model | editingNoteId = Nothing, editNoteText = "" }, Cmd.none )

        UpdateEditNoteText text ->
            ( { model | editNoteText = text }, Cmd.none )

        SubmitUpdateNote apiaryId hiveId noteId ->
            if String.isEmpty model.editNoteText then
                ( model, Cmd.none )

            else
                let
                    currentTags =
                        model.notes
                            |> List.filter (\n -> n.id == noteId)
                            |> List.head
                            |> Maybe.map .tags
                            |> Maybe.withDefault []
                in
                ( { model | editingNoteId = Nothing, editNoteText = "" }
                , jsUpdateNote { apiaryId = apiaryId, hiveId = hiveId, noteId = noteId, text = model.editNoteText, tags = currentTags }
                )

        SubmitDeleteNote apiaryId hiveId noteId ->
            ( model, jsDeleteNote { apiaryId = apiaryId, hiveId = hiveId, noteId = noteId } )

        ToggleNoteTagPicker noteId ->
            ( { model
                | noteTagPickerNoteId =
                    if model.noteTagPickerNoteId == Just noteId then
                        Nothing

                    else
                        Just noteId
              }
            , Cmd.none
            )

        AddTagToNote apiaryId hiveId noteId key ->
            case model.notes |> List.filter (\n -> n.id == noteId) |> List.head of
                Just note ->
                    case NoteTags.addTag key note.tags of
                        Ok tags ->
                            let
                                updatedNotes =
                                    List.map
                                        (\n ->
                                            if n.id == noteId then
                                                { n | tags = tags }

                                            else
                                                n
                                        )
                                        model.notes
                            in
                            ( refreshTodo { model | notes = updatedNotes, notesByHive = Dict.insert hiveId updatedNotes model.notesByHive }
                            , jsUpdateNote { apiaryId = apiaryId, hiveId = hiveId, noteId = noteId, text = note.text, tags = tags }
                            )

                        Err _ ->
                            ( model, Cmd.none )

                Nothing ->
                    ( model, Cmd.none )

        RemoveTagFromNote apiaryId hiveId noteId tag ->
            case model.notes |> List.filter (\n -> n.id == noteId) |> List.head of
                Just note ->
                    let
                        tags =
                            NoteTags.removeTag tag note.tags
                    in
                    if tags == note.tags then
                        ( model, Cmd.none )

                    else
                        let
                            updatedNotes =
                                List.map
                                    (\n ->
                                        if n.id == noteId then
                                            { n | tags = tags }

                                        else
                                            n
                                    )
                                    model.notes
                        in
                        ( refreshTodo { model | notes = updatedNotes, notesByHive = Dict.insert hiveId updatedNotes model.notesByHive }
                        , jsUpdateNote { apiaryId = apiaryId, hiveId = hiveId, noteId = noteId, text = note.text, tags = tags }
                        )

                Nothing ->
                    ( model, Cmd.none )

        SetNoteTagFilter maybeTag ->
            ( { model | noteTagFilter = maybeTag }, Cmd.none )

        ToggleWorkFrame apiaryId hiveId ->
            case List.head (List.filter (\h -> h.id == hiveId) model.hives) of
                Just hive ->
                    let
                        enabling =
                            not hive.usesWorkFrame

                        setEnabledAt =
                            enabling && hive.lastWorkFrameSection == 0 && String.trim hive.workFrameEnabledAt == ""

                        enabledAt =
                            if setEnabledAt then
                                model.currentDate

                            else
                                hive.workFrameEnabledAt

                        updatedHives =
                            List.map
                                (\h ->
                                    if h.id == hiveId then
                                        { h | usesWorkFrame = enabling, workFrameEnabledAt = enabledAt }

                                    else
                                        h
                                )
                                model.hives
                    in
                    ( refreshTodo
                        { model
                            | hives = updatedHives
                            , apiaries = syncApiaryContents { model | hives = updatedHives }
                            , performanceCacheKey = ""
                            , workFrameCutDate = ""
                            , workFrameSelectedSection = 0
                            , workFrameError = Nothing
                        }
                    , Cmd.batch
                        [ jsUpdateHive { apiaryId = apiaryId, hiveId = hiveId, field = "usesWorkFrame", value = if enabling then "true" else "false" }
                        , if setEnabledAt && enabledAt /= "" then
                            jsUpdateHive { apiaryId = apiaryId, hiveId = hiveId, field = "workFrameEnabledAt", value = enabledAt }

                          else
                            Cmd.none
                        ]
                    )

                Nothing ->
                    ( model, Cmd.none )

        UpdateWorkFrameCutDate value ->
            ( { model | workFrameCutDate = value, workFrameError = Nothing }, Cmd.none )

        UpdateWorkFrameSection value ->
            ( { model | workFrameSelectedSection = value, workFrameError = Nothing }, Cmd.none )

        CutWorkFrameSection apiaryId hiveId ->
            case List.head (List.filter (\h -> h.id == hiveId) model.hives) of
                Just hive ->
                    let
                        english =
                            model.language == EN

                        cutDate =
                            if String.trim model.workFrameCutDate == "" then
                                model.currentDate

                            else
                                String.trim model.workFrameCutDate

                        section =
                            if model.workFrameSelectedSection >= 1 && model.workFrameSelectedSection <= 3 then
                                model.workFrameSelectedSection

                            else
                                nextWorkFrameSection hive.lastWorkFrameSection

                        errorMessage =
                            if String.trim cutDate == "" || not (isValidWorkFrameDate cutDate) then
                                Just
                                    (if english then
                                        "Enter a valid cut date."

                                     else
                                        "Podaj prawidłową datę wycięcia."
                                    )

                            else if isFutureWorkFrameDate model.currentDate cutDate then
                                Just
                                    (if english then
                                        "The cut date cannot be in the future."

                                     else
                                        "Data wycięcia nie może być z przyszłości."
                                    )

                            else if section < 1 || section > 3 then
                                Just
                                    (if english then
                                        "Select a section from 1 to 3."

                                     else
                                        "Wybierz sekcję od 1 do 3."
                                    )

                            else
                                Nothing
                    in
                    case errorMessage of
                        Just message ->
                            ( { model | workFrameError = Just message }, Cmd.none )

                        Nothing ->
                            case model.authState of
                                LoggedIn user ->
                                    ( { model | workFrameError = Nothing, workFrameSaving = True }
                                    , jsCutWorkFrameSection
                                        { apiaryId = apiaryId
                                        , hiveId = hiveId
                                        , text = workFrameNoteText section cutDate
                                        , authorId = user.uid
                                        , authorEmail = user.email
                                        , tags = [ workFrameTag ]
                                        , section = section
                                        , cutDate = cutDate
                                        }
                                    )

                                LoggedOut ->
                                    ( model, Cmd.none )

                Nothing ->
                    ( model, Cmd.none )

        WorkFrameCutSaved { apiaryId, hiveId, section, cutDate } ->
            let
                english =
                    model.language == EN

                updatedHives =
                    List.map
                        (\h ->
                            if h.id == hiveId then
                                { h | lastWorkFrameSection = section, lastWorkFrameCutDate = cutDate }

                            else
                                h
                        )
                        model.hives
            in
            ( refreshTodo
                { model
                    | hives = updatedHives
                    , apiaries = syncApiaryContents { model | hives = updatedHives }
                    , performanceCacheKey = ""
                    , workFrameCutDate = ""
                    , workFrameSelectedSection = 0
                    , workFrameError = Nothing
                    , workFrameSaving = False
                    , successMessage =
                        Just
                            (if english then
                                "Saved cut of work frame section " ++ String.fromInt section ++ "."

                             else
                                "Zapisano wycięcie sekcji " ++ String.fromInt section ++ " ramki pracy."
                            )
                }
            , Cmd.none
            )

        OpenRenameHiveModal apiaryId hive ->
            ( { model | showRenameHiveModal = Just { apiaryId = apiaryId, hiveId = hive.id, hiveName = hive.name }, renameHiveInput = hive.name }, Cmd.none )

        CloseRenameHiveModal ->
            ( { model | showRenameHiveModal = Nothing, renameHiveInput = "" }, Cmd.none )

        UpdateRenameHiveInput val ->
            ( { model | renameHiveInput = val }, Cmd.none )

        SubmitRenameHive apiaryId hiveId ->
            ( { model | showRenameHiveModal = Nothing, renameHiveInput = "" }
            , jsUpdateHiveName { apiaryId = apiaryId, hiveId = hiveId, newName = model.renameHiveInput }
            )

        OpenDeleteHiveModal apiaryId hive ->
            ( { model | showDeleteHiveModal = Just { apiaryId = apiaryId, hiveId = hive.id, hiveName = hive.name } }, Cmd.none )

        CloseDeleteHiveModal ->
            ( { model | showDeleteHiveModal = Nothing }, Cmd.none )

        SubmitDeleteHive apiaryId hiveId ->
            ( { model | showDeleteHiveModal = Nothing }
            , jsDeleteHive { apiaryId = apiaryId, hiveId = hiveId }
            )

        OpenRenameUlikModal apiaryId ulik ->
            ( { model | showRenameUlikModal = Just { apiaryId = apiaryId, ulikId = ulik.id, ulikName = ulik.name }, renameUlikInput = ulik.name }, Cmd.none )

        CloseRenameUlikModal ->
            ( { model | showRenameUlikModal = Nothing, renameUlikInput = "" }, Cmd.none )

        UpdateRenameUlikInput val ->
            ( { model | renameUlikInput = val }, Cmd.none )

        SubmitRenameUlik apiaryId ulikId ->
            ( { model | showRenameUlikModal = Nothing, renameUlikInput = "" }
            , jsUpdateUlikName { apiaryId = apiaryId, ulikId = ulikId, newName = model.renameUlikInput }
            )

        OpenDeleteUlikModal apiaryId ulik ->
            ( { model | showDeleteUlikModal = Just { apiaryId = apiaryId, ulikId = ulik.id, ulikName = ulik.name } }, Cmd.none )

        CloseDeleteUlikModal ->
            ( { model | showDeleteUlikModal = Nothing }, Cmd.none )

        SubmitDeleteUlik apiaryId ulikId ->
            ( { model | showDeleteUlikModal = Nothing }
            , jsDeleteUlik { apiaryId = apiaryId, ulikId = ulikId }
            )

        OpenMoveUlikModal sourceApiaryId ulik ->
            let
                otherTrutowiska =
                    List.filter (\a -> a.apiaryType == "trutowisko" && a.id /= sourceApiaryId) model.apiaries

                firstId =
                    case otherTrutowiska of
                        a :: _ ->
                            a.id

                        [] ->
                            ""
            in
            ( { model | showMoveUlikModal = Just { sourceApiaryId = sourceApiaryId, ulikId = ulik.id, ulikName = ulik.name }, moveUlikTargetApiaryId = firstId }, Cmd.none )

        CloseMoveUlikModal ->
            ( { model | showMoveUlikModal = Nothing, moveUlikTargetApiaryId = "" }, Cmd.none )

        SelectMoveUlikTargetApiary targetId ->
            ( { model | moveUlikTargetApiaryId = targetId }, Cmd.none )

        SubmitMoveUlik sourceApiaryId ulikId targetApiaryId ->
            if targetApiaryId == "" then
                ( model, Cmd.none )

            else
                let
                    apiaryName =
                        case List.head (List.filter (\a -> a.id == sourceApiaryId) model.apiaries) of
                            Just a ->
                                a.name

                            Nothing ->
                                "Trutowisko"

                    ( updatedModel, navCmd ) =
                        applyNavigation ReplaceCurrent (UlikListView { apiaryId = sourceApiaryId, apiaryName = apiaryName }) { model | showMoveUlikModal = Nothing, moveUlikTargetApiaryId = "" }
                in
                ( updatedModel
                , Cmd.batch
                    [ navCmd
                    , jsMoveUlik { sourceApiaryId = sourceApiaryId, targetApiaryId = targetApiaryId, ulikId = ulikId }
                    ]
                )

        UpdatePollenTrap apiaryId hiveId trap ->
            let
                updatedHives =
                    List.map
                        (\h ->
                            if h.id == hiveId then
                                { h | pollenTrap = trap }

                            else
                                h
                        )
                        model.hives
            in
            ( refreshTodo { model | hives = updatedHives, apiaries = syncApiaryContents { model | hives = updatedHives }, performanceCacheKey = "" }, jsUpdateHive { apiaryId = apiaryId, hiveId = hiveId, field = "pollenTrap", value = trap } )

        CopyText text ->
            ( model, jsCopyText text )

        SubmitHiveSnapshot apiaryId hiveId user ->
            let
                maybeHive =
                    List.head (List.filter (\h -> h.id == hiveId) model.hives)

                snapshotText =
                    case maybeHive of
                        Just hive ->
                            hiveSnapshotText hive

                        Nothing ->
                            "Brak danych ula"
            in
            ( { model | successMessage = Just "📸 Zapisano zrzut ula jako notatkę!" }
            , jsSaveNote
                { apiaryId = apiaryId
                , hiveId = hiveId
                , text = snapshotText
                , authorId = user.uid
                , authorEmail = user.email
                , tags = []
                }
            )

        HandleError err ->
            let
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
                , errorMessage = Just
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

        SuccessMessageReceived successText ->
            ( { model | successMessage = Just successText }, Cmd.none )

        ClearMessages ->
            ( { model | errorMessage = Nothing, successMessage = Nothing }, Cmd.none )

        UpdateTrelloSetting field value ->
            let
                extractedBoardId =
                    if field == "boardUrl" then
                        QueenDomain.extractTrelloBoardIdFromUrl value

                    else
                        ""

                boardChanged =
                    (field == "boardId" && value /= model.trelloBoardId)
                        || (field == "boardUrl" && extractedBoardId /= "" && extractedBoardId /= model.trelloBoardId)

                nextBoardId =
                    if field == "boardId" then
                        value

                    else if field == "boardUrl" && extractedBoardId /= "" then
                        extractedBoardId

                    else
                        model.trelloBoardId

                updatedModel =
                    case field of
                        "apiKey" ->
                            { model | trelloApiKey = value }

                        "token" ->
                            { model | trelloToken = value }

                        "boardUrl" ->
                            if boardChanged then
                                { model
                                    | trelloBoardUrl = value
                                    , trelloBoardId = nextBoardId
                                    , trelloListId = ""
                                    , trelloListStarterId = ""
                                    , trelloListFinisherId = ""
                                    , trelloListIncubatorId = ""
                                    , trelloListCompletedId = ""
                                    , trelloLists = []
                                }

                            else
                                { model | trelloBoardUrl = value }

                        "boardId" ->
                            if boardChanged then
                                { model
                                    | trelloBoardId = value
                                    , trelloListId = ""
                                    , trelloListStarterId = ""
                                    , trelloListFinisherId = ""
                                    , trelloListIncubatorId = ""
                                    , trelloListCompletedId = ""
                                    , trelloLists = []
                                }

                            else
                                { model | trelloBoardId = value }

                        "listId" ->
                            { model | trelloListId = value }

                        "listStarterId" ->
                            { model | trelloListStarterId = value }

                        "listFinisherId" ->
                            { model | trelloListFinisherId = value }

                        "listIncubatorId" ->
                            { model | trelloListIncubatorId = value }

                        "listCompletedId" ->
                            { model | trelloListCompletedId = value }

                        _ ->
                            model

                saveCmd =
                    case model.authState of
                        LoggedIn user ->
                            saveSettings user updatedModel

                        _ ->
                            Cmd.none

                fetchListsCmd =
                    if boardChanged && nextBoardId /= "" && updatedModel.trelloApiKey /= "" && updatedModel.trelloToken /= "" then
                        jsFetchTrelloLists { apiKey = updatedModel.trelloApiKey, token = updatedModel.trelloToken, boardId = nextBoardId }

                    else
                        Cmd.none
            in
            ( { updatedModel | trelloBusy = boardChanged && nextBoardId /= "" }
            , Cmd.batch [ saveCmd, fetchListsCmd ]
            )

        FetchTrelloBoards ->
            if String.trim model.trelloApiKey == "" || String.trim model.trelloToken == "" then
                ( { model
                    | errorMessage =
                        Just
                            (if model.language == EN then
                                "Enter Trello API key and token first."

                             else
                                "Najpierw podaj klucz API i token Trello."
                            )
                  }
                , Cmd.none
                )

            else
                ( { model | trelloBusy = True, errorMessage = Nothing }
                , jsFetchTrelloBoards { apiKey = String.trim model.trelloApiKey, token = String.trim model.trelloToken }
                )

        TrelloBoardsReceived result ->
            case result of
                Ok boards ->
                    let
                        fetchListsCmd =
                            if model.trelloBoardId /= "" && model.trelloApiKey /= "" && model.trelloToken /= "" then
                                jsFetchTrelloLists { apiKey = model.trelloApiKey, token = model.trelloToken, boardId = model.trelloBoardId }

                            else
                                Cmd.none
                    in
                    ( { model | trelloBusy = False, trelloBoards = boards }, fetchListsCmd )

                Err err ->
                    ( { model | trelloBusy = False, errorMessage = Just err }, Cmd.none )

        TrelloListsReceived result ->
            case result of
                Ok lists ->
                    let
                        autoListId =
                            if model.trelloListId == "" then
                                List.head lists |> Maybe.map .id |> Maybe.withDefault ""

                            else
                                model.trelloListId

                        updatedModel =
                            { model | trelloBusy = False, trelloLists = lists, trelloListId = autoListId }

                        saveCmd =
                            if autoListId /= model.trelloListId then
                                case model.authState of
                                    LoggedIn user ->
                                        saveSettings user updatedModel

                                    _ ->
                                        Cmd.none

                            else
                                Cmd.none
                    in
                    ( updatedModel, saveCmd )

                Err err ->
                    ( { model | trelloBusy = False, errorMessage = Just err }, Cmd.none )

        ExportBatchToTrello batchId ->
            case model.authState of
                LoggedIn user ->
                    if String.trim model.trelloApiKey == "" || String.trim model.trelloToken == "" || String.trim model.trelloBoardId == "" || String.trim model.trelloListId == "" then
                        ( { model
                            | errorMessage =
                                Just
                                    (if model.language == EN then
                                        "Configure Trello API key, token, board, and default list in Settings first."

                                     else
                                        "Najpierw skonfiguruj klucz API, token, tablicę i domyślną listę Trello w Ustawieniach."
                                    )
                          }
                        , Cmd.none
                        )

                    else
                        case List.filter (\b -> b.id == batchId) model.queenRearingData.rearingBatches |> List.head of
                            Just batch ->
                                let
                                    trelloSettings =
                                        { apiKey = String.trim model.trelloApiKey
                                        , token = String.trim model.trelloToken
                                        , boardId = String.trim model.trelloBoardId
                                        , listId = String.trim model.trelloListId
                                        , listStarterId = String.trim model.trelloListStarterId
                                        , listFinisherId = String.trim model.trelloListFinisherId
                                        , listIncubatorId = String.trim model.trelloListIncubatorId
                                        , listCompletedId = String.trim model.trelloListCompletedId
                                        }

                                    payload =
                                        QueenDomain.buildTrelloCardPayload
                                            (model.language == EN)
                                            trelloSettings
                                            batch
                                            model.queenRearingData.breederQueens
                                            model.queenRearingData.starterColonies
                                            model.queenRearingData.finisherColonies
                                            model.queenRearingData.breedingFrames
                                            model.queenRearingData.rearingBatches
                                in
                                ( { model | trelloExportingBatchId = Just batchId, errorMessage = Nothing }
                                , jsExportBatchToTrello
                                    { uid = user.uid
                                    , apiKey = trelloSettings.apiKey
                                    , token = trelloSettings.token
                                    , boardId = trelloSettings.boardId
                                    , existingCardId = batch.trelloCardId
                                    , payload = QR.trelloCardPayloadEncoder payload
                                    }
                                )

                            Nothing ->
                                ( model, Cmd.none )

                _ ->
                    ( model, Cmd.none )

        TrelloExportResult result ->
            case result of
                Ok res ->
                    let
                        qrData =
                            model.queenRearingData

                        updatedBatches =
                            List.map
                                (\b ->
                                    if b.id == res.batchId then
                                        { b
                                            | trelloCardId = Just res.cardId
                                            , trelloCardUrl = Just res.cardUrl
                                            , trelloListId = Just res.listId
                                        }

                                    else
                                        b
                                )
                                qrData.rearingBatches
                    in
                    ( { model
                        | trelloExportingBatchId = Nothing
                        , queenRearingData = { qrData | rearingBatches = updatedBatches }
                        , successMessage =
                            Just
                                (if model.language == EN then
                                    "Batch exported to Trello."

                                 else
                                    "Seria została wyeksportowana do Trello."
                                )
                      }
                    , trackFeatureUsedCmd "queen_rearing" "export_trello"
                    )

                Err err ->
                    ( { model | trelloExportingBatchId = Nothing, errorMessage = Just err }, Cmd.none )



-- SUBSCRIPTIONS


subscriptions : Model -> Sub Msg
subscriptions _ =
    Sub.batch
        [ authStateChanged (\val -> AuthStateUpdated val)
        , apiariesReceived (\val -> ApiariesDecoded (Result.mapError Decode.errorToString (Decode.decodeValue decodeApiaries val)))
        , hivesReceived (\val -> HivesDecoded (Result.mapError Decode.errorToString (Decode.decodeValue decodeHives val)))
        , ulikiReceived (\val -> UlikiDecoded (Result.mapError Decode.errorToString (Decode.decodeValue decodeUliki val)))
        , notesReceived (\val -> NotesDecoded (Result.mapError Decode.errorToString (Decode.decodeValue decodeNotesEnvelope val)))
        , varroaMeasurementsReceived (\val -> VarroaMeasurementsReceived (Result.mapError Decode.errorToString (Decode.decodeValue decodeVarroaMeasurementsPayload val)))
        , varroaMeasurementSaved VarroaMeasurementSaved
        , workFrameCutSaved WorkFrameCutSaved
        , breedingEvaluationSaved BreedingEvaluationSaved
        , breedingEvaluationNotesReceived
            (\val -> BreedingExportNotesReceived (Result.mapError Decode.errorToString (Decode.decodeValue Breeding.decodeExportPayload val)))
        , hivesHasMore HivesHasMoreChanged
        , ulikiHasMore UlikiHasMoreChanged
        , notesHasMore NotesHasMoreChanged
        , speechRecognized SpeechResultReceived
        , speechRecognitionEnded (\_ -> SpeechRecognitionEnded)
        , operationError HandleError
        , accountDeletionResult
            (\value ->
                case Decode.decodeValue (Decode.field "success" Decode.bool) value of
                    Ok True ->
                        AccountDeletionFinished (Ok "success")

                    _ ->
                        AccountDeletionFinished (Decode.decodeValue (Decode.field "error" Decode.string) value |> Result.mapError Decode.errorToString |> Result.andThen Err)
            )
        , successMessageReceived SuccessMessageReceived
        , webNfcSupportReceived (\supported -> WebNfcSupportChanged supported)
        , nfcOperationReceived NfcOperationChanged
        , todayReceived CurrentDateReceived
        , currentEpochReceived CurrentEpochReceived
        , userSettingsReceived (\val -> UserSettingsReceived (Result.mapError Decode.errorToString (Decode.decodeValue decodeUserSettings val)))
        , queenRearingReceived (\val -> QueenRearingDataReceived (Result.mapError Decode.errorToString (Decode.decodeValue QR.dataDecoder val)))
        , korpusDropReceived KorpusDropReceived
        , orderDropReceived OrderDropReceived
        , hashChanged HashChanged
        , publicProfileReceived
            (\value ->
                let
                    decoded =
                        case Decode.decodeValue (Decode.field "error" Decode.string) value of
                            Ok error -> Err error
                            Err _ -> Decode.decodeValue (Decode.field "profile" (Decode.nullable PublicProfile.decodeProfile)) value |> Result.mapError Decode.errorToString
                in
                PublicProfileReceived decoded
            )
        , ownerPublicProfileReceived
            (\value ->
                let
                    decoded =
                        case Decode.decodeValue (Decode.field "error" Decode.string) value of
                            Ok error -> Err error
                            Err _ -> Decode.decodeValue (Decode.field "profile" (Decode.nullable PublicProfile.decodeProfile)) value |> Result.mapError Decode.errorToString
                in
                OwnerProfileReceived decoded
            )
        , publicDirectoryReceived
            (\value ->
                let
                    decoded =
                        case Decode.decodeValue (Decode.field "error" Decode.string) value of
                            Ok error -> Err error
                            Err _ -> Decode.decodeValue (Decode.field "profiles" (Decode.list PublicProfile.decodeProfile)) value |> Result.mapError Decode.errorToString
                in
                PublicDirectoryReceived decoded
            )
        , apiaryMapLocationsReceived
            (\value ->
                let
                    decoded =
                        case Decode.decodeValue (Decode.field "error" Decode.string) value of
                            Ok error -> Err error
                            Err _ -> Decode.decodeValue ApiaryMap.decodeSnapshot value |> Result.mapError Decode.errorToString
                in
                ApiaryMapLocationsReceived decoded
            )
        , publicProfilePhotoReceived
            (\value ->
                case Decode.decodeValue (Decode.field "error" Decode.string) value of
                    Ok error -> PublicProfilePhotoProcessed (Err error)
                    Err _ -> PublicProfilePhotoProcessed (Decode.decodeValue (Decode.field "dataUrl" Decode.string) value |> Result.mapError Decode.errorToString)
            )
        , trelloBoardsReceived
            (\val ->
                let
                    itemDecoder =
                        Decode.map2 (\id name -> { id = id, name = name })
                            (Decode.field "id" Decode.string)
                            (Decode.field "name" Decode.string)

                    res =
                        case Decode.decodeValue (Decode.field "error" Decode.string) val of
                            Ok err ->
                                Err err

                            Err _ ->
                                Decode.decodeValue (Decode.field "boards" (Decode.list itemDecoder)) val
                                    |> Result.mapError Decode.errorToString
                in
                TrelloBoardsReceived res
            )
        , trelloListsReceived
            (\val ->
                let
                    itemDecoder =
                        Decode.map2 (\id name -> { id = id, name = name })
                            (Decode.field "id" Decode.string)
                            (Decode.field "name" Decode.string)

                    res =
                        case Decode.decodeValue (Decode.field "error" Decode.string) val of
                            Ok err ->
                                Err err

                            Err _ ->
                                Decode.decodeValue (Decode.field "lists" (Decode.list itemDecoder)) val
                                    |> Result.mapError Decode.errorToString
                in
                TrelloListsReceived res
            )
        , trelloExportCompleted
            (\val ->
                let
                    resDecoder =
                        Decode.map4 (\batchId cardId cardUrl listId -> { batchId = batchId, cardId = cardId, cardUrl = cardUrl, listId = listId })
                            (Decode.field "batchId" Decode.string)
                            (Decode.field "cardId" Decode.string)
                            (Decode.field "cardUrl" Decode.string)
                            (Decode.field "listId" Decode.string)

                    res =
                        case Decode.decodeValue (Decode.field "error" Decode.string) val of
                            Ok err ->
                                Err err

                            Err _ ->
                                Decode.decodeValue resDecoder val
                                    |> Result.mapError Decode.errorToString
                in
                TrelloExportResult res
            )
        ]





-- VIEW


type Page
    = LandingPage
    | LoginPage
    | PublicDirectoryPage
    | PublicProfilePage String
    | ApiariesPage
    | MatingApiariesPage
    | CommercialApiariesPage
    | TodoPage
    | QueenRearingPage
    | QueenRearingBatchPage
    | QueenRearingResourcesPage
    | QueenResourceDetailPage
    | HiveListPage { apiaryId : String, apiaryName : String }
    | HiveDetailPage { apiaryId : String, hiveId : String, hiveName : String }
    | UlikListPage { apiaryId : String, apiaryName : String }
    | UlikDetailPage { apiaryId : String, ulikId : String, ulikName : String }
    | SettingsPage
    | PerformancePage
    | NotFoundPage


pageForModel : Model -> Page
pageForModel model =
    if Route.fromUrl model.url == Route.NotFound then
        NotFoundPage

    else
        case model.authState of
            LoggedOut ->
                case model.viewState of
                    PublicLandingView ->
                        LandingPage

                    PublicProfileView slug ->
                        PublicProfilePage slug

                    PublicDirectoryView ->
                        PublicDirectoryPage

                    _ ->
                        LoginPage

            LoggedIn _ ->
                case model.viewState of
                    LoginView ->
                        ApiariesPage

                    PublicLandingView ->
                        ApiariesPage

                    ApiariesView ->
                        ApiariesPage

                    MatingApiariesView ->
                        MatingApiariesPage

                    CommercialApiariesView ->
                        CommercialApiariesPage

                    TodoView ->
                        TodoPage

                    QueenRearingView ->
                        QueenRearingPage

                    QueenRearingBatchView _ ->
                        QueenRearingBatchPage

                    QueenRearingResourcesView ->
                        QueenRearingResourcesPage

                    QueenResourceDetailView _ ->
                        QueenResourceDetailPage

                    HiveListView info ->
                        HiveListPage info

                    HiveDetailView info ->
                        HiveDetailPage info

                    UlikListView info ->
                        UlikListPage info

                    UlikDetailView info ->
                        UlikDetailPage info

                    SettingsView ->
                        SettingsPage

                    PublicProfileView slug ->
                        PublicProfilePage slug

                    PublicDirectoryView ->
                        PublicDirectoryPage

                    PerformanceView ->
                        PerformancePage


titleForPage : Bool -> Page -> String
titleForPage english page =
    case page of
        LandingPage ->
            "BeeLog"

        LoginPage ->
            if english then
                "BeeLog – Sign in"

            else
                "BeeLog – Logowanie"

        PublicDirectoryPage ->
            if english then
                "BeeLog – Our apiaries"

            else
                "BeeLog – Nasze pasieki"

        PublicProfilePage _ ->
            if english then
                "BeeLog – Public profile"

            else
                "BeeLog – Profil publiczny"

        ApiariesPage ->
            if english then
                "BeeLog – Apiaries"

            else
                "BeeLog – Pasieki"

        MatingApiariesPage ->
            if english then
                "BeeLog – Mating apiaries"

            else
                "BeeLog – Trutowiska"

        CommercialApiariesPage ->
            if english then
                "BeeLog – Commercial apiaries"

            else
                "BeeLog – Pasieczyska towarowe"

        TodoPage ->
            if english then
                "BeeLog – To-Do"

            else
                "BeeLog – Do zrobienia"

        QueenRearingPage ->
            if english then
                "BeeLog – Queen rearing"

            else
                "BeeLog – Hodowla matek"

        QueenRearingBatchPage ->
            if english then
                "BeeLog – Rearing batch"

            else
                "BeeLog – Seria hodowlana"

        QueenRearingResourcesPage ->
            if english then
                "BeeLog – Queen rearing resources"

            else
                "BeeLog – Zasoby hodowli matek"

        QueenResourceDetailPage ->
            if english then
                "BeeLog – Resource detail"

            else
                "BeeLog – Szczegóły zasobu"

        HiveListPage _ ->
            if english then
                "BeeLog – Hives"

            else
                "BeeLog – Ule"

        HiveDetailPage _ ->
            if english then
                "BeeLog – Hive"

            else
                "BeeLog – Ul"

        UlikListPage _ ->
            if english then
                "BeeLog – Mating hives"

            else
                "BeeLog – Uliki weselne"

        UlikDetailPage _ ->
            if english then
                "BeeLog – Mating hive"

            else
                "BeeLog – Ulik weselny"

        SettingsPage ->
            if english then
                "BeeLog – Settings"

            else
                "BeeLog – Ustawienia"

        PerformancePage ->
            if english then
                "BeeLog – Performance"

            else
                "BeeLog – Wydajność pasiek"

        NotFoundPage ->
            if english then
                "BeeLog – Page not found"

            else
                "BeeLog – Nie znaleziono strony"


viewDocument : Model -> Browser.Document Msg
viewDocument model =
    { title = titleForPage (model.language == EN) (pageForModel model)
    , body = [ view model ]
    }


view : Model -> Html Msg
view model =
    let
        t =
            translationsFor model.language

        user =
            case model.authState of
                LoggedIn loggedUser ->
                    loggedUser

                LoggedOut ->
                    { uid = "", email = "" }

        pageView =
            case pageForModel model of
                LandingPage ->
                    Views.Landing.landingView (model.language == EN) model.darkMode

                LoginPage ->
                    Views.Login.loginView t model

                PublicDirectoryPage ->
                    Views.PublicDirectory.publicDirectoryView model

                PublicProfilePage slug ->
                    Views.PublicProfile.publicProfileView model slug

                ApiariesPage ->
                    Views.ApiaryList.apiariesView t model

                MatingApiariesPage ->
                    Views.ApiaryList.apiariesView t model

                CommercialApiariesPage ->
                    Views.ApiaryList.apiariesView t model

                TodoPage ->
                    Views.Todo.todoView t model

                QueenRearingPage ->
                    Views.QueenRearing.queenRearingView t user model

                QueenRearingBatchPage ->
                    Views.QueenRearing.queenRearingView t user model

                QueenRearingResourcesPage ->
                    Views.QueenRearingResources.queenRearingResourcesView t model

                QueenResourceDetailPage ->
                    Views.QueenRearingResources.queenRearingResourcesView t model

                HiveListPage info ->
                    Views.PasieczyskoTowarowe.hiveListView t user info model

                HiveDetailPage info ->
                    Views.HiveDetail.hiveDetailView t user info model

                UlikListPage info ->
                    Views.Trutowisko.ulikListView t user info model

                UlikDetailPage info ->
                    Views.UlikDetail.ulikDetailView t user info model

                SettingsPage ->
                    Views.Settings.settingsView t user model

                PerformancePage ->
                    Views.Performance.performanceView t model

                NotFoundPage ->
                    notFoundView (model.language == EN)
    in
    div [ style "padding" "20px", style "max-width" "800px", style "margin" "0 auto", style "background-color" (if model.darkMode then "#121212" else "#f0fdf4"), style "color" (if model.darkMode then "#e0e0e0" else "#333333"), style "min-height" "100vh", style "position" "relative" ]
        [ Views.Header.headerView t model
        , Views.Notifications.notificationsView t model
        , pageView
        , Views.Modals.modalsView t model
        , Views.PrivacyPolicy.privacyPolicyView t model
        , Views.ConsentBanner.consentBannerView t model
        ]
