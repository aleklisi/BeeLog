module QueenRearingTest exposing (suite)

import Expect
import QueenRearing.Analytics as Analytics
import QueenRearing.Availability as Availability
import QueenRearing.Batches as Batches
import QueenRearing.Dates as Dates
import QueenRearing.Occupancy as Occupancy
import QueenRearing.Schedule as Schedule
import QueenRearing.Trello as Trello
import Json.Decode as Decode
import Json.Encode as Encode
import Test exposing (..)
import String
import Types.QueenRearing as Records


suite : Test
suite =
    describe "Queen rearing domain"
        [ test "provides the approved defaults" <|
            \_ ->
                Expect.equal { graftCount = 24, starterDurationDays = 1, isolationDay = 10, emergenceDay = 12 } Schedule.defaultSettings
        , test "validates schedule bounds and ordering" <|
            \_ ->
                Expect.all
                    [ \_ -> Expect.equal True (Schedule.validDefaults Schedule.defaultSettings)
                    , \_ -> Expect.equal False (Schedule.validDefaults { graftCount = 0, starterDurationDays = 1, isolationDay = 10, emergenceDay = 12 })
                    , \_ -> Expect.equal False (Schedule.validDefaults { graftCount = 24, starterDurationDays = 11, isolationDay = 12, emergenceDay = 13 })
                    , \_ -> Expect.equal False (Schedule.validDefaults { graftCount = 24, starterDurationDays = 1, isolationDay = 1, emergenceDay = 12 })
                    , \_ -> Expect.equal False (Schedule.validDefaults { graftCount = 24, starterDurationDays = 1, isolationDay = 10, emergenceDay = 9 })
                    ]
                    ()
        , test "adds calendar days across month and leap-year boundaries" <|
            \_ ->
                Expect.all
                    [ \_ -> Expect.equal "2026-03-30" (Dates.addCalendarDays 2 "2026-03-28")
                    , \_ -> Expect.equal "2024-03-01" (Dates.addCalendarDays 1 "2024-02-29")
                    ]
                    ()
        , test "calculates schedule dates without a time" <|
            \_ ->
                case Schedule.calculateSchedule Schedule.defaultSettings "2026-05-10" of
                    Just schedule ->
                        Expect.equal ( "2026-05-11", "2026-05-20", "2026-05-22" )
                            ( schedule.starterTransferAt, schedule.isolationAt, schedule.emergenceAt )

                    Nothing ->
                        Expect.fail "valid defaults should calculate a schedule"
        , test "validates acceptance and emergence counts" <|
            \_ ->
                Expect.all
                    [ \_ -> Expect.equal True (Schedule.validAcceptedCount 24 0)
                    , \_ -> Expect.equal True (Schedule.validAcceptedCount 24 24)
                    , \_ -> Expect.equal False (Schedule.validAcceptedCount 24 25)
                    , \_ -> Expect.equal False (Schedule.validAcceptedCount 24 -1)
                    , \_ -> Expect.equal True (Schedule.validEmergenceCount 8 0)
                    , \_ -> Expect.equal False (Schedule.validEmergenceCount 8 9)
                    ]
                    ()
        , test "permits only lifecycle transitions and zero acceptance completion" <|
            \_ ->
                Expect.all
                    [ \_ -> Expect.equal True (Schedule.eligibleTransition Schedule.Planned 24 Schedule.InStarter)
                    , \_ -> Expect.equal True (Schedule.eligibleTransition Schedule.InStarter 1 Schedule.InFinisher)
                    , \_ -> Expect.equal False (Schedule.eligibleTransition Schedule.InStarter 0 Schedule.InFinisher)
                    , \_ -> Expect.equal True (Schedule.eligibleTransition Schedule.InStarter 0 Schedule.Completed)
                    , \_ -> Expect.equal False (Schedule.eligibleTransition Schedule.Completed 2 Schedule.InStarter)
                    ]
                    ()
        , test "classifies deadline exactly now as overdue and 24 hours as due soon" <|
            \_ ->
                Expect.all
                    [ \_ -> Expect.equal Batches.Overdue (Batches.classifyUrgency 1000 (Just 1000))
                    , \_ -> Expect.equal Batches.DueWithin24Hours (Batches.classifyUrgency 0 (Just (24 * 60 * 60 * 1000)))
                    , \_ -> Expect.equal Batches.Later (Batches.classifyUrgency 0 (Just (24 * 60 * 60 * 1000 + 1)))
                    , \_ -> Expect.equal Batches.NoDeadline (Batches.classifyUrgency 0 Nothing)
                    ]
                    ()
        , test "sorts batches by descending series number regardless of status" <|
            \_ ->
                let
                    batches =
                        [ { number = "2026/04", status = Schedule.Completed, nextActionAt = Nothing }
                        , { number = "2026/03", status = Schedule.Planned, nextActionAt = Nothing }
                        , { number = "2026/02", status = Schedule.InStarter, nextActionAt = Just 3000 }
                        , { number = "2026/01", status = Schedule.InFinisher, nextActionAt = Just 900 }
                        ]
                in
                Expect.equal [ "2026/04", "2026/03", "2026/02", "2026/01" ]
                    (List.map .number (Batches.sortBatches 1000 batches))
        , test "decodes legacy colonies with available defaults and encodes owned records" <|
            \_ ->
                case Decode.decodeString Records.colonyDecoder "{\"id\":\"starter-1\",\"hiveNumber\":1}" of
                    Ok colony ->
                        Expect.equal "{\"id\":\"starter-1\",\"name\":\"\",\"hiveNumber\":1,\"availability\":\"PUSTY\",\"completedSeries\":0,\"activeBatchId\":null}"
                            (Encode.encode 0 (Records.colonyEncoder colony))

                    Err error ->
                        Expect.fail (Decode.errorToString error)
        , test "round trips batch status, date-only schedule, and time zone" <|
            \_ ->
                let
                    batchJson = "{\"id\":\"batch-1\",\"number\":\"2026/01\",\"status\":\"W_STARTERZE\",\"breederQueenId\":\"queen-1\",\"starterColonyId\":\"starter-1\",\"graftCount\":24,\"acceptedCount\":20,\"graftedAt\":\"2026-05-10\",\"timeZone\":\"Europe/Warsaw\",\"starterDurationDays\":2,\"isolationDay\":10,\"emergenceDay\":11,\"starterTransferAt\":\"2026-05-12\",\"isolationAt\":\"2026-05-20\",\"emergenceAt\":\"2026-05-21\"}"
                in
                case Decode.decodeString Records.batchDecoder batchJson of
                    Ok batch ->
                        Expect.all
                            [ \_ -> Expect.equal Schedule.InStarter batch.status
                            , \_ -> Expect.equal "Europe/Warsaw" batch.timeZone
                            , \_ -> Expect.equal (Just "2026-05-21") batch.emergenceAt
                            , \_ -> Expect.equal True (String.contains "\"starterColonyId\":\"starter-1\"" (Encode.encode 0 (Records.batchEncoder batch)))
                            , \_ -> Expect.equal True (String.contains "\"timeZone\":\"Europe/Warsaw\"" (Encode.encode 0 (Records.batchEncoder batch)))
                            ]
                            ()

                    Err error ->
                        Expect.fail (Decode.errorToString error)
        , test "calculates batch calendar events and omits completed or dateless batches" <|
            \_ ->
                let
                    activeBatch =
                        { id = "batch-1"
                        , number = "2026/01"
                        , status = Schedule.InStarter
                        , graftedAt = "2026-05-10"
                        , starterDurationDays = 1
                        , isolationDay = 10
                        , emergenceDay = 12
                        , starterTransferAt = Nothing
                        , isolationAt = Nothing
                        , emergenceAt = Nothing
                        }

                    completedBatch =
                        { activeBatch | id = "batch-2", status = Schedule.Completed }

                    noDateBatch =
                        { activeBatch | id = "batch-3", graftedAt = "" }

                    events =
                        Schedule.calculateCalendarEvents [ activeBatch, completedBatch, noDateBatch ]
                in
                Expect.all
                    [ \_ -> Expect.equal 4 (List.length events)
                    , \_ -> Expect.equal [ "2026-05-10", "2026-05-11", "2026-05-20", "2026-05-22" ] (List.map .date events)
                    , \_ -> Expect.equal [ Schedule.StageGrafting, Schedule.StageTransfer, Schedule.StageIsolation, Schedule.StageEmergence ] (List.map .stage events)
                    , \_ -> Expect.equal (List.repeat 4 "2026/01") (List.map .batchNumber events)
                    ]
                    ()
        , test "classifies calendar event timing relative to current date" <|
            \_ ->
                Expect.all
                    [ \_ -> Expect.equal Schedule.EventOverdue (Schedule.classifyEventTiming "2026-05-15" "2026-05-14")
                    , \_ -> Expect.equal Schedule.EventToday (Schedule.classifyEventTiming "2026-05-15" "2026-05-15")
                    , \_ -> Expect.equal Schedule.EventFuture (Schedule.classifyEventTiming "2026-05-15" "2026-05-16")
                    ]
                    ()
        , test "constructs weekly calendar with Monday-to-Sunday navigation and today highlight" <|
            \_ ->
                let
                    event =
                        { batchId = "batch-1"
                        , batchNumber = "2026/01"
                        , stage = Schedule.StageGrafting
                        , date = "2026-11-28"
                        }

                    currentWeek =
                        Schedule.getCalendarWeek "2026-11-28" 0 [ event ]

                    nextWeek =
                        Schedule.getCalendarWeek "2026-11-28" 1 [ event ]

                    prevWeek =
                        Schedule.getCalendarWeek "2026-11-28" -1 [ event ]
                in
                Expect.all
                    [ \_ -> Expect.equal "2026-11-23" currentWeek.startDate
                    , \_ -> Expect.equal "2026-11-29" currentWeek.endDate
                    , \_ -> Expect.equal 7 (List.length currentWeek.days)
                    , \_ -> Expect.equal (Just "2026-11-28") (currentWeek.days |> List.filter .isToday |> List.map .date |> List.head)
                    , \_ -> Expect.equal 1 (currentWeek.days |> List.filter (\d -> d.date == "2026-11-28") |> List.concatMap .events |> List.length)
                    , \_ -> Expect.equal "2026-11-30" nextWeek.startDate
                    , \_ -> Expect.equal "2026-12-06" nextWeek.endDate
                    , \_ -> Expect.equal "2026-11-16" prevWeek.startDate
                    , \_ -> Expect.equal "2026-11-22" prevWeek.endDate
                    ]
                    ()
        , test "provides stage labels in Polish and English" <|
            \_ ->
                Expect.all
                    [ \_ -> Expect.equal "Przekładanie" (Schedule.stageLabel False Schedule.StageGrafting)
                    , \_ -> Expect.equal "Transfer" (Schedule.stageLabel False Schedule.StageTransfer)
                    , \_ -> Expect.equal "Izolacja" (Schedule.stageLabel False Schedule.StageIsolation)
                    , \_ -> Expect.equal "Wygryzienie" (Schedule.stageLabel False Schedule.StageEmergence)
                    , \_ -> Expect.equal "Grafting" (Schedule.stageLabel True Schedule.StageGrafting)
                    , \_ -> Expect.equal "Transfer" (Schedule.stageLabel True Schedule.StageTransfer)
                    , \_ -> Expect.equal "Isolation" (Schedule.stageLabel True Schedule.StageIsolation)
                    , \_ -> Expect.equal "Emergence" (Schedule.stageLabel True Schedule.StageEmergence)
                    ]
                    ()
        , test "omits completed batches and batches without computable dates from calendar events" <|
            \_ ->
                let
                    completedBatch =
                        { id = "batch-completed"
                        , number = "2026/02"
                        , status = Schedule.Completed
                        , graftedAt = "2026-05-10"
                        , starterDurationDays = 1
                        , isolationDay = 10
                        , emergenceDay = 12
                        , starterTransferAt = Nothing
                        , isolationAt = Nothing
                        , emergenceAt = Nothing
                        }

                    plannedWithoutDates =
                        { id = "batch-planned"
                        , number = "2026/03"
                        , status = Schedule.Planned
                        , graftedAt = ""
                        , starterDurationDays = 1
                        , isolationDay = 10
                        , emergenceDay = 12
                        , starterTransferAt = Nothing
                        , isolationAt = Nothing
                        , emergenceAt = Nothing
                        }
                in
                Expect.equal [] (Schedule.calculateCalendarEvents [ completedBatch, plannedWithoutDates ])
        , test "triggers action alert when next action date is today or overdue, respecting day boundaries and timezones" <|
            \_ ->
                let
                    today =
                        "2026-11-28"

                    baseBatch =
                        { status = Schedule.InStarter
                        , starterTransferAt = Just "2026-11-28"
                        , isolationAt = Nothing
                        , emergenceAt = Nothing
                        }

                    todayBatch =
                        baseBatch

                    todayLateBatch =
                        { baseBatch | starterTransferAt = Just "2026-11-28T23:59" }

                    overdueBatch =
                        { baseBatch | status = Schedule.InFinisher, isolationAt = Just "2026-11-27T10:00" }

                    futureBatch =
                        { baseBatch | status = Schedule.InIncubator, emergenceAt = Just "2026-11-29T00:01" }

                    plannedBatch =
                        { baseBatch | status = Schedule.Planned }

                    completedBatch =
                        { baseBatch | status = Schedule.Completed }

                    missingDateBatch =
                        { baseBatch | starterTransferAt = Nothing }

                    invalidDateBatch =
                        { baseBatch | starterTransferAt = Just "invalid-date" }
                in
                Expect.all
                    [ \_ -> Expect.equal (Just { stage = Schedule.StageTransfer, date = "2026-11-28" }) (Batches.batchActionAlert today todayBatch)
                    , \_ -> Expect.equal (Just { stage = Schedule.StageTransfer, date = "2026-11-28T23:59" }) (Batches.batchActionAlert today todayLateBatch)
                    , \_ -> Expect.equal (Just { stage = Schedule.StageIsolation, date = "2026-11-27T10:00" }) (Batches.batchActionAlert today overdueBatch)
                    , \_ -> Expect.equal Nothing (Batches.batchActionAlert today futureBatch)
                    , \_ -> Expect.equal Nothing (Batches.batchActionAlert today plannedBatch)
                    , \_ -> Expect.equal Nothing (Batches.batchActionAlert today completedBatch)
                    , \_ -> Expect.equal Nothing (Batches.batchActionAlert today missingDateBatch)
                    , \_ -> Expect.equal Nothing (Batches.batchActionAlert today invalidDateBatch)
                    ]
                    ()
        , test "formats action alert text with action name and date in Polish and English" <|
            \_ ->
                let
                    transferAlert =
                        { stage = Schedule.StageTransfer, date = "2026-11-28" }

                    isolationAlert =
                        { stage = Schedule.StageIsolation, date = "2026-11-27" }

                    emergenceAlert =
                        { stage = Schedule.StageEmergence, date = "2026-11-28T14:30" }
                in
                Expect.all
                    [ \_ -> Expect.equal "Transfer: 2026-11-28" (Batches.formatActionAlert False transferAlert)
                    , \_ -> Expect.equal "Izolacja: 2026-11-27" (Batches.formatActionAlert False isolationAlert)
                    , \_ -> Expect.equal "Wygryzienie: 2026-11-28T14:30" (Batches.formatActionAlert False emergenceAlert)
                    , \_ -> Expect.equal "Transfer: 2026-11-28" (Batches.formatActionAlert True transferAlert)
                    , \_ -> Expect.equal "Isolation: 2026-11-27" (Batches.formatActionAlert True isolationAlert)
                    , \_ -> Expect.equal "Emergence: 2026-11-28T14:30" (Batches.formatActionAlert True emergenceAlert)
                    ]
                    ()
        , test "filters batches by series number case-insensitively and partial match" <|
            \_ ->
                let
                    breederQueens =
                        [ { id = "q1", hiveNumber = 5 } ]

                    batches =
                        [ { number = "2026/01", status = Schedule.Planned, breederQueenId = "q1" }
                        , { number = "2026/02", status = Schedule.InStarter, breederQueenId = "q1" }
                        , { number = "SERIES-A", status = Schedule.InFinisher, breederQueenId = "" }
                        ]
                in
                Expect.all
                    [ \_ -> Expect.equal [ "2026/01" ] (List.map .number (Batches.filterBatches "01" Nothing breederQueens batches))
                    , \_ -> Expect.equal [ "SERIES-A" ] (List.map .number (Batches.filterBatches "series-a" Nothing breederQueens batches))
                    , \_ -> Expect.equal [ "SERIES-A" ] (List.map .number (Batches.filterBatches "ies-a" Nothing breederQueens batches))
                    , \_ -> Expect.equal [] (Batches.filterBatches "nonexistent" Nothing breederQueens batches)
                    , \_ -> Expect.equal 3 (List.length (Batches.filterBatches "   " Nothing breederQueens batches))
                    ]
                    ()
        , test "filters batches by assigned breeder queen hive number" <|
            \_ ->
                let
                    breederQueens =
                        [ { id = "q1", hiveNumber = 12 }
                        , { id = "q2", hiveNumber = 45 }
                        ]

                    batches =
                        [ { number = "2026/01", status = Schedule.InStarter, breederQueenId = "q1" }
                        , { number = "2026/02", status = Schedule.InFinisher, breederQueenId = "q2" }
                        , { number = "2026/03", status = Schedule.Completed, breederQueenId = "unknown" }
                        ]
                in
                Expect.all
                    [ \_ -> Expect.equal [ "2026/01" ] (List.map .number (Batches.filterBatches "12" Nothing breederQueens batches))
                    , \_ -> Expect.equal [ "2026/02" ] (List.map .number (Batches.filterBatches "45" Nothing breederQueens batches))
                    , \_ -> Expect.equal [] (Batches.filterBatches "99" Nothing breederQueens batches)
                    ]
                    ()
        , test "filters batches by lifecycle status and combines with search using AND" <|
            \_ ->
                let
                    breederQueens =
                        [ { id = "q1", hiveNumber = 7 }
                        , { id = "q2", hiveNumber = 77 }
                        ]

                    batches =
                        [ { number = "2026/01", status = Schedule.Planned, breederQueenId = "q1" }
                        , { number = "2026/02", status = Schedule.InStarter, breederQueenId = "q1" }
                        , { number = "2026/03", status = Schedule.InFinisher, breederQueenId = "q2" }
                        , { number = "2026/04", status = Schedule.InIncubator, breederQueenId = "q2" }
                        , { number = "2026/05", status = Schedule.Completed, breederQueenId = "q1" }
                        ]
                in
                Expect.all
                    [ \_ -> Expect.equal [ "2026/01" ] (List.map .number (Batches.filterBatches "" (Just Schedule.Planned) breederQueens batches))
                    , \_ -> Expect.equal [ "2026/02" ] (List.map .number (Batches.filterBatches "" (Just Schedule.InStarter) breederQueens batches))
                    , \_ -> Expect.equal [ "2026/03" ] (List.map .number (Batches.filterBatches "" (Just Schedule.InFinisher) breederQueens batches))
                    , \_ -> Expect.equal [ "2026/04" ] (List.map .number (Batches.filterBatches "" (Just Schedule.InIncubator) breederQueens batches))
                    , \_ -> Expect.equal [ "2026/05" ] (List.map .number (Batches.filterBatches "" (Just Schedule.Completed) breederQueens batches))
                    -- AND combination: search matches q1 batches ("2026/01", "2026/02", "2026/05"), status filters to InStarter -> only "2026/02"
                    , \_ -> Expect.equal [ "2026/02" ] (List.map .number (Batches.filterBatches "7" (Just Schedule.InStarter) breederQueens batches))
                    -- AND combination: search matches "2026/03" but status is Planned -> empty
                    , \_ -> Expect.equal [] (Batches.filterBatches "03" (Just Schedule.Planned) breederQueens batches)
                    -- Reset / All statuses: Nothing matches all
                    , \_ -> Expect.equal 5 (List.length (Batches.filterBatches "" Nothing breederQueens batches))
                    ]
                    ()
        , test "preserves existing sorting and handles status conversion strings" <|
            \_ ->
                let
                    breederQueens =
                        [ { id = "q1", hiveNumber = 10 } ]

                    sortedBatches =
                        [ { number = "2026/05", status = Schedule.InStarter, breederQueenId = "q1" }
                        , { number = "2026/03", status = Schedule.InStarter, breederQueenId = "q1" }
                        , { number = "2026/01", status = Schedule.InStarter, breederQueenId = "q1" }
                        ]
                in
                Expect.all
                    [ \_ -> Expect.equal (Just Schedule.Planned) (Batches.batchStatusFromFilterString "ZAPLANOWANA")
                    , \_ -> Expect.equal (Just Schedule.InStarter) (Batches.batchStatusFromFilterString "W_STARTERZE")
                    , \_ -> Expect.equal (Just Schedule.InFinisher) (Batches.batchStatusFromFilterString "W_FINISHERZE")
                    , \_ -> Expect.equal (Just Schedule.InIncubator) (Batches.batchStatusFromFilterString "W_CIEPLARCE")
                    , \_ -> Expect.equal (Just Schedule.Completed) (Batches.batchStatusFromFilterString "ZAKONCZONA")
                    , \_ -> Expect.equal Nothing (Batches.batchStatusFromFilterString "all")
                    , \_ -> Expect.equal Nothing (Batches.batchStatusFromFilterString "")
                    , \_ -> Expect.equal "ZAPLANOWANA" (Batches.batchStatusToFilterString Schedule.Planned)
                    , \_ -> Expect.equal [ "2026/05", "2026/03", "2026/01" ] (List.map .number (Batches.filterBatches "" (Batches.batchStatusFromFilterString "W_STARTERZE") breederQueens sortedBatches))
                    ]
                    ()
        , test "validates occupancy period conflicts with border-date reuse exception" <|
            \_ ->
                let
                    p1 =
                        { startDate = "2026-05-10", endDate = "2026-05-12" }
                in
                Expect.all
                    [ \_ -> Expect.equal False (Occupancy.periodsConflict p1 { startDate = "2026-05-12", endDate = "2026-05-14" })
                    , \_ -> Expect.equal False (Occupancy.periodsConflict p1 { startDate = "2026-05-08", endDate = "2026-05-10" })
                    , \_ -> Expect.equal True (Occupancy.periodsConflict p1 { startDate = "2026-05-11", endDate = "2026-05-13" })
                    , \_ -> Expect.equal True (Occupancy.periodsConflict p1 { startDate = "2026-05-09", endDate = "2026-05-11" })
                    , \_ -> Expect.equal True (Occupancy.periodsConflict p1 { startDate = "2026-05-10", endDate = "2026-05-12" })
                    , \_ -> Expect.equal True (Occupancy.periodsConflict p1 { startDate = "2026-05-09", endDate = "2026-05-13" })
                    , \_ -> Expect.equal True (Occupancy.periodsConflict p1 { startDate = "2026-05-10", endDate = "2026-05-11" })
                    , \_ -> Expect.equal False (Occupancy.periodsConflict p1 { startDate = "2026-05-13", endDate = "2026-05-15" })
                    ]
                    ()
        , test "calculates starter and finisher occupancy periods from batch milestones" <|
            \_ ->
                let
                    batch =
                        { id = "batch-1"
                        , number = "2026/01"
                        , graftedAt = "2026-05-10"
                        , starterDurationDays = 1
                        , isolationDay = 10
                        , starterTransferAt = Just "2026-05-11"
                        , isolationAt = Just "2026-05-20"
                        , starterColonyId = Just "starter-1"
                        , finisherColonyId = Just "finisher-1"
                        }

                    calculatedBatch =
                        { id = "batch-2"
                        , number = "2026/02"
                        , graftedAt = "2026-06-01"
                        , starterDurationDays = 2
                        , isolationDay = 10
                        , starterTransferAt = Nothing
                        , isolationAt = Nothing
                        , starterColonyId = Just "starter-1"
                        , finisherColonyId = Just "finisher-1"
                        }
                in
                Expect.all
                    [ \_ ->
                        Expect.equal (Just { batchId = "batch-1", batchNumber = "2026/01", startDate = "2026-05-10", endDate = "2026-05-11" })
                            (Occupancy.starterOccupancyPeriod batch)
                    , \_ ->
                        Expect.equal (Just { batchId = "batch-1", batchNumber = "2026/01", startDate = "2026-05-11", endDate = "2026-05-20" })
                            (Occupancy.finisherOccupancyPeriod batch)
                    , \_ ->
                        Expect.equal (Just { batchId = "batch-2", batchNumber = "2026/02", startDate = "2026-06-01", endDate = "2026-06-03" })
                            (Occupancy.starterOccupancyPeriod calculatedBatch)
                    , \_ ->
                        Expect.equal (Just { batchId = "batch-2", batchNumber = "2026/02", startDate = "2026-06-03", endDate = "2026-06-11" })
                            (Occupancy.finisherOccupancyPeriod calculatedBatch)
                    ]
                    ()
        , test "checks starter and finisher colony availability across scheduled batches" <|
            \_ ->
                let
                    batches =
                        [ { id = "batch-1"
                          , number = "2026/01"
                          , status = Schedule.InStarter
                          , graftedAt = "2026-05-10"
                          , starterDurationDays = 1
                          , isolationDay = 10
                          , starterTransferAt = Just "2026-05-11"
                          , isolationAt = Just "2026-05-20"
                          , starterColonyId = Just "starter-1"
                          , finisherColonyId = Nothing
                          }
                        , { id = "batch-2"
                          , number = "2026/02"
                          , status = Schedule.InFinisher
                          , graftedAt = "2026-05-10"
                          , starterDurationDays = 1
                          , isolationDay = 10
                          , starterTransferAt = Just "2026-05-11"
                          , isolationAt = Just "2026-05-20"
                          , starterColonyId = Nothing
                          , finisherColonyId = Just "finisher-1"
                          }
                        , { id = "batch-3"
                          , number = "2026/03"
                          , status = Schedule.Completed
                          , graftedAt = "2026-05-10"
                          , starterDurationDays = 1
                          , isolationDay = 10
                          , starterTransferAt = Just "2026-05-11"
                          , isolationAt = Just "2026-05-20"
                          , starterColonyId = Just "starter-released"
                          , finisherColonyId = Just "finisher-released"
                          }
                        ]
                in
                Expect.all
                    -- Starter: overlapping rejected
                    [ \_ ->
                        Expect.equal False
                            (Occupancy.isColonyAvailableForPeriod "starter-1" True Nothing { startDate = "2026-05-10", endDate = "2026-05-11" } batches)
                    -- Starter: reuse starting on previous end date allowed
                    , \_ ->
                        Expect.equal True
                            (Occupancy.isColonyAvailableForPeriod "starter-1" True Nothing { startDate = "2026-05-11", endDate = "2026-05-12" } batches)
                    -- Starter: earlier period ending on start date allowed
                    , \_ ->
                        Expect.equal True
                            (Occupancy.isColonyAvailableForPeriod "starter-1" True Nothing { startDate = "2026-05-09", endDate = "2026-05-10" } batches)
                    -- Finisher: overlapping rejected
                    , \_ ->
                        Expect.equal False
                            (Occupancy.isColonyAvailableForPeriod "finisher-1" False Nothing { startDate = "2026-05-15", endDate = "2026-05-25" } batches)
                    -- Finisher: reuse starting on previous isolation date allowed
                    , \_ ->
                        Expect.equal True
                            (Occupancy.isColonyAvailableForPeriod "finisher-1" False Nothing { startDate = "2026-05-20", endDate = "2026-05-29" } batches)
                    -- Exclude own batch ID (self) when editing
                    , \_ ->
                        Expect.equal True
                            (Occupancy.isColonyAvailableForPeriod "starter-1" True (Just "batch-1") { startDate = "2026-05-10", endDate = "2026-05-11" } batches)
                    -- Released resource from completed batch is available
                    , \_ ->
                        Expect.equal True
                            (Occupancy.isColonyAvailableForPeriod "starter-released" True Nothing { startDate = "2026-05-10", endDate = "2026-05-11" } batches)
                    , \_ ->
                        Expect.equal True
                            (Occupancy.isColonyAvailableForPeriod "finisher-released" False Nothing { startDate = "2026-05-15", endDate = "2026-05-25" } batches)
                    -- Other colony ID is available
                    , \_ ->
                        Expect.equal True
                            (Occupancy.isColonyAvailableForPeriod "starter-2" True Nothing { startDate = "2026-05-10", endDate = "2026-05-11" } batches)
                    ]
                    ()
        , test "calculates outcome analytics for completed batches only and computes rates" <|
            \_ ->
                let
                    batches =
                        [ { id = "b1", status = Schedule.Completed, graftedAt = "2026-05-10", breederQueenId = "q1", graftCount = 24, acceptedCount = Just 20, emergedCount = Just 15 }
                        , { id = "b2", status = Schedule.Completed, graftedAt = "2026-05-20", breederQueenId = "q2", graftCount = 24, acceptedCount = Just 12, emergedCount = Just 9 }
                        , { id = "b3", status = Schedule.InStarter, graftedAt = "2026-05-15", breederQueenId = "q1", graftCount = 24, acceptedCount = Just 24, emergedCount = Just 24 }
                        , { id = "b4", status = Schedule.Planned, graftedAt = "", breederQueenId = "q1", graftCount = 24, acceptedCount = Nothing, emergedCount = Nothing }
                        ]

                    summary =
                        Analytics.calculateOutcomeSummary { startDate = "", endDate = "", breederQueenId = "all" } batches
                in
                Expect.all
                    [ \_ -> Expect.equal 2 summary.batchCount
                    , \_ -> Expect.equal 48 summary.totalGrafted
                    , \_ -> Expect.equal 32 summary.totalAccepted
                    , \_ -> Expect.equal 24 summary.totalEmerged
                    , \_ -> Expect.equal 32 summary.acceptanceRate.numerator
                    , \_ -> Expect.equal 48 summary.acceptanceRate.denominator
                    , \_ -> Expect.equal (Just "66.7%") (Maybe.map Analytics.formatPercentage summary.acceptanceRate.percentage)
                    , \_ -> Expect.equal 24 summary.emergenceRate.numerator
                    , \_ -> Expect.equal 32 summary.emergenceRate.denominator
                    , \_ -> Expect.equal (Just "75%") (Maybe.map Analytics.formatPercentage summary.emergenceRate.percentage)
                    ]
                    ()
        , test "filters outcome analytics by inclusive graftedAt range and breeder queen" <|
            \_ ->
                let
                    batches =
                        [ { id = "b1", status = Schedule.Completed, graftedAt = "2026-05-01T08:00:00Z", breederQueenId = "q1", graftCount = 20, acceptedCount = Just 10, emergedCount = Just 8 }
                        , { id = "b2", status = Schedule.Completed, graftedAt = "2026-05-10", breederQueenId = "q1", graftCount = 24, acceptedCount = Just 18, emergedCount = Just 12 }
                        , { id = "b3", status = Schedule.Completed, graftedAt = "2026-05-10", breederQueenId = "q2", graftCount = 24, acceptedCount = Just 20, emergedCount = Just 16 }
                        , { id = "b4", status = Schedule.Completed, graftedAt = "2026-05-20", breederQueenId = "q1", graftCount = 24, acceptedCount = Just 12, emergedCount = Just 6 }
                        ]

                    summary =
                        Analytics.calculateOutcomeSummary { startDate = "2026-05-01", endDate = "2026-05-10", breederQueenId = "q1" } batches
                in
                Expect.all
                    [ \_ -> Expect.equal [ "b1", "b2" ] (List.map .id summary.batches)
                    , \_ -> Expect.equal 2 summary.batchCount
                    , \_ -> Expect.equal 44 summary.totalGrafted
                    , \_ -> Expect.equal 28 summary.totalAccepted
                    , \_ -> Expect.equal 20 summary.totalEmerged
                    ]
                    ()
        , test "excludes missing values from rate numerators and denominators and returns Nothing for zero denominator" <|
            \_ ->
                let
                    partialBatches =
                        [ { id = "b1", status = Schedule.Completed, graftedAt = "2026-05-10", breederQueenId = "q1", graftCount = 24, acceptedCount = Just 20, emergedCount = Just 15 }
                        , { id = "b2", status = Schedule.Completed, graftedAt = "2026-05-12", breederQueenId = "q1", graftCount = 24, acceptedCount = Just 10, emergedCount = Nothing }
                        , { id = "b3", status = Schedule.Completed, graftedAt = "2026-05-14", breederQueenId = "q1", graftCount = 24, acceptedCount = Nothing, emergedCount = Nothing }
                        ]

                    partialSummary =
                        Analytics.calculateOutcomeSummary { startDate = "", endDate = "", breederQueenId = "all" } partialBatches

                    zeroBatches =
                        [ { id = "z1", status = Schedule.Completed, graftedAt = "2026-05-15", breederQueenId = "q1", graftCount = 24, acceptedCount = Just 0, emergedCount = Nothing }
                        ]

                    zeroSummary =
                        Analytics.calculateOutcomeSummary { startDate = "", endDate = "", breederQueenId = "all" } zeroBatches
                in
                Expect.all
                    -- b3 has acceptedCount = Nothing, so its graftCount (24) is NOT in acceptance denominator!
                    [ \_ -> Expect.equal 30 partialSummary.acceptanceRate.numerator
                    , \_ -> Expect.equal 48 partialSummary.acceptanceRate.denominator
                    -- b2 has emergedCount = Nothing, so its acceptedCount (10) is NOT in emergence denominator!
                    , \_ -> Expect.equal 15 partialSummary.emergenceRate.numerator
                    , \_ -> Expect.equal 20 partialSummary.emergenceRate.denominator
                    , \_ -> Expect.equal (Just "75%") (Maybe.map Analytics.formatPercentage partialSummary.emergenceRate.percentage)
                    -- Totals still sum all available values across included batches
                    , \_ -> Expect.equal 72 partialSummary.totalGrafted
                    , \_ -> Expect.equal 30 partialSummary.totalAccepted
                    , \_ -> Expect.equal 15 partialSummary.totalEmerged
                    -- Zero acceptance batch: acceptance rate is 0%, emergence rate is Nothing (no data)
                    , \_ -> Expect.equal (Just "0%") (Maybe.map Analytics.formatPercentage zeroSummary.acceptanceRate.percentage)
                    , \_ -> Expect.equal 0 zeroSummary.emergenceRate.denominator
                    , \_ -> Expect.equal Nothing zeroSummary.emergenceRate.percentage
                    ]
                    ()
        , test "detects colony conflicts and allows same-day handover via checkColonyAssignment" <|
            \_ ->
                let
                    batches =
                        [ { id = "b1"
                          , number = "2026/01"
                          , status = Schedule.InStarter
                          , graftedAt = "2026-12-01"
                          , starterDurationDays = 9
                          , isolationDay = 15
                          , starterTransferAt = Just "2026-12-10"
                          , isolationAt = Just "2026-12-16"
                          , starterColonyId = Just "s1"
                          , finisherColonyId = Just "f1"
                          }
                        ]

                    overlappingStarterCheck =
                        Occupancy.checkColonyAssignment "s1" True (Just "b2") { startDate = "2026-12-05", endDate = "2026-12-15" } batches

                    handoverStarterCheck =
                        Occupancy.checkColonyAssignment "s1" True (Just "b2") { startDate = "2026-12-10", endDate = "2026-12-15" } batches

                    overlappingFinisherFromInStarterCheck =
                        Occupancy.checkColonyAssignment "f1" False (Just "b2") { startDate = "2026-12-12", endDate = "2026-12-18" } batches

                    handoverFinisherCheck =
                        Occupancy.checkColonyAssignment "f1" False (Just "b2") { startDate = "2026-12-16", endDate = "2026-12-22" } batches
                in
                Expect.all
                    [ \_ -> Expect.equal [ "2026/01" ] (List.map .batchNumber overlappingStarterCheck.conflicts)
                    , \_ -> Expect.equal [] overlappingStarterCheck.handovers
                    , \_ -> Expect.equal [] handoverStarterCheck.conflicts
                    , \_ -> Expect.equal [ "2026/01" ] (List.map .batchNumber handoverStarterCheck.handovers)
                    , \_ -> Expect.equal [ "2026/01" ] (List.map .batchNumber overlappingFinisherFromInStarterCheck.conflicts)
                    , \_ -> Expect.equal [] handoverFinisherCheck.conflicts
                    , \_ -> Expect.equal [ "2026/01" ] (List.map .batchNumber handoverFinisherCheck.handovers)
                    ]
                    ()
        , test "builds structured Trello export data with starter, finisher, schedule, and handover/conflict status" <|
            \_ ->
                let
                    batchA =
                        { id = "b1"
                        , number = "2026/01"
                        , status = Schedule.InStarter
                        , graftedAt = "2026-12-01"
                        , starterDurationDays = 9
                        , isolationDay = 15
                        , emergenceDay = 17
                        , starterTransferAt = Just "2026-12-10"
                        , isolationAt = Just "2026-12-16"
                        , emergenceAt = Just "2026-12-18"
                        , starterColonyId = Just "s1"
                        , finisherColonyId = Just "f1"
                        }

                    batchB =
                        { id = "b2"
                        , number = "2026/02"
                        , status = Schedule.Planned
                        , graftedAt = "2026-12-10"
                        , starterDurationDays = 5
                        , isolationDay = 12
                        , emergenceDay = 14
                        , starterTransferAt = Just "2026-12-15"
                        , isolationAt = Just "2026-12-22"
                        , emergenceAt = Just "2026-12-24"
                        , starterColonyId = Just "s1"
                        , finisherColonyId = Just "f1"
                        }

                    starters =
                        [ { id = "s1", name = "Starter Alfa", hiveNumber = 11 } ]

                    finishers =
                        [ { id = "f1", name = "Finisher Beta", hiveNumber = 22 } ]

                    exportB =
                        Trello.buildTrelloBatchExport batchB starters finishers [ batchA, batchB ]

                    encoded =
                        Encode.encode 0 (Records.trelloBatchExportEncoder exportB)
                in
                Expect.all
                    [ \_ -> Expect.equal (Just "handover") (Maybe.map .conflictStatus exportB.starter)
                    , \_ -> Expect.equal (Just "conflict") (Maybe.map .conflictStatus exportB.finisher)
                    , \_ -> Expect.equal (Just "Starter Alfa (Ul 11)") (Maybe.map .colonyName exportB.starter)
                    , \_ -> Expect.equal (Just "2026-12-10") (Maybe.map .startDate exportB.starter)
                    , \_ -> Expect.equal (Just "2026-12-15") (Maybe.map .endDate exportB.starter)
                    , \_ -> Expect.equal True (List.member "Konflikt zasobów" exportB.labels)
                    , \_ -> Expect.equal True (String.contains "\"batchNumber\":\"2026/02\"" encoded)
                    , \_ -> Expect.equal True (String.contains "\"conflictStatus\":\"handover\"" encoded)
                    ]
                    ()
        , test "decodes and encodes breeding frames and batch breedingFrameId" <|
            \_ ->
                let
                    json =
                        """{"breedingFrames":[{"id":"bf-1","number":"RF-01","larvaeCount":30,"nfcTagId":"TAG-01","nfcLink":"https://beelog.app/#breeding-frame/bf-1"}],"rearingBatches":[{"id":"b-1","number":"2026/1","status":"ZAPLANOWANA","breederQueenId":"q1","breedingFrameId":"bf-1","graftCount":30,"graftedAt":"2026-05-10","timeZone":"Europe/Warsaw","starterDurationDays":1,"isolationDay":10,"emergenceDay":12}]}"""
                in
                case Decode.decodeString Records.dataDecoder json of
                    Ok decoded ->
                        Expect.all
                            [ \_ -> Expect.equal 1 (List.length decoded.breedingFrames)
                            , \_ -> Expect.equal (Just "RF-01") (List.head decoded.breedingFrames |> Maybe.map .number)
                            , \_ -> Expect.equal (Just 30) (List.head decoded.breedingFrames |> Maybe.map .larvaeCount)
                            , \_ -> Expect.equal (Just "TAG-01") (List.head decoded.breedingFrames |> Maybe.map .nfcTagId)
                            , \_ -> Expect.equal (Just (Just "bf-1")) (List.head decoded.rearingBatches |> Maybe.map .breedingFrameId)
                            ]
                            ()

                    Err err ->
                        Expect.fail (Decode.errorToString err)
        , test "validates breeding frame uniqueness and active batch deletion protection" <|
            \_ ->
                let
                    frames =
                        [ { id = "bf-1", number = "RF-01", nfcTagId = "TAG-01" }
                        , { id = "bf-2", number = "RF-02", nfcTagId = "TAG-02" }
                        ]

                    batches =
                        [ { id = "b1", status = Schedule.InStarter, breedingFrameId = Just "bf-1" }
                        , { id = "b2", status = Schedule.Planned, breedingFrameId = Just "bf-2" }
                        , { id = "b3", status = Schedule.Completed, breedingFrameId = Just "bf-2" }
                        ]
                in
                Expect.all
                    [ \_ -> Expect.equal True (Batches.isBreedingFrameNumberUnique "RF-03" Nothing frames)
                    , \_ -> Expect.equal False (Batches.isBreedingFrameNumberUnique "rf-01" Nothing frames)
                    , \_ -> Expect.equal True (Batches.isBreedingFrameNumberUnique "RF-01" (Just "bf-1") frames)
                    , \_ -> Expect.equal True (Batches.isBreedingFrameNfcTagUnique "TAG-03" Nothing frames)
                    , \_ -> Expect.equal False (Batches.isBreedingFrameNfcTagUnique "tag-02" Nothing frames)
                    , \_ -> Expect.equal True (Batches.isBreedingFrameNfcTagUnique "TAG-02" (Just "bf-2") frames)
                    , \_ -> Expect.equal True (Batches.isBreedingFrameInActiveBatch "bf-1" batches)
                    , \_ -> Expect.equal False (Batches.isBreedingFrameInActiveBatch "bf-2" batches)
                    ]
                    ()
        , test "resolves breeding frame NFC routing: active batch -> nearest planned batch -> series list" <|
            \_ ->
                let
                    frames =
                        [ { id = "bf-active", nfcTagId = "TAG-ACTIVE" }
                        , { id = "bf-planned", nfcTagId = "TAG-PLANNED" }
                        , { id = "bf-idle", nfcTagId = "TAG-IDLE" }
                        ]

                    batches =
                        [ { id = "b-planned-late", number = "2026/02", status = Schedule.Planned, breedingFrameId = Just "bf-active", graftedAt = "2026-05-12" }
                        , { id = "b-active", number = "2026/01", status = Schedule.InFinisher, breedingFrameId = Just "bf-active", graftedAt = "2026-05-10" }
                        , { id = "b-planned-no-date", number = "2026/03", status = Schedule.Planned, breedingFrameId = Just "bf-planned", graftedAt = "" }
                        , { id = "b-planned-later", number = "2026/04", status = Schedule.Planned, breedingFrameId = Just "bf-planned", graftedAt = "2026-06-01" }
                        , { id = "b-planned-earliest", number = "2026/05", status = Schedule.Planned, breedingFrameId = Just "bf-planned", graftedAt = "2026-05-15" }
                        , { id = "b-completed", number = "2026/06", status = Schedule.Completed, breedingFrameId = Just "bf-idle", graftedAt = "2026-05-01" }
                        ]
                in
                Expect.all
                    [ \_ -> Expect.equal (Batches.TargetBatch "b-active") (Batches.resolveBreedingFrameNfcTarget "bf-active" frames batches)
                    , \_ -> Expect.equal (Batches.TargetBatch "b-active") (Batches.resolveBreedingFrameNfcTarget "TAG-ACTIVE" frames batches)
                    , \_ -> Expect.equal (Batches.TargetBatch "b-planned-earliest") (Batches.resolveBreedingFrameNfcTarget "bf-planned" frames batches)
                    , \_ -> Expect.equal (Batches.TargetBatch "b-planned-earliest") (Batches.resolveBreedingFrameNfcTarget "TAG-PLANNED" frames batches)
                    , \_ -> Expect.equal Batches.TargetSeriesList (Batches.resolveBreedingFrameNfcTarget "bf-idle" frames batches)
                    , \_ -> Expect.equal Batches.TargetSeriesList (Batches.resolveBreedingFrameNfcTarget "UNKNOWN-TAG" frames batches)
                    ]
                    ()
        , test "builds Free-Tier Trello card payload with name, rich description, labels, due date, dated checklist, and stage target list" <|
            \_ ->
                let
                    settings =
                        { apiKey = "key-1"
                        , token = "tok-1"
                        , boardId = "board-1"
                        , listId = "list-default"
                        , listStarterId = "list-starter"
                        , listFinisherId = "list-finisher"
                        , listIncubatorId = ""
                        , listCompletedId = "list-done"
                        }

                    batch =
                        { id = "b-trello"
                        , number = "12"
                        , status = Schedule.InFinisher
                        , breederQueenId = "q1"
                        , breedingFrameId = Just "bf-1"
                        , graftCount = 24
                        , acceptedCount = Just 18
                        , emergedCount = Nothing
                        , incubatorBar = Just "7"
                        , graftedAt = "2027-12-01"
                        , starterDurationDays = 1
                        , isolationDay = 10
                        , emergenceDay = 12
                        , starterTransferAt = Just "2027-12-02"
                        , isolationAt = Just "2027-12-11"
                        , emergenceAt = Just "2027-12-13"
                        , starterColonyId = Just "s1"
                        , finisherColonyId = Just "f1"
                        }

                    queens =
                        [ { id = "q1", breed = "Krainka", line = "Karpatka", hiveNumber = 104, markingColor = "blue", markingCode = "17" } ]

                    starters =
                        [ { id = "s1", name = "Starter 1", hiveNumber = 5 } ]

                    finishers =
                        [ { id = "f1", name = "Finisher 12", hiveNumber = 12 } ]

                    frames =
                        [ { id = "bf-1", number = "RF-12", larvaeCount = 24 } ]

                    payload =
                        Trello.buildTrelloCardPayload False settings batch queens starters finishers frames [ batch ]

                    encoded =
                        Encode.encode 0 (Records.trelloCardPayloadEncoder payload)
                in
                Expect.all
                    [ \_ -> Expect.equal "Seria #12 - Matka: Krainka Karpatka 104" payload.name
                    , \_ -> Expect.equal (Just "2027-12-13T12:00:00.000Z") payload.due
                    , \_ -> Expect.equal "list-finisher" payload.targetListId
                    , \_ -> Expect.equal "list-default" (Trello.resolveTrelloTargetListId settings Schedule.InIncubator)
                    , \_ -> Expect.equal "list-done" (Trello.resolveTrelloTargetListId settings Schedule.Completed)
                    , \_ -> Expect.equal "[11/12/2027]" (Trello.formatTrelloChecklistDate "2027-12-11")
                    , \_ -> Expect.equal True (String.contains "Liczba larw (przełożono): 24" payload.description)
                    , \_ -> Expect.equal True (String.contains "Przyjęcia: 18 / 24 (75%)" payload.description)
                    , \_ -> Expect.equal True (String.contains "Nr listwy w cieplarce: 7" payload.description)
                    , \_ -> Expect.equal 4 (List.length payload.labels)
                    , \_ -> Expect.equal True (List.any (\l -> l.name == "Listwa w cieplarce: 7") payload.labels)
                    , \_ -> Expect.equal 4 (List.length payload.checklistItems)
                    , \_ -> Expect.equal (Just True) (List.head payload.checklistItems |> Maybe.map .checked)
                    , \_ -> Expect.equal True (List.any (\item -> String.startsWith "[11/12/2027] - " item.name && not item.checked) payload.checklistItems)
                    , \_ -> Expect.equal True (String.contains "\"targetListId\":\"list-finisher\"" encoded)
                    , \_ -> Expect.equal "AbCd1234" (Trello.extractTrelloBoardIdFromUrl "https://trello.com/b/AbCd1234/hodowla-matek")
                    , \_ -> Expect.equal "AbCd1234" (Trello.extractTrelloBoardIdFromUrl "https://trello.com/b/AbCd1234?filter=none")
                    , \_ -> Expect.equal "board-1" (Trello.extractTrelloBoardIdFromUrl "  board-1  ")
                    ]
                    ()
        , describe "Queen line daily availability"
            [ test "normalizes default 30-day range, caps at 120 days, and clamps end < start" <|
                \_ ->
                    let
                        defaultRange =
                            Availability.normalizeAvailabilityRange "2026-06-01" "" ""

                        clampedRange =
                            Availability.normalizeAvailabilityRange "2026-06-01" "2026-06-01" "2026-12-31"

                        orderedRange =
                            Availability.normalizeAvailabilityRange "2026-06-01" "2026-06-20" "2026-06-10"
                    in
                    Expect.all
                        [ \_ -> Expect.equal "2026-06-01" defaultRange.startDate
                        , \_ -> Expect.equal "2026-06-30" defaultRange.endDate
                        , \_ -> Expect.equal False defaultRange.wasClamped
                        , \_ -> Expect.equal "2026-09-28" clampedRange.endDate
                        , \_ -> Expect.equal True clampedRange.wasClamped
                        , \_ -> Expect.equal "2026-06-20" orderedRange.endDate
                        , \_ -> Expect.equal True orderedRange.wasNormalized
                        ]
                        ()
            , test "resolves (N) and (UNC) dates with fallbacks and no UTC drift" <|
                \_ ->
                    let
                        batchWithGraft =
                            { emergenceAt = Nothing
                            , graftedAt = "2026-06-01"
                            , emergenceDay = 12
                            , isolationAt = Just "2026-06-11"
                            }

                        batchWithExplicitEmergence =
                            { emergenceAt = Just "2026-06-15"
                            , graftedAt = "2026-06-01"
                            , emergenceDay = 12
                            , isolationAt = Nothing
                            }

                        batchWithIsolationOnly =
                            { emergenceAt = Nothing
                            , graftedAt = ""
                            , emergenceDay = 12
                            , isolationAt = Just "2026-06-10"
                            }

                        virgin1 =
                            Availability.resolveVirginDate batchWithGraft

                        virgin2 =
                            Availability.resolveVirginDate batchWithExplicitEmergence

                        virgin3 =
                            Availability.resolveVirginDate batchWithIsolationOnly
                    in
                    Expect.all
                        [ \_ -> Expect.equal (Just "2026-06-13") virgin1
                        , \_ -> Expect.equal (Just "2026-06-23") (Availability.resolveMatedDate 10 virgin1 batchWithGraft)
                        , \_ -> Expect.equal (Just "2026-06-15") virgin2
                        , \_ -> Expect.equal (Just "2026-06-25") (Availability.resolveMatedDate 10 virgin2 batchWithExplicitEmergence)
                        , \_ -> Expect.equal Nothing virgin3
                        , \_ -> Expect.equal (Just "2026-06-20") (Availability.resolveMatedDate 10 virgin3 batchWithIsolationOnly)
                        ]
                        ()
            , test "resolves count precedence graftCount -> acceptedCount -> emergedCount" <|
                \_ ->
                    Expect.all
                        [ \_ ->
                            Expect.equal (Just ( 24, Availability.CountFromGraft ))
                                (Availability.resolveAvailabilityCount { graftCount = 24, acceptedCount = Just 18, emergedCount = Just 15 })
                        , \_ ->
                            Expect.equal (Just ( 18, Availability.CountFromAccepted ))
                                (Availability.resolveAvailabilityCount { graftCount = 0, acceptedCount = Just 18, emergedCount = Just 15 })
                        , \_ ->
                            Expect.equal (Just ( 15, Availability.CountFromEmerged ))
                                (Availability.resolveAvailabilityCount { graftCount = 0, acceptedCount = Nothing, emergedCount = Just 15 })
                        , \_ ->
                            Expect.equal Nothing
                                (Availability.resolveAvailabilityCount { graftCount = 0, acceptedCount = Just 0, emergedCount = Nothing })
                        ]
                        ()
            , test "groups by date and line, excludes completed and past dates, and handles unassigned planned batches" <|
                \_ ->
                    let
                        queens =
                            [ { id = "q1", breed = "car.", line = "Galicja", hiveNumber = 101 }
                            , { id = "q2", breed = "cau.", line = "Woźnica", hiveNumber = 102 }
                            ]

                        batches =
                            [ { id = "b1"
                              , number = "2026/01"
                              , status = Schedule.InStarter
                              , breederQueenId = "q1"
                              , graftCount = 20
                              , acceptedCount = Just 16
                              , emergedCount = Nothing
                              , graftedAt = "2026-06-01"
                              , emergenceDay = 12
                              , isolationAt = Nothing
                              , emergenceAt = Nothing
                              }
                            , { id = "b2"
                              , number = "2026/02"
                              , status = Schedule.Completed
                              , breederQueenId = "q1"
                              , graftCount = 30
                              , acceptedCount = Nothing
                              , emergedCount = Nothing
                              , graftedAt = "2026-06-01"
                              , emergenceDay = 12
                              , isolationAt = Nothing
                              , emergenceAt = Nothing
                              }
                            , { id = "b3"
                              , number = "2026/03"
                              , status = Schedule.Planned
                              , breederQueenId = ""
                              , graftCount = 10
                              , acceptedCount = Nothing
                              , emergedCount = Nothing
                              , graftedAt = "2026-06-01"
                              , emergenceDay = 12
                              , isolationAt = Nothing
                              , emergenceAt = Nothing
                              }
                            , { id = "b-past"
                              , number = "2026/00"
                              , status = Schedule.InIncubator
                              , breederQueenId = "q2"
                              , graftCount = 15
                              , acceptedCount = Nothing
                              , emergedCount = Nothing
                              , graftedAt = "2026-05-01"
                              , emergenceDay = 12
                              , isolationAt = Nothing
                              , emergenceAt = Nothing
                              }
                            ]

                        resultAll =
                            Availability.calculateLineAvailability
                                { currentDate = "2026-06-10"
                                , startDate = ""
                                , endDate = ""
                                , hatchingToMatingDays = 10
                                , selectedLines = []
                                , missingLineLabel = "(brak linii)"
                                }
                                queens
                                batches

                        resultFiltered =
                            Availability.calculateLineAvailability
                                { currentDate = "2026-06-10"
                                , startDate = ""
                                , endDate = ""
                                , hatchingToMatingDays = 10
                                , selectedLines = [ "car. Galicja" ]
                                , missingLineLabel = "(brak linii)"
                                }
                                queens
                                batches

                        resultEmptyFilter =
                            Availability.calculateLineAvailability
                                { currentDate = "2026-06-10"
                                , startDate = ""
                                , endDate = ""
                                , hatchingToMatingDays = 10
                                , selectedLines = [ "cau. Woźnica" ]
                                , missingLineLabel = "(brak linii)"
                                }
                                queens
                                batches

                        resultPastRange =
                            Availability.calculateLineAvailability
                                { currentDate = "2026-06-10"
                                , startDate = "2026-05-01"
                                , endDate = "2026-05-20"
                                , hatchingToMatingDays = 10
                                , selectedLines = []
                                , missingLineLabel = "(brak linii)"
                                }
                                queens
                                batches
                    in
                    Expect.all
                        [ \_ -> Expect.equal Nothing resultAll.emptyReason
                        , \_ -> Expect.equal 4 (List.length resultAll.rows)
                        , \_ ->
                            Expect.equal
                                [ { date = "2026-06-13", line = "(brak linii)", virginCount = 10, matedCount = 0, totalCount = 10 }
                                , { date = "2026-06-13", line = "car. Galicja", virginCount = 20, matedCount = 0, totalCount = 20 }
                                , { date = "2026-06-23", line = "(brak linii)", virginCount = 0, matedCount = 10, totalCount = 10 }
                                , { date = "2026-06-23", line = "car. Galicja", virginCount = 0, matedCount = 20, totalCount = 20 }
                                ]
                                (List.map (\r -> { date = r.date, line = r.line, virginCount = r.virginCount, matedCount = r.matedCount, totalCount = r.totalCount }) resultAll.rows)
                        , \_ -> Expect.equal 2 (List.length resultFiltered.rows)
                        , \_ -> Expect.equal (Just Availability.AvailabilityEmptyFiltered) resultEmptyFilter.emptyReason
                        , \_ -> Expect.equal (Just Availability.AvailabilityEmptyPastRange) resultPastRange.emptyReason
                        ]
                        ()
            , describe "Queen cell combining (komasowanie)"
                [ test "batchDecoder defaults missing notes to empty string and round trips notes" <|
                    \_ ->
                        let
                            jsonWithoutNotes =
                                "{\"id\":\"b1\",\"number\":\"2026/01\",\"status\":\"W_STARTERZE\",\"breederQueenId\":\"q1\",\"graftCount\":10,\"graftedAt\":\"2026-05-10\"}"

                            jsonWithNotes =
                                "{\"id\":\"b2\",\"number\":\"2026/02\",\"status\":\"W_STARTERZE\",\"breederQueenId\":\"q1\",\"graftCount\":10,\"graftedAt\":\"2026-05-10\",\"notes\":\"Skomosaowano z serią 2026/01\"}"
                        in
                        Expect.all
                            [ \_ ->
                                case Decode.decodeString Records.batchDecoder jsonWithoutNotes of
                                    Ok b ->
                                        Expect.equal "" b.notes

                                    Err err ->
                                        Expect.fail (Decode.errorToString err)
                            , \_ ->
                                case Decode.decodeString Records.batchDecoder jsonWithNotes of
                                    Ok b ->
                                        case Decode.decodeValue Records.batchDecoder (Records.batchEncoder b) of
                                            Ok roundTripped ->
                                                Expect.equal "Skomosaowano z serią 2026/01" roundTripped.notes

                                            Err err ->
                                                Expect.fail (Decode.errorToString err)

                                    Err err ->
                                        Expect.fail (Decode.errorToString err)
                            ]
                            ()
                , test "eligibleCombineTargets filters by same graft day, starter/finisher status, and excludes self" <|
                    \_ ->
                        let
                            source =
                                { id = "b1", status = Schedule.InStarter, graftedAt = "2026-05-10T08:00:00" }

                            batches =
                                [ source
                                , { id = "b2", status = Schedule.InStarter, graftedAt = "2026-05-10T10:00:00" }
                                , { id = "b3", status = Schedule.InFinisher, graftedAt = "2026-05-10" }
                                , { id = "b4", status = Schedule.Planned, graftedAt = "2026-05-10" }
                                , { id = "b5", status = Schedule.InIncubator, graftedAt = "2026-05-10" }
                                , { id = "b6", status = Schedule.Completed, graftedAt = "2026-05-10" }
                                , { id = "b7", status = Schedule.InStarter, graftedAt = "2026-05-11" }
                                ]
                        in
                        Expect.equal [ "b2", "b3" ]
                            (Batches.eligibleCombineTargets source batches |> List.map .id)
                , test "calculateCombinedAcceptedCount sums target accepted cells with the source count from the form" <|
                    \_ ->
                        Expect.all
                            [ \_ ->
                                Expect.equal 10
                                    (Batches.calculateCombinedAcceptedCount { acceptedCount = Nothing } 10)
                            , \_ ->
                                Expect.equal 18
                                    (Batches.calculateCombinedAcceptedCount { acceptedCount = Just 10 } 8)
                            , \_ ->
                                let
                                    step1 =
                                        Batches.calculateCombinedAcceptedCount { acceptedCount = Nothing } 5

                                    step2 =
                                        Batches.calculateCombinedAcceptedCount { acceptedCount = Just step1 } 5
                                in
                                Expect.equal 10 step2
                            , \_ ->
                                Expect.equal 10
                                    (Batches.calculateCombinedAcceptedCount { acceptedCount = Just 10 } -3)
                            ]
                            ()
                , test "validAcceptedCount accepts sums within the graft count bounds" <|
                    \_ ->
                        Expect.all
                            [ \_ -> Expect.equal True (Schedule.validAcceptedCount 10 0)
                            , \_ -> Expect.equal True (Schedule.validAcceptedCount 10 10)
                            , \_ -> Expect.equal False (Schedule.validAcceptedCount 10 11)
                            , \_ -> Expect.equal False (Schedule.validAcceptedCount 10 -1)
                            ]
                            ()
                , test "validateCombine enforces starter source, eligible target, same day, and frame assignment" <|
                    \_ ->
                        let
                            source =
                                { id = "b1", status = Schedule.InStarter, graftedAt = "2026-05-10" }

                            validTarget =
                                { id = "b2", status = Schedule.InFinisher, graftedAt = "2026-05-10", breedingFrameId = Just "f1" }
                        in
                        Expect.all
                            [ \_ -> Expect.equal (Ok ()) (Batches.validateCombine source validTarget)
                            , \_ -> Expect.err (Batches.validateCombine { source | status = Schedule.InFinisher } validTarget)
                            , \_ -> Expect.err (Batches.validateCombine source { validTarget | id = "b1" })
                            , \_ -> Expect.err (Batches.validateCombine source { validTarget | status = Schedule.Completed })
                            , \_ -> Expect.err (Batches.validateCombine source { validTarget | graftedAt = "2026-05-11" })
                            , \_ -> Expect.err (Batches.validateCombine source { validTarget | breedingFrameId = Nothing })
                            ]
                            ()
                ]
            ]
        ]
