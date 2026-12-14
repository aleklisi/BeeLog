module UlikDetailTest exposing (suite)

import Expect
import Test exposing (..)
import Types.Core
import Types.Ulik exposing (UlikState(..), UlikWeselny)
import Types.Helpers exposing (applyUlikTransition, evaluateUlikDateTransitions, ulikStateFromString, ulikStateLabel, ulikStateShortLabel, ulikStateToString)
import Views.UlikDetail exposing (statusColors)


sampleUlik : String -> String -> String -> UlikWeselny
sampleUlik stateStr hatchDate matingDate =
    { id = "u1"
    , apiaryId = "a1"
    , name = "Ulik 1"
    , hiveType = "Apidea"
    , state = stateStr
    , hasQueen = True
    , queen = { breedLine = "Carnica", hasOpalit = True, color = "blue", number = "42" }
    , expectedHatchDate = hatchDate
    , expectedMatingDate = matingDate
    , queenIntroducedAt = Nothing
    , history = []
    , nfcLink = ""
    , order = 0
    }


suite : Test
suite =
    describe "mating hive states, colors, and automatic transitions"
        [ test "maps B to the timeline red" <|
            \_ ->
                Expect.equal ( "#e74c3c", "#ffffff" ) (statusColors Bezmatek)
        , test "maps M to the timeline light yellow with dark text" <|
            \_ ->
                Expect.equal ( "#f7dc6f", "#422006" ) (statusColors ZMatecznikiem)
        , test "maps N to the timeline dark yellow with dark text" <|
            \_ ->
                Expect.equal ( "#d4ac0d", "#422006" ) (statusColors MatkaWygryziona)
        , test "maps UNC to the timeline green" <|
            \_ ->
                Expect.equal ( "#27ae60", "#ffffff" ) (statusColors MatkaCzerwi)
        , test "maps PNU and PUNC to distinct high-contrast colors" <|
            \_ ->
                Expect.all
                    [ \_ -> Expect.equal ( "#f39c12", "#2c3e50" ) (statusColors PotentiallyUnmated)
                    , \_ -> Expect.equal ( "#16a085", "#ffffff" ) (statusColors PotentiallyMatedLaying)
                    ]
                    ()
        , test "round-trips PNU and PUNC strings, numeric codes, labels, and unknown fallback" <|
            \_ ->
                Expect.all
                    [ \_ -> Expect.equal "pnu" (ulikStateToString PotentiallyUnmated)
                    , \_ -> Expect.equal "punc" (ulikStateToString PotentiallyMatedLaying)
                    , \_ -> Expect.equal PotentiallyUnmated (ulikStateFromString "pnu")
                    , \_ -> Expect.equal PotentiallyUnmated (ulikStateFromString "5")
                    , \_ -> Expect.equal PotentiallyMatedLaying (ulikStateFromString "punc")
                    , \_ -> Expect.equal PotentiallyMatedLaying (ulikStateFromString "6")
                    , \_ -> Expect.equal Bezmatek (ulikStateFromString "unknown_state")
                    , \_ -> Expect.equal "(PNU)" (ulikStateShortLabel "pnu")
                    , \_ -> Expect.equal "(PUNC)" (ulikStateShortLabel "punc")
                    , \_ -> Expect.equal "(PNU) Potencjalnie nieunasienniona" (ulikStateLabel PotentiallyUnmated)
                    , \_ -> Expect.equal "(PUNC) Potencjalnie unasieniona czerwiąca" (ulikStateLabel PotentiallyMatedLaying)
                    ]
                    ()
        , test "automatic transition M -> PNU when hatching date reached and preserves queen/dates" <|
            \_ ->
                let
                    ( updated, changed ) =
                        evaluateUlikDateTransitions "2026-05-10" 20 (sampleUlik "z_matecznikiem" "2026-05-10" "2026-05-20")
                in
                Expect.all
                    [ \_ -> Expect.equal True changed
                    , \_ -> Expect.equal "pnu" updated.state
                    , \_ -> Expect.equal True updated.hasQueen
                    , \_ -> Expect.equal "Carnica" updated.queen.breedLine
                    , \_ -> Expect.equal "2026-05-10" updated.expectedHatchDate
                    , \_ -> Expect.equal "2026-05-20" updated.expectedMatingDate
                    , \_ -> Expect.equal [ "pnu" ] (List.map .state updated.history)
                    ]
                    ()
        , test "automatic transition chains M -> PNU -> PUNC when both dates are past" <|
            \_ ->
                let
                    ( updated, changed ) =
                        evaluateUlikDateTransitions "2026-05-25" 20 (sampleUlik "z_matecznikiem" "2026-05-10" "2026-05-20")
                in
                Expect.all
                    [ \_ -> Expect.equal True changed
                    , \_ -> Expect.equal "punc" updated.state
                    , \_ -> Expect.equal True updated.hasQueen
                    , \_ -> Expect.equal [ ( "pnu", "punc" ), ( "z_matecznikiem", "pnu" ) ] (List.map (\h -> ( h.prevState, h.state )) updated.history)
                    ]
                    ()
        , test "automatic transition N -> PUNC when mating date reached" <|
            \_ ->
                let
                    ( updated, changed ) =
                        evaluateUlikDateTransitions "2026-05-20" 20 (sampleUlik "matka_wygryziona" "2026-05-10" "2026-05-20")
                in
                Expect.all
                    [ \_ -> Expect.equal True changed
                    , \_ -> Expect.equal "punc" updated.state
                    , \_ -> Expect.equal [ "punc" ] (List.map .state updated.history)
                    ]
                    ()
        , test "automatic transition does not fire before expected dates" <|
            \_ ->
                let
                    ( updated, changed ) =
                        evaluateUlikDateTransitions "2026-05-09" 20 (sampleUlik "z_matecznikiem" "2026-05-10" "2026-05-20")
                in
                Expect.all
                    [ \_ -> Expect.equal False changed
                    , \_ -> Expect.equal "z_matecznikiem" updated.state
                    , \_ -> Expect.equal [] updated.history
                    ]
                    ()
        , test "applyUlikTransition resets queen only for Bezmatek/PustyUlik" <|
            \_ ->
                let
                    ( pnuUlik, _ ) =
                        applyUlikTransition "2026-05-10" 20 PotentiallyUnmated (sampleUlik "z_matecznikiem" "2026-05-10" "2026-05-20")

                    ( bUlik, _ ) =
                        applyUlikTransition "2026-05-11" 20 Bezmatek pnuUlik
                in
                Expect.all
                    [ \_ -> Expect.equal True pnuUlik.hasQueen
                    , \_ -> Expect.equal False bUlik.hasQueen
                    , \_ -> Expect.equal "" bUlik.expectedHatchDate
                    ]
                    ()
        ]
