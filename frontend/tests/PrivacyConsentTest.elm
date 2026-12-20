module PrivacyConsentTest exposing (suite)

import Expect
import I18n exposing (translationsFor)
import Main exposing (Flags, init, update)
import Url
import Test exposing (..)
import Types.Core exposing (Msg(..))
import Types.Language exposing (Language(..))



rootUrl : Url.Url
rootUrl =
    { protocol = Url.Https
    , host = "example.test"
    , port_ = Nothing
    , path = "/"
    , query = Nothing
    , fragment = Nothing
    }

defaultFlags : Bool -> Bool -> Flags
defaultFlags decided analytics =
    { darkMode = False
    , language = "pl"
    , baseUrl = "https://example.test/"
    , consentDecided = decided
    , consentAnalytics = analytics
    }


suite : Test
suite =
    describe "privacy and consent"
        [ describe "translations"
            [ test "privacy controls have Polish labels" <|
                \_ ->
                    let
                        t =
                            translationsFor PL
                    in
                    Expect.equal
                        [ "Prywatność i zgody", "Polityka prywatności", "Zawsze aktywne" ]
                        [ t.settings.localize "Prywatność i zgody", t.settings.localize "Polityka prywatności", t.settings.localize "Zawsze aktywne" ]
            , test "privacy controls have English labels" <|
                \_ ->
                    let
                        t =
                            translationsFor EN
                    in
                    Expect.equal
                        [ "Privacy & Consent", "Privacy policy", "Always active" ]
                        [ t.settings.localize "Prywatność i zgody", t.settings.localize "Polityka prywatności", t.settings.localize "Zawsze aktywne" ]
            ]
        , describe "analytics consent state"
            [ test "init preserves consentDecided and consentAnalytics flags" <|
                \_ ->
                    let
                        ( undecidedModel, _ ) =
                            init (defaultFlags False False) rootUrl

                        ( optedInModel, _ ) =
                            init (defaultFlags True True) rootUrl
                    in
                    Expect.equal
                        [ ( False, False ), ( True, True ) ]
                        [ ( undecidedModel.shell.consentDecided, undecidedModel.shell.consentAnalytics )
                        , ( optedInModel.shell.consentDecided, optedInModel.shell.consentAnalytics )
                        ]
            , test "SetConsent updates consentDecided and consentAnalytics" <|
                \_ ->
                    let
                        ( initialModel, _ ) =
                            init (defaultFlags False False) rootUrl

                        ( acceptedAllModel, _ ) =
                            update (SetConsent { necessary = True, analytics = True }) initialModel

                        ( essentialOnlyModel, _ ) =
                            update (SetConsent { necessary = True, analytics = False }) initialModel
                    in
                    Expect.equal
                        [ ( True, True ), ( True, False ) ]
                        [ ( acceptedAllModel.shell.consentDecided, acceptedAllModel.shell.consentAnalytics )
                        , ( essentialOnlyModel.shell.consentDecided, essentialOnlyModel.shell.consentAnalytics )
                        ]
            , test "ToggleConsentAnalytics flips consentAnalytics on and off" <|
                \_ ->
                    let
                        ( initialModel, _ ) =
                            init (defaultFlags True False) rootUrl

                        ( enabledModel, _ ) =
                            update ToggleConsentAnalytics initialModel

                        ( revokedModel, _ ) =
                            update ToggleConsentAnalytics enabledModel
                    in
                    Expect.equal
                        [ False, True, False ]
                        [ initialModel.shell.consentAnalytics
                        , enabledModel.shell.consentAnalytics
                        , revokedModel.shell.consentAnalytics
                        ]
            ]
        ]
