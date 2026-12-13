module Update.QueenRearing exposing (updateQueenRearing)

import Types.Core exposing (Model, Msg(..), User, QueenRearingSubView(..), AuthState(..), Language(..), CombinePopupState)
import Ports exposing (..)
import QueenRearing.Domain as QueenDomain
import Types.QueenRearing as QR
import Analytics exposing (..)
import Dict exposing (Dict)
import Json.Encode as Encode


updateQueenRearing : Msg -> Model -> Maybe ( Model, Cmd Msg )
updateQueenRearing msg model =
    case msg of
        QueenRearingDataReceived result ->
            case result of
                Ok qrData ->
                    Just ( { model | queenRearingData = qrData, queenRearingLoaded = True }, Cmd.none )

                Err error ->
                    Just ( { model | errorMessage = Just error, queenRearingLoaded = True }, Cmd.none )

        QueenRearingInput field value ->
            let
                updatedForm = Dict.insert field value model.queenRearingForm
            in
            Just ( { model | queenRearingForm = updatedForm }, Cmd.none )

        SaveQueenResource kind ->
            Just ( { model | queenRearingForm = Dict.fromList [ ( "kind", "breederQueens" ), ( "availability", "PUSTY" ), ( "graftCount", "" ), ( "graftedAt", "" ), ( "timeZone", "Europe/Warsaw" ), ( "count", "" ), ( "starterId", "" ), ( "finisherId", "" ), ( "breedingFrameId", "" ), ( "incubatorBar", "" ) ] }, Cmd.none )

        CancelQueenResourceEdit ->
            Just ( { model | queenRearingForm = Dict.fromList [ ( "kind", "breederQueens" ), ( "availability", "PUSTY" ), ( "graftCount", "" ), ( "graftedAt", "" ), ( "timeZone", "Europe/Warsaw" ), ( "count", "" ), ( "starterId", "" ), ( "finisherId", "" ), ( "breedingFrameId", "" ), ( "incubatorBar", "" ) ] }, Cmd.none )

        EditQueenResource kind id ->
            Just ( model, Cmd.none )

        DeleteQueenResource kind id ->
            case model.authState of
                LoggedIn user ->
                    Just ( model, jsDeleteQueenResource { uid = user.uid, kind = kind, id = id } )

                _ ->
                    Just ( model, Cmd.none )

        CreatePlannedRearingBatch ->
            Just ( { model | queenRearingForm = Dict.fromList [ ( "kind", "breederQueens" ), ( "availability", "PUSTY" ), ( "graftCount", "" ), ( "graftedAt", "" ), ( "timeZone", "Europe/Warsaw" ), ( "count", "" ), ( "starterId", "" ), ( "finisherId", "" ), ( "breedingFrameId", "" ), ( "incubatorBar", "" ) ] }, Cmd.none )

        StartRearingBatch batchId ->
            case model.authState of
                LoggedIn user ->
                    Just ( model, jsStartRearingBatch { uid = user.uid, batchId = batchId, starterId = "", breederQueenId = "", breedingFrameId = "", graftCount = 0, graftedAt = "", timeZone = "Europe/Warsaw", starterDurationDays = 0, isolationDay = 0, emergenceDay = 0, schedule = Encode.null } )

                _ ->
                    Just ( model, Cmd.none )

        AssignRearingBatchResources batchId ->
            Just ( model, Cmd.none )

        TransitionRearingBatch batchId newStatus ->
            case model.authState of
                LoggedIn user ->
                    Just ( model, jsTransitionRearingBatch { uid = user.uid, batchId = batchId, action = newStatus, colonyId = "", count = 0, incubatorBar = "" } )

                _ ->
                    Just ( model, Cmd.none )

        DeleteRearingBatch batchId ->
            case model.authState of
                LoggedIn user ->
                    Just ( model, jsDeleteRearingBatch { uid = user.uid, batchId = batchId } )

                _ ->
                    Just ( model, Cmd.none )

        ShowCombinePopup batchId ->
            Just ( { model | combinePopup = Just { sourceBatchId = batchId, selectedTargetId = Nothing, acceptedCountInput = "" } }, Cmd.none )

        HideCombinePopup ->
            Just ( { model | combinePopup = Nothing }, Cmd.none )

        SelectCombineTarget targetId ->
            Just ( { model | combinePopup = Maybe.map (\popup -> { popup | selectedTargetId = Just targetId }) model.combinePopup }, Cmd.none )

        SetCombineAcceptedCount count ->
            Just ( { model | combinePopup = Maybe.map (\popup -> { popup | acceptedCountInput = count }) model.combinePopup }, Cmd.none )

        CombineBatches sourceId targetId ->
            case model.authState of
                LoggedIn user ->
                    Just ( { model | combinePopup = Nothing }, jsCombineBatches { uid = user.uid, sourceBatchId = sourceId, targetBatchId = targetId, newGraftCount = 0, newAcceptedCount = 0, newCombinedFrom = [], newCombinedInto = { batchId = targetId, batchNumber = "" } } )

                _ ->
                    Just ( { model | combinePopup = Nothing }, Cmd.none )

        SaveBatchNotes batchId ->
            Just ( model, Cmd.none )

        SetQueenRearingSubView subView ->
            Just ( { model | queenRearingSubView = subView }, Cmd.none )

        ChangeQueenRearingCalendarWeek offset ->
            Just ( { model | queenRearingCalendarWeekOffset = model.queenRearingCalendarWeekOffset + offset }, Cmd.none )

        ResetQueenRearingCalendarWeek ->
            Just ( { model | queenRearingCalendarWeekOffset = 0 }, Cmd.none )

        SetQueenRearingBatchSearch search ->
            Just ( { model | queenRearingBatchSearch = search }, Cmd.none )

        SetQueenRearingBatchStatusFilter filter ->
            Just ( { model | queenRearingBatchStatusFilter = filter }, Cmd.none )

        ResetQueenRearingBatchFilters ->
            Just ( { model | queenRearingBatchSearch = "", queenRearingBatchStatusFilter = "all" }, Cmd.none )

        SetQueenRearingAnalyticsStartDate date ->
            Just ( { model | queenRearingAnalyticsStartDate = date }, Cmd.none )

        SetQueenRearingAnalyticsEndDate date ->
            Just ( { model | queenRearingAnalyticsEndDate = date }, Cmd.none )

        SetQueenRearingAnalyticsBreederId breederId ->
            Just ( { model | queenRearingAnalyticsBreederId = breederId }, Cmd.none )

        ResetQueenRearingAnalyticsFilters ->
            Just ( { model | queenRearingAnalyticsStartDate = "", queenRearingAnalyticsEndDate = "", queenRearingAnalyticsBreederId = "all" }, Cmd.none )

        SetQueenRearingAvailabilityStartDate date ->
            Just ( { model | queenRearingAvailabilityStartDate = date }, Cmd.none )

        SetQueenRearingAvailabilityEndDate date ->
            Just ( { model | queenRearingAvailabilityEndDate = date }, Cmd.none )

        ToggleQueenRearingAvailabilityLine line ->
            let
                lines = model.queenRearingAvailabilitySelectedLines
                updatedLines =
                    if List.member line lines then
                        List.filter (\l -> l /= line) lines
                    else
                        line :: lines
            in
            Just ( { model | queenRearingAvailabilitySelectedLines = updatedLines }, Cmd.none )

        ClearQueenRearingAvailabilityLines ->
            Just ( { model | queenRearingAvailabilitySelectedLines = [] }, Cmd.none )

        ResetQueenRearingAvailabilityFilters ->
            Just ( { model | queenRearingAvailabilityStartDate = "", queenRearingAvailabilityEndDate = "", queenRearingAvailabilitySelectedLines = [], queenRearingAvailabilityExpandedRows = [], queenRearingAvailabilityRangeNotice = Nothing }, Cmd.none )

        ToggleQueenRearingAvailabilityRow batchId ->
            let
                rows = model.queenRearingAvailabilityExpandedRows
                updatedRows =
                    if List.member batchId rows then
                        List.filter (\r -> r /= batchId) rows
                    else
                        batchId :: rows
            in
            Just ( { model | queenRearingAvailabilityExpandedRows = updatedRows }, Cmd.none )

        ExportQueenRearingSeries ->
            Just ( model, jsDownloadCsv { fileName = "queen-rearing-series.csv", content = "" } )

        ExportQueenRearingResources ->
            Just ( model, jsDownloadCsv { fileName = "queen-rearing-resources.csv", content = "" } )

        ExportQueenRearingAvailability ->
            Just ( { model | queenRearingAvailabilityRangeNotice = Nothing }, Cmd.none )

        _ ->
            Nothing