module Views.Login exposing (loginView)

import Html exposing (..)
import Html.Attributes exposing (..)
import Html.Events exposing (..)
import I18n.Common exposing (CommonTranslations)
import Ui.Components as Ui
import Types.Core exposing (Model, Msg(..))

loginView : CommonTranslations -> Model -> Html Msg
loginView t model =
    let
        cardBg =
            if model.shell.darkMode then
                "#1e1e1e"

            else
                "white"

        textColor =
            if model.shell.darkMode then
                "#e0e0e0"

            else
                "#333333"

        headingColor =
            if model.shell.darkMode then
                "#ffffff"

            else
                "#2c3e50"
    in
    div [ style "text-align" "center", style "padding" "40px", style "background" cardBg, style "color" textColor, style "border-radius" "8px", style "box-shadow" "0 2px 4px rgba(0,0,0,0.1)" ]
        [ h2 [ style "color" headingColor ] [ text t.loginTitle ]
        , p
            [ style "color"
                (if model.shell.darkMode then
                    "#b0b0b0"

                 else
                    "#666"
                )
            , style "margin-bottom" "30px"
            ]
            [ text t.loginDescription ]
        , div [ id "google-signin-button", style "display" "flex", style "justify-content" "center", style "min-height" "44px", style "margin" "4px" ] []
        , p [] [ button [ class "ui-btn-link", onClick OpenPrivacyPolicy, attribute "data-testid" "login-privacy-policy", style "margin-top" "16px" ] [ text (t.localize "Polityka prywatności") ] ]
        ]
