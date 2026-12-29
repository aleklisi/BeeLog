module UlikDetailTest exposing (suite)

import ModelSync exposing (evaluateModelUliki)
import ModelUpdate
import Expect
import Test exposing (..)
import Types.Core exposing (..)
import Types.Ulik exposing (UlikState(..), UlikWeselny)
import Types.Helpers exposing (applyUlikTransition, evaluateUlikDateTransitions, ulikStateFromString, ulikStateLabel, ulikStateShortLabel, ulikStateToString)
import Views.UlikDetail exposing (statusColors, getActiveChamber)
import Update.Ulik exposing (updateUlik)
import Main exposing (Flags, init)
import Navigation exposing (NavigationHistoryMode(..), applyNavigation)
import Url
import Types.Ulik exposing (Chamber, defaultChambers, defaultChamber)


baseFlags : Flags
baseFlags =
    { darkMode = False
    , language = "pl"
    , baseUrl = "https://example.test/"
    , consentDecided = True
    , consentAnalytics = False
    }


rootUrl : Url.Url
rootUrl =
    { protocol = Url.Https
    , host = "example.test"
    , port_ = Nothing
    , path = "/"
    , query = Nothing
    , fragment = Nothing
    }


baseModel : Model
baseModel =
    let
        ( model, _ ) =
            init baseFlags rootUrl
    in
    model


