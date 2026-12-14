module QueenRearing.Batches exposing (ActionAlert, BreedingFrameNfcTarget(..), SortableBatch, Urgency(..), batchActionAlert, batchStatusFromFilterString, batchStatusToFilterString, calculateCombinedAcceptedCount, classifyUrgency, compareBatch, eligibleCombineTargets, filterBatches, formatActionAlert, isActionAlertDue, isActiveBatchStatus, isBreedingFrameInActiveBatch, isBreedingFrameNfcTagUnique, isBreedingFrameNumberUnique, matchesSearch, matchesStatus, nextAction, resolveBreedingFrameNfcTarget, sortBatches, validateCombine)

import QueenRearing.Dates exposing (..)
import QueenRearing.Schedule exposing (..)
import String


type Urgency
    = Overdue
    | DueWithin24Hours
    | Later
    | NoDeadline


type alias ActionAlert =
    { stage : CalendarStage
    , date : String
    }


type alias SortableBatch =
    { number : String
    , status : BatchStatus
    , nextActionAt : Maybe Int
    }


classifyUrgency : Int -> Maybe Int -> Urgency
classifyUrgency now deadline =
    case deadline of
        Nothing ->
            NoDeadline

        Just dueAt ->
            if dueAt <= now then
                Overdue

            else if dueAt - now <= 24 * 60 * 60 * 1000 then
                DueWithin24Hours

            else
                Later


sortBatches : Int -> List SortableBatch -> List SortableBatch
sortBatches now batches =
    List.sortWith (compareBatch now) batches


compareBatch : Int -> SortableBatch -> SortableBatch -> Order
compareBatch _ left right =
    compareSeriesNumber right.number left.number


nextAction :
    { b
        | status : BatchStatus
        , starterTransferAt : Maybe String
        , isolationAt : Maybe String
        , emergenceAt : Maybe String
    }
    -> Maybe ( CalendarStage, String )
nextAction batch =
    case batch.status of
        InStarter ->
            batch.starterTransferAt
                |> Maybe.map String.trim
                |> Maybe.andThen
                    (\d ->
                        if isValidDateStr d then
                            Just ( StageTransfer, d )

                        else
                            Nothing
                    )

        InFinisher ->
            batch.isolationAt
                |> Maybe.map String.trim
                |> Maybe.andThen
                    (\d ->
                        if isValidDateStr d then
                            Just ( StageIsolation, d )

                        else
                            Nothing
                    )

        InIncubator ->
            batch.emergenceAt
                |> Maybe.map String.trim
                |> Maybe.andThen
                    (\d ->
                        if isValidDateStr d then
                            Just ( StageEmergence, d )

                        else
                            Nothing
                    )

        Planned ->
            Nothing

        Completed ->
            Nothing


isActionAlertDue : String -> String -> Bool
isActionAlertDue today actionDate =
    let
        todayDate =
            String.left 10 (String.trim today)

        actionDay =
            String.left 10 (String.trim actionDate)
    in
    if isValidDateStr todayDate && isValidDateStr actionDay then
        actionDay <= todayDate

    else
        False


batchActionAlert :
    String
    ->
        { b
            | status : BatchStatus
            , starterTransferAt : Maybe String
            , isolationAt : Maybe String
            , emergenceAt : Maybe String
        }
    -> Maybe ActionAlert
batchActionAlert today batch =
    case nextAction batch of
        Just ( stage, date ) ->
            if isActionAlertDue today date then
                Just { stage = stage, date = date }

            else
                Nothing

        Nothing ->
            Nothing


formatActionAlert : Bool -> ActionAlert -> String
formatActionAlert english alert =
    stageLabel english alert.stage ++ ": " ++ alert.date


batchStatusFromFilterString : String -> Maybe BatchStatus
batchStatusFromFilterString str =
    case str of
        "ZAPLANOWANA" ->
            Just Planned

        "W_STARTERZE" ->
            Just InStarter

        "W_FINISHERZE" ->
            Just InFinisher

        "W_CIEPLARCE" ->
            Just InIncubator

        "ZAKONCZONA" ->
            Just Completed

        _ ->
            Nothing


batchStatusToFilterString : BatchStatus -> String
batchStatusToFilterString status =
    case status of
        Planned ->
            "ZAPLANOWANA"

        InStarter ->
            "W_STARTERZE"

        InFinisher ->
            "W_FINISHERZE"

        InIncubator ->
            "W_CIEPLARCE"

        Completed ->
            "ZAKONCZONA"


matchesSearch : String -> List { q | id : String, hiveNumber : Int } -> { b | number : String, breederQueenId : String } -> Bool
matchesSearch query breederQueens batch =
    let
        needle =
            String.toLower (String.trim query)
    in
    if String.isEmpty needle then
        True

    else
        let
            matchesNumber =
                String.contains needle (String.toLower batch.number)

            matchesBreederHive =
                case List.filter (\q -> q.id == batch.breederQueenId) breederQueens of
                    queen :: _ ->
                        String.contains needle (String.fromInt queen.hiveNumber)

                    [] ->
                        False
        in
        matchesNumber || matchesBreederHive


matchesStatus : Maybe BatchStatus -> { b | status : BatchStatus } -> Bool
matchesStatus maybeStatus batch =
    case maybeStatus of
        Nothing ->
            True

        Just status ->
            batch.status == status


filterBatches :
    String
    -> Maybe BatchStatus
    -> List { q | id : String, hiveNumber : Int }
    -> List { b | number : String, status : BatchStatus, breederQueenId : String }
    -> List { b | number : String, status : BatchStatus, breederQueenId : String }
