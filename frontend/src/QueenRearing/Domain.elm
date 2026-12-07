module QueenRearing.Domain exposing
    ( ActionAlert
    , AnalyticsFilter
    , AvailabilityBatchDetail
    , AvailabilityCountSource(..)
    , AvailabilityEmptyReason(..)
    , AvailabilityKind(..)
    , AvailabilityRange
    , AvailabilityResult
    , AvailabilityRow
    , BatchStatus(..)
    , BreedingFrameNfcTarget(..)
    , CalendarDay
    , CalendarEvent
    , CalendarStage(..)
    , CalendarWeek
    , ColonyAssignmentCheck
    , ColonyAvailability(..)
    , DateRange
    , EventTiming(..)
    , OccupancyPeriod
    , OutcomeRate
    , OutcomeSummary
    , QueenRearingDefaults
    , Schedule
    , SortableBatch
    , TrelloBatchExport
    , TrelloCardPayload
    , TrelloChecklistItem
    , TrelloLabelSpec
    , TrelloResourceAssignment
    , TrelloSettings
    , Urgency(..)
    , addCalendarDays
    , batchActionAlert
    , batchStatusFromFilterString
    , batchStatusToFilterString
    , buildTrelloBatchExport
    , buildTrelloCardPayload
    , calculateBatchEvents
    , calculateCalendarEvents
    , calculateCombinedAcceptedCount
    , calculateLineAvailability
    , calculateOutcomeSummary
    , calculateSchedule
    , checkColonyAssignment
    , classifyEventTiming
    , classifyUrgency
    , colonyOccupancyPeriods
    , dayOfWeekFromDate
    , defaultSettings
    , eligibleCombineTargets
    , eligibleTransition
    , extractTrelloBoardIdFromUrl
    , filterBatches
    , filterCompletedBatchesForAnalytics
    , finisherOccupancyPeriod
    , formatActionAlert
    , formatPercentage
    , formatTrelloChecklistDate
    , getCalendarWeek
    , isActionAlertDue
    , isActiveBatchStatus
    , isBreedingFrameInActiveBatch
    , isBreedingFrameNfcTagUnique
    , isBreedingFrameNumberUnique
    , isColonyAvailableForPeriod
    , isHandover
    , isValidDateStr
    , matchesSearch
    , matchesStatus
    , nextAction
    , normalizeAvailabilityRange
    , periodsConflict
    , queenLineLabel
    , resolveAvailabilityCount
    , resolveBreedingFrameNfcTarget
    , resolveMatedDate
    , resolveMilestoneDate
    , resolveTrelloTargetListId
    , resolveVirginDate
    , sortBatches
    , stageLabel
    , starterOccupancyPeriod
    , validAcceptedCount
    , validDefaults
    , validEmergenceCount
    , validateCombine
    )

import Dict
import Set
import String


type alias QueenRearingDefaults =
    { graftCount : Int
    , starterDurationDays : Int
    , isolationDay : Int
    , emergenceDay : Int
    }


type alias Schedule =
    { starterTransferAt : String
    , isolationAt : String
    , emergenceAt : String
    }


type alias DateRange =
    { startDate : String
    , endDate : String
    }


type alias OccupancyPeriod =
    { batchId : String
    , batchNumber : String
    , startDate : String
    , endDate : String
    }


type BatchStatus
    = Planned
    | InStarter
    | InFinisher
    | InIncubator
    | Completed


type ColonyAvailability
    = Available
    | Reserved


type CalendarStage
    = StageGrafting
    | StageTransfer
    | StageIsolation
    | StageEmergence


type EventTiming
    = EventOverdue
    | EventToday
    | EventFuture


type alias CalendarEvent =
    { batchId : String
    , batchNumber : String
    , stage : CalendarStage
    , date : String
    }


type alias CalendarDay =
    { date : String
    , dayOfWeek : Int
    , isToday : Bool
    , events : List CalendarEvent
    }


type alias CalendarWeek =
    { startDate : String
    , endDate : String
    , days : List CalendarDay
    }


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


defaultSettings : QueenRearingDefaults
defaultSettings =
    { graftCount = 24
    , starterDurationDays = 1
    , isolationDay = 10
    , emergenceDay = 12
    }


validDefaults : QueenRearingDefaults -> Bool
validDefaults settings =
    settings.graftCount > 0
        && settings.starterDurationDays >= 1
        && settings.starterDurationDays <= 10
        && settings.isolationDay > settings.starterDurationDays
        && settings.emergenceDay >= settings.isolationDay


validAcceptedCount : Int -> Int -> Bool
validAcceptedCount graftCount acceptedCount =
    graftCount > 0 && acceptedCount >= 0 && acceptedCount <= graftCount


validEmergenceCount : Int -> Int -> Bool
validEmergenceCount acceptedCount emergedCount =
    acceptedCount >= 0 && emergedCount >= 0 && emergedCount <= acceptedCount


eligibleTransition : BatchStatus -> Int -> BatchStatus -> Bool
eligibleTransition current acceptedCount next =
    case ( current, next ) of
        ( Planned, InStarter ) ->
            True

        ( InStarter, InFinisher ) ->
            acceptedCount > 0

        ( InStarter, Completed ) ->
            acceptedCount == 0

        ( InFinisher, InIncubator ) ->
            acceptedCount > 0

        ( InFinisher, Completed ) ->
            True

        ( InIncubator, Completed ) ->
            True

        _ ->
            False


calculateSchedule : QueenRearingDefaults -> String -> Maybe Schedule
calculateSchedule settings graftedAt =
    if not (validDefaults settings) then
        Nothing

    else
        Just
            { starterTransferAt = addCalendarDays settings.starterDurationDays graftedAt
            , isolationAt = addCalendarDays settings.isolationDay graftedAt
            , emergenceAt = addCalendarDays settings.emergenceDay graftedAt
            }


daysInMonthList : Int -> List Int
daysInMonthList y =
    let
        leap =
            (modBy 4 y == 0 && modBy 100 y /= 0) || (modBy 400 y == 0)
    in
    [ 31, if leap then 29 else 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31 ]


