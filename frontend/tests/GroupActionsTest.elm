module GroupActionsTest exposing (suite)

import Expect
import Feeding.Record as Feeding
import Pollen.Collection as Pollen
import Test exposing (..)
import Types.Core exposing (HiveAction(..))
import Types.Language exposing (Language(..))
import Update.GroupActions exposing (validatePerHiveValue)
import Update.HiveActions as HiveActions
import Varroa.TreatmentForm as Treatment


suite : Test
suite =
    describe "group action records"
        [ describe "per-hive values"
            [ test "pollen accepts positive decimal grams and rejects empty, zero, and negative values" <|
                \_ ->
                    Expect.all
                        [ \_ -> Expect.equal True (validatePerHiveValue "pollen" "120")
                        , \_ -> Expect.equal True (validatePerHiveValue "pollen" "85,5")
                        , \_ -> Expect.equal False (validatePerHiveValue "pollen" "")
                        , \_ -> Expect.equal False (validatePerHiveValue "pollen" "0")
                        , \_ -> Expect.equal False (validatePerHiveValue "pollen" "-1")
                        ]
                        ()
            , test "frame counts must be positive whole numbers" <|
                \_ ->
                    Expect.all
                        [ \_ -> Expect.equal True (validatePerHiveValue "split" "3")
                        , \_ -> Expect.equal True (validatePerHiveValue "harvest" "7")
                        , \_ -> Expect.equal False (validatePerHiveValue "split" "2.5")
                        , \_ -> Expect.equal False (validatePerHiveValue "harvest" "0")
                        ]
                        ()
            ]
        , describe "existing note formats used by group saves"
            [ test "feeding keeps the structured marker, season, amount, and unit" <|
                \_ ->
                    Feeding.formatFeedingNote
                        { date = "2026-09-10", feedType = "Inwert", amount = 5, unit = "l", season = Feeding.feedingSeasonForDate "2026-09-10", note = "" }
                        |> Expect.all
                            [ String.contains "[BeeLog karmienie v1]" >> Expect.equal True
                            , String.contains "[SEZON] 2026" >> Expect.equal True
                            , String.contains "[ILOSC] 5" >> Expect.equal True
                            , String.contains "[JEDNOSTKA] l" >> Expect.equal True
                            ]
            , test "pollen keeps its marker and the individual grams" <|
                \_ ->
                    Pollen.buildNoteText { date = "2026-09-10", grams = 120, authorEmail = "beekeeper@example.test" }
                        |> Expect.all
                            [ String.contains "[BeeLog pylek v1]" >> Expect.equal True
                            , String.contains "120 g" >> Expect.equal True
                            ]
            , test "treatment validation blocks a reversed date range and formats a valid treatment" <|
                \_ ->
                    let
                        invalid =
                            Treatment.validateForm False { treatmentType = Treatment.FormicAcid, dateFrom = "2026-09-10", dateTo = "2026-09-09", amount = "10" }

                        valid =
                            Treatment.validateForm False { treatmentType = Treatment.OxalicAcid, dateFrom = "2026-09-10", dateTo = "", amount = "2" }

                        formatted =
                            valid |> Result.map Treatment.buildNoteText |> Result.withDefault ""
                    in
                    Expect.all
                        [ \_ -> Expect.equal False (Result.toMaybe invalid /= Nothing)
                        , \_ -> Expect.equal True (String.contains "[BeeLog leczenie v1]" formatted)
                        , \_ -> Expect.equal True (String.contains "[ILOSC] 2 g" formatted)
                        ]
                        ()
            , test "hive actions preserve action labels and individual frame counts" <|
                \_ ->
                    let
                        split = HiveActions.buildNoteText PL "2026-09-10" OdkladBezMatki (Just 3) "beekeeper@example.test"
                        package = HiveActions.buildNoteText EN "2026-09-10" Zsyaniec Nothing "beekeeper@example.test"
                        cut = HiveActions.buildNoteText EN "2026-09-10" ScinanieMatecznikow Nothing "beekeeper@example.test"
                        harvest = HiveActions.buildNoteText EN "2026-09-10" Miodobranie (Just 7) "beekeeper@example.test"
                    in
                    Expect.all
                        [ \_ -> Expect.equal True (String.contains "[BeeLog akcja ula]" split)
                        , \_ -> Expect.equal True (String.contains "[RAMEK] 3" split)
                        , \_ -> Expect.equal True (String.contains "Package bees" package)
                        , \_ -> Expect.equal True (String.contains "Queen cell cutting" cut)
                        , \_ -> Expect.equal True (String.contains "[RAMEK] 7" harvest)
                        ]
                        ()
            ]
        ]