suite : Test
suite =
    Test.concat
        [ describe "mating hive states, colors, and automatic transitions"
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
                        , \_ -> Expect.equal True updated.hasQueen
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
        , describe "ulik detail tabs"
            [ test "SetUlikDetailTab switches tab without saving" <|
                \_ ->
                    let
                        ( updated, cmd ) =
                            case updateUlik (SetUlikDetailTab UlikSettingsTab) (ModelUpdate.updateUlikDetail (\sliceUlikDetailUpdate509 -> { sliceUlikDetailUpdate509 | ulikDetailTab = UlikMainTab }) (baseModel)) of
                                Just result ->
                                    result

                                Nothing ->
                                    ( (ModelUpdate.updateUlikDetail (\sliceUlikDetailUpdate508 -> { sliceUlikDetailUpdate508 | ulikDetailTab = UlikMainTab }) (baseModel)), Cmd.none )
                    in
                    Expect.all
                        [ \_ -> Expect.equal UlikSettingsTab updated.ulikDetail.ulikDetailTab
                        , \_ -> Expect.equal Cmd.none cmd
                        ]
                        ()

            , test "navigating to UlikDetailView resets ulikDetailTab to UlikMainTab" <|
                \_ ->
                    let
                        ( navigated, _ ) =
                            applyNavigation KeepHistory
                                (UlikDetailView { apiaryId = "a1", ulikId = "u1", ulikName = "Ulik 1" })
                                (ModelUpdate.updateUlikDetail (\sliceUlikDetailUpdate506 -> { sliceUlikDetailUpdate506 | ulikDetailTab = UlikSettingsTab }) (baseModel))
                    in
                    Expect.equal UlikMainTab navigated.ulikDetail.ulikDetailTab
            ]
        , describe "mating hive chambers"
            [ test "defaultChambers 1 returns one chamber labeled Komora A" <|
                \_ ->
                    let
                        chambers = defaultChambers 1
                    in
                    Expect.all
                        [ \_ -> Expect.equal 1 (List.length chambers)
                        , \_ -> Expect.equal "Komora A" (List.head chambers |> Maybe.map .label |> Maybe.withDefault "")
                        ]
                        ()

            , test "defaultChambers 4 returns four chambers labeled A-D" <|
                \_ ->
                    let
                        chambers = defaultChambers 4
                    in
                    Expect.all
                        [ \_ -> Expect.equal 4 (List.length chambers)
                        , \_ -> Expect.equal "Komora A" (List.head chambers |> Maybe.map .label |> Maybe.withDefault "")
                        , \_ -> Expect.equal "Komora B" (chambers |> List.drop 1 |> List.head |> Maybe.map .label |> Maybe.withDefault "")
                        , \_ -> Expect.equal "Komora C" (chambers |> List.drop 2 |> List.head |> Maybe.map .label |> Maybe.withDefault "")
                        , \_ -> Expect.equal "Komora D" (chambers |> List.drop 3 |> List.head |> Maybe.map .label |> Maybe.withDefault "")
                        ]
                        ()

            , test "defaultChamber returns independent empty state" <|
                \_ ->
                    let
                        c = defaultChamber 0
                    in
                    Expect.all
                        [ \_ -> Expect.equal "chamber-0" c.id
                        , \_ -> Expect.equal "Komora A" c.label
                        , \_ -> Expect.equal "bezmatek" c.state
                        , \_ -> Expect.equal False c.queen.hasOpalit
                        , \_ -> Expect.equal [] c.history
                        ]
                        ()

            , test "getActiveChamber returns first chamber when no active id" <|
                \_ ->
                    let
                        ulik =
                            { id = "u1"
                            , apiaryId = "a1"
                            , name = "Ulik 1"
                            , hiveType = "Apidea"
                            , state = "bezmatek"
                            , hasQueen = False
                            , queen = { breedLine = "", hasOpalit = False, color = "", number = "" }
                            , expectedHatchDate = ""
                            , expectedMatingDate = ""
                            , queenIntroducedAt = Nothing
                            , nfcLink = ""
                            , order = 0
                            , history = []
                            , chambers = [ { id = "c1", label = "Komora A", state = "bezmatek", queen = { breedLine = "", hasOpalit = False, color = "", number = "" }, expectedHatchDate = "", expectedMatingDate = "", history = [] }
                                           , { id = "c2", label = "Komora B", state = "MatkaCzerwi", queen = { breedLine = "Carnica", hasOpalit = True, color = "czerwony", number = "7" }, expectedHatchDate = "", expectedMatingDate = "", history = [] }
                                           ]
                            , chambersCount = 2
                            }
                        active = getActiveChamber Nothing ulik
                    in
                    Expect.equal "Komora A" active.label

            , test "getActiveChamber returns chamber by id" <|
                \_ ->
                    let
                        ulik =
                            { id = "u1"
                            , apiaryId = "a1"
                            , name = "Ulik 1"
                            , hiveType = "Apidea"
                            , state = "bezmatek"
                            , hasQueen = False
                            , queen = { breedLine = "", hasOpalit = False, color = "", number = "" }
                            , expectedHatchDate = ""
                            , expectedMatingDate = ""
                            , queenIntroducedAt = Nothing
                            , nfcLink = ""
                            , order = 0
                            , history = []
                            , chambers = [ { id = "c1", label = "Komora A", state = "bezmatek", queen = { breedLine = "", hasOpalit = False, color = "", number = "" }, expectedHatchDate = "", expectedMatingDate = "", history = [] }
                                           , { id = "c2", label = "Komora B", state = "MatkaCzerwi", queen = { breedLine = "Carnica", hasOpalit = True, color = "czerwony", number = "7" }, expectedHatchDate = "", expectedMatingDate = "", history = [] }
                                           ]
                            , chambersCount = 2
                            }
                        active = getActiveChamber (Just "c2") ulik
                    in
                    Expect.all
                        [ \_ -> Expect.equal "Komora B" active.label
                        , \_ -> Expect.equal "MatkaCzerwi" active.state
                        ]
                        ()

            , test "SetActiveUlikChamber mirrors the selected chamber into the open ulik's top-level fields" <|
                \_ ->
                    let
                        otherUlik =
                            { multiChamberUlik | id = "u2", name = "Ulik 2", state = "z_matecznikiem" }

                        model =
                            ModelUpdate.updateShell (\s -> { s | viewState = UlikDetailView { apiaryId = "a1", ulikId = "u1", ulikName = "Ulik 1" } })
                                (ModelUpdate.updateData (\sliceDataUpdate391 -> { sliceDataUpdate391 | uliki = [ multiChamberUlik, otherUlik ] }) baseModel)

                        ( updated, cmd ) =
                            case updateUlik (SetActiveUlikChamber (Just "c1")) model of
                                Just result ->
                                    result

                                Nothing ->
                                    ( model, Cmd.none )
                    in
                    Expect.all
                        [ \_ -> Expect.equal (Just "c1") updated.ulikDetail.activeUlikChamber
                        , \_ -> Expect.equal "MatkaCzerwi" (List.head (List.map .state (List.filter (\u -> u.id == "u1") updated.data.uliki)) |> Maybe.withDefault "")
                        , \_ -> Expect.equal "z_matecznikiem" (List.head (List.map .state (List.filter (\u -> u.id == "u2") updated.data.uliki)) |> Maybe.withDefault "")
                        , \_ -> Expect.equal Cmd.none cmd
                        ]
                        ()

            , test "evaluateModelUliki mirrors active chamber instead of overwriting it from stale top-level fields" <|
                \_ ->
                    let
                        model =
                            (ModelUpdate.updateShell (\sliceShellUpdate1 -> { sliceShellUpdate1 | currentDate = "2026-12-28" }) (ModelUpdate.updateUlikDetail (\sliceUlikDetailUpdate390 -> { sliceUlikDetailUpdate390 | activeUlikChamber = Just "c1" }) (ModelUpdate.updateData (\sliceDataUpdate390 -> { sliceDataUpdate390 | uliki = [ multiChamberUlik ] }) baseModel)))

                        ( evaluated, _ ) =
                            evaluateModelUliki model

                        evaluatedUlik =
                            List.head (List.filter (\u -> u.id == "u1") evaluated.data.uliki)
                    in
                    case evaluatedUlik of
                        Just u ->
                            Expect.all
                                [ \_ -> Expect.equal "MatkaCzerwi" u.state
                                , \_ -> Expect.equal [ "MatkaCzerwi", "bezmatek" ] (List.map .state u.chambers)
                                ]
                                ()

                        Nothing ->
                            Expect.fail "Ulik not found"

            , test "SetActiveUlikChamber sets active chamber without saving" <|
                \_ ->
                    let
                        ( updated, cmd ) =
                            case updateUlik (SetActiveUlikChamber (Just "c2")) (ModelUpdate.updateUlikDetail (\sliceUlikDetailUpdate503 -> { sliceUlikDetailUpdate503 | activeUlikChamber = Nothing }) (baseModel)) of
                                Just result ->
                                    result

                                Nothing ->
                                    ( (ModelUpdate.updateUlikDetail (\sliceUlikDetailUpdate499 -> { sliceUlikDetailUpdate499 | activeUlikChamber = Nothing }) (baseModel)), Cmd.none )
                    in
                    Expect.all
                        [ \_ -> Expect.equal (Just "c2") updated.ulikDetail.activeUlikChamber
                        , \_ -> Expect.equal Cmd.none cmd
                        ]
                        ()
        ]
    , describe "chambers per type and per hive"
        [ test "UpdateNewUlikHiveType updates newUlikTypeChambers from selected type" <|
            \_ ->
                let
                    model =
                        (ModelUpdate.updateConfig (\sliceConfigUpdate482 -> { sliceConfigUpdate482 | ulikTypes = [ { name = "Mini plus", chambers = 2 }, { name = "Apidea", chambers = 4 } ] }) ((ModelUpdate.updateUlikList (\sliceUlikListUpdate668 -> { sliceUlikListUpdate668 | newUlikHiveType = "Mini plus", newUlikTypeChambers = 2 }) (baseModel))))

                    ( updated, _ ) =
                        case updateUlik (UpdateNewUlikHiveType "Apidea") model of
                            Just result ->
                                result

                            Nothing ->
                                ( model, Cmd.none )
                in
            Expect.all
                [ \_ -> Expect.equal "Apidea" updated.ulikList.newUlikHiveType
                , \_ -> Expect.equal 4 updated.ulikList.newUlikTypeChambers
                ]
                ()

        , test "OpenNewUlikModal sets newUlikTypeChambers from first ulik type" <|
            \_ ->
                let
                    model =
                        (ModelUpdate.updateConfig (\sliceConfigUpdate481 -> { sliceConfigUpdate481 | ulikTypes = [ { name = "Mini plus", chambers = 3 }, { name = "Apidea", chambers = 1 } ] }) (baseModel))

                    ( updated, _ ) =
                        case updateUlik OpenNewUlikModal model of
                            Just result ->
                                result

                            Nothing ->
                                ( model, Cmd.none )
                in
            Expect.all
                [ \_ -> Expect.equal "Mini plus" updated.ulikList.newUlikHiveType
                , \_ -> Expect.equal 3 updated.ulikList.newUlikTypeChambers
                ]
                ()

        , test "SubmitCreateUlik clears modal and keeps name" <|
            \_ ->
                let
                    model =
                        (ModelUpdate.updateConfig (\sliceConfigUpdate479 -> { sliceConfigUpdate479 | ulikTypes = [ { name = "Apidea", chambers = 2 } ] }) ((ModelUpdate.updateUlikList (\sliceUlikListUpdate667 -> { sliceUlikListUpdate667 | showNewUlikModal = True, newUlikName = "Ulik test", newUlikHiveType = "Apidea", newUlikTypeChambers = 2 }) (baseModel))))

                    ( updated, _ ) =
                        case updateUlik (SubmitCreateUlik "apiary-1") model of
                            Just result ->
                                result

                            Nothing ->
                                ( model, Cmd.none )
                in
            Expect.all
                [ \_ -> Expect.equal False updated.ulikList.showNewUlikModal
                , \_ -> Expect.equal Nothing updated.ulikList.newUlikError
                ]
                ()

        , test "UpdateUlikField chambersCount updates ulik chambersCount" <|
            \_ ->
                let
                    ulik =
                        { id = "u1"
                        , apiaryId = "a1"
                        , name = "Ulik 1"
                        , hiveType = "Apidea"
                        , hasQueen = False
                        , queen = { breedLine = "", hasOpalit = False, color = "", number = "" }
                        , state = "bezmatek"
                        , expectedHatchDate = ""
                        , expectedMatingDate = ""
                        , queenIntroducedAt = Nothing
                        , nfcLink = ""
                        , order = 0
                        , history = []
                        , chambers = []
                        , chambersCount = 1
                        }

                    model =
                        (ModelUpdate.updateData (\sliceDataUpdate392 -> { sliceDataUpdate392 | uliki = [ ulik ] }) (baseModel))

                    ( updated, _ ) =
                        case updateUlik (UpdateUlikField "a1" "u1" "chambersCount" "3") model of
                            Just result ->
                                result

                            Nothing ->
                                ( model, Cmd.none )
                in
            case List.head (List.filter (\u -> u.id == "u1") updated.data.uliki) of
                Just u ->
                    Expect.equal 3 u.chambersCount

                Nothing ->
                    Expect.fail "Ulik not found"
        ]
    ]


multiChamberUlik : UlikWeselny
multiChamberUlik =
    { id = "u1"
    , apiaryId = "a1"
    , name = "Ulik 1"
    , hiveType = "Apidea"
    , state = "bezmatek"
    , hasQueen = False
    , queen = { breedLine = "", hasOpalit = False, color = "", number = "" }
    , expectedHatchDate = ""
    , expectedMatingDate = ""
    , queenIntroducedAt = Nothing
    , history = []
    , nfcLink = ""
    , order = 0
    , chambers =
        [ { id = "c1", label = "Komora A", state = "MatkaCzerwi", queen = { breedLine = "Carnica", hasOpalit = True, color = "czerwony", number = "1" }, expectedHatchDate = "", expectedMatingDate = "", history = [] }
        , { id = "c2", label = "Komora B", state = "bezmatek", queen = { breedLine = "", hasOpalit = False, color = "", number = "" }, expectedHatchDate = "", expectedMatingDate = "", history = [] }
        ]
    , chambersCount = 2
    }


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
    , chambers = [], chambersCount = 1
    }
