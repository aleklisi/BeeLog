module PollenTest exposing (suite)

import Dict
import Expect
import Json.Decode as Decode
import Pollen.Alert as PollenAlert
import Pollen.Chart as PollenChart
import Pollen.Collection as Pollen
import Test exposing (..)
import Types.Core exposing (Apiary)
import Types.Decoders exposing (decodeApiaries, decodePollenCollectionsPayload)
import Types.Hive exposing (Hive)
import Types.Note exposing (Note)
import Update.Pollen as UpdatePollen


baseHive : Hive
baseHive =
    { id = "h-1"
    , apiaryId = "apiary-1"
    , name = "Ul 1"
    , hiveType = "korpusowy"
    , frameType = "Wielkopolska"
    , broodFrameType = "Wielkopolska"
    , broodFrameCount = 10
    , maxBroodFrames = 24
    , hasSuper = False
    , superFrameType = "Wielkopolska 1/2"
    , superCount = 0
    , superFrameCount = 0
    , maxSuperFrames = 18
    , nfcLink = ""
    , queen = { hasOpalit = False, color = "biały", number = "", breedLine = "" }
    , pollenTrap = "dennicowy"
    , pollenTrapSince = "2026-06-01"
    , lastPollenCollectionDate = ""
    , order = 0
    , korpusy = []
    , usesWorkFrame = False
    , workFrameEnabledAt = ""
    , lastWorkFrameSection = 0
    , lastWorkFrameCutDate = ""
    , breedingEvaluationEnabled = False
    , varroaMonitoringEnabled = False
    , isActive = True
    }


baseApiary : Apiary
baseApiary =
    { id = "apiary-1"
    , name = "Pasieka 1"
    , apiaryType = "towarowe"
    , adminId = "user-1"
    , nfcLink = ""
    , order = 0
    , hiveCount = 1
    , ulikCount = 0
    , ulikStateCounts = Dict.empty
    , frameTypeCounts = Dict.empty
    , uliki = []
    , hives = []
    , varroaMonitoringMethod = "osyp"
    , pollenBottomTrapIntervalDays = 2
    , pollenTopTrapIntervalDays = 7
    , pollenTrappingEnabled = True
    }


noteWithText : String -> Note
noteWithText text =
    { id = "n-1"
    , text = text
    , authorId = "user-1"
    , authorEmail = "user@example.test"
    , timestamp = ""
    , timestampEpoch = 0
    , timestampDate = ""
    , tags = [ "pylek" ]
    , stripsRemoved = False
    , stripsRemovedDate = ""
    }


isErr : Result a b -> Bool
isErr result =
    case result of
        Err _ ->
            True

        Ok _ ->
            False


