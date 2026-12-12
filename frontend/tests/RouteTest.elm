module RouteTest exposing (suite)

import Expect
import Route exposing (Route(..))
import Test exposing (..)
import Types.Core exposing (ViewState(..))
import Url exposing (Url)


rootUrl : Url
rootUrl =
    { protocol = Url.Https
    , host = "example.test"
    , port_ = Nothing
    , path = "/"
    , query = Nothing
    , fragment = Nothing
    }


urlFor : String -> Url
urlFor path =
    case Url.fromString ("https://example.test" ++ path) of
        Just url ->
            url

        Nothing ->
            { rootUrl | path = path }


suite : Test
suite =
    describe "URL routing"
        [ describe "public routes"
            [ test "parses the landing route" <|
                \_ -> Expect.equal Landing (Route.fromUrl (urlFor "/"))
            , test "parses the dev-server entry path as landing" <|
                \_ -> Expect.equal Landing (Route.fromUrl (urlFor "/frontend/index.html"))
            , test "parses the login route" <|
                \_ -> Expect.equal Login (Route.fromUrl (urlFor "/login"))
            , test "parses the public directory route" <|
                \_ -> Expect.equal PublicDirectory (Route.fromUrl (urlFor "/nasze-pasieki"))
            , test "parses a public profile slug segment" <|
                \_ -> Expect.equal (PublicProfile "apiary-101") (Route.fromUrl (urlFor "/apiary-101"))
            , test "rejects an invalid slug as NotFound" <|
                \_ -> Expect.equal NotFound (Route.fromUrl (urlFor "/Invalid_Slug"))
            ]
        , describe "panel routes"
            [ test "parses the apiaries route" <|
                \_ -> Expect.equal Apiaries (Route.fromUrl (urlFor "/panel"))
            , test "parses mating and commercial projections" <|
                \_ ->
                    [ Route.fromUrl (urlFor "/panel/trutowiska")
                    , Route.fromUrl (urlFor "/panel/towarowe")
                    ]
                        |> Expect.equal [ MatingApiaries, CommercialApiaries ]
            , test "parses hive detail segments as strings" <|
                \_ ->
                    Expect.equal (HiveDetail "apiary-1" "hive-9")
                        (Route.fromUrl (urlFor "/panel/pasieki/apiary-1/ule/hive-9"))
            , test "parses ulik detail segments as strings" <|
                \_ ->
                    Expect.equal (UlikDetail "apiary-1" "ulik-3")
                        (Route.fromUrl (urlFor "/panel/pasieki/apiary-1/uliki/ulik-3"))
            , test "parses queen rearing batch and resource detail" <|
                \_ ->
                    [ Route.fromUrl (urlFor "/panel/hodowla/serie/batch-1")
                    , Route.fromUrl (urlFor "/panel/hodowla/zasoby/breedingFrames/frame-1")
                    ]
                        |> Expect.equal
                            [ QueenRearingBatch "batch-1"
                            , QueenResourceDetail "breedingFrames" "frame-1"
                            ]
            ]
        , describe "unknown URLs"
            [ test "unknown two-segment path yields NotFound" <|
                \_ -> Expect.equal NotFound (Route.fromUrl (urlFor "/foo/bar"))
            , test "unknown panel path yields NotFound" <|
                \_ -> Expect.equal NotFound (Route.fromUrl (urlFor "/panel/unknown"))
            ]
        , describe "round trip"
            [ test "toPath and fromUrl are inverses for defined routes" <|
                \_ ->
                    let
                        routes =
                            [ Landing
                            , Login
                            , PublicDirectory
                            , PublicProfile "apiary-101"
                            , Apiaries
                            , MatingApiaries
                            , CommercialApiaries
                            , Todo
                            , QueenRearing
                            , QueenRearingBatch "batch-1"
                            , QueenRearingResources
                            , QueenResourceDetail "starterColonies" "starter-2"
                            , HiveList "apiary-1"
                            , HiveDetail "apiary-1" "hive-9"
                            , UlikList "apiary-1"
                            , UlikDetail "apiary-1" "ulik-3"
                            , Settings
                            , Performance
                            ]
                    in
                    routes
                        |> List.map (\route -> Route.fromUrl (urlFor (Route.toPath route)))
                        |> Expect.equal routes
            ]
        , describe "view state mapping"
            [ test "routeForViewState ignores display names" <|
                \_ ->
                    Route.routeForViewState
                        (HiveDetailView { apiaryId = "apiary-1", hiveId = "hive-9", hiveName = "Ul 9" })
                        |> Expect.equal (HiveDetail "apiary-1" "hive-9")
            , test "viewStateForRoute leaves display names empty for decoders to fill" <|
                \_ ->
                    Route.viewStateForRoute (UlikDetail "apiary-1" "ulik-3")
                        |> Expect.equal
                            (UlikDetailView { apiaryId = "apiary-1", ulikId = "ulik-3", ulikName = "" })
            , test "sameViewTarget matches ids and ignores names" <|
                \_ ->
                    Route.sameViewTarget
                        (UlikListView { apiaryId = "apiary-1", apiaryName = "A" })
                        (UlikListView { apiaryId = "apiary-1", apiaryName = "B" })
                        |> Expect.equal True
            , test "sameViewTarget distinguishes different details" <|
                \_ ->
                    Route.sameViewTarget
                        (HiveDetailView { apiaryId = "apiary-1", hiveId = "hive-9", hiveName = "Ul 9" })
                        (HiveDetailView { apiaryId = "apiary-1", hiveId = "hive-10", hiveName = "Ul 10" })
                        |> Expect.equal False
            ]
        ]
