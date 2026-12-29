module Views.FeedingWinteringApiary exposing (feedingWinteringView)

import Dict
import Html exposing (..)
import Html.Attributes exposing (..)
import Html.Events exposing (..)
import Feeding.Record as Feeding
import I18n.CommercialHives exposing (CommercialHivesTranslations)
import Types.Core exposing (..)
import Types.Hive exposing (..)
import Ui.Components as Ui


feedingWinteringView : CommercialHivesTranslations -> { apiaryId : String, apiaryName : String } -> Model -> Html Msg
feedingWinteringView t info model =
    let
        apiaryId =
            info.apiaryId

        hives =
            List.filter (\hive -> hive.apiaryId == apiaryId) model.data.hives

        hiveRefs =
            List.map (\hive -> { id = hive.id, name = hive.name }) hives

        notesByHive =
            model.data.notesByHive

        feedingEntries =
            List.map
                (\hive ->
                    ( hive
                    , Dict.get hive.id notesByHive
                        |> Maybe.withDefault []
                        |> List.filterMap (\note -> Feeding.parseFeedingNote note.text)
                    )
                )
                hiveRefs

        winteringEntries =
            List.map
                (\hive ->
                    ( hive
                    , Dict.get hive.id notesByHive
                        |> Maybe.withDefault []
                        |> List.filterMap (\note -> Feeding.parseWinteringNote note.text)
                    )
                )
                hiveRefs

        loaded =
            model.commercialHive.feedingNotesLoadedApiaryId == Just apiaryId

        loading =
            model.commercialHive.feedingNotesLoading

        feedingSeason =
            Feeding.effectiveFeedingSeason model.commercialHive.feedingSeason model.shell.currentDate

        winteringSeason =
            Feeding.effectiveWinteringSeason model.commercialHive.winteringSeason model.shell.currentDate

        dateFrom =
            model.commercialHive.feedingDateFrom

        dateTo =
            model.commercialHive.feedingDateTo

        rows =
            Feeding.buildSummaryRows feedingSeason dateFrom dateTo winteringSeason hiveRefs feedingEntries winteringEntries

        hiveWintering =
            List.map
                (\hive ->
                    ( hive
                    , Dict.get hive.id notesByHive
                        |> Maybe.withDefault []
                        |> List.filterMap (\note -> Feeding.parseWinteringNote note.text)
                    )
                )
                hiveRefs

        winteringForHives =
            List.map (\( hive, records ) -> { hive = hive, latest = Feeding.latestWinteringForSeason winteringSeason dateFrom dateTo records }) hiveWintering

        counts =
            Feeding.winteringCounts winteringForHives

        totalLiters =
            rows |> List.map .totalLiters |> List.sum

        totalKg =
            rows |> List.map .totalKg |> List.sum

        totalFeedings =
            rows |> List.map .feedingCount |> List.sum

        ( seasonFrom, seasonTo ) =
            Feeding.feedingSeasonBounds feedingSeason

        inputBg =
            if model.shell.darkMode then
                "#2d2d2d"

            else
                "#ffffff"

        inputColor =
            if model.shell.darkMode then
                "#e0e0e0"

            else
                "#333333"

        inputBorder =
            if model.shell.darkMode then
                "1px solid #444"

            else
                "1px solid #ccc"

        inputAttributes extra =
            [ class Ui.inputClass
            , style "width" "100%"
            , style "box-sizing" "border-box"
            , style "padding" "8px"
            , style "background" inputBg
            , style "color" inputColor
            , style "border" inputBorder
            , style "border-radius" "6px"
            ] ++ extra

        labelText caption =
            label [ class "ui-label", style "display" "block", style "margin-bottom" "4px" ] [ text caption ]
    in
    div [ attribute "data-testid" "feeding-wintering-apiary-view", style "display" "flex", style "flex-direction" "column", style "gap" "16px" ]
        [ div [ style "display" "flex", style "flex-wrap" "wrap", style "gap" "10px", style "align-items" "flex-end" ]
            [ div [ style "flex" "1 1 140px" ]
                [ labelText (if t.isEnglish then "Feeding season" else "Sezon karmienia")
                , input (inputAttributes [ type_ "number", value feedingSeason, onInput SetFeedingSeason, attribute "data-testid" "feeding-season-input" ]) []
                ]
            , div [ style "flex" "1 1 160px" ]
                [ labelText (if t.isEnglish then "From" else "Od")
                , input (inputAttributes [ type_ "date", value dateFrom, onInput SetFeedingDateFrom, attribute "data-testid" "feeding-date-from" ]) []
                ]
            , div [ style "flex" "1 1 160px" ]
                [ labelText (if t.isEnglish then "To" else "Do")
                , input (inputAttributes [ type_ "date", value dateTo, onInput SetFeedingDateTo, attribute "data-testid" "feeding-date-to" ]) []
                ]
            , div [ style "flex" "1 1 190px" ]
                [ labelText (if t.isEnglish then "Wintering season" else "Sezon zimowli")
                , input (inputAttributes [ value winteringSeason, onInput SetWinteringSeason, attribute "data-testid" "wintering-season-input" ]) []
                ]
            , div [ style "display" "flex", style "gap" "8px", style "flex-wrap" "wrap" ]
                [ Ui.actionButton Ui.Secondary
                    [ onClick (SetFeedingDateRange seasonFrom seasonTo)
                    , attribute "data-testid" "feeding-whole-season"
                    ]
                    [ text (if t.isEnglish then "Whole season" else "Cały sezon") ]
                , Ui.actionButton Ui.Secondary
                    [ onClick (FeedingLoadApiaryNotes apiaryId)
                    , attribute "data-testid" "feeding-refresh"
                    ]
                    [ text (if t.isEnglish then "Refresh" else "Odśwież") ]
                , Ui.actionButton Ui.Primary
                    [ onClick (ExportFeedingWinteringCsv apiaryId)
                    , attribute "data-testid" "feeding-wintering-export-csv"
                    ]
                    [ text (if t.isEnglish then "Export CSV" else "Eksport CSV") ]
                ]
            ]

        , case ( loaded, loading ) of
            ( False, True ) ->
                div [ style "padding" "16px", style "border-radius" "6px", style "background" (if model.shell.darkMode then "#1f2937" else "#f3f4f6") ]
                    [ text (if t.isEnglish then "Loading feeding and wintering data…" else "Ładowanie danych o karmieniu i zimowle…") ]

            ( False, False ) ->
                div [ style "padding" "16px", style "border-radius" "6px", style "background" (if model.shell.darkMode then "#1f2937" else "#f3f4f6") ]
                    [ text (if t.isEnglish then "No data loaded for this apiary." else "Brak danych dla tej pasieki.")
                    , Ui.actionButton Ui.Secondary
                        [ onClick (FeedingLoadApiaryNotes apiaryId) ]
                        [ text (if t.isEnglish then "Load data" else "Załaduj dane") ]
                    ]

            ( True, _ ) ->
                div [ style "display" "flex", style "flex-direction" "column", style "gap" "14px" ]
                    [ div [ style "display" "flex", style "flex-wrap" "wrap", style "gap" "10px" ]
                        [ statBlock (if t.isEnglish then "Feeding (l)" else "Karmienie (l)") (Feeding.formatNumber totalLiters)
                        , statBlock (if t.isEnglish then "Feeding (kg)" else "Karmienie (kg)") (Feeding.formatNumber totalKg)
                        , statBlock (if t.isEnglish then "Feeding events" else "Liczba karmień") (String.fromInt totalFeedings)
                        , statBlock (if t.isEnglish then "Survived" else "Przeżyło") (String.fromInt counts.survived)
                        , statBlock (if t.isEnglish then "Winter loss" else "Strata zimowa") (String.fromInt counts.lost)
                        , statBlock (if t.isEnglish then "Loss %" else "Strata %") (String.fromInt (round counts.lossPercent) ++ "%")
                        ]
                    , if List.isEmpty hives then
                        div [ style "padding" "12px", style "border-radius" "6px", style "background" (if model.shell.darkMode then "#1f2937" else "#f3f4f6") ]
                            [ text (if t.isEnglish then "This apiary has no hives yet." else "Ta pasieka nie ma jeszcze uli.") ]

                      else
                        div [ attribute "data-testid" "feeding-wintering-table-wrap", style "overflow-x" "auto" ]
                            [ table [ style "width" "100%", style "border-collapse" "collapse", style "font-size" "14px" ]
                                [ thead []
                                    [ tr []
                                        [ th [ style "text-align" "left", style "padding" "8px", style "border-bottom" "1px solid #888" ] [ text (if t.isEnglish then "Hive" else "Ul") ]
                                        , th [ style "text-align" "right", style "padding" "8px", style "border-bottom" "1px solid #888" ] [ text (if t.isEnglish then "Feeding (l)" else "Karmienie (l)") ]
                                        , th [ style "text-align" "right", style "padding" "8px", style "border-bottom" "1px solid #888" ] [ text (if t.isEnglish then "Feeding (kg)" else "Karmienie (kg)") ]
                                        , th [ style "text-align" "right", style "padding" "8px", style "border-bottom" "1px solid #888" ] [ text (if t.isEnglish then "Count" else "Liczba") ]
                                        , th [ style "text-align" "left", style "padding" "8px", style "border-bottom" "1px solid #888" ] [ text (if t.isEnglish then "Latest wintering" else "Ostatni zimowli") ]
                                        , th [ style "text-align" "left", style "padding" "8px", style "border-bottom" "1px solid #888" ] [ text (if t.isEnglish then "Strength / flight / loss reason" else "Siła / oblot / przyczyna straty") ]
                                        ]
                                    ]
                                , tbody []
                                    (List.map (rowView apiaryId) rows)
                                ]
                            ]
                    , p [ style "margin" "0", style "font-size" "12px", style "color" (if model.shell.darkMode then "#9ca3af" else "#666") ]
                        [ text
                            (if t.isEnglish then
                                "Season " ++ feedingSeason ++ " · wintering " ++ winteringSeason
                            else
                                "Sezon " ++ feedingSeason ++ " · zimowla " ++ winteringSeason
                        )
                        ]
                    ]
        ]