suite : Test
suite =
    describe "pollen collection (polawianie-pylku-ule-towarowe)"
        [ describe "Pollen.Collection note format"
            [ test "buildNoteText writes marker, date, grams and author" <|
                \_ ->
                    Pollen.buildNoteText { date = "2026-06-10", grams = 250, authorEmail = "a@b.pl" }
                        |> Expect.equal "[BeeLog pylek v1]\n[DATA] Data pobrania: 2026-06-10\n[ILOSC] Szacowana ilość: 250 g\n[AUTOR] Autor: a@b.pl"
            , test "parseNote round-trips date and grams (comma decimal)" <|
                \_ ->
                    Pollen.parseNote (noteWithText (Pollen.buildNoteText { date = "2026-06-09", grams = 12.5, authorEmail = "a@b.pl" }))
                        |> Expect.equal (Just { date = "2026-06-09", grams = 12.5 })
            , test "isPollenNote requires the marker" <|
                \_ ->
                    Expect.all
                        [ \_ -> Expect.equal True (Pollen.isPollenNote (noteWithText "[BeeLog pylek v1]\n[DATA] x"))
                        , \_ -> Expect.equal False (Pollen.isPollenNote (noteWithText "zwykła notatka"))
                        , \_ -> Expect.equal Nothing (Pollen.parseNote (noteWithText "zwykła notatka"))
                        ]
                        ()
            , test "formatGrams uses comma decimal separator" <|
                \_ ->
                    Expect.all
                        [ \_ -> Expect.equal "100" (Pollen.formatGrams 100)
                        , \_ -> Expect.equal "12,5" (Pollen.formatGrams 12.5)
                        , \_ -> Expect.equal "0" (Pollen.formatGrams 0)
                        ]
                        ()
            ]
        , describe "Pollen.Collection validation"
            [ test "validateDate rejects future dates and accepts today" <|
                \_ ->
                    Expect.all
                        [ \_ -> Expect.equal (Err "Data pobrania nie może być w przyszłości.") (Pollen.validateDate "2026-06-10" "2026-06-11")
                        , \_ -> Expect.equal (Ok "2026-06-10") (Pollen.validateDate "2026-06-10" "2026-06-10")
                        , \_ -> Expect.equal (Ok "2026-06-01") (Pollen.validateDate "2026-06-10" "2026-06-01")
                        , \_ -> Expect.equal True (isErr (Pollen.validateDate "2026-06-10" ""))
                        , \_ -> Expect.equal True (isErr (Pollen.validateDate "2026-06-10" "nie-data"))
                        ]
                        ()
            , test "validateGrams accepts dot/comma and zero, rejects negative and non-numeric" <|
                \_ ->
                    Expect.all
                        [ \_ -> Expect.equal (Ok 250) (Pollen.validateGrams "250")
                        , \_ -> Expect.equal (Ok 12.5) (Pollen.validateGrams "12,5")
                        , \_ -> Expect.equal (Ok 0) (Pollen.validateGrams "0")
                        , \_ -> Expect.equal True (isErr (Pollen.validateGrams "-5"))
                        , \_ -> Expect.equal True (isErr (Pollen.validateGrams "abc"))
                        , \_ -> Expect.equal True (isErr (Pollen.validateGrams ""))
                        ]
                        ()
            , test "laterDate keeps the newer collection date" <|
                \_ ->
                    Expect.all
                        [ \_ -> Expect.equal "2026-06-10" (Pollen.laterDate "2026-06-01" "2026-06-10")
                        , \_ -> Expect.equal "2026-06-10" (Pollen.laterDate "2026-06-10" "2026-06-01")
                        , \_ -> Expect.equal "2026-06-10" (Pollen.laterDate "" "2026-06-10")
                        ]
                        ()
            ]
        , describe "Pollen.Alert overdue rule"
            [ test "bottom trap is overdue after >= interval days since pollenTrapSince" <|
                \_ ->
                    Expect.all
                        [ \_ -> Expect.equal False (PollenAlert.isOverdue "2026-06-02" baseApiary baseHive)
                        , \_ -> Expect.equal True (PollenAlert.isOverdue "2026-06-03" baseApiary baseHive)
                        ]
                        ()
            , test "top trap uses the 7-day interval" <|
                \_ ->
                    let
                        hive =
                            { baseHive | pollenTrap = "powałkowy" }
                    in
                    Expect.all
                        [ \_ -> Expect.equal False (PollenAlert.isOverdue "2026-06-06" baseApiary hive)
                        , \_ -> Expect.equal True (PollenAlert.isOverdue "2026-06-08" baseApiary hive)
                        ]
                        ()
            , test "last collection date overrides pollenTrapSince and resets the alert" <|
                \_ ->
                    let
                        hive =
                            { baseHive | pollenTrapSince = "2026-05-01", lastPollenCollectionDate = "2026-06-09" }
                    in
                    Expect.all
                        [ \_ -> Expect.equal "2026-06-09" (PollenAlert.referenceDate hive)
                        , \_ -> Expect.equal False (PollenAlert.isOverdue "2026-06-10" baseApiary hive)
                        , \_ -> Expect.equal True (PollenAlert.isOverdue "2026-06-11" baseApiary hive)
                        ]
                        ()
            , test "no trap means never overdue" <|
                \_ ->
                    Expect.equal False
                        (PollenAlert.isOverdue "2026-06-10" baseApiary { baseHive | pollenTrap = "brak" })
            , test "custom apiary intervals are honored" <|
                \_ ->
                    let
                        apiary =
                            { baseApiary | pollenBottomTrapIntervalDays = 3 }
                    in
                    Expect.equal False (PollenAlert.isOverdue "2026-06-03" apiary baseHive)
            ]
        , describe "whole season range"
            [ test "pollenSeasonRange is 03-01..09-30 of the current year" <|
                \_ ->
                    Expect.equal ( "2026-03-01", "2026-09-30" ) (UpdatePollen.pollenSeasonRange "2026-06-10")
            ]
        , describe "Pollen.Chart filtering"
            [ test "dateInRange respects both bounds and open ends" <|
                \_ ->
                    Expect.all
                        [ \_ -> Expect.equal True (PollenChart.dateInRange "2026-03-01" "2026-09-30" "2026-05-10")
                        , \_ -> Expect.equal False (PollenChart.dateInRange "2026-03-01" "2026-09-30" "2026-10-01")
                        , \_ -> Expect.equal True (PollenChart.dateInRange "" "" "2026-10-01")
                        , \_ -> Expect.equal True (PollenChart.dateInRange "2026-03-01" "" "2026-10-01")
                        ]
                        ()
            , test "isInvalidDateRange detects from > to" <|
                \_ ->
                    Expect.all
                        [ \_ -> Expect.equal True (PollenChart.isInvalidDateRange "2026-09-30" "2026-03-01")
                        , \_ -> Expect.equal False (PollenChart.isInvalidDateRange "2026-03-01" "2026-09-30")
                        , \_ -> Expect.equal False (PollenChart.isInvalidDateRange "" "2026-09-30")
                        ]
                        ()
            , test "selectedSeries filters per hive and to hives with data for all" <|
                \_ ->
                    let
                        model =
                            { apiaryId = "apiary-1"
                            , hives = [ { id = "h-1", name = "Ul 1" }, { id = "h-2", name = "Ul 2" } ]
                            , collections =
                                [ { hiveId = "h-1", hiveName = "Ul 1", entries = [ { date = "2026-05-01", grams = 100 } ] }
                                , { hiveId = "h-2", hiveName = "Ul 2", entries = [] }
                                ]
                            , selectedHiveId = Nothing
                            , loading = False
                            , error = Nothing
                            , darkMode = False
                            , localize = identity
                            , dateFrom = ""
                            , dateTo = ""
                            , onSelectHive = \_ -> ""
                            , onRefresh = ""
                            , onDateFromChange = \_ -> ""
                            , onDateToChange = \_ -> ""
                            , onClearDateRange = ""
                            , onWholeSeason = ""
                            }
                    in
                    Expect.all
                        [ \_ ->
                            PollenChart.selectedSeries model
                                |> List.map .hiveId
                                |> Expect.equal [ "h-1" ]
                        , \_ ->
                            PollenChart.selectedSeries { model | selectedHiveId = Just "h-2" }
                                |> List.map .hiveId
                                |> Expect.equal [ "h-2" ]
                        ]
                        ()
            ]
        , describe "pollenTrappingEnabled gate (wlaczanie-polawiania-pylku)"
            [ test "isOverdue is False when the apiary has pollen trapping disabled" <|
                \_ ->
                    Expect.equal False
                        (PollenAlert.isOverdue "2026-06-10" { baseApiary | pollenTrappingEnabled = False } baseHive)
            , test "pollenEnabled is False for trutowisko even when the field is true" <|
                \_ ->
                    Expect.equal False
                        (PollenAlert.pollenEnabled { baseApiary | pollenTrappingEnabled = True, apiaryType = "trutowisko" })
            , test "enabledForHive is False when the apiary is not in the list" <|
                \_ ->
                    Expect.equal False (PollenAlert.enabledForHive [] baseHive)
            , test "decodeApiaries defaults pollenTrappingEnabled to False when missing" <|
                \_ ->
                    Decode.decodeString decodeApiaries "[{\"id\":\"a1\",\"name\":\"Pasieka\",\"adminId\":\"u1\"}]"
                        |> Result.map (List.head >> Maybe.map .pollenTrappingEnabled >> Maybe.withDefault True)
                        |> Expect.equal (Ok False)
            , test "decodeApiaries reads pollenTrappingEnabled = true" <|
                \_ ->
                    Decode.decodeString decodeApiaries "[{\"id\":\"a1\",\"name\":\"Pasieka\",\"adminId\":\"u1\",\"pollenTrappingEnabled\":true}]"
                        |> Result.map (List.head >> Maybe.map .pollenTrappingEnabled >> Maybe.withDefault False)
                        |> Expect.equal (Ok True)
            ]
        , describe "decodePollenCollectionsPayload"
            [ test "decodes hive entries with date and grams" <|
                \_ ->
                    let
                        json =
                            """{"apiaryId":"apiary-1","hives":[{"hiveId":"h-1","hiveName":"Ul 1","entries":[{"date":"2026-05-01","grams":250.5}]}],"ignoredCount":0}"""
                    in
                    Decode.decodeString decodePollenCollectionsPayload json
                        |> Result.map .hives
                        |> Expect.equal
                            (Ok [ { hiveId = "h-1", hiveName = "Ul 1", entries = [ { date = "2026-05-01", grams = 250.5 } ] } ])
            ]
        ]
