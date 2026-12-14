module Update.QueenRearingFilters exposing (updateQueenRearingFilters)

import Analytics exposing (..)
import Ports exposing (..)
import QueenRearing.Csv as QueenCsv
import QueenRearing.Availability as Availability
import QueenRearing.Batches as Batches
import QueenRearing.Dates as Dates
import QueenRearing.Schedule as Schedule
import Types.Core exposing (..)
import Types.Language exposing (..)
import Types.User exposing (..)


updateQueenRearingFilters : Msg -> Model -> Maybe ( Model, Cmd Msg )
updateQueenRearingFilters msg model =
    case msg of
        ExportQueenRearingSeries ->
            Just
                (let
                    content =
                        QueenCsv.series (model.language == EN) model.queenRearingData
                 in
                 if List.isEmpty model.queenRearingData.rearingBatches || model.currentDate == "" then
                    ( model, Cmd.none )

                 else
                    ( model, jsDownloadCsv { fileName = "beelog-hodowla-matek-serie-" ++ model.currentDate ++ ".csv", content = content } )
                )

        ExportQueenRearingResources ->
            Just
                (let
                    data =
                        model.queenRearingData

                    hasResources =
                        not (List.isEmpty data.breederQueens && List.isEmpty data.starterColonies && List.isEmpty data.finisherColonies && List.isEmpty data.breedingFrames)
                 in
                 if not hasResources || model.currentDate == "" then
                    ( model, Cmd.none )

                 else
                    ( model, jsDownloadCsv { fileName = "beelog-hodowla-matek-zasoby-" ++ model.currentDate ++ ".csv", content = QueenCsv.resources (model.language == EN) data } )
                )

        ExportQueenRearingAvailability ->
            Just
                (let
                    english =
                        model.language == EN

                    missingLineLabel =
                        if english then
                            "(no line)"

                        else
                            "(brak linii)"

                    availability =
                        Availability.calculateLineAvailability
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
                )

        ShowCombinePopup batchId ->
            Just
                ( { model | combinePopup = Just { sourceBatchId = batchId, selectedTargetId = Nothing, acceptedCountInput = "" }, errorMessage = Nothing }, Cmd.none )

        HideCombinePopup ->
            Just
                ( { model | combinePopup = Nothing }, Cmd.none )

        SelectCombineTarget targetId ->
            Just
                ( { model | combinePopup = Maybe.map (\popup -> { popup | selectedTargetId = Just targetId }) model.combinePopup }, Cmd.none )

        SetCombineAcceptedCount value ->
            Just
                ( { model | combinePopup = Maybe.map (\popup -> { popup | acceptedCountInput = value }) model.combinePopup }, Cmd.none )

        CombineBatches sourceId targetId ->
            Just
                (case
                    ( model.authState
                    , List.filter (\b -> b.id == sourceId) model.queenRearingData.rearingBatches |> List.head
                    , List.filter (\b -> b.id == targetId) model.queenRearingData.rearingBatches |> List.head
                    )
                 of
                    ( LoggedIn user, Just sourceBatch, Just targetBatch ) ->
                        case Batches.validateCombine sourceBatch targetBatch of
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
                                        if not (Schedule.validAcceptedCount sourceBatch.graftCount sourceAcceptedCount) then
                                            ( { model | errorMessage = Just "Accepted cell count must be between 0 and the graft count." }, Cmd.none )

                                        else
                                            let
                                                newAcceptedCount =
                                                    Batches.calculateCombinedAcceptedCount targetBatch sourceAcceptedCount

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
                )

        SetQueenRearingSubView subView ->
            Just
                (let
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
                )

        ChangeQueenRearingCalendarWeek delta ->
            Just
                ( { model | queenRearingCalendarWeekOffset = model.queenRearingCalendarWeekOffset + delta }, Cmd.none )

        ResetQueenRearingCalendarWeek ->
            Just
                ( { model | queenRearingCalendarWeekOffset = 0 }, Cmd.none )

        SetQueenRearingBatchSearch search ->
            Just
                ( { model | queenRearingBatchSearch = search }, Cmd.none )

        SetQueenRearingBatchStatusFilter statusFilter ->
            Just
                ( { model | queenRearingBatchStatusFilter = statusFilter }, Cmd.none )

        ResetQueenRearingBatchFilters ->
            Just
                ( { model | queenRearingBatchSearch = "", queenRearingBatchStatusFilter = "all" }, Cmd.none )

        SetQueenRearingAnalyticsStartDate startDate ->
            Just
                ( { model | queenRearingAnalyticsStartDate = startDate }, Cmd.none )

        SetQueenRearingAnalyticsEndDate endDate ->
            Just
                ( { model | queenRearingAnalyticsEndDate = endDate }, Cmd.none )

        SetQueenRearingAnalyticsBreederId breederId ->
            Just
                ( { model | queenRearingAnalyticsBreederId = breederId }, Cmd.none )

        ResetQueenRearingAnalyticsFilters ->
            Just
                ( { model | queenRearingAnalyticsStartDate = "", queenRearingAnalyticsEndDate = "", queenRearingAnalyticsBreederId = "all" }, Cmd.none )

        SetQueenRearingAvailabilityStartDate startDate ->
            Just
                (if String.trim startDate == "" then
                    ( { model | queenRearingAvailabilityStartDate = "", queenRearingAvailabilityRangeNotice = Nothing }, Cmd.none )

                 else if Dates.isValidDateStr model.currentDate then
                    let
                        normalized =
                            Availability.normalizeAvailabilityRange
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
                )

        SetQueenRearingAvailabilityEndDate endDate ->
            Just
                (if String.trim endDate == "" then
                    ( { model | queenRearingAvailabilityEndDate = "", queenRearingAvailabilityRangeNotice = Nothing }, Cmd.none )

                 else if Dates.isValidDateStr model.currentDate then
                    let
                        normalized =
                            Availability.normalizeAvailabilityRange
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
                )

        ToggleQueenRearingAvailabilityLine line ->
            Just
                (let
                    nextLines =
                        if List.member line model.queenRearingAvailabilitySelectedLines then
                            List.filter ((/=) line) model.queenRearingAvailabilitySelectedLines

                        else
                            line :: model.queenRearingAvailabilitySelectedLines
                 in
                 ( { model | queenRearingAvailabilitySelectedLines = nextLines }, Cmd.none )
                )

        ClearQueenRearingAvailabilityLines ->
            Just
                ( { model | queenRearingAvailabilitySelectedLines = [] }, Cmd.none )

        ResetQueenRearingAvailabilityFilters ->
            Just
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
            Just
                (let
                    nextExpanded =
                        if List.member rowKey model.queenRearingAvailabilityExpandedRows then
                            List.filter ((/=) rowKey) model.queenRearingAvailabilityExpandedRows

                        else
                            rowKey :: model.queenRearingAvailabilityExpandedRows
                 in
                 ( { model | queenRearingAvailabilityExpandedRows = nextExpanded }, Cmd.none )
                )

        _ ->
            Nothing
