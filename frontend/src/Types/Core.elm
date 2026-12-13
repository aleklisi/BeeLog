module Types.Core exposing (..)

import Browser
import Browser.Navigation as Nav
import Dict exposing (Dict)
import Json.Decode as Decode
import Types.QueenRearing as QR
import Types.Todo exposing (TodoItem)
import Url


type alias User =
    { uid : String
    , email : String
    }


type alias PublicProfile =
    { slug : String
    , displayName : String
    , descriptionMarkdown : String
    , photoDataUrl : String
    , addressText : String
    , phone : String
    , published : Bool
    }


type alias ApiaryMapLocation =
    { slug : String
    , displayName : String
    , addressText : String
    , lat : Float
    , lng : Float
    }


type alias ApiaryMapSnapshot =
    { locations : List ApiaryMapLocation
    , pending : Int
    , failed : Int
    }


type Language
    = PL
    | EN


languageFromString : String -> Language
languageFromString value =
    if String.toLower value == "en" then
        EN

    else
        PL


languageToString : Language -> String
languageToString language =
    case language of
        PL ->
            "pl"

        EN ->
            "en"


type alias Queen =
    { hasOpalit : Bool
    , color : String
    , number : String
    }


type alias Korpus =
    { id : String
    , hasQueen : Bool
    , hasExcluderAbove : Bool
    , hasFoilAbove : Bool
    , hasOpenEntrance : Bool
    }


type alias Hive =
    { id : String
    , apiaryId : String
    , name : String
    , hiveType : String
    , frameType : String
    , broodFrameType : String
    , broodFrameCount : Int
    , maxBroodFrames : Int
    , hasSuper : Bool
    , superFrameType : String
    , superCount : Int
    , superFrameCount : Int
    , maxSuperFrames : Int
    , nfcLink : String
    , queen : Queen
    , pollenTrap : String
    , order : Int
    , korpusy : List Korpus
    , usesWorkFrame : Bool
    , workFrameEnabledAt : String
    , lastWorkFrameSection : Int
    , lastWorkFrameCutDate : String
    , breedingEvaluationEnabled : Bool
    , varroaMonitoringEnabled : Bool
    }


type UlikState
    = Bezmatek
    | ZMatecznikiem
    | MatkaWygryziona
    | MatkaCzerwi
    | PustyUlik
    | PotentiallyUnmated
    | PotentiallyMatedLaying


type alias UlikQueen =
    { breedLine : String
    , hasOpalit : Bool
    , color : String
    , number : String
    }


type alias UlikHistoryEntry =
    { timestamp : String
    , prevState : String
    , state : String
    , description : String
    , breedLine : String
    , expectedHatchDate : String
    , expectedMatingDate : String
    , hasOpalit : Bool
    , color : String
    , number : String
    }


type alias UlikWeselny =
    { id : String
    , apiaryId : String
    , name : String
    , hiveType : String
    , hasQueen : Bool
    , queen : UlikQueen
    , state : String
    , expectedHatchDate : String
    , expectedMatingDate : String
    , queenIntroducedAt : Maybe String
    , nfcLink : String
    , order : Int
    , history : List UlikHistoryEntry
    }


type alias Note =
    { id : String
    , text : String
    , authorId : String
    , authorEmail : String
    , timestamp : String
    , timestampEpoch : Int
    , timestampDate : String
    , tags : List String
    }


type alias Apiary =
    { id : String
    , name : String
    , apiaryType : String
    , adminId : String
    , nfcLink : String
    , order : Int
    , hiveCount : Int
    , ulikCount : Int
    , ulikStateCounts : Dict String Int
    , frameTypeCounts : Dict String Int
    , uliki : List UlikWeselny
    , hives : List Hive
    , varroaMonitoringMethod : String
    }


type OrderCollection
    = Apiaries
    | CommercialHives
    | MatingHives


