port module Main exposing (Flags, addKorpusAbove, addKorpusBelow, deleteKorpus, init, main, moveById, normalizeOrder, replaceVisibleItems, toggleKorpusEntrance, toggleKorpusExcluder, toggleKorpusFoil, toggleKorpusQueen, update)

import Browser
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
import PublicRoutes as PublicRoutes
import Types.Core exposing (..)
import Types.Decoders exposing (..)
import Types.Helpers exposing (..)
import Types.TrutowskZapotrzebowanie
import Types.QueenRearing as QR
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
import Ui.Components as Ui
import Todo.Rules as TodoRules
import Notes.Tags as NoteTags


type alias OrderDrop =
    { collection : OrderCollection
    , apiaryId : String
    , draggedId : String
    , targetId : String
    , after : Bool
    }


main : Program Flags Model Msg
main =
    Browser.element
        { init = init
        , update = update
        , view = view
        , subscriptions = subscriptions
        }



-- MODEL


type alias Flags =
    { darkMode : Bool
    , language : String
    , initialHash : String
    , initialPath : String
    , baseUrl : String
    , consentDecided : Bool
    , consentAnalytics : Bool
    }


init : Flags -> ( Model, Cmd Msg )
init flags =
    let
        hash =
            flags.initialHash

        path =
            PublicRoutes.normalizePath flags.initialPath

        initialPublicRoute =
            PublicRoutes.resolve path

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
      , viewState = Maybe.withDefault LoginView initialPublicRoute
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
      , showAccountDeletion = False
      , deletionPhrase = ""
      , deletionError = Nothing
      , deletionBusy = False
      , showNewApiaryModal = False
      , newApiaryName = ""
      , newApiaryType = "towarowe"
      , showEditApiaryModal = Nothing
      , editApiaryNameInput = ""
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
      }
    , Cmd.batch
        [ cmd
        , case initialPublicRoute of
            Just (PublicProfileView slug) ->
                jsLoadPublicProfile slug

            Just PublicDirectoryView ->
                Cmd.batch [ jsInitApiaryMap (), jsLoadPublicDirectory () ]

            _ ->
                Cmd.none
        ]
    )


isPublicView : ViewState -> Bool
isPublicView viewState =
    case viewState of
        PublicLandingView ->
            True

        PublicDirectoryView ->
            True

        PublicProfileView _ ->
            True

        _ ->
            False


savePublicProfile : Model -> Bool -> ( Model, Cmd Msg )
savePublicProfile model confirmedSlugChange =
    let
        oldSlug =
            model.publicProfile |> Maybe.map .slug |> Maybe.withDefault ""

        slug =
            String.trim model.publicProfileSlugInput

        error text =
            ( { model | publicProfileError = Just text, confirmPublicProfileSlugChange = False }, Cmd.none )

        english =
            model.language == EN
    in
    if oldSlug /= "" && oldSlug /= slug && not confirmedSlugChange then
        ( { model | confirmPublicProfileSlugChange = True, publicProfileError = Nothing }, Cmd.none )

    else if not (PublicProfile.validSlug slug) then
        error (if english then "Use 3–40 lowercase letters, numbers, or single hyphens. This address is reserved or invalid." else "Użyj 3–40 małych liter, cyfr lub pojedynczych myślników. Ten adres jest zarezerwowany albo nieprawidłowy.")

    else if model.publicProfilePublishedInput && String.trim model.publicProfileNameInput == "" then
        error (if english then "A display name is required to publish." else "Nazwa wyświetlana jest wymagana do publikacji.")

    else if String.length model.publicProfileDescriptionInput > 2000 then
        error (if english then "The description may contain at most 2,000 characters." else "Opis może mieć maksymalnie 2000 znaków.")

    else
        case model.authState of
            LoggedIn user ->
                ( { model | publicProfileLoading = True, publicProfileError = Nothing, confirmPublicProfileSlugChange = False }
                , jsSavePublicProfile
                    { uid = user.uid
                    , oldSlug = oldSlug
                    , slug = slug
                    , displayName = String.trim model.publicProfileNameInput
                    , descriptionMarkdown = model.publicProfileDescriptionInput
                    , photoDataUrl = if model.publicProfilePhotoChanged then model.publicProfilePhotoInput else model.publicProfile |> Maybe.map .photoDataUrl |> Maybe.withDefault ""
                    , addressText = String.trim model.publicProfileAddressInput
                    , phone = String.trim model.publicProfilePhoneInput
                    , published = model.publicProfilePublishedInput
                    }
                )

            LoggedOut ->
                error (if english then "Sign in to manage your public profile." else "Zaloguj się, aby zarządzać profilem publicznym.")


syncApiaryContents : Model -> List Apiary
syncApiaryContents model =
    case model.viewState of
        HiveListView info ->
            List.map
                (\apiary ->
                    if apiary.id == info.apiaryId then
                        { apiary | hives = model.hives }

                    else
                        apiary
                )
                model.apiaries

        HiveDetailView info ->
            List.map
                (\apiary ->
                    if apiary.id == info.apiaryId then
                        { apiary | hives = model.hives }

                    else
                        apiary
                )
                model.apiaries

        UlikListView info ->
            List.map
                (\apiary ->
                    if apiary.id == info.apiaryId then
                        { apiary | uliki = model.uliki }

                    else
                        apiary
                )
                model.apiaries

        UlikDetailView info ->
            List.map
                (\apiary ->
                    if apiary.id == info.apiaryId then
                        { apiary | uliki = model.uliki }

                    else
                        apiary
                )
                model.apiaries

        _ ->
            model.apiaries


refreshTodo : Model -> Model
refreshTodo model =
    let
        res =
            TodoRules.todoResult
                { apiaries = model.apiaries
                , hives = model.hives
                , notesByHive = model.notesByHive
                , uliki = model.uliki
                , currentDate = model.currentDate
                , currentEpoch = model.currentEpoch
                , queenRearingData = model.queenRearingData
                , language = model.language
                }
    in
    { model
        | todoItems = res.items
        , todoTotalCount = res.totalCount
        , todoUrgentCount = res.urgentCount
        , todoLoaded = True
    }


evaluateModelUliki : Model -> ( Model, Cmd Msg )
evaluateModelUliki model =
    if model.currentDate == "" then
        ( model, Cmd.none )

    else
        let
            resolveApiaryId u =
                if u.apiaryId /= "" then
                    u.apiaryId

                else
                    case model.viewState of
                        UlikListView info ->
                            info.apiaryId

                        UlikDetailView info ->
                            info.apiaryId

                        _ ->
                            ""

            results =
                List.map (\u -> evaluateUlikDateTransitions model.currentDate model.maxUlikHistoryLimit u) model.uliki

            anyChanged =
                List.any Tuple.second results

            evaluatedUliki =
                List.map Tuple.first results

            persistCmds =
                List.filterMap
                    (\( u, changed ) ->
                        let
                            aid =
                                resolveApiaryId u
                        in
                        if changed && aid /= "" then
                            Just (jsUpdateUlikFull { apiaryId = aid, ulikId = u.id, fields = encodeUlikFields u })

                        else
                            Nothing
                    )
                    results
        in
        if anyChanged then
            let
                nextModel =
                    { model | uliki = evaluatedUliki }

                updatedApiaries =
                    syncApiaryContents nextModel
            in
            ( { nextModel | apiaries = updatedApiaries }, Cmd.batch persistCmds )

        else
            ( model, Cmd.none )



-- PORTS (OUT)


openApiaryDeepLink : String -> Model -> ( Model, Cmd Msg )
openApiaryDeepLink apiaryId model =
    case List.filter (\apiary -> apiary.id == apiaryId) model.apiaries |> List.head of
        Just apiary ->
            ( { model
                | pendingDeepLink = Nothing
                , viewState = if apiary.apiaryType == "trutowisko" then UlikListView { apiaryId = apiary.id, apiaryName = apiary.name } else HiveListView { apiaryId = apiary.id, apiaryName = apiary.name }
                , errorMessage = Nothing
              }
            , if apiary.apiaryType == "trutowisko" then jsLoadUliki { apiaryId = apiary.id, deepLinkId = "" } else jsLoadHives { apiaryId = apiary.id, deepLinkId = "" }
            )

        Nothing ->
            ( { model | pendingDeepLink = Nothing, errorMessage = Just (if model.language == EN then "Apiary not found." else "Nie znaleziono pasieczyska.") }, Cmd.none )


port jsLogout : () -> Cmd msg


port jsDeleteAccount : String -> Cmd msg


port jsSaveConsent : { necessary : Bool, analytics : Bool } -> Cmd msg


port accountDeletionResult : (Value -> msg) -> Sub msg


port jsLoadApiaries : String -> Cmd msg


port jsLoadApiariesDetails : () -> Cmd msg


port jsSetActiveView : List String -> Cmd msg


port jsLoadMoreHives : { apiaryId : String } -> Cmd msg


port jsLoadMoreUliki : { apiaryId : String } -> Cmd msg


port jsLoadMoreNotes : { apiaryId : String, hiveId : String } -> Cmd msg


port jsCreateApiary : { name : String, apiaryType : String, uid : String } -> Cmd msg


port jsUpdateApiary : { apiaryId : String, name : String } -> Cmd msg




port jsWriteNfc : String -> Cmd msg


port jsDeleteApiary : { apiaryId : String } -> Cmd msg


port jsLoadHives : { apiaryId : String, deepLinkId : String } -> Cmd msg


port jsCreateHive : { apiaryId : String, name : String, hiveType : String, frameType : String, broodFrameType : String, broodFrameCount : Int, maxBroodFrames : Int, hasSuper : Bool, superFrameType : String, superCount : Int, superFrameCount : Int, maxSuperFrames : Int } -> Cmd msg


port jsUpdateHive : { apiaryId : String, hiveId : String, field : String, value : String } -> Cmd msg


port jsUpdateHiveFull : { apiaryId : String, hiveId : String, fields : Value } -> Cmd msg


port jsLoadUliki : { apiaryId : String, deepLinkId : String } -> Cmd msg


port jsCreateUlik : { apiaryId : String, name : String, hiveType : String } -> Cmd msg


port jsUpdateUlik : { apiaryId : String, ulikId : String, field : String, value : String } -> Cmd msg


port jsUpdateUlikFull : { apiaryId : String, ulikId : String, fields : Value } -> Cmd msg


port jsUpdateUlikName : { apiaryId : String, ulikId : String, newName : String } -> Cmd msg


port jsDeleteUlik : { apiaryId : String, ulikId : String } -> Cmd msg


port jsMoveUlik : { sourceApiaryId : String, targetApiaryId : String, ulikId : String } -> Cmd msg


port jsStartSpeechRecognition : () -> Cmd msg


port jsStopSpeechRecognition : () -> Cmd msg


port jsLoadNotes : { apiaryId : String, hiveId : String } -> Cmd msg


port jsSaveNote : { apiaryId : String, hiveId : String, text : String, authorId : String, authorEmail : String, tags : List String } -> Cmd msg


port jsUpdateNote : { apiaryId : String, hiveId : String, noteId : String, text : String, tags : List String } -> Cmd msg


port jsDeleteNote : { apiaryId : String, hiveId : String, noteId : String } -> Cmd msg


port jsCutWorkFrameSection : { apiaryId : String, hiveId : String, text : String, authorId : String, authorEmail : String, tags : List String, section : Int, cutDate : String } -> Cmd msg


port workFrameCutSaved : ({ apiaryId : String, hiveId : String, section : Int, cutDate : String } -> msg) -> Sub msg


port jsUpdateHiveName : { apiaryId : String, hiveId : String, newName : String } -> Cmd msg


port jsDeleteHive : { apiaryId : String, hiveId : String } -> Cmd msg


port jsCopyText : String -> Cmd msg


port jsCopyPublicProfileLink : String -> Cmd msg


encodeApiaryForOrder : Apiary -> Encode.Value
encodeApiaryForOrder apiary =
    Encode.object
        [ ( "id", Encode.string apiary.id )
        , ( "order", Encode.int apiary.order )
        ]


port jsSaveApiaryOrders : Value -> Cmd msg


port jsSaveHiveOrders : { apiaryId : String, hives : List Hive } -> Cmd msg


port jsSaveUlikOrders : { apiaryId : String, uliki : List UlikWeselny } -> Cmd msg


port jsLoadUserSettings : { uid : String, email : String } -> Cmd msg


port jsLoadOwnerPublicProfile : String -> Cmd msg


port jsLoadPublicProfile : String -> Cmd msg


port jsLoadPublicDirectory : () -> Cmd msg


port jsInitApiaryMap : () -> Cmd msg


port jsUpdateApiaryMap : List { slug : String, displayName : String, addressText : String, lat : Float, lng : Float } -> Cmd msg


port jsClearApiaryMap : () -> Cmd msg


port jsGeocodeApiaryAddresses : List { slug : String, displayName : String, addressText : String } -> Cmd msg


