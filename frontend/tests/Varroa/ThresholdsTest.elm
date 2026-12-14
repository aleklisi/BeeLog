module Varroa.ThresholdsTest exposing (suite)

import Expect
import Json.Decode as Decode
import Json.Encode as Encode
import Test exposing (..)
import Types.Helpers exposing (dateToDays)
import Varroa.Thresholds as Thresholds


day : Int -> Int -> Int -> Int
day year month dayOfMonth =
    dateToDays year month dayOfMonth


decodeJson : String -> Thresholds.Thresholds
decodeJson json =
    case Decode.decodeString Decode.value json of
        Ok value ->
            Thresholds.decode value

        Err _ ->
            Thresholds.defaults


customThresholds : Thresholds.Thresholds
customThresholds =
    { osyp =
        { safe = [ 1, 1, 1, 2, 2, 2, 0.5, 0.5, 0.5 ]
        , alarm = [ 2, 2, 2, 3, 3, 3, 1, 1, 1 ]
        }
    , na100pszczol =
        { safe = [ 1, 1, 1, 2, 2, 2, 1, 1, 1 ]
        , alarm = [ 1, 1, 1, 3, 3, 3, 2, 2, 2 ]
        }
    }


suite : Test
suite =
    describe "varroa thresholds"
        [ describe "defaults"
            [ test "all four lists have nine values" <|
                \_ ->
                    Expect.all
                        [ \t -> Expect.equal 9 (List.length t.osyp.safe)
                        , \t -> Expect.equal 9 (List.length t.osyp.alarm)
                        , \t -> Expect.equal 9 (List.length t.na100pszczol.safe)
                        , \t -> Expect.equal 9 (List.length t.na100pszczol.alarm)
                        ]
                        Thresholds.defaults
            , test "default values match the specification table" <|
                \_ ->
                    Expect.equal
                        { osyp =
                            { safe = [ 0.5, 0.5, 0.5, 2, 2, 2, 0.5, 0.5, 0.5 ]
                            , alarm = [ 1, 1, 1, 3, 3, 3, 1, 1, 1 ]
                            }
                        , na100pszczol =
                            { safe = [ 1, 1, 1, 2, 2, 2, 1, 1, 1 ]
                            , alarm = [ 1, 1, 1, 3, 3, 3, 2, 2, 2 ]
                            }
                        }
                        Thresholds.defaults
            , test "validate accepts the defaults" <|
                \_ ->
                    Expect.equal (Ok Thresholds.defaults) (Thresholds.validate Thresholds.defaults)
            ]
        , describe "monthValue and levelsFor"
            [ test "returns values per method, level and month" <|
                \_ ->
                    Expect.all
                        [ \_ -> Expect.equal 2 (Thresholds.monthValue "osyp" "safe" 6 Thresholds.defaults)
                        , \_ -> Expect.equal 3 (Thresholds.monthValue "osyp" "alarm" 8 Thresholds.defaults)
                        , \_ -> Expect.equal 1 (Thresholds.monthValue "na100pszczol" "safe" 9 Thresholds.defaults)
                        , \_ -> Expect.equal 2 (Thresholds.monthValue "na100pszczol" "alarm" 11 Thresholds.defaults)
                        , \_ -> Expect.equal 1 (Thresholds.monthValue "osyp" "alarm" 3 Thresholds.defaults)
                        ]
                        ()
            , test "clamps months outside the season to March and November" <|
                \_ ->
                    Expect.all
                        [ \_ -> Expect.equal 1 (round (Thresholds.monthValue "osyp" "safe" 1 Thresholds.defaults * 2))
                        , \_ -> Expect.equal 1 (round (Thresholds.monthValue "osyp" "safe" 12 Thresholds.defaults * 2))
                        , \_ -> Expect.equal 2 (round (Thresholds.monthValue "na100pszczol" "alarm" 12 customThresholds))
                        ]
                        ()
            , test "levelsFor selects the method levels" <|
                \_ ->
                    Expect.all
                        [ \_ -> Expect.equal customThresholds.osyp (Thresholds.levelsFor "osyp" customThresholds)
                        , \_ -> Expect.equal customThresholds.na100pszczol (Thresholds.levelsFor "na100pszczol" customThresholds)
                        , \_ -> Expect.equal customThresholds.osyp (Thresholds.levelsFor "unknown" customThresholds)
                        ]
                        ()
            ]
        , describe "decode"
            [ test "missing thresholds fall back to defaults" <|
                \_ ->
                    Expect.equal Thresholds.defaults (decodeJson "{}")
            , test "damaged entries fall back per index and keep valid values" <|
                \_ ->
                    let
                        decoded =
                            decodeJson """{"version":1,"osyp":{"safe":[2,-1,"abc",0.25],"alarm":[4]},"na100pszczol":{"safe":[],"alarm":[9,-3]}}"""
                    in
                    Expect.all
                        [ \t -> Expect.equal [ 2, 0.5, 0.5, 0.25, 2, 2, 0.5, 0.5, 0.5 ] t.osyp.safe
                        , \t -> Expect.equal [ 4, 1, 1, 3, 3, 3, 1, 1, 1 ] t.osyp.alarm
                        , \t -> Expect.equal Thresholds.defaults.na100pszczol.safe t.na100pszczol.safe
                        , \t -> Expect.equal [ 9, 1, 1, 3, 3, 3, 2, 2, 2 ] t.na100pszczol.alarm
                        ]
                        decoded
            , test "numeric strings with a decimal comma are parsed" <|
                \_ ->
                    let
                        decoded =
                            decodeJson """{"osyp":{"safe":["2,5"],"alarm":[3]}}"""
                    in
                    Expect.equal 5 (round ((List.head decoded.osyp.safe |> Maybe.withDefault 0) * 2))
            , test "a non-object payload falls back to defaults" <|
                \_ ->
                    Expect.all
                        [ \_ -> Expect.equal Thresholds.defaults (decodeJson "\"broken\"")
                        , \_ -> Expect.equal Thresholds.defaults (decodeJson "[1,2,3]")
                        , \_ -> Expect.equal Thresholds.defaults (decodeJson "null")
                        ]
                        ()
            , test "encode and decode round-trip" <|
                \_ ->
                    let
                        encoded =
                            Encode.encode 0 (Thresholds.encode customThresholds)
                    in
                    Expect.equal customThresholds (decodeJson encoded)
            ]
        , describe "parseDraft"
            [ test "accepts dot and comma decimals" <|
                \_ ->
                    Expect.all
                        [ \_ -> Expect.equal (Ok 0.5) (Thresholds.parseDraft "0,5")
                        , \_ -> Expect.equal (Ok 0.5) (Thresholds.parseDraft "0.5")
                        , \_ -> Expect.equal (Ok 2) (Thresholds.parseDraft " 2 ")
                        , \_ -> Expect.equal (Ok 0) (Thresholds.parseDraft "0")
                        ]
                        ()
            , test "rejects empty, text and negative values" <|
                \_ ->
                    Expect.all
                        [ \_ -> Expect.equal (Err "empty") (Thresholds.parseDraft "")
                        , \_ -> Expect.equal (Err "empty") (Thresholds.parseDraft "   ")
                        , \_ -> Expect.equal (Err "invalid") (Thresholds.parseDraft "abc")
                        , \_ -> Expect.equal (Err "negative") (Thresholds.parseDraft "-1")
                        ]
                        ()
            ]
        , describe "draft conversion and validate"
            [ test "draft formats values per language" <|
                \_ ->
                    let
                        polish =
                            Thresholds.draftFromThresholds False Thresholds.defaults

                        english =
                            Thresholds.draftFromThresholds True Thresholds.defaults

                        firstRow rows =
                            List.head rows |> Maybe.withDefault { month = 0, osypSafe = "", osypAlarm = "", powderSafe = "", powderAlarm = "" }
                    in
                    Expect.all
                        [ \_ -> Expect.equal "0,5" (firstRow polish).osypSafe
                        , \_ -> Expect.equal "0.5" (firstRow english).osypSafe
                        , \_ -> Expect.equal 9 (List.length polish)
                        , \_ -> Expect.equal (Ok Thresholds.defaults) (Thresholds.thresholdsFromDraft polish)
                        ]
                        ()
            , test "draft with safe above alarm is rejected" <|
                \_ ->
                    let
                        rows =
                            Thresholds.draftFromThresholds False Thresholds.defaults

                        broken =
                            List.map
                                (\row ->
                                    if row.month == 7 then
                                        { row | powderSafe = "3", powderAlarm = "2" }

                                    else
                                        row
                                )
                                rows
                    in
                    case Thresholds.thresholdsFromDraft broken of
                        Err errors ->
                            Expect.equal True (List.member "7:na100pszczol:both:safeAboveAlarm" errors)

                        Ok _ ->
                            Expect.fail "expected validation error"
            , test "draft with an empty field is rejected" <|
                \_ ->
                    let
                        rows =
                            Thresholds.draftFromThresholds False Thresholds.defaults

                        broken =
                            List.map
                                (\row ->
                                    if row.month == 3 then
                                        { row | osypSafe = "" }

                                    else
                                        row
                                )
                                rows
                    in
                    case Thresholds.thresholdsFromDraft broken of
                        Err errors ->
                            Expect.equal True (List.member "3:osyp:safe:empty" errors)

                        Ok _ ->
                            Expect.fail "expected validation error"
            , test "validate rejects out-of-range values per method" <|
                \_ ->
                    let
                        base =
                            Thresholds.defaults

                        powderTooHigh =
                            { base | na100pszczol = { safe = [ 120, 1, 1, 2, 2, 2, 1, 1, 1 ], alarm = base.na100pszczol.alarm } }

                        osypTooHigh =
                            { base | osyp = { safe = base.osyp.safe, alarm = [ 1, 1, 1, 1001, 3, 3, 1, 1, 1 ] } }

                        negative =
                            { base | osyp = { safe = [ -0.5, 0.5, 0.5, 2, 2, 2, 0.5, 0.5, 0.5 ], alarm = base.osyp.alarm } }
                    in
                    Expect.all
                        [ \_ ->
                            case Thresholds.validate powderTooHigh of
                                Err errors ->
                                    Expect.equal True (List.member "3:na100pszczol:safe:range" errors)

                                Ok _ ->
                                    Expect.fail "expected range error"
                        , \_ ->
                            case Thresholds.validate osypTooHigh of
                                Err errors ->
                                    Expect.equal True (List.member "6:osyp:alarm:range" errors)

                                Ok _ ->
                                    Expect.fail "expected range error"
                        , \_ ->
                            case Thresholds.validate negative of
                                Err errors ->
                                    Expect.equal True (List.member "3:osyp:safe:negative" errors)

                                Ok _ ->
                                    Expect.fail "expected negative error"
                        ]
                        ()
            ]
        , describe "threshold curve"
            [ test "value before March is the March value" <|
                \_ ->
                    Expect.all
                        [ \_ -> Expect.equal 1 (Thresholds.valueAtDay "osyp" "safe" customThresholds (day 2026 1 1))
                        , \_ -> Expect.equal 1 (Thresholds.valueAtDay "osyp" "safe" customThresholds (day 2026 1 15))
                        , \_ -> Expect.equal 1 (Thresholds.valueAtDay "osyp" "safe" customThresholds (day 2026 2 28))
                        , \_ -> Expect.equal 1 (Thresholds.valueAtDay "osyp" "safe" customThresholds (day 2026 3 1))
                        ]
                        ()
            , test "value after November is the November value" <|
                \_ ->
                    Expect.all
                        [ \_ -> Expect.equal 1 (round (Thresholds.valueAtDay "osyp" "safe" customThresholds (day 2026 11 1) * 2))
                        , \_ -> Expect.equal 1 (round (Thresholds.valueAtDay "osyp" "safe" customThresholds (day 2026 12 31) * 2))
                        ]
                        ()
            , test "interpolates linearly between month anchors" <|
                \_ ->
                    let
                        thresholds =
                            { customThresholds
                                | osyp =
                                    { safe = [ 1, 1, 1, 2, 1, 2, 0.5, 0.5, 0.5 ]
                                    , alarm = customThresholds.osyp.alarm
                                    }
                            }
                    in
                    Expect.all
                        [ \_ -> Expect.equal 2 (round (Thresholds.valueAtDay "osyp" "safe" thresholds (day 2026 6 1)))
                        , \_ -> Expect.equal 3 (round (Thresholds.valueAtDay "osyp" "safe" thresholds (day 2026 6 16) * 2))
                        , \_ -> Expect.equal 1 (round (Thresholds.valueAtDay "osyp" "safe" thresholds (day 2026 7 1)))
                        ]
                        ()
            , test "jumps to the March value of the new year at the year boundary" <|
                \_ ->
                    Expect.all
                        [ \_ -> Expect.equal 1 (round (Thresholds.valueAtDay "osyp" "safe" customThresholds (day 2025 12 31) * 2))
                        , \_ -> Expect.equal 1 (round (Thresholds.valueAtDay "osyp" "safe" customThresholds (day 2026 1 1)))
                        ]
                        ()
            , test "anchors cover January to December of a year" <|
                \_ ->
                    let
                        anchors =
                            Thresholds.anchorsForYear "osyp" "safe" customThresholds 2026
                    in
                    Expect.all
                        [ \_ -> Expect.equal ( day 2026 1 1, 1 ) (List.head anchors |> Maybe.withDefault ( 0, 0 ))
                        , \_ -> Expect.equal ( day 2026 3 1, 1 ) (List.head (List.drop 1 anchors) |> Maybe.withDefault ( 0, 0 ))
                        , \_ -> Expect.equal ( day 2026 6 1, 2 ) (List.head (List.drop 4 anchors) |> Maybe.withDefault ( 0, 0 ))
                        , \_ -> Expect.equal ( day 2026 11 1, 0.5 ) (List.head (List.drop 9 anchors) |> Maybe.withDefault ( 0, 0 ))
                        , \_ -> Expect.equal ( day 2026 12 31, 0.5 ) (List.head (List.drop 10 anchors) |> Maybe.withDefault ( 0, 0 ))
                        , \_ -> Expect.equal 11 (List.length anchors)
                        ]
                        ()
            , test "curve is clipped to the visible range" <|
                \_ ->
                    let
                        points =
                            Thresholds.curvePoints "osyp" "safe" customThresholds (day 2026 5 15) (day 2026 7 15)

                        daysOnly =
                            List.map Tuple.first points
                    in
                    Expect.equal [ day 2026 5 15, day 2026 6 1, day 2026 7 1, day 2026 7 15 ] daysOnly
            , test "curve spans the year boundary with both December and January anchors" <|
                \_ ->
                    let
                        points =
                            Thresholds.curvePoints "osyp" "safe" customThresholds (day 2025 12 15) (day 2026 1 15)

                        daysOnly =
                            List.map Tuple.first points
                    in
                    Expect.equal [ day 2025 12 15, day 2025 12 31, day 2026 1 1, day 2026 1 15 ] daysOnly
            , test "max alarm in range includes the highest visible anchor" <|
                \_ ->
                    Expect.all
                        [ \_ -> Expect.equal 3 (Thresholds.maxAlarmInRange "osyp" customThresholds (day 2026 6 1) (day 2026 6 30))
                        , \_ -> Expect.equal 2 (Thresholds.maxAlarmInRange "osyp" customThresholds (day 2026 3 1) (day 2026 3 31))
                        ]
                        ()
            ]
        ]
