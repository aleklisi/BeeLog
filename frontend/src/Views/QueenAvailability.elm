module Views.QueenAvailability exposing (queenAvailabilityView)

import Html exposing (..)
import Html.Attributes exposing (..)
import Html.Events exposing (..)
import I18n.Common exposing (CommonTranslations)
import QueenRearing.Availability as Availability
import QueenRearing.Schedule as Schedule
import Types.Core exposing (Model, Msg(..), QueenRearingSubView(..))
import Ui.Components as Ui


queenAvailabilityView : CommonTranslations -> Model -> Html Msg
queenAvailabilityView t model =
    let
        english =
            t.isEnglish

        tText en pl =
            if english then
                en

            else
                pl

        missingLineLabel =
            tText "(no line)" "(brak linii)"

        availability =
            Availability.calculateLineAvailability
                { currentDate = model.shell.currentDate
                , startDate = model.queenRearing.queenRearingAvailabilityStartDate
                , endDate = model.queenRearing.queenRearingAvailabilityEndDate
                , hatchingToMatingDays = model.config.hatchingToMatingDays
                , selectedLines = model.queenRearing.queenRearingAvailabilitySelectedLines
                , missingLineLabel = missingLineLabel
                }
                model.data.queenRearingData.breederQueens
                model.data.queenRearingData.rearingBatches

        inputBg =
            if model.shell.darkMode then
                "#2a2a2a"

            else
                "white"

        inputColor =
            if model.shell.darkMode then
                "#e0e0e0"

            else
                "#333"

        inputBorder =
            if model.shell.darkMode then
                "1px solid #444"

            else
                "1px solid #ccc"

        filterInputStyle =
            [ style "padding" "8px 12px"
            , style "font-size" "14px"
            , style "background" inputBg
            , style "color" inputColor
            , style "border" inputBorder
            , style "border-radius" "6px"
            , style "box-sizing" "border-box"
            ]

        mutedTextClass =
            if model.shell.darkMode then
                "text-xs text-slate-400"

            else
                "text-xs text-slate-500"

        sectionClass =
            "mb-4 rounded-xl border p-4 shadow-sm "
                ++ (if model.shell.darkMode then
                        "border-slate-700 bg-slate-900 text-slate-100"

                    else
                        "border-slate-200 bg-white text-slate-900"
                   )

        secondaryBtnClass =
            "ui-btn ui-btn-secondary"

        statusLabel status =
            case status of
                Schedule.Planned ->
                    tText "Planned" "Zaplanowana"

                Schedule.InStarter ->
                    tText "In starter" "W starterze"

                Schedule.InFinisher ->
                    tText "In finisher" "W finisherze"

                Schedule.InIncubator ->
                    tText "In incubator" "W inkubatorze"

                Schedule.Completed ->
                    tText "Completed" "Zakończona"

        countSourceLabel src =
            case src of
                Availability.CountFromGraft ->
                    tText "grafted" "larwy"

                Availability.CountFromAccepted ->
                    tText "accepted" "przyjęte"

                Availability.CountFromEmerged ->
                    tText "emerged" "wygryzione"

        kindBadge kind =
            case kind of
                Availability.AvailabilityVirgin ->
                    span
                        [ class
                            ("inline-block rounded px-1.5 py-0.5 text-xs font-semibold "
                                ++ (if model.shell.darkMode then
                                        "bg-amber-900/50 text-amber-200"

                                    else
                                        "bg-amber-100 text-amber-800"
                                   )
                            )
                        ]
                        [ text (tText "Virgin (N)" "Nieunasienniona (N)") ]

                Availability.AvailabilityMated ->
                    span
                        [ class
                            ("inline-block rounded px-1.5 py-0.5 text-xs font-semibold "
                                ++ (if model.shell.darkMode then
                                        "bg-emerald-900/50 text-emerald-200"

                                    else
                                        "bg-emerald-100 text-emerald-800"
                                   )
                            )
                        ]
                        [ text (tText "Mated (UNC)" "Unasienniona (UNC)") ]

        rowKeyFor row =
            row.date ++ "|" ++ row.line

        renderDetail detail =
            div
                [ class
                    ("flex flex-wrap items-center justify-between gap-2 rounded-lg border px-3 py-2 text-xs "
                        ++ (if model.shell.darkMode then
                                "border-slate-700 bg-slate-800/70 text-slate-200"

                            else
                                "border-slate-200 bg-slate-50 text-slate-700"
                           )
                    )
                ]
                [ div [ class "flex flex-wrap items-center gap-2" ]
                    [ span [ class "font-semibold" ] [ text detail.batchNumber ]
                    , span [ class mutedTextClass ] [ text ("· " ++ statusLabel detail.status) ]
                    , case detail.breederHiveNumber of
                        Just hiveNum ->
                            span [ class mutedTextClass ]
                                [ text ("· " ++ tText "Hive #" "Ul #" ++ String.fromInt hiveNum) ]

                        Nothing ->
                            span [ class mutedTextClass ]
                                [ text ("· " ++ tText "No breeder hive" "Brak ula reproduktorki") ]
                    ]
                , div [ class "flex flex-wrap items-center gap-2" ]
                    [ kindBadge detail.kind
                    , span [ class "font-mono" ] [ text detail.date ]
                    , span [ class "font-semibold" ]
                        [ text (String.fromInt detail.count ++ " (" ++ countSourceLabel detail.countSource ++ ")") ]
                    ]
                ]

        renderRow row =
            let
                rKey =
                    rowKeyFor row

                isExpanded =
                    List.member rKey model.queenRearing.queenRearingAvailabilityExpandedRows

                rowBg =
                    if model.shell.darkMode then
                        "border-b border-slate-800 hover:bg-slate-800/50"

                    else
                        "border-b border-slate-200 hover:bg-slate-50"
            in
            [ tr [ class rowBg, attribute "data-testid" "qr-availability-row" ]
                [ td [ class "px-3 py-2.5 font-mono text-sm whitespace-nowrap" ]
                    [ text row.date ]
                , td [ class "px-3 py-2.5 text-sm font-medium" ]
                    [ text row.line ]
                , td [ class "px-3 py-2.5 text-right font-mono text-sm" ]
                    [ text (String.fromInt row.virginCount) ]
                , td [ class "px-3 py-2.5 text-right font-mono text-sm" ]
                    [ text (String.fromInt row.matedCount) ]
                , td [ class "px-3 py-2.5 text-right font-mono text-sm font-semibold" ]
                    [ text (String.fromInt row.totalCount) ]
                , td [ class "px-3 py-2.5 text-right whitespace-nowrap" ]
                    [ Ui.compactButton Ui.Secondary
                        [ type_ "button"
                        , onClick (ToggleQueenRearingAvailabilityRow rKey)
                        , attribute "aria-expanded"
                            (if isExpanded then
                                "true"

                             else
                                "false"
                            )
                        , attribute "data-testid" "qr-availability-row-toggle"
                        ]
                        [ text
                            (if isExpanded then
                                tText "Hide details ▲" "Ukryj szczegóły ▲"

                             else
                                tText "Details ▼" "Szczegóły ▼"
                            )
                        ]
                    ]
                ]
            , if isExpanded then
                tr
                    [ class
                        (if model.shell.darkMode then
                            "border-b border-slate-800 bg-slate-900/60"

                         else
                            "border-b border-slate-200 bg-slate-50/60"
                        )
                    , attribute "data-testid" "qr-availability-details"
                    ]
                    [ td [ colspan 6, class "px-3 py-3" ]
                        [ div [ class "space-y-2" ]
                            (List.map renderDetail row.details)
                        ]
                    ]

              else
                text ""
            ]

        renderEmptyState reason =
            let
                ( titleText, bodyText, showClearLines ) =
                    case reason of
                        Availability.AvailabilityNoCurrentDate ->
                            ( tText "Waiting for today's date." "Oczekiwanie na dzisiejszą datę."
                            , tText "Availability will be calculated once the local application date is available." "Dostępność zostanie wyliczona po ustaleniu lokalnej daty aplikacji."
                            , False
                            )

                        Availability.AvailabilityEmptyPastRange ->
                            ( tText "No future dates in the selected range." "Brak przyszłych terminów w wybranym zakresie."
                            , tText "Past dates are hidden. Choose a range that includes today or future days." "Daty przeszłe są ukryte. Wybierz zakres obejmujący dzień bieżący lub przyszłe dni."
                            , False
                            )

                        Availability.AvailabilityEmptyFiltered ->
                            ( tText "No availability for the selected lines." "Brak dostępności dla wybranych linii."
                            , tText "Try clearing the line filter or expanding the date range." "Wyczyść filtr linii lub rozszerz zakres dat."
                            , True
                            )

                        Availability.AvailabilityEmptyNoBatches ->
                            ( tText "No planned queens in this date range." "Brak zaplanowanych matek w tym zakresie."
                            , tText "Active non-completed batches with emergence or isolation dates will appear here." "Aktywne (niezakończone) serie z datą wygryzienia lub izolacji pojawią się tutaj."
                            , False
                            )
            in
            div
                [ attribute "data-testid" "qr-availability-empty"
                , class "p-8 text-center rounded-xl border border-dashed my-4"
                , style "border-color"
                    (if model.shell.darkMode then
                        "#475569"

                     else
                        "#cbd5e1"
                    )
                , style "background"
                    (if model.shell.darkMode then
                        "rgba(30, 41, 59, 0.4)"

                     else
                        "#f8fafc"
                    )
                ]
                [ p
                    [ class "text-base font-medium mb-2"
                    , style "color"
                        (if model.shell.darkMode then
                            "#cbd5e1"

                         else
                            "#475569"
                        )
                    ]
                    [ text titleText ]
                , p [ class (mutedTextClass ++ " mb-3") ] [ text bodyText ]
                , if showClearLines then
                    Ui.actionButton Ui.Primary
                        [ onClick ClearQueenRearingAvailabilityLines
                        , attribute "data-testid" "qr-availability-empty-clear-lines"
                        ]
                        [ text (tText "Show all lines" "Pokaż wszystkie linie") ]

                  else
                    text ""
                ]

        exportEmpty =
            List.isEmpty availability.rows || model.shell.currentDate == ""

        exportReason =
            if model.shell.currentDate == "" then
                tText "Waiting for today's date." "Oczekiwanie na dzisiejszą datę."

            else
                tText "No visible rows to export." "Brak danych do eksportu."
    in
    div [ attribute "data-testid" "qr-availability-view", class sectionClass ]
        [ div [ class "flex flex-wrap items-start justify-between gap-3 mb-4" ]
            [ div []
                [ h3 [ class "mt-0 mb-1 text-lg font-semibold" ]
                    [ text (tText "Daily Queen Line Availability" "Dostępność matek poszczególnych linii") ]
                , p [ class mutedTextClass ]
                    [ text (tText "Expected/planned virgin (N) and mated (UNC) queens by day and breeding line (without mortality tracking). Max range: 120 days." "Planowana/oczekiwana liczba matek nieunasiennionych (N) i unasiennionych (UNC) w podziale na dzień i linię (bez śledzenia śmiertelności). Maks. zakres: 120 dni.") ]
                ]
            , div [ class "flex flex-wrap items-center gap-2" ]
                [ Ui.backButton
                    [ attribute "data-testid" "qr-availability-back" ]
                    (SetQueenRearingSubView QRSubViewList)
                    (tText "← Batch list" "← Lista serii")
                , Ui.actionButton Ui.Primary
                    [ onClick ExportQueenRearingAvailability
                    , disabled exportEmpty
                    , attribute "aria-disabled"
                        (if exportEmpty then
                            "true"

                         else
                            "false"
                        )
                    , title
                        (if exportEmpty then
                            exportReason

                         else
                            tText "Export visible availability to CSV" "Eksportuj widoczną dostępność do CSV"
                        )
                    , attribute "data-testid" "qr-availability-export-csv"
                    ]
                    [ text (tText "Export CSV" "Eksportuj CSV") ]
                ]
            ]
        , div
            [ class "flex flex-wrap items-end gap-3 mb-4"
            , attribute "data-testid" "qr-availability-filter-bar"
            ]
            [ div [ class "flex flex-col gap-1" ]
                [ label [ for "qr-avail-start", class "text-sm font-medium", style "color" inputColor ]
                    [ text (tText "From" "Od") ]
                , Html.input
                    ([ id "qr-avail-start"
                     , type_ "date"
                     , value availability.range.startDate
                     , onInput SetQueenRearingAvailabilityStartDate
                     , attribute "aria-label" (tText "From date" "Data początkowa")
                     , attribute "data-testid" "qr-availability-start-date"
                     ]
                        ++ filterInputStyle
                    )
                    []
                ]
            , div [ class "flex flex-col gap-1" ]
                [ label [ for "qr-avail-end", class "text-sm font-medium", style "color" inputColor ]
                    [ text (tText "To" "Do") ]
                , Html.input
                    ([ id "qr-avail-end"
                     , type_ "date"
                     , value availability.range.endDate
                     , onInput SetQueenRearingAvailabilityEndDate
                     , attribute "aria-label" (tText "To date" "Data końcowa")
                     , attribute "data-testid" "qr-availability-end-date"
                     ]
                        ++ filterInputStyle
                    )
                    []
                ]
            , Ui.actionButton Ui.Secondary
                [ onClick ResetQueenRearingAvailabilityFilters
                , attribute "data-testid" "qr-availability-reset-btn"
                ]
                [ text (tText "Reset (30 days)" "Resetuj (30 dni)") ]
            ]
        , case model.queenRearing.queenRearingAvailabilityRangeNotice of
            Just notice ->
                if notice.wasClamped || notice.wasNormalized then
                    div
                        [ attribute "data-testid" "qr-availability-range-notice"
                        , class
                            ("mb-4 rounded-lg border px-3 py-2 text-xs "
                                ++ (if model.shell.darkMode then
                                        "border-amber-700 bg-amber-900/30 text-amber-200"

                                    else
                                        "border-amber-300 bg-amber-50 text-amber-900"
                                   )
                            )
                        ]
                        [ text
                            (if notice.wasClamped && notice.wasNormalized then
                                tText "Date range adjusted: end date matched start date and was capped at 120 days." "Zakres dat dostosowany: data końcowa została wyrównana do początkowej i ograniczona do 120 dni."

                             else if notice.wasClamped then
                                tText "Maximum range is 120 days; end date was capped." "Maksymalny zakres to 120 dni; data końcowa została ograniczona."

                             else
                                tText "End date was earlier than start date and was adjusted to match start date." "Data końcowa była wcześniejsza niż początkowa i została do niej wyrównana."
                            )
                        ]

                else
                    text ""

            Nothing ->
                text ""
        , if not (List.isEmpty availability.availableLines) then
            div [ class "mb-4", attribute "data-testid" "qr-availability-line-filters" ]
                [ div [ class "flex flex-wrap items-center justify-between gap-2 mb-2" ]
                    [ span [ class "text-sm font-medium" ]
                        [ text (tText "Filter by breeding line (empty = all)" "Filtruj linie hodowlane (brak wyboru = wszystkie)") ]
                    , if not (List.isEmpty model.queenRearing.queenRearingAvailabilitySelectedLines) then
                        button
                            [ type_ "button"
                            , onClick ClearQueenRearingAvailabilityLines
                            , attribute "data-testid" "qr-availability-clear-lines"
                            , class "text-xs font-medium underline cursor-pointer text-emerald-700 dark:text-emerald-400 focus-visible:outline focus-visible:outline-2 focus-visible:outline-offset-2"
                            ]
                            [ text (tText "Clear line filter" "Wyczyść filtr linii") ]

                      else
                        text ""
                    ]
                , div [ class "flex flex-wrap gap-2" ]
                    (List.map
                        (\line ->
                            let
                                selected =
                                    List.member line model.queenRearing.queenRearingAvailabilitySelectedLines
                            in
                            button
                                [ type_ "button"
                                , onClick (ToggleQueenRearingAvailabilityLine line)
                                , attribute "aria-pressed"
                                    (if selected then
                                        "true"

                                     else
                                        "false"
                                    )
                                , attribute "data-testid" "qr-availability-line-chip"
                                , attribute "data-line" line
                                , class
                                    ("ui-btn ui-btn-sm "
                                        ++ (if selected then
                                                "ui-btn-primary"

                                            else
                                                "ui-btn-secondary"
                                           )
                                    )
                                ]
                                [ text line ]
                        )
                        availability.availableLines
                    )
                ]

          else
            text ""
        , case availability.emptyReason of
            Just reason ->
                renderEmptyState reason

            Nothing ->
                div [ class "overflow-x-auto rounded-lg border border-slate-200 dark:border-slate-700" ]
                    [ table
                        [ class "w-full border-collapse text-left"
                        , attribute "data-testid" "qr-availability-table"
                        ]
                        [ thead
                            [ class
                                (if model.shell.darkMode then
                                    "bg-slate-800 text-slate-200"

                                 else
                                    "bg-slate-100 text-slate-700"
                                )
                            ]
                            [ tr []
                                [ th [ class "px-3 py-2.5 text-xs font-semibold uppercase tracking-wide" ]
                                    [ text (tText "Date" "Data") ]
                                , th [ class "px-3 py-2.5 text-xs font-semibold uppercase tracking-wide" ]
                                    [ text (tText "Line" "Linia") ]
                                , th [ class "px-3 py-2.5 text-right text-xs font-semibold uppercase tracking-wide" ]
                                    [ text (tText "Virgin (N)" "(N)") ]
                                , th [ class "px-3 py-2.5 text-right text-xs font-semibold uppercase tracking-wide" ]
                                    [ text (tText "Mated (UNC)" "(UNC)") ]
                                , th [ class "px-3 py-2.5 text-right text-xs font-semibold uppercase tracking-wide" ]
                                    [ text (tText "Total" "Suma") ]
                                , th [ class "px-3 py-2.5 text-right text-xs font-semibold uppercase tracking-wide" ]
                                    [ text (tText "Batches" "Serie") ]
                                ]
                            ]
                        , tbody [] (List.concatMap renderRow availability.rows)
                        ]
                    ]
        ]