port jsSavePublicProfile : { uid : String, oldSlug : String, slug : String, displayName : String, descriptionMarkdown : String, photoDataUrl : String, addressText : String, phone : String, published : Bool } -> Cmd msg


port jsDeletePublicProfile : { uid : String, slug : String } -> Cmd msg


port jsNavigatePublicPath : String -> Cmd msg


port jsRenderPublicMarkdown : String -> Cmd msg




port jsSaveUserSettings : { uid : String, email : String, frameTypes : List String, ulikTypes : List String, breedLines : List String, darkMode : Bool, language : String, hatchingToMatingDays : Int, maxUlikHistoryLimit : Int, enableTrutowiska : Bool, enablePasieczyskaTowarowe : Bool, enableQueenRearing : Bool, defaultGraftCount : Int, starterDurationDays : Int, isolationDay : Int, emergenceDay : Int, trelloApiKey : String, trelloToken : String, trelloBoardUrl : String, trelloBoardId : String, trelloListId : String, trelloListStarterId : String, trelloListFinisherId : String, trelloListIncubatorId : String, trelloListCompletedId : String } -> Cmd msg


port jsFetchTrelloBoards : { apiKey : String, token : String } -> Cmd msg


port jsFetchTrelloLists : { apiKey : String, token : String, boardId : String } -> Cmd msg


port jsExportBatchToTrello : { uid : String, apiKey : String, token : String, boardId : String, existingCardId : Maybe String, payload : Value } -> Cmd msg


port jsLoadQueenRearing : String -> Cmd msg


port jsDownloadCsv : { fileName : String, content : String } -> Cmd msg


port jsCreateQueenResource : { uid : String, kind : String, fields : Value } -> Cmd msg


port jsUpdateQueenResource : { uid : String, kind : String, id : String, fields : Value } -> Cmd msg


port jsDeleteQueenResource : { uid : String, kind : String, id : String } -> Cmd msg


port jsCreatePlannedRearingBatch : { uid : String, year : String, fields : Value } -> Cmd msg


port jsStartRearingBatch : { uid : String, batchId : String, starterId : String, breederQueenId : String, breedingFrameId : String, graftCount : Int, graftedAt : String, timeZone : String, starterDurationDays : Int, isolationDay : Int, emergenceDay : Int, schedule : Value } -> Cmd msg


port jsAssignRearingBatchResources : { uid : String, batchId : String, starterId : String, finisherId : String, breedingFrameId : String, graftedAt : String, schedule : Value } -> Cmd msg


port hashChanged : (String -> msg) -> Sub msg


port pathChanged : (String -> msg) -> Sub msg


port publicProfileReceived : (Value -> msg) -> Sub msg


port ownerPublicProfileReceived : (Value -> msg) -> Sub msg


port publicDirectoryReceived : (Value -> msg) -> Sub msg


port apiaryMapLocationsReceived : (Value -> msg) -> Sub msg


port publicProfilePhotoReceived : (Value -> msg) -> Sub msg


port webNfcSupportReceived : (Bool -> msg) -> Sub msg


port nfcOperationReceived : (String -> msg) -> Sub msg


port jsTransitionRearingBatch : { uid : String, batchId : String, action : String, colonyId : String, count : Int, incubatorBar : String } -> Cmd msg


port jsDeleteRearingBatch : { uid : String, batchId : String } -> Cmd msg


port jsCombineBatches : { uid : String, sourceBatchId : String, targetBatchId : String, newGraftCount : Int, newAcceptedCount : Int, newCombinedFrom : List QR.CombineRef, newCombinedInto : QR.CombineRef } -> Cmd msg


port jsUpdateBatchNotes : { uid : String, batchId : String, notes : String } -> Cmd msg


port jsTrackAnalyticsEvent : { eventName : String, params : Value } -> Cmd msg


port jsSetAnalyticsUserProperties : { appLanguage : String, usesQueenRearing : String, usesMatingHives : String, usesCommercialHives : String } -> Cmd msg



-- PORTS (IN)


port authStateChanged : ({ uid : String, email : String } -> msg) -> Sub msg


port apiariesReceived : (Value -> msg) -> Sub msg


port hivesReceived : (Value -> msg) -> Sub msg


port ulikiReceived : (Value -> msg) -> Sub msg


port notesReceived : (Value -> msg) -> Sub msg


port hivesHasMore : (Bool -> msg) -> Sub msg


port ulikiHasMore : (Bool -> msg) -> Sub msg


port notesHasMore : (Bool -> msg) -> Sub msg


port speechRecognized : (String -> msg) -> Sub msg


port speechRecognitionEnded : (() -> msg) -> Sub msg


port operationError : (String -> msg) -> Sub msg


port successMessageReceived : (String -> msg) -> Sub msg


port todayReceived : (String -> msg) -> Sub msg


port currentEpochReceived : (Int -> msg) -> Sub msg


port userSettingsReceived : (Value -> msg) -> Sub msg


port queenRearingReceived : (Value -> msg) -> Sub msg


port korpusDropReceived : (Value -> msg) -> Sub msg


port orderDropReceived : (Value -> msg) -> Sub msg


port trelloBoardsReceived : (Value -> msg) -> Sub msg


port trelloListsReceived : (Value -> msg) -> Sub msg


port trelloExportCompleted : (Value -> msg) -> Sub msg



-- MESSAGES
-- HELPER


saveSettings : User -> Model -> Cmd Msg
saveSettings user model =
    jsSaveUserSettings
        { uid = user.uid
        , email = user.email
        , frameTypes = model.frameTypes
        , ulikTypes = model.ulikTypes
        , breedLines = model.breedLines
        , darkMode = model.darkMode
        , language = languageToString model.language
        , hatchingToMatingDays = model.hatchingToMatingDays
        , maxUlikHistoryLimit = model.maxUlikHistoryLimit
        , enableTrutowiska = model.enableTrutowiska
        , enablePasieczyskaTowarowe = model.enablePasieczyskaTowarowe
        , enableQueenRearing = model.enableQueenRearing
        , defaultGraftCount = model.defaultGraftCount
        , starterDurationDays = model.starterDurationDays
        , isolationDay = model.isolationDay
        , emergenceDay = model.emergenceDay
        , trelloApiKey = model.trelloApiKey
        , trelloToken = model.trelloToken
        , trelloBoardUrl = model.trelloBoardUrl
        , trelloBoardId = model.trelloBoardId
        , trelloListId = model.trelloListId
        , trelloListStarterId = model.trelloListStarterId
        , trelloListFinisherId = model.trelloListFinisherId
        , trelloListIncubatorId = model.trelloListIncubatorId
        , trelloListCompletedId = model.trelloListCompletedId
        }


queenFormValue : String -> Model -> String
queenFormValue key model =
    Dict.get key model.queenRearingForm |> Maybe.withDefault ""


clearQueenResourceForm : String -> Dict.Dict String String -> Dict.Dict String String
clearQueenResourceForm kind form =
    List.foldl (\key -> Dict.remove (kind ++ "." ++ key)) form [ "name", "hiveNumber", "breedLine", "markingColor", "markingCode", "number", "larvaeCount", "nfcTagId" ]


queenResourceFields : String -> Bool -> Model -> Value
queenResourceFields kind isEditing model =
    let
        field key =
            Encode.string (queenFormValue (kind ++ "." ++ key) model)

        hiveNumber =
            queenFormValue (kind ++ ".hiveNumber") model |> String.toInt |> Maybe.withDefault 0

        larvaeCount =
            queenFormValue (kind ++ ".larvaeCount") model |> String.toInt |> Maybe.withDefault 0

        identifying =
            [ ( "hiveNumber", Encode.int hiveNumber ) ]

        breedParts =
            String.words (queenFormValue (kind ++ ".breedLine") model)

        breed =
            List.head breedParts |> Maybe.withDefault (queenFormValue (kind ++ ".breed") model)

        line =
            String.join " " (List.drop 1 breedParts)
                |> (\selected ->
                        if selected == "" then
                            queenFormValue (kind ++ ".line") model

                        else
                            selected
                   )
    in
    if kind == "breedingFrames" then
        Encode.object
            [ ( "number", Encode.string (String.trim (queenFormValue (kind ++ ".number") model)) )
            , ( "larvaeCount", Encode.int larvaeCount )
            , ( "nfcTagId", Encode.string (String.trim (queenFormValue (kind ++ ".nfcTagId") model)) )
            ]

    else if kind == "breederQueens" then
        Encode.object
            (identifying
                ++ [ ( "breed", Encode.string breed )
                   , ( "line", Encode.string line )
                   , ( "markingColor", field "markingColor" )
                   , ( "markingCode", field "markingCode" )
                   ]
                ++ (if isEditing then
                        []

                    else
                        [ ( "active", Encode.bool True ) ]
                   )
            )

    else if isEditing then
        Encode.object (identifying ++ [ ( "name", field "name" ) ])

    else
        Encode.object
            (identifying
                ++ [ ( "name", field "name" ) ]
                ++ [ ( "availability", Encode.string "PUSTY" )
                   , ( "completedSeries", Encode.int 0 )
                   , ( "activeBatchId", Encode.null )
                   ]
            )



-- UPDATE


viewSectionInfo : ViewState -> Maybe { section : String, screenName : String }
viewSectionInfo vs =
    case vs of
        QueenRearingView ->
            Just { section = "queen_rearing", screenName = "queen_rearing" }

        QueenRearingBatchView _ ->
            Just { section = "queen_rearing", screenName = "queen_rearing_batch_detail" }

        QueenRearingResourcesView ->
            Just { section = "queen_rearing", screenName = "queen_rearing_resources" }

        QueenResourceDetailView _ ->
            Just { section = "queen_rearing", screenName = "queen_rearing_resource_detail" }

        MatingApiariesView ->
            Just { section = "mating_hives", screenName = "mating_apiaries" }

        UlikListView _ ->
            Just { section = "mating_hives", screenName = "mating_hive_list" }

        UlikDetailView _ ->
            Just { section = "mating_hives", screenName = "mating_hive_detail" }

        CommercialApiariesView ->
            Just { section = "commercial_hives", screenName = "commercial_apiaries" }

        HiveListView _ ->
            Just { section = "commercial_hives", screenName = "commercial_hive_list" }

        HiveDetailView _ ->
            Just { section = "commercial_hives", screenName = "commercial_hive_detail" }

        SettingsView ->
            Just { section = "settings", screenName = "settings" }

        PerformanceView ->
            Nothing

        TodoView ->
            Just { section = "todo", screenName = "todo" }

        PublicProfileView _ ->
            Nothing

        PublicDirectoryView ->
            Nothing

        PublicLandingView ->
            Nothing


        ApiariesView ->
            Just { section = "commercial_hives", screenName = "apiaries" }

        LoginView ->
            Nothing


trackSectionViewCmd : String -> String -> Cmd Msg
trackSectionViewCmd section screenName =
    jsTrackAnalyticsEvent
        { eventName = "app_section_view"
        , params =
            Encode.object
                [ ( "section", Encode.string section )
                , ( "screen_name", Encode.string screenName )
                ]
        }


trackFeatureUsedCmd : String -> String -> Cmd Msg
trackFeatureUsedCmd section action =
    jsTrackAnalyticsEvent
        { eventName = "feature_used"
        , params =
            Encode.object
                [ ( "section", Encode.string section )
                , ( "action", Encode.string action )
                ]
        }


analyticsUserPropertiesCmd : Model -> Cmd Msg
analyticsUserPropertiesCmd m =
    let
        boolStr b =
            if b then
                "true"

            else
                "false"

        langStr =
            case m.language of
                EN ->
                    "en"

                PL ->
                    "pl"
    in
    jsSetAnalyticsUserProperties
        { appLanguage = langStr
        , usesQueenRearing = boolStr m.enableQueenRearing
        , usesMatingHives = boolStr m.enableTrutowiska
        , usesCommercialHives = boolStr m.enablePasieczyskaTowarowe
        }


