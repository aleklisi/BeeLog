module Views.Performance exposing (performanceView)

import Dict
import Html exposing (Html, button, div, h2, h3, label, option, p, select, span, table, tbody, td, text, th, thead, tr)
import Html.Attributes exposing (attribute, class, selected, type_, value)
import Html.Events exposing (onClick, onInput)
import Html.Lazy
import Performance as Metrics
import Types.Core exposing (..)
import Types.Hive exposing (..)
import Types.Language exposing (..)
import I18n.Common exposing (CommonTranslations)
import Ui.Components as Ui


performanceView : CommonTranslations -> Model -> Html Msg
performanceView translations model =
    let
        english = model.shell.language == EN
        fingerprint = Metrics.dataFingerprint model.data.apiaries (Dict.toList model.data.notesByHive) model.data.queenRearingData
        cacheKey = Metrics.cacheKey fingerprint (if model.performance.performanceTab == "series" then Metrics.SeriesTab else Metrics.ApiariesTab) (parsePeriod model.performance.performancePeriod) model.shell.language
    in
    Html.Lazy.lazy2 (\_ current -> body translations current) cacheKey model


body : CommonTranslations -> Model -> Html Msg
body _ model =
    let
        english = model.shell.language == EN
        period = parsePeriod model.performance.performancePeriod
        apiaryRows = Metrics.apiaryMetrics model.shell.currentDate period (List.filter (\apiary -> apiary.apiaryType == "trutowisko") model.data.apiaries) (Dict.toList model.data.notesByHive)
        series = Metrics.seriesMetrics model.shell.currentDate period model.data.queenRearingData
        selectedRows =
            case model.performance.performanceApiaryId of
                Just apiaryId -> List.filter (\row -> row.apiary.id == apiaryId) apiaryRows
                Nothing -> apiaryRows
        noCurrentPeriod =
            if model.performance.performanceTab == "series" then
                not (List.isEmpty model.data.queenRearingData.rearingBatches) && series.batchCount == 0
            else
                not (List.isEmpty selectedRows) && List.all (\row -> Maybe.withDefault 0 row.notesInPeriod == 0) selectedRows
        hasRows = if model.performance.performanceTab == "series" then series.batchCount > 0 else not (List.isEmpty selectedRows)
        periodControl =
            label [ class "flex flex-col gap-1 text-sm font-medium text-slate-700 dark:text-slate-200" ]
                [ text (if english then "Period" else "Okres")
                , select [ value model.performance.performancePeriod, onInput SetPerformancePeriod, attribute "aria-label" (if english then "Analysis period" else "Okres analizy"), class "min-h-11 rounded border border-slate-300 bg-white px-3 text-slate-900 dark:border-slate-600 dark:bg-slate-800 dark:text-white" ]
                    [ option [ value "last30", selected (model.performance.performancePeriod == "last30") ] [ text (if english then "Last 30 days" else "Ostatnie 30 dni") ]
                    , option [ value "last90", selected (model.performance.performancePeriod == "last90") ] [ text (if english then "Last 90 days" else "Ostatnie 90 dni") ]
                    , option [ value "currentSeason", selected (model.performance.performancePeriod == "currentSeason") ] [ text ((if english then "Season " else "Sezon ") ++ String.left 4 model.shell.currentDate) ]
                    , option [ value "allTime", selected (model.performance.performancePeriod == "allTime") ] [ text (if english then "All time" else "Cały czas") ]
                    ]
                ]
        tabs =
            div [ class "flex flex-wrap gap-2" ]
                [ tabButton english "apiaries" model.performance.performanceTab (if english then "Apiaries" else "Pasieczyska")
                , tabButton english "series" model.performance.performanceTab (if english then "Queen rearing series" else "Serie hodowlane")
                ]
        emptyMessage =
            if not model.data.apiariesLoaded && model.performance.performanceTab == "apiaries" then
                if english then "Loading apiaries…" else "Wczytywanie pasieczysk…"
            else if model.performance.performanceTab == "series" && List.isEmpty model.data.queenRearingData.rearingBatches then
                if english then "No queen rearing series to analyze." else "Brak serii hodowlanych do analizy."
            else if model.performance.performanceTab == "apiaries" && List.isEmpty model.data.apiaries then
                if english then "No mating apiaries to analyze." else "Brak trutowisk do analizy."
            else if noCurrentPeriod then
                if english then "No time-based data for this period. Try a wider period." else "Brak danych czasowych w tym okresie. Wybierz szerszy zakres."
            else
                ""
        partialLegend =
            div [ class "rounded border border-amber-300 bg-amber-50 p-3 text-sm text-amber-900 dark:border-amber-700 dark:bg-amber-950 dark:text-amber-100", attribute "role" "note" ]
                [ text (if english then "Notes are partial and include only notes already loaded for mating apiaries. B = queenless, M = capped queen cell, N = unmated queen, UNC = mated and laying, P = empty. Rates use all mating hives, including P." else "Notatki są częściowe i obejmują tylko już wczytane notatki pasieczysk weselnych. B = bezmatek, M = matecznik, N = matka nieunasienniona, UNC = matka unasienniona i czerwiąca, P = pusty ulik. Skuteczność uwzględnia wszystkie uliki, także P.") ]
        content =
            if model.performance.performanceTab == "series" then
                seriesContent english series
            else
                apiaryContent english model.shell.currentDate period selectedRows
        periodNotice =
            if noCurrentPeriod && hasRows then
                [ p [ class "rounded border border-amber-300 bg-amber-50 p-3 text-sm text-amber-900 dark:border-amber-700 dark:bg-amber-950 dark:text-amber-100", attribute "role" "status", attribute "data-testid" "performance-period-empty" ] [ text (if english then "No time-based data for this period. Current state metrics remain visible; try a wider period." else "Brak danych czasowych w tym okresie. Metryki bieżącego stanu są nadal widoczne; wybierz szerszy zakres.") ] ]
            else
                []
        exportButton =
            if hasRows && model.shell.currentDate /= "" then
                [ button [ type_ "button", onClick ExportPerformanceCsv, class "min-h-11 rounded border border-emerald-700 bg-emerald-700 px-4 py-2 font-semibold text-white hover:bg-emerald-800 focus-visible:outline focus-visible:outline-2 focus-visible:outline-offset-2", attribute "aria-label" (if english then "Export current performance view as CSV" else "Eksportuj bieżący widok wydajności do CSV"), attribute "data-testid" "performance-export-csv" ] [ text (if english then "Export CSV" else "Eksport CSV") ] ]
            else
                []
    in
    div [ class "space-y-5", attribute "data-testid" "performance-view" ]
        [ div [ class "flex flex-wrap items-center justify-between gap-3", attribute "aria-busy" (if not model.data.apiariesLoaded && model.performance.performanceTab == "apiaries" then "true" else "false") ]
            [ div [ class "flex flex-wrap items-center gap-3" ]
                [ Ui.backButton [] (NavigateBack ApiariesView) (if english then "← Back" else "← Powrót")
                , h2 [ class "text-2xl font-semibold text-slate-900 dark:text-white" ] [ text (if english then "Performance" else "Wydajność") ]
                ]
            , div [ class "flex flex-wrap items-end gap-3" ] (periodControl :: exportButton)
            ]
        , tabs
        , if model.performance.performanceTab == "apiaries" then partialLegend else text ""
        , div [] periodNotice
        , if not hasRows then
            p [ class "rounded border border-slate-200 bg-white p-5 text-slate-700 dark:border-slate-700 dark:bg-slate-900 dark:text-slate-200", attribute "role" "status", attribute "data-testid" "performance-empty" ] [ text emptyMessage ]
          else
            content
        ]


