module QueenRearing.Schedule exposing (BatchStatus(..), CalendarDay, CalendarEvent, CalendarStage(..), CalendarWeek, DateRange, EventTiming(..), QueenRearingDefaults, Schedule, calculateBatchEvents, calculateCalendarEvents, calculateSchedule, classifyEventTiming, compareCalendarEvent, compareSeriesNumber, defaultSettings, eligibleTransition, getCalendarWeek, resolveMilestoneDate, stageLabel, stageOrder, validAcceptedCount, validDefaults, validEmergenceCount)

import QueenRearing.Dates exposing (..)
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


type BatchStatus
    = Planned
    | InStarter
    | InFinisher
    | InIncubator
    | Completed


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


defaultSettings : QueenRearingDefaults
defaultSettings =
    { graftCount = 24
    , starterDurationDays = 1
    , isolationDay = 10
    , emergenceDay = 12
    }


validDefaults : QueenRearingDefaults -> Bool
validDefaults settings =
    settings.graftCount
        > 0
        && settings.starterDurationDays
        >= 1
        && settings.starterDurationDays
        <= 10
        && settings.isolationDay
        > settings.starterDurationDays
        && settings.emergenceDay
        >= settings.isolationDay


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
                        , isToday = dayDate == refDate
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