dateToDays : Int -> Int -> Int -> Int
dateToDays y m d =
    let
        prevYears =
            y - 1

        leapYears =
            prevYears // 4 - prevYears // 100 + prevYears // 400

        daysInYears =
            prevYears * 365 + leapYears

        daysInPrevMonths =
            List.sum (List.take (m - 1) (daysInMonthList y))
    in
    daysInYears + daysInPrevMonths + d


daysToDate : Int -> DateParts
daysToDate totalDays =
    let
        approxY =
            Basics.max 1 (totalDays // 365)

        findY yr =
            if dateToDays (yr + 1) 1 1 > totalDays then
                yr

            else
                findY (yr + 1)

        y =
            findY (approxY - 1)

        dayOfYear =
            totalDays - dateToDays y 1 1 + 1

        mList =
            daysInMonthList y

        cumDays =
            Tuple.second
                (List.foldl
                    (\x ( acc, res ) ->
                        let
                            newAcc =
                                acc + x
                        in
                        ( newAcc, res ++ [ newAcc ] )
                    )
                    ( 0, [] )
                    mList
                )

        findM mo lst prevCum =
            case lst of
                c :: rest ->
                    if dayOfYear <= c then
                        ( mo, dayOfYear - prevCum )

                    else
                        findM (mo + 1) rest c

                [] ->
                    ( 12, 31 )

        ( m, d ) =
            findM 1 cumDays 0
    in
    { year = y, month = m, day = d }


addCalendarDays : Int -> String -> String
addCalendarDays offset localDate =
    case String.split "-" (String.left 10 localDate) |> List.filterMap String.toInt of
        [ year, month, day ] ->
            let
                total =
                    dateToDays year month day + offset
            in
            if total < 1 then
                localDate

            else
                formatDate (daysToDate total)

        _ ->
            localDate


dayOfWeekFromDate : String -> Int
dayOfWeekFromDate localDate =
    case String.split "-" (String.left 10 localDate) |> List.filterMap String.toInt of
        [ year, month, day ] ->
            let
                total =
                    dateToDays year month day

                m =
                    modBy 7 total
            in
            if m == 0 then
                7

            else
                m

        _ ->
            1


type alias DateParts =
    { year : Int, month : Int, day : Int }


stageLabel : Bool -> CalendarStage -> String
stageLabel english stage =
    case stage of
        StageGrafting ->
            if english then
                "Grafting"

            else
                "Przekładanie"

        StageTransfer ->
            if english then
                "Transfer"

            else
                "Transfer"

        StageIsolation ->
            if english then
                "Isolation"

            else
                "Izolacja"

        StageEmergence ->
            if english then
                "Emergence"

            else
                "Wygryzienie"


classifyEventTiming : String -> String -> EventTiming
classifyEventTiming today date =
    if date < today then
        EventOverdue

    else if date == today then
        EventToday

    else
        EventFuture


calculateBatchEvents : { b | id : String, number : String, status : BatchStatus, graftedAt : String, starterDurationDays : Int, isolationDay : Int, emergenceDay : Int, starterTransferAt : Maybe String, isolationAt : Maybe String, emergenceAt : Maybe String } -> List CalendarEvent
calculateBatchEvents batch =
    if batch.status == Completed then
        []

    else
        let
            graftDate =
                String.left 10 (String.trim batch.graftedAt)
        in
        if String.length graftDate < 10 then
            []

        else
            let
                starterDate =
                    resolveMilestoneDate batch.starterTransferAt batch.starterDurationDays graftDate

                finisherDate =
                    resolveMilestoneDate batch.isolationAt batch.isolationDay graftDate

                emergenceDate =
                    resolveMilestoneDate batch.emergenceAt batch.emergenceDay graftDate
            in
            [ { batchId = batch.id, batchNumber = batch.number, stage = StageGrafting, date = graftDate }
            , { batchId = batch.id, batchNumber = batch.number, stage = StageTransfer, date = starterDate }
            , { batchId = batch.id, batchNumber = batch.number, stage = StageIsolation, date = finisherDate }
            , { batchId = batch.id, batchNumber = batch.number, stage = StageEmergence, date = emergenceDate }
            ]


resolveMilestoneDate : Maybe String -> Int -> String -> String
resolveMilestoneDate maybeDate offsetDays graftDate =
    case maybeDate of
        Just raw ->
            let
                trimmed =
                    String.left 10 (String.trim raw)
            in
            if String.length trimmed == 10 then
                trimmed

            else
                addCalendarDays offsetDays graftDate

        Nothing ->
            addCalendarDays offsetDays graftDate


stageOrder : CalendarStage -> Int
stageOrder stage =
    case stage of
        StageGrafting ->
            0

        StageTransfer ->
            1

        StageIsolation ->
            2

        StageEmergence ->
            3


calculateCalendarEvents : List { b | id : String, number : String, status : BatchStatus, graftedAt : String, starterDurationDays : Int, isolationDay : Int, emergenceDay : Int, starterTransferAt : Maybe String, isolationAt : Maybe String, emergenceAt : Maybe String } -> List CalendarEvent
calculateCalendarEvents batches =
    batches
        |> List.concatMap calculateBatchEvents
        |> List.sortWith compareCalendarEvent


compareCalendarEvent : CalendarEvent -> CalendarEvent -> Order
compareCalendarEvent a b =
    case compare a.date b.date of
        EQ ->
            case compareSeriesNumber b.batchNumber a.batchNumber of
                EQ ->
                    compare (stageOrder a.stage) (stageOrder b.stage)

                other ->
                    other

        other ->
            other


getCalendarWeek : String -> Int -> List CalendarEvent -> CalendarWeek
getCalendarWeek today weekOffset allEvents =
    let
        refDate =
            if String.length (String.left 10 today) == 10 then
                String.left 10 today

            else
                "2026-11-28"

        dow =
            dayOfWeekFromDate refDate

        offsetToMonday =
            1 - dow + (weekOffset * 7)

        monday =
            addCalendarDays offsetToMonday refDate

        days =
            List.range 0 6
                |> List.map
                    (\i ->
                        let
                            dayDate =
                                addCalendarDays i monday

                            dayEvents =
                                List.filter (\e -> e.date == dayDate) allEvents
                        in
                        { date = dayDate
                        , dayOfWeek = i + 1
                        , isToday = (dayDate == refDate)
                        , events = dayEvents
                        }
                    )

        sunday =
            addCalendarDays 6 monday
    in
    { startDate = monday
    , endDate = sunday
    , days = days
    }


formatDate : DateParts -> String
formatDate date =
    String.padLeft 4 '0' (String.fromInt date.year)
        ++ "-"
        ++ String.padLeft 2 '0' (String.fromInt date.month)
        ++ "-"
        ++ String.padLeft 2 '0' (String.fromInt date.day)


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


compareSeriesNumber : String -> String -> Order
compareSeriesNumber left right =
    let
        key value =
            case String.split "/" value of
                [ year, number ] ->
                    ( Maybe.withDefault 0 (String.toInt year), Maybe.withDefault 0 (String.toInt number), value )

                _ ->
                    ( 0, Maybe.withDefault 0 (String.toInt value), value )
    in
    compare (key left) (key right)


parseDate : String -> Maybe DateParts
parseDate s =
    case String.split "-" (String.left 10 (String.trim s)) |> List.filterMap String.toInt of
        [ y, m, d ] ->
            if y > 0 && m >= 1 && m <= 12 && d >= 1 && d <= 31 then
                Just { year = y, month = m, day = d }

            else
                Nothing

        _ ->
            Nothing


isValidDateStr : String -> Bool
isValidDateStr s =
    parseDate s /= Nothing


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
                |> Maybe.andThen (\d -> if isValidDateStr d then Just ( StageTransfer, d ) else Nothing)

        InFinisher ->
            batch.isolationAt
                |> Maybe.map String.trim
                |> Maybe.andThen (\d -> if isValidDateStr d then Just ( StageIsolation, d ) else Nothing)

        InIncubator ->
            batch.emergenceAt
                |> Maybe.map String.trim
                |> Maybe.andThen (\d -> if isValidDateStr d then Just ( StageEmergence, d ) else Nothing)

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


type alias AnalyticsFilter =
    { startDate : String
    , endDate : String
    , breederQueenId : String
    }


type alias OutcomeRate =
    { numerator : Int
    , denominator : Int
    , percentage : Maybe Float
    }


type alias OutcomeSummary b =
    { batches : List b
    , batchCount : Int
    , totalGrafted : Int
    , totalAccepted : Int
    , totalEmerged : Int
    , acceptanceRate : OutcomeRate
    , emergenceRate : OutcomeRate
    }


filterCompletedBatchesForAnalytics :
    AnalyticsFilter
    -> List { b | status : BatchStatus, graftedAt : String, breederQueenId : String }
    -> List { b | status : BatchStatus, graftedAt : String, breederQueenId : String }
filterCompletedBatchesForAnalytics filter batches =
    let
        startDate =
            String.trim filter.startDate

        endDate =
            String.trim filter.endDate

        hasStart =
            isValidDateStr startDate

        hasEnd =
            isValidDateStr endDate

        breederFilter =
            String.trim filter.breederQueenId

        matchesBatch batch =
            let
                graftDate =
                    String.left 10 (String.trim batch.graftedAt)

                matchesStart =
                    if hasStart then
                        isValidDateStr graftDate && graftDate >= startDate

                    else
                        True

                matchesEnd =
                    if hasEnd then
                        isValidDateStr graftDate && graftDate <= endDate

                    else
                        True

                matchesBreeder =
                    if breederFilter == "" || breederFilter == "all" then
                        True

                    else
                        batch.breederQueenId == breederFilter
            in
            batch.status == Completed && matchesStart && matchesEnd && matchesBreeder
    in
    List.filter matchesBatch batches


calculateOutcomeSummary :
    AnalyticsFilter
    ->
        List
            { b
                | status : BatchStatus
                , graftedAt : String
                , breederQueenId : String
                , graftCount : Int
                , acceptedCount : Maybe Int
                , emergedCount : Maybe Int
            }
    ->
        OutcomeSummary
            { b
                | status : BatchStatus
                , graftedAt : String
                , breederQueenId : String
                , graftCount : Int
                , acceptedCount : Maybe Int
                , emergedCount : Maybe Int
            }
calculateOutcomeSummary filter batches =
    let
        includedBatches =
            filterCompletedBatchesForAnalytics filter batches

        totalGrafted =
            includedBatches
                |> List.map (\b -> max 0 b.graftCount)
                |> List.sum

        totalAccepted =
            includedBatches
                |> List.filterMap .acceptedCount
                |> List.map (max 0)
                |> List.sum

        totalEmerged =
            includedBatches
                |> List.filterMap .emergedCount
                |> List.map (max 0)
                |> List.sum

        buildRate pairs =
            let
                num =
                    pairs |> List.map Tuple.first |> List.sum

                den =
                    pairs |> List.map Tuple.second |> List.sum
            in
            { numerator = num
            , denominator = den
            , percentage =
                if den > 0 then
                    Just (toFloat num / toFloat den * 100)

                else
                    Nothing
            }

        acceptancePairs =
            includedBatches
                |> List.filterMap
                    (\b ->
                        if b.graftCount > 0 then
                            Maybe.map (\acc -> ( max 0 acc, b.graftCount )) b.acceptedCount

                        else
                            Nothing
                    )

        emergencePairs =
            includedBatches
                |> List.filterMap
                    (\b ->
                        Maybe.map2
                            (\acc em ->
                                if acc > 0 then
                                    Just ( max 0 em, acc )

                                else
                                    Nothing
                            )
                            b.acceptedCount
                            b.emergedCount
                            |> Maybe.andThen identity
                    )
    in
    { batches = includedBatches
    , batchCount = List.length includedBatches
    , totalGrafted = totalGrafted
    , totalAccepted = totalAccepted
    , totalEmerged = totalEmerged
    , acceptanceRate = buildRate acceptancePairs
    , emergenceRate = buildRate emergencePairs
    }


formatPercentage : Float -> String
formatPercentage pct =
    let
        tenths =
            round (pct * 10)

        whole =
            tenths // 10

        frac =
            modBy 10 tenths
    in
    if frac == 0 then
        String.fromInt whole ++ "%"

    else
        String.fromInt whole ++ "." ++ String.fromInt frac ++ "%"


type alias TrelloResourceAssignment =
    { colonyId : String
    , colonyName : String
    , hiveNumber : Int
    , startDate : String
    , endDate : String
    , conflictStatus : String
    , conflictBatchNumbers : List String
    , handoverBatchNumbers : List String
    }


type alias TrelloBatchExport =
    { batchId : String
    , batchNumber : String
    , status : String
    , graftedAt : String
    , starterTransferAt : Maybe String
    , isolationAt : Maybe String
    , emergenceAt : Maybe String
    , starter : Maybe TrelloResourceAssignment
    , finisher : Maybe TrelloResourceAssignment
    , labels : List String
    , description : String
    }


batchStatusLabel : BatchStatus -> String
batchStatusLabel status =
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


buildTrelloBatchExport :
    { a
        | id : String
        , number : String
        , status : BatchStatus
        , graftedAt : String
        , starterDurationDays : Int
        , isolationDay : Int
        , starterTransferAt : Maybe String
        , isolationAt : Maybe String
        , emergenceAt : Maybe String
        , starterColonyId : Maybe String
        , finisherColonyId : Maybe String
    }
    -> List { c | id : String, name : String, hiveNumber : Int }
    -> List { d | id : String, name : String, hiveNumber : Int }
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
    -> TrelloBatchExport
buildTrelloBatchExport batch starterColonies finisherColonies allBatches =
    let
        resolveAssignment isStarter maybeColonyId colonies maybePeriod =
            maybeColonyId
                |> Maybe.map
                    (\colonyId ->
                        let
                            maybeColony =
                                List.filter (\c -> c.id == colonyId) colonies |> List.head

                            colonyName =
                                case maybeColony of
                                    Just col ->
                                        if String.trim col.name == "" then
                                            "Ul " ++ String.fromInt col.hiveNumber

                                        else
                                            col.name ++ " (Ul " ++ String.fromInt col.hiveNumber ++ ")"

                                    Nothing ->
                                        colonyId

                            hiveNum =
                                maybeColony |> Maybe.map .hiveNumber |> Maybe.withDefault 0

                            ( startDate, endDate ) =
                                case maybePeriod of
                                    Just p ->
                                        ( p.startDate, p.endDate )

                                    Nothing ->
                                        ( "", "" )

                            check =
                                checkColonyAssignment colonyId isStarter (Just batch.id) { startDate = startDate, endDate = endDate } allBatches

                            conflictStatus =
                                if not (List.isEmpty check.conflicts) then
                                    "conflict"

                                else if not (List.isEmpty check.handovers) then
                                    "handover"

                                else
                                    "none"
                        in
                        { colonyId = colonyId
                        , colonyName = colonyName
                        , hiveNumber = hiveNum
                        , startDate = startDate
                        , endDate = endDate
                        , conflictStatus = conflictStatus
                        , conflictBatchNumbers = List.map .batchNumber check.conflicts
                        , handoverBatchNumbers = List.map .batchNumber check.handovers
                        }
                    )

        starterAssignment =
            resolveAssignment True batch.starterColonyId starterColonies (starterOccupancyPeriod batch)

        finisherAssignment =
            resolveAssignment False batch.finisherColonyId finisherColonies (finisherOccupancyPeriod batch)

        formatResourceLine role assignment =
            let
                dates =
                    if assignment.startDate /= "" && assignment.endDate /= "" then
                        assignment.startDate ++ " – " ++ assignment.endDate

                    else
                        "brak terminu"

                statusNote =
                    case assignment.conflictStatus of
                        "conflict" ->
                            " [KONFLIKT: " ++ String.join ", " assignment.conflictBatchNumbers ++ "]"

                        "handover" ->
                            " [HANDOVER: " ++ String.join ", " assignment.handoverBatchNumbers ++ "]"

                        _ ->
                            " [OK]"
            in
            role ++ ": " ++ assignment.colonyName ++ " (" ++ dates ++ ")" ++ statusNote

        hasConflict =
            (starterAssignment |> Maybe.map (\a -> a.conflictStatus == "conflict") |> Maybe.withDefault False)
                || (finisherAssignment |> Maybe.map (\a -> a.conflictStatus == "conflict") |> Maybe.withDefault False)

        hasHandover =
            (starterAssignment |> Maybe.map (\a -> a.conflictStatus == "handover") |> Maybe.withDefault False)
                || (finisherAssignment |> Maybe.map (\a -> a.conflictStatus == "handover") |> Maybe.withDefault False)

        labels =
            List.filterMap identity
                [ starterAssignment |> Maybe.map (\a -> "Starter: " ++ a.colonyName)
                , finisherAssignment |> Maybe.map (\a -> "Finisher: " ++ a.colonyName)
                , if hasConflict then
                    Just "Konflikt zasobów"

                  else
                    Nothing
                , if not hasConflict && hasHandover then
                    Just "Handover"

                  else
                    Nothing
                ]

        descriptionLines =
            List.filterMap identity
                [ Just ("Seria: " ++ batch.number ++ " (" ++ batchStatusLabel batch.status ++ ")")
                , if String.trim batch.graftedAt /= "" then
                    Just ("Szczepienie: " ++ String.left 10 (String.trim batch.graftedAt))

                  else
                    Nothing
                , starterAssignment |> Maybe.map (formatResourceLine "Starter")
                , finisherAssignment |> Maybe.map (formatResourceLine "Finisher")
                ]
    in
    { batchId = batch.id
    , batchNumber = batch.number
    , status = batchStatusLabel batch.status
    , graftedAt = String.left 10 (String.trim batch.graftedAt)
    , starterTransferAt = batch.starterTransferAt
    , isolationAt = batch.isolationAt
    , emergenceAt = batch.emergenceAt
    , starter = starterAssignment
    , finisher = finisherAssignment
    , labels = labels
    , description = String.join "\n" descriptionLines
    }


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
    normalized /= ""
        && not
            (List.any
                (\frame ->
                    Just frame.id /= excludeId
                        && String.toLower (String.trim frame.number) == normalized
                )
                frames
            )


isBreedingFrameNfcTagUnique : String -> Maybe String -> List { a | id : String, nfcTagId : String } -> Bool
isBreedingFrameNfcTagUnique candidateTag excludeId frames =
    let
        normalized =
            String.toLower (String.trim candidateTag)
    in
    normalized /= ""
        && not
            (List.any
                (\frame ->
                    Just frame.id /= excludeId
                        && String.toLower (String.trim frame.nfcTagId) == normalized
                )
                frames
            )


{-| Resolves the NFC scan destination for a breeding frame key (frame ID or NFC tag ID):
1. Active batch (`W_STARTERZE`, `W_FINISHERZE`, `W_CIEPLARCE`) assigned to the frame.
2. Nearest scheduled batch (`ZAPLANOWANA`) assigned to the frame, ordered by earliest graft date.
3. General queen-rearing series list.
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


type alias TrelloSettings =
    { apiKey : String
    , token : String
    , boardId : String
    , listId : String
    , listStarterId : String
    , listFinisherId : String
    , listIncubatorId : String
    , listCompletedId : String
    }


type alias TrelloChecklistItem =
    { name : String
    , checked : Bool
    }


type alias TrelloLabelSpec =
    { name : String
    , color : String
    }


type alias TrelloCardPayload =
    { batchId : String
    , name : String
    , description : String
    , due : Maybe String
    , labels : List TrelloLabelSpec
    , checklistName : String
    , checklistItems : List TrelloChecklistItem
    , targetListId : String
    }


{-| Formats an ISO date string (YYYY-MM-DD...) as `[DD/MM/YYYY]` for Trello checklists.
-}
formatTrelloChecklistDate : String -> String
formatTrelloChecklistDate rawDate =
    let
        dateStr =
            String.left 10 (String.trim rawDate)
    in
    if isValidDateStr dateStr then
        let
            year =
                String.slice 0 4 dateStr

            month =
                String.slice 5 7 dateStr

            day =
                String.slice 8 10 dateStr
        in
        "[" ++ day ++ "/" ++ month ++ "/" ++ year ++ "]"

    else
        ""


{-| Resolves the target Trello list ID for a given batch status, falling back to the default list ID.
-}
resolveTrelloTargetListId : TrelloSettings -> BatchStatus -> String
resolveTrelloTargetListId settings status =
    let
        pick configured =
            if String.trim configured /= "" then
                String.trim configured

            else
                String.trim settings.listId
    in
    case status of
        Planned ->
            String.trim settings.listId

        InStarter ->
            pick settings.listStarterId

        InFinisher ->
            pick settings.listFinisherId

        InIncubator ->
            pick settings.listIncubatorId

        Completed ->
            pick settings.listCompletedId


{-| Builds a Free-Tier Trello card payload (name, rich text description, due date, labels, dated checklist, target list).
-}
buildTrelloCardPayload :
    Bool
    -> TrelloSettings
    ->
        { a
            | id : String
            , number : String
            , status : BatchStatus
            , breederQueenId : String
            , breedingFrameId : Maybe String
            , graftCount : Int
            , acceptedCount : Maybe Int
            , emergedCount : Maybe Int
            , incubatorBar : Maybe String
            , graftedAt : String
            , starterDurationDays : Int
            , isolationDay : Int
            , emergenceDay : Int
            , starterTransferAt : Maybe String
            , isolationAt : Maybe String
            , emergenceAt : Maybe String
            , starterColonyId : Maybe String
            , finisherColonyId : Maybe String
        }
    -> List { q | id : String, breed : String, line : String, hiveNumber : Int, markingColor : String, markingCode : String }
    -> List { c | id : String, name : String, hiveNumber : Int }
    -> List { d | id : String, name : String, hiveNumber : Int }
    -> List { f | id : String, number : String, larvaeCount : Int }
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
    -> TrelloCardPayload
buildTrelloCardPayload isEnglish settings batch breederQueens starterColonies finisherColonies breedingFrames allBatches =
    let
        tr en pl =
            if isEnglish then
                en

            else
                pl

        baseExport =
            buildTrelloBatchExport batch starterColonies finisherColonies allBatches

        maybeQueen =
            List.filter (\q -> q.id == batch.breederQueenId) breederQueens
                |> List.head

        queenNameForTitle =
            case maybeQueen of
                Just q ->
                    String.join " "
                        (List.filter (\s -> s /= "")
                            [ String.trim q.breed
                            , String.trim q.line
                            , String.fromInt q.hiveNumber
                            ]
                        )

                Nothing ->
                    batch.breederQueenId

        queenDetail =
            case maybeQueen of
                Just q ->
                    queenNameForTitle
                        ++ " ("
                        ++ tr "Hive " "Ul "
                        ++ String.fromInt q.hiveNumber
                        ++ (if String.trim q.markingCode /= "" then
                                ", " ++ String.trim q.markingColor ++ " " ++ String.trim q.markingCode

                            else
                                ""
                           )
                        ++ ")"

                Nothing ->
                    batch.breederQueenId

        maybeFrame =
            batch.breedingFrameId
                |> Maybe.andThen (\fid -> List.filter (\f -> f.id == fid) breedingFrames |> List.head)

        graftDate =
            String.left 10 (String.trim batch.graftedAt)

        transferDate =
            if isValidDateStr graftDate then
                resolveMilestoneDate batch.starterTransferAt batch.starterDurationDays graftDate

            else
                ""

        isolationDate =
            if isValidDateStr graftDate then
                resolveMilestoneDate batch.isolationAt batch.isolationDay graftDate

            else
                ""

        emergenceDate =
            if isValidDateStr graftDate then
                resolveMilestoneDate batch.emergenceAt batch.emergenceDay graftDate

            else
                ""

        dueIso =
            if isValidDateStr emergenceDate then
                Just (emergenceDate ++ "T12:00:00.000Z")

            else
                Nothing

        cardName =
            tr "Batch #" "Seria #" ++ batch.number ++ " - " ++ tr "Queen: " "Matka: " ++ queenNameForTitle

        acceptedLine =
            case batch.acceptedCount of
                Just count ->
                    let
                        rate =
                            if batch.graftCount > 0 then
                                " (" ++ formatPercentage (toFloat count / toFloat batch.graftCount * 100.0) ++ ")"

                            else
                                ""
                    in
                    Just (tr "Accepted: " "Przyjęcia: " ++ String.fromInt count ++ " / " ++ String.fromInt batch.graftCount ++ rate)

                Nothing ->
                    Nothing

        emergedLine =
            case batch.emergedCount of
                Just count ->
                    let
                        denom =
                            Maybe.withDefault batch.graftCount batch.acceptedCount

                        rate =
                            if denom > 0 then
                                " (" ++ formatPercentage (toFloat count / toFloat denom * 100.0) ++ ")"

                            else
                                ""
                    in
                    Just (tr "Emerged: " "Wygryzienia: " ++ String.fromInt count ++ " / " ++ String.fromInt denom ++ rate)

                Nothing ->
                    Nothing

        starterDescLine =
            case baseExport.starter of
                Just s ->
                    "Starter: " ++ s.colonyName ++ " (" ++ s.startDate ++ " – " ++ s.endDate ++ ")"

                Nothing ->
                    "Starter: —"

        finisherDescLine =
            case baseExport.finisher of
                Just f ->
                    "Finisher: " ++ f.colonyName ++ " (" ++ f.startDate ++ " – " ++ f.endDate ++ ")"

                Nothing ->
                    "Finisher: —"

        incubatorBarTrimmed =
            batch.incubatorBar
                |> Maybe.map String.trim
                |> Maybe.withDefault ""

        descriptionLines =
            List.filterMap identity
                [ Just (tr "Batch: " "Seria: " ++ batch.number ++ " (" ++ baseExport.status ++ ")")
                , Just (tr "Breeder queen: " "Matka reproduktorka: " ++ queenDetail)
                , maybeFrame |> Maybe.map (\f -> tr "Breeding frame: " "Ramka hodowlana: " ++ f.number ++ " (" ++ String.fromInt f.larvaeCount ++ " " ++ tr "larvae" "larw" ++ ")")
                , if isValidDateStr graftDate then
                    Just (tr "Grafting date: " "Data szczepienia: " ++ graftDate)

                  else
                    Nothing
                , Just (tr "Grafted larvae: " "Liczba larw (przełożono): " ++ String.fromInt batch.graftCount)
                , acceptedLine
                , emergedLine
                , Just starterDescLine
                , Just finisherDescLine
                , Just
                    (tr "Incubator bar: " "Nr listwy w cieplarce: "
                        ++ (if incubatorBarTrimmed /= "" then
                                incubatorBarTrimmed

                            else
                                "—"
                           )
                    )
                , if isValidDateStr emergenceDate then
                    Just (tr "Expected emergence: " "Planowane wygryzienie: " ++ emergenceDate)

                  else
                    Nothing
                ]

        labels =
            List.filterMap identity
                [ Just
                    { name = tr "Queen: " "Matka: " ++ queenNameForTitle
                    , color = "purple"
                    }
                , baseExport.starter
                    |> Maybe.map
                        (\s ->
                            { name = "Starter: " ++ s.colonyName
                            , color = "green"
                            }
                        )
                , baseExport.finisher
                    |> Maybe.map
                        (\f ->
                            { name = "Finisher: " ++ f.colonyName
                            , color = "blue"
                            }
                        )
                , if incubatorBarTrimmed /= "" then
                    Just
                        { name = tr "Incubator bar: " "Listwa w cieplarce: " ++ incubatorBarTrimmed
                        , color = "orange"
                        }

                  else
                    Nothing
                ]

        starterNameText =
            baseExport.starter |> Maybe.map .colonyName |> Maybe.withDefault (tr "starter" "startera")

        finisherNameText =
            baseExport.finisher |> Maybe.map .colonyName |> Maybe.withDefault (tr "finisher" "finishera")

        stepItem dateStr actionText isChecked =
            let
                prefix =
                    formatTrelloChecklistDate dateStr
            in
            if prefix /= "" then
                Just { name = prefix ++ " - " ++ actionText, checked = isChecked }

            else
                Nothing

        checklistItems =
            List.filterMap identity
                [ stepItem graftDate
                    (tr ("Grafting and placement in starter " ++ starterNameText) ("Szczepienie i umieszczenie w starterze " ++ starterNameText))
                    (batch.status /= Planned)
                , stepItem transferDate
                    (tr ("Transfer from starter " ++ starterNameText ++ " to finisher " ++ finisherNameText) ("Przełóż ze startera " ++ starterNameText ++ " do finishera " ++ finisherNameText))
                    (List.member batch.status [ InFinisher, InIncubator, Completed ])
                , stepItem isolationDate
                    (tr
                        ("Transfer from finisher " ++ finisherNameText ++ " to incubator" ++ (if incubatorBarTrimmed /= "" then " (bar " ++ incubatorBarTrimmed ++ ")" else ""))
                        ("Przełóż z finishera " ++ finisherNameText ++ " do cieplarki" ++ (if incubatorBarTrimmed /= "" then " (listwa " ++ incubatorBarTrimmed ++ ")" else ""))
                    )
                    (List.member batch.status [ InIncubator, Completed ])
                , stepItem emergenceDate
                    (tr "Queen emergence" "Wygryzienie matek")
                    (batch.status == Completed)
                ]
    in
    { batchId = batch.id
    , name = cardName
    , description = String.join "\n" descriptionLines
    , due = dueIso
    , labels = labels
    , checklistName = tr "Schedule" "Harmonogram"
    , checklistItems = checklistItems
    , targetListId = resolveTrelloTargetListId settings batch.status
    }


{-| Extracts the Trello board shortLink/ID from a Trello board URL (e.g. `https://trello.com/b/AbCd1234/board-name` -> `AbCd1234`), or returns the trimmed input if it's already an ID.
-}
extractTrelloBoardIdFromUrl : String -> String
extractTrelloBoardIdFromUrl rawInput =
    let
        trimmed =
            String.trim rawInput
                |> String.split "?"
                |> List.head
                |> Maybe.withDefault ""
                |> String.split "#"
                |> List.head
                |> Maybe.withDefault ""
    in
    if trimmed == "" then
        ""

    else
        case String.split "/b/" trimmed of
            _ :: rest :: _ ->
                rest
                    |> String.split "/"
                    |> List.head
                    |> Maybe.withDefault ""
                    |> String.trim

            _ ->
                if String.contains "://" trimmed || String.contains "/" trimmed then
                    ""

                else
                    trimmed


-- QUEEN LINE DAILY AVAILABILITY


type AvailabilityKind
    = AvailabilityVirgin
    | AvailabilityMated


type AvailabilityCountSource
    = CountFromGraft
    | CountFromAccepted
    | CountFromEmerged


type AvailabilityEmptyReason
    = AvailabilityNoCurrentDate
    | AvailabilityEmptyPastRange
    | AvailabilityEmptyFiltered
    | AvailabilityEmptyNoBatches


type alias AvailabilityBatchDetail =
    { batchId : String
    , batchNumber : String
    , status : BatchStatus
    , breederHiveNumber : Maybe Int
    , kind : AvailabilityKind
    , date : String
    , count : Int
    , countSource : AvailabilityCountSource
    }


type alias AvailabilityRow =
    { date : String
    , line : String
    , virginCount : Int
    , matedCount : Int
    , totalCount : Int
    , details : List AvailabilityBatchDetail
    }


type alias AvailabilityRange =
    { startDate : String
    , endDate : String
    , wasClamped : Bool
    , wasNormalized : Bool
    }


type alias AvailabilityResult =
    { range : AvailabilityRange
    , availableLines : List String
    , rows : List AvailabilityRow
    , emptyReason : Maybe AvailabilityEmptyReason
    }


{-| Normalizes a local YYYY-MM-DD date range for daily availability:
defaults to [currentDate, currentDate + 29 days] (30 days total),
clamps endDate >= startDate, and caps the total span at 120 days (offset <= 119).
-}
normalizeAvailabilityRange : String -> String -> String -> AvailabilityRange
normalizeAvailabilityRange currentDate rawStart rawEnd =
    let
        cleanStart =
            String.left 10 (String.trim rawStart)

        cleanEnd =
            String.left 10 (String.trim rawEnd)

        startDate =
            if isValidDateStr cleanStart then
                cleanStart

            else
                currentDate

        initialEnd =
            if isValidDateStr cleanEnd then
                cleanEnd

            else if isValidDateStr startDate then
                addCalendarDays 29 startDate

            else
                ""

        ( afterOrderEnd, wasNormalized ) =
            if initialEnd /= "" && startDate /= "" && initialEnd < startDate then
                ( startDate, True )

            else
                ( initialEnd, False )

        ( finalEnd, wasClamped ) =
            case ( parseDate startDate, parseDate afterOrderEnd ) of
                ( Just s, Just e ) ->
                    let
                        diffDays =
                            dateToDays e.year e.month e.day - dateToDays s.year s.month s.day
                    in
                    if diffDays > 119 then
                        ( addCalendarDays 119 startDate, True )

                    else
                        ( afterOrderEnd, False )

                _ ->
                    ( afterOrderEnd, False )
    in
    { startDate = startDate
    , endDate = finalEnd
    , wasClamped = wasClamped
    , wasNormalized = wasNormalized
    }


{-| Resolves the expected queen count for a batch in precedence order:
graftCount -> acceptedCount -> emergedCount.
-}
resolveAvailabilityCount :
    { b | graftCount : Int, acceptedCount : Maybe Int, emergedCount : Maybe Int }
    -> Maybe ( Int, AvailabilityCountSource )
resolveAvailabilityCount batch =
    if batch.graftCount > 0 then
        Just ( batch.graftCount, CountFromGraft )

    else
        case batch.acceptedCount of
            Just accepted ->
                if accepted > 0 then
                    Just ( accepted, CountFromAccepted )

                else
                    resolveEmergedFallback batch.emergedCount

            Nothing ->
                resolveEmergedFallback batch.emergedCount


resolveEmergedFallback : Maybe Int -> Maybe ( Int, AvailabilityCountSource )
resolveEmergedFallback maybeEmerged =
    case maybeEmerged of
        Just emerged ->
            if emerged > 0 then
                Just ( emerged, CountFromEmerged )

            else
                Nothing

        Nothing ->
            Nothing


{-| Resolves the expected virgin queen (N) emergence date as a local YYYY-MM-DD string.
Uses emergenceAt if valid, otherwise graftedAt + emergenceDay.
-}
resolveVirginDate :
    { b | emergenceAt : Maybe String, graftedAt : String, emergenceDay : Int }
    -> Maybe String
resolveVirginDate batch =
    let
        explicitEmergence =
            batch.emergenceAt
                |> Maybe.map (String.trim >> String.left 10)
                |> Maybe.andThen
                    (\d ->
                        if isValidDateStr d then
                            Just d

                        else
                            Nothing
                    )
    in
    case explicitEmergence of
        Just d ->
            Just d

        Nothing ->
            let
                graftDate =
                    String.left 10 (String.trim batch.graftedAt)
            in
            if isValidDateStr graftDate then
                let
                    computed =
                        addCalendarDays batch.emergenceDay graftDate
                in
                if isValidDateStr computed then
                    Just computed

                else
                    Nothing

            else
                Nothing


{-| Resolves the expected mated queen (UNC) date as a local YYYY-MM-DD string.
Uses virginDate + hatchingToMatingDays, or isolationAt + hatchingToMatingDays if virginDate is missing.
-}
resolveMatedDate :
    Int
    -> Maybe String
    -> { b | isolationAt : Maybe String }
    -> Maybe String
resolveMatedDate hatchingToMatingDays maybeVirginDate batch =
    let
        baseDate =
            case maybeVirginDate of
                Just d ->
                    Just d

                Nothing ->
                    batch.isolationAt
                        |> Maybe.map (String.trim >> String.left 10)
                        |> Maybe.andThen
                            (\d ->
                                if isValidDateStr d then
                                    Just d

                                else
                                    Nothing
                            )
    in
    baseDate
        |> Maybe.andThen
            (\d ->
                let
                    computed =
                        addCalendarDays hatchingToMatingDays d
                in
                if isValidDateStr computed then
                    Just computed

                else
                    Nothing
            )


{-| Formats the breeding line label as `breed ++ " " ++ line`, falling back to `missingLineLabel`.
-}
queenLineLabel : String -> Maybe { q | breed : String, line : String } -> String
queenLineLabel missingLineLabel maybeQueen =
    case maybeQueen of
        Nothing ->
            missingLineLabel

        Just queen ->
            let
                joined =
                    [ String.trim queen.breed, String.trim queen.line ]
                        |> List.filter ((/=) "")
                        |> String.join " "
            in
            if joined == "" then
                missingLineLabel

            else
                joined


{-| Calculates daily queen availability grouped by (date, line) for non-completed batches
within the normalized future date range.
-}
calculateLineAvailability :
    { currentDate : String
    , startDate : String
    , endDate : String
    , hatchingToMatingDays : Int
    , selectedLines : List String
    , missingLineLabel : String
    }
    -> List { q | id : String, breed : String, line : String, hiveNumber : Int }
    ->
        List
            { b
                | id : String
                , number : String
                , status : BatchStatus
                , breederQueenId : String
                , graftCount : Int
                , acceptedCount : Maybe Int
                , emergedCount : Maybe Int
                , graftedAt : String
                , emergenceDay : Int
                , isolationAt : Maybe String
                , emergenceAt : Maybe String
            }
    -> AvailabilityResult
calculateLineAvailability config breederQueens batches =
    let
        cleanCurrentDate =
            String.left 10 (String.trim config.currentDate)

        queenDict =
            breederQueens
                |> List.map (\q -> ( q.id, q ))
                |> Dict.fromList

        activeBatches =
            List.filter (\b -> b.status /= Completed) batches

        lineForBatch batch =
            Dict.get batch.breederQueenId queenDict
                |> queenLineLabel config.missingLineLabel

        availableLines =
            (List.map (\q -> queenLineLabel config.missingLineLabel (Just q)) breederQueens
                ++ List.map lineForBatch activeBatches
            )
                |> Set.fromList
                |> Set.toList
                |> List.sort
    in
    if not (isValidDateStr cleanCurrentDate) then
        { range = { startDate = "", endDate = "", wasClamped = False, wasNormalized = False }
        , availableLines = availableLines
        , rows = []
        , emptyReason = Just AvailabilityNoCurrentDate
        }

    else
        let
            range =
                normalizeAvailabilityRange cleanCurrentDate config.startDate config.endDate
        in
        if range.endDate < cleanCurrentDate then
            { range = range
            , availableLines = availableLines
            , rows = []
            , emptyReason = Just AvailabilityEmptyPastRange
            }

        else
            let
                effectiveStart =
                    if range.startDate < cleanCurrentDate then
                        cleanCurrentDate

                    else
                        range.startDate

                inVisibleRange d =
                    d >= effectiveStart && d <= range.endDate

                addEntry entry acc =
                    let
                        key =
                            ( entry.date, entry.line )
                    in
                    Dict.update key
                        (\maybeExisting ->
                            let
                                existing =
                                    Maybe.withDefault
                                        { date = entry.date
                                        , line = entry.line
                                        , virginCount = 0
                                        , matedCount = 0
                                        , totalCount = 0
                                        , details = []
                                        }
                                        maybeExisting

                                ( addVirgin, addMated ) =
                                    case entry.detail.kind of
                                        AvailabilityVirgin ->
                                            ( entry.detail.count, 0 )

                                        AvailabilityMated ->
                                            ( 0, entry.detail.count )

                                newVirgin =
                                    existing.virginCount + addVirgin

                                newMated =
                                    existing.matedCount + addMated
                            in
                            Just
                                { existing
                                    | virginCount = newVirgin
                                    , matedCount = newMated
                                    , totalCount = newVirgin + newMated
                                    , details = entry.detail :: existing.details
                                }
                        )
                        acc

                batchEntries batch =
                    case resolveAvailabilityCount batch of
                        Nothing ->
                            []

                        Just ( count, countSource ) ->
                            let
                                maybeQueen =
                                    Dict.get batch.breederQueenId queenDict

                                line =
                                    queenLineLabel config.missingLineLabel maybeQueen

                                breederHiveNumber =
                                    Maybe.map .hiveNumber maybeQueen

                                virginDate =
                                    resolveVirginDate batch

                                matedDate =
                                    resolveMatedDate config.hatchingToMatingDays virginDate batch

                                mkEntry kind date =
                                    { date = date
                                    , line = line
                                    , detail =
                                        { batchId = batch.id
                                        , batchNumber = batch.number
                                        , status = batch.status
                                        , breederHiveNumber = breederHiveNumber
                                        , kind = kind
                                        , date = date
                                        , count = count
                                        , countSource = countSource
                                        }
                                    }
                            in
                            List.filterMap identity
                                [ virginDate
                                    |> Maybe.andThen
                                        (\d ->
                                            if inVisibleRange d then
                                                Just (mkEntry AvailabilityVirgin d)

                                            else
                                                Nothing
                                        )
                                , matedDate
                                    |> Maybe.andThen
                                        (\d ->
                                            if inVisibleRange d then
                                                Just (mkEntry AvailabilityMated d)

                                            else
                                                Nothing
                                        )
                                ]

                groupedDict =
                    activeBatches
                        |> List.concatMap batchEntries
                        |> List.foldl addEntry Dict.empty

                kindOrder kind =
                    case kind of
                        AvailabilityVirgin ->
                            0

                        AvailabilityMated ->
                            1

                allRows =
                    groupedDict
                        |> Dict.values
                        |> List.map
                            (\row ->
                                { row
                                    | details =
                                        List.sortBy
                                            (\d -> ( d.batchNumber, kindOrder d.kind ))
                                            row.details
                                }
                            )
                        |> List.sortBy (\row -> ( row.date, row.line ))

                filteredRows =
                    if List.isEmpty config.selectedLines then
                        allRows

                    else
                        List.filter (\row -> List.member row.line config.selectedLines) allRows

                emptyReason =
                    if List.isEmpty filteredRows then
                        if not (List.isEmpty config.selectedLines) then
                            Just AvailabilityEmptyFiltered

                        else
                            Just AvailabilityEmptyNoBatches

                    else
                        Nothing
            in
            { range = range
            , availableLines = availableLines
            , rows = filteredRows
            , emptyReason = emptyReason
            }


{-| Return all batches eligible as a combine target for the given source batch:
different ID, status InStarter or InFinisher, and matching graft date day (YYYY-MM-DD).
-}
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