tabButton : Bool -> String -> String -> String -> Html Msg
tabButton english tab activeTab labelText =
    let
        isActive =
            tab == activeTab
    in
    button
        [ type_ "button"
        , onClick (SetPerformanceTab tab)
        , class ("min-h-11 rounded px-4 py-2 font-medium focus-visible:outline focus-visible:outline-2 focus-visible:outline-offset-2 transition-colors cursor-pointer "
            ++ (if isActive then
                    "bg-emerald-700 text-white shadow-sm"
                else if english then
                    "bg-emerald-100 text-emerald-800 hover:bg-emerald-200 border border-emerald-300 dark:bg-emerald-900/30 dark:text-emerald-300 dark:hover:bg-emerald-900/50 dark:border-emerald-800"
                else
                    "bg-emerald-100 text-emerald-800 hover:bg-emerald-200 border border-emerald-300 dark:bg-emerald-900/30 dark:text-emerald-300 dark:hover:bg-emerald-900/50 dark:border-emerald-800"
            )
        )
        , attribute "aria-pressed" (if isActive then "true" else "false")
        , attribute "data-testid" ("performance-tab-" ++ tab)
        ]
        [ text labelText ]


apiaryContent : Bool -> String -> Metrics.Period -> List Metrics.ApiaryMetrics -> Html Msg
apiaryContent english today period rows =
    let
        allUliki = List.concatMap (.apiary >> .uliki) rows
        ins = Metrics.inseminationMetrics today period allUliki
        f maybe = maybe |> Maybe.map (\number -> String.fromFloat (toFloat (round (number * 10)) / 10)) |> Maybe.withDefault (if english then "no data" else "brak danych")
        completenessPct =
            if ins.totalUliki == 0 then
                "0"
            else
                String.fromInt (round (toFloat (ins.totalUliki - ins.withoutIntroDateCount) * 100 / toFloat ins.totalUliki))
    in
    div [ class "space-y-6" ]
        [ div [ class "overflow-x-auto rounded border border-slate-200 dark:border-slate-700" ]
            [ table [ class "min-w-[1050px] w-full border-collapse text-left text-sm" ]
                [ thead [ class "bg-slate-100 text-slate-800 dark:bg-slate-800 dark:text-slate-100" ]
                    [ tr [] (List.map (\heading -> th [ class "whitespace-nowrap p-3" ] [ text heading ]) (if english then [ "Apiary", "Hives", "Mating hives", "B / M / N / UNC / P / PNU / PUNC", "Attention", "Mating success", "Notes in period*", "Last note*", "Notes per hive*" ] else [ "Pasieczysko", "Ule", "Uliki", "B / M / N / UNC / P / PNU / PUNC", "Uwaga", "Skuteczność unasiennienia", "Notatki w okresie*", "Ostatnia notatka*", "Notatki na ulik*" ])) ]
                , tbody [] (List.map (apiaryRow english) rows)
                ]
            ]
        , div [ class "space-y-4 rounded border border-slate-200 bg-white p-4 dark:border-slate-700 dark:bg-slate-900", attribute "data-testid" "insemination-analysis-section" ]
            [ h3 [ class "text-lg font-semibold text-slate-900 dark:text-white" ] [ text (if english then "Insemination Time Analysis" else "Analiza czasu unasienniania") ]
            , div [ class "grid grid-cols-1 gap-3 sm:grid-cols-3" ]
                [ div [ class "rounded border border-slate-200 p-3 dark:border-slate-700", attribute "data-testid" "avg-time-to-insemination" ]
                    [ p [ class "text-xs text-slate-600 dark:text-slate-300" ] [ text (if english then "Average time to insemination" else "Średni czas do unasiennienia") ]
                    , p [ class "mt-1 text-xl font-semibold text-slate-900 dark:text-white" ]
                        [ text
                            (case ins.averageTimeToInseminationDays of
                                Just avg ->
                                    f (Just avg) ++ (if english then " days" else " dni")
                                Nothing ->
                                    if english then "no data" else "brak danych"
                            )
                        ]
                    ]
                , div [ class "rounded border border-slate-200 p-3 dark:border-slate-700" ]
                    [ p [ class "text-xs text-slate-600 dark:text-slate-300" ] [ text (if english then "Overall insemination rate (M, N, UNC)" else "Ogólna skuteczność (M, N, UNC)") ]
                    , p [ class "mt-1 text-xl font-semibold text-slate-900 dark:text-white" ]
                        [ text
                            (case ins.overallInseminationRate of
                                Just rateVal ->
                                    f (Just rateVal) ++ "%"
                                Nothing ->
                                    if english then "no data" else "brak danych"
                            )
                        ]
                    ]
                , div [ class "rounded border border-slate-200 p-3 dark:border-slate-700", attribute "data-testid" "intro-date-completeness" ]
                    [ p [ class "text-xs text-slate-600 dark:text-slate-300" ] [ text (if english then "Introduction date completeness" else "Kompletność dat podłożenia") ]
                    , p [ class "mt-1 text-xl font-semibold text-slate-900 dark:text-white" ]
                        [ text (String.fromInt (ins.totalUliki - ins.withoutIntroDateCount) ++ " / " ++ String.fromInt ins.totalUliki ++ " (" ++ completenessPct ++ "%)") ]
                    , if ins.withoutIntroDateCount > 0 then
                        p [ class "mt-1 text-xs text-amber-700 dark:text-amber-300" ]
                            [ text
                                (if english then
                                    String.fromInt ins.withoutIntroDateCount ++ " hives without introduction date (excluded from time buckets)"
                                 else
                                    String.fromInt ins.withoutIntroDateCount ++ " ulików bez daty podłożenia (wykluczone z przedziałów czasowych)"
                                )
                            ]
                      else
                        text ""
                    ]
                ]
            , div [ class "overflow-x-auto" ]
                [ table [ class "min-w-[650px] w-full border-collapse text-left text-sm", attribute "data-testid" "insemination-buckets-table" ]
                    [ thead [ class "bg-slate-100 text-slate-800 dark:bg-slate-800 dark:text-slate-100" ]
                        [ tr []
                            (List.map (\heading -> th [ class "whitespace-nowrap p-2" ] [ text heading ])
                                (if english then
                                    [ "Time since introduction", "Active (M/N/UNC)", "Inseminated (UNC)", "Overdue (M/N >30d)", "Success rate", "Distribution" ]
                                 else
                                    [ "Czas od podłożenia", "Aktywne (M/N/UNC)", "Unasiennione (UNC)", "Przeterminowane (M/N >30d)", "Skuteczność", "Rozkład" ]
                                )
                            )
                        ]
                    , tbody [] (List.map (bucketRow english) ins.buckets)
                    ]
                ]
            ]
        ]


