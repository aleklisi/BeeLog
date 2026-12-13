module Views.PasieczyskoTowarowe exposing (hiveListView)

import Html exposing (..)
import Html.Attributes exposing (..)
import Html.Events exposing (..)
import Json.Decode as Decode
import Dict
import Notes.Tags as NoteTags
import Types.Core exposing (..)
import Types.Decoders exposing (..)
import Types.Helpers exposing (..)
import Views.HiveDetail exposing (hiveDetailView)
import I18n exposing (Translations)
import Ui.Components as Ui
import Varroa.Chart as Chart

keyboardReorder : String -> String -> Attribute Msg
keyboardReorder apiaryId hiveId =
    preventDefaultOn "keydown"
        (Decode.field "key" Decode.string
            |> Decode.andThen
                (\key ->
                    case key of
                        "ArrowUp" ->
                            Decode.succeed ( MoveCommercialHiveByKeyboard apiaryId hiveId -1, True )

                        "ArrowDown" ->
                            Decode.succeed ( MoveCommercialHiveByKeyboard apiaryId hiveId 1, True )

                        _ ->
                            Decode.fail "Not a reorder key"
                )
        )

hiveListView : Translations -> User -> { apiaryId : String, apiaryName : String } -> Model -> Html Msg
hiveListView t user info model =
    div []
        [ Ui.pageHeader
            [ Ui.backButton [] (NavigateBack ApiariesView) t.back
            , h2 [ style "margin" "0", style "color" (if model.darkMode then "#ffffff" else "inherit") ] [ text (t.localize "Pasieka: " ++ info.apiaryName) ]
            ]
            [ Ui.actionButton Ui.Primary [ onClick OpenNewHiveModal ] [ text t.addHive ] ]
        , div [ style "display" "flex", style "flex-direction" "column", style "gap" "15px" ]
            [ div [ style "display" "flex", style "gap" "8px", style "border-bottom" "1px solid", style "border-color" (if model.darkMode then "#333" else "#ddd"), style "padding-bottom" "8px", style "margin-bottom" "8px" ]
                [ subviewTab t model info.apiaryId "commercial-hive-view-hives" CHSubViewHives (t.localize "Ule")
                , if model.enableVarroaMonitoring then
                    subviewTab t model info.apiaryId "commercial-hive-view-varroa" CHSubViewVarroa (t.localize "Monitorowanie warrozy")

                  else
                    text ""
                ]
            , case model.commercialHiveSubView of
                CHSubViewHives ->
                    div []
                        (List.map (hiveCardView t info.apiaryId model) (List.filter (\hive -> hive.apiaryId == info.apiaryId) model.hives)
                        ++
                        [ if model.hivesHasMore then
                            div [ style "display" "flex", style "justify-content" "center", style "margin-top" "15px" ]
                                [ Ui.actionButton Ui.Secondary [ onClick LoadMoreHives, attribute "data-testid" "load-more-hives" ] [ text (t.localize "Pokaż więcej") ] ]
                          else
                            text ""
                        ])

                CHSubViewVarroa ->
                    varroaView t info model
            ]
        ]

subviewTab : Translations -> Model -> String -> String -> CommercialHiveSubView -> String -> Html Msg
subviewTab t model apiaryId testId subView label =
    let
        active = model.commercialHiveSubView == subView
    in
    button
        [ type_ "button"
        , attribute "data-testid" testId
        , attribute "aria-pressed" (if active then "true" else "false")
        , class (if active then "settings-primary-action" else "ui-btn ui-btn-neutral ui-btn-sm")
        , style "padding" "6px 12px"
        , style "font-size" "14px"
        , style "font-weight" (if active then "600" else "normal")
        , style "color" (if active then (if model.darkMode then "#ffffff" else "#2563eb") else (if model.darkMode then "#b0b0b0" else "#555"))
        , style "border" (if active then "2px solid" else "none")
        , style "border-color" (if active then (if model.darkMode then "#60a5fa" else "#2563eb") else "transparent")
        , style "border-radius" "4px"
        , style "background" (if active then (if model.darkMode then "#1e3a5f" else "#dbeafe") else "transparent")
        , onClick (ToggleVarroaSubView apiaryId subView)
        ]
        [ text label ]