type alias UserSettings =
    { frameTypes : List String
    , ulikTypes : List String
    , breedLines : List String
    , darkMode : Bool
    , hatchingToMatingDays : Int
    , maxUlikHistoryLimit : Int
    , enableTrutowiska : Bool
    , enablePasieczyskaTowarowe : Bool
    , enableQueenRearing : Bool
    , enableBreedingEvaluation : Bool
    , defaultGraftCount : Int
    , starterDurationDays : Int
    , isolationDay : Int
    , emergenceDay : Int
    , language : Language
    , trelloApiKey : String
    , trelloToken : String
    , trelloBoardUrl : String
    , trelloBoardId : String
    , trelloListId : String
    , trelloListStarterId : String
    , trelloListFinisherId : String
    , trelloListIncubatorId : String
    , trelloListCompletedId : String
    , enableVarroaMonitoring : Bool
    }


type AuthState
    = LoggedOut
    | LoggedIn User


type alias CombinePopupState =
    { sourceBatchId : String
    , selectedTargetId : Maybe String
    , acceptedCountInput : String
    }


type ViewState
    = LoginView
    | ApiariesView
    | MatingApiariesView
    | CommercialApiariesView
    | TodoView
    | QueenRearingView
    | QueenRearingBatchView String
    | QueenRearingResourcesView
    | QueenResourceDetailView { kind : String, id : String }
    | HiveListView { apiaryId : String, apiaryName : String }
    | HiveDetailView { apiaryId : String, hiveId : String, hiveName : String }
    | UlikListView { apiaryId : String, apiaryName : String }
    | UlikDetailView { apiaryId : String, ulikId : String, ulikName : String }
    | SettingsView
    | PerformanceView
    | PublicLandingView
    | PublicProfileView String
    | PublicDirectoryView


type QueenRearingSubView
    = QRSubViewList
    | QRSubViewCalendar
    | QRSubViewAnalytics
    | QRSubViewExport
    | QRSubViewAvailability


type CommercialHiveSubView
    = CHSubViewHives
    | CHSubViewVarroa


type UlikModalType
    = ModalPoddajMatecznik
    | ModalPoddajMatkeNieunasiennioną
    | ModalZaopalitkuj


type PendingDeepLink
    = PendingHive { apiaryId : String, hiveId : String }
    | PendingUlik { apiaryId : String, ulikId : String }
    | PendingApiary String
    | PendingBreedingFrame String


type SettingsSection
    = SectionPublicProfile
    | SectionOgolne
    | SectionPasieczyskaTowarowe
    | SectionTrutowiska
    | SectionQueenRearing
    | SectionBreederQueens
    | SectionStarters
    | SectionFinishers
    | SectionBreedingFrames
    | SectionPrywatnosc


