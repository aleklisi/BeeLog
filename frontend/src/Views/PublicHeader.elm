module Views.PublicHeader exposing (publicHeaderView)

import Html exposing (..)
import Html.Attributes exposing (..)
import Html.Events exposing (..)
import I18n.Common exposing (CommonTranslations)
import Types.Core exposing (..)
import Types.Language exposing (..)
import Ui.Components as Ui

publicHeaderView : CommonTranslations -> Model -> Html Msg
publicHeaderView t model =
    let
        english = model.shell.language == EN

        isLoginPage =
            model.shell.viewState == LoginView
                || model.shell.viewState == AccessDeniedView
                || model.shell.viewState == AccessConfigErrorView

        isPublicProfile =
            case model.shell.viewState of
                PublicProfileView _ ->
                    True

                _ ->
                    False

        activeTab =
            case model.shell.viewState of
                PublicLandingView ->
                    "about"

                PublicDirectoryView ->
                    "directory"

                PublicProfileView _ ->
                    "directory"

                _ ->
                    "about"

        tabClass active =
            if active then
                "font-semibold underline decoration-2 underline-offset-2 underline-emerald-700"

            else
                "font-normal"

        brandColor =
            if model.shell.darkMode then
                "#ffffff"

            else
                "#2c3e50"

        tabColor =
            if model.shell.darkMode then
                "#6ee7b7"

            else
                "#15803d"

        activeTabColor =
            if model.shell.darkMode then
                "#86efac"

            else
                "#15803d"

        loginButtonBg =
            if model.shell.darkMode then
                "#15803d"

            else
                "#166534"

        loginButtonHover =
            if model.shell.darkMode then
                "#16a34a"

            else
                "#14532d"
    in
    div [ style "display" "flex", style "align-items" "center", style "justify-content" "space-between", style "gap" "16px", style "flex-wrap" "wrap", style "min-height" "48px", style "padding-bottom" "10px", style "margin-bottom" "20px", style "border-bottom" "1px solid #ddd", class "dark:border-slate-700" ]
        [ a [ href "/", attribute "data-public-path" "/", style "text-decoration" "none", style "color" brandColor, style "font-size" "1.5rem", style "font-weight" "700" ] [ text "BeeLog 🐝" ]
        , if isLoginPage then
            a [ href "/", attribute "data-public-path" "/", class "text-sm underline", style "color" activeTabColor ] [ text (if english then "Back to landing" else "Powrót na stronę startową") ]

          else
            nav [ attribute "aria-label" (if english then "Public navigation" else "Nawigacja publiczna"), style "display" "flex", style "gap" "24px", style "flex-wrap" "wrap", style "flex" "1", style "justify-content" "center" ]
                [ a [ href "/", attribute "data-public-path" "/", class (tabClass (activeTab == "about")), style "color" (if activeTab == "about" then activeTabColor else tabColor), style "text-decoration" "none", attribute "aria-current" (if activeTab == "about" then "page" else "false") ] [ text (if english then "About" else "O projekcie") ]
                , a [ href "/nasze-pasieki", attribute "data-public-path" "/nasze-pasieki", class (tabClass (activeTab == "directory")), style "color" (if activeTab == "directory" then activeTabColor else tabColor), style "text-decoration" "none", attribute "aria-current" (if activeTab == "directory" then "page" else "false") ] [ text (if english then "Our apiaries" else "Nasze pasieki") ]
                ]
        , if isLoginPage then
            text ""

          else
            a [ href "/login", attribute "data-public-path" "/login", class "ui-btn ui-btn-primary", attribute "data-testid" "public-login-button" ] [ text (if english then "Sign in" else "Zaloguj się") ]
        ]
