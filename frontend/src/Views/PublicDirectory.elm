module Views.PublicDirectory exposing (publicDirectoryView)

import Html exposing (..)
import Html.Attributes exposing (..)
import Html.Events exposing (..)
import I18n.Common exposing (CommonTranslations)
import ApiaryMap
import Types.Core exposing (..)
import Types.Language exposing (..)
import Ui.Components as Ui

publicDirectoryView : Model -> Html Msg
publicDirectoryView model =
    let
        english = model.shell.language == EN

        excerpt description =
            let
                plain = description |> String.replace "#" "" |> String.replace "*" "" |> String.replace "`" ""
            in
            if String.length plain > 180 then String.left 180 plain ++ "…" else plain

        profileCard profile =
            a [ href ("/" ++ profile.slug), attribute "data-public-path" ("/" ++ profile.slug), class "flex min-h-28 gap-4 rounded-lg border border-slate-200 bg-white p-4 text-inherit no-underline shadow-sm hover:border-blue-400 dark:border-slate-700 dark:bg-slate-900", attribute "data-testid" "public-directory-card" ]
                [ if profile.photoDataUrl /= "" then img [ src profile.photoDataUrl, alt "", width 80, height 80, class "size-20 shrink-0 rounded-lg object-cover" ] [] else text ""
                , div [ class "min-w-0" ]
                    [ h2 [ class "mb-1 mt-0 text-lg font-semibold text-slate-900 dark:text-slate-100" ] [ text profile.displayName ]
                    , p [ class "my-1 text-sm text-slate-700 dark:text-slate-300" ] [ text (excerpt profile.descriptionMarkdown) ]
                    , if profile.addressText /= "" then p [ class "my-1 text-sm text-slate-600 dark:text-slate-400" ] [ text profile.addressText ] else text ""
                    ]
                ]

        loadingContent =
            p [ attribute "role" "status", attribute "aria-live" "polite" ] [ text (if english then "Loading apiaries…" else "Ładowanie pasiek…") ]

        errorContent error =
            div [ attribute "role" "alert" ] [ p [] [ text error ], Ui.actionButton Ui.Secondary [ onClick (NavigatePublicPath "/nasze-pasieki") ] [ text (if english then "Retry" else "Ponów") ] ]

        emptyContent =
            p [ class "rounded-lg bg-slate-100 p-6 text-center dark:bg-slate-800", attribute "data-testid" "public-directory-empty" ] [ text (if english then "No published apiary profiles yet. Please check back later." else "Nie ma jeszcze opublikowanych profili. Zajrzyj ponownie później.") ]

        directoryList =
            div [ class "grid gap-3 lg:grid-cols-2", attribute "data-testid" "public-directory-list" ] (List.map profileCard model.publicProfile.publicDirectory)

        mapTotal =
            List.length model.publicProfile.publicDirectoryMapLocations + model.publicProfile.publicDirectoryMapPending + model.publicProfile.publicDirectoryMapFailed

        mapPanel =
            div [ class "flex flex-col gap-2", attribute "data-testid" "public-directory-map-panel" ]
                [ h2 [ class "m-0 text-xl font-semibold" ] [ text (if english then "Apiaries on the map" else "Pasieki na mapie") ]
                , div
                    [ id "public-directory-map"
                    , attribute "role" "region"
                    , attribute "aria-label" (if english then "Map of apiary locations" else "Mapa lokalizacji pasiek")
                    , tabindex 0
                    , attribute "data-testid" "public-directory-map"
                    ]
                    []
                , p [ class "m-0 text-sm text-slate-700 dark:text-slate-300", attribute "aria-live" "polite", attribute "data-testid" "public-directory-map-status" ]
                    [ text (ApiaryMap.statusText { english = english, total = mapTotal, located = List.length model.publicProfile.publicDirectoryMapLocations, pending = model.publicProfile.publicDirectoryMapPending, failed = model.publicProfile.publicDirectoryMapFailed }) ]
                , p [ class "m-0 text-xs text-slate-500 dark:text-slate-400", attribute "data-testid" "public-directory-map-geocoding-note" ]
                    [ text (if english then "Addresses are geocoded with OpenStreetMap/Nominatim and cached in your browser." else "Adresy są geokodowane przez OpenStreetMap/Nominatim i zapisywane w pamięci przeglądarki.") ]
                , p [ class "m-0 text-xs text-slate-500 dark:text-slate-400" ]
                    [ text (if english then "Map data: " else "Dane mapy: ")
                    , a [ href "https://www.openstreetmap.org/copyright", target "_blank", rel "noopener noreferrer", class "underline", attribute "data-testid" "public-directory-map-attribution" ] [ text "© OpenStreetMap contributors" ]
                    ]
                ]

        loadedContent =
            div [ class "flex flex-col gap-5" ]
                [ mapPanel
                , if List.isEmpty model.publicProfile.publicDirectory then emptyContent else directoryList
                ]
    in
    div [ class "mx-auto flex max-w-5xl flex-col gap-5 py-5", attribute "data-testid" "public-directory-page" ]
        [ h1 [ class "text-3xl font-bold" ] [ text (if english then "Our apiaries" else "Nasze pasieki") ]
        , p [ class "m-0" ] [ text (if english then "Discover published beekeeper profiles." else "Poznaj opublikowane profile pszczelarzy.") ]
        , if model.publicProfile.publicDirectoryLoading then
            loadingContent

          else
            case model.publicProfile.publicDirectoryError of
                Just error ->
                    errorContent error

                Nothing ->
                    loadedContent
        ]
