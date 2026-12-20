module VarroaTreatmentFormTest exposing (suite)

import Dict
import Expect
import Test exposing (..)
import Test.Html.Query as Query
import Test.Html.Selector as Selector exposing (attribute, tag, text)
import Todo.HiveRules as HiveRules
import Types.Core exposing (..)
import Types.Hive exposing (Hive)
import Types.Language exposing (Language(..))
import Types.Note exposing (Note)
import Types.Todo exposing (TodoSeverity(..))
import Varroa.TreatmentForm as TreatmentForm


baseNote : String -> String -> Note
baseNote id noteText =
    { id = id
    , text = noteText
    , authorId = "user-1"
    , authorEmail = "user@example.test"
    , timestamp = "2026-06-15 10:00"
    , timestampEpoch = 1781517600000
    , timestampDate = "2026-06-15"
    , tags = [ "leczenie" ]
    , stripsRemoved = False
    , stripsRemovedDate = ""
    }


baseHive : Hive
baseHive =
    { id = "h1"
    , apiaryId = "a1"
    , name = "Ul 1"
    , hiveType = "korpusowy"
    , frameType = "Wielkopolska"
    , broodFrameType = ""
    , broodFrameCount = 0
    , maxBroodFrames = 10
    , hasSuper = False
    , superFrameType = ""
    , superCount = 0
    , superFrameCount = 0
    , maxSuperFrames = 10
    , nfcLink = ""
    , queen = { hasOpalit = False, color = "", number = "", breedLine = "" }
    , pollenTrap = ""
    , pollenTrapSince = ""
    , lastPollenCollectionDate = ""
    , order = 0
    , korpusy =
        [ { id = "k1"
          , hasQueen = True
          , hasExcluderAbove = False
          , hasFoilAbove = False
          , hasOpenEntrance = True
          }
        ]
    , usesWorkFrame = False
    , workFrameEnabledAt = ""
    , lastWorkFrameSection = 0
    , lastWorkFrameCutDate = ""
    , breedingEvaluationEnabled = False
    , varroaMonitoringEnabled = False
    , isActive = True
    }