maxNavigationHistory : Int
maxNavigationHistory =
    20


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
                        ]

                UlikListView { apiaryId } ->
                    Cmd.batch
                        [ jsSetActiveView [ "uliki:" ++ apiaryId ]
                        , jsLoadUliki { apiaryId = apiaryId, deepLinkId = "" }
                        ]

                HiveDetailView { apiaryId, hiveId } ->
                    Cmd.batch
                        [ jsSetActiveView [ "notes:" ++ hiveId ]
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
                        , jsLoadApiaries user.uid
                        ]

                LoggedOut ->
                    jsSetActiveView []


        nextHives =
            case state of
                HiveDetailView { apiaryId, hiveId } ->
                    if List.any (\h -> h.id == hiveId) model.hives then
                        model.hives

                    else
                        model.apiaries
                            |> List.filter (\a -> a.id == apiaryId)
                            |> List.head
                            |> Maybe.map .hives
                            |> Maybe.withDefault model.hives

                _ ->
                    model.hives

        nextUliki =
            case state of
                UlikDetailView { apiaryId, ulikId } ->
                    if List.any (\u -> u.id == ulikId) model.uliki then
                        model.uliki

                    else
                        model.apiaries
                            |> List.filter (\a -> a.id == apiaryId)
                            |> List.head
                            |> Maybe.map .uliki
                            |> Maybe.withDefault model.uliki

                _ ->
                    model.uliki

        baseModel =
            { model
                | apiaries = syncApiaryContents model
                , hives = nextHives
                , uliki = nextUliki
                , viewState = state
                , expandedHiveSections = []
                , noteTagFilter = Nothing
                , noteTagPickerNoteId = Nothing
                , workFrameCutDate = ""
                , workFrameSelectedSection = 0
                , workFrameError = Nothing
                , workFrameSaving = False
                , apiaryFilter = nextFilter
                , newApiaryType = nextFilter
                , ulikFilter = "all"
                , ulikActionRequiredOnly = False
                , menuExpanded = False
                , previousPrimaryView =
                    if state == SettingsView then
                        Just model.viewState

                    else
                        Nothing
                , viewHistory = nextHistory
            }
    in
    case state of
        TodoView ->
            ( refreshTodo baseModel
            , cmds
            )

        _ ->
            ( baseModel, cmds )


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