bucketRow : Bool -> Metrics.BucketMetrics -> Html Msg
bucketRow english b =
    let
        rateText =
            case b.successRate of
                Just r ->
                    String.fromFloat (toFloat (round (r * 10)) / 10) ++ "%"
                Nothing ->
                    if english then "no data" else "brak danych"
        total = max 1 b.totalActive
        inProgress = max 0 (b.totalActive - b.matedCount - b.overdueCount)
        matedPct = String.fromFloat (toFloat b.matedCount * 100 / toFloat total) ++ "%"
        overduePct = String.fromFloat (toFloat b.overdueCount * 100 / toFloat total) ++ "%"
        inProgressPct = String.fromFloat (toFloat inProgress * 100 / toFloat total) ++ "%"
    in
    tr [ class "border-t border-slate-200 text-slate-800 dark:border-slate-700 dark:text-slate-100" ]
        [ td [ class "p-2 font-medium" ] [ text (Metrics.bucketLabel english b.bucket) ]
        , td [ class "p-2" ] [ text (String.fromInt b.totalActive) ]
        , td [ class "p-2 text-emerald-700 dark:text-emerald-400 font-medium" ] [ text (String.fromInt b.matedCount) ]
        , td [ class "p-2 text-red-700 dark:text-red-400 font-medium" ] [ text (String.fromInt b.overdueCount) ]
        , td [ class "p-2" ] [ text rateText ]
        , td [ class "min-w-40 p-2" ]
            [ if b.totalActive == 0 then
                span [ class "text-xs text-slate-500" ] [ text "—" ]
              else
                div [ class "flex h-3 overflow-hidden rounded bg-slate-200 dark:bg-slate-700" ]
                    [ div [ class "bg-emerald-600", Html.Attributes.style "width" matedPct, attribute "title" ("UNC: " ++ String.fromInt b.matedCount) ] []
                    , div [ class "bg-amber-500", Html.Attributes.style "width" inProgressPct, attribute "title" ((if english then "In progress: " else "W trakcie: ") ++ String.fromInt inProgress) ] []
                    , div [ class "bg-red-600", Html.Attributes.style "width" overduePct, attribute "title" ((if english then "Overdue: " else "Przeterminowane: ") ++ String.fromInt b.overdueCount) ] []
                    ]
            ]
        ]


