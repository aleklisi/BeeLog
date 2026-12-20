module PerformanceTest exposing (suite)

import Dict
import Expect
import Performance exposing (Period(..))
import QueenRearing.Occupancy as Occupancy
import QueenRearing.Schedule as Schedule
import Test exposing (..)
import Types.Core exposing (..)
import Types.Language exposing (..)
import Types.Note exposing (..)
import Types.Ulik exposing (..)
import Types.QueenRearing as QR


suite : Test
suite =
    describe "Performance date filtering and metrics"
        [ describe "date ranges"
            [ test "includes the first and last day of the selected range" <|
                \_ ->
                    Expect.all
                        [ \_ -> Expect.equal True (Performance.dateInPeriod Last30 "2026-12-05" "2026-11-05")
                        , \_ -> Expect.equal True (Performance.dateInPeriod Last30 "2026-12-05" "2026-12-05")
                        , \_ -> Expect.equal False (Performance.dateInPeriod Last30 "2026-12-05" "2026-11-04")
                        , \_ -> Expect.equal False (Performance.dateInPeriod Last30 "2026-12-05" "2026-12-06")
                        ]
                        ()
            , test "calendar season begins on January 1 and all time includes old dates" <|
                \_ ->
                    Expect.all
                        [ \_ -> Expect.equal "2026-01-01" (Performance.periodStart CurrentSeason "2026-12-05")
                        , \_ -> Expect.equal False (Performance.dateInPeriod CurrentSeason "2026-12-05" "2025-12-31")
                        , \_ -> Expect.equal True (Performance.dateInPeriod AllTime "2026-12-05" "2001-01-01")
                        ]
                        ()
            ]
        , test "apiary metric counts states and uses locale independent note dates" <|
            \_ ->
                let
                    apiary = matingApiary [ ulik "b" "bezmatek", ulik "m" "z_matecznikiem", ulik "n" "matka_wygryziona", ulik "unc" "matka_czerwi", ulik "p" "pusty_ulik" ]
                    notes =
                        [ note "in" "5.12.2026 00:00" 1000 "2026-12-05"
                        , note "out" "01.11.2026 00:00" 2000 "2026-11-04"
                        ]
                    metrics =
                        Performance.apiaryMetrics "2026-12-05" Last30 [ apiary ] [ ( "unc", notes ) ]
                            |> List.head
                in
                case metrics of
                    Nothing -> Expect.fail "Expected apiary metrics"
                    Just result ->
                        Expect.all
                            [ .ulikCount >> Expect.equal 5
                            , .bezmatekCount >> Expect.equal 1
                            , .matecznikCount >> Expect.equal 1
                            , .unmatedCount >> Expect.equal 1
                            , .matedCount >> Expect.equal 1
                            , .emptyCount >> Expect.equal 1
                            , .attentionCount >> Expect.equal 2
                            , .matingSuccessRate >> Expect.equal (Just 20)
                            , .notesInPeriod >> Expect.equal (Just 1)
                            , .lastNoteDate >> Expect.equal (Just "2026-12-05")
                            ]
                            result
        , test "commercial apiaries are excluded from apiary metrics" <|
            \_ ->
                let
                    base = matingApiary []
                    apiary = { base | apiaryType = "towarowe" }
                    rows = Performance.apiaryMetrics "2026-12-05" Last90 [ apiary ] [ ( "hive", [ note "one" "localized" 1 "2026-12-01" ] ) ]
                in
                Expect.equal [] rows
        , test "mating apiary note totals use only loaded hives and remain visibly partial" <|
            \_ ->
                let
                    apiary = matingApiary [ ulik "first" "matka_czerwi", ulik "second" "matka_wygryziona", ulik "not-loaded" "bezmatek" ]
                    loadedNotes = [ note "one" "localized" 1 "2026-12-01", note "two" "localized" 2 "2026-12-02" ]
                    rows = Performance.apiaryMetrics "2026-12-05" Last90 [ apiary ] [ ( "first", loadedNotes ), ( "second", [ note "three" "localized" 3 "2026-12-03" ] ) ]
                in
                case List.head rows of
                    Nothing -> Expect.fail "Expected apiary metrics"
                    Just metrics ->
                        Expect.all
                            [ .notesInPeriod >> Expect.equal (Just 3)
                            , .averageNotesPerHive >> Expect.equal (Just 1.5)
                            , .notesPartial >> Expect.equal True
                            ]
                            metrics
        , test "series metrics respect known outcomes, durations, deadlines and resource use" <|
            \_ ->
                let
                    queen = { id = "queen", breed = "carnica", line = "north", markingColor = "", markingCode = "", hiveNumber = 1, active = True }
                    starter = colony "starter-1"
                    finisher = colony "finisher-1"
                    batchA = batch "a" 10 (Just 5) (Just 4) (Just "2026-10-13") "2026-10-01" Schedule.Completed
                    batchB = batch "b" 20 Nothing Nothing Nothing "2026-10-02" Schedule.Completed
                    data = { breederQueens = [ queen ], starterColonies = [ starter, colony "starter-2" ], finisherColonies = [ finisher ], breedingFrames = [], rearingBatches = [ batchA, batchB ] }
                    metrics = Performance.seriesMetrics "2026-12-05" Last90 data
                in
                Expect.all
                    [ .batchCount >> Expect.equal 2
                    , .totalGrafted >> Expect.equal 30
                    , .totalAccepted >> Expect.equal (Just 5)
                    , .totalEmerged >> Expect.equal (Just 4)
                    , .acceptanceRate >> Expect.equal (Just 50)
                    , .emergenceRate >> Expect.equal (Just 40)
                    , .completedCount >> Expect.equal 2
                    , .averageDurationDays >> Expect.equal (Just 12)
                    , .onTimeCompletionRate >> Expect.equal (Just 100)
                    , .starterUtilization >> Expect.equal (Just 50)
                    , .finisherUtilization >> Expect.equal (Just 100)
                    , .starterSeriesPerUsed >> Expect.equal (Just 2)
                    , .finisherSeriesPerUsed >> Expect.equal (Just 2)
                    , .topLines >> Expect.equal [ ( "carnica north", 4, 2 ) ]
                    ]
                    metrics
        , test "series aggregates keep missing result totals unknown" <|
            \_ ->
                let
                    data = { breederQueens = [], starterColonies = [], finisherColonies = [], breedingFrames = [], rearingBatches = [ batch "unknown" 24 Nothing Nothing Nothing "2026-10-01" Schedule.InStarter ] }
                    metrics = Performance.seriesMetrics "2026-12-05" Last90 data
                in
                Expect.all
                    [ .totalAccepted >> Expect.equal Nothing
                    , .totalEmerged >> Expect.equal Nothing
                    , .acceptanceRate >> Expect.equal Nothing
                    , .emergenceRate >> Expect.equal Nothing
                    ]
                    metrics
        , test "fingerprint changes when note timestamps change" <|
            \_ ->
                let
                    apiary = matingApiary []
                    qr = { breederQueens = [], starterColonies = [], finisherColonies = [], breedingFrames = [], rearingBatches = [] }
                    before = Performance.dataFingerprint [ apiary ] [ ( "ulik", [ note "n" "x" 1 "2026-01-01" ] ) ] qr
                    after = Performance.dataFingerprint [ apiary ] [ ( "ulik", [ note "n" "x" 2 "2026-01-01" ] ) ] qr
                in
                Expect.notEqual before after
        , test "cache key includes the selected tab, period and language" <|
            \_ ->
                let
                    base = Performance.cacheKey "data" Performance.ApiariesTab Last90 PL
                in
                Expect.all
                    [ \_ -> Expect.notEqual base (Performance.cacheKey "data" Performance.SeriesTab Last90 PL)
                    , \_ -> Expect.notEqual base (Performance.cacheKey "data" Performance.ApiariesTab Last30 PL)
                    , \_ -> Expect.notEqual base (Performance.cacheKey "data" Performance.ApiariesTab Last90 EN)
                    ]
                    ()
        , test "apiary metrics and CSV export include PNU and PUNC counts" <|
            \_ ->
                let
                    apiary = matingApiary [ ulik "b" "bezmatek", ulik "pnu1" "pnu", ulik "punc1" "punc", ulik "punc2" "punc" ]
                    metrics = Performance.apiaryMetrics "2026-12-05" Last30 [ apiary ] [] |> List.head
                    csv = Performance.exportApiaries True "2026-12-05" Last30 [ apiary ] [] Nothing
                in
                Expect.all
                    [ \_ ->
                        case metrics of
                            Nothing -> Expect.fail "Expected metrics"
                            Just m ->
                                Expect.all
                                    [ .potentiallyUnmatedCount >> Expect.equal 1
                                    , .potentiallyMatedLayingCount >> Expect.equal 2
                                    ]
                                    m
                    , \_ -> Expect.equal True (String.contains ";PNU;PUNC" csv)
                    , \_ -> Expect.equal True (String.contains ";1;2" csv)
                    ]
                    ()
        , describe "insemination effectiveness by queen introduction date"
            [ test "daysSinceIntroduction and bucketForDays classify introduction age" <|
                \_ ->
                    let
                        u1 = ulikWithIntro "u1" "z_matecznikiem" (Just "2026-12-01") []
                        uFuture = ulikWithIntro "u2" "z_matecznikiem" (Just "2026-12-10") []
                        uNone = ulik "u3" "z_matecznikiem"
                    in
                    Expect.all
                        [ \_ -> Expect.equal (Just 4) (Performance.daysSinceIntroduction "2026-12-05" u1)
                        , \_ -> Expect.equal Nothing (Performance.daysSinceIntroduction "2026-12-05" uFuture)
                        , \_ -> Expect.equal Nothing (Performance.daysSinceIntroduction "2026-12-05" uNone)
                        , \_ -> Expect.equal Performance.Bucket0To7 (Performance.bucketForDays 0)
                        , \_ -> Expect.equal Performance.Bucket0To7 (Performance.bucketForDays 7)
                        , \_ -> Expect.equal Performance.Bucket7To14 (Performance.bucketForDays 8)
                        , \_ -> Expect.equal Performance.Bucket7To14 (Performance.bucketForDays 14)
                        , \_ -> Expect.equal Performance.Bucket14To21 (Performance.bucketForDays 15)
                        , \_ -> Expect.equal Performance.Bucket14To21 (Performance.bucketForDays 21)
                        , \_ -> Expect.equal Performance.Bucket21To30 (Performance.bucketForDays 22)
                        , \_ -> Expect.equal Performance.Bucket21To30 (Performance.bucketForDays 30)
                        , \_ -> Expect.equal Performance.Bucket30Plus (Performance.bucketForDays 31)
                        ]
                        ()
            , test "inseminationMetrics computes buckets, average time, overdue count, and overall rate" <|
                \_ ->
                    let
                        mkHistory state ts =
                            { timestamp = ts, prevState = "", state = state, description = "", breedLine = "", expectedHatchDate = "", expectedMatingDate = "", hasOpalit = False, color = "", number = "" }

                        u0 = ulikWithIntro "u0" "z_matecznikiem" (Just "2026-12-01") []
                        u10 = ulikWithIntro "u10" "matka_czerwi" (Just "2026-11-25") [ mkHistory "matka_czerwi" "2026-12-05" ]
                        u12 = ulikWithIntro "u12" "matka_wygryziona" (Just "2026-11-23") []
                        u35 = ulikWithIntro "u35" "matka_wygryziona" (Just "2026-10-31") []
                        uNoDate = ulik "uNoDate" "matka_czerwi"
                        result = Performance.inseminationMetrics "2026-12-05" AllTime [ u0, u10, u12, u35, uNoDate ]
                        bucket7To14 = List.filter (\b -> b.bucket == Performance.Bucket7To14) result.buckets |> List.head
                        bucket30Plus = List.filter (\b -> b.bucket == Performance.Bucket30Plus) result.buckets |> List.head
                    in
                    Expect.all
                        [ .totalUliki >> Expect.equal 5
                        , .withIntroDateCount >> Expect.equal 4
                        , .withoutIntroDateCount >> Expect.equal 1
                        , .averageTimeToInseminationDays >> Expect.equal (Just 10)
                        , .overallInseminationRate >> Expect.equal (Just 40)
                        , \_ -> Expect.equal (Just { bucket = Performance.Bucket7To14, totalActive = 2, matedCount = 1, overdueCount = 0, successRate = Just 50 }) bucket7To14
                        , \_ -> Expect.equal (Just { bucket = Performance.Bucket30Plus, totalActive = 1, matedCount = 0, overdueCount = 1, successRate = Just 0 }) bucket30Plus
                        ]
                        result
            , test "apiaryInseminationMetrics and exportApiaries include introduction date columns and summary" <|
                \_ ->
                    let
                        mkHistory state ts =
                            { timestamp = ts, prevState = "", state = state, description = "", breedLine = "", expectedHatchDate = "", expectedMatingDate = "", hasOpalit = False, color = "", number = "" }

                        u1 = ulikWithIntro "u1" "matka_czerwi" (Just "2026-11-20") [ mkHistory "matka_czerwi" "2026-12-02" ]
                        apiary = matingApiary [ u1 ]
                        comm = { apiary | id = "comm", apiaryType = "towarowe" }
                        perApiary = Performance.apiaryInseminationMetrics "2026-12-05" AllTime [ apiary, comm ]
                        csv = Performance.exportApiaries True "2026-12-05" AllTime [ apiary ] [] Nothing
                    in
                    Expect.all
                        [ \_ -> Expect.equal 1 (List.length perApiary)
                        , \_ -> Expect.equal True (String.contains "With intro date;Avg days to insemination;0-7d success %" csv)
                        , \_ -> Expect.equal True (String.contains "Summary (Insemination time)" csv)
                        ]
                        ()
            ]
        ]