type alias Model =
    { authState : AuthState
    , viewState : ViewState
    , key : Maybe Nav.Key
    , url : Url.Url
    , apiaries : List Apiary
    , apiariesLoaded : Bool
    , hives : List Hive
    , hivesHasMore : Bool
    , ulikiHasMore : Bool
    , notesHasMore : Bool
    , draggedKorpusId : Maybe String
    , draggedOrderItem : Maybe { collection : OrderCollection, apiaryId : String, id : String }
    , suppressCardClick : Bool
    , uliki : List UlikWeselny
    , notes : List Note
    , notesByHive : Dict String (List Note)
    , performanceTab : String
    , performancePeriod : String
    , performanceApiaryId : Maybe String
    , performanceCacheKey : String
    , errorMessage : Maybe String
    , successMessage : Maybe String
    , darkMode : Bool
    , language : Language
    , publicProfile : Maybe PublicProfile
    , publicProfileSlugInput : String
    , publicProfileNameInput : String
    , publicProfileDescriptionInput : String
    , publicProfileAddressInput : String
    , publicProfilePhoneInput : String
    , publicProfilePublishedInput : Bool
    , publicProfileLoading : Bool
    , publicProfileError : Maybe String
    , publicDirectory : List PublicProfile
    , publicDirectoryLoading : Bool
    , publicDirectoryError : Maybe String
    , publicDirectoryMapLocations : List ApiaryMapLocation
    , publicDirectoryMapPending : Int
    , publicDirectoryMapFailed : Int
    , publicProfilePhotoInput : String
    , publicProfilePhotoChanged : Bool
    , publicProfileMarkdownHtml : String
    , confirmPublicProfileSlugChange : Bool
    , showPrivacyPolicy : Bool
    , consentDecided : Bool
    , consentAnalytics : Bool
    , pendingDeepLink : Maybe PendingDeepLink
    , showNewApiaryModal : Bool
    , newApiaryName : String
    , newApiaryType : String
    , showEditApiaryModal : Maybe Apiary
    , editApiaryNameInput : String
    , editApiaryVarroaMethodInput : String
    , webNfcSupported : Bool
    , baseUrl : String
    , nfcOperation : String
    , showDeleteApiaryModal : Maybe Apiary
    , showNewHiveModal : Bool
    , newHiveName : String
    , newHiveType : String
    , newHiveFrameType : String
    , newHiveBroodFrameType : String
    , newHiveBroodFrameCount : Int
    , newHiveMaxBroodFrames : Int
    , newHiveHasSuper : Bool
    , newHiveSuperFrameType : String
    , newHiveSuperCount : Int
    , newHiveSuperFrameCount : Int
    , newHiveMaxSuperFrames : Int
    , showNewUlikModal : Bool
    , newUlikName : String
    , newUlikHiveType : String
    , newNoteText : String
    , noteTagFilter : Maybe String
    , noteTagPickerNoteId : Maybe String
    , workFrameCutDate : String
    , workFrameSelectedSection : Int
    , workFrameError : Maybe String
    , workFrameSaving : Bool
    , isDictating : Bool
    , dictationContext : Maybe { apiaryId : String, hiveId : String, authorId : String, authorEmail : String }
    , editingNoteId : Maybe String
    , editNoteText : String
    , showRenameHiveModal : Maybe { apiaryId : String, hiveId : String, hiveName : String }
    , renameHiveInput : String
    , showDeleteHiveModal : Maybe { apiaryId : String, hiveId : String, hiveName : String }
    , showRenameUlikModal : Maybe { apiaryId : String, ulikId : String, ulikName : String }
    , renameUlikInput : String
    , showDeleteUlikModal : Maybe { apiaryId : String, ulikId : String, ulikName : String }
    , showMoveUlikModal : Maybe { sourceApiaryId : String, ulikId : String, ulikName : String }
    , moveUlikTargetApiaryId : String
    , currentDate : String
    , currentEpoch : Int
    , apiaryFilter : String
    , ulikFilter : String
    , ulikActionRequiredOnly : Bool
    , frameTypes : List String
    , newFrameTypeInput : String
    , ulikTypes : List String
    , newUlikTypeInput : String
    , breedLines : List String
    , newBreedLineInput : String
    , hatchingToMatingDays : Int
    , maxUlikHistoryLimit : Int
    , enableTrutowiska : Bool
    , enablePasieczyskaTowarowe : Bool
    , enableQueenRearing : Bool
    , enableBreedingEvaluation : Bool
    , defaultGraftCount : Int
    , starterDurationDays : Int
    , isolationDay : Int
    , emergenceDay : Int
    , trelloApiKey : String
    , trelloToken : String
    , trelloBoardUrl : String
    , trelloBoardId : String
    , trelloListId : String
    , trelloListStarterId : String
    , trelloListFinisherId : String
    , trelloListIncubatorId : String
    , trelloListCompletedId : String
    , trelloBoards : List { id : String, name : String }
    , trelloLists : List { id : String, name : String }
    , trelloBusy : Bool
    , trelloExportingBatchId : Maybe String
    , menuExpanded : Bool
    , previousPrimaryView : Maybe ViewState
    , viewHistory : List ViewState
    , todoItems : List Types.Todo.TodoItem
    , todoTotalCount : Int
    , todoUrgentCount : Int
    , todoLoaded : Bool
    , queenRearingData : QR.QueenRearingData
    , queenRearingLoaded : Bool
    , queenRearingSubView : QueenRearingSubView
    , queenRearingCalendarWeekOffset : Int
    , queenRearingBatchSearch : String
    , queenRearingBatchStatusFilter : String
    , queenRearingAnalyticsStartDate : String
    , queenRearingAnalyticsEndDate : String
    , queenRearingAnalyticsBreederId : String
    , queenRearingAvailabilityStartDate : String
    , queenRearingAvailabilityEndDate : String
    , queenRearingAvailabilitySelectedLines : List String
    , queenRearingAvailabilityExpandedRows : List String
    , queenRearingAvailabilityRangeNotice : Maybe { wasClamped : Bool, wasNormalized : Bool }
    , queenRearingForm : Dict String String
    , breedingEvaluationForm : Dict String String
    , breedingEvaluationHoneyFlows : List BreedingHoneyFlow
    , breedingEvaluationErrors : Dict String String
    , breedingEvaluationSaving : Bool
    , breedingExportDialog : Maybe BreedingExportDialog
    , breedingExportBusy : Bool
    , combinePopup : Maybe CombinePopupState
    , editingQueenResource : Maybe { kind : String, id : String }
    , expandedSettingsSections : List SettingsSection
    , expandedHiveSections : List String
    , showAccountDeletion : Bool
    , deletionPhrase : String
    , deletionError : Maybe String
    , deletionBusy : Bool
    , activeUlikModal : Maybe { apiaryId : String, ulikId : String, modalType : UlikModalType }
    , modalBreedLine : String
    , modalHatchDate : String
    , modalIntroducedDate : String
    , modalIsOpalitkovana : String
    , modalOpalitColor : String
    , modalOpalitNumber : String
    , ulikIntroDateError : Maybe String
    , zapotrzebowanieLiczbaMatek : String
    , zapotrzebowanieTryb : String
    , zapotrzebowanieGrupa : Bool
    , zapotrzebowaniePunc : Bool
    , zapotrzebowanieExpanded : Bool
    , zapotrzebowanieWynik : List ZapotrzebowanieEntry
    , zapotrzebowanieSearched : Bool
    , zapotrzebowanieBlad : Maybe String
    , enableVarroaMonitoring : Bool
    , commercialHiveSubView : CommercialHiveSubView
    , varroaSelectedHiveId : Maybe String
    , varroaChartDateFrom : String
    , varroaChartDateTo : String
    , varroaMeasurements : List { hiveId : String, hiveName : String, measurements : List { date : String, result : Float } }
    , varroaLoading : Bool
    , varroaError : Maybe String
    , varroaFormInsertionDate : String
    , varroaFormRemovalDate : String
    , varroaFormMiteCount : String
    , varroaFormBeeCount : Int
    , varroaFormResultPreview : String
    , varroaFormError : Maybe String
    , varroaIgnoredCount : Int
    , varroaLoadedApiaryId : Maybe String
    }


