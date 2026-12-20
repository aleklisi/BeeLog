module Update.QueenRearingFilters exposing (updateQueenRearingFilters)

import ModelUpdate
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
                        QueenCsv.series (model.shell.language == EN) model.data.queenRearingData
                 in
                 if List.isEmpty model.data.queenRearingData.rearingBatches || model.shell.currentDate == "" then
                    ( model, Cmd.none )

                 else
                    ( model, jsDownloadCsv { fileName = "beelog-hodowla-matek-serie-" ++ model.shell.currentDate ++ ".csv", content = content } )
                )

        ExportQueenRearingResources ->
            Just
                (let
                    data =
                        model.data.queenRearingData

                    hasResources =
                        not (List.isEmpty data.breederQueens && List.isEmpty data.starterColonies && List.isEmpty data.finisherColonies && List.isEmpty data.breedingFrames)
                 in
                 if not hasResources || model.shell.currentDate == "" then
                    ( model, Cmd.none )

                 else
                    ( model, jsDownloadCsv { fileName = "beelog-hodowla-matek-zasoby-" ++ model.shell.currentDate ++ ".csv", content = QueenCsv.resources (model.shell.language == EN) data } )
                )

        ExportQueenRearingAvailability ->
            Just
                (let
                    english =
                        model.shell.language == EN

                    missingLineLabel =
                        if english then
                            "(no line)"

                        else
                            "(brak linii)"

                    availability =
                        Availability.calculateLineAvailability
                            { currentDate = model.shell.currentDate
                            , startDate = model.queenRearing.queenRearingAvailabilityStartDate
                            , endDate = model.queenRearing.queenRearingAvailabilityEndDate
                            , hatchingToMatingDays = model.config.hatchingToMatingDays
                            , selectedLines = model.queenRearing.queenRearingAvailabilitySelectedLines
                            , missingLineLabel = missingLineLabel
                            }
                            model.data.queenRearingData.breederQueens
                            model.data.queenRearingData.rearingBatches
                 in
                 if List.isEmpty availability.rows || model.shell.currentDate == "" then
                    ( model, Cmd.none )

                 else
                    ( model, jsDownloadCsv { fileName = "beelog-dostepnosc-matek-" ++ model.shell.currentDate ++ ".csv", content = QueenCsv.availability english availability.rows } )
                )

        ShowCombinePopup batchId ->
            Just
                ( (ModelUpdate.updateShell (\sliceShellUpdate828 -> { sliceShellUpdate828 | errorMessage = Nothing }) ((ModelUpdate.updateQueenRearing (\sliceQueenRearingUpdate358 -> { sliceQueenRearingUpdate358 | combinePopup = Just { sourceBatchId = batchId, selectedTargetId = Nothing, acceptedCountInput = "" } }) (model)))), Cmd.none )

        HideCombinePopup ->
            Just
                ( (ModelUpdate.updateQueenRearing (\sliceQueenRearingUpdate357 -> { sliceQueenRearingUpdate357 | combinePopup = Nothing }) (model)), Cmd.none )

        SelectCombineTarget targetId ->
            Just
                ( (ModelUpdate.updateQueenRearing (\sliceQueenRearingUpdate355 -> { sliceQueenRearingUpdate355 | combinePopup = Maybe.map (\popup -> { popup | selectedTargetId = Just targetId }) model.queenRearing.combinePopup }) (model)), Cmd.none )

        SetCombineAcceptedCount value ->
            Just
                ( (ModelUpdate.updateQueenRearing (\sliceQueenRearingUpdate352 -> { sliceQueenRearingUpdate352 | combinePopup = Maybe.map (\popup -> { popup | acceptedCountInput = value }) model.queenRearing.combinePopup }) (model)), Cmd.none )

        CombineBatches sourceId targetId ->
            Just
                (case
                    ( model.shell.authState
                    , List.filter (\b -> b.id == sourceId) model.data.queenRearingData.rearingBatches |> List.head
                    , List.filter (\b -> b.id == targetId) model.data.queenRearingData.rearingBatches |> List.head
                    )
                 of
                    ( LoggedIn user, Just sourceBatch, Just targetBatch ) ->
                        case Batches.validateCombine sourceBatch targetBatch of
                            Err err ->
                                ( (ModelUpdate.updateShell (\sliceShellUpdate827 -> { sliceShellUpdate827 | errorMessage = Just err }) (model)), Cmd.none )

                            Ok () ->
                                let
                                    acceptedCountInput =
                                        model.queenRearing.combinePopup
                                            |> Maybe.map .acceptedCountInput
                                            |> Maybe.withDefault ""
                                in
                                case String.toInt (String.trim acceptedCountInput) of
                                    Nothing ->
                                        ( (ModelUpdate.updateShell (\sliceShellUpdate825 -> { sliceShellUpdate825 | errorMessage = Just "Enter the accepted cell count for the source series." }) (model)), Cmd.none )

                                    Just sourceAcceptedCount ->
                                        if not (Schedule.validAcceptedCount sourceBatch.graftCount sourceAcceptedCount) then
                                            ( (ModelUpdate.updateShell (\sliceShellUpdate822 -> { sliceShellUpdate822 | errorMessage = Just "Accepted cell count must be between 0 and the graft count." }) (model)), Cmd.none )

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
                 ( (ModelUpdate.updateQueenRearing (\sliceQueenRearingUpdate348 -> { sliceQueenRearingUpdate348 | queenRearingSubView = subView }) (model)), subViewCmd )
                )

        ChangeQueenRearingCalendarWeek delta ->
            Just
                ( (ModelUpdate.updateQueenRearing (\sliceQueenRearingUpdate343 -> { sliceQueenRearingUpdate343 | queenRearingCalendarWeekOffset = model.queenRearing.queenRearingCalendarWeekOffset + delta }) (model)), Cmd.none )

        ResetQueenRearingCalendarWeek ->
            Just
                ( (ModelUpdate.updateQueenRearing (\sliceQueenRearingUpdate337 -> { sliceQueenRearingUpdate337 | queenRearingCalendarWeekOffset = 0 }) (model)), Cmd.none )

        SetQueenRearingBatchSearch search ->
            Just
                ( (ModelUpdate.updateQueenRearing (\sliceQueenRearingUpdate330 -> { sliceQueenRearingUpdate330 | queenRearingBatchSearch = search }) (model)), Cmd.none )

        SetQueenRearingBatchStatusFilter statusFilter ->
            Just
                ( (ModelUpdate.updateQueenRearing (\sliceQueenRearingUpdate322 -> { sliceQueenRearingUpdate322 | queenRearingBatchStatusFilter = statusFilter }) (model)), Cmd.none )

        ResetQueenRearingBatchFilters ->
            Just
                ( (ModelUpdate.updateQueenRearing (\sliceQueenRearingUpdate313 -> { sliceQueenRearingUpdate313 | queenRearingBatchSearch = "", queenRearingBatchStatusFilter = "all" }) (model)), Cmd.none )

        SetQueenRearingAnalyticsStartDate startDate ->
            Just
                ( (ModelUpdate.updateQueenRearing (\sliceQueenRearingUpdate303 -> { sliceQueenRearingUpdate303 | queenRearingAnalyticsStartDate = startDate }) (model)), Cmd.none )

        SetQueenRearingAnalyticsEndDate endDate ->
            Just
                ( (ModelUpdate.updateQueenRearing (\sliceQueenRearingUpdate292 -> { sliceQueenRearingUpdate292 | queenRearingAnalyticsEndDate = endDate }) (model)), Cmd.none )

        SetQueenRearingAnalyticsBreederId breederId ->
            Just
                ( (ModelUpdate.updateQueenRearing (\sliceQueenRearingUpdate280 -> { sliceQueenRearingUpdate280 | queenRearingAnalyticsBreederId = breederId }) (model)), Cmd.none )

        ResetQueenRearingAnalyticsFilters ->
            Just
                ( (ModelUpdate.updateQueenRearing (\sliceQueenRearingUpdate267 -> { sliceQueenRearingUpdate267 | queenRearingAnalyticsStartDate = "", queenRearingAnalyticsEndDate = "", queenRearingAnalyticsBreederId = "all" }) (model)), Cmd.none )

        SetQueenRearingAvailabilityStartDate startDate ->
            Just
                (if String.trim startDate == "" then
                    ( (ModelUpdate.updateQueenRearing (\sliceQueenRearingUpdate253 -> { sliceQueenRearingUpdate253 | queenRearingAvailabilityStartDate = "", queenRearingAvailabilityRangeNotice = Nothing }) (model)), Cmd.none )

                 else if Dates.isValidDateStr model.shell.currentDate then
                    let
                        normalized =
                            Availability.normalizeAvailabilityRange
                                model.shell.currentDate
                                startDate
                                model.queenRearing.queenRearingAvailabilityEndDate
                    in
                    ( (ModelUpdate.updateQueenRearing (\sliceQueenRearingUpdate238 -> { sliceQueenRearingUpdate238 | queenRearingAvailabilityStartDate = normalized.startDate, queenRearingAvailabilityEndDate = normalized.endDate, queenRearingAvailabilityRangeNotice = if normalized.wasClamped || normalized.wasNormalized then
                                Just { wasClamped = normalized.wasClamped, wasNormalized = normalized.wasNormalized }

                            else
                                Nothing }) (model))
                    , Cmd.none
                    )

                 else
                    ( (ModelUpdate.updateQueenRearing (\sliceQueenRearingUpdate222 -> { sliceQueenRearingUpdate222 | queenRearingAvailabilityStartDate = startDate, queenRearingAvailabilityRangeNotice = Nothing }) (model)), Cmd.none )
                )

        SetQueenRearingAvailabilityEndDate endDate ->
            Just
                (if String.trim endDate == "" then
                    ( (ModelUpdate.updateQueenRearing (\sliceQueenRearingUpdate205 -> { sliceQueenRearingUpdate205 | queenRearingAvailabilityEndDate = "", queenRearingAvailabilityRangeNotice = Nothing }) (model)), Cmd.none )

                 else if Dates.isValidDateStr model.shell.currentDate then
                    let
                        normalized =
                            Availability.normalizeAvailabilityRange
                                model.shell.currentDate
                                model.queenRearing.queenRearingAvailabilityStartDate
                                endDate
                    in
                    ( (ModelUpdate.updateQueenRearing (\sliceQueenRearingUpdate187 -> { sliceQueenRearingUpdate187 | queenRearingAvailabilityStartDate = normalized.startDate, queenRearingAvailabilityEndDate = normalized.endDate, queenRearingAvailabilityRangeNotice = if normalized.wasClamped || normalized.wasNormalized then
                                Just { wasClamped = normalized.wasClamped, wasNormalized = normalized.wasNormalized }

                            else
                                Nothing }) (model))
                    , Cmd.none
                    )

                 else
                    ( (ModelUpdate.updateQueenRearing (\sliceQueenRearingUpdate168 -> { sliceQueenRearingUpdate168 | queenRearingAvailabilityEndDate = endDate, queenRearingAvailabilityRangeNotice = Nothing }) (model)), Cmd.none )
                )

        ToggleQueenRearingAvailabilityLine line ->
            Just
                (let
                    nextLines =
                        if List.member line model.queenRearing.queenRearingAvailabilitySelectedLines then
                            List.filter ((/=) line) model.queenRearing.queenRearingAvailabilitySelectedLines

                        else
                            line :: model.queenRearing.queenRearingAvailabilitySelectedLines
                 in
                 ( (ModelUpdate.updateQueenRearing (\sliceQueenRearingUpdate148 -> { sliceQueenRearingUpdate148 | queenRearingAvailabilitySelectedLines = nextLines }) (model)), Cmd.none )
                )

        ClearQueenRearingAvailabilityLines ->
            Just
                ( (ModelUpdate.updateQueenRearing (\sliceQueenRearingUpdate127 -> { sliceQueenRearingUpdate127 | queenRearingAvailabilitySelectedLines = [] }) (model)), Cmd.none )

        ResetQueenRearingAvailabilityFilters ->
            Just
                ( (ModelUpdate.updateQueenRearing (\sliceQueenRearingUpdate105 -> { sliceQueenRearingUpdate105 | queenRearingAvailabilityStartDate = "", queenRearingAvailabilityEndDate = "", queenRearingAvailabilitySelectedLines = [], queenRearingAvailabilityExpandedRows = [], queenRearingAvailabilityRangeNotice = Nothing }) (model))
                , Cmd.none
                )

        ToggleQueenRearingAvailabilityRow rowKey ->
            Just
                (let
                    nextExpanded =
                        if List.member rowKey model.queenRearing.queenRearingAvailabilityExpandedRows then
                            List.filter ((/=) rowKey) model.queenRearing.queenRearingAvailabilityExpandedRows

                        else
                            rowKey :: model.queenRearing.queenRearingAvailabilityExpandedRows
                 in
                 ( (ModelUpdate.updateQueenRearing (\sliceQueenRearingUpdate82 -> { sliceQueenRearingUpdate82 | queenRearingAvailabilityExpandedRows = nextExpanded }) (model)), Cmd.none )
                )

        _ ->
            Nothing
