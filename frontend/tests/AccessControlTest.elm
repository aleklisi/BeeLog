module AccessControlTest exposing (suite)

import ModelUpdate
import Expect
import I18n exposing (translationsFor)
import Main exposing (Flags, init, update)
import String
import Test exposing (..)
import Types.Core exposing (..)
import Types.Language exposing (..)
import Types.User exposing (..)
import Url


rootUrl : Url.Url
rootUrl =
    { protocol = Url.Https
    , host = "example.test"
    , port_ = Nothing
    , path = "/login"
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


baseModel : Model
baseModel =
    Tuple.first (init baseFlags rootUrl)


signedInModel : Model
signedInModel =
    Tuple.first (update (AuthStateUpdated { uid = "user-1", email = "user@example.test" }) baseModel)


suite : Test
suite =
    describe "allowed emails login restriction"
        [ describe "access states"
            [ test "denied access shows the access-denied view with the signed-in email and admin contact" <|
                \_ ->
                    let
                        model =
                            Tuple.first (update (AccessDeniedReceived { email = "denied@example.test", adminEmail = "admin@example.test" }) signedInModel)
                    in
                    Expect.all
                        [ \m -> Expect.equal AccessDeniedView m.shell.viewState
                        , \m -> Expect.equal LoggedOut m.shell.authState
                        , \m -> Expect.equal "denied@example.test" m.shell.accessEmail
                        , \m -> Expect.equal "admin@example.test" m.shell.accessAdminEmail
                        , \m -> Expect.equal [] m.data.apiaries
                        , \m -> Expect.equal [] m.data.hives
                        , \m -> Expect.equal [] m.data.uliki
                        , \m -> Expect.equal [] m.data.notes
                        , \m -> Expect.equal [] m.todo.todoItems
                        , \m -> Expect.equal False m.data.apiariesLoaded
                        , \m -> Expect.equal False m.todo.todoLoaded
                        , \m -> Expect.equal False m.data.queenRearingLoaded
                        ]
                        model
            , test "configuration error shows a distinct configuration-error view" <|
                \_ ->
                    let
                        model =
                            Tuple.first (update (AccessConfigErrorReceived { email = "denied@example.test", adminEmail = "admin@example.test" }) signedInModel)
                    in
                    Expect.all
                        [ \m -> Expect.equal AccessConfigErrorView m.shell.viewState
                        , \m -> Expect.equal LoggedOut m.shell.authState
                        , \m -> Expect.equal "denied@example.test" m.shell.accessEmail
                        , \m -> Expect.equal "admin@example.test" m.shell.accessAdminEmail
                        , \m -> Expect.equal [] m.data.apiaries
                        , \m -> Expect.equal [] m.data.hives
                        , \m -> Expect.equal [] m.data.uliki
                        , \m -> Expect.equal [] m.data.notes
                        ]
                        model
            , test "denied and configuration-error states are distinct" <|
                \_ ->
                    let
                        denied =
                            Tuple.first (update (AccessDeniedReceived { email = "denied@example.test", adminEmail = "admin@example.test" }) signedInModel)

                        configError =
                            Tuple.first (update (AccessConfigErrorReceived { email = "denied@example.test", adminEmail = "admin@example.test" }) signedInModel)
                    in
                    Expect.notEqual denied.shell.viewState configError.shell.viewState
            , test "public views stay available when access is denied" <|
                \_ ->
                    let
                        publicModel =
                            (ModelUpdate.updateShell (\sliceShellUpdate930 -> { sliceShellUpdate930 | viewState = PublicDirectoryView }) (signedInModel))

                        model =
                            Tuple.first (update (AccessDeniedReceived { email = "denied@example.test", adminEmail = "admin@example.test" }) publicModel)
                    in
                    Expect.all
                        [ \m -> Expect.equal PublicDirectoryView m.shell.viewState
                        , \m -> Expect.equal LoggedOut m.shell.authState
                        , \m -> Expect.equal "denied@example.test" m.shell.accessEmail
                        , \m -> Expect.equal "admin@example.test" m.shell.accessAdminEmail
                        ]
                        model
            , test "logging out from the denied screen returns to the login view and clears restricted access data" <|
                \_ ->
                    let
                        denied =
                            Tuple.first (update (AccessDeniedReceived { email = "denied@example.test", adminEmail = "admin@example.test" }) signedInModel)

                        model =
                            Tuple.first (update ClickLogout denied)
                    in
                    Expect.all
                        [ \m -> Expect.equal LoginView m.shell.viewState
                        , \m -> Expect.equal LoggedOut m.shell.authState
                        , \m -> Expect.equal "" m.shell.accessEmail
                        , \m -> Expect.equal "" m.shell.accessAdminEmail
                        ]
                        model
            , test "signed-out auth state clears restricted access details" <|
                \_ ->
                    let
                        denied =
                            Tuple.first (update (AccessDeniedReceived { email = "denied@example.test", adminEmail = "admin@example.test" }) signedInModel)

                        model =
                            Tuple.first (update (AuthStateUpdated { uid = "", email = "" }) denied)
                    in
                    Expect.all
                        [ \m -> Expect.equal LoggedOut m.shell.authState
                        , \m -> Expect.equal "" m.shell.accessEmail
                        , \m -> Expect.equal "" m.shell.accessAdminEmail
                        ]
                        model
            ]
        , describe "translations"
            [ test "Polish denied message contains the exact access-denial wording and admin email" <|
                \_ ->
                    let
                        t =
                            translationsFor PL
                    in
                    Expect.equal
                        "Nie masz dostępu do aplikacji, z prośbą o dostęp napisz do admin@example.test"
                        (t.common.accessDeniedMessage "admin@example.test")
            , test "English denied message contains the admin email" <|
                \_ ->
                    let
                        t =
                            translationsFor EN
                    in
                    Expect.equal True (String.contains "admin@example.test" (t.common.accessDeniedMessage "admin@example.test"))
            , test "configuration-error copy is distinct from the denied message" <|
                \_ ->
                    let
                        t =
                            translationsFor PL
                    in
                    Expect.notEqual (t.common.accessDeniedMessage "admin@example.test") t.common.accessConfigErrorMessage
            ]
        ]