varroaView : Translations -> { apiaryId : String, apiaryName : String } -> Model -> Html Msg
varroaView t info model =
    let
        apiaryId = info.apiaryId
        hives =
            List.filter (\hive -> hive.apiaryId == apiaryId) model.hives

        relevantMeasurements =
            if model.varroaLoadedApiaryId == Just apiaryId then
                case model.varroaMeasurements of
                    [] ->
                        List.map (\hive -> { hiveId = hive.id, hiveName = hive.name, measurements = [] }) hives

                    ms ->
                        ms

            else
                List.map (\hive -> { hiveId = hive.id, hiveName = hive.name, measurements = [] }) hives

        selectedHiveId =
            model.varroaSelectedHiveId

        method =
            List.head (List.filter (\apiary -> apiary.id == apiaryId) model.apiaries)
                |> Maybe.map .varroaMonitoringMethod
                |> Maybe.withDefault "osyp"

        unit =
            if method == "na100pszczol" then
                "%"

            else
                t.localize "szt./dzień"

        filteredMeasurements =
            case selectedHiveId of
                Just sid ->
                    List.map
                        (\m -> if m.hiveId == sid then m else { m | measurements = [] })
                        relevantMeasurements

                Nothing ->
                    relevantMeasurements

        chartContent =
            Chart.chartView
                { apiaryId = apiaryId
                , hives = hives
                , measurements = filteredMeasurements
                , selectedHiveId = selectedHiveId
                , loading = model.varroaLoading
                , error = model.varroaError
                , darkMode = model.darkMode
                , localize = t.localize
                , isEnglish = t.isEnglish
                , unit = unit
                , dateFrom = model.varroaChartDateFrom
                , dateTo = model.varroaChartDateTo
                , onSelectHive =
                    \maybeId ->
                        case maybeId of
                            Just hiveId ->
                                SelectVarroaHive hiveId

                            Nothing ->
                                ClearVarroaSelection
                , onRefresh = VarroaLoadMeasurements
                , onDateFromChange = UpdateVarroaChartDateFrom
                , onDateToChange = UpdateVarroaChartDateTo
                , onClearDateRange = ClearVarroaChartDateRange
                }
    in
    div [ attribute "data-testid" "varroa-chart-view" ]
        [ div [ style "display" "flex", style "align-items" "center", style "gap" "8px", style "margin-bottom" "12px" ]
            [ label [ style "font-size" "14px", style "font-weight" "500", style "color" (if model.darkMode then "#e0e0e0" else "#333") ] [ text (t.localize "Wybierz ul:") ]
            , select
                [ class "settings-select"
                , attribute "data-testid" "varroa-hive-select"
                , value (Maybe.withDefault "" selectedHiveId)
                , onInput SelectVarroaHive
                ]
                (option [ value "", selected (selectedHiveId == Nothing) ] [ text (t.localize "Wszystkie ule") ]
                ::
                List.map
                    (\hive ->
                        option [ value hive.id, selected (selectedHiveId == Just hive.id) ] [ text hive.name ]
                    )
                    hives
                )
            , button
                [ type_ "button"
                , class "settings-primary-action"
                , style "margin-left" "auto"
                , attribute "data-testid" "varroa-refresh"
                , onClick VarroaLoadMeasurements
                ]
                [ text (t.localize "Odśwież") ]
            ]
        , case model.varroaError of
            Just err ->
                div [ style "color" "#dc2626", style "font-size" "14px", style "margin-bottom" "12px" ] [ text err ]
            Nothing ->
                text ""
        , chartContent
        , p [ style "margin-top" "12px", style "font-size" "13px", style "color" (if model.darkMode then "#9ca3af" else "#6b7280") ]
            [ text (t.localize "Wykres zbiera pomiary warrozy ze wszystkich uli tej pasieki. Nowy pomiar dodasz w karcie ula, w sekcji „Monitorowanie warrozy”.") ]
        , if model.varroaIgnoredCount > 0 then
            p [ style "margin-top" "6px", style "font-size" "13px", style "color" (if model.darkMode then "#fbbf24" else "#92400e"), attribute "data-testid" "varroa-ignored-count" ]
                [ text (t.localize "Pominięto " ++ String.fromInt model.varroaIgnoredCount ++ " pomiarów zapisanych inną metodą lub o nieprawidłowym formacie.") ]

          else
            text ""
        ]