updateModel : Msg -> Model -> ( Model, Cmd Msg )
updateModel msg model =
    case msg of
        PathChanged rawPath ->
            let
                path =
                    PublicRoutes.normalizePath rawPath
            in
            case PublicRoutes.resolve path of
                Just PublicDirectoryView ->
                    ( { model
                        | viewState = PublicDirectoryView
                        , publicDirectoryLoading = True
                        , publicDirectoryError = Nothing
                        , publicDirectoryMapLocations = []
                        , publicDirectoryMapPending = 0
                        , publicDirectoryMapFailed = 0
                      }
                    , jsLoadPublicDirectory ()
                    )

                Just (PublicProfileView slug) ->
                    ( { model | viewState = PublicProfileView slug, publicProfileLoading = True, publicProfileError = Nothing }
                    , Cmd.batch [ jsClearApiaryMap (), jsLoadPublicProfile slug ]
                    )

                Just PublicLandingView ->
                    ( { model | viewState = PublicLandingView }, jsClearApiaryMap () )

                Just LoginView ->
                    ( { model | viewState = LoginView }, jsClearApiaryMap () )

                Just _ ->
                    ( { model | viewState = PublicLandingView }, jsClearApiaryMap () )

                Nothing ->
                    ( { model | viewState = PublicLandingView }, jsClearApiaryMap () )

        NavigatePublicPath path ->
            ( model, jsNavigatePublicPath path )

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
            , Cmd.batch [ jsLogout (), jsNavigatePublicPath "/login" ]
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
                    , viewState = ApiariesView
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
                        apiariesWithGeneratedLinks =
                            List.map (\apiary -> { apiary | nfcLink = model.baseUrl ++ "#apiary/" ++ apiary.id }) list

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
            applyNavigation RecordView state model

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
                period = periodFromString model.performancePeriod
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
            ( { model | showEditApiaryModal = Just apiary, editApiaryNameInput = apiary.name }, Cmd.none )

        CloseEditApiaryModal ->
            ( { model | showEditApiaryModal = Nothing }, Cmd.none )

        UpdateEditApiaryNameInput name ->
            ( { model | editApiaryNameInput = name }, Cmd.none )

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
                    ( { model
                        | showEditApiaryModal = Nothing
                        , errorMessage = Nothing
                        , successMessage = Nothing
                      }
                    , jsUpdateApiary { apiaryId = apiary.id, name = model.editApiaryNameInput }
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
                        updatedApiaries =
                            syncApiaryContents { model | hives = list }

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
                                    ( { model | hives = list, apiaries = updatedApiaries, pendingDeepLink = Nothing, noteTagFilter = Nothing, noteTagPickerNoteId = Nothing, viewState = HiveDetailView { apiaryId = actualApiaryId, hiveId = hiveId, hiveName = hiveName } }
                                    , jsLoadNotes { apiaryId = actualApiaryId, hiveId = hiveId }
                                    )

                                _ ->
                                    ( { model | hives = list, apiaries = updatedApiaries }, Cmd.none )
                    in
                    ( refreshTodo updatedModel, extraCmd )

                Err err ->
                    ( { model | errorMessage = Just ("Błąd dekodowania uli: " ++ err) }, Cmd.none )

        UlikiDecoded result ->
            case result of
                Ok list ->
                    let
                        updatedApiaries =
                            syncApiaryContents { model | uliki = list }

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
                                    ( { model | uliki = list, apiaries = updatedApiaries, pendingDeepLink = Nothing, viewState = UlikDetailView { apiaryId = actualApiaryId, ulikId = ulikId, ulikName = ulikName } }
                                    , Cmd.none
                                    )

                                _ ->
                                    ( { model | uliki = list, apiaries = updatedApiaries }, Cmd.none )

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
            in
            ( { model | hives = updatedHives }, jsUpdateHive { apiaryId = apiaryId, hiveId = hiveId, field = field, value = value } )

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
            in
            ( { model | uliki = updatedUliki }, Cmd.batch (trackFeatureUsedCmd "mating_hives" "update_queen_status" :: cmds) )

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
                ( { model | uliki = updatedUliki, ulikIntroDateError = Nothing }, Cmd.batch cmds )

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
                    ( { model | uliki = updatedUliki, activeUlikModal = Nothing }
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
                    ( { model | uliki = updatedUliki }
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
                    ( refreshTodo { model | notes = loaded.notes, notesByHive = Dict.insert loaded.hiveId loaded.notes model.notesByHive }, Cmd.none )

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
                            ( { model | notes = updatedNotes, notesByHive = Dict.insert hiveId updatedNotes model.notesByHive }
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
                        ( { model | notes = updatedNotes, notesByHive = Dict.insert hiveId updatedNotes model.notesByHive }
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
            ( { model | hives = updatedHives }, jsUpdateHive { apiaryId = apiaryId, hiveId = hiveId, field = "pollenTrap", value = trap } )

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
            ( { model
                | nfcOperation = ""
                , workFrameSaving = False
                , errorMessage = Just
                    (if err == "Enter a valid graft date." && model.language == PL then
                        "Wprowadź prawidłową datę przekładania larw."

                     else if String.startsWith "Invalid document reference. Document references must have an even number of segments" err && model.language == PL then
                        "Nieprawidłowe odwołanie do dokumentu. Ścieżka dokumentu musi zawierać parzystą liczbę segmentów."

                     else
                        err
                    )
              }
            , Cmd.none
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
        , workFrameCutSaved WorkFrameCutSaved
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
        , pathChanged PathChanged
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


view : Model -> Html Msg
view model =
    let
        t =
            translationsFor model.language

        bgColor =
            if model.darkMode then
                "#121212"

            else
                "#f0fdf4"

        textColor =
            if model.darkMode then
                "#e0e0e0"

            else
                "#333333"
    in
    div [ style "padding" "20px", style "max-width" "800px", style "margin" "0 auto", style "background-color" bgColor, style "color" textColor, style "min-height" "100vh", style "position" "relative" ]
        [ headerView t model
        , notificationsView t model
        , case model.authState of
            LoggedOut ->
                case model.viewState of
                    PublicLandingView ->
                        landingView (model.language == EN) model.darkMode

                    PublicProfileView slug ->
                        publicProfileView model slug

                    PublicDirectoryView ->
                        publicDirectoryView model

                    _ ->
                        loginView t model

            LoggedIn user ->
                case model.viewState of
                    LoginView ->
                        apiariesView t model

                    PublicLandingView ->
                        apiariesView t model

                    ApiariesView ->
                        apiariesView t model

                    MatingApiariesView ->
                        apiariesView t model

                    CommercialApiariesView ->
                        apiariesView t model

                    TodoView ->
                        todoView t model

                    QueenRearingView ->
                        queenRearingView t user model

                    QueenRearingBatchView _ ->
                        queenRearingView t user model

                    QueenRearingResourcesView ->
                        queenRearingResourcesView t model

                    QueenResourceDetailView info ->
                        queenRearingResourcesView t model

                    HiveListView info ->
                        hiveListView t user info model

                    HiveDetailView info ->
                        hiveDetailView t user info model

                    UlikListView info ->
                        ulikListView t user info model

                    UlikDetailView info ->
                        ulikDetailView t user info model

                    SettingsView ->
                        settingsView t user model

                    PublicProfileView slug ->
                        publicProfileView model slug

                    PublicDirectoryView ->
                        publicDirectoryView model

                    PerformanceView ->
                        performanceView t model

        , modalsView t model
        , privacyPolicyView t model
        , consentBannerView t model
        ]


publicProfileView : Model -> String -> Html Msg
publicProfileView model slug =
    let
        english = model.language == EN

        linkToDirectory =
            a [ href "/nasze-pasieki", attribute "data-public-path" "/nasze-pasieki", class "text-blue-700 underline dark:text-blue-300" ]
                [ text (if english then "Browse apiaries" else "Zobacz katalog pasiek") ]

        missing =
            div [ class "rounded-xl border border-slate-300 bg-white p-6 text-center dark:border-slate-700 dark:bg-slate-900", attribute "data-testid" "public-profile-not-found" ]
                [ h1 [ class "text-2xl font-bold" ] [ text (if english then "Profile not found" else "Nie znaleziono profilu") ]
                , p [] [ text (if english then "This profile is unavailable or has not been published." else "Ten profil jest niedostępny lub nie został opublikowany.") ]
                , linkToDirectory
                ]
    in
    div [ class "mx-auto flex max-w-3xl flex-col gap-5 py-5", attribute "data-testid" "public-profile-page" ]
        [ a [ href "/nasze-pasieki", attribute "data-public-path" "/nasze-pasieki", class "text-sm text-blue-700 underline dark:text-blue-300" ] [ text (if english then "Our apiaries" else "Nasze pasieki") ]
        , if model.publicProfileLoading then
            p [ attribute "role" "status", attribute "aria-live" "polite" ] [ text (if english then "Loading profile…" else "Ładowanie profilu…") ]
          else
            case model.publicProfileError of
                Just error ->
                    div [ attribute "role" "alert", class "rounded-lg bg-red-50 p-4 text-red-800 dark:bg-red-950 dark:text-red-200" ]
                        [ p [] [ text error ]
                        , button [ class "min-h-11 rounded-md border px-4 py-2", onClick (PathChanged ("/" ++ slug)) ] [ text (if english then "Retry" else "Ponów") ]
                        ]

                Nothing ->
                    case model.publicProfile of
                        Just profile ->
                            article [ class "overflow-hidden rounded-xl border border-slate-200 bg-white shadow-sm dark:border-slate-700 dark:bg-slate-900" ]
                                [ if profile.photoDataUrl /= "" then
                                    img [ src profile.photoDataUrl, alt (if english then "Photo of " ++ profile.displayName else "Zdjęcie: " ++ profile.displayName), class "max-h-96 w-full object-cover" ] []
                                  else text ""
                                , div [ class "flex flex-col gap-4 p-5 sm:p-8" ]
                                    [ h1 [ class "text-3xl font-bold" ] [ text profile.displayName ]
                                    , if profile.addressText /= "" then p [ class "m-0" ] [ text profile.addressText ] else text ""
                                    , if profile.phone /= "" then p [ class "m-0" ] [ a [ href ("tel:" ++ profile.phone), class "min-h-11 inline-flex items-center text-blue-700 underline dark:text-blue-300" ] [ text profile.phone ] ] else text ""
                                    , Html.node "div" [ class "public-profile-markdown leading-7", property "innerHTML" (Encode.string model.publicProfileMarkdownHtml) ] []
                                    , linkToDirectory
                                    ]
                                ]

                        Nothing ->
                            missing
        ]


publicDirectoryView : Model -> Html Msg
publicDirectoryView model =
    let
        english = model.language == EN

        excerpt description =
            let
                plain = description |> String.replace "#" "" |> String.replace "*" "" |> String.replace "`" ""
            in
            if String.length plain > 180 then String.left 180 plain ++ "…" else plain

        profileCard profile =
            a [ href ("/" ++ profile.slug), attribute "data-public-path" ("/" ++ profile.slug), class "flex min-h-28 gap-4 rounded-lg border border-slate-200 bg-white p-4 text-inherit no-underline shadow-sm hover:border-blue-400 dark:border-slate-700 dark:bg-slate-900", attribute "data-testid" "public-directory-card" ]
                [ if profile.photoDataUrl /= "" then img [ src profile.photoDataUrl, alt "", class "size-20 shrink-0 rounded-lg object-cover" ] [] else text ""
                , div [ class "min-w-0" ]
                    [ h2 [ class "mb-1 mt-0 text-lg font-semibold text-slate-900 dark:text-slate-100" ] [ text profile.displayName ]
                    , p [ class "my-1 text-sm text-slate-700 dark:text-slate-300" ] [ text (excerpt profile.descriptionMarkdown) ]
                    , if profile.addressText /= "" then p [ class "my-1 text-sm text-slate-600 dark:text-slate-400" ] [ text profile.addressText ] else text ""
                    ]
                ]

        loadingContent =
            p [ attribute "role" "status", attribute "aria-live" "polite" ] [ text (if english then "Loading apiaries…" else "Ładowanie pasiek…") ]

        errorContent error =
            div [ attribute "role" "alert" ] [ p [] [ text error ], button [ class "min-h-11 rounded-md border px-4 py-2", onClick (PathChanged "/nasze-pasieki") ] [ text (if english then "Retry" else "Ponów") ] ]

        emptyContent =
            p [ class "rounded-lg bg-slate-100 p-6 text-center dark:bg-slate-800", attribute "data-testid" "public-directory-empty" ] [ text (if english then "No published apiary profiles yet. Please check back later." else "Nie ma jeszcze opublikowanych profili. Zajrzyj ponownie później.") ]

        directoryList =
            div [ class "grid gap-3 lg:grid-cols-2", attribute "data-testid" "public-directory-list" ] (List.map profileCard model.publicDirectory)

        mapTotal =
            List.length model.publicDirectoryMapLocations + model.publicDirectoryMapPending + model.publicDirectoryMapFailed

        mapPanel =
            div [ class "flex flex-col gap-2", attribute "data-testid" "public-directory-map-panel" ]
                [ h2 [ class "m-0 text-xl font-semibold" ] [ text (if english then "Apiaries on the map" else "Pasieki na mapie") ]
                , div
                    [ id "public-directory-map"
                    , attribute "role" "region"
                    , attribute "aria-label" (if english then "Map of apiary locations" else "Mapa lokalizacji pasiek")
                    , tabindex 0
                    , attribute "data-testid" "public-directory-map"
                    ]
                    []
                , p [ class "m-0 text-sm text-slate-700 dark:text-slate-300", attribute "aria-live" "polite", attribute "data-testid" "public-directory-map-status" ]
                    [ text (ApiaryMap.statusText { english = english, total = mapTotal, located = List.length model.publicDirectoryMapLocations, pending = model.publicDirectoryMapPending, failed = model.publicDirectoryMapFailed }) ]
                , p [ class "m-0 text-xs text-slate-500 dark:text-slate-400", attribute "data-testid" "public-directory-map-geocoding-note" ]
                    [ text (if english then "Addresses are geocoded with OpenStreetMap/Nominatim and cached in your browser." else "Adresy są geokodowane przez OpenStreetMap/Nominatim i zapisywane w pamięci przeglądarki.") ]
                , p [ class "m-0 text-xs text-slate-500 dark:text-slate-400" ]
                    [ text (if english then "Map data: " else "Dane mapy: ")
                    , a [ href "https://www.openstreetmap.org/copyright", target "_blank", rel "noopener noreferrer", class "underline", attribute "data-testid" "public-directory-map-attribution" ] [ text "© OpenStreetMap contributors" ]
                    ]
                ]

        loadedContent =
            div [ class "flex flex-col gap-5" ]
                [ mapPanel
                , if List.isEmpty model.publicDirectory then emptyContent else directoryList
                ]
    in
    div [ class "mx-auto flex max-w-5xl flex-col gap-5 py-5", attribute "data-testid" "public-directory-page" ]
        [ h1 [ class "text-3xl font-bold" ] [ text (if english then "Our apiaries" else "Nasze pasieki") ]
        , p [ class "m-0" ] [ text (if english then "Discover published beekeeper profiles." else "Poznaj opublikowane profile pszczelarzy.") ]
        , if model.publicDirectoryLoading then
            loadingContent

          else
            case model.publicDirectoryError of
                Just error ->
                    errorContent error

                Nothing ->
                    loadedContent
        ]


publicHeaderView : Translations -> Model -> Html Msg
publicHeaderView t model =
    let
        english = model.language == EN

        isLoginPage =
            model.viewState == LoginView

        isPublicProfile =
            case model.viewState of
                PublicProfileView _ ->
                    True

                _ ->
                    False

        activeTab =
            case model.viewState of
                PublicLandingView ->
                    "about"

                PublicDirectoryView ->
                    "directory"

                PublicProfileView _ ->
                    "directory"

                _ ->
                    "about"

        tabClass active =
            if active then
                "font-semibold underline decoration-2 underline-offset-2"

            else
                "font-normal"

        brandColor =
            if model.darkMode then
                "#ffffff"

            else
                "#2c3e50"

        tabColor =
            if model.darkMode then
                "#e0e0e0"

            else
                "#333333"

        activeTabColor =
            if model.darkMode then
                "#86efac"

            else
                "#15803d"

        loginButtonBg =
            if model.darkMode then
                "#15803d"

            else
                "#166534"

        loginButtonHover =
            if model.darkMode then
                "#16a34a"

            else
                "#14532d"
    in
    div [ style "display" "flex", style "align-items" "center", style "justify-content" "space-between", style "gap" "16px", style "flex-wrap" "wrap", style "min-height" "48px", style "padding-bottom" "10px", style "margin-bottom" "20px", style "border-bottom" "1px solid #ddd", class "dark:border-slate-700" ]
        [ a [ href "/", attribute "data-public-path" "/", style "text-decoration" "none", style "color" brandColor, style "font-size" "1.5rem", style "font-weight" "700" ] [ text "BeeLog 🐝" ]
        , if isLoginPage then
            a [ href "/", attribute "data-public-path" "/", class "text-sm underline", style "color" activeTabColor ] [ text (if english then "Back to landing" else "Powrót na stronę startową") ]

          else
            nav [ attribute "aria-label" (if english then "Public navigation" else "Nawigacja publiczna"), style "display" "flex", style "gap" "24px", style "flex-wrap" "wrap", style "flex" "1", style "justify-content" "center" ]
                [ a [ href "/", attribute "data-public-path" "/", class (tabClass (activeTab == "about")), style "color" (if activeTab == "about" then activeTabColor else tabColor), style "text-decoration" "none", attribute "aria-current" (if activeTab == "about" then "page" else "false") ] [ text (if english then "About" else "O projekcie") ]
                , a [ href "/nasze-pasieki", attribute "data-public-path" "/nasze-pasieki", class (tabClass (activeTab == "directory")), style "color" (if activeTab == "directory" then activeTabColor else tabColor), style "text-decoration" "none", attribute "aria-current" (if activeTab == "directory" then "page" else "false") ] [ text (if english then "Our apiaries" else "Nasze pasieki") ]
                ]
        , if isLoginPage then
            text ""

          else
            a [ href "/login", attribute "data-public-path" "/login", style "display" "inline-flex", style "align-items" "center", style "justify-content" "center", style "min-height" "44px", style "min-width" "44px", style "padding" "0 16px", style "border-radius" "6px", style "font-weight" "600", style "font-size" "0.875rem", style "text-decoration" "none", style "color" "#ffffff", style "background-color" loginButtonBg, style "white-space" "nowrap", attribute "data-testid" "public-login-button" ] [ text (if english then "Sign in" else "Zaloguj się") ]
        ]


headerView : Translations -> Model -> Html Msg
headerView t model =
    let
        menuItem emoji label action =
            button
                [ class "ui-btn-menu-item"
                , onClick action
                ]
                [ text (emoji ++ label) ]

        topRow attrs children =
            div ([ style "display" "flex", style "align-items" "center", style "gap" "12px" ] ++ attrs) children
    in
    div [ style "display" "flex", style "justify-content" "space-between", style "align-items" "center", style "border-bottom" "1px solid #ddd", style "padding-bottom" "10px", style "margin-bottom" "20px" ]
        [ case model.authState of
            LoggedIn user ->
                topRow []
                    [ div [ style "position" "relative" ]
                        [ Ui.compactButton Ui.Neutral
                            [ onClick ToggleMainMenu
                            , attribute "aria-label" t.menu
                            , attribute "aria-expanded"
                                (if model.menuExpanded then
                                    "true"

                                 else
                                    "false"
                                )
                            , attribute "aria-controls" "main-navigation"
                            , attribute "data-testid" "main-menu-toggle"
                            , style "font-size" "20px"
                            ]
                            [ text (t.localize "☰") ]
                        , if model.menuExpanded then
                            nav
                                [ id "main-navigation"
                                , attribute "aria-label" t.mainNavigation
                                , style "position" "absolute"
                                , style "left" "0"
                                , style "top" "44px"
                                , style "z-index" "5"
                                , style "min-width" "220px"
                                , style "padding" "8px"
                                , style "background"
                                    (if model.darkMode then
                                        "#2d2d2d"

                                     else
                                        "white"
                                    )
                                , style "box-shadow" "0 2px 8px #0004"
                                , style "border-radius" "6px"
                                ]
                                [ if model.enableQueenRearing then
                                    menuItem "👑 " t.queenRearing (NavigateTo QueenRearingView)

                                  else
                                    text (t.localize "")
                                , if model.enableTrutowiska then
                                    menuItem "🐝 " t.matingApiaries (NavigateTo MatingApiariesView)

                                  else
                                    text (t.localize "")
                                , if model.enablePasieczyskaTowarowe then
                                    menuItem "🏢 " t.commercialApiaries (NavigateTo CommercialApiariesView)

                                  else
                                    text (t.localize "")
                                , let
                                      urgentCount =
                                          if model.todoLoaded then
                                              model.todoUrgentCount

                                          else
                                              (TodoRules.todoResult
                                                  { apiaries = model.apiaries
                                                  , hives = model.hives
                                                  , notesByHive = model.notesByHive
                                                  , uliki = model.uliki
                                                  , currentDate = model.currentDate
                                                  , currentEpoch = model.currentEpoch
                                                  , queenRearingData = model.queenRearingData
                                                  , language = model.language
                                                  }
                                              ).urgentCount

                                      badgeLabel =
                                          if urgentCount > 99 then
                                              "99+"

                                          else
                                              String.fromInt urgentCount

                                      badge =
                                          if urgentCount == 0 then
                                              text ""

                                          else
                                              span
                                                  [ attribute "data-testid" "menu-todo-badge"
                                                  , style "display" "inline-block"
                                                  , style "min-width" "18px"
                                                  , style "height" "18px"
                                                  , style "padding" "0 4px"
                                                  , style "border-radius" "9px"
                                                  , style "background" "#e74c3c"
                                                  , style "color" "#ffffff"
                                                  , style "font-size" "11px"
                                                  , style "font-weight" "700"
                                                  , style "text-align" "center"
                                                  , style "line-height" "18px"
                                                  , style "margin-left" "6px"
                                                  ]
                                                  [ text badgeLabel ]

                                      badgeAria =
                                          if urgentCount == 0 then
                                              ""

                                          else
                                              " (" ++ String.fromInt urgentCount ++ " " ++ (if model.language == EN then "urgent" else "pilne") ++ ")"
                                  in
                                  button
                                      [ class "ui-btn-menu-item"
                                      , onClick (NavigateTo TodoView)
                                      , attribute "aria-label" (t.toDo ++ badgeAria)
                                      , attribute "data-testid" "menu-todo"
                                      ]
                                      [ text "📋 "
                                      , text t.toDo
                                      , badge
                                      ]
                                , menuItem "📊 " (if model.language == EN then "Performance" else "Wydajność") (OpenPerformance "apiaries" Nothing)
                                , menuItem "" t.settings (NavigateTo SettingsView)
                                , menuItem "🚪 " t.logout ClickLogout
                                ]

                          else
                            text (t.localize "")
                        ]
                    , span
                        [ style "font-size" "14px"
                        , style "color"
                            (if model.darkMode then
                                "#b0b0b0"

                             else
                                "#666"
                            )
                        ]
                        [ text user.email ]
                    ]

            LoggedOut ->
                publicHeaderView t model
        ]


notificationsView : Translations -> Model -> Html Msg
notificationsView t model =
    div []
        [ case model.errorMessage of
            Just err ->
                div [ class "ui-banner-error", attribute "role" "alert" ]
                    [ span [] [ text (t.localize err) ]
                    , Ui.compactButton Ui.Neutral [ onClick ClearMessages, attribute "aria-label" (t.localize "Zamknij") ] [ text (t.localize "✕") ]
                    ]

            Nothing ->
                text (t.localize "")
        , case model.successMessage of
            Just succ ->
                div [ class "ui-banner-success", attribute "role" "status" ]
                    [ span [] [ text (t.localize succ) ]
                    , Ui.compactButton Ui.Neutral [ onClick ClearMessages, attribute "aria-label" (t.localize "Zamknij") ] [ text (t.localize "✕") ]
                    ]

            Nothing ->
                text (t.localize "")
        ]


loginView : Translations -> Model -> Html Msg
loginView t model =
    let
        cardBg =
            if model.darkMode then
                "#1e1e1e"

            else
                "white"

        textColor =
            if model.darkMode then
                "#e0e0e0"

            else
                "#333333"

        headingColor =
            if model.darkMode then
                "#ffffff"

            else
                "#2c3e50"
    in
    div [ style "text-align" "center", style "padding" "40px", style "background" cardBg, style "color" textColor, style "border-radius" "8px", style "box-shadow" "0 2px 4px rgba(0,0,0,0.1)" ]
        [ h2 [ style "color" headingColor ] [ text t.loginTitle ]
        , p
            [ style "color"
                (if model.darkMode then
                    "#b0b0b0"

                 else
                    "#666"
                )
            , style "margin-bottom" "30px"
            ]
            [ text t.loginDescription ]
        , div [ id "google-signin-button", style "display" "flex", style "justify-content" "center", style "margin" "4px" ] []
        , p [] [ button [ class "ui-btn-link", onClick OpenPrivacyPolicy, attribute "data-testid" "login-privacy-policy", style "margin-top" "16px" ] [ text (t.localize "Polityka prywatności") ] ]
        ]


privacyPolicyView : Translations -> Model -> Html Msg
privacyPolicyView t model =
    if not model.showPrivacyPolicy then
        text ""

    else
        let
            titleText =
                if t.isEnglish then
                    "Privacy policy and storage choices"

                else
                    "Polityka prywatności i pamięć przeglądarki"

            sections =
                if t.isEnglish then
                    [ ( "Controller and contact", "BeeLog is operated by the project operator. Contact the operator through the BeeLog project repository: github.com/aleklisi/BeeLog." )
                    , ( "Data and purposes", "Google account identifier and email are used to sign you in and associate your apiaries, hives, notes and settings with your account. The app stores the records you enter and uses them to provide beekeeping management features." )
                    , ( "Legal bases", "Account and requested app features are processed to provide the service (GDPR Article 6(1)(b)); service security and reliability may rely on legitimate interests (Article 6(1)(f)). Optional analytics or diagnostics are off unless you enable them (Article 6(1)(a), where consent is required)." )
                    , ( "Cookies and browser storage", "BeeLog does not use advertising cookies. Firebase Authentication stores sign-in state in browser-managed storage. Local storage keeps your language, theme and this privacy choice. These are needed for sign-in or to remember your preferences. Optional analytics/diagnostics remain off by default." )
                    , ( "Retention and processors", "Account data is kept while your account is active. You can request deletion from Settings; the app deletes account data through Firebase services. Google Firebase provides authentication and cloud database services and processes data under its service terms. Provider backups and security logs may have separate limited retention." )
                    , ( "Your rights", "Depending on the applicable conditions, you may request access, correction, erasure, restriction, portability or object to processing. You may withdraw consent at any time for future processing. You may complain to the President of the Polish Personal Data Protection Office (PUODO). Use the repository contact above to submit a privacy request." )
                    ]

                else
                    [ ( "Administrator i kontakt", "BeeLog jest prowadzony przez operatora projektu. Skontaktuj się z operatorem przez repozytorium projektu BeeLog: github.com/aleklisi/BeeLog." )
                    , ( "Dane i cele", "Identyfikator i adres e-mail konta Google służą do logowania oraz przypisania pasieczysk, uli, notatek i ustawień do konta. Aplikacja przechowuje wprowadzone przez Ciebie dane, aby udostępniać funkcje zarządzania pasieką." )
                    , ( "Podstawy prawne", "Konto i żądane funkcje aplikacji są przetwarzane w celu świadczenia usługi (art. 6 ust. 1 lit. b RODO); bezpieczeństwo i niezawodność mogą opierać się na prawnie uzasadnionym interesie (art. 6 ust. 1 lit. f). Opcjonalna analityka lub diagnostyka jest wyłączona, dopóki jej nie włączysz (art. 6 ust. 1 lit. a, gdy zgoda jest wymagana)." )
                    , ( "Pliki cookie i pamięć przeglądarki", "BeeLog nie używa reklamowych plików cookie. Firebase Authentication zapisuje stan logowania w pamięci zarządzanej przez przeglądarkę. Pamięć lokalna przechowuje język, motyw i tę decyzję prywatności. Są one potrzebne do logowania lub zapamiętania preferencji. Opcjonalna analityka/diagnostyka jest domyślnie wyłączona." )
                    , ( "Retencja i podmioty przetwarzające", "Dane konta są przechowywane, gdy konto jest aktywne. Usunięcie konta możesz zlecić w Ustawieniach; aplikacja usuwa dane konta za pośrednictwem usług Firebase. Google Firebase dostarcza uwierzytelnianie i bazę danych w chmurze oraz przetwarza dane zgodnie z warunkami swoich usług. Kopie zapasowe i logi bezpieczeństwa dostawcy mogą mieć odrębny, ograniczony okres przechowywania." )
                    , ( "Twoje prawa", "Na warunkach określonych w przepisach możesz żądać dostępu do danych, ich sprostowania, usunięcia, ograniczenia przetwarzania lub przeniesienia oraz wnieść sprzeciw. Zgodę możesz wycofać na przyszłość. Możesz złożyć skargę do Prezesa Urzędu Ochrony Danych Osobowych (PUODO). Wniosek dotyczący prywatności zgłoś przez podane wyżej repozytorium." )
                    ]

            renderSection ( heading, body ) =
                section [] [ h3 [ style "margin-bottom" "4px" ] [ text heading ], p [ style "margin-top" "0", style "line-height" "1.5" ] [ text body ] ]
        in
        div [ style "position" "fixed", style "inset" "0", style "z-index" "2000", style "display" "grid", style "place-items" "center", style "padding" "16px", style "background" "rgba(0,0,0,.6)", attribute "data-testid" "privacy-policy-modal" ]
            [ div
                [ attribute "role" "dialog"
                , attribute "aria-modal" "true"
                , attribute "aria-labelledby" "privacy-policy-title"
                , style "position" "relative"
                , style "background"
                    (if model.darkMode then
                        "#1e1e1e"

                     else
                        "white"
                    )
                , style "color"
                    (if model.darkMode then
                        "#eee"

                     else
                        "#222"
                    )
                , style "padding" "24px"
                , style "border-radius" "8px"
                , style "width" "min(720px, 94vw)"
                , style "max-height" "88vh"
                , style "overflow-y" "auto"
                ]
                [ button
                    [ class "secondary-action"
                    , onClick ClosePrivacyPolicy
                    , attribute "data-testid" "close-privacy-policy"
                    , attribute "aria-label"
                        (if t.isEnglish then
                            "Close policy"

                         else
                            "Zamknij politykę"
                        )
                    , style "float" "right"
                    ]
                    [ text "✕" ]
                , h2 [ id "privacy-policy-title" ] [ text titleText ]
                , p []
                    [ text
                        (if t.isEnglish then
                            "Last updated: 20 November 2026."

                         else
                            "Aktualizacja: 20 listopada 2026 r."
                        )
                    ]
                , div [] (List.map renderSection sections)
                , button [ class "secondary-action", onClick ClosePrivacyPolicy, attribute "data-testid" "close-privacy-policy-btn" ]
                    [ text
                        (if t.isEnglish then
                            "Close"

                         else
                            "Zamknij"
                        )
                    ]
                ]
            ]


consentBannerView : Translations -> Model -> Html Msg
consentBannerView t model =
    if model.consentDecided then
        text ""

    else
        div
            [ style "position" "fixed"
            , style "left" "0"
            , style "right" "0"
            , style "bottom" "0"
            , style "z-index" "1500"
            , style "padding" "16px"
            , style "background"
                (if model.darkMode then
                    "#202a35"

                 else
                    "#fff"
                )
            , style "color"
                (if model.darkMode then
                    "#f1f5f9"

                 else
                    "#1f2937"
                )
            , style "box-shadow" "0 -2px 12px #0003"
            , attribute "data-testid" "consent-banner"
            ]
            [ div [ style "max-width" "800px", style "margin" "0 auto" ]
                [ p [ style "margin-top" "0" ]
                    [ text
                        (if t.isEnglish then
                            "BeeLog uses essential browser storage for sign-in and preferences. Optional diagnostics and analytics are off by default."

                         else
                            "BeeLog korzysta z niezbędnej pamięci przeglądarki do logowania i zapamiętania ustawień. Opcjonalna diagnostyka i analityka są domyślnie wyłączone."
                        )
                    ]
                , Ui.actionGroup
                    [ Ui.actionButton Ui.Secondary [ onClick (SetConsent { necessary = True, analytics = False }), attribute "data-testid" "consent-necessary" ]
                        [ text
                            (if t.isEnglish then
                                "Only necessary"

                             else
                                "Tylko niezbędne"
                            )
                        ]
                    , Ui.actionButton Ui.Primary [ onClick (SetConsent { necessary = True, analytics = True }), attribute "data-testid" "consent-all" ]
                        [ text
                            (if t.isEnglish then
                                "Allow all"

                             else
                                "Zezwól na wszystkie"
                            )
                        ]
                    , Ui.actionButton Ui.Secondary [ onClick OpenPrivacyPolicy, attribute "data-testid" "consent-privacy-policy" ]
                        [ text
                            (if t.isEnglish then
                                "Privacy policy"

                             else
                                "Polityka prywatności"
                            )
                        ]
                    ]
                ]
            ]


modalsView : Translations -> Model -> Html Msg
modalsView t model =
    let
        cardBg =
            if model.darkMode then
                "#1e1e1e"

            else
                "white"

        textColor =
            if model.darkMode then
                "#e0e0e0"

            else
                "#333"

        headingColor =
            if model.darkMode then
                "#ffffff"

            else
                "#2c3e50"

        inputBg =
            if model.darkMode then
                "#2a2a2a"

            else
                "white"

        inputColor =
            if model.darkMode then
                "#e0e0e0"

            else
                "#333"

        inputBorder =
            if model.darkMode then
                "1px solid #444"

            else
                "1px solid #ccc"

        typeScoped =
            model.viewState == MatingApiariesView || model.viewState == CommercialApiariesView
    in
    div []
        [ if model.showNewApiaryModal then
            Ui.modalView []
                [ h3 [ style "color" headingColor ] [ text (t.localize "Nowe Pasieczysko") ]
                , Ui.fieldLabel (t.localize "Nazwa pasieczyska:")
                , input [ class Ui.inputClass, type_ "text", placeholder (t.localize "Nazwa pasieczyska"), value model.newApiaryName, onInput UpdateNewApiaryName, style "margin-bottom" "10px" ] []
                , if typeScoped then
                    text (t.localize "")

                  else
                    Ui.fieldLabel (t.localize "Typ pasieczyska:")
                , if typeScoped then
                    text (t.localize "")

                  else
                    select
                        [ class Ui.selectClass
                        , value
                            (if model.enablePasieczyskaTowarowe && (model.newApiaryType == "towarowe" || not model.enableTrutowiska) then
                                "towarowe"

                             else
                                "trutowisko"
                            )
                        , onInput UpdateNewApiaryType
                        , style "margin-bottom" "15px"
                        ]
                        ((if model.enablePasieczyskaTowarowe then
                            [ option [ value "towarowe" ] [ text (t.localize "Pasieczysko towarowe") ] ]

                          else
                            []
                         )
                            ++ (if model.enableTrutowiska then
                                    [ option [ value "trutowisko" ] [ text (t.localize "Trutowisko (uliki weselne)") ] ]

                                else
                                    []
                               )
                        )
                , Ui.formActions
                    [ Ui.actionButton Ui.Secondary [ onClick CloseNewApiaryModal ] [ text (t.localize "Anuluj") ]
                    , Ui.actionButton Ui.Save [ onClick SubmitCreateApiary ] [ text (t.localize "Zapisz") ]
                    ]
                ]

          else
            text (t.localize "")
        , case model.showEditApiaryModal of
            Just apiary ->
                Ui.modalView []
                    [ h3 [ style "color" headingColor ] [ text (t.localize "Edytuj Nazwę Pasieczyska") ]
                    , input [ class Ui.inputClass, type_ "text", value model.editApiaryNameInput, onInput UpdateEditApiaryNameInput, style "margin-bottom" "15px" ] []
                    , label [ style "display" "block", style "margin-bottom" "6px" ] [ text (if t.isEnglish then "Apiary NFC link" else "Link NFC pasieczyska") ]
                    , input [ class Ui.inputClass, type_ "text", value (model.baseUrl ++ "#apiary/" ++ apiary.id), readonly True, attribute "aria-label" (if t.isEnglish then "Apiary NFC link" else "Link NFC pasieczyska"), style "margin-bottom" "10px" ] []
                    , div [ style "display" "flex", style "flex-wrap" "wrap", style "gap" "8px", style "margin-bottom" "12px" ]
                        ([ Ui.actionButton Ui.Nfc [ onClick CopyApiaryNfcLink ] [ text (if t.isEnglish then "📋 Copy NFC link" else "📋 Kopiuj link do NFC") ]
                         ]
                            ++ (if model.webNfcSupported then
                                    [ Ui.actionButton Ui.Nfc
                                        [ onClick WriteApiaryNfcLink
                                        , attribute "data-testid" "apiary-nfc-write"
                                        , disabled (model.nfcOperation /= "")
                                        , attribute "aria-disabled" (if model.nfcOperation /= "" then "true" else "false")
                                        , attribute "aria-busy" (if model.nfcOperation == "writing" then "true" else "false")
                                        ]
                                        [ text (if model.nfcOperation == "writing" then (if t.isEnglish then "Writing…" else "Zapisuję…") else if t.isEnglish then "✍️ Write NFC tag" else "✍️ Zapisz tag NFC") ]
                                    ]
                                else
                                    []
                               )
                        )
                    , if model.webNfcSupported then text "" else p [ style "font-size" "13px" ] [ text (if t.isEnglish then "This browser does not support Web NFC. You can copy the link manually." else "Ta przeglądarka nie obsługuje Web NFC. Link możesz skopiować ręcznie.") ]
                    , Ui.formActions
                        [ Ui.actionButton Ui.Secondary [ onClick CloseEditApiaryModal ] [ text (t.localize "Anuluj") ]
                        , Ui.actionButton Ui.Save [ onClick SubmitUpdateApiary ] [ text (t.localize "Zapisz") ]
                        ]
                    ]

            Nothing ->
                text (t.localize "")
        , case model.showDeleteApiaryModal of
            Just apiary ->
                Ui.modalView []
                    [ h3 [ style "color" headingColor ] [ text (t.localize "Usuń Pasieczysko") ]
                    , p [] [ text (t.localize "Czy na pewno chcesz usunąć pasieczysko \"" ++ apiary.name ++ t.localize "\" wraz ze wszystkimi ulami i notatkami?") ]
                    , Ui.formActions
                        [ Ui.actionButton Ui.Secondary [ onClick CloseDeleteApiaryModal ] [ text (t.localize "Anuluj") ]
                        , Ui.actionButton Ui.Destructive [ onClick (SubmitDeleteApiary apiary.id) ] [ text (t.localize "Potwierdź usunięcie") ]
                        ]
                    ]

            Nothing ->
                text (t.localize "")
        , if model.showNewHiveModal then
            div [ style "position" "fixed", style "top" "0", style "left" "0", style "width" "100%", style "height" "100%", style "background" "rgba(0,0,0,0.5)", style "display" "flex", style "justify-content" "center", style "align-items" "center", style "z-index" "1000" ]
                [ div [ style "background" cardBg, style "padding" "20px", style "border-radius" "8px", style "width" "450px", style "max-height" "90vh", style "overflow-y" "auto", style "color" textColor ]
                    [ h3 [ style "color" headingColor ] [ text (t.localize "Nowy Ul") ]
                    , label [] [ text (t.localize "Nazwa / Numer ula:") ]
                    , input [ type_ "text", placeholder (t.localize "np. Ul #04"), value model.newHiveName, onInput UpdateNewHiveName, style "width" "100%", style "padding" "8px", style "margin-bottom" "10px", style "box-sizing" "border-box", style "background" inputBg, style "color" inputColor, style "border" inputBorder ] []
                    , label [] [ text (t.localize "Typ ula:") ]
                    , select [ value model.newHiveType, onInput UpdateNewHiveType, style "width" "100%", style "padding" "8px", style "margin-bottom" "10px", style "box-sizing" "border-box", style "background" inputBg, style "color" inputColor, style "border" inputBorder ]
                        [ option [ value "korpusowy", selected (model.newHiveType == "korpusowy") ] [ text (t.localize "Ul korpusowy") ]
                        , option [ value "lezak", selected (model.newHiveType == "lezak") ] [ text (t.localize "Ul leżak") ]
                        , option [ value "kombinowany", selected (model.newHiveType == "kombinowany") ] [ text (t.localize "Ul kombinowany") ]
                        ]
                    , if model.newHiveType == "korpusowy" then
                        div []
                            [ label [] [ text (t.localize "Typ ramki:") ]
                            , select [ value model.newHiveFrameType, onInput UpdateNewHiveFrameType, style "width" "100%", style "padding" "8px", style "margin-bottom" "15px", style "box-sizing" "border-box", style "background" inputBg, style "color" inputColor, style "border" inputBorder ]
                                (List.map (\ft -> option [ value ft, selected (model.newHiveFrameType == ft) ] [ text ft ]) model.frameTypes)
                            ]

                      else if model.newHiveType == "lezak" then
                        div []
                            [ label [] [ text (t.localize "Typ ramki gniazdowej:") ]
                            , select [ value model.newHiveBroodFrameType, onInput UpdateNewHiveBroodFrameType, style "width" "100%", style "padding" "8px", style "margin-bottom" "10px", style "box-sizing" "border-box", style "background" inputBg, style "color" inputColor, style "border" inputBorder ]
                                (List.map (\ft -> option [ value ft, selected (model.newHiveBroodFrameType == ft) ] [ text ft ]) model.frameTypes)
                            , label [] [ text (t.localize "Maksymalna liczba ramek w gnieździe:") ]
                            , input [ type_ "number", value (String.fromInt model.newHiveMaxBroodFrames), onInput (\val -> UpdateNewHiveMaxBroodFrames (Maybe.withDefault 24 (String.toInt val))), style "width" "100%", style "padding" "8px", style "margin-bottom" "10px", style "box-sizing" "border-box", style "background" inputBg, style "color" inputColor, style "border" inputBorder ] []
                            , label [] [ text (t.localize "Początkowa liczba ramek w gnieździe:") ]
                            , input [ type_ "number", value (String.fromInt model.newHiveBroodFrameCount), onInput (\val -> UpdateNewHiveBroodFrameCount (Maybe.withDefault 10 (String.toInt val))), style "width" "100%", style "padding" "8px", style "margin-bottom" "10px", style "box-sizing" "border-box", style "background" inputBg, style "color" inputColor, style "border" inputBorder ] []
                            , label [ style "margin-bottom" "10px", style "display" "flex", style "align-items" "center", style "gap" "8px", style "cursor" "pointer", style "font-weight" "bold" ]
                                [ input [ type_ "checkbox", checked model.newHiveHasSuper, onCheck UpdateNewHiveHasSuper, id "newHiveHasSuperCheck" ] []
                                , span [] [ text (t.localize "Czy posiada nadstawkę?") ]
                                ]
                            , if model.newHiveHasSuper then
                                div [ style "padding-left" "10px", style "border-left" "3px solid #3498db", style "margin-bottom" "15px" ]
                                    [ label [] [ text (t.localize "Typ ramki nadstawkowej (nadstawki):") ]
                                    , select [ value model.newHiveSuperFrameType, onInput UpdateNewHiveSuperFrameType, style "width" "100%", style "padding" "8px", style "margin-bottom" "10px", style "box-sizing" "border-box", style "background" inputBg, style "color" inputColor, style "border" inputBorder ]
                                        (List.map (\ft -> option [ value ft, selected (model.newHiveSuperFrameType == ft) ] [ text ft ]) model.frameTypes)
                                    , label [] [ text (t.localize "Maksymalna liczba ramek w nadstawce:") ]
                                    , input [ type_ "number", value (String.fromInt model.newHiveMaxSuperFrames), onInput (\val -> UpdateNewHiveMaxSuperFrames (Maybe.withDefault 18 (String.toInt val))), style "width" "100%", style "padding" "8px", style "margin-bottom" "10px", style "box-sizing" "border-box", style "background" inputBg, style "color" inputColor, style "border" inputBorder ] []
                                    , label [] [ text (t.localize "Początkowa liczba ramek w nadstawce:") ]
                                    , input [ type_ "number", value (String.fromInt model.newHiveSuperFrameCount), onInput (\val -> UpdateNewHiveSuperFrameCount (Maybe.withDefault 10 (String.toInt val))), style "width" "100%", style "padding" "8px", style "margin-bottom" "10px", style "box-sizing" "border-box", style "background" inputBg, style "color" inputColor, style "border" inputBorder ] []
                                    ]

                              else
                                text (t.localize "")
                            ]

                      else
                        div []
                            [ label [] [ text (t.localize "Typ ramki gniazdowej:") ]
                            , select [ value model.newHiveBroodFrameType, onInput UpdateNewHiveBroodFrameType, style "width" "100%", style "padding" "8px", style "margin-bottom" "10px", style "box-sizing" "border-box", style "background" inputBg, style "color" inputColor, style "border" inputBorder ]
                                (List.map (\ft -> option [ value ft, selected (model.newHiveBroodFrameType == ft) ] [ text ft ]) model.frameTypes)
                            , label [] [ text (t.localize "Liczba ramek gniazdowych:") ]
                            , input [ type_ "number", value (String.fromInt model.newHiveBroodFrameCount), onInput (\val -> UpdateNewHiveBroodFrameCount (Maybe.withDefault 10 (String.toInt val))), style "width" "100%", style "padding" "8px", style "margin-bottom" "10px", style "box-sizing" "border-box", style "background" inputBg, style "color" inputColor, style "border" inputBorder ] []
                            , label [] [ text (t.localize "Typ ramki nadstawkowej (nadstawki):") ]
                            , select [ value model.newHiveSuperFrameType, onInput UpdateNewHiveSuperFrameType, style "width" "100%", style "padding" "8px", style "margin-bottom" "10px", style "box-sizing" "border-box", style "background" inputBg, style "color" inputColor, style "border" inputBorder ]
                                (List.map (\ft -> option [ value ft, selected (model.newHiveSuperFrameType == ft) ] [ text ft ]) model.frameTypes)
                            , label [] [ text (t.localize "Początkowa liczba nadstawek:") ]
                            , input [ type_ "number", attribute "min" "0", value (String.fromInt model.newHiveSuperCount), onInput (\val -> UpdateNewHiveSuperCount (Basics.max 0 (Maybe.withDefault 0 (String.toInt val)))), style "width" "100%", style "padding" "8px", style "margin-bottom" "15px", style "box-sizing" "border-box", style "background" inputBg, style "color" inputColor, style "border" inputBorder ] []
                            ]
                    , Ui.formActions
                        [ Ui.actionButton Ui.Secondary [ onClick CloseNewHiveModal ] [ text (t.localize "Anuluj") ]
                        , case model.viewState of
                            HiveListView info ->
                                Ui.actionButton Ui.Save [ onClick (SubmitCreateHive info.apiaryId) ] [ text (t.localize "Zapisz") ]

                            _ ->
                                text (t.localize "")
                        ]
                    ]
                ]

          else
            text (t.localize "")
        , if model.showNewUlikModal then
            Ui.modalView []
                [ h3 [ style "color" headingColor ] [ text (t.localize "Nowy Ulik Weselny") ]
                , Ui.fieldLabel (t.localize "Nazwa / Numer uliku:")
                , input [ class Ui.inputClass, type_ "text", placeholder (t.localize "np. Ulik #01"), value model.newUlikName, onInput UpdateNewUlikName, style "margin-bottom" "10px" ] []
                , Ui.fieldLabel (t.localize "Typ ula:")
                , select [ class Ui.selectClass, value model.newUlikHiveType, onInput UpdateNewUlikHiveType, style "margin-bottom" "15px" ]
                    (List.map (\ut -> option [ value ut, selected (model.newUlikHiveType == ut) ] [ text ut ]) model.ulikTypes)
                , Ui.formActions
                    [ Ui.actionButton Ui.Secondary [ onClick CloseNewUlikModal ] [ text (t.localize "Anuluj") ]
                    , case model.viewState of
                        UlikListView info ->
                            Ui.actionButton Ui.Save [ onClick (SubmitCreateUlik info.apiaryId) ] [ text (t.localize "Zapisz") ]

                        _ ->
                            text (t.localize "")
                    ]
                ]

          else
            text (t.localize "")
        , case model.showRenameHiveModal of
            Just info ->
                Ui.modalView []
                    [ h3 [ style "color" headingColor ] [ text (t.localize "Zmień nazwę ula") ]
                    , input [ class Ui.inputClass, type_ "text", value model.renameHiveInput, onInput UpdateRenameHiveInput, style "margin-bottom" "15px" ] []
                    , Ui.formActions
                        [ Ui.actionButton Ui.Secondary [ onClick CloseRenameHiveModal ] [ text (t.localize "Anuluj") ]
                        , Ui.actionButton Ui.Save [ onClick (SubmitRenameHive info.apiaryId info.hiveId) ] [ text (t.localize "Zapisz") ]
                        ]
                    ]

            Nothing ->
                text (t.localize "")
        , case model.showDeleteHiveModal of
            Just info ->
                Ui.modalView []
                    [ h3 [ style "color" headingColor ] [ text (t.localize "Usuń ul") ]
                    , p [] [ text (t.localize "Czy na pewno chcesz usunąć ul \"" ++ info.hiveName ++ t.localize "\" wraz ze wszystkimi notatkami?") ]
                    , Ui.formActions
                        [ Ui.actionButton Ui.Secondary [ onClick CloseDeleteHiveModal ] [ text (t.localize "Anuluj") ]
                        , Ui.actionButton Ui.Destructive [ attribute "data-testid" "confirm-delete-hive", onClick (SubmitDeleteHive info.apiaryId info.hiveId) ] [ text (t.localize "Potwierdź usunięcie") ]
                        ]
                    ]

            Nothing ->
                text (t.localize "")
        , case model.showRenameUlikModal of
            Just info ->
                Ui.modalView []
                    [ h3 [ style "color" headingColor ] [ text (t.localize "Zmień nazwę uliku") ]
                    , input [ class Ui.inputClass, type_ "text", value model.renameUlikInput, onInput UpdateRenameUlikInput, style "margin-bottom" "15px" ] []
                    , Ui.formActions
                        [ Ui.actionButton Ui.Secondary [ onClick CloseRenameUlikModal ] [ text (t.localize "Anuluj") ]
                        , Ui.actionButton Ui.Save [ onClick (SubmitRenameUlik info.apiaryId info.ulikId) ] [ text (t.localize "Zapisz") ]
                        ]
                    ]

            Nothing ->
                text (t.localize "")
        , case model.showDeleteUlikModal of
            Just info ->
                Ui.modalView []
                    [ h3 [ style "color" headingColor ] [ text (t.localize "Usuń ulik weselny") ]
                    , p [] [ text (t.localize "Czy na pewno chcesz usunąć ulik \"" ++ info.ulikName ++ t.localize "\" wraz ze wszystkimi notatkami?") ]
                    , Ui.formActions
                        [ Ui.actionButton Ui.Secondary [ onClick CloseDeleteUlikModal ] [ text (t.localize "Anuluj") ]
                        , Ui.actionButton Ui.Destructive [ onClick (SubmitDeleteUlik info.apiaryId info.ulikId) ] [ text (t.localize "Potwierdź usunięcie") ]
                        ]
                    ]

            Nothing ->
                text (t.localize "")
        , case model.showMoveUlikModal of
            Just info ->
                let
                    otherTrutowiska =
                        List.filter (\a -> a.apiaryType == "trutowisko" && a.id /= info.sourceApiaryId) model.apiaries

                    defaultTargetId =
                        case otherTrutowiska of
                            a :: _ ->
                                a.id

                            [] ->
                                ""

                    targetId =
                        if model.moveUlikTargetApiaryId == "" then
                            defaultTargetId

                        else
                            model.moveUlikTargetApiaryId
                in
                div [ style "position" "fixed", style "top" "0", style "left" "0", style "width" "100%", style "height" "100%", style "background" "rgba(0,0,0,0.5)", style "display" "flex", style "justify-content" "center", style "align-items" "center", style "z-index" "1000" ]
                    [ div [ style "background" cardBg, style "padding" "20px", style "border-radius" "8px", style "width" "400px", style "max-width" "90%", style "color" textColor ]
                        [ h3 [ style "color" headingColor ] [ text (t.localize "Przenieś ulik: " ++ info.ulikName) ]
                        , p [] [ text (t.localize "Wybierz docelowe trutowisko:") ]
                        , if List.isEmpty otherTrutowiska then
                            p [ style "color" "#e74c3c" ] [ text (t.localize "Brak innych trutowisk do wyboru.") ]

                          else
                            select [ onInput SelectMoveUlikTargetApiary, style "width" "100%", style "padding" "8px", style "margin-bottom" "15px", style "background" inputBg, style "color" inputColor, style "border" inputBorder ]
                                (List.map (\a -> option [ value a.id, selected (targetId == a.id) ] [ text a.name ]) otherTrutowiska)
                        , Ui.formActions
                            [ Ui.actionButton Ui.Secondary [ onClick CloseMoveUlikModal ] [ text (t.localize "Anuluj") ]
                            , if not (List.isEmpty otherTrutowiska) then
                                button [ class "ui-btn save-action move-action", attribute "data-testid" "submit-move-mating-hive", onClick (SubmitMoveUlik info.sourceApiaryId info.ulikId targetId) ] [ text (t.localize "Przenieś") ]

                              else
                                text (t.localize "")
                            ]
                        ]
                    ]

            Nothing ->
                text (t.localize "")
        , case model.activeUlikModal of
            Just info ->
                div [ style "position" "fixed", style "top" "0", style "left" "0", style "width" "100%", style "height" "100%", style "background" "rgba(0,0,0,0.5)", style "display" "flex", style "justify-content" "center", style "align-items" "center" ]
                    [ div [ style "background" cardBg, style "padding" "20px", style "border-radius" "8px", style "width" "400px", style "color" textColor ]
                        [ h3 [ style "color" headingColor ]
                            [ text
                                (case info.modalType of
                                    ModalPoddajMatecznik ->
                                        "Poddaj Matecznik (M)"

                                    ModalPoddajMatkeNieunasiennioną ->
                                        "Poddaj Matkę Nieunasiennioną (N)"

                                    ModalZaopalitkuj ->
                                        "Zaopalitkuj Matkę Pszczelą"
                                )
                            ]
                        , if info.modalType == ModalPoddajMatecznik || info.modalType == ModalPoddajMatkeNieunasiennioną then
                            div []
                                [ label [] [ text (t.localize "Rasa i linia matki:") ]
                                , select [ onInput UpdateModalBreedLine, style "width" "100%", style "padding" "8px", style "margin-bottom" "10px", style "background" inputBg, style "color" inputColor, style "border" inputBorder ]
                                    (List.map (\bl -> option [ value bl, selected (model.modalBreedLine == bl) ] [ text bl ]) model.breedLines)
                                , label [] [ text (t.localize "Spodziewany termin wygryzienia:") ]
                                , input [ type_ "date", value model.modalHatchDate, onInput UpdateModalHatchDate, style "width" "100%", style "padding" "8px", style "margin-bottom" "10px", style "background" inputBg, style "color" inputColor, style "border" inputBorder ] []
                                , if info.modalType == ModalPoddajMatecznik then
                                    div []
                                        [ label [] [ text (t.localize "Data podłożenia matki:") ]
                                        , input [ type_ "date", value model.modalIntroducedDate, onInput UpdateModalIntroducedDate, attribute "data-testid" "modal-queen-introduced-at", style "width" "100%", style "padding" "8px", style "margin-bottom" "10px", style "background" inputBg, style "color" inputColor, style "border" inputBorder ] []
                                        ]

                                  else
                                    text (t.localize "")
                                ]

                          else
                            text (t.localize "")
                        , if info.modalType == ModalPoddajMatkeNieunasiennioną then
                            div []
                                [ label [] [ text (t.localize "Czy opalitkowana?") ]
                                , select [ onInput UpdateModalIsOpalitkovana, style "width" "100%", style "padding" "8px", style "margin-bottom" "10px", style "background" inputBg, style "color" inputColor, style "border" inputBorder ]
                                    [ option [ value "Nie", selected (model.modalIsOpalitkovana == "Nie") ] [ text (t.localize "Nie") ]
                                    , option [ value "Tak", selected (model.modalIsOpalitkovana == "Tak") ] [ text (t.localize "Tak") ]
                                    ]
                                ]

                          else
                            text (t.localize "")
                        , if info.modalType == ModalZaopalitkuj || (info.modalType == ModalPoddajMatkeNieunasiennioną && model.modalIsOpalitkovana == "Tak") then
                            div []
                                [ label [] [ text (t.localize "Kolor Opalitka:") ]
                                , select [ onInput UpdateModalOpalitColor, style "width" "100%", style "padding" "8px", style "margin-bottom" "10px", style "background" inputBg, style "color" inputColor, style "border" inputBorder ]
                                    [ option [ value "Biały", selected (model.modalOpalitColor == "Biały") ] [ text (t.localize "Biały") ]
                                    , option [ value "Żółty", selected (model.modalOpalitColor == "Żółty") ] [ text (t.localize "Żółty") ]
                                    , option [ value "Czerwony", selected (model.modalOpalitColor == "Czerwony") ] [ text (t.localize "Czerwony") ]
                                    , option [ value "Zielony", selected (model.modalOpalitColor == "Zielony") ] [ text (t.localize "Zielony") ]
                                    , option [ value "Niebieski", selected (model.modalOpalitColor == "Niebieski") ] [ text (t.localize "Niebieski") ]
                                    ]
                                , label [] [ text (t.localize "Numer Opalitka:") ]
                                , input [ type_ "text", placeholder (t.localize "np. 42"), value model.modalOpalitNumber, onInput UpdateModalOpalitNumber, style "width" "100%", style "padding" "8px", style "margin-bottom" "15px", style "background" inputBg, style "color" inputColor, style "border" inputBorder ] []
                                ]

                          else
                            text (t.localize "")
                        , Ui.formActions
                            [ Ui.actionButton Ui.Secondary [ onClick CloseUlikModal ] [ text (t.localize "Anuluj") ]
                            , Ui.actionButton Ui.Save [ onClick (SubmitUlikModal info.apiaryId info.ulikId info.modalType) ] [ text (t.localize "Zapisz") ]
                            ]
                        ]
                    ]

            Nothing ->
                text (t.localize "")
        ]


hiveSnapshotText : Hive -> String
hiveSnapshotText hive =
    let
        opalitText =
            if hive.queen.hasOpalit then
                "Tak (Kolor: " ++ hive.queen.color ++ ", Nr: " ++ hive.queen.number ++ ")"

            else
                "Nie"

        pollenText =
            case hive.pollenTrap of
                "powałkowy" ->
                    "Powałkowy"

                "dennicowy" ->
                    "Dennicowy"

                _ ->
                    "Brak"

        hiveSpecificText =
            if hive.hiveType == "lezak" then
                [ "Gniazdo: " ++ hive.broodFrameType ++ ", " ++ String.fromInt hive.broodFrameCount ++ " / " ++ String.fromInt hive.maxBroodFrames ++ " ramek"
                , if hive.hasSuper then
                    "Nadstawka: Tak — " ++ hive.superFrameType ++ ", " ++ String.fromInt hive.superFrameCount ++ " / " ++ String.fromInt hive.maxSuperFrames ++ " ramek"

                  else
                    "Nadstawka: Nie"
                ]

            else if hive.hiveType == "kombinowany" then
                [ "Gniazdo: " ++ hive.broodFrameType ++ ", " ++ String.fromInt hive.broodFrameCount ++ " ramek"
                , "Nadstawki: " ++ String.fromInt hive.superCount ++ " (ramka: " ++ hive.superFrameType ++ ")"
                ]

            else if hive.hiveType == "korpusowy" then
                [ "Typ ramki: " ++ hive.frameType, "Korpusy (od góry):" ]
                    ++ List.map snapshotKorpusText hive.korpusy

            else
                [ "Typ ramki: " ++ hive.frameType ]
    in
    String.join "\n"
        ([ "📸 Zrzut Stanu Ula:"
         , "Nazwa: " ++ hive.name
         , "Typ ula: " ++ hive.hiveType
         ]
            ++ hiveSpecificText
            ++ [ "Poławiacz pyłku: " ++ pollenText
               , "Matka pszczela (opalitek): " ++ opalitText
               ]
        )


snapshotKorpusText : Korpus -> String
snapshotKorpusText korpus =
    let
        yesNo value =
            if value then
                "tak"

            else
                "nie"
    in
    "Korpus #"
        ++ korpus.id
        ++ ": matka "
        ++ yesNo korpus.hasQueen
        ++ ", krata nad korpusem "
        ++ yesNo korpus.hasExcluderAbove
        ++ ", folia nad korpusem "
        ++ yesNo korpus.hasFoilAbove
        ++ ", otwarty wylotek "
        ++ yesNo korpus.hasOpenEntrance


ulikSnapshotText : UlikWeselny -> String
ulikSnapshotText ulik =
    let
        queenText =
            if ulik.hasQueen then
                "Tak (Rasa/Linia: "
                    ++ ulik.queen.breedLine
                    ++ ", Opalit: "
                    ++ (if ulik.queen.hasOpalit then
                            ulik.queen.color ++ " #" ++ ulik.queen.number

                        else
                            "Nie"
                       )
                    ++ ")"

            else
                "Brak"
    in
    String.join "\n"
        [ "📸 Zrzut Stanu Uliku Weselnego:"
        , "Nazwa: " ++ ulik.name
        , "Typ ula: " ++ ulik.hiveType
        , "Stan: " ++ ulikStateLabel (getUlikState ulik)
        , "Link NFC: "
            ++ (if ulik.nfcLink == "" then
                    "Brak"

                else
                    ulik.nfcLink
               )
        , "Matka pszczela: " ++ queenText
        ]


encodeUlikFields : UlikWeselny -> Encode.Value
encodeUlikFields u =
    Encode.object
        [ ( "state", Encode.string u.state )
        , ( "hasQueen", Encode.bool u.hasQueen )
        , ( "queen"
          , Encode.object
                [ ( "breedLine", Encode.string u.queen.breedLine )
                , ( "hasOpalit", Encode.bool u.queen.hasOpalit )
                , ( "color", Encode.string u.queen.color )
                , ( "number", Encode.string u.queen.number )
                ]
          )
        , ( "expectedHatchDate", Encode.string u.expectedHatchDate )
        , ( "expectedMatingDate", Encode.string u.expectedMatingDate )
        , ( "queenIntroducedAt"
          , case u.queenIntroducedAt of
                Just d ->
                    Encode.string d

                Nothing ->
                    Encode.null
          )
        , ( "history", Encode.list encodeUlikHistoryEntry u.history )
        ]


encodeUlikHistoryEntry : UlikHistoryEntry -> Encode.Value
encodeUlikHistoryEntry h =
    Encode.object
        [ ( "timestamp", Encode.string h.timestamp )
        , ( "prevState", Encode.string h.prevState )
        , ( "state", Encode.string h.state )
        , ( "description", Encode.string h.description )
        , ( "breedLine", Encode.string h.breedLine )
        , ( "expectedHatchDate", Encode.string h.expectedHatchDate )
        , ( "expectedMatingDate", Encode.string h.expectedMatingDate )
        , ( "hasOpalit", Encode.bool h.hasOpalit )
        , ( "color", Encode.string h.color )
        , ( "number", Encode.string h.number )
        ]


addKorpusAbove : String -> List Korpus -> List Korpus
addKorpusAbove targetId korpusy =
    let
        newKorpus =
            createKorpus korpusy
    in
    insertKorpusBefore targetId newKorpus korpusy


addKorpusBelow : String -> List Korpus -> List Korpus
addKorpusBelow targetId korpusy =
    insertKorpusAfter targetId (createKorpus korpusy) korpusy


addKorpusBetween : Int -> List Korpus -> List Korpus
addKorpusBetween idx korpusy =
    let
        maxId =
            Maybe.withDefault 0 (List.maximum (List.filterMap (\k -> String.toInt k.id) korpusy))

        newId =
            String.fromInt (maxId + 1)

        newKorpus =
            { id = newId, hasQueen = False, hasExcluderAbove = False, hasFoilAbove = False, hasOpenEntrance = False }
    in
    List.take (idx + 1) korpusy ++ [ newKorpus ] ++ List.drop (idx + 1) korpusy


createKorpus : List Korpus -> Korpus
createKorpus korpusy =
    let
        maxId =
            Maybe.withDefault 0 (List.maximum (List.filterMap (\k -> String.toInt k.id) korpusy))
    in
    { id = String.fromInt (maxId + 1), hasQueen = False, hasExcluderAbove = False, hasFoilAbove = False, hasOpenEntrance = False }


insertKorpusBefore : String -> Korpus -> List Korpus -> List Korpus
insertKorpusBefore targetId korpus korpusy =
    case korpusy of
        [] ->
            [ korpus ]

        current :: rest ->
            if current.id == targetId then
                korpus :: current :: rest

            else
                current :: insertKorpusBefore targetId korpus rest


insertKorpusAfter : String -> Korpus -> List Korpus -> List Korpus
insertKorpusAfter targetId korpus korpusy =
    case korpusy of
        [] ->
            [ korpus ]

        current :: rest ->
            if current.id == targetId then
                current :: korpus :: rest

            else
                current :: insertKorpusAfter targetId korpus rest


decodeOrderCollection : Decode.Decoder OrderCollection
decodeOrderCollection =
    Decode.string
        |> Decode.andThen
            (\value ->
                case value of
                    "apiaries" ->
                        Decode.succeed Apiaries

                    "commercial-hives" ->
                        Decode.succeed CommercialHives

                    "mating-hives" ->
                        Decode.succeed MatingHives

                    _ ->
                        Decode.fail "Unknown order collection"
            )


decodeOrderDrop : Decode.Decoder OrderDrop
decodeOrderDrop =
    Decode.map5 OrderDrop
        (Decode.field "collection" decodeOrderCollection)
        (Decode.field "apiaryId" Decode.string)
        (Decode.field "draggedId" Decode.string)
        (Decode.field "targetId" Decode.string)
        (Decode.field "after" Decode.bool)


reorderDraggedItem : OrderCollection -> String -> String -> Bool -> Model -> ( Model, Cmd Msg )
reorderDraggedItem collection apiaryId targetId after model =
    case model.draggedOrderItem of
        Just dragged ->
            if dragged.collection /= collection || dragged.apiaryId /= apiaryId || dragged.id == targetId then
                ( { model | draggedOrderItem = Nothing }, Cmd.none )

            else
                case collection of
                    Apiaries ->
                        let
                            visible =
                                List.filter (isApiaryVisible model) model.apiaries

                            reordered =
                                moveById .id dragged.id targetId after visible

                            merged =
                                replaceVisibleItems .id visible reordered model.apiaries |> normalizeOrder (\item index -> { item | order = index })
                        in
                        if reordered == visible then
                            ( { model | draggedOrderItem = Nothing }, Cmd.none )

                        else
                            ( { model | apiaries = merged, draggedOrderItem = Nothing, suppressCardClick = True }, jsSaveApiaryOrders (Encode.list encodeApiaryForOrder merged) )

                    CommercialHives ->
                        let
                            visible =
                                List.filter (\hive -> hive.apiaryId == apiaryId) model.hives

                            reordered =
                                moveById .id dragged.id targetId after visible

                            normalizedVisible =
                                normalizeOrder (\item index -> { item | order = index }) reordered

                            merged =
                                replaceVisibleItems .id visible normalizedVisible model.hives
                        in
                        if reordered == visible then
                            ( { model | draggedOrderItem = Nothing }, Cmd.none )

                        else
                            ( { model | hives = merged, draggedOrderItem = Nothing, suppressCardClick = True }
                            , Cmd.batch
                                [ jsSaveHiveOrders { apiaryId = apiaryId, hives = normalizedVisible }
                                , trackFeatureUsedCmd "commercial_hives" "reorder_hives"
                                ]
                            )

                    MatingHives ->
                        if not (List.all (\ulik -> ulik.apiaryId == apiaryId) model.uliki) then
                            ( { model | draggedOrderItem = Nothing }, Cmd.none )

                        else
                            let
                                visible =
                                    List.filter (isUlikVisible model) model.uliki

                                reordered =
                                    moveById .id dragged.id targetId after visible

                                merged =
                                    replaceVisibleItems .id visible reordered model.uliki |> normalizeOrder (\item index -> { item | order = index })
                            in
                            if reordered == visible then
                                ( { model | draggedOrderItem = Nothing }, Cmd.none )

                            else
                                ( { model | uliki = merged, draggedOrderItem = Nothing, suppressCardClick = True }, jsSaveUlikOrders { apiaryId = apiaryId, uliki = merged } )

        Nothing ->
            ( model, Cmd.none )


isUlikVisible : Model -> UlikWeselny -> Bool
isUlikVisible model ulik =
    (model.ulikFilter == "all" || ulik.state == model.ulikFilter)
        && (not model.ulikActionRequiredOnly || not (List.isEmpty (ulikAttentionReasons model.currentDate ulik)))


isApiaryVisible : Model -> Apiary -> Bool
isApiaryVisible model apiary =
    (model.enablePasieczyskaTowarowe || apiary.apiaryType /= "towarowe")
        && (model.enableTrutowiska || apiary.apiaryType /= "trutowisko")
        && (model.apiaryFilter == "all" || apiary.apiaryType == model.apiaryFilter)


findIndex : (a -> Bool) -> List a -> Maybe Int
findIndex predicate items =
    items
        |> List.indexedMap Tuple.pair
        |> List.filter (\( _, item ) -> predicate item)
        |> List.head
        |> Maybe.map Tuple.first


periodFromString : String -> Performance.Period
periodFromString value =
    case value of
        "last30" -> Performance.Last30
        "currentSeason" -> Performance.CurrentSeason
        "allTime" -> Performance.AllTime
        _ -> Performance.Last90


moveById : (a -> String) -> String -> String -> Bool -> List a -> List a
moveById getId draggedId targetId after items =
    if draggedId == targetId || not (List.any (\item -> getId item == draggedId) items) || not (List.any (\item -> getId item == targetId) items) then
        items

    else
        let
            dragged =
                List.filter (\item -> getId item == draggedId) items |> List.head

            remaining =
                List.filter (\item -> getId item /= draggedId) items

            insert item =
                let
                    ( before, targetAndRest ) =
                        splitBeforeId getId targetId remaining
                in
                if after then
                    case targetAndRest of
                        target :: rest ->
                            before ++ [ target, item ] ++ rest

                        [] ->
                            items

                else
                    before ++ item :: targetAndRest
        in
        Maybe.withDefault items (Maybe.map insert dragged)


splitBeforeId : (a -> String) -> String -> List a -> ( List a, List a )
splitBeforeId getId targetId items =
    case items of
        [] ->
            ( [], [] )

        item :: rest ->
            if getId item == targetId then
                ( [], items )

            else
                let
                    ( before, after ) =
                        splitBeforeId getId targetId rest
                in
                ( item :: before, after )


replaceVisibleItems : (a -> String) -> List a -> List a -> List a -> List a
replaceVisibleItems getId visible reordered allItems =
    let
        isVisible item =
            List.any (\shown -> getId shown == getId item) visible

        step item ( remaining, result ) =
            if isVisible item then
                case remaining of
                    next :: rest ->
                        ( rest, result ++ [ next ] )

                    [] ->
                        ( remaining, result ++ [ item ] )

            else
                ( remaining, result ++ [ item ] )
    in
    List.foldl step ( reordered, [] ) allItems |> Tuple.second


normalizeOrder : (a -> Int -> a) -> List a -> List a
normalizeOrder setOrder items =
    List.indexedMap (\index item -> setOrder item index) items


moveKorpusBefore : String -> String -> List Korpus -> List Korpus
moveKorpusBefore draggedId targetId korpusy =
    if draggedId == targetId then
        korpusy

    else
        let
            maybeDragged =
                List.head (List.filter (\k -> k.id == draggedId) korpusy)

            targetExists =
                List.any (\k -> k.id == targetId) korpusy
        in
        case maybeDragged of
            Just dragged ->
                if targetExists then
                    insertKorpusBefore targetId dragged (List.filter (\k -> k.id /= draggedId) korpusy)

                else
                    korpusy

            Nothing ->
                korpusy


moveKorpusAfter : String -> String -> List Korpus -> List Korpus
moveKorpusAfter draggedId targetId korpusy =
    if draggedId == targetId then
        korpusy

    else
        let
            maybeDragged =
                List.head (List.filter (\k -> k.id == draggedId) korpusy)

            targetExists =
                List.any (\k -> k.id == targetId) korpusy
        in
        case maybeDragged of
            Just dragged ->
                if targetExists then
                    insertKorpusAfter targetId dragged (List.filter (\k -> k.id /= draggedId) korpusy)

                else
                    korpusy

            Nothing ->
                korpusy


deleteKorpus : String -> List Korpus -> List Korpus
deleteKorpus targetId korpusy =
    if List.length korpusy <= 1 then
        korpusy

    else
        List.filter (\k -> k.id /= targetId) korpusy


toggleKorpusQueen : String -> List Korpus -> List Korpus
toggleKorpusQueen targetId korpusy =
    List.map
        (\k ->
            if k.id == targetId then
                { k | hasQueen = not k.hasQueen }

            else
                k
        )
        korpusy


toggleKorpusExcluder : String -> List Korpus -> List Korpus
toggleKorpusExcluder targetId korpusy =
    List.map
        (\k ->
            if k.id == targetId then
                { k | hasExcluderAbove = not k.hasExcluderAbove }

            else
                k
        )
        korpusy


toggleKorpusFoil : String -> List Korpus -> List Korpus
toggleKorpusFoil targetId korpusy =
    List.map
        (\k ->
            if k.id == targetId then
                { k | hasFoilAbove = not k.hasFoilAbove }

            else
                k
        )
        korpusy


toggleKorpusEntrance : String -> List Korpus -> List Korpus
toggleKorpusEntrance targetId korpusy =
    List.map
        (\k ->
            if k.id == targetId then
                { k | hasOpenEntrance = not k.hasOpenEntrance }

            else
                k
        )
        korpusy


updateKorpusyForHive : String -> String -> List Korpus -> Model -> ( Model, Cmd Msg )
updateKorpusyForHive apiaryId hiveId newKorpusy model =
    let
        updatedHives =
            List.map
                (\h ->
                    if h.id == hiveId then
                        { h | korpusy = newKorpusy }

                    else
                        h
                )
                model.hives

        updatedHive =
            List.head (List.filter (\h -> h.id == hiveId) updatedHives)
    in
    case updatedHive of
        Just h ->
            ( { model | hives = updatedHives }
            , jsUpdateHiveFull { apiaryId = apiaryId, hiveId = hiveId, fields = Encode.object [ ( "korpusy", encodeKorpusy h.korpusy ) ] }
            )

        Nothing ->
            ( { model | hives = updatedHives }, Cmd.none )
