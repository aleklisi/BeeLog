module TrutowskZapotrzebowanieTest exposing (suite)

import Expect
import Test exposing (..)
import Types.Core
import Types.Language exposing (Language(..))
import Types.Ulik exposing (UlikWeselny)
import Types.TrutowskZapotrzebowanie as TZ


makeUlik : String -> String -> String -> String -> String -> UlikWeselny
makeUlik id name state expectedHatchDate expectedMatingDate =
    { id = id
    , apiaryId = "apiary-1"
    , name = name
    , hiveType = "Mini plus"
    , hasQueen = state /= "bezmatek" && state /= "pusty_ulik"
    , queen = { hasOpalit = False, color = "", number = "", breedLine = "" }
    , state = state
    , expectedHatchDate = expectedHatchDate
    , expectedMatingDate = expectedMatingDate
    , queenIntroducedAt = Nothing
    , nfcLink = ""
    , order = 0
    , history = []
    , chambers = [], chambersCount = 1
    }


makeUlikWithLine : String -> String -> String -> String -> String -> String -> UlikWeselny
makeUlikWithLine id name state expectedHatchDate expectedMatingDate breedLine =
    { id = id
    , apiaryId = "apiary-1"
    , name = name
    , hiveType = "Mini plus"
    , hasQueen = state /= "bezmatek" && state /= "pusty_ulik"
    , queen = { hasOpalit = False, color = "", number = "", breedLine = breedLine }
    , state = state
    , expectedHatchDate = expectedHatchDate
    , expectedMatingDate = expectedMatingDate
    , queenIntroducedAt = Nothing
    , nfcLink = ""
    , order = 0
    , history = []
    , chambers = [], chambersCount = 1
    }


inputWith : Int -> TZ.SearchMode -> Bool -> Bool -> TZ.ZapotrzebowanieInput
inputWith liczbaMatek searchMode grupaPoTrutowiskach uwzglednijPunc =
    { liczbaMatek = liczbaMatek
    , searchMode = searchMode
    , grupaPoTrutowiskach = grupaPoTrutowiskach
    , uwzglednijPunc = uwzglednijPunc
    }


