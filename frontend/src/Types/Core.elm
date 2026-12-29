module Types.Core exposing (..)

import Browser
import Browser.Navigation as Nav
import Dict exposing (Dict)
import Feeding.Record exposing (FeedingFormInput, WinteringFormInput)
import Json.Decode as Decode
import Types.Hive exposing (..)
import Types.Language exposing (..)
import Types.Note exposing (..)
import Types.QueenRearing as QR
import Types.Todo exposing (TodoItem)
import Types.Ulik exposing (..)
import Types.User exposing (..)
import Types.Weather exposing (WeatherResponse)
import Url
import Varroa.Thresholds as VarroaThresholds
import Varroa.TreatmentForm as VarroaTreatmentForm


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
     , pollenBottomTrapIntervalDays : Int
     , pollenTopTrapIntervalDays : Int
     , pollenTrappingEnabled : Bool
     }

type OrderCollection
    = Apiaries
    | CommercialHives
    | MatingHives

type alias UlikType =
    { name : String
    , chambers : Int
    }

type alias UserSettings =
    { frameTypes : List String
    , ulikTypes : List UlikType
    , breedLines : List String
    , darkMode : Bool
    , hatchingToMatingDays : Int
    , maxUlikHistoryLimit : Int
    , enableTrutowiska : Bool
    , enablePasieczyskaTowarowe : Bool
    , enableQueenRearing : Bool
    , enableBreedingEvaluation : Bool
    , enableFeedingWintering : Bool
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
    , enablePollenTrapping : Bool
    , varroaThresholds : VarroaThresholds.Thresholds
    }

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
    | AccessDeniedView
    | AccessConfigErrorView

type QueenRearingSubView
    = QRSubViewList
    | QRSubViewCalendar
    | QRSubViewAnalytics
    | QRSubViewExport
    | QRSubViewAvailability

type QueenRearingResourcesTab
    = QRResourcesTabBreederQueens
    | QRResourcesTabStarters
    | QRResourcesTabFinishers
    | QRResourcesTabBreedingFrames

type CommercialHiveSubView
    = CHSubViewHives
    | CHSubViewVarroa
    | CHSubViewPollen
    | CHSubViewSettings
    | CHSubViewZbor
    | CHSubViewKarmienie
    | CHSubViewGroupActions

type MatingSubView
    = MatingSubViewUliki
    | MatingSubViewSettings

type HiveDetailTab
    = StateTab
    | QueenTab
    | WorkFrameTab
    | VarroaTab
    | VarroaTreatmentTab
    | EvaluationTab
    | PollenTab
    | FeedingWinteringTab
    | SettingsTab

type UlikDetailTab
    = UlikMainTab
    | UlikSettingsTab

type HiveSpecialNotesStatus
    = SpecialNotesNotLoaded
    | SpecialNotesLoading
    | SpecialNotesLoaded (List Note)
    | SpecialNotesFailed String

type UlikModalType
    = ModalPoddajMatecznik
    | ModalPoddajMatkeNieunasiennioną
    | ModalZaopalitkuj

type PendingDeepLink
    = PendingHive { apiaryId : String, hiveId : String }
    | PendingUlik { apiaryId : String, ulikId : String }
    | PendingApiary String
    | PendingBreedingFrame String

type SettingsTab
    = TabPublicProfile
    | TabGeneral
    | TabCommercialApiaries
    | TabVarroaMonitoring
    | TabMatingApiaries
    | TabQueenRearing

type alias ShellModel =
    { authState : AuthState
    , authResolved : Bool
    , viewState : ViewState
    , key : Maybe Nav.Key
    , url : Url.Url
    , draggedOrderItem : Maybe { collection : OrderCollection, apiaryId : String, id : String }
    , suppressCardClick : Bool
    , errorMessage : Maybe String
    , successMessage : Maybe String
    , darkMode : Bool
    , language : Language
    , showPrivacyPolicy : Bool
    , consentDecided : Bool
    , consentAnalytics : Bool
    , isOffline : Bool
    , hasPendingWrites : Bool
    , swUpdateAvailable : Bool
    , pendingDeepLink : Maybe PendingDeepLink
    , webNfcSupported : Bool
    , baseUrl : String
    , nfcOperation : String
    , currentDate : String
    , currentEpoch : Int
    , menuExpanded : Bool
    , previousPrimaryView : Maybe ViewState
    , viewHistory : List ViewState
    , expandedHiveSections : List String
    , accessEmail : String
    , accessAdminEmail : String
    }