apiaryRow : Bool -> Metrics.ApiaryMetrics -> Html Msg
apiaryRow english m =
    let
        f maybe = maybe |> Maybe.map (\number -> String.fromFloat (toFloat (round (number * 10)) / 10)) |> Maybe.withDefault "—"
        notes value = if m.notesPartial then f value ++ "*" else "—"
        stateTotal = max 1 m.ulikCount
        distribution = [ ( "B", m.bezmatekCount, "bg-red-600" ), ( "M", m.matecznikCount, "bg-orange-500" ), ( "N", m.unmatedCount, "bg-blue-600" ), ( "PNU", m.potentiallyUnmatedCount, "bg-amber-500" ), ( "UNC", m.matedCount, "bg-emerald-600" ), ( "PUNC", m.potentiallyMatedLayingCount, "bg-teal-600" ), ( "P", m.emptyCount, "bg-slate-500" ) ]
        stateCell =
            td [ class "min-w-64 p-3" ]
                [ div [ class "flex h-3 overflow-hidden rounded", attribute "aria-label" (if english then "Mating hive state distribution" else "Rozkład stanów ulików") ]
                    (List.map (\( labelText, count, color ) -> div [ class color, Html.Attributes.style "width" (String.fromFloat (toFloat count * 100 / toFloat stateTotal) ++ "%"), attribute "aria-label" (labelText ++ ": " ++ String.fromInt count), attribute "title" (labelText ++ ": " ++ String.fromInt count) ] []) distribution)
                , div [ class "mt-1 flex flex-wrap gap-x-2 text-xs text-slate-600 dark:text-slate-300" ] (List.map (\( labelText, count, _ ) -> span [] [ text (labelText ++ " " ++ String.fromInt count) ]) distribution)
                ]
    in
    tr [ class "border-t border-slate-200 bg-white text-slate-800 dark:border-slate-700 dark:bg-slate-900 dark:text-slate-100", attribute "data-apiary-id" m.apiary.id ]
        [ td [ class "p-3 font-semibold" ] [ text m.apiary.name ]
        , td [ class "p-3" ] [ text (String.fromInt m.hiveCount) ]
        , td [ class "p-3" ] [ text (String.fromInt m.ulikCount) ]
        , stateCell
        , td [ class "p-3" ] [ text (String.fromInt m.attentionCount) ]
        , td [ class "p-3" ] [ text (f m.matingSuccessRate ++ (if m.matingSuccessRate == Nothing then "" else "%")) ]
        , td [ class "p-3" ] [ text (notes (Maybe.map toFloat m.notesInPeriod)) ]
        , td [ class "p-3" ] [ text (if m.notesPartial then Maybe.withDefault "—" m.lastNoteDate else "—") ]
        , td [ class "p-3" ] [ text (notes m.averageNotesPerHive) ]
        ]


