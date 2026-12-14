module Views.QueenRearing.Analytics exposing (analyticsView)

import Html exposing (..)
import Html.Attributes exposing (..)
import Html.Events exposing (..)
import I18n.Common exposing (CommonTranslations)
import QueenRearing.Analytics as Analytics
import String
import Types.Core exposing (..)
import Types.Hive exposing (..)
import Views.QueenRearing.Shared as Shared


analyticsView : CommonTranslations -> Model -> Html Msg
analyticsView t model =
    let
        tr =
            Shared.tr t

        inputBg =
            Shared.inputBg model

        inputColor =
            Shared.inputColor model

        inputBorder =
            Shared.inputBorder model

        input =
            Shared.input model

        section =
            Shared.section model

        sortedBatches =
            Shared.sortedBatches model
    in
    let
        analyticsFilter =
            { startDate = model.queenRearingAnalyticsStartDate
            , endDate = model.queenRearingAnalyticsEndDate
            , breederQueenId = model.queenRearingAnalyticsBreederId
            }

        summary =
            Analytics.calculateOutcomeSummary analyticsFilter sortedBatches

        cardStyle =
            if model.darkMode then
                "rounded-xl border border-slate-700 bg-slate-800/70 p-4 text-slate-100"

            else
                "rounded-xl border border-slate-200 bg-slate-50 p-4 text-slate-900"

        mutedTextStyle =
            if model.darkMode then
                "text-xs text-slate-400"

            else
                "text-xs text-slate-600"

        breederLabel breederId =
            model.queenRearingData.breederQueens
                |> List.filter (\q -> q.id == breederId)
                |> List.head
                |> Maybe.map (\q -> String.fromInt q.hiveNumber ++ " · " ++ q.breed ++ " " ++ q.line)
                |> Maybe.withDefault breederId

        renderRateCard testId ratioTestId titleText rate ratioDesc =
            let
                rateValueText =
                    case rate.percentage of
                        Just pct ->
                            Analytics.formatPercentage pct

                        Nothing ->
                            tr "no data" "brak danych"
            in
            div [ class cardStyle, attribute "data-testid" testId ]
                [ div
                    [ class
                        ("text-sm font-medium mb-1 "
                            ++ (if model.darkMode then
                                    "text-slate-300"

                                else
                                    "text-slate-600"
                               )
                        )
                    ]
                    [ text titleText ]
                , div [ class "text-2xl font-bold mb-1" ]
                    [ text rateValueText ]
                , div
                    [ class
                        ("text-sm font-mono mb-1 "
                            ++ (if model.darkMode then
                                    "text-emerald-400"

                                else
                                    "text-emerald-700"
                               )
                        )
                    , attribute "data-testid" ratioTestId
                    ]
                    [ text (String.fromInt rate.numerator ++ " / " ++ String.fromInt rate.denominator) ]
                , div [ class mutedTextStyle ]
                    [ text ratioDesc ]
                ]

        renderAnalyticsBatch batch =
            let
                graftDate =
                    String.left 10 (String.trim batch.graftedAt)
            in
            button
                [ type_ "button"
                , onClick (NavigateTo (QueenRearingBatchView batch.id))
                , attribute "data-testid" ("qr-analytics-batch-" ++ batch.id)
                , class
                    ("qr-custom-btn w-full text-left rounded-lg border p-3 transition-colors cursor-pointer flex flex-wrap items-center justify-between gap-2 "
                        ++ (if model.darkMode then
                                "border-slate-700 bg-slate-800/60 hover:bg-slate-800 text-slate-100"

                            else
                                "border-slate-200 bg-white hover:bg-slate-50 text-slate-900"
                           )
                    )
                ]
                [ div []
                    [ div [ class "font-semibold text-sm" ]
                        [ text (batch.number ++ " · " ++ breederLabel batch.breederQueenId) ]
                    , div [ class mutedTextStyle ]
                        [ text
                            (tr "Grafted: " "Data przełożenia: "
                                ++ (if graftDate == "" then
                                        "—"

                                    else
                                        graftDate
                                   )
                            )
                        ]
                    ]
                , div [ class "flex flex-wrap items-center gap-3 text-xs font-mono" ]
                    [ span [] [ text (tr "Grafts: " "Larwy: " ++ String.fromInt batch.graftCount) ]
                    , span [] [ text (tr "Accepted: " "Przyjęte: " ++ Maybe.withDefault "—" (Maybe.map String.fromInt batch.acceptedCount)) ]
                    , span [] [ text (tr "Emerged: " "Wygryzione: " ++ Maybe.withDefault "—" (Maybe.map String.fromInt batch.emergedCount)) ]
                    , span
                        [ class
                            (if model.darkMode then
                                "text-emerald-400 font-sans font-semibold"

                             else
                                "text-emerald-700 font-sans font-semibold"
                            )
                        ]
                        [ text (tr "Details →" "Szczegóły →") ]
                    ]
                ]

        filterInputStyle =
            [ style "padding" "8px 12px"
            , style "font-size" "14px"
            , style "background" inputBg
            , style "color" inputColor
            , style "border" inputBorder
            , style "border-radius" "6px"
            , style "box-sizing" "border-box"
            ]
    in
    section (tr "Queen Rearing Outcome Analytics" "Zestawienia skuteczności hodowli matek")
        [ div
            [ class "flex flex-wrap items-end gap-3 mb-4"
            , attribute "data-testid" "qr-analytics-filter-bar"
            ]
            [ div [ class "flex flex-col gap-1" ]
                [ label [ class "text-sm font-medium", style "color" inputColor ]
                    [ text (tr "From (graft date)" "Od (data przełożenia)") ]
                , Html.input
                    ([ type_ "date"
                     , value model.queenRearingAnalyticsStartDate
                     , onInput SetQueenRearingAnalyticsStartDate
                     , attribute "aria-label" (tr "From graft date" "Od daty przełożenia")
                     , attribute "data-testid" "qr-analytics-start-date"
                     ]
                        ++ filterInputStyle
                    )
                    []
                ]
            , div [ class "flex flex-col gap-1" ]
                [ label [ class "text-sm font-medium", style "color" inputColor ]
                    [ text (tr "To (graft date)" "Do (data przełożenia)") ]
                , Html.input
                    ([ type_ "date"
                     , value model.queenRearingAnalyticsEndDate
                     , onInput SetQueenRearingAnalyticsEndDate
                     , attribute "aria-label" (tr "To graft date" "Do daty przełożenia")
                     , attribute "data-testid" "qr-analytics-end-date"
                     ]
                        ++ filterInputStyle
                    )
                    []
                ]
            , div [ class "flex flex-col gap-1 min-w-[200px] flex-1" ]
                [ label [ class "text-sm font-medium", style "color" inputColor ]
                    [ text (tr "Breeder queen" "Matka reproduktorka") ]
                , select
                    ([ value model.queenRearingAnalyticsBreederId
                     , onInput SetQueenRearingAnalyticsBreederId
                     , attribute "aria-label" (tr "Filter by breeder queen" "Filtruj według matki reproduktorki")
                     , attribute "data-testid" "qr-analytics-breeder-filter"
                     ]
                        ++ filterInputStyle
                    )
                    (option [ value "all" ] [ text (tr "All breeder queens" "Wszystkie reproduktorki") ]
                        :: List.map
                            (\queen ->
                                let
                                    inactiveSuffix =
                                        if queen.active then
                                            ""

                                        else
                                            tr " (inactive)" " (nieaktywna)"
                                in
                                option [ value queen.id ]
                                    [ text (String.fromInt queen.hiveNumber ++ " · " ++ queen.breed ++ " " ++ queen.line ++ inactiveSuffix) ]
                            )
                            model.queenRearingData.breederQueens
                    )
                ]
            , button
                [ type_ "button"
                , onClick ResetQueenRearingAnalyticsFilters
                , attribute "data-testid" "qr-analytics-reset-btn"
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
        , if summary.batchCount == 0 then
            div
                [ attribute "data-testid" "qr-analytics-empty"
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
                    [ class "text-base font-medium mb-2"
                    , style "color"
                        (if model.darkMode then
                            "#cbd5e1"

                         else
                            "#475569"
                        )
                    ]
                    [ text (tr "No data for the selected range." "Brak danych dla wybranego zakresu.") ]
                , p [ class mutedTextStyle ]
                    [ text (tr "Analytics include only completed batches matching the selected date range and breeder queen." "Zestawienia obejmują wyłącznie ukończone serie spełniające wybrany zakres dat i filtr reproduktorki.") ]
                ]

          else
            div [ class "space-y-4" ]
                [ div
                    [ class "grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-3"
                    , attribute "data-testid" "qr-analytics-summary"
                    ]
                    [ div [ class cardStyle, attribute "data-testid" "qr-analytics-batch-count" ]
                        [ div [ class mutedTextStyle ] [ text (tr "Completed batches" "Ukończone serie") ]
                        , div [ class "text-2xl font-bold mt-1" ] [ text (String.fromInt summary.batchCount) ]
                        ]
                    , div [ class cardStyle, attribute "data-testid" "qr-analytics-total-grafted" ]
                        [ div [ class mutedTextStyle ] [ text (tr "Grafted larvae" "Przełożone larwy") ]
                        , div [ class "text-2xl font-bold mt-1" ] [ text (String.fromInt summary.totalGrafted) ]
                        ]
                    , div [ class cardStyle, attribute "data-testid" "qr-analytics-total-accepted" ]
                        [ div [ class mutedTextStyle ] [ text (tr "Accepted cells" "Przyjęte mateczniki") ]
                        , div [ class "text-2xl font-bold mt-1" ] [ text (String.fromInt summary.totalAccepted) ]
                        ]
                    , div [ class cardStyle, attribute "data-testid" "qr-analytics-total-emerged" ]
                        [ div [ class mutedTextStyle ] [ text (tr "Emerged queens" "Wygryzione matki") ]
                        , div [ class "text-2xl font-bold mt-1" ] [ text (String.fromInt summary.totalEmerged) ]
                        ]
                    ]
                , div
                    [ class "grid grid-cols-1 md:grid-cols-2 gap-3"
                    , attribute "data-testid" "qr-analytics-rates"
                    ]
                    [ renderRateCard
                        "qr-analytics-acceptance-rate"
                        "qr-analytics-acceptance-ratio"
                        (tr "Acceptance rate" "Wskaźnik przyjęcia")
                        summary.acceptanceRate
                        (tr "Accepted cells / Grafted larvae (batches with both values)" "Przyjęte mateczniki / Przełożone larwy (z serii z obydwoma danymi)")
                    , renderRateCard
                        "qr-analytics-emergence-rate"
                        "qr-analytics-emergence-ratio"
                        (tr "Emergence rate" "Wskaźnik wygryzień")
                        summary.emergenceRate
                        (tr "Emerged queens / Accepted cells (batches with both values)" "Wygryzione matki / Przyjęte mateczniki (z serii z obydwoma danymi)")
                    ]
                , div [ attribute "data-testid" "qr-analytics-batches", class "space-y-2" ]
                    (h4 [ class "text-sm font-semibold mb-2 mt-4" ]
                        [ text (tr "Included batches" "Uwzględnione serie") ]
                        :: List.map renderAnalyticsBatch summary.batches
                    )
                ]
        ]