type alias DataModel =
    { apiaries : List Apiary
    , apiariesLoaded : Bool
    , hives : List Hive
    , hivesHasMore : Bool
    , ulikiHasMore : Bool
    , notesHasMore : Bool
    , uliki : List UlikWeselny
    , notes : List Note
    , notesByHive : Dict String (List Note)
    , queenRearingData : QR.QueenRearingData
    , queenRearingLoaded : Bool
    }

type alias ConfigModel =
    { frameTypes : List String
    , ulikTypes : List UlikType
    , breedLines : List String
    , hatchingToMatingDays : Int
    , maxUlikHistoryLimit : Int
    , enableTrutowiska : Bool
    , enablePasieczyskaTowarowe : Bool
    , enableQueenRearing : Bool
    , enableBreedingEvaluation : Bool
    , enableFeedingWintering : Bool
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
    , enableVarroaMonitoring : Bool
    , enablePollenTrapping : Bool
    , varroaThresholds : VarroaThresholds.Thresholds
    }

type alias ApiaryListModel =
    { showNewApiaryModal : Bool
    , newApiaryName : String
    , newApiaryType : String
    , newApiaryError : Maybe String
    , showEditApiaryModal : Maybe Apiary
    , editApiaryNameInput : String
    , editApiaryVarroaMethodInput : String
    , editApiaryPollenBottomInput : String
    , editApiaryPollenTopInput : String
    , editApiaryPollenTrappingEnabled : Bool
    , editApiaryPollenError : Maybe String
    , editApiaryBulkPollenTrapInput : String
    , bulkPollenTrapConfirm : Maybe { apiaryId : String, trap : String, hiveCount : Int }
    , showDeleteApiaryModal : Maybe Apiary
    , apiaryFilter : String
    }

type alias HiveListModel =
    { showNewHiveModal : Bool
    , newHiveName : String
    , newHiveError : Maybe String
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
    , newHiveBreedLine : String
    , newHiveCustomBreedLine : String
    , showRenameHiveModal : Maybe { apiaryId : String, hiveId : String, hiveName : String }
    , renameHiveInput : String
    , showDeleteHiveModal : Maybe { apiaryId : String, hiveId : String, hiveName : String }
    }

type alias HiveDetailModel =
    { draggedKorpusId : Maybe String
    , newNoteText : String
    , draftNoteTags : List String
    , noteWeatherLoading : Bool
    , noteWeatherError : Maybe String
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
    , breedingEvaluationForm : Dict String String
    , breedingEvaluationHoneyFlows : List BreedingHoneyFlow
    , breedingEvaluationErrors : Dict String String
    , breedingEvaluationSaving : Bool
    , breedingExportDialog : Maybe BreedingExportDialog
    , breedingExportBusy : Bool
    , varroaTreatmentType : VarroaTreatmentForm.TreatmentType
    , varroaTreatmentDateFrom : String
    , varroaTreatmentDateTo : String
    , varroaTreatmentAmount : String
    , varroaTreatmentErrors : VarroaTreatmentForm.FormErrors
    , varroaTreatmentSaving : Bool
    , hiveDetailTab : HiveDetailTab
    , hiveSpecialNotesHiveId : String
    , hiveSpecialNotesKind : Maybe HiveDetailTab
    , hiveSpecialNotesStatus : HiveSpecialNotesStatus
    , actionPopup : Maybe ( HiveAction, String )
    , actionError : Maybe String
    , actionReturnFocusTestId : Maybe String
    }

type alias UlikListModel =
    { showNewUlikModal : Bool
    , newUlikName : String
    , newUlikError : Maybe String
    , newUlikHiveType : String
    , newUlikTypeChambers : Int
    , showRenameUlikModal : Maybe { apiaryId : String, ulikId : String, ulikName : String }
    , renameUlikInput : String
    , showDeleteUlikModal : Maybe { apiaryId : String, ulikId : String, ulikName : String }
    , showMoveUlikModal : Maybe { sourceApiaryId : String, ulikId : String, ulikName : String }
    , moveUlikTargetApiaryId : String
    , ulikFilter : String
    , ulikActionRequiredOnly : Bool
    , zapotrzebowanieLiczbaMatek : String
    , zapotrzebowanieTryb : String
    , zapotrzebowanieGrupa : Bool
    , zapotrzebowaniePunc : Bool
    , trutowskActiveTab : String
    , zapotrzebowanieWynik : List ZapotrzebowanieEntry
    , zapotrzebowanieSearched : Bool
    , zapotrzebowanieBlad : Maybe String
    }