seriesContent : Bool -> Metrics.SeriesMetrics -> Html Msg
seriesContent english m =
    let
        f maybe = maybe |> Maybe.map (\number -> String.fromFloat (toFloat (round (number * 10)) / 10)) |> Maybe.withDefault "—"
        intValue maybe = Maybe.map String.fromInt maybe |> Maybe.withDefault "—"
        percent maybe = Maybe.map (\number -> f (Just number) ++ "%") maybe |> Maybe.withDefault "—"
        metrics =
            if english then
                [ ( "Batches", String.fromInt m.batchCount ), ( "Grafted", String.fromInt m.totalGrafted ), ( "Accepted", intValue m.totalAccepted ), ( "Emerged", intValue m.totalEmerged ), ( "Acceptance", percent m.acceptanceRate ), ( "Emergence", percent m.emergenceRate ), ( "Average duration (days)", f m.averageDurationDays ), ( "On time", percent m.onTimeCompletionRate ), ( "Starter use", percent m.starterUtilization ), ( "Series per used starter", f m.starterSeriesPerUsed ), ( "Finisher use", percent m.finisherUtilization ), ( "Series per used finisher", f m.finisherSeriesPerUsed ) ]
            else
                [ ( "Serie", String.fromInt m.batchCount ), ( "Przełożone", String.fromInt m.totalGrafted ), ( "Przyjęte", intValue m.totalAccepted ), ( "Wygryzione", intValue m.totalEmerged ), ( "Przyjęcie", percent m.acceptanceRate ), ( "Wygryzienie", percent m.emergenceRate ), ( "Średni czas (dni)", f m.averageDurationDays ), ( "Terminowość", percent m.onTimeCompletionRate ), ( "Wykorzystanie starterów", percent m.starterUtilization ), ( "Serie na użyty starter", f m.starterSeriesPerUsed ), ( "Wykorzystanie finiszerów", percent m.finisherUtilization ), ( "Serie na użyty finisher", f m.finisherSeriesPerUsed ) ]
        statusRows = if english then [ ( "Planned", m.plannedCount ), ( "In starter", m.inStarterCount ), ( "In finisher", m.inFinisherCount ), ( "In incubator", m.inIncubatorCount ), ( "Completed", m.completedCount ) ] else [ ( "Zaplanowane", m.plannedCount ), ( "W starterze", m.inStarterCount ), ( "W finisherze", m.inFinisherCount ), ( "W cieplarce", m.inIncubatorCount ), ( "Zakończone", m.completedCount ) ]
    in
    div [ class "space-y-5" ]
        [ div [ class "grid grid-cols-1 gap-3 sm:grid-cols-2 lg:grid-cols-5" ] (List.map (\( labelText, valueText ) -> div [ class "rounded border border-slate-200 bg-white p-4 dark:border-slate-700 dark:bg-slate-900" ] [ p [ class "text-sm text-slate-600 dark:text-slate-300" ] [ text labelText ], p [ class "mt-1 text-xl font-semibold text-slate-900 dark:text-white" ] [ text valueText ] ]) metrics)
        , div [ class "grid gap-5 lg:grid-cols-2" ]
            [ sectionCard (if english then "Series status" else "Status serii") (List.map (\( labelText, count ) -> distributionRow labelText count m.batchCount) statusRows)
            , sectionCard (if english then "Top lines" else "Najlepsze linie") (if List.isEmpty m.topLines then [ p [ class "text-sm text-slate-600 dark:text-slate-300" ] [ text (if english then "No data" else "Brak danych") ] ] else List.map (\( line, emerged, count ) -> p [ class "border-b border-slate-200 py-2 text-sm text-slate-800 dark:border-slate-700 dark:text-slate-100" ] [ text (line ++ " · " ++ String.fromInt emerged ++ (if english then " emerged in " else " wygryzionych w ") ++ String.fromInt count) ]) m.topLines)
            ]
        , p [ class "text-xs text-slate-600 dark:text-slate-300" ] [ text (if english then "Rates use only series with known outcomes; missing counts are not treated as zero." else "Skuteczność uwzględnia tylko serie ze znanym wynikiem; brakujące liczby nie są traktowane jako zero.") ]
        ]