type alias BreedingHoneyFlow =
    { name : String
    , kg : String
    }


type alias BreedingExportGroup =
    { apiaryId : String
    , apiaryName : String
    , hiveId : String
    , hiveName : String
    , notes : List Note
    }


type alias BreedingExportPayload =
    { scope : String
    , groups : List BreedingExportGroup
    }


type alias BreedingExportDialog =
    { scope : String
    , apiaryId : String
    , hiveId : String
    , hiveName : String
    , from : String
    , to : String
    , error : Maybe String
    , returnFocusTestId : String
    }


type alias ZapotrzebowanieEntry =
    { ulikId : String
    , ulikName : String
    , apiaryId : String
    , reason : String
    , breedLine : String
    }


type Msg
    = LinkClicked Browser.UrlRequest
    | UrlChanged Url.Url
    | ClickLogout
    | PublicProfileReceived (Result String (Maybe PublicProfile))
    | PublicDirectoryReceived (Result String (List PublicProfile))
    | ApiaryMapLocationsReceived (Result String ApiaryMapSnapshot)
    | OwnerProfileReceived (Result String (Maybe PublicProfile))
    | PublicProfileInput String String
    | PublicProfilePublishedChanged Bool
    | SavePublicProfile
    | DeletePublicProfile
    | ConfirmPublicProfileSlugChange
    | PublicProfilePhotoProcessed (Result String String)
    | NavigatePublicPath String
    | CancelPublicProfileSlugChange
    | CopyPublicProfileLink
    | ToggleDarkMode
    | ChangeLanguage Language
    | ToggleEnableTrutowiska
    | ToggleEnablePasieczyskaTowarowe
    | ToggleEnableQueenRearing
    | ToggleEnableBreedingEvaluation
    | BreedingEvaluationInput String String
    | SaveBreedingEvaluation String String String String
    | ToggleBreedingDisease String Bool
    | AddBreedingHoneyFlow
    | RemoveBreedingHoneyFlow Int
    | UpdateBreedingHoneyFlow Int String String
    | BreedingEvaluationSaved { apiaryId : String, hiveId : String }
    | OpenBreedingExport String String String String String
    | UpdateBreedingExportDate String String
    | CloseBreedingExport
    | ConfirmBreedingExport
    | BreedingExportNotesReceived (Result String BreedingExportPayload)
    | ToggleMainMenu
    | QueenRearingDataReceived (Result String QR.QueenRearingData)
    | ExportQueenRearingSeries
    | ExportQueenRearingResources
    | ExportQueenRearingAvailability
    | QueenRearingInput String String
    | SaveQueenResource String
    | CancelQueenResourceEdit
    | EditQueenResource String String
    | DeleteQueenResource String String
    | CreatePlannedRearingBatch
    | StartRearingBatch String
    | AssignRearingBatchResources String
    | TransitionRearingBatch String String
    | DeleteRearingBatch String
    | ShowCombinePopup String
    | HideCombinePopup
    | SelectCombineTarget String
    | SetCombineAcceptedCount String
    | CombineBatches String String
    | SaveBatchNotes String
    | SetQueenRearingSubView QueenRearingSubView
    | ChangeQueenRearingCalendarWeek Int
    | ResetQueenRearingCalendarWeek
    | SetQueenRearingBatchSearch String
    | SetQueenRearingBatchStatusFilter String
    | ResetQueenRearingBatchFilters
    | SetQueenRearingAnalyticsStartDate String
    | SetQueenRearingAnalyticsEndDate String
    | SetQueenRearingAnalyticsBreederId String
    | ResetQueenRearingAnalyticsFilters
    | SetQueenRearingAvailabilityStartDate String
    | SetQueenRearingAvailabilityEndDate String
    | ToggleQueenRearingAvailabilityLine String
    | ClearQueenRearingAvailabilityLines
    | ResetQueenRearingAvailabilityFilters
    | ToggleQueenRearingAvailabilityRow String
    | ToggleSettingsSection SettingsSection
    | ToggleHiveSection String
    | OpenPrivacyPolicy
    | ClosePrivacyPolicy
    | SetConsent { necessary : Bool, analytics : Bool }
    | ToggleConsentAnalytics
    | OpenAccountDeletion
    | CloseAccountDeletion
    | UpdateDeletionPhrase String
    | SubmitAccountDeletion
    | AccountDeletionFinished (Result String String)
    | UpdateQueenSetting String String
    | AuthStateUpdated { uid : String, email : String }
    | HashChanged String
    | CurrentDateReceived String
    | CurrentEpochReceived Int
    | UserSettingsReceived (Result String UserSettings)
    | LoadApiariesData String
    | LoadApiariesDetails
    | HivesHasMoreChanged Bool
    | UlikiHasMoreChanged Bool
    | NotesHasMoreChanged Bool
    | LoadMoreHives
    | LoadMoreUliki
    | LoadMoreNotes
    | ApiariesDecoded (Result String (List Apiary))
    | NavigateTo ViewState
    | NavigateBack ViewState
    | OpenPerformance String (Maybe String)
    | SetPerformanceTab String
    | SetPerformancePeriod String
    | ExportPerformanceCsv
    | OpenNewApiaryModal
    | CloseNewApiaryModal
    | UpdateNewApiaryName String
    | UpdateNewApiaryType String
    | SubmitCreateApiary
    | OpenEditApiaryModal Apiary
    | CloseEditApiaryModal
    | UpdateEditApiaryNameInput String
    | UpdateEditApiaryVarroaMethodInput String
    | CopyApiaryNfcLink
    | WriteApiaryNfcLink
    | WebNfcSupportChanged Bool
    | NfcOperationChanged String
    | SubmitUpdateApiary
    | OpenDeleteApiaryModal Apiary
    | CloseDeleteApiaryModal
    | SubmitDeleteApiary String
    | SetApiaryFilter String
    | SetUlikFilter String
    | ToggleUlikActionRequiredOnly
    | UpdateNewFrameTypeInput String
    | AddFrameType String
    | RemoveFrameType String
    | UpdateNewUlikTypeInput String
    | AddUlikType String
    | RemoveUlikType String
    | UpdateNewBreedLineInput String
    | AddBreedLine String
    | RemoveBreedLine String
    | UpdateHatchingToMatingDaysInput String
    | UpdateMaxUlikHistoryLimitInput String
    | HivesDecoded (Result String (List Hive))
    | OpenNewHiveModal
    | CloseNewHiveModal
    | UpdateNewHiveName String
    | UpdateNewHiveType String
    | UpdateNewHiveFrameType String
    | UpdateNewHiveBroodFrameType String
    | UpdateNewHiveBroodFrameCount Int
    | UpdateNewHiveMaxBroodFrames Int
    | UpdateNewHiveHasSuper Bool
    | UpdateNewHiveSuperFrameType String
    | UpdateNewHiveSuperCount Int
    | UpdateNewHiveSuperFrameCount Int
    | UpdateNewHiveMaxSuperFrames Int
    | SubmitCreateHive String
    | UpdateHiveField String String String String
    | AddKorpusAbove String String String
    | AddKorpusBelow String String String
    | AddKorpusBetween String String Int
    | DeleteKorpus String String String
    | ToggleKorpusQueen String String String
    | ToggleKorpusExcluder String String String
    | ToggleKorpusFoil String String String
    | ToggleKorpusEntrance String String String
    | StartKorpusDrag String
    | MoveKorpusByKeyboard String String String Int
    | DropKorpusOn String String String
    | DropKorpusAfter String String String
    | EndKorpusDrag
    | KorpusDropReceived Decode.Value
    | StartOrderDrag OrderCollection String String
    | MoveCommercialHiveByKeyboard String String Int
    | OrderDragOver OrderCollection String String
    | EndOrderDrag
    | OrderDropReceived Decode.Value
    | NavigateCard ViewState
    | ResetCardClickSuppression
    | NoOp
    | UlikiDecoded (Result String (List UlikWeselny))
    | OpenNewUlikModal
    | CloseNewUlikModal
    | UpdateNewUlikName String
    | UpdateNewUlikHiveType String
    | SubmitCreateUlik String
    | UpdateUlikField String String String String
    | UpdateUlikQueenIntroducedAt String String (Maybe String)
    | OpenUlikModal String String UlikModalType
    | CloseUlikModal
    | UpdateModalBreedLine String
    | UpdateModalHatchDate String
    | UpdateModalIntroducedDate String
    | UpdateModalIsOpalitkovana String
    | UpdateModalOpalitColor String
    | UpdateModalOpalitNumber String
    | SubmitUlikModal String String UlikModalType
    | TransitionUlikState String String UlikState
    | NotesDecoded (Result String { apiaryId : String, hiveId : String, notes : List Note })
    | UpdateNewNoteText String
    | StartSpeechDictation String String String String
    | SpeechResultReceived String
    | SpeechRecognitionEnded
    | SubmitSaveNote String String String String String
    | StartEditNote Note
    | CancelEditNote
    | UpdateEditNoteText String
    | SubmitUpdateNote String String String
    | SubmitDeleteNote String String String
    | ToggleNoteTagPicker String
    | AddTagToNote String String String String
    | RemoveTagFromNote String String String String
    | SetNoteTagFilter (Maybe String)
    | ToggleWorkFrame String String
    | UpdateWorkFrameCutDate String
    | UpdateWorkFrameSection Int
    | CutWorkFrameSection String String
    | WorkFrameCutSaved { apiaryId : String, hiveId : String, section : Int, cutDate : String }
    | OpenRenameHiveModal String Hive
    | CloseRenameHiveModal
    | UpdateRenameHiveInput String
    | SubmitRenameHive String String
    | OpenDeleteHiveModal String Hive
    | CloseDeleteHiveModal
    | SubmitDeleteHive String String
    | OpenRenameUlikModal String UlikWeselny
    | CloseRenameUlikModal
    | UpdateRenameUlikInput String
    | SubmitRenameUlik String String
    | OpenDeleteUlikModal String UlikWeselny
    | CloseDeleteUlikModal
    | SubmitDeleteUlik String String
    | OpenMoveUlikModal String UlikWeselny
    | CloseMoveUlikModal
    | SelectMoveUlikTargetApiary String
    | SubmitMoveUlik String String String
    | UpdatePollenTrap String String String
    | CopyText String
    | SubmitHiveSnapshot String String User
    | HandleError String
    | SuccessMessageReceived String
    | ClearMessages
    | UpdateTrelloSetting String String
    | FetchTrelloBoards
    | TrelloBoardsReceived (Result String (List { id : String, name : String }))
    | TrelloListsReceived (Result String (List { id : String, name : String }))
    | ExportBatchToTrello String
    | TrelloExportResult (Result String { batchId : String, cardId : String, cardUrl : String, listId : String })
    | UpdateZapotrzebowanieLiczbaMatek String
    | SetZapotrzebowanieTryb String
    | ToggleZapotrzebowanieGrupa
    | ToggleZapotrzebowaniePunc
    | ZapotrzebowanieSearch
    | ToggleZapotrzebowanieSection
    | ToggleEnableVarroaMonitoring
    | ToggleVarroaSubView String CommercialHiveSubView
    | VarroaMeasurementsReceived (Result String { apiaryId : String, hives : List { hiveId : String, hiveName : String, measurements : List { date : String, result : Float } }, ignoredCount : Int })
    | VarroaLoadMeasurements
    | VarroaLoadMeasurementsFinished
    | VarroaMeasurementError String
    | UpdateVarroaFormInsertionDate String
    | UpdateVarroaFormRemovalDate String
    | UpdateVarroaFormMiteCount String
    | UpdateVarroaFormBeeCount Int
    | UpdateVarroaFormResultPreview String
    | SetApiaryVarroaMethod String String
    | SelectVarroaHive String
    | ClearVarroaSelection
    | UpdateVarroaChartDateFrom String
    | UpdateVarroaChartDateTo String
    | ClearVarroaChartDateRange
    | SaveVarroaMeasurement String String
    | VarroaMeasurementSaved { apiaryId : String, hiveId : String }
    | RefreshVarroaMeasurements