type alias UlikDetailModel =
    { ulikDetailTab : UlikDetailTab
    , activeUlikChamber : Maybe String
    , activeUlikModal : Maybe { apiaryId : String, ulikId : String, modalType : UlikModalType }
    , modalBreedLine : String
    , modalHatchDate : String
    , modalIntroducedDate : String
    , modalIsOpalitkovana : String
    , modalOpalitColor : String
    , modalOpalitNumber : String
    , ulikIntroDateError : Maybe String
    }

type alias TodoModel =
    { todoItems : List Types.Todo.TodoItem
    , todoTotalCount : Int
    , todoUrgentCount : Int
    , todoLoaded : Bool
    , todoGroupByApiary : Bool
    }

type alias QueenRearingModel =
    { trelloExportingBatchId : Maybe String
    , queenRearingSubView : QueenRearingSubView
    , queenRearingResourcesTab : QueenRearingResourcesTab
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
    , combinePopup : Maybe CombinePopupState
    , editingQueenResource : Maybe { kind : String, id : String }
    }

type alias PerformanceModel =
    { performanceTab : String
    , performancePeriod : String
    , performanceApiaryId : Maybe String
    , performanceCacheKey : String
    }

type alias PublicProfileModel =
    { publicProfile : Maybe PublicProfile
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
    }

type alias SettingsModel =
    { newFrameTypeInput : String
    , newUlikTypeInput : String
    , newBreedLineInput : String
    , varroaThresholdDraft : List VarroaThresholds.DraftRow
    , varroaThresholdError : Maybe String
    , varroaThresholdNotice : Maybe String
    , varroaThresholdTablesExpanded : List String
    , trelloBoards : List { id : String, name : String }
    , trelloLists : List { id : String, name : String }
    , trelloBusy : Bool
    , activeSettingsTab : SettingsTab
    , showAccountDeletion : Bool
    , deletionPhrase : String
    , deletionError : Maybe String
    , deletionBusy : Bool
    }

type alias CommercialHiveModel =
    { commercialHiveSubView : CommercialHiveSubView
    , varroaSelectedHiveId : Maybe String
    , varroaChartDateFrom : String
    , varroaChartDateTo : String
    , varroaMeasurements : List { hiveId : String, hiveName : String, measurements : List { date : String, result : Float, method : String } }
    , varroaLoading : Bool
    , varroaError : Maybe String
    , varroaFormInsertionDate : String
    , varroaFormRemovalDate : String
    , varroaFormMiteCount : String
    , varroaFormBeeCount : Int
    , varroaFormResultPreview : String
    , varroaFormError : Maybe String
    , varroaWeatherLine : String
    , varroaWeatherLoading : Bool
    , varroaWeatherError : Maybe String
    , varroaIgnoredCount : Int
    , varroaLoadedApiaryId : Maybe String
    , varroaChartMethod : Maybe String
    , pollenFormDate : String
    , pollenFormGrams : String
    , pollenFormError : Maybe String
    , pollenSaving : Bool
    , pollenSelectedHiveId : Maybe String
    , pollenChartDateFrom : String
    , pollenChartDateTo : String
    , pollenCollections : List { hiveId : String, hiveName : String, entries : List { date : String, grams : Float } }
    , pollenLoading : Bool
    , pollenError : Maybe String
    , pollenLoadedApiaryId : Maybe String
    , harvestSelectedHiveId : Maybe String
    , harvestHiddenHiveIds : List String
    , harvestChartMode : String
    , harvestChartDateFrom : String
    , harvestChartDateTo : String
    , harvestCollections : List { hiveId : String, hiveName : String, entries : List { date : String, frames : Int } }
    , harvestLoading : Bool
    , harvestError : Maybe String
    , harvestLoadedApiaryId : Maybe String
    , feedingFormDate : String
    , feedingFormType : String
    , feedingFormAmount : String
    , feedingFormUnit : String
    , feedingFormNote : String
    , feedingFormError : Maybe String
    , feedingSaving : Bool
    , feedingSeason : String
    , feedingDateFrom : String
    , feedingDateTo : String
    , feedingWinteringFormDate : String
    , feedingWinteringStatus : String
    , feedingWinteringStrength : String
    , feedingWinteringCleansingFlightDate : String
    , feedingWinteringLossReason : String
    , feedingWinteringNote : String
    , feedingWinteringFormError : Maybe String
    , feedingWinteringSaving : Bool
    , winteringSeason : String
    , feedingNotesLoadedApiaryId : Maybe String
    , feedingNotesLoading : Bool
    , feedingLoadedHiveIds : List String
    , groupSelectedHiveIds : List String
    , groupActionType : String
    , groupDate : String
    , groupCommonType : String
    , groupAmount : String
    , groupUnit : String
    , groupDateTo : String
    , groupPerHiveValues : Dict String String
    , groupResults : Dict String (Result String ())
    , groupBusy : Bool
    , groupPendingHiveIds : List String
    , groupAttemptId : Int
    , groupError : Maybe String
    }

