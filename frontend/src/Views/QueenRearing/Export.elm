module Views.QueenRearing.Export exposing (exportView)

import Html exposing (..)
import Html.Attributes exposing (..)
import Html.Events exposing (..)
import I18n.Common exposing (CommonTranslations)
import Types.Core exposing (..)
import Types.Hive exposing (..)
import Views.QueenRearing.Shared as Shared


exportView : CommonTranslations -> Model -> Html Msg
exportView t model =
    let
        tr =
            Shared.tr t

        section =
            Shared.section model
    in
    section (tr "Export" "Eksport")
        [ p [ class "mb-3 text-sm text-slate-600 dark:text-slate-300" ] [ text (tr "Download all queen rearing batches or breeding resources as CSV." "Pobierz wszystkie serie hodowlane lub zasoby hodowlane jako CSV.") ]
        , div [ class "flex flex-wrap gap-3" ]
            [ let
                empty =
                    List.isEmpty model.queenRearingData.rearingBatches || model.currentDate == ""

                reason =
                    if model.currentDate == "" then
                        tr "Waiting for today's date." "Oczekiwanie na dzisiejszą datę."

                    else
                        tr "No batches available to export." "Brak serii do eksportu."
              in
              button
                [ type_ "button"
                , onClick ExportQueenRearingSeries
                , disabled empty
                , attribute "aria-disabled"
                    (if empty then
                        "true"

                     else
                        "false"
                    )
                , attribute "aria-describedby" "qr-export-series-help"
                , title
                    (if empty then
                        reason

                     else
                        tr "Export all batches" "Eksportuj wszystkie serie"
                    )
                , attribute "data-testid" "qr-export-series"
                , class
                    ("qr-custom-btn min-h-11 rounded-md border px-4 py-2 font-medium focus-visible:outline focus-visible:outline-2 focus-visible:outline-offset-2 disabled:cursor-not-allowed disabled:opacity-60 "
                        ++ (if model.darkMode then
                                "border-slate-600 bg-slate-800 text-slate-100 hover:bg-slate-700"

                            else
                                "border-slate-300 bg-white text-slate-800 hover:bg-slate-50"
                           )
                    )
                ]
                [ text (tr "Queen series CSV" "Serie matek CSV") ]
            , let
                data =
                    model.queenRearingData

                empty =
                    (List.isEmpty data.breederQueens && List.isEmpty data.starterColonies && List.isEmpty data.finisherColonies && List.isEmpty data.breedingFrames) || model.currentDate == ""

                reason =
                    if model.currentDate == "" then
                        tr "Waiting for today's date." "Oczekiwanie na dzisiejszą datę."

                    else
                        tr "No breeding resources available to export." "Brak zasobów hodowlanych do eksportu."
              in
              button
                [ type_ "button"
                , onClick ExportQueenRearingResources
                , disabled empty
                , attribute "aria-disabled"
                    (if empty then
                        "true"

                     else
                        "false"
                    )
                , attribute "aria-describedby" "qr-export-resources-help"
                , title
                    (if empty then
                        reason

                     else
                        tr "Export all breeding resources" "Eksportuj wszystkie zasoby hodowlane"
                    )
                , attribute "aria-label" (tr "Download breeding resources CSV" "Pobierz CSV z zasobami hodowlanymi")
                , attribute "data-testid" "qr-export-resources"
                , class
                    ("qr-custom-btn min-h-11 rounded-md border px-4 py-2 font-medium focus-visible:outline focus-visible:outline-2 focus-visible:outline-offset-2 disabled:cursor-not-allowed disabled:opacity-60 "
                        ++ (if model.darkMode then
                                "border-slate-600 bg-slate-800 text-slate-100 hover:bg-slate-700"

                            else
                                "border-slate-300 bg-white text-slate-800 hover:bg-slate-50"
                           )
                    )
                ]
                [ text (tr "Breeding resources CSV" "Zasoby hodowlane CSV") ]
            ]
        ]