sectionCard : String -> List (Html Msg) -> Html Msg
sectionCard title children =
    div [ class "rounded border border-slate-200 bg-white p-4 dark:border-slate-700 dark:bg-slate-900" ] (h3 [ class "mb-3 font-semibold text-slate-900 dark:text-white" ] [ text title ] :: children)


distributionRow : String -> Int -> Int -> Html Msg
distributionRow labelText count total =
    let
        width = if total <= 0 then "0%" else String.fromFloat (toFloat count * 100 / toFloat total) ++ "%"
    in
    div [ class "mb-3" ]
        [ div [ class "mb-1 flex justify-between text-sm text-slate-700 dark:text-slate-200" ] [ span [] [ text labelText ], span [] [ text (String.fromInt count) ] ]
        , div [ class "h-3 rounded bg-slate-100 dark:bg-slate-700", attribute "aria-label" (labelText ++ ": " ++ String.fromInt count ++ " / " ++ String.fromInt total) ] [ div [ class "h-3 rounded bg-emerald-600", Html.Attributes.style "width" width ] [] ]
        ]


parsePeriod : String -> Metrics.Period
parsePeriod value =
    case value of
        "last30" -> Metrics.Last30
        "currentSeason" -> Metrics.CurrentSeason
        "allTime" -> Metrics.AllTime
        _ -> Metrics.Last90