suite : Test
suite =
    describe "TrutowskZapotrzebowanie"
        [ describe "calculateDemand"
            [ test "szukajUliki mode returns all qualifying uliki" <|
                \_ ->
                    let
                        uliki =
                            [ makeUlik "u1" "Ulik 1" "bezmatek" "2026-11-01" ""
                            , makeUlik "u2" "Ulik 2" "z_matecznikiem" "2026-11-02" ""
                            , makeUlik "u3" "Ulik 3" "matka_czerwi" "2026-11-03" "2026-11-10"
                            ]

                        input =
                            inputWith 5 TZ.SzukajUlikiMateczniki False False

                        result =
                            TZ.calculateDemand input uliki
                    in
                    Expect.equal 2 (List.length (TZ.flat result))
            , test "szukajUliki mode excludes matka_czerwi state" <|
                \_ ->
                    let
                        uliki =
                            [ makeUlik "u1" "Ulik 1" "matka_czerwi" "2026-11-03" "2026-11-10"
                            ]

                        input =
                            inputWith 5 TZ.SzukajUlikiMateczniki False False

                        result =
                            TZ.calculateDemand input uliki
                    in
                    Expect.equal 0 (List.length (TZ.flat result))
            , test "szukajMatkiCzerwi mode returns only matka_czerwi uliki" <|
                \_ ->
                    let
                        uliki =
                            [ makeUlik "u1" "Ulik 1" "matka_czerwi" "2026-11-03" "2026-11-10"
                            , makeUlik "u2" "Ulik 2" "bezmatek" "2026-11-01" ""
                            ]

                        input =
                            inputWith 5 TZ.SzukajMatkiCzerwi False False

                        result =
                            TZ.calculateDemand input uliki
                    in
                    Expect.equal 1 (List.length (TZ.flat result))
            , test "szukajMatkiCzerwi mode with uwzglednijPunc includes punc and excludes pusty_ulik" <|
                \_ ->
                    let
                        uliki =
                            [ makeUlik "u1" "Ulik 1" "matka_czerwi" "2026-11-03" "2026-11-10"
                            , makeUlik "u2" "Ulik 2" "punc" "2026-11-04" ""
                            , makeUlik "u3" "Ulik 3" "pusty_ulik" "" ""
                            ]

                        input =
                            inputWith 5 TZ.SzukajMatkiCzerwi False True

                        result =
                            TZ.calculateDemand input uliki
                    in
                    Expect.equal [ "u1", "u2" ] (List.map (.ulik >> .id) (TZ.flat result))
            , test "returns qualifying uliki across different breed lines and preserves breedLine" <|
                \_ ->
                    let
                        uliki =
                            [ makeUlikWithLine "u1" "Ulik 1" "matka_czerwi" "2026-11-01" "" "car. Galicja"
                            , makeUlikWithLine "u2" "Ulik 2" "matka_czerwi" "2026-11-02" "" "buckfast"
                            ]

                        input =
                            inputWith 5 TZ.SzukajMatkiCzerwi False False

                        result =
                            TZ.calculateDemand input uliki
                    in
                    Expect.equal [ "car. Galicja", "buckfast" ] (List.map (.ulik >> .queen >> .breedLine) (TZ.flat result))
            , test "empty uliki list returns empty result" <|
                \_ ->
                    let
                        input =
                            inputWith 5 TZ.SzukajUlikiMateczniki False False

                        result =
                            TZ.calculateDemand input []
                    in
                    Expect.equal 0 (List.length (TZ.flat result))
            , test "all filtered out returns empty result" <|
                \_ ->
                    let
                        uliki =
                            [ makeUlik "u1" "Ulik 1" "matka_czerwi" "2026-11-03" "2026-11-10"
                            ]

                        input =
                            inputWith 5 TZ.SzukajUlikiMateczniki False False

                        result =
                            TZ.calculateDemand input uliki
                    in
                    Expect.equal 0 (List.length (TZ.flat result))
            , test "grouping returns grouped result with totals" <|
                \_ ->
                    let
                        uliki =
                            [ makeUlik "u1" "Ulik 1" "bezmatek" "2026-11-01" ""
                            , makeUlik "u2" "Ulik 2" "bezmatek" "2026-11-02" ""
                            ]

                        input =
                            inputWith 5 TZ.SzukajUlikiMateczniki True False

                        result =
                            TZ.calculateDemand input uliki
                    in
                    case TZ.grouped result of
                        Just groups ->
                            let
                                firstTotal =
                                    case List.head groups of
                                        Just g -> g.total
                                        Nothing -> -1
                            in
                            Expect.all
                                [ \_ -> Expect.equal 1 (List.length groups)
                                , \_ -> Expect.equal 2 firstTotal
                                ]
                                groups

                        Nothing ->
                            Expect.fail "Expected grouped result"
            , test "grouping disabled returns Nothing grouped" <|
                \_ ->
                    let
                        uliki =
                            [ makeUlik "u1" "Ulik 1" "bezmatek" "2026-11-01" ""
                            ]

                        input =
                            inputWith 5 TZ.SzukajUlikiMateczniki False False

                        result =
                            TZ.calculateDemand input uliki
                    in
                    Expect.equal Nothing (TZ.grouped result)
            ]

        , describe "sortUlikiByEmergenceDate"
            [ test "sorts uliki by expectedHatchDate ascending" <|
                \_ ->
                    let
                        uliki =
                            [ makeUlik "u3" "Ulik 3" "bezmatek" "2026-11-10" ""
                            , makeUlik "u1" "Ulik 1" "bezmatek" "2026-11-01" ""
                            , makeUlik "u2" "Ulik 2" "bezmatek" "2026-11-05" ""
                            ]

                        sorted =
                            TZ.sortUlikiByEmergenceDate uliki
                    in
                    Expect.equal [ "u1", "u2", "u3" ] (List.map .id sorted)
            , test "places uliki without emergence date at the end" <|
                \_ ->
                    let
                        uliki =
                            [ makeUlik "u1" "Ulik 1" "bezmatek" "2026-11-01" ""
                            , makeUlik "u2" "Ulik 2" "bezmatek" "" ""
                            , makeUlik "u3" "Ulik 3" "bezmatek" "2026-11-05" ""
                            ]

                        sorted =
                            TZ.sortUlikiByEmergenceDate uliki
                    in
                    Expect.equal [ "u1", "u3", "u2" ] (List.map .id sorted)
            , test "stable sort by id for same emergence date" <|
                \_ ->
                    let
                        uliki =
                            [ makeUlik "u2" "Ulik 2" "bezmatek" "2026-11-05" ""
                            , makeUlik "u1" "Ulik 1" "bezmatek" "2026-11-05" ""
                            , makeUlik "u3" "Ulik 3" "bezmatek" "2026-11-05" ""
                            ]

                        sorted =
                            TZ.sortUlikiByEmergenceDate uliki
                    in
                    Expect.equal [ "u1", "u2", "u3" ] (List.map .id sorted)
            , test "handles empty list" <|
                \_ ->
                    Expect.equal [] (TZ.sortUlikiByEmergenceDate [])
            ]

        , describe "searchMode conversions"
            [ test "searchModeToString round-trips known modes" <|
                \_ ->
                    Expect.equal
                        [ TZ.SzukajUlikiMateczniki, TZ.SzukajMatkiCzerwi ]
                        (List.filterMap
                            (TZ.searchModeToString >> TZ.searchModeFromString)
                            [ TZ.SzukajUlikiMateczniki, TZ.SzukajMatkiCzerwi ]
                        )
            , test "searchModeFromString rejects empty value" <|
                \_ ->
                    Expect.equal Nothing (TZ.searchModeFromString "")
            , test "grouping uses per-ulik match reason" <|
                \_ ->
                    let
                        uliki =
                            [ makeUlik "u1" "Ulik 1" "bezmatek" "2026-11-01" "" ]

                        input =
                            inputWith 1 TZ.SzukajUlikiMateczniki True False

                        result =
                            TZ.calculateDemand input uliki
                    in
                    case TZ.grouped result of
                        Just groups ->
                            groups
                                |> List.concatMap .entries
                                |> List.map .matchReason
                                |> Expect.equal [ "Brak matki – gotowy na poddanie matecznika lub matki nieunasiennionej" ]

                        Nothing ->
                            Expect.fail "Expected grouped result"
            , test "calculateDemand sorts qualifying uliki by emergence date" <|
                \_ ->
                    let
                        uliki =
                            [ makeUlik "u3" "Ulik 3" "bezmatek" "2026-11-10" ""
                            , makeUlik "u1" "Ulik 1" "bezmatek" "2026-11-01" ""
                            , makeUlik "u2" "Ulik 2" "bezmatek" "2026-11-05" ""
                            ]

                        input =
                            inputWith 3 TZ.SzukajUlikiMateczniki False False

                        result =
                            TZ.calculateDemand input uliki
                    in
                    Expect.equal [ "u1", "u2", "u3" ] (List.map (.ulik >> .id) (TZ.flat result))
            ]

        , describe "defaultInput"
            [ test "defaultInput has sensible defaults" <|
                \_ ->
                    Expect.all
                        [ \_ -> Expect.equal 0 TZ.defaultInput.liczbaMatek
                        , \_ -> Expect.equal False TZ.defaultInput.grupaPoTrutowiskach
                        , \_ -> Expect.equal False TZ.defaultInput.uwzglednijPunc
                        ]
                        ()
            ]
        ]