type alias MatingApiaryModel =
    { matingApiarySubView : MatingSubView
    }

type alias Model =
    { shell : ShellModel
    , data : DataModel
    , config : ConfigModel
    , apiaryList : ApiaryListModel
    , hiveList : HiveListModel
    , hiveDetail : HiveDetailModel
    , ulikList : UlikListModel
    , ulikDetail : UlikDetailModel
    , todo : TodoModel
    , queenRearing : QueenRearingModel
    , performance : PerformanceModel
    , publicProfile : PublicProfileModel
    , settings : SettingsModel
    , commercialHive : CommercialHiveModel
    , matingApiary : MatingApiaryModel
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


type HiveAction
    = OdkladBezMatki
    | OdkladZMatka
    | Zsyaniec
    | ScinanieMatecznikow
    | Miodobranie


hiveActionLabel : Language -> HiveAction -> String
hiveActionLabel language action =
    case ( language, action ) of
        ( PL, OdkladBezMatki ) ->
            "Odkład bez matki"

        ( EN, OdkladBezMatki ) ->
            "Split without queen"

        ( PL, OdkladZMatka ) ->
            "Odkład z matką"

        ( EN, OdkladZMatka ) ->
            "Split with queen"

        ( PL, Zsyaniec ) ->
            "Zsyaniec"

        ( EN, Zsyaniec ) ->
            "Package bees"

        ( PL, ScinanieMatecznikow ) ->
            "Ścinanie mateczników"

        ( EN, ScinanieMatecznikow ) ->
            "Queen cell cutting"

        ( PL, Miodobranie ) ->
            "Miodobranie"

        ( EN, Miodobranie ) ->
            "Honey harvest"


isFrameAction : HiveAction -> Bool
isFrameAction action =
    case action of
        OdkladBezMatki ->
            True

        OdkladZMatka ->
            True

        Miodobranie ->
            True

        _ ->
            False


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
    | SetQueenRearingResourcesTab QueenRearingResourcesTab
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
    | SwitchSettingsTab SettingsTab
    | ToggleHiveSection String
    | SetHiveDetailTab HiveDetailTab
    | SetUlikDetailTab UlikDetailTab
    | SetActiveUlikChamber (Maybe String)
    | RetryHiveSpecialNotes
    | HiveSpecialNotesReceived (Result String { hiveId : String, kind : String, notes : List Note, error : Maybe String })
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
    | AccessDeniedReceived { email : String, adminEmail : String }
    | AccessConfigErrorReceived { email : String, adminEmail : String }
    | HashChanged String
    | CurrentDateReceived String
    | CurrentEpochReceived Int
    | OnlineStatusChanged Bool
    | PendingWritesChanged Bool
    | SwUpdateAvailable
    | ApplySwUpdate
    | DismissSwUpdate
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
    | SetTodoGroupByApiary Bool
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
     | UpdateEditApiaryPollenBottomInput String
     | UpdateEditApiaryPollenTopInput String
     | UpdateEditApiaryPollenTrappingEnabled Bool
     | UpdateEditApiaryBulkPollenTrapInput String
     | OpenBulkPollenTrapConfirm
     | CloseBulkPollenTrapConfirm
     | SubmitBulkPollenTrap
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
    | UpdateUlikTypeChambers String Int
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
    | UpdateNewHiveBreedLine String
    | UpdateNewHiveCustomBreedLine String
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
    | UpdateNewUlikChambers Int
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
    | AddWeather String String
    | UpdateVarroaWeatherLine String
    | WeatherReceived (Result String WeatherResponse)
    | StartSpeechDictation String String String String
    | SpeechResultReceived String
    | SpeechRecognitionEnded
    | SubmitSaveNote String String String String String
    | SubmitFeedingEntry String String FeedingFormInput
    | UpdateGroupActionType String
    | ToggleGroupHive String
    | UpdateGroupDate String
    | UpdateGroupCommonType String
    | UpdateGroupAmount String
    | UpdateGroupUnit String
    | UpdateGroupDateTo String
    | UpdateGroupPerHiveValue String String
    | SubmitGroupAction String
    | RetryGroupAction String
    | GroupActionResult Decode.Value
    | SubmitWinteringEntry String String WinteringFormInput
    | UpdateFeedingFormDate String
    | UpdateFeedingFormType String
    | UpdateFeedingFormAmount String
    | UpdateFeedingFormUnit String
    | UpdateFeedingFormNote String
    | UpdateWinteringFormDate String
    | UpdateWinteringFormStatus String
    | UpdateWinteringFormStrength String
    | UpdateWinteringFormCleansingFlightDate String
    | UpdateWinteringFormLossReason String
    | UpdateWinteringFormNote String
    | SetFeedingSeason String
    | SetFeedingDateFrom String
    | SetFeedingDateTo String
    | SetFeedingDateRange String String
    | SetWinteringSeason String
    | ExportFeedingWinteringCsv String
    | FeedingLoadApiaryNotes String
    | MarkHiveInactive String String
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
    | SetTrutowskActiveTab String
    | ToggleEnableVarroaMonitoring
    | ToggleEnablePollenTrapping
    | ToggleEnableFeedingWintering
    | ToggleVarroaSubView String CommercialHiveSubView
    | ToggleCommercialSubView String CommercialHiveSubView
    | ToggleMatingSubView MatingSubView
    | VarroaMeasurementsReceived (Result String { apiaryId : String, hives : List { hiveId : String, hiveName : String, measurements : List { date : String, result : Float, method : String } }, ignoredCount : Int })
    | VarroaTreatmentsReceived (Result String { apiaryId : String, hives : List { hiveId : String, notes : List Note } })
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
    | SelectVarroaChartMethod String
    | ClearVarroaSelection
    | UpdateVarroaChartDateFrom String
    | UpdateVarroaChartDateTo String
    | ClearVarroaChartDateRange
    | VarroaWholeSeason
    | UpdateVarroaThresholdDraft Int String String String
    | SaveVarroaThresholds
    | RestoreDefaultVarroaThresholds
    | ToggleVarroaThresholdTable String
    | SaveVarroaMeasurement String String
    | RefreshVarroaMeasurements
    | SetVarroaTreatmentType VarroaTreatmentForm.TreatmentType
    | UpdateVarroaTreatmentDateFrom String
    | UpdateVarroaTreatmentDateTo String
    | UpdateVarroaTreatmentAmount String
    | SubmitVarroaTreatment String String
    | VarroaTreatmentSaved { apiaryId : String, hiveId : String }
    | MarkStripsRemoved String String Note
    | StripsRemovedSaved { apiaryId : String, hiveId : String, noteId : String, text : String, stripsRemovedDate : String }
    | UpdatePollenFormDate String
    | UpdatePollenFormGrams String
    | SubmitPollenCollection String String
    | QuickPollenCollection String String
    | PollenCollectionSaved { apiaryId : String, hiveId : String, date : String }
    | PollenCollectionsReceived (Result String { apiaryId : String, hives : List { hiveId : String, hiveName : String, entries : List { date : String, grams : Float } }, ignoredCount : Int })
    | PollenLoadCollections
    | SelectPollenHive (Maybe String)
    | UpdatePollenChartDateFrom String
    | UpdatePollenChartDateTo String
    | ClearPollenChartDateRange
    | PollenWholeSeason
    | HarvestLoadCollections
    | HarvestCollectionsReceived (Result String { apiaryId : String, hives : List { hiveId : String, hiveName : String, entries : List { date : String, frames : Int } }, ignoredCount : Int })
    | SelectHarvestHive (Maybe String)
    | ToggleHarvestHive String
    | SetHarvestChartMode String
    | UpdateHarvestChartDateFrom String
    | UpdateHarvestChartDateTo String
    | ClearHarvestChartDateRange
    | HarvestWholeSeason
    | OpenActionPopup HiveAction (Maybe String)
    | CloseActionPopup
    | UpdateFrameCount String
    | SaveAction String String HiveAction String
