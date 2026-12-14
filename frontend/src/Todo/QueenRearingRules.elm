module Todo.QueenRearingRules exposing (batchRules, dateDiffDays, epochMsToDateString, queenRearingRules)

import Dict exposing (Dict)
import QueenRearing.Batches as Batches
import QueenRearing.Schedule as Schedule
import Types.Core exposing (..)
import Types.Helpers exposing (dateToDays, daysToDate, parseDate)
import Types.QueenRearing as QR
import Types.Todo exposing (..)


queenRearingRules : Bool -> QR.QueenRearingData -> String -> Int -> List TodoItem
queenRearingRules english qrData currentDate currentEpoch =
    let
        breederDict =
            List.foldl (\b d -> Dict.insert b.id b d) Dict.empty qrData.breederQueens

        starterDict =
            List.foldl (\s d -> Dict.insert s.id s d) Dict.empty qrData.starterColonies

        finisherDict =
            List.foldl (\f d -> Dict.insert f.id f d) Dict.empty qrData.finisherColonies

        frameDict =
            List.foldl (\f d -> Dict.insert f.id f d) Dict.empty qrData.breedingFrames
    in
    List.concatMap (batchRules english breederDict starterDict finisherDict frameDict currentDate currentEpoch) qrData.rearingBatches


batchRules :
    Bool
    -> Dict String QR.BreederQueen
    -> Dict String QR.Colony
    -> Dict String QR.Colony
    -> Dict String QR.BreedingFrame
    -> String
    -> Int
    -> QR.RepeatingBatch
    -> List TodoItem
batchRules english breederDict starterDict finisherDict frameDict currentDate currentEpoch batch =
    let
        target =
            TodoBatch { batchId = batch.id, batchNumber = batch.number }

        nextAct =
            Batches.nextAction batch

        nextActionItem =
            case nextAct of
                Just ( stage, dueDate ) ->
                    case dateDiffDays currentDate dueDate of
                        Just diff ->
                            if diff < 0 then
                                Just
                                    { id = todoItemId "batch" batch.id "next-action"
                                    , severity = Critical
                                    , title =
                                        if english then
                                            "Overdue breeding action: " ++ batch.number

                                        else
                                            "Zaległe działanie hodowlane: " ++ batch.number
                                    , description = Schedule.stageLabel english stage
                                    , target = target
                                    , dueDate = Just dueDate
                                    , actionLabel =
                                        if english then
                                            "Open Breeding Batch"

                                        else
                                            "Otwórz serię"
                                    }

                            else if diff == 0 || diff == 1 then
                                Just
                                    { id = todoItemId "batch" batch.id "next-action"
                                    , severity = Warning
                                    , title =
                                        if english then
                                            "Upcoming breeding action (24h): " ++ batch.number

                                        else
                                            "Pilne działanie hodowlane (24h): " ++ batch.number
                                    , description = Schedule.stageLabel english stage
                                    , target = target
                                    , dueDate = Just dueDate
                                    , actionLabel =
                                        if english then
                                            "Open Breeding Batch"

                                        else
                                            "Otwórz serię"
                                    }

                            else
                                Nothing

                        Nothing ->
                            Nothing

                Nothing ->
                    Nothing

        deadlineItem =
            case ( nextActionItem, batch.deadlineEpoch ) of
                ( Nothing, Just dlEpoch ) ->
                    if batch.status /= Schedule.Completed && currentEpoch > 0 && dlEpoch < currentEpoch then
                        Just
                            { id = todoItemId "batch" batch.id "deadline-exceeded"
                            , severity = Critical
                            , title =
                                if english then
                                    "Breeding batch deadline exceeded: " ++ batch.number

                                else
                                    "Przekroczony termin serii: " ++ batch.number
                            , description =
                                if english then
                                    "Batch deadline has passed."

                                else
                                    "Minął wyznaczony termin realizacji serii hodowlanej."
                            , target = target
                            , dueDate = Just (epochMsToDateString dlEpoch)
                            , actionLabel =
                                if english then
                                    "Open Breeding Batch"

                                else
                                    "Otwórz serię"
                            }

                    else
                        Nothing

                _ ->
                    Nothing

        hasBreeder =
            batch.breederQueenId /= "" && Dict.member batch.breederQueenId breederDict

        hasFrame =
            case batch.breedingFrameId of
                Just fid ->
                    fid /= "" && Dict.member fid frameDict

                Nothing ->
                    False

        hasStarter =
            case batch.starterColonyId of
                Just sid ->
                    sid /= "" && Dict.member sid starterDict

                Nothing ->
                    False

        hasFinisher =
            case batch.finisherColonyId of
                Just fid ->
                    fid /= "" && Dict.member fid finisherDict

                Nothing ->
                    False

        hasBar =
            case batch.incubatorBar of
                Just bar ->
                    String.trim bar /= ""

                Nothing ->
                    False

        missingResources =
            case batch.status of
                Schedule.InStarter ->
                    not (hasStarter && hasBreeder && hasFrame)

                Schedule.InFinisher ->
                    not (hasFinisher && hasBreeder && hasFrame)

                Schedule.InIncubator ->
                    not (hasBar && hasBreeder && hasFrame)

                Schedule.Planned ->
                    False

                Schedule.Completed ->
                    False

        resourceItem =
            if missingResources then
                Just
                    { id = todoItemId "batch" batch.id "missing-resources"
                    , severity = Warning
                    , title =
                        if english then
                            "Incomplete batch resources: " ++ batch.number

                        else
                            "Niekompletne zasoby serii: " ++ batch.number
                    , description =
                        if english then
                            "Active breeding batch is missing required resources."

                        else
                            "Aktywna seria hodowlana nie ma przypisanych wszystkich wymaganych zasobów."
                    , target = target
                    , dueDate = Nothing
                    , actionLabel =
                        if english then
                            "Open Breeding Batch"

                        else
                            "Otwórz serię"
                    }

            else
                Nothing
    in
    List.filterMap identity [ nextActionItem, deadlineItem, resourceItem ]


dateDiffDays : String -> String -> Maybe Int
dateDiffDays fromDate toDate =
    case ( parseDate (String.left 10 fromDate), parseDate (String.left 10 toDate) ) of
        ( Just ( fy, fm, fd ), Just ( ty, tm, td ) ) ->
            Just (dateToDays ty tm td - dateToDays fy fm fd)

        _ ->
            Nothing


epochMsToDateString : Int -> String
epochMsToDateString epochMs =
    let
        epochDays =
            epochMs // 86400000

        ( y, m, d ) =
            daysToDate (dateToDays 1970 1 1 + epochDays)

        pad n =
            (if n < 10 then
                "0"

             else
                ""
            )
                ++ String.fromInt n
    in
    String.fromInt y ++ "-" ++ pad m ++ "-" ++ pad d
