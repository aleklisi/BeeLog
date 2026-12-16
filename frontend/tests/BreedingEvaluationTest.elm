module BreedingEvaluationTest exposing (suite)

import Dict exposing (Dict)
import Expect
import Hive.BreedingEvaluation as Breeding exposing (BreedingReview)
import Test exposing (Test, describe, test)
import Types.Core exposing (BreedingExportGroup, BreedingHoneyFlow)
import Types.Note exposing (Note)


note : String -> String -> String -> Note
note id text timestampDate =
    { id = id
    , text = text
    , authorId = "user-1"
    , authorEmail = "user@example.pl"
    , timestamp = ""
    , timestampEpoch = 0
    , timestampDate = timestampDate
    , tags = []
    , stripsRemoved = False
    , stripsRemovedDate = ""
    }


flows12or8 : List BreedingHoneyFlow
flows12or8 =
    [ { name = "rzepak", kg = "12" }, { name = "akacja", kg = "8" } ]


fullForm : Dict String String
fullForm =
    Dict.fromList
        [ ( "DATA", "2026-03-10" )
        , ( "OCENA", "4" )
        , ( "REKOMENDACJA", "Zostawić matkę" )
        , ( "Q1", "6" )
        , ( "Q3", "5" )
        , ( "Q7", "Nie" )
        , ( "Q20", "Brak" )
        , ( "Q21a", "2,5" )
        , ( "Q21b", "Test alkoholem" )
        , ( "Q22", "90" )
        , ( "UWAGI", "Rodzina spokojna." )
        ]


