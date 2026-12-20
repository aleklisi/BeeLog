module Views.QueenRearing.Export exposing (exportView)

import Html exposing (..)
import Html.Attributes exposing (..)
import Html.Events exposing (..)
import I18n.Common exposing (CommonTranslations)
import Types.Core exposing (..)
import Types.Hive exposing (..)
import Views.QueenRearing.Shared as Shared
import Ui.Components as Ui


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
                    List.isEmpty model.data.queenRearingData.rearingBatches || model.shell.currentDate == ""

                reason =
                    if model.shell.currentDate == "" then
                        tr "Waiting for today's date." "Oczekiwanie na dzisiejszą datę."

                    else
                        tr "No batches available to export." "Brak serii do eksportu."
              in
              Ui.actionButton Ui.Primary
                [ onClick ExportQueenRearingSeries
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
                ]
                [ text (tr "Queen series CSV" "Serie matek CSV") ]
            , let
                data =
                    model.data.queenRearingData

                empty =
                    (List.isEmpty data.breederQueens && List.isEmpty data.starterColonies && List.isEmpty data.finisherColonies && List.isEmpty data.breedingFrames) || model.shell.currentDate == ""

                reason =
                    if model.shell.currentDate == "" then
                        tr "Waiting for today's date." "Oczekiwanie na dzisiejszą datę."

                    else
                        tr "No breeding resources available to export." "Brak zasobów hodowlanych do eksportu."
              in
              Ui.actionButton Ui.Primary
                [ onClick ExportQueenRearingResources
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
                ]
                [ text (tr "Breeding resources CSV" "Zasoby hodowlane CSV") ]
            ]
        ]
