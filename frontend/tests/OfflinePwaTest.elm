module OfflinePwaTest exposing (suite)

import Expect
import I18n exposing (translationsFor)
import Main exposing (Flags, init, update)
import Test exposing (..)
import Types.Core exposing (Msg(..))
import Types.Language exposing (Language(..))
import Url


rootUrl : Url.Url
rootUrl =
    { protocol = Url.Https
    , host = "example.test"
    , port_ = Nothing
    , path = "/"
    , query = Nothing
    , fragment = Nothing
    }


defaultFlags : String -> Flags
defaultFlags lang =
    { darkMode = False
    , language = lang
    , baseUrl = "https://example.test/"
    , consentDecided = True
    , consentAnalytics = False
    }


suite : Test
suite =
    describe "offline PWA mode"
        [ describe "translations"
            [ test "offline and SW update labels are provided in Polish" <|
                \_ ->
                    let
                        t =
                            translationsFor PL
                    in
                    Expect.all
                        [ \_ -> Expect.equal True (String.contains "offline" (String.toLower t.common.offlineBanner))
                        , \_ -> Expect.equal "Odśwież" t.common.swUpdateRefresh
                        , \_ -> Expect.equal "Zamknij" t.common.dismiss
                        ]
                        ()
            , test "offline and SW update labels are provided in English" <|
                \_ ->
                    let
                        t =
                            translationsFor EN
                    in
                    Expect.all
                        [ \_ -> Expect.equal True (String.contains "offline" (String.toLower t.common.offlineBanner))
                        , \_ -> Expect.equal "Refresh" t.common.swUpdateRefresh
                        , \_ -> Expect.equal "Close" t.common.dismiss
                        ]
                        ()
            ]
        , describe "state transitions"
            [ test "init starts online with no pending writes or waiting SW update" <|
                \_ ->
                    let
                        ( model, _ ) =
                            init (defaultFlags "pl") rootUrl
                    in
                    Expect.equal
                        ( False, False, False )
                        ( model.shell.isOffline, model.shell.hasPendingWrites, model.shell.swUpdateAvailable )
            , test "OnlineStatusChanged toggles isOffline" <|
                \_ ->
                    let
                        ( initialModel, _ ) =
                            init (defaultFlags "pl") rootUrl

                        ( offlineModel, _ ) =
                            update (OnlineStatusChanged True) initialModel

                        ( onlineModel, _ ) =
                            update (OnlineStatusChanged False) offlineModel
                    in
                    Expect.equal
                        [ True, False ]
                        [ offlineModel.shell.isOffline, onlineModel.shell.isOffline ]
            , test "PendingWritesChanged toggles hasPendingWrites" <|
                \_ ->
                    let
                        ( initialModel, _ ) =
                            init (defaultFlags "pl") rootUrl

                        ( pendingModel, _ ) =
                            update (PendingWritesChanged True) initialModel

                        ( syncedModel, _ ) =
                            update (PendingWritesChanged False) pendingModel
                    in
                    Expect.equal
                        [ True, False ]
                        [ pendingModel.shell.hasPendingWrites, syncedModel.shell.hasPendingWrites ]
            , test "SwUpdateAvailable sets swUpdateAvailable and DismissSwUpdate clears it" <|
                \_ ->
                    let
                        ( initialModel, _ ) =
                            init (defaultFlags "pl") rootUrl

                        ( updateModel, _ ) =
                            update SwUpdateAvailable initialModel

                        ( dismissedModel, _ ) =
                            update DismissSwUpdate updateModel
                    in
                    Expect.equal
                        [ True, False ]
                        [ updateModel.shell.swUpdateAvailable, dismissedModel.shell.swUpdateAvailable ]
            ]
        ]