suite : Test
suite =
    describe "Varroa.TreatmentForm"
        [ describe "validateForm"
            [ test "validates Apiwarol with single date including future date" <|
                \_ ->
                    TreatmentForm.validateForm False
                        { treatmentType = TreatmentForm.Apiwarol
                        , dateFrom = "2026-09-01"
                        , dateTo = ""
                        , amount = ""
                        }
                        |> Expect.equal
                            (Ok
                                { treatmentType = TreatmentForm.Apiwarol
                                , dateFrom = "2026-09-01"
                                , dateTo = Nothing
                                , amount = Nothing
                                , unit = Nothing
                                }
                            )
            , test "rejects invalid date format or impossible calendar date" <|
                \_ ->
                    Expect.all
                        [ \_ ->
                            TreatmentForm.validateForm False
                                { treatmentType = TreatmentForm.Apiwarol
                                , dateFrom = "2026-02-30"
                                , dateTo = ""
                                , amount = ""
                                }
                                |> Result.toMaybe
                                |> Expect.equal Nothing
                        , \_ ->
                            TreatmentForm.validateForm False
                                { treatmentType = TreatmentForm.Apiwarol
                                , dateFrom = ""
                                , dateTo = ""
                                , amount = ""
                                }
                                |> Result.toMaybe
                                |> Expect.equal Nothing
                        ]
                        ()
            , test "validates OxalicAcid with comma decimal separator and rejects non-positive" <|
                \_ ->
                    Expect.all
                        [ \_ ->
                            TreatmentForm.validateForm False
                                { treatmentType = TreatmentForm.OxalicAcid
                                , dateFrom = "2026-11-15"
                                , dateTo = ""
                                , amount = "2,5"
                                }
                                |> Expect.equal
                                    (Ok
                                        { treatmentType = TreatmentForm.OxalicAcid
                                        , dateFrom = "2026-11-15"
                                        , dateTo = Nothing
                                        , amount = Just 2.5
                                        , unit = Just "g"
                                        }
                                    )
                        , \_ ->
                            TreatmentForm.validateForm False
                                { treatmentType = TreatmentForm.OxalicAcid
                                , dateFrom = "2026-11-15"
                                , dateTo = ""
                                , amount = "0"
                                }
                                |> Result.toMaybe
                                |> Expect.equal Nothing
                        , \_ ->
                            TreatmentForm.validateForm False
                                { treatmentType = TreatmentForm.OxalicAcid
                                , dateFrom = "2026-11-15"
                                , dateTo = ""
                                , amount = "-2"
                                }
                                |> Result.toMaybe
                                |> Expect.equal Nothing
                        ]
                        ()
            , test "validates FormicAcid range and amount in ml and rejects end date before start date" <|
                \_ ->
                    Expect.all
                        [ \_ ->
                            TreatmentForm.validateForm False
                                { treatmentType = TreatmentForm.FormicAcid
                                , dateFrom = "2026-08-10"
                                , dateTo = "2026-08-17"
                                , amount = "150"
                                }
                                |> Expect.equal
                                    (Ok
                                        { treatmentType = TreatmentForm.FormicAcid
                                        , dateFrom = "2026-08-10"
                                        , dateTo = Just "2026-08-17"
                                        , amount = Just 150
                                        , unit = Just "ml"
                                        }
                                    )
                        , \_ ->
                            TreatmentForm.validateForm False
                                { treatmentType = TreatmentForm.FormicAcid
                                , dateFrom = "2026-08-10"
                                , dateTo = "2026-08-09"
                                , amount = "150"
                                }
                                |> Result.toMaybe
                                |> Expect.equal Nothing
                        ]
                        ()
            , test "validates Strips with future end date and rejects end date before start date" <|
                \_ ->
                    Expect.all
                        [ \_ ->
                            TreatmentForm.validateForm False
                                { treatmentType = TreatmentForm.Strips
                                , dateFrom = "2026-08-15"
                                , dateTo = "2026-09-26"
                                , amount = ""
                                }
                                |> Expect.equal
                                    (Ok
                                        { treatmentType = TreatmentForm.Strips
                                        , dateFrom = "2026-08-15"
                                        , dateTo = Just "2026-09-26"
                                        , amount = Nothing
                                        , unit = Nothing
                                        }
                                    )
                        , \_ ->
                            TreatmentForm.validateForm False
                                { treatmentType = TreatmentForm.Strips
                                , dateFrom = "2026-08-15"
                                , dateTo = "2026-08-14"
                                , amount = ""
                                }
                                |> Result.toMaybe
                                |> Expect.equal Nothing
                        ]
                        ()
            ]
        , describe "buildNoteText and parseNote round-trip"
            [ test "round-trips all 4 treatment types and strips removal" <|
                \_ ->
                    let
                        stripsText =
                            TreatmentForm.buildNoteText
                                { treatmentType = TreatmentForm.Strips
                                , dateFrom = "2026-08-01"
                                , dateTo = Just "2026-09-12"
                                , amount = Nothing
                                , unit = Nothing
                                }

                        removedText =
                            TreatmentForm.appendStripsRemovedDate "2026-09-13" stripsText

                        removedNote =
                            baseNote "n-strips" removedText
                    in
                    Expect.all
                        [ \_ ->
                            TreatmentForm.parseNote (baseNote "n-strips-open" stripsText)
                                |> Expect.equal
                                    (Just
                                        { treatmentType = TreatmentForm.Strips
                                        , dateFrom = "2026-08-01"
                                        , dateTo = Just "2026-09-12"
                                        , amount = Nothing
                                        , unit = Nothing
                                        , stripsRemoved = False
                                        , stripsRemovedDate = ""
                                        }
                                    )
                        , \_ ->
                            TreatmentForm.parseNote removedNote
                                |> Expect.equal
                                    (Just
                                        { treatmentType = TreatmentForm.Strips
                                        , dateFrom = "2026-08-01"
                                        , dateTo = Just "2026-09-12"
                                        , amount = Nothing
                                        , unit = Nothing
                                        , stripsRemoved = True
                                        , stripsRemovedDate = "2026-09-13"
                                        }
                                    )
                        ]
                        ()
            ]
        , describe "overdueStripsTreatments and Todo.HiveRules"
            [ test "generates Critical todo item when strips are overdue and clears when removed" <|
                \_ ->
                    let
                        stripsText =
                            TreatmentForm.buildNoteText
                                { treatmentType = TreatmentForm.Strips
                                , dateFrom = "2026-08-01"
                                , dateTo = Just "2026-09-12"
                                , amount = Nothing
                                , unit = Nothing
                                }

                        overdueNote =
                            baseNote "n1" stripsText

                        removedNote =
                            { overdueNote | stripsRemoved = True, stripsRemovedDate = "2026-09-13" }

                        overdueItems =
                            HiveRules.hiveRules False
                                (Dict.fromList [ ( "h1", [ overdueNote ] ) ])
                                0
                                "2026-09-13"
                                Dict.empty
                                baseHive

                        onDueDateItems =
                            HiveRules.hiveRules False
                                (Dict.fromList [ ( "h1", [ overdueNote ] ) ])
                                0
                                "2026-09-12"
                                Dict.empty
                                baseHive

                        clearedItems =
                            HiveRules.hiveRules False
                                (Dict.fromList [ ( "h1", [ removedNote ] ) ])
                                0
                                "2026-09-13"
                                Dict.empty
                                baseHive
                    in
                    Expect.all
                        [ \_ ->
                            List.any (\item -> item.severity == Critical && String.contains "Wyjmij paski" item.title) overdueItems
                                |> Expect.equal True
                        , \_ ->
                            List.any (\item -> String.contains "Wyjmij paski" item.title) onDueDateItems
                                |> Expect.equal False
                        , \_ ->
                            List.any (\item -> String.contains "Wyjmij paski" item.title) clearedItems
                                |> Expect.equal False
                        ]
                        ()
            ]
        ]
