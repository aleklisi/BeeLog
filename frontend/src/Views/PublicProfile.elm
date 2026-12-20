module Views.PublicProfile exposing (publicProfileView)

import Html exposing (..)
import Html.Attributes exposing (..)
import Html.Events exposing (..)
import I18n.Common exposing (CommonTranslations)
import Json.Encode as Encode
import ApiaryMap
import Types.Core exposing (..)
import Types.Language exposing (..)
import Types.User exposing (..)
import Ui.Components as Ui

publicProfileView : Model -> String -> Html Msg
publicProfileView model slug =
    let
        english = model.shell.language == EN

        linkToDirectory =
            a [ href "/nasze-pasieki", attribute "data-public-path" "/nasze-pasieki", class "text-blue-700 underline dark:text-blue-300" ]
                [ text (if english then "Browse apiaries" else "Zobacz katalog pasiek") ]

        missing =
            div [ class "rounded-xl border border-slate-300 bg-white p-6 text-center dark:border-slate-700 dark:bg-slate-900", attribute "data-testid" "public-profile-not-found" ]
                [ h1 [ class "text-3xl font-bold" ] [ text (if english then "Profile not found" else "Nie znaleziono profilu") ]
                , p [] [ text (if english then "This profile is unavailable or has not been published." else "Ten profil jest niedostępny lub nie został opublikowany.") ]
                , linkToDirectory
                ]
    in
    div [ class "mx-auto flex max-w-3xl flex-col gap-5 py-5", attribute "data-testid" "public-profile-page" ]
        [ a [ href "/nasze-pasieki", attribute "data-public-path" "/nasze-pasieki", class "text-sm text-blue-700 underline dark:text-blue-300" ] [ text (if english then "Our apiaries" else "Nasze pasieki") ]
        , if model.publicProfile.publicProfileLoading then
            p [ attribute "role" "status", attribute "aria-live" "polite" ] [ text (if english then "Loading profile…" else "Ładowanie profilu…") ]
          else
            case model.publicProfile.publicProfileError of
                Just error ->
                    div [ attribute "role" "alert", class "rounded-lg bg-red-50 p-4 text-red-800 dark:bg-red-950 dark:text-red-200" ]
                        [ p [] [ text error ]
                        , Ui.actionButton Ui.Secondary [ onClick (NavigatePublicPath ("/" ++ slug)) ] [ text (if english then "Retry" else "Ponów") ]
                        ]

                Nothing ->
                    case model.publicProfile.publicProfile of
                        Just profile ->
                            article [ class "overflow-hidden rounded-xl border border-slate-200 bg-white shadow-sm dark:border-slate-700 dark:bg-slate-900" ]
                                [ if profile.photoDataUrl /= "" then
                                    img [ src profile.photoDataUrl, alt (if english then "Photo of " ++ profile.displayName else "Zdjęcie: " ++ profile.displayName), class "max-h-96 w-full object-cover" ] []
                                  else text ""
                                , div [ class "flex flex-col gap-4 p-5 sm:p-8" ]
                                    [ h1 [ class "text-3xl font-bold" ] [ text profile.displayName ]
                                    , if profile.addressText /= "" then p [ class "m-0" ] [ text profile.addressText ] else text ""
                                    , if profile.phone /= "" then p [ class "m-0" ] [ a [ href ("tel:" ++ profile.phone), class "min-h-11 inline-flex items-center text-blue-700 underline dark:text-blue-300" ] [ text profile.phone ] ] else text ""
                                    , Html.node "div" [ class "public-profile-markdown leading-7", property "innerHTML" (Encode.string model.publicProfile.publicProfileMarkdownHtml) ] []
                                    , linkToDirectory
                                    ]
                                ]

                        Nothing ->
                            missing
        ]