suite : Test
suite =
    describe "BreedingEvaluation"
        [ describe "format and parse round trip"
            [ test "formats the version-1 note with honey flow and total" <|
                \_ ->
                    let
                        text =
                            Breeding.formatNote False fullForm flows12or8
                    in
                    Expect.all
                        [ \t -> Expect.equal True (String.startsWith "[BeeLog ocena hodowlana v1]\n" t)
                        , \t -> Expect.equal True (String.contains "[DATA] Data przeglądu: 2026-03-10" t)
                        , \t -> Expect.equal True (String.contains "[Q1] Ile ramek czerwiu krytego znajduje się w gnieździe?: 6" t)
                        , \t -> Expect.equal True (String.contains "[Q17]" t)
                        , \t -> Expect.equal True (String.contains "rzepak: 12 kg; akacja: 8 kg" t)
                        , \t -> Expect.equal True (String.contains "[Q17T]" t)
                        , \t -> Expect.equal True (String.contains "Łączna masa miodu (kg): 20" t)
                        , \t -> Expect.equal True (String.contains "[Q21a]" t)
                        , \t -> Expect.equal True (String.contains ": 2.5" t)
                        , \t -> Expect.equal True (String.contains "[UWAGI] Uwagi: Rodzina spokojna." t)
                        ]
                        text
            , test "parses the formatted note back to the same answers" <|
                \_ ->
                    let
                        text =
                            Breeding.formatNote False fullForm flows12or8

                        parsed =
                            Breeding.parseNote (note "n1" text "2026-03-11")
                    in
                    case parsed of
                        Just review ->
                            Expect.all
                                [ \r -> Expect.equal (Just "6") (Dict.get "Q1" r.values)
                                , \r -> Expect.equal (Just "rzepak: 12 kg; akacja: 8 kg") (Dict.get "Q17" r.values)
                                , \r -> Expect.equal (Just "20") (Dict.get "Q17T" r.values)
                                , \r -> Expect.equal (Just "2026-03-10") (Dict.get "DATA" r.values)
                                , \r -> Expect.equal (Just "Brak") (Dict.get "Q20" r.values)
                                , \r -> Expect.equal "2026-03-10" (Breeding.effectiveDate r)
                                ]
                                review

                        Nothing ->
                            Expect.fail "Expected a parsed review"
            , test "uses English section and field labels when requested" <|
                \_ ->
                    let
                        text =
                            Breeding.formatNote True fullForm []
                    in
                    Expect.all
                        [ \t -> Expect.equal True (String.contains "[DATA] Review date: 2026-03-10" t)
                        , \t -> Expect.equal True (String.contains "[Q1] How many frames of sealed brood are in the nest?: 6" t)
                        , \t -> Expect.equal True (String.contains "Brood and colony development dynamics" t)
                        ]
                        text
            , test "ignores ordinary notes without the marker" <|
                \_ ->
                    Expect.equal Nothing (Breeding.parseNote (note "n2" "Zwykła notatka" "2026-03-11"))
            , test "falls back to the saved date when the review date is invalid" <|
                \_ ->
                    let
                        text =
                            "[BeeLog ocena hodowlana v1]\n[DATA] Data przeglądu: nie-data\n[Q1] Ile ramek?: 3"

                        parsed =
                            Breeding.parseNote (note "n3" text "2026-03-11")
                    in
                    case parsed of
                        Just review ->
                            Expect.equal "2026-03-11" (Breeding.effectiveDate review)

                        Nothing ->
                            Expect.fail "Expected a parsed review"
            , test "multi-line notes survive parsing" <|
                \_ ->
                    let
                        form =
                            Dict.insert "UWAGI" "Linia pierwsza\nLinia druga" fullForm

                        text =
                            Breeding.formatNote False form []

                        parsed =
                            Breeding.parseNote (note "n4" text "2026-03-11")
                    in
                    case parsed of
                        Just review ->
                            Expect.equal (Just "Linia pierwsza\nLinia druga") (Dict.get "UWAGI" review.values)

                        Nothing ->
                            Expect.fail "Expected a parsed review"
            ]
        , describe "validation"
            [ test "accepts a complete valid form" <|
                \_ ->
                    Expect.equal Dict.empty (Breeding.validateForm "2026-03-15" fullForm flows12or8)
            , test "requires the review date" <|
                \_ ->
                    let
                        errors =
                            Breeding.validateForm "2026-03-15" (Dict.remove "DATA" fullForm) []
                    in
                    Expect.equal (Just "Data przeglądu jest wymagana.") (Dict.get "DATA" errors)
            , test "rejects a future review date" <|
                \_ ->
                    let
                        form =
                            Dict.insert "DATA" "2026-03-20" fullForm

                        errors =
                            Breeding.validateForm "2026-03-15" form []
                    in
                    Expect.equal (Just "Data przeglądu nie może być w przyszłości.") (Dict.get "DATA" errors)
            , test "rejects a negative frame count" <|
                \_ ->
                    let
                        form =
                            Dict.insert "Q1" "-1" fullForm

                        errors =
                            Breeding.validateForm "2026-03-15" form []
                    in
                    Expect.equal (Just "Podaj liczbę całkowitą nieujemną.") (Dict.get "Q1" errors)
            , test "rejects an out-of-range Q22 percentage" <|
                \_ ->
                    let
                        form =
                            Dict.insert "Q22" "101" fullForm

                        errors =
                            Breeding.validateForm "2026-03-15" form []
                    in
                    Expect.equal (Just "Podaj liczbę od 0 do 100.") (Dict.get "Q22" errors)
            , test "rejects an out-of-range score" <|
                \_ ->
                    let
                        form =
                            Dict.insert "OCENA" "11" fullForm

                        errors =
                            Breeding.validateForm "2026-03-15" form []
                    in
                    Expect.equal (Just "Podaj wartość od 1 do 10.") (Dict.get "OCENA" errors)
            , test "requires both Q21 result and method" <|
                \_ ->
                    let
                        form =
                            Dict.remove "Q21b" fullForm

                        errors =
                            Breeding.validateForm "2026-03-15" form []
                    in
                    Expect.equal (Just "Podaj wynik i metodę pomiaru Varroa.") (Dict.get "Q21b" errors)
            , test "rejects an incomplete honey row" <|
                \_ ->
                    let
                        errors =
                            Breeding.validateForm "2026-03-15" fullForm [ { name = "", kg = "5" } ]
                    in
                    Expect.equal (Just "Podaj nazwę pożytku i masę w kg dla każdego wiersza.") (Dict.get "Q17" errors)
            , test "rejects Brak combined with disease symptoms" <|
                \_ ->
                    let
                        form =
                            Dict.insert "Q20" "Brak, Nosemoza" fullForm

                        errors =
                            Breeding.validateForm "2026-03-15" form []
                    in
                    Expect.equal (Just "Wybierz „Brak” albo objawy chorób, nie oba.") (Dict.get "Q20" errors)
            ]
        , describe "disease selection"
            [ test "Brak replaces other symptoms" <|
                \_ ->
                    Expect.equal [ "Brak" ] (Breeding.setDiseaseSelection [ "Nosemoza" ] "Brak" True)
            , test "a symptom replaces Brak" <|
                \_ ->
                    Expect.equal [ "Inne" ] (Breeding.setDiseaseSelection [ "Brak" ] "Inne" True)
            , test "unchecking removes only that symptom" <|
                \_ ->
                    Expect.equal [ "Nosemoza" ] (Breeding.setDiseaseSelection [ "Nosemoza", "Inne" ] "Inne" False)
            ]
        , describe "catalog"
            [ test "has paired sub-questions and five sections" <|
                \_ ->
                    let
                        keys =
                            List.map .key Breeding.questions
                    in
                    Expect.all
                        [ \_ -> Expect.equal 27 (List.length keys)
                        , \_ -> Expect.equal True (List.member "Q9a" keys)
                        , \_ -> Expect.equal True (List.member "Q9b" keys)
                        , \_ -> Expect.equal True (List.member "Q16a" keys)
                        , \_ -> Expect.equal True (List.member "Q19b" keys)
                        , \_ -> Expect.equal True (List.member "Q21a" keys)
                        , \_ -> Expect.equal 5 (List.length Breeding.sections)
                        ]
                        ()
            ]
        , describe "dates"
            [ test "validates calendar dates including leap years" <|
                \_ ->
                    Expect.all
                        [ \_ -> Expect.equal True (Breeding.isValidDate "2024-02-29")
                        , \_ -> Expect.equal False (Breeding.isValidDate "2026-02-29")
                        , \_ -> Expect.equal False (Breeding.isValidDate "2026-13-01")
                        , \_ -> Expect.equal False (Breeding.isValidDate "2026-3-1")
                        , \_ -> Expect.equal False (Breeding.isValidDate "")
                        ]
                        ()
            , test "validates export ranges" <|
                \_ ->
                    Expect.all
                        [ \_ -> Expect.equal (Ok ()) (Breeding.validateRange "2026-01-01" "2026-03-10")
                        , \_ -> Expect.equal (Err "Data „Do” nie może być wcześniejsza niż „Od”.") (Breeding.validateRange "2026-03-10" "2026-03-01")
                        , \_ -> Expect.equal (Err "Podaj prawidłowe daty zakresu (RRRR-MM-DD).") (Breeding.validateRange "" "2026-03-01")
                        ]
                        ()
            , test "builds the default range from January 1st to today" <|
                \_ ->
                    Expect.equal ( "2026-01-01", "2026-03-15" ) (Breeding.defaultRange "2026-03-15")
            ]
        , describe "CSV export"
            [ test "filters by effective date, ignores ordinary notes and sorts" <|
                \_ ->
                    let
                        reviewed =
                            note "n1" (Breeding.formatNote False fullForm flows12or8) "2026-03-11"

                        ordinary =
                            note "n2" "Zwykła notatka" "2026-03-10"

                        outOfRangeForm =
                            Dict.insert "DATA" "2025-12-31" fullForm

                        outOfRange =
                            note "n3" (Breeding.formatNote False outOfRangeForm []) "2025-12-31"

                        groups : List BreedingExportGroup
                        groups =
                            [ { apiaryId = "apiary-1"
                              , apiaryName = "Pasieka A"
                              , hiveId = "hive-1"
                              , hiveName = "Ul 1"
                              , notes = [ outOfRange, ordinary, reviewed ]
                              }
                            ]

                        entries =
                            Breeding.exportRows "2026-01-01" "2026-03-31" groups

                        csv =
                            Breeding.buildCsv False entries
                    in
                    Expect.all
                        [ \_ -> Expect.equal 1 (List.length entries)
                        , \_ -> Expect.equal True (String.startsWith "\u{FEFF}" csv)
                        , \_ -> Expect.equal True (String.contains "Data przeglądu" csv)
                        , \_ -> Expect.equal True (String.contains "2026-03-10;2026-03-11;apiary-1;Pasieka A;hive-1;Ul 1;n1" csv)
                        , \_ -> Expect.equal True (String.contains "rzepak: 12 kg; akacja: 8 kg" csv)
                        , \_ -> Expect.equal True (String.contains ";20;" csv)
                        ]
                        ()
            , test "uses English headers in English mode" <|
                \_ ->
                    let
                        reviewed =
                            note "n1" (Breeding.formatNote True fullForm []) "2026-03-11"

                        groups : List BreedingExportGroup
                        groups =
                            [ { apiaryId = "apiary-1"
                              , apiaryName = "Apiary A"
                              , hiveId = "hive-1"
                              , hiveName = "Hive 1"
                              , notes = [ reviewed ]
                              }
                            ]

                        csv =
                            Breeding.buildCsv True (Breeding.exportRows "2026-01-01" "2026-03-31" groups)
                    in
                    Expect.all
                        [ \_ -> Expect.equal True (String.contains "Review date" csv)
                        , \_ -> Expect.equal True (String.contains "Overall score" csv)
                        ]
                        ()
            , test "builds safe file names" <|
                \_ ->
                    Expect.all
                        [ \_ -> Expect.equal "beelog-ocena-hodowlana-hive1-2026-01-01-2026-03-10.csv" (Breeding.fileNameForHive "hive/1" "2026-01-01" "2026-03-10")
                        , \_ -> Expect.equal "beelog-ocena-hodowlana-wszystkie-ule-2026-01-01-2026-03-10.csv" (Breeding.fileNameForAll "2026-01-01" "2026-03-10")
                        ]
                        ()
            ]
        ]
