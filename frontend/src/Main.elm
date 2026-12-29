module Main exposing (Flags, init, main, update)

import Browser
import Browser.Navigation as Nav
import Dict
import Html exposing (..)
import Html.Attributes exposing (..)
import I18n exposing (translationsFor)
import Json.Decode as Decode exposing (Value)
import Route
import Types.Core exposing (..)
import Types.Hive exposing (..)
import Types.Language exposing (..)
import Types.User exposing (..)
import Types.Decoders exposing (..)
import Types.QueenRearing as QR
import Types.Weather as WeatherTypes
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
import Views.Access exposing (accessConfigErrorView, accessDeniedView)
import Views.PrivacyPolicy exposing (privacyPolicyView)
import Views.ConsentBanner exposing (consentBannerView)
import Views.PublicProfile exposing (publicProfileView)
import Views.PublicDirectory exposing (publicDirectoryView)
import Views.Modals exposing (modalsView)
import Views.NotFound exposing (notFoundView)
import Analytics exposing (..)
import Hive.BreedingEvaluation as Breeding
import Ports exposing (..)
import Update.Apiary as UpdateApiary
import Update.Auth as UpdateAuth
import Update.Data as UpdateData
import Update.Feeding as UpdateFeeding
import Update.GroupActions as UpdateGroupActions
import Update.Hive as UpdateHive
import Update.HiveActions as UpdateHiveActions
import Update.Korpus as UpdateKorpus
import Update.Notes as UpdateNotes
import Update.QueenRearing as UpdateQueenRearing
import Update.Settings as UpdateSettings
import Update.System as UpdateSystem
import Update.Trello as UpdateTrello
import Update.Ulik as UpdateUlik
import Update.BreedingEvaluation as UpdateBreedingEvaluation
import Update.Harvest as UpdateHarvest
import Update.Public as UpdatePublic
import Update.QueenRearingFilters as UpdateQueenRearingFilters
import Update.Varroa as UpdateVarroa
import Update.Weather as UpdateWeather
import Update.Pollen as UpdatePollen
import Url
import Varroa.Thresholds as VarroaThresholds
import Varroa.TreatmentForm as VarroaTreatmentForm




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
    ( {
    shell =
        {
            authState = LoggedOut
            , authResolved = False
            , viewState = initialViewState
            , key = navKey
            , url = url
            , draggedOrderItem = Nothing
            , suppressCardClick = False
            , errorMessage = Nothing
            , successMessage = Nothing
            , darkMode = flags.darkMode
            , language = languageFromString flags.language
            , showPrivacyPolicy = False
            , consentDecided = flags.consentDecided
            , consentAnalytics = flags.consentAnalytics
            , isOffline = False
            , hasPendingWrites = False
            , swUpdateAvailable = False
            , pendingDeepLink = pending
            , currentDate = ""
            , currentEpoch = 0
            , menuExpanded = False
            , previousPrimaryView = Nothing
            , viewHistory = []
            , expandedHiveSections = []
            , webNfcSupported = False
            , baseUrl = flags.baseUrl
            , nfcOperation = ""
            , accessEmail = ""
            , accessAdminEmail = ""
        }
    , data =
        {
            apiaries = []
            , apiariesLoaded = False
            , hives = []
            , hivesHasMore = False
            , ulikiHasMore = False
            , notesHasMore = False
            , uliki = []
            , notes = []
            , notesByHive = Dict.empty
            , queenRearingData = QR.QueenRearingData [] [] [] [] []
            , queenRearingLoaded = False
        }
    , config =
        {
            frameTypes = [ "Wielkopolska", "Wielkopolska 18", "Wielkopolska 1/2", "Warszawska zwykła", "MiniPlus", "Dadant" ]
            , ulikTypes = [ { name = "Mini plus", chambers = 1 }, { name = "Odkład wielkopolski", chambers = 1 }, { name = "Apidea", chambers = 1 } ]
            , breedLines = [ "car. Galicja", "cau. M", "cau. KP", "cau. Woźnica", "car. Słowenka" ]
            , hatchingToMatingDays = 12
            , maxUlikHistoryLimit = 40
            , enableTrutowiska = True
            , enablePasieczyskaTowarowe = True
            , enableQueenRearing = False
            , enableBreedingEvaluation = False
            , enableFeedingWintering = False
            , enableVarroaMonitoring = False
            , enablePollenTrapping = False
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
            , varroaThresholds = VarroaThresholds.defaults
        }
    , apiaryList =
        {
            apiaryFilter = "all"
            , showNewApiaryModal = False
            , newApiaryName = ""
            , newApiaryType = "towarowe"
            , newApiaryError = Nothing
            , showEditApiaryModal = Nothing
            , editApiaryNameInput = ""
            , editApiaryVarroaMethodInput = "osyp"
            , editApiaryPollenBottomInput = "2"
            , editApiaryPollenTopInput = "7"
            , editApiaryPollenTrappingEnabled = False
            , editApiaryBulkPollenTrapInput = ""
            , editApiaryPollenError = Nothing
            , showDeleteApiaryModal = Nothing
            , bulkPollenTrapConfirm = Nothing
        }
    , hiveList =
        {
            showNewHiveModal = False
            , newHiveName = ""
            , newHiveError = Nothing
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
            , newHiveBreedLine = ""
            , newHiveCustomBreedLine = ""
            , showRenameHiveModal = Nothing
            , renameHiveInput = ""
            , showDeleteHiveModal = Nothing
        }
    , hiveDetail =
        {
            draggedKorpusId = Nothing
            , hiveDetailTab = StateTab
            , hiveSpecialNotesHiveId = ""
            , hiveSpecialNotesKind = Nothing
            , hiveSpecialNotesStatus = SpecialNotesNotLoaded
            , breedingEvaluationForm = Dict.empty
            , breedingEvaluationHoneyFlows = []
            , breedingEvaluationErrors = Dict.empty
            , breedingEvaluationSaving = False
            , breedingExportDialog = Nothing
            , breedingExportBusy = False
            , newNoteText = ""
            , draftNoteTags = []
            , noteWeatherLoading = False
            , noteWeatherError = Nothing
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
            , varroaTreatmentType = VarroaTreatmentForm.Apiwarol
            , varroaTreatmentDateFrom = ""
            , varroaTreatmentDateTo = ""
            , varroaTreatmentAmount = ""
            , varroaTreatmentErrors = VarroaTreatmentForm.emptyErrors
            , varroaTreatmentSaving = False
            , actionPopup = Nothing
            , actionError = Nothing
            , actionReturnFocusTestId = Nothing
        }
    , ulikList =
        {
            ulikFilter = "all"
            , ulikActionRequiredOnly = False
            , showNewUlikModal = False
            , newUlikName = ""
            , newUlikError = Nothing
            , newUlikHiveType = "Mini plus"
            , newUlikTypeChambers = 1
            , showRenameUlikModal = Nothing
            , renameUlikInput = ""
            , showDeleteUlikModal = Nothing
            , showMoveUlikModal = Nothing
            , moveUlikTargetApiaryId = ""
            , zapotrzebowanieLiczbaMatek = ""
            , zapotrzebowanieTryb = ""
            , zapotrzebowanieGrupa = False
            , zapotrzebowaniePunc = False
            , trutowskActiveTab = "trutowiska"
            , zapotrzebowanieWynik = []
            , zapotrzebowanieSearched = False
            , zapotrzebowanieBlad = Nothing
        }
    , ulikDetail =
        {
            ulikDetailTab = UlikMainTab
            , activeUlikChamber = Nothing
            , activeUlikModal = Nothing
            , modalBreedLine = ""
            , modalHatchDate = ""
            , modalIntroducedDate = ""
            , modalIsOpalitkovana = "Nie"
            , modalOpalitColor = "Biały"
            , modalOpalitNumber = ""
            , ulikIntroDateError = Nothing
        }
    , todo =
        {
            todoItems = []
            , todoTotalCount = 0
            , todoUrgentCount = 0
            , todoLoaded = False
            , todoGroupByApiary = False
        }
    , queenRearing =
        {
            trelloExportingBatchId = Nothing
            , queenRearingSubView = QRSubViewList
            , queenRearingResourcesTab = QRResourcesTabBreederQueens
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
        }
    , performance =
        {
            performanceTab = "apiaries"
            , performancePeriod = "last90"
            , performanceApiaryId = Nothing
            , performanceCacheKey = ""
        }
    , publicProfile =
        {
            publicProfile = Nothing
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
        }
    , settings =
        {
            newFrameTypeInput = ""
            , newUlikTypeInput = ""
            , newBreedLineInput = ""
            , trelloBoards = []
            , trelloLists = []
            , trelloBusy = False
            , activeSettingsTab = TabPublicProfile
            , showAccountDeletion = False
            , deletionPhrase = ""
            , deletionError = Nothing
            , deletionBusy = False
            , varroaThresholdDraft = VarroaThresholds.draftFromThresholds False VarroaThresholds.defaults
            , varroaThresholdError = Nothing
            , varroaThresholdNotice = Nothing
            , varroaThresholdTablesExpanded = []
        }
    , commercialHive =
        {
            commercialHiveSubView = CHSubViewHives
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
            , varroaWeatherLine = ""
            , varroaWeatherLoading = False
            , varroaWeatherError = Nothing
            , varroaIgnoredCount = 0
            , varroaLoadedApiaryId = Nothing
            , varroaChartMethod = Nothing
            , pollenFormDate = ""
            , pollenFormGrams = ""
            , pollenFormError = Nothing
            , pollenSaving = False
            , pollenSelectedHiveId = Nothing
            , pollenChartDateFrom = ""
            , pollenChartDateTo = ""
            , pollenCollections = []
            , pollenLoading = False
            , pollenError = Nothing
            , pollenLoadedApiaryId = Nothing
            , harvestSelectedHiveId = Nothing
            , harvestHiddenHiveIds = []
            , harvestChartMode = "Skumulowane"
            , harvestChartDateFrom = ""
            , harvestChartDateTo = ""
            , harvestCollections = []
            , harvestLoading = False
            , harvestError = Nothing
            , harvestLoadedApiaryId = Nothing
            , feedingFormDate = ""
            , feedingFormType = "Syrop 3:2"
            , feedingFormAmount = ""
            , feedingFormUnit = "l"
            , feedingFormNote = ""
            , feedingFormError = Nothing
            , feedingSaving = False
            , feedingSeason = ""
            , feedingDateFrom = ""
            , feedingDateTo = ""
            , feedingWinteringFormDate = ""
            , feedingWinteringStatus = "przygotowanie"
            , feedingWinteringStrength = ""
            , feedingWinteringCleansingFlightDate = ""
            , feedingWinteringLossReason = ""
            , feedingWinteringNote = ""
            , feedingWinteringFormError = Nothing
            , feedingWinteringSaving = False
            , winteringSeason = ""
            , feedingNotesLoadedApiaryId = Nothing
            , feedingNotesLoading = False
            , feedingLoadedHiveIds = []
            , groupSelectedHiveIds = []
            , groupActionType = "feeding"
            , groupDate = ""
            , groupCommonType = "Syrop 3:2"
            , groupAmount = ""
            , groupUnit = "l"
            , groupDateTo = ""
            , groupPerHiveValues = Dict.empty
            , groupResults = Dict.empty
            , groupBusy = False
            , groupPendingHiveIds = []
            , groupAttemptId = 0
            , groupError = Nothing
        }
    , matingApiary =
        {
            matingApiarySubView = MatingSubViewUliki
        }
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


-- MESSAGES
-- HELPER


update : Msg -> Model -> ( Model, Cmd Msg )
update msg model =
    let
        ( newModel, baseCmd ) =
            updateModel msg model

        viewChanged =
            newModel.shell.viewState /= model.shell.viewState

        sectionCmd =
            if viewChanged then
                case viewSectionInfo newModel.shell.viewState of
                    Just info ->
                        trackSectionViewCmd info.section info.screenName

                    Nothing ->
                        Cmd.none

            else
                Cmd.none

        propsChanged =
            newModel.shell.language
                /= model.shell.language
                || newModel.config.enableQueenRearing
                /= model.config.enableQueenRearing
                || newModel.config.enableTrutowiska
                /= model.config.enableTrutowiska
                || newModel.config.enablePasieczyskaTowarowe
                /= model.config.enablePasieczyskaTowarowe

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


updateModel : Msg -> Model -> ( Model, Cmd Msg )
updateModel msg model =
    let
        handlers =
            [ UpdatePublic.updatePublic
            , UpdateAuth.updateAuth
            , UpdateSettings.updateSettings
            , UpdateData.updateData
            , UpdateQueenRearing.updateQueenRearing
            , UpdateQueenRearingFilters.updateQueenRearingFilters
            , UpdateApiary.updateApiary
            , UpdateHive.updateHive
            , UpdateHiveActions.updateHiveActions
            , UpdateFeeding.updateFeeding
            , UpdateGroupActions.updateGroupActions
            , UpdateKorpus.updateKorpus
            , UpdateUlik.updateUlik
            , UpdateNotes.updateNotes
            , UpdateWeather.updateWeather
            , UpdateTrello.updateTrello
            , UpdateSystem.updateSystem
            , UpdateBreedingEvaluation.updateBreedingEvaluation
            , UpdateHarvest.updateHarvest
            , UpdateVarroa.updateVarroa
            , UpdatePollen.updatePollen
            ]

        tryHandlers handlersList =
            case handlersList of
                [] ->
                    Nothing

                handler :: rest ->
                    case handler msg model of
                        Just result ->
                            Just result

                        Nothing ->
                            tryHandlers rest
    in
    case tryHandlers handlers of
        Just result ->
            result

        Nothing ->
            ( model, Cmd.none )


subscriptions : Model -> Sub Msg
subscriptions _ =
    Sub.batch
        [ authStateChanged (\val -> AuthStateUpdated val)
        , accessDenied (\val -> AccessDeniedReceived val)
        , accessConfigError (\val -> AccessConfigErrorReceived val)
        , apiariesReceived (\val -> ApiariesDecoded (Result.mapError Decode.errorToString (Decode.decodeValue decodeApiaries val)))
        , hivesReceived (\val -> HivesDecoded (Result.mapError Decode.errorToString (Decode.decodeValue decodeHives val)))
        , ulikiReceived (\val -> UlikiDecoded (Result.mapError Decode.errorToString (Decode.decodeValue decodeUliki val)))
        , notesReceived (\val -> NotesDecoded (Result.mapError Decode.errorToString (Decode.decodeValue decodeNotesEnvelope val)))
        , varroaMeasurementsReceived (\val -> VarroaMeasurementsReceived (Result.mapError Decode.errorToString (Decode.decodeValue decodeVarroaMeasurementsPayload val)))
        , varroaTreatmentsReceived (\val -> VarroaTreatmentsReceived (Result.mapError Decode.errorToString (Decode.decodeValue decodeVarroaTreatmentsPayload val)))
        , varroaTreatmentSaved VarroaTreatmentSaved
        , stripsRemovedSaved StripsRemovedSaved
        , pollenCollectionSaved PollenCollectionSaved
        , pollenCollectionsReceived (\val -> PollenCollectionsReceived (Result.mapError Decode.errorToString (Decode.decodeValue decodePollenCollectionsPayload val)))
        , harvestCollectionsReceived (\val -> HarvestCollectionsReceived (Result.mapError Decode.errorToString (Decode.decodeValue decodeHarvestCollectionsPayload val)))
        , workFrameCutSaved WorkFrameCutSaved
        , breedingEvaluationSaved BreedingEvaluationSaved
        , breedingEvaluationNotesReceived
            (\val -> BreedingExportNotesReceived (Result.mapError Decode.errorToString (Decode.decodeValue Breeding.decodeExportPayload val)))
        , hiveSpecialNotesReceived (\val -> HiveSpecialNotesReceived (decodeHiveSpecialNotesPayload val))
        , hivesHasMore HivesHasMoreChanged
        , ulikiHasMore UlikiHasMoreChanged
        , notesHasMore NotesHasMoreChanged
        , speechRecognized SpeechResultReceived
        , speechRecognitionEnded (\_ -> SpeechRecognitionEnded)
        , operationError HandleError
        , groupActionResult GroupActionResult
        , accountDeletionResult (\value -> AccountDeletionFinished (decodeAccountDeletionResult value))
        , successMessageReceived SuccessMessageReceived
        , webNfcSupportReceived (\supported -> WebNfcSupportChanged supported)
        , nfcOperationReceived NfcOperationChanged
        , todayReceived CurrentDateReceived
        , currentEpochReceived CurrentEpochReceived
        , onlineStatusChanged OnlineStatusChanged
        , pendingWritesChanged PendingWritesChanged
        , swUpdateAvailable (\_ -> SwUpdateAvailable)
        , userSettingsReceived (\val -> UserSettingsReceived (Result.mapError Decode.errorToString (Decode.decodeValue decodeUserSettings val)))
        , queenRearingReceived (\val -> QueenRearingDataReceived (Result.mapError Decode.errorToString (Decode.decodeValue QR.dataDecoder val)))
        , korpusDropReceived KorpusDropReceived
        , orderDropReceived OrderDropReceived
        , hashChanged HashChanged
        , publicProfileReceived (\value -> PublicProfileReceived (decodePublicProfilePayload value))
        , ownerPublicProfileReceived (\value -> OwnerProfileReceived (decodePublicProfilePayload value))
        , publicDirectoryReceived (\value -> PublicDirectoryReceived (decodePublicDirectoryPayload value))
        , weatherReceived (\value -> WeatherReceived (WeatherTypes.decodeWeatherResponse value))
        , apiaryMapLocationsReceived (\value -> ApiaryMapLocationsReceived (decodeApiaryMapLocationsPayload value))
        , publicProfilePhotoReceived (\value -> PublicProfilePhotoProcessed (decodePublicProfilePhotoPayload value))
        , trelloBoardsReceived (\val -> TrelloBoardsReceived (decodeTrelloNamedItemsPayload "boards" val))
        , trelloListsReceived (\val -> TrelloListsReceived (decodeTrelloNamedItemsPayload "lists" val))
        , trelloExportCompleted (\val -> TrelloExportResult (decodeTrelloExportResultPayload val))
        ]





-- VIEW


type Page
    = LandingPage
    | AuthPendingPage
    | LoginPage
    | AccessDeniedPage
    | AccessConfigErrorPage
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
    if Route.fromUrl model.shell.url == Route.NotFound then
        NotFoundPage

    else
        case model.shell.authState of
            LoggedOut ->
                case model.shell.viewState of
                    PublicLandingView ->
                        LandingPage

                    PublicProfileView slug ->
                        PublicProfilePage slug

                    PublicDirectoryView ->
                        PublicDirectoryPage

                    AccessDeniedView ->
                        AccessDeniedPage

                    AccessConfigErrorView ->
                        AccessConfigErrorPage

                    LoginView ->
                        LoginPage

                    _ ->
                        if model.shell.authResolved then
                            LoginPage

                        else
                            AuthPendingPage

            LoggedIn _ ->
                case model.shell.viewState of
                    LoginView ->
                        ApiariesPage

                    AccessDeniedView ->
                        AccessDeniedPage

                    AccessConfigErrorView ->
                        AccessConfigErrorPage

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

        AuthPendingPage ->
            "BeeLog"

        LoginPage ->
            if english then
                "BeeLog – Sign in"

            else
                "BeeLog – Logowanie"

        AccessDeniedPage ->
            if english then
                "BeeLog – Access denied"

            else
                "BeeLog – Brak dostępu"

        AccessConfigErrorPage ->
            if english then
                "BeeLog – Access configuration error"

            else
                "BeeLog – Błąd konfiguracji dostępu"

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
    { title = titleForPage (model.shell.language == EN) (pageForModel model)
    , body = [ view model ]
    }


view : Model -> Html Msg
view model =
    let
        t =
            translationsFor model.shell.language

        user =
            case model.shell.authState of
                LoggedIn loggedUser ->
                    loggedUser

                LoggedOut ->
                    { uid = "", email = "" }

        pageView =
            case pageForModel model of
                LandingPage ->
                    Views.Landing.landingView (model.shell.language == EN) model.shell.darkMode

                AuthPendingPage ->
                    div
                        [ attribute "data-testid" "auth-loading-placeholder"
                        , attribute "aria-busy" "true"
                        , attribute "role" "status"
                        , class "flex min-h-[200px] items-center justify-center rounded-lg border border-slate-200 bg-white p-8 text-center text-slate-600 shadow-sm dark:border-slate-700 dark:bg-slate-900 dark:text-slate-300"
                        ]
                        [ p [ class "text-sm font-medium" ]
                            [ text
                                (if model.shell.language == EN then
                                    "Loading BeeLog..."

                                 else
                                    "Ładowanie BeeLog..."
                                )
                            ]
                        ]

                LoginPage ->
                    Views.Login.loginView t.common model

                AccessDeniedPage ->
                    accessDeniedView t.common model

                AccessConfigErrorPage ->
                    accessConfigErrorView t.common model

                PublicDirectoryPage ->
                    Views.PublicDirectory.publicDirectoryView model

                PublicProfilePage slug ->
                    Views.PublicProfile.publicProfileView model slug

                ApiariesPage ->
                    Views.ApiaryList.apiariesView t.apiaryList model

                MatingApiariesPage ->
                    Views.ApiaryList.apiariesView t.apiaryList model

                CommercialApiariesPage ->
                    Views.ApiaryList.apiariesView t.apiaryList model

                TodoPage ->
                    Views.Todo.todoView t.common model

                QueenRearingPage ->
                    Views.QueenRearing.queenRearingView t.common user model

                QueenRearingBatchPage ->
                    Views.QueenRearing.queenRearingView t.common user model

                QueenRearingResourcesPage ->
                    Views.QueenRearingResources.queenRearingResourcesView t.common model

                QueenResourceDetailPage ->
                    Views.QueenRearingResources.queenRearingResourcesView t.common model

                HiveListPage info ->
                    Views.PasieczyskoTowarowe.hiveListView t.commercialHives user info model

                HiveDetailPage info ->
                    Views.HiveDetail.hiveDetailView t.hiveDetail t.hiveActions user info model

                UlikListPage info ->
                    Views.Trutowisko.ulikListView t.matingApiary user info model

                UlikDetailPage info ->
                    Views.UlikDetail.ulikDetailView t.ulikDetail user info model

                SettingsPage ->
                    Views.Settings.settingsView t.settings user model

                PerformancePage ->
                    Views.Performance.performanceView t.common model

                NotFoundPage ->
                    notFoundView (model.shell.language == EN)
    in
    div [ style "padding" "20px", style "max-width" "800px", style "margin" "0 auto", style "background-color" (if model.shell.darkMode then "#121212" else "#f0fdf4"), style "color" (if model.shell.darkMode then "#e0e0e0" else "#333333"), style "min-height" "100vh", style "position" "relative" ]
        [ Views.Header.headerView t.common model
        , Views.Notifications.notificationsView t.common model
        , Html.main_ [ id "main-content" ] [ pageView ]
        , Views.Modals.modalsView t.modals model
        , Views.PrivacyPolicy.privacyPolicyView t.common model
        , Views.ConsentBanner.consentBannerView t.common model
        ]
