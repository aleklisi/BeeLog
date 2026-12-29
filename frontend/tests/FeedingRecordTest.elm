module FeedingRecordTest exposing (suite)

import Expect
import Feeding.Record as Feeding
import Test exposing (..)


feedingNote : String
feedingNote =
    "[BeeLog karmienie v1]\n[DATA] 2026-09-10\n[TYP] Syrop 3:2\n[ILOSC] 5\n[JEDNOSTKA] l\n[SEZON] 2026\n[UWAGI] po oblocie"


winteringNote : String
winteringNote =
    "[BeeLog zimowla v1]\n[DATA] 2026-03-18\n[SEZON] 2025/2026\n[STATUS] przezimowala\n[SILA] 4\n[OBLOT] 2026-03-15\n[PRZYCZYNA] -\n[UWAGI]"


suite : Test
suite =
    describe "feeding-and-wintering record"
        [ describe "parsing/formatting"
            [ test "feeding round trip" <|
                \_ ->
                    Feeding.parseFeedingNote feedingNote
                        |> Expect.equal
                            (Just
                                { date = "2026-09-10"
                                , feedType = "Syrop 3:2"
                                , amount = 5
                                , unit = "l"
                                , season = "2026"
                                , note = "po oblocie"
                                })
            , test "feeding format then parse is idempotent" <|
                \_ ->
                    let
                        record =
                            { date = "2026-09-10"
                            , feedType = "Syrop 3:2"
                            , amount = 5
                            , unit = "l"
                            , season = "2026"
                            , note = "po oblocie"
                            }
                    in
                    Feeding.parseFeedingNote (Feeding.formatFeedingNote record)
                        |> Expect.equal (Just record)
            , test "plain note tagged karmienie is not a structured feeding record" <|
                \_ ->
                    Expect.equal Nothing (Feeding.parseFeedingNote "Zwykła notatka z tagiem karmienie")
            , test "feeding rejects non-numeric amount" <|
                \_ ->
                    Expect.equal Nothing (Feeding.parseFeedingNote "[BeeLog karmienie v1]\n[DATA] 2026-09-10\n[TYP] Syrop 3:2\n[ILOSC] abc\n[JEDNOSTKA] l\n[SEZON] 2026")
            , test "feeding rejects unknown unit" <|
                \_ ->
                    Expect.equal Nothing (Feeding.parseFeedingNote "[BeeLog karmienie v1]\n[DATA] 2026-09-10\n[TYP] Syrop 3:2\n[ILOSC] 5\n[JEDNOSTKA] szt.\n[SEZON] 2026")
            , test "date validation rejects impossible dates and accepts leap days" <|
                \_ ->
                    Expect.all
                        [ \_ -> Expect.equal False (Feeding.isValidDate "2026-02-29")
                        , \_ -> Expect.equal True (Feeding.isValidDate "2024-02-29")
                        , \_ -> Expect.equal False (Feeding.isValidDate "2026-13-01")
                        ]
                        ()
            , test "wintering round trip" <|
                \_ ->
                    Feeding.parseWinteringNote winteringNote
                        |> Expect.equal
                            (Just
                                { date = "2026-03-18"
                                , season = "2025/2026"
                                , status = "przezimowala"
                                , strength = Just 4
                                , cleansingFlightDate = Just "2026-03-15"
                                , lossReason = Just "-"
                                , note = ""
                                })
            , test "wintering optional fields may be empty" <|
                \_ ->
                    Expect.equal
                        (Just { date = "2026-03-18", season = "2025/2026", status = "przygotowanie", strength = Nothing, cleansingFlightDate = Nothing, lossReason = Nothing, note = "" })
                        (Feeding.parseWinteringNote "[BeeLog zimowla v1]\n[DATA] 2026-03-18\n[SEZON] 2025/2026\n[STATUS] przygotowanie")
            ]
        , describe "aggregation"
            [ test "feedingTotals sums liters and kilograms separately" <|
                \_ ->
                    let
                        records =
                            [ { date = "2026-09-01", feedType = "Syrop 3:2", amount = 5, unit = "l", season = "2026", note = "" }
                            , { date = "2026-09-02", feedType = "Ciasto", amount = 3, unit = "kg", season = "2026", note = "" }
                            , { date = "2026-09-03", feedType = "Syrop 1:1", amount = 2, unit = "l", season = "2026", note = "" }
                            ]
                    in
                    Expect.equal
                        { totalLiters = 7, totalKg = 3, count = 3 }
                        (Feeding.feedingTotals "2026" "" "" records)
            , test "feedingTotals filters by season" <|
                \_ ->
                    let
                        records =
                            [ { date = "2026-09-01", feedType = "Syrop 3:2", amount = 5, unit = "l", season = "2026", note = "" }
                            , { date = "2025-09-01", feedType = "Syrop 3:2", amount = 10, unit = "l", season = "2025", note = "" }
                            ]
                    in
                    Expect.equal
                        { totalLiters = 5, totalKg = 0, count = 1 }
                        (Feeding.feedingTotals "2026" "" "" records)
            , test "feedingTotals filters by date range" <|
                \_ ->
                    let
                        records =
                            [ { date = "2026-09-15", feedType = "Syrop 3:2", amount = 5, unit = "l", season = "2026", note = "" }
                            , { date = "2026-10-01", feedType = "Syrop 3:2", amount = 5, unit = "l", season = "2026", note = "" }
                            ]
                    in
                    Expect.equal
                        { totalLiters = 5, totalKg = 0, count = 1 }
                        (Feeding.feedingTotals "2026" "2026-09-01" "2026-09-30" records)
            , test "feedingTotalsPerHive includes hives without records" <|
                \_ ->
                    let
                        entries =
                            [ ( { id = "h-1", name = "Ul 1" }
                              , [ { date = "2026-09-01", feedType = "Syrop 3:2", amount = 5, unit = "l", season = "2026", note = "" } ]
                              )
                            , ( { id = "h-2", name = "Ul 2" }, [] )
                            ]
                    in
                    Expect.equal
                        [ { hive = { id = "h-1", name = "Ul 1" }, totalLiters = 5, totalKg = 0, count = 1 }
                        , { hive = { id = "h-2", name = "Ul 2" }, totalLiters = 0, totalKg = 0, count = 0 }
                        ]
                        (Feeding.feedingTotalsPerHive "2026" "" "" entries)
            ]
        , describe "wintering"
            [ test "wintering season follows autumn-to-spring dates" <|
                \_ ->
                    Expect.all
                        [ \_ -> Expect.equal "2026/2027" (Feeding.winteringSeasonForDate "2026-09-10")
                        , \_ -> Expect.equal "2025/2026" (Feeding.winteringSeasonForDate "2026-03-18")
                        ]
                        ()
            , test "latestWinteringForSeason picks the latest entry per season" <|
                \_ ->
                    let
                        records =
                            [ { date = "2026-03-10", season = "2025/2026", status = "przezimowala", strength = Just 4, cleansingFlightDate = Just "2026-03-01", lossReason = Nothing, note = "" }
                            , { date = "2026-04-01", season = "2025/2026", status = "strata_zimowa", strength = Nothing, cleansingFlightDate = Nothing, lossReason = Just "głód", note = "" }
                            ]
                    in
                    Feeding.latestWinteringForSeason "2025/2026" "" "" records
                        |> Expect.equal
                            (Just
                                { date = "2026-04-01"
                                , season = "2025/2026"
                                , status = "strata_zimowa"
                                , strength = Nothing
                                , cleansingFlightDate = Nothing
                                , lossReason = Just "głód"
                                , note = ""
                                })
            , test "winteringCounts with zero evaluated returns zeros" <|
                \_ ->
                    Expect.equal
                        { survived = 0, lost = 0, totalEvaluated = 0, lossPercent = 0 }
                        (Feeding.winteringCounts [])
            , test "winteringCounts counts survived and lost from latest per hive" <|
                \_ ->
                    let
                        hives =
                            [ { hive = { id = "h-1", name = "Ul 1" }, latest = Just { date = "2026-03-18", season = "2025/2026", status = "przezimowala", strength = Just 4, cleansingFlightDate = Nothing, lossReason = Nothing, note = "" } }
                            , { hive = { id = "h-2", name = "Ul 2" }, latest = Just { date = "2026-03-18", season = "2025/2026", status = "strata_zimowa", strength = Nothing, cleansingFlightDate = Nothing, lossReason = Just "mróz", note = "" } }
                            , { hive = { id = "h-3", name = "Ul 3" }, latest = Just { date = "2026-03-18", season = "2025/2026", status = "obserwowana", strength = Just 3, cleansingFlightDate = Nothing, lossReason = Nothing, note = "" } }
                            ]
                    in
                    Expect.all
                        [ \_ -> Expect.equal 1 (Feeding.winteringCounts hives |> .survived)
                        , \_ -> Expect.equal 1 (Feeding.winteringCounts hives |> .lost)
                        , \_ -> Expect.equal 2 (Feeding.winteringCounts hives |> .totalEvaluated)
                        , \_ -> Expect.equal 50 (Feeding.winteringCounts hives |> .lossPercent)
                        ]
                        ()
            ]
        , describe "csv"
            [ test "feedingWinteringCsv contains BOM, header and rows" <|
                \_ ->
                    let
                        row =
                            { hive = { id = "h-1", name = "Ul 1" }
                            , totalLiters = 5
                            , totalKg = 3
                            , feedingCount = 2
                            , latestWintering = Just { date = "2026-03-18", season = "2025/2026", status = "przezimowala", strength = Just 4, cleansingFlightDate = Just "2026-03-15", lossReason = Just "-", note = "" }
                            }
                        csv =
                            Feeding.feedingWinteringCsv False [ row ]
                    in
                    Expect.equal
                        ( "\u{FEFF}" ++ "Ul;Karmienie (l);Karmienie (kg);Liczba karmień;Ostatni status zimowli;Siła (1-5);Data oblotu;Przyczyna straty\r\nUl 1;5;3;2;Przezimowała;4;2026-03-15;-\r\n" )
                        csv
            ]
        ]
