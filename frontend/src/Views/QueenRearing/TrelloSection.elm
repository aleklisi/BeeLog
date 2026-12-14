module Views.QueenRearing.TrelloSection exposing (trelloSectionView)

import Html exposing (..)
import Html.Attributes exposing (..)
import Html.Events exposing (..)
import I18n.Common exposing (CommonTranslations)
import String
import Types.Core exposing (..)
import Types.QueenRearing as QueenRearing
import Views.QueenRearing.Shared as Shared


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
            String.trim model.trelloApiKey
                /= ""
                && String.trim model.trelloToken
                /= ""
                && String.trim model.trelloBoardId
                /= ""
                && String.trim model.trelloListId
                /= ""

        isExporting =
            model.trelloExportingBatchId == Just batch.id

        buttonLabel =
            if isExporting then
                tr "Exporting to Trello…" "Eksportowanie do Trello…"

            else
                tr "Export to Trello" "Exportuj do Trello"
    in
    div [ class "my-3 flex flex-wrap items-center gap-2", attribute "data-testid" ("qr-trello-section-" ++ batch.id) ]
        ([ button
            [ type_ "button"
            , onClick (ExportBatchToTrello batch.id)
            , disabled isExporting
            , attribute "data-testid" ("qr-export-trello-" ++ batch.id)
            , class "qr-custom-btn px-3 py-1.5 text-sm font-medium rounded-md bg-blue-600 hover:bg-blue-700 text-white cursor-pointer disabled:opacity-50"
            , style "background-color" "#2563eb"
            , style "color" "#ffffff"
            ]
            [ text buttonLabel ]
         ]
            ++ (if not trelloConfigured then
                    [ button
                        [ type_ "button"
                        , onClick (NavigateTo SettingsView)
                        , attribute "data-testid" "qr-trello-unconfigured"
                        , class "qr-custom-btn px-3 py-1.5 text-xs font-medium rounded-md border border-slate-300 dark:border-slate-600 text-slate-700 dark:text-slate-300 cursor-pointer"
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
