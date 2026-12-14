module QueenRearing.Occupancy exposing (ColonyAssignmentCheck, ColonyAvailability(..), OccupancyPeriod, checkColonyAssignment, colonyOccupancyPeriods, finisherOccupancyPeriod, isBatchReservingStage, isColonyAvailableForPeriod, isHandover, periodsConflict, starterOccupancyPeriod)

import QueenRearing.Dates exposing (..)
import QueenRearing.Schedule exposing (..)
import String


type alias OccupancyPeriod =
    { batchId : String
    , batchNumber : String
    , startDate : String
    , endDate : String
    }


type ColonyAvailability
    = Available
    | Reserved


starterOccupancyPeriod :
    { b
        | id : String
        , number : String
        , graftedAt : String
        , starterDurationDays : Int
        , starterTransferAt : Maybe String
        , starterColonyId : Maybe String
    }
    -> Maybe OccupancyPeriod
starterOccupancyPeriod batch =
    case batch.starterColonyId of
        Just _ ->
            let
                graftDate =
                    String.left 10 (String.trim batch.graftedAt)
            in
            if isValidDateStr graftDate then
                let
                    transferDate =
                        resolveMilestoneDate batch.starterTransferAt batch.starterDurationDays graftDate
                in
                Just
                    { batchId = batch.id
                    , batchNumber = batch.number
                    , startDate = graftDate
                    , endDate = transferDate
                    }

            else
                Nothing

        Nothing ->
            Nothing


finisherOccupancyPeriod :
    { b
        | id : String
        , number : String
        , graftedAt : String
        , starterDurationDays : Int
        , isolationDay : Int
        , starterTransferAt : Maybe String
        , isolationAt : Maybe String
        , finisherColonyId : Maybe String
    }
    -> Maybe OccupancyPeriod
finisherOccupancyPeriod batch =
    case batch.finisherColonyId of
        Just _ ->
            let
                graftDate =
                    String.left 10 (String.trim batch.graftedAt)
            in
            if isValidDateStr graftDate then
                let
                    transferDate =
                        resolveMilestoneDate batch.starterTransferAt batch.starterDurationDays graftDate

                    isolationDate =
                        resolveMilestoneDate batch.isolationAt batch.isolationDay graftDate
                in
                Just
                    { batchId = batch.id
                    , batchNumber = batch.number
                    , startDate = transferDate
                    , endDate = isolationDate
                    }

            else
                Nothing

        Nothing ->
            Nothing


periodsConflict : DateRange -> DateRange -> Bool
periodsConflict p1 p2 =
    p1.startDate < p2.endDate && p2.startDate < p1.endDate


isHandover : DateRange -> DateRange -> Bool
isHandover p1 p2 =
    not (periodsConflict p1 p2)
        && (p1.endDate == p2.startDate || p2.endDate == p1.startDate)


type alias ColonyAssignmentCheck =
    { conflicts : List OccupancyPeriod
    , handovers : List OccupancyPeriod
    }


colonyOccupancyPeriods :
    String
    -> Bool
    ->
        List
            { b
                | id : String
                , number : String
                , graftedAt : String
                , starterDurationDays : Int
                , isolationDay : Int
                , starterTransferAt : Maybe String
                , isolationAt : Maybe String
                , starterColonyId : Maybe String
                , finisherColonyId : Maybe String
            }
    -> List OccupancyPeriod
colonyOccupancyPeriods colonyId isStarter batches =
    batches
        |> List.filterMap
            (\batch ->
                if isStarter then
                    if batch.starterColonyId == Just colonyId then
                        starterOccupancyPeriod batch

                    else
                        Nothing

                else if batch.finisherColonyId == Just colonyId then
                    finisherOccupancyPeriod batch

                else
                    Nothing
            )
        |> List.sortWith (\a b -> compare a.startDate b.startDate)


isBatchReservingStage : Bool -> BatchStatus -> Bool
isBatchReservingStage isStarter status =
    if isStarter then
        status == Planned || status == InStarter

    else
        status == Planned || status == InStarter || status == InFinisher


checkColonyAssignment :
    String
    -> Bool
    -> Maybe String
    -> DateRange
    ->
        List
            { b
                | id : String
                , number : String
                , status : BatchStatus
                , graftedAt : String
                , starterDurationDays : Int
                , isolationDay : Int
                , starterTransferAt : Maybe String
                , isolationAt : Maybe String
                , starterColonyId : Maybe String
                , finisherColonyId : Maybe String
            }
    -> ColonyAssignmentCheck
checkColonyAssignment colonyId isStarter maybeExcludeBatchId candidatePeriod batches =
    if not (isValidDateStr candidatePeriod.startDate && isValidDateStr candidatePeriod.endDate) then
        { conflicts = [], handovers = [] }

    else
        let
            reservingBatches =
                batches
                    |> List.filter
                        (\b ->
                            case maybeExcludeBatchId of
                                Just excludeId ->
                                    b.id /= excludeId && isBatchReservingStage isStarter b.status

                                Nothing ->
                                    isBatchReservingStage isStarter b.status
                        )

            existingPeriods =
                colonyOccupancyPeriods colonyId isStarter reservingBatches

            toRange p =
                { startDate = p.startDate, endDate = p.endDate }
        in
        { conflicts = List.filter (periodsConflict candidatePeriod << toRange) existingPeriods
        , handovers = List.filter (isHandover candidatePeriod << toRange) existingPeriods
        }


isColonyAvailableForPeriod :
    String
    -> Bool
    -> Maybe String
    -> DateRange
    ->
        List
            { b
                | id : String
                , number : String
                , status : BatchStatus
                , graftedAt : String
                , starterDurationDays : Int
                , isolationDay : Int
                , starterTransferAt : Maybe String
                , isolationAt : Maybe String
                , starterColonyId : Maybe String
                , finisherColonyId : Maybe String
            }
    -> Bool
isColonyAvailableForPeriod colonyId isStarter maybeExcludeBatchId candidatePeriod batches =
    List.isEmpty (checkColonyAssignment colonyId isStarter maybeExcludeBatchId candidatePeriod batches).conflicts
