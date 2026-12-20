module Views.Access exposing (accessConfigErrorView, accessDeniedView)

import Html exposing (..)
import Html.Attributes exposing (..)
import Html.Events exposing (..)
import I18n.Common exposing (CommonTranslations)
import Types.Core exposing (Model, Msg(..))
import Ui.Components as Ui


accessDeniedView : CommonTranslations -> Model -> Html Msg
accessDeniedView t model =
    accessScreen t
        model
        { testId = "access-denied"
        , title = t.accessDeniedTitle
        , message = t.accessDeniedMessage model.shell.accessAdminEmail
        , headingColor =
            if model.shell.darkMode then
                "#f87171"

            else
                "#b91c1c"
        }


accessConfigErrorView : CommonTranslations -> Model -> Html Msg
accessConfigErrorView t model =
    accessScreen t
        model
        { testId = "access-config-error"
        , title = t.accessConfigErrorTitle
        , message = t.accessConfigErrorMessage
        , headingColor =
            if model.shell.darkMode then
                "#fbbf24"

            else
                "#b45309"
        }


accessScreen : CommonTranslations -> Model -> { testId : String, title : String, message : String, headingColor : String } -> Html Msg
accessScreen t model config =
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

        mutedColor =
            if model.shell.darkMode then
                "#b0b0b0"

            else
                "#666666"
    in
    div
        [ attribute "data-testid" config.testId
        , class "mx-auto max-w-lg rounded-lg p-8 text-center shadow-md dark:border dark:border-slate-700"
        , style "background" cardBg
        , style "color" textColor
        , style "text-align" "center"
        , style "padding" "40px"
        , style "border-radius" "8px"
        , style "box-shadow" "0 2px 4px rgba(0,0,0,0.1)"
        ]
        [ h2
            [ attribute "data-testid" (config.testId ++ "-title")
            , style "color" config.headingColor
            , style "font-size" "1.5rem"
            , style "font-weight" "700"
            ]
            [ text config.title ]
        , p
            [ attribute "data-testid" (config.testId ++ "-message")
            , style "margin-top" "16px"
            , style "line-height" "1.6"
            ]
            [ text config.message ]
        , p
            [ style "margin-top" "16px"
            , style "font-size" "14px"
            , style "color" mutedColor
            ]
            [ text (t.loggedInAs ++ " ")
            , strong [ attribute "data-testid" (config.testId ++ "-email") ] [ text model.shell.accessEmail ]
            ]
        , Ui.actionButton Ui.Secondary
            [ attribute "data-testid" (config.testId ++ "-logout")
            , onClick ClickLogout
            ]
            [ text t.logout ]
        ]