matingApiary : List UlikWeselny -> Apiary
matingApiary uliki =
    { id = "mating"
    , name = "Mating apiary"
    , apiaryType = "trutowisko"
    , adminId = "user"
    , nfcLink = ""
    , order = 0
    , hiveCount = 0
    , ulikCount = List.length uliki
    , ulikStateCounts = Dict.empty
    , frameTypeCounts = Dict.empty
    , uliki = uliki
    , hives = []
    , varroaMonitoringMethod = ""
    , pollenBottomTrapIntervalDays = 2
    , pollenTopTrapIntervalDays = 7
    , pollenTrappingEnabled = False
    }


ulik : String -> String -> UlikWeselny
ulik id state =
    ulikWithIntro id state Nothing []


ulikWithIntro : String -> String -> Maybe String -> List UlikHistoryEntry -> UlikWeselny
ulikWithIntro id state introDate history =
    { id = id, apiaryId = "mating", name = id, hiveType = "Mini", hasQueen = False
    , queen = { breedLine = "", hasOpalit = False, color = "", number = "" }
    , state = state, expectedHatchDate = "", expectedMatingDate = "", queenIntroducedAt = introDate, nfcLink = "", order = 0, history = history, chambers = [], chambersCount = 1
    }


note : String -> String -> Int -> String -> Note
note id localized epoch date =
    { id = id, text = "", authorId = "", authorEmail = "", timestamp = localized, timestampEpoch = epoch, timestampDate = date, tags = [], stripsRemoved = False, stripsRemovedDate = "" }


colony : String -> QR.Colony
colony id =
    { id = id, name = "", hiveNumber = 1, availability = Occupancy.Available, completedSeries = 0, activeBatchId = Nothing }


batch : String -> Int -> Maybe Int -> Maybe Int -> Maybe String -> String -> Schedule.BatchStatus -> QR.RepeatingBatch
batch id graftCount accepted emerged emergenceAt graftedAt status =
    { id = id, number = id, status = status, breederQueenId = "queen", breedingFrameId = Nothing
    , starterColonyId = Just "starter-1", finisherColonyId = Just "finisher-1"
    , graftCount = graftCount, acceptedCount = accepted, emergedCount = emerged, incubatorBar = Nothing
    , graftedAt = graftedAt, timeZone = "UTC", starterDurationDays = 1, isolationDay = 10, emergenceDay = 12
    , starterTransferAt = Nothing, isolationAt = Nothing, emergenceAt = emergenceAt, deadlineEpoch = Nothing
    , trelloCardId = Nothing, trelloCardUrl = Nothing, trelloListId = Nothing, notes = "", combinedFrom = [], combinedInto = Nothing
    }
