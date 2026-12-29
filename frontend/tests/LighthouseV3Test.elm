module LighthouseV3Test exposing (suite)

import Expect
import Main exposing (Flags, init, update)
import Navigation exposing (postAuthViewForUrl)
import Test exposing (..)
import Types.Core exposing (..)
import Url


makeUrl : String -> Url.Url
makeUrl path =
    { protocol = Url.Https
    , host = "example.test"
    , port_ = Nothing
    , path = path
    , query = Nothing
    , fragment = Nothing
    }


baseFlags : Flags
baseFlags =
    { darkMode = False
    , language = "pl"
    , baseUrl = "https://example.test/"
    , consentDecided = True
    , consentAnalytics = False
    }


initAt : String -> Model
initAt path =
    Tuple.first (init baseFlags (makeUrl path))


suite : Test
suite =
    describe "lighthouse v3 auth gate and route-aware post-auth"
        [ describe "authResolved flag"
            [ test "init starts with authResolved = False on private routes" <|
                \_ ->
                    Expect.equal False (initAt "/panel/ustawienia").shell.authResolved
            , test "AuthStateUpdated with uid marks authResolved = True" <|
                \_ ->
                    let
                        model =
                            Tuple.first (update (AuthStateUpdated { uid = "user-1", email = "user@example.test" }) (initAt "/panel/ustawienia"))
                    in
                    Expect.equal True model.shell.authResolved
            , test "AuthStateUpdated with empty uid marks authResolved = True" <|
                \_ ->
                    let
                        model =
                            Tuple.first (update (AuthStateUpdated { uid = "", email = "" }) (initAt "/panel/ustawienia"))
                    in
                    Expect.equal True model.shell.authResolved
            , test "AccessDeniedReceived marks authResolved = True" <|
                \_ ->
                    let
                        model =
                            Tuple.first (update (AccessDeniedReceived { email = "a@b.test", adminEmail = "admin@b.test" }) (initAt "/panel/ustawienia"))
                    in
                    Expect.equal True model.shell.authResolved
            , test "AccessConfigErrorReceived marks authResolved = True" <|
                \_ ->
                    let
                        model =
                            Tuple.first (update (AccessConfigErrorReceived { email = "a@b.test", adminEmail = "admin@b.test" }) (initAt "/panel/ustawienia"))
                    in
                    Expect.equal True model.shell.authResolved
            ]
        , describe "post-auth route preservation"
            [ test "AuthStateUpdated on /panel/ustawienia keeps SettingsView" <|
                \_ ->
                    let
                        model =
                            Tuple.first (update (AuthStateUpdated { uid = "user-1", email = "user@example.test" }) (initAt "/panel/ustawienia"))
                    in
                    Expect.all
                        [ \m -> Expect.equal SettingsView m.shell.viewState
                        , \m -> Expect.equal Nothing m.shell.previousPrimaryView
                        ]
                        model
            , test "AuthStateUpdated on /panel keeps ApiariesView" <|
                \_ ->
                    let
                        model =
                            Tuple.first (update (AuthStateUpdated { uid = "user-1", email = "user@example.test" }) (initAt "/panel"))
                    in
                    Expect.equal ApiariesView model.shell.viewState
            , test "AuthStateUpdated on / lands on TodoView" <|
                \_ ->
                    let
                        model =
                            Tuple.first (update (AuthStateUpdated { uid = "user-1", email = "user@example.test" }) (initAt "/"))
                    in
                    Expect.equal TodoView model.shell.viewState
            , test "AuthStateUpdated on /login lands on TodoView" <|
                \_ ->
                    let
                        model =
                            Tuple.first (update (AuthStateUpdated { uid = "user-1", email = "user@example.test" }) (initAt "/login"))
                    in
                    Expect.equal TodoView model.shell.viewState
            , test "postAuthViewForUrl maps public and unknown routes to TodoView" <|
                \_ ->
                    Expect.all
                        [ \_ -> Expect.equal TodoView (postAuthViewForUrl (makeUrl "/nasze-pasieki"))
                        , \_ -> Expect.equal TodoView (postAuthViewForUrl (makeUrl "/unknown/route"))
                        , \_ -> Expect.equal QueenRearingView (postAuthViewForUrl (makeUrl "/panel/hodowla"))
                        , \_ -> Expect.equal SettingsView (postAuthViewForUrl (makeUrl "/panel/ustawienia"))
                        , \_ -> Expect.equal MatingApiariesView (postAuthViewForUrl (makeUrl "/panel/trutowiska"))
                        , \_ -> Expect.equal CommercialApiariesView (postAuthViewForUrl (makeUrl "/panel/towarowe"))
                        ]
                        ()
            ]
        ]