filterBatches query maybeStatus breederQueens batches =
    batches
        |> List.filter (\b -> matchesSearch query breederQueens b && matchesStatus maybeStatus b)


type BreedingFrameNfcTarget
    = TargetBatch String
    | TargetSeriesList


isActiveBatchStatus : BatchStatus -> Bool
isActiveBatchStatus status =
    case status of
        InStarter ->
            True

        InFinisher ->
            True

        InIncubator ->
            True

        _ ->
            False


isBreedingFrameInActiveBatch : String -> List { a | breedingFrameId : Maybe String, status : BatchStatus } -> Bool
isBreedingFrameInActiveBatch frameId batches =
    List.any
        (\batch -> batch.breedingFrameId == Just frameId && isActiveBatchStatus batch.status)
        batches


isBreedingFrameNumberUnique : String -> Maybe String -> List { a | id : String, number : String } -> Bool
isBreedingFrameNumberUnique candidateNumber excludeId frames =
    let
        normalized =
            String.toLower (String.trim candidateNumber)
    in
    normalized
        /= ""
        && not
            (List.any
                (\frame ->
                    Just frame.id
                        /= excludeId
                        && String.toLower (String.trim frame.number)
                        == normalized
                )
                frames
            )


isBreedingFrameNfcTagUnique : String -> Maybe String -> List { a | id : String, nfcTagId : String } -> Bool
isBreedingFrameNfcTagUnique candidateTag excludeId frames =
    let
        normalized =
            String.toLower (String.trim candidateTag)
    in
    normalized
        /= ""
        && not
            (List.any
                (\frame ->
                    Just frame.id
                        /= excludeId
                        && String.toLower (String.trim frame.nfcTagId)
                        == normalized
                )
                frames
            )


{-| Resolves the NFC scan destination for a breeding frame key (frame ID or NFC tag ID):

1.  Active batch (`W_STARTERZE`, `W_FINISHERZE`, `W_CIEPLARCE`) assigned to the frame.
2.  Nearest scheduled batch (`ZAPLANOWANA`) assigned to the frame, ordered by earliest graft date.
3.  General queen-rearing series list.

-}
resolveBreedingFrameNfcTarget :
    String
    -> List { a | id : String, nfcTagId : String }
    -> List { b | id : String, status : BatchStatus, breedingFrameId : Maybe String, graftedAt : String, number : String }
    -> BreedingFrameNfcTarget
resolveBreedingFrameNfcTarget frameKey frames batches =
    let
        trimmedKey =
            String.trim frameKey

        matchedFrame =
            List.filter (\frame -> frame.id == trimmedKey || frame.nfcTagId == trimmedKey) frames
                |> List.head
    in
    case matchedFrame of
        Nothing ->
            TargetSeriesList

        Just frame ->
            let
                frameBatches =
                    List.filter (\batch -> batch.breedingFrameId == Just frame.id) batches

                activeBatches =
                    List.filter (\batch -> isActiveBatchStatus batch.status) frameBatches
            in
            case List.head activeBatches of
                Just activeBatch ->
                    TargetBatch activeBatch.id

                Nothing ->
                    let
                        plannedSortKey batch =
                            let
                                dateStr =
                                    String.left 10 (String.trim batch.graftedAt)
                            in
                            if dateStr == "" then
                                ( 1, "", batch.number )

                            else
                                ( 0, dateStr, batch.number )

                        nearestPlanned =
                            frameBatches
                                |> List.filter (\batch -> batch.status == Planned)
                                |> List.sortWith (\a b -> compare (plannedSortKey a) (plannedSortKey b))
                                |> List.head
                    in
                    case nearestPlanned of
                        Just plannedBatch ->
                            TargetBatch plannedBatch.id

                        Nothing ->
                            TargetSeriesList


eligibleCombineTargets : { a | id : String, graftedAt : String } -> List { b | id : String, status : BatchStatus, graftedAt : String } -> List { b | id : String, status : BatchStatus, graftedAt : String }
eligibleCombineTargets source batches =
    let
        sourceDay =
            String.left 10 (String.trim source.graftedAt)
    in
    if String.length sourceDay < 10 then
        []

    else
        List.filter
            (\target ->
                target.id
                    /= source.id
                    && (target.status == InStarter || target.status == InFinisher)
                    && (String.left 10 (String.trim target.graftedAt) == sourceDay)
            )
            batches


{-| Calculate the new accepted cell count after combining a source series into a
target series. The target keeps the accepted cells already recorded in the
system, and the source contributes the count entered in the combine form.
-}
calculateCombinedAcceptedCount : { a | acceptedCount : Maybe Int } -> Int -> Int
calculateCombinedAcceptedCount target sourceAcceptedCount =
    Maybe.withDefault 0 target.acceptedCount + Basics.max 0 sourceAcceptedCount


{-| Validate whether source batch can be combined into target batch.
-}
validateCombine : { a | id : String, status : BatchStatus, graftedAt : String } -> { b | id : String, status : BatchStatus, graftedAt : String, breedingFrameId : Maybe String } -> Result String ()
validateCombine source target =
    let
        sourceDay =
            String.left 10 (String.trim source.graftedAt)

        targetDay =
            String.left 10 (String.trim target.graftedAt)
    in
    if source.status /= InStarter then
        Err "Only a series in starter status can be combined."

    else if source.id == target.id then
        Err "Cannot combine a series with itself."

    else if target.status /= InStarter && target.status /= InFinisher then
        Err "Target series must be in starter or finisher status."

    else if String.length sourceDay < 10 || targetDay /= sourceDay then
        Err "Series must share the same graft date."

    else if target.breedingFrameId == Nothing then
        Err "Target series must have a breeding frame assigned."

    else
        Ok ()
