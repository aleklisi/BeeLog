module QueenRearingTest exposing (suite)

import Expect
import QueenRearing.Domain as Domain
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
                Expect.equal { graftCount = 24, starterDurationDays = 1, isolationDay = 10, emergenceDay = 12 } Domain.defaultSettings
        , test "validates schedule bounds and ordering" <|
            \_ ->
                Expect.all
                    [ \_ -> Expect.equal True (Domain.validDefaults Domain.defaultSettings)
                    , \_ -> Expect.equal False (Domain.validDefaults { graftCount = 0, starterDurationDays = 1, isolationDay = 10, emergenceDay = 12 })
                    , \_ -> Expect.equal False (Domain.validDefaults { graftCount = 24, starterDurationDays = 11, isolationDay = 12, emergenceDay = 13 })
                    , \_ -> Expect.equal False (Domain.validDefaults { graftCount = 24, starterDurationDays = 1, isolationDay = 1, emergenceDay = 12 })
                    , \_ -> Expect.equal False (Domain.validDefaults { graftCount = 24, starterDurationDays = 1, isolationDay = 10, emergenceDay = 9 })
                    ]
                    ()
        , test "adds calendar days across month and leap-year boundaries" <|
            \_ ->
                Expect.all
                    [ \_ -> Expect.equal "2026-03-30" (Domain.addCalendarDays 2 "2026-03-28")
                    , \_ -> Expect.equal "2024-03-01" (Domain.addCalendarDays 1 "2024-02-29")
                    ]
                    ()
        , test "calculates schedule dates without a time" <|
            \_ ->
                case Domain.calculateSchedule Domain.defaultSettings "2026-05-10" of
                    Just schedule ->
                        Expect.equal ( "2026-05-11", "2026-05-20", "2026-05-22" )
                            ( schedule.starterTransferAt, schedule.isolationAt, schedule.emergenceAt )

                    Nothing ->
                        Expect.fail "valid defaults should calculate a schedule"
        , test "validates acceptance and emergence counts" <|
            \_ ->
                Expect.all
                    [ \_ -> Expect.equal True (Domain.validAcceptedCount 24 0)
                    , \_ -> Expect.equal True (Domain.validAcceptedCount 24 24)
                    , \_ -> Expect.equal False (Domain.validAcceptedCount 24 25)
                    , \_ -> Expect.equal False (Domain.validAcceptedCount 24 -1)
                    , \_ -> Expect.equal True (Domain.validEmergenceCount 8 0)
                    , \_ -> Expect.equal False (Domain.validEmergenceCount 8 9)
                    ]
                    ()
        , test "permits only lifecycle transitions and zero acceptance completion" <|
            \_ ->
                Expect.all
                    [ \_ -> Expect.equal True (Domain.eligibleTransition Domain.Planned 24 Domain.InStarter)
                    , \_ -> Expect.equal True (Domain.eligibleTransition Domain.InStarter 1 Domain.InFinisher)
                    , \_ -> Expect.equal False (Domain.eligibleTransition Domain.InStarter 0 Domain.InFinisher)
                    , \_ -> Expect.equal True (Domain.eligibleTransition Domain.InStarter 0 Domain.Completed)
                    , \_ -> Expect.equal False (Domain.eligibleTransition Domain.Completed 2 Domain.InStarter)
                    ]
                    ()
        , test "classifies deadline exactly now as overdue and 24 hours as due soon" <|
            \_ ->
                Expect.all
                    [ \_ -> Expect.equal Domain.Overdue (Domain.classifyUrgency 1000 (Just 1000))
                    , \_ -> Expect.equal Domain.DueWithin24Hours (Domain.classifyUrgency 0 (Just (24 * 60 * 60 * 1000)))
                    , \_ -> Expect.equal Domain.Later (Domain.classifyUrgency 0 (Just (24 * 60 * 60 * 1000 + 1)))
                    , \_ -> Expect.equal Domain.NoDeadline (Domain.classifyUrgency 0 Nothing)
                    ]
                    ()
        , test "sorts batches by descending series number regardless of status" <|
            \_ ->
                let
                    batches =
                        [ { number = "2026/04", status = Domain.Completed, nextActionAt = Nothing }
                        , { number = "2026/03", status = Domain.Planned, nextActionAt = Nothing }
                        , { number = "2026/02", status = Domain.InStarter, nextActionAt = Just 3000 }
                        , { number = "2026/01", status = Domain.InFinisher, nextActionAt = Just 900 }
                        ]
                in
                Expect.equal [ "2026/04", "2026/03", "2026/02", "2026/01" ]
                    (List.map .number (Domain.sortBatches 1000 batches))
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
                            [ \_ -> Expect.equal Domain.InStarter batch.status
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
                        , status = Domain.InStarter
                        , graftedAt = "2026-05-10"
                        , starterDurationDays = 1
                        , isolationDay = 10
                        , emergenceDay = 12
                        , starterTransferAt = Nothing
                        , isolationAt = Nothing
                        , emergenceAt = Nothing
                        }

                    completedBatch =
                        { activeBatch | id = "batch-2", status = Domain.Completed }

                    noDateBatch =
                        { activeBatch | id = "batch-3", graftedAt = "" }

                    events =
                        Domain.calculateCalendarEvents [ activeBatch, completedBatch, noDateBatch ]
                in
                Expect.all
                    [ \_ -> Expect.equal 4 (List.length events)
                    , \_ -> Expect.equal [ "2026-05-10", "2026-05-11", "2026-05-20", "2026-05-22" ] (List.map .date events)
                    , \_ -> Expect.equal [ Domain.StageGrafting, Domain.StageTransfer, Domain.StageIsolation, Domain.StageEmergence ] (List.map .stage events)
                    , \_ -> Expect.equal (List.repeat 4 "2026/01") (List.map .batchNumber events)
                    ]
                    ()
        , test "classifies calendar event timing relative to current date" <|
            \_ ->
                Expect.all
                    [ \_ -> Expect.equal Domain.EventOverdue (Domain.classifyEventTiming "2026-05-15" "2026-05-14")
                    , \_ -> Expect.equal Domain.EventToday (Domain.classifyEventTiming "2026-05-15" "2026-05-15")
                    , \_ -> Expect.equal Domain.EventFuture (Domain.classifyEventTiming "2026-05-15" "2026-05-16")
                    ]
                    ()
        , test "constructs weekly calendar with Monday-to-Sunday navigation and today highlight" <|
            \_ ->
                let
                    event =
                        { batchId = "batch-1"
                        , batchNumber = "2026/01"
                        , stage = Domain.StageGrafting
                        , date = "2026-11-28"
                        }

                    currentWeek =
                        Domain.getCalendarWeek "2026-11-28" 0 [ event ]

                    nextWeek =
                        Domain.getCalendarWeek "2026-11-28" 1 [ event ]

                    prevWeek =
                        Domain.getCalendarWeek "2026-11-28" -1 [ event ]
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
                    [ \_ -> Expect.equal "Przekładanie" (Domain.stageLabel False Domain.StageGrafting)
                    , \_ -> Expect.equal "Transfer" (Domain.stageLabel False Domain.StageTransfer)
                    , \_ -> Expect.equal "Izolacja" (Domain.stageLabel False Domain.StageIsolation)
                    , \_ -> Expect.equal "Wygryzienie" (Domain.stageLabel False Domain.StageEmergence)
                    , \_ -> Expect.equal "Grafting" (Domain.stageLabel True Domain.StageGrafting)
                    , \_ -> Expect.equal "Transfer" (Domain.stageLabel True Domain.StageTransfer)
                    , \_ -> Expect.equal "Isolation" (Domain.stageLabel True Domain.StageIsolation)
                    , \_ -> Expect.equal "Emergence" (Domain.stageLabel True Domain.StageEmergence)
                    ]
                    ()
        , test "omits completed batches and batches without computable dates from calendar events" <|
            \_ ->
                let
                    completedBatch =
                        { id = "batch-completed"
                        , number = "2026/02"
                        , status = Domain.Completed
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
                        , status = Domain.Planned
                        , graftedAt = ""
                        , starterDurationDays = 1
                        , isolationDay = 10
                        , emergenceDay = 12
                        , starterTransferAt = Nothing
                        , isolationAt = Nothing
                        , emergenceAt = Nothing
                        }
                in
                Expect.equal [] (Domain.calculateCalendarEvents [ completedBatch, plannedWithoutDates ])
        ]