rowView : String -> Feeding.SummaryRow -> Html Msg
rowView apiaryId row =
    let
        latest =
            row.latestWintering
    in
    tr [ style "border-bottom" "1px solid #ddd" ]
        [ td [ style "padding" "8px" ]
            [ button
                [ onClick (NavigateTo (HiveDetailView { apiaryId = apiaryId, hiveId = row.hive.id, hiveName = row.hive.name }))
                , style "background" "none"
                , style "border" "none"
                , style "padding" "0"
                , style "color" "#2563eb"
                , style "cursor" "pointer"
                , style "text-decoration" "underline"
                ]
                [ text row.hive.name ]
            ]
        , td [ style "padding" "8px", style "text-align" "right" ] [ text (Feeding.formatNumber row.totalLiters) ]
        , td [ style "padding" "8px", style "text-align" "right" ] [ text (Feeding.formatNumber row.totalKg) ]
        , td [ style "padding" "8px", style "text-align" "right" ] [ text (String.fromInt row.feedingCount) ]
        , td [ style "padding" "8px" ]
            [ text (latest |> Maybe.map (.status >> Feeding.statusLabel False) |> Maybe.withDefault "—") ]
        , td [ style "padding" "8px" ]
            [ text
                (latest
                    |> Maybe.map
                        (\entry ->
                            String.fromInt (Maybe.withDefault 0 entry.strength)
                                ++ " / "
                                ++ (entry.cleansingFlightDate |> Maybe.withDefault "—")
                                ++ " / "
                                ++ (entry.lossReason |> Maybe.withDefault "—")
                        )
                    |> Maybe.withDefault "—"
                )
            ]
        ]


statBlock : String -> String -> Html msg
statBlock labelText value =
    div [ style "flex" "1 1 140px", style "padding" "10px 12px", style "border-radius" "6px", style "border" "1px solid #ccc", style "background" "#f8fafc" ]
        [ div [ style "font-size" "12px", style "color" "#555" ] [ text labelText ]
        , div [ style "font-size" "20px", style "font-weight" "700" ] [ text value ]
        ]