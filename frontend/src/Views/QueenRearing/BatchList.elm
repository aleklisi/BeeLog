module Views.QueenRearing.BatchList exposing (listView)

import Dict
import Html exposing (..)
import Html.Attributes exposing (..)
import Html.Events exposing (..)
import I18n.Common exposing (CommonTranslations)
import Json.Decode as Decode
import QueenRearing.Batches as Batches
import QueenRearing.Dates as Dates
import QueenRearing.Occupancy as Occupancy
import QueenRearing.Schedule as Schedule
import String
import Types.Core exposing (..)
import Types.QueenRearing as QueenRearing
import Ui.Components as Ui
import Views.QueenRearing.BatchDetail as BatchDetail
import Views.QueenRearing.Shared as Shared


listView : CommonTranslations -> Model -> Html Msg
listView t model =
    let
        tr =
            Shared.tr t

        inputBg =
            Shared.inputBg model

        inputColor =
            Shared.inputColor model

        inputBorder =
            Shared.inputBorder model

        fieldStyles =
            Shared.fieldStyles model

        input =
            Shared.input model

        actionButton =
            Shared.actionButton

        section =
            Shared.section model

        filteredBatches =
            Shared.filteredBatches model
    in
    div []
        [ section (tr "New batch" "Nowa seria")
            [ actionButton (tr "Create planned batch" "Utwórz zaplanowaną serię") CreatePlannedRearingBatch ]
        , section (tr "Batches" "Serie hodowlane")
            [ if List.isEmpty model.queenRearingData.rearingBatches then
                p [ attribute "data-testid" "qr-batches-empty" ] [ text (tr "No batches yet." "Brak serii.") ]

              else
                div []
                    [ div
                        [ class "flex flex-wrap items-center gap-3 mb-4"
                        , attribute "data-testid" "qr-batches-filter-bar"
                        ]
                        [ div [ class "flex-1 min-w-[200px]" ]
                            [ Html.input
                                [ type_ "text"
                                , value model.queenRearingBatchSearch
                                , onInput SetQueenRearingBatchSearch
                                , placeholder (tr "Search series or hive number…" "Szukaj po numerze serii lub ula…")
                                , attribute "aria-label" (tr "Search series by number or breeder queen hive" "Szukaj serii po numerze lub ulu matki")
                                , attribute "data-testid" "qr-batches-search-input"
                                , style "width" "100%"
                                , style "padding" "8px 12px"
                                , style "font-size" "14px"
                                , style "background" inputBg
                                , style "color" inputColor
                                , style "border" inputBorder
                                , style "border-radius" "6px"
                                , style "box-sizing" "border-box"
                                ]
                                []
                            ]
                        , div [ class "flex items-center gap-2" ]
                            [ label
                                [ class "text-sm font-medium"
                                , style "color" inputColor
                                ]
                                [ text (tr "Status:" "Status:") ]
                            , select
                                [ value model.queenRearingBatchStatusFilter
                                , onInput SetQueenRearingBatchStatusFilter
                                , attribute "aria-label" (tr "Filter by status" "Filtruj według statusu")
                                , attribute "data-testid" "qr-batches-status-filter"
                                , style "padding" "8px 12px"
                                , style "font-size" "14px"
                                , style "background" inputBg
                                , style "color" inputColor
                                , style "border" inputBorder
                                , style "border-radius" "6px"
                                , style "cursor" "pointer"
                                ]
                                [ option [ value "all" ] [ text (tr "All" "Wszystkie") ]
                                , option [ value "ZAPLANOWANA" ] [ text (tr "Planned" "Zaplanowana") ]
                                , option [ value "W_STARTERZE" ] [ text (tr "In starter" "W starterze") ]
                                , option [ value "W_FINISHERZE" ] [ text (tr "In finisher" "W finisherze") ]
                                , option [ value "W_CIEPLARCE" ] [ text (tr "In incubator" "W inkubatorze") ]
                                , option [ value "ZAKONCZONA" ] [ text (tr "Completed" "Zakończona") ]
                                ]
                            , button
                                [ type_ "button"
                                , onClick ResetQueenRearingBatchFilters
                                , attribute "aria-label" (tr "Reset filters" "Resetuj filtry")
                                , attribute "data-testid" "qr-batches-reset-btn"
                                , class "qr-custom-btn px-3 py-2 text-sm font-medium rounded-md transition-colors cursor-pointer"
                                , style "background"
                                    (if model.darkMode then
                                        "#334155"

                                     else
                                        "#f1f5f9"
                                    )
                                , style "color"
                                    (if model.darkMode then
                                        "#e2e8f0"

                                     else
                                        "#334155"
                                    )
                                , style "border"
                                    (if model.darkMode then
                                        "1px solid #475569"

                                     else
                                        "1px solid #cbd5e1"
                                    )
                                ]
                                [ text (tr "Reset filters" "Resetuj filtry") ]
                            ]
                        ]
                    , if List.isEmpty filteredBatches then
                        div
                            [ attribute "data-testid" "qr-batches-no-results"
                            , class "p-8 text-center rounded-xl border border-dashed my-4"
                            , style "border-color"
                                (if model.darkMode then
                                    "#475569"

                                 else
                                    "#cbd5e1"
                                )
                            , style "background"
                                (if model.darkMode then
                                    "rgba(30, 41, 59, 0.4)"

                                 else
                                    "#f8fafc"
                                )
                            ]
                            [ p
                                [ class "text-base font-medium mb-3"
                                , style "color"
                                    (if model.darkMode then
                                        "#cbd5e1"

                                     else
                                        "#475569"
                                    )
                                ]
                                [ text (tr "No batches match the search criteria." "Brak serii spełniających kryteria.") ]
                            , button
                                [ type_ "button"
                                , onClick ResetQueenRearingBatchFilters
                                , attribute "data-testid" "qr-batches-no-results-reset"
                                , class "qr-custom-btn px-4 py-2 text-sm font-medium rounded-md transition-colors cursor-pointer bg-blue-600 hover:bg-blue-700 text-white"
                                ]
                                [ text (tr "Clear filters" "Wyczyść filtry") ]
                            ]

                      else
                        div [] (List.map (BatchDetail.batchView t model) filteredBatches)
                    ]
            ]
        ]