hiveCardView : Translations -> String -> Model -> Hive -> Html Msg
hiveCardView t apiaryId model hive =
    let
        cardBg = if model.darkMode then "#17231b" else "#f0fdf4"
        textColor = if model.darkMode then "#e0e0e0" else "#333"
        headingColor = if model.darkMode then "#ffffff" else "#2c3e50"
        borderColor = if model.darkMode then "#333" else "#eee"
        metaBg = if model.darkMode then "#2d2d2d" else "#f1f2f6"
        isDragging = model.draggedOrderItem == Just { collection = CommercialHives, apiaryId = apiaryId, id = hive.id }
        hiveNotes = Dict.get hive.id model.notesByHive |> Maybe.withDefault []
        hasTodoNote = NoteTags.hasTodoTag hiveNotes
    in
    div [ class ("ui-card ui-card-interactive" ++ (if isDragging then " ui-card-dragging" else ""))
        , draggable "true"
        , on "dragstart" (Decode.succeed (StartOrderDrag CommercialHives apiaryId hive.id))
        , preventDefaultOn "dragover" (Decode.succeed ( OrderDragOver CommercialHives apiaryId hive.id, True ))
        , on "dragend" (Decode.succeed EndOrderDrag)
        , attribute "data-testid" "commercial-hive-card"
        , attribute "data-hive-id" hive.id
        , attribute "data-order-collection" "commercial-hives"
        , attribute "data-order-apiary-id" apiaryId
        , attribute "data-order-id" hive.id
        , onClick (NavigateCard (HiveDetailView { apiaryId = apiaryId, hiveId = hive.id, hiveName = hive.name }))
        , on "mousedown" (Decode.succeed ResetCardClickSuppression)
        ]
        [ div [ style "display" "flex", style "flex-wrap" "wrap", style "align-items" "center", style "justify-content" "space-between", style "gap" "12px" ]
            [ h3 [ style "margin" "0", style "color" headingColor, style "min-width" "0", style "overflow-wrap" "anywhere" ]
                [ text hive.name
                , if hasTodoNote then
                    span
                        [ class "hive-todo-indicator"
                        , attribute "data-testid" "commercial-hive-todo-indicator"
                        , attribute "role" "img"
                        , attribute "aria-label" (t.localize "Zadanie do zrobienia")
                        , title (t.localize "Zadanie do zrobienia")
                        ]
                        [ text "!" ]

                  else
                    text ""
                ]
            , div [ class "flex items-center gap-2" ]
                [ button
                    [ type_ "button"
                    , class "ui-btn ui-btn-neutral ui-btn-sm cursor-grab active:cursor-grabbing"
                    , attribute "data-testid" "commercial-hive-drag-handle"
                    , attribute "aria-label" (t.localize "Zmień kolejność ula. Użyj strzałek w górę lub w dół.")
                    , title (t.localize "Przeciągnij, aby zmienić kolejność ula.")
                    , draggable "true"
                    , on "dragstart" (Decode.succeed (StartOrderDrag CommercialHives apiaryId hive.id))
                    , on "dragend" (Decode.succeed EndOrderDrag)
                    , stopPropagationOn "click" (Decode.succeed ( NoOp, True ))
                    , keyboardReorder apiaryId hive.id
                    ]
                    [ text "⠿" ]
                , Ui.compactButton Ui.Destructive [ attribute "data-testid" "delete-hive-trigger", stopPropagationOn "click" (Decode.succeed (OpenDeleteHiveModal apiaryId hive, True)), title t.delete, attribute "aria-label" t.delete ] [ text (t.localize "🗑️") ]
                ]
            ]
        , p [ style "margin" "5px 0", style "font-size" "14px", style "color" (if model.darkMode then "#b0b0b0" else "#555") ] [ text (t.frameType ++ " " ++ hive.frameType) ]
        , div [ style "margin-top" "10px", style "font-size" "12px", style "background" metaBg, style "padding" "6px", style "border-radius" "4px", style "color" textColor ]
            [ text (t.localize "Matka: " ++ (if hive.queen.hasOpalit then t.localize "Opalitek " ++ t.localize hive.queen.color ++ " #" ++ hive.queen.number else t.localize "Brak opalitka")) ]
        ]
