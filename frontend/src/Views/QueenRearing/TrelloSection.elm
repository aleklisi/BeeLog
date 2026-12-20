module Views.QueenRearing.TrelloSection exposing (trelloSectionView)

import Html exposing (..)
import Html.Attributes exposing (..)
import Html.Events exposing (..)
import I18n.Common exposing (CommonTranslations)
import String
import Types.Core exposing (..)
import Types.QueenRearing as QueenRearing
import Views.QueenRearing.Shared as Shared
import Ui.Components as Ui


trelloSectionView : CommonTranslations -> Model -> QueenRearing.RepeatingBatch -> Html Msg
trelloSectionView t model batch =
    let
        tr =
            Shared.tr t

        section =
            Shared.section model
    in
    let
        trelloConfigured =
            String.trim model.config.trelloApiKey
                /= ""
                && String.trim model.config.trelloToken
                /= ""
                && String.trim model.config.trelloBoardId
                /= ""
                && String.trim model.config.trelloListId
                /= ""

        isExporting =
            model.queenRearing.trelloExportingBatchId == Just batch.id

        buttonLabel =
            if isExporting then
                tr "Exporting to Trello…" "Eksportowanie do Trello…"

            else
                tr "Export to Trello" "Exportuj do Trello"
    in
    div [ class "my-3 flex flex-wrap items-center gap-2", attribute "data-testid" ("qr-trello-section-" ++ batch.id) ]
        ([ Ui.actionButton Ui.Primary
            [ onClick (ExportBatchToTrello batch.id)
            , disabled isExporting
            , attribute "data-testid" ("qr-export-trello-" ++ batch.id)
            ]
            [ text buttonLabel ]
         ]
            ++ (if not trelloConfigured then
                    [ Ui.actionButton Ui.Secondary
                        [ onClick (NavigateTo SettingsView)
                        , attribute "data-testid" "qr-trello-unconfigured"
                        ]
                        [ text (tr "Configure Trello in Settings" "Skonfiguruj Trello w Ustawieniach") ]
                    ]

                else
                    []
               )
            ++ [ case batch.trelloCardUrl of
                    Just url ->
                        if String.trim url /= "" then
                            a
                                [ href url
                                , target "_blank"
                                , rel "noopener noreferrer"
                                , attribute "data-testid" ("qr-trello-card-link-" ++ batch.id)
                                , class "text-sm underline text-blue-600 dark:text-blue-400"
                                ]
                                [ text (tr "Open card in Trello ↗" "Otwórz kartę w Trello ↗") ]

                        else
                            text ""

                    Nothing ->
                        text ""
               ]
        )
