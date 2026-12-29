module Views.PasieczyskoTowarowe exposing (hiveListView)

import Html exposing (..)
import Html.Attributes exposing (..)
import Html.Events exposing (..)
import Json.Decode as Decode
import Dict
import Notes.Tags as NoteTags
import Types.Core exposing (..)
import Types.Hive exposing (..)
import Types.User exposing (..)
import Types.Decoders exposing (..)
import Types.Helpers exposing (..)
import Views.HiveDetail exposing (hiveDetailView)
import Views.FeedingWinteringApiary as FeedingWinteringApiary
import Views.GroupActions as GroupActions
import I18n.CommercialHives exposing (CommercialHivesTranslations)
import Pollen.Alert as PollenAlert
import Pollen.Chart as PollenChart
import Harvest.Chart as HarvestChart
import Ui.Components as Ui
import Varroa.Chart as Chart
import Varroa.TreatmentForm as VarroaTreatmentForm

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

hiveListView : CommercialHivesTranslations -> User -> { apiaryId : String, apiaryName : String } -> Model -> Html Msg
hiveListView t user info model =
    let
        pollenEnabled =
            PollenAlert.enabledForApiaryId model.data.apiaries info.apiaryId
    in
    div []
        [ Ui.pageHeader
            [ Ui.backButton [] (NavigateBack ApiariesView) t.back
            , h2 [ class "text-2xl font-bold", style "margin" "0", style "color" (if model.shell.darkMode then "#ffffff" else "inherit") ] [ text (t.localize "Pasieka: " ++ info.apiaryName) ]
            ]
            [ Ui.actionButton Ui.Primary [ onClick OpenNewHiveModal ] [ text t.addHive ] ]
        , div [ style "display" "flex", style "flex-direction" "column", style "gap" "15px" ]
            [ div [ style "display" "flex", style "flex-wrap" "wrap", style "gap" "8px", style "border-bottom" "1px solid", style "border-color" (if model.shell.darkMode then "#333" else "#ddd"), style "padding-bottom" "8px", style "margin-bottom" "8px" ]
                [ subviewTab t model info.apiaryId "commercial-hive-view-hives" CHSubViewHives (t.localize "Ule")
                , if model.config.enableVarroaMonitoring then
                    subviewTab t model info.apiaryId "commercial-hive-view-varroa" CHSubViewVarroa (t.localize "Monitorowanie warrozy")

                  else
                    text ""
                , if model.config.enableFeedingWintering then
                    subviewTab t model info.apiaryId "commercial-hive-view-feeding-wintering" CHSubViewKarmienie t.karmienie

                  else
                    text ""
                , if pollenEnabled then
                    subviewTab t model info.apiaryId "commercial-hive-view-pollen" CHSubViewPollen (t.localize "Poławianie pyłku")

                  else
                    text ""
                , subviewTab t model info.apiaryId "commercial-hive-view-settings" CHSubViewSettings t.settings
                , subviewTab t model info.apiaryId "commercial-hive-view-zbor" CHSubViewZbor t.zbior
                , if model.config.enablePasieczyskaTowarowe then
                    subviewTab t model info.apiaryId "commercial-hive-view-group-actions" CHSubViewGroupActions (t.localize "Akcje grupowe")

                  else
                    text ""
                ]
            , case model.commercialHive.commercialHiveSubView of
                CHSubViewHives ->
                    div []
                        (List.map (hiveCardView t info.apiaryId model) (List.filter (\hive -> hive.apiaryId == info.apiaryId) model.data.hives)
                        ++
                        [ if model.data.hivesHasMore then
                            div [ style "display" "flex", style "justify-content" "center", style "margin-top" "15px" ]
                                [ Ui.actionButton Ui.Secondary [ onClick LoadMoreHives, attribute "data-testid" "load-more-hives" ] [ text (t.localize "Pokaż więcej") ] ]
                          else
                            text ""
                        ])

                CHSubViewVarroa ->
                    varroaView t info model

                CHSubViewKarmienie ->
                    FeedingWinteringApiary.feedingWinteringView t info model

                CHSubViewGroupActions ->
                    GroupActions.view t info model

                CHSubViewPollen ->
                    if pollenEnabled then
                        pollenView t info model

                    else
                        div []
                            (List.map (hiveCardView t info.apiaryId model) (List.filter (\hive -> hive.apiaryId == info.apiaryId) model.data.hives))

                CHSubViewSettings ->
                    apiarySettingsView t info model

                CHSubViewZbor ->
                    harvestView t info model
            ]
        ]

subviewTab : CommercialHivesTranslations -> Model -> String -> String -> CommercialHiveSubView -> String -> Html Msg
subviewTab t model apiaryId testId subView label =
    let
        active = model.commercialHive.commercialHiveSubView == subView
    in
    button
        [ type_ "button"
        , attribute "data-testid" testId
        , attribute "aria-pressed" (if active then "true" else "false")
        , class
            ((if active then "ui-btn ui-btn-primary" else "ui-btn ui-btn-neutral")
                ++ " settings-tab min-h-11 inline-flex items-center focus:outline-none focus:ring-2 focus:ring-emerald-600"
            )
        , style "padding" "6px 12px"
        , style "font-size" "14px"
        , style "justify-content" "center"
        , style "font-weight" (if active then "600" else "normal")
        , style "color" (if active then (if model.shell.darkMode then "#ffffff" else "#2563eb") else (if model.shell.darkMode then "#b0b0b0" else "#555"))
        , style "border" (if active then "2px solid" else "none")
        , style "border-color" (if active then (if model.shell.darkMode then "#60a5fa" else "#2563eb") else "transparent")
        , style "border-radius" "4px"
        , style "background" (if active then (if model.shell.darkMode then "#1e3a5f" else "#dbeafe") else "transparent")
        , onClick (ToggleCommercialSubView apiaryId subView)
        ]
        [ text label ]

varroaView : CommercialHivesTranslations -> { apiaryId : String, apiaryName : String } -> Model -> Html Msg
varroaView t info model =
    let
        apiaryId = info.apiaryId
        hives =
            List.filter (\hive -> hive.apiaryId == apiaryId) model.data.hives

        relevantMeasurements =
            if model.commercialHive.varroaLoadedApiaryId == Just apiaryId then
                case model.commercialHive.varroaMeasurements of
                    [] ->
                        List.map (\hive -> { hiveId = hive.id, hiveName = hive.name, measurements = [] }) hives

                    ms ->
                        ms

            else
                List.map (\hive -> { hiveId = hive.id, hiveName = hive.name, measurements = [] }) hives

        selectedHiveId =
            model.commercialHive.varroaSelectedHiveId

        apiaryMethod =
            List.head (List.filter (\apiary -> apiary.id == apiaryId) model.data.apiaries)
                |> Maybe.map .varroaMonitoringMethod
                |> Maybe.withDefault "osyp"

        normalizedApiaryMethod =
            if apiaryMethod == "na100pszczol" then
                "na100pszczol"

            else
                "osyp"

        method =
            case model.commercialHive.varroaChartMethod of
                Just explicitMethod ->
                    if explicitMethod == "na100pszczol" then
                        "na100pszczol"

                    else
                        "osyp"

                Nothing ->
                    normalizedApiaryMethod

        unit =
            if method == "na100pszczol" then
                "%"

            else
                t.localize "szt./dzień"

        methodFilteredMeasurements =
            List.map
                (\entry ->
                    { entry
                        | measurements =
                            List.filter (\point -> point.method == "" || point.method == method) entry.measurements
                    }
                )
                relevantMeasurements

        ignoredCount =
            model.commercialHive.varroaIgnoredCount

        chartMeasurements =
            List.map
                (\entry ->
                    { hiveId = entry.hiveId
                    , hiveName = entry.hiveName
                    , measurements =
                        List.map (\point -> { date = point.date, result = point.result, method = point.method }) entry.measurements
                    }
                )
                methodFilteredMeasurements

        chartTreatments =
            hives
                |> List.concatMap
                    (\hive ->
                        (Dict.get hive.id model.data.notesByHive |> Maybe.withDefault [])
                            |> List.filterMap VarroaTreatmentForm.parseNote
                            |> List.map
                                (\treatment ->
                                    { hiveId = hive.id
                                    , hiveName = hive.name
                                    , label = VarroaTreatmentForm.treatmentTypeLabel t.isEnglish treatment.treatmentType
                                    , dateFrom = treatment.dateFrom
                                    , dateTo = treatment.dateTo
                                    }
                                )
                    )

        filteredMeasurements =
            case selectedHiveId of
                Just sid ->
                    List.map
                        (\m -> if m.hiveId == sid then m else { m | measurements = [] })
                        chartMeasurements

                Nothing ->
                    chartMeasurements

        chartInfoText =
            t.localize "Wykres zbiera pomiary warrozy ze wszystkich uli tej pasieki. Nowy pomiar dodasz w karcie ula, w sekcji „Monitorowanie warrozy”."
                ++ " "
                ++ t.localize "Wszystkie serie widoczne. Oczekiwane podwojenie populacji to 3–4 tygodnie. Kliknij nazwę ula w legendzie, aby filtrować."
                ++ " "
                ++ t.localize "Zielone i czerwone linie oraz strefy pokazują bezpieczny i alarmowy próg porażenia z Ustawień (wspólne dla wszystkich pasieczysk), interpolowane między miesiącami."

        chartContent =
            Chart.chartView
                { apiaryId = apiaryId
                , hives = hives
                , measurements = filteredMeasurements
                , treatments = chartTreatments
                , selectedHiveId = selectedHiveId
                , loading = model.commercialHive.varroaLoading
                , error = model.commercialHive.varroaError
                , darkMode = model.shell.darkMode
                , localize = t.localize
                , isEnglish = t.isEnglish
                , unit = unit
                , dateFrom = model.commercialHive.varroaChartDateFrom
                , dateTo = model.commercialHive.varroaChartDateTo
                , onSelectHive =
                    \maybeId ->
                        case maybeId of
                            Just hiveId ->
                                SelectVarroaHive hiveId

                            Nothing ->
                                ClearVarroaSelection
                , onRefresh = VarroaLoadMeasurements
                , onSelectMethod = SelectVarroaChartMethod
                , onDateFromChange = UpdateVarroaChartDateFrom
                , onDateToChange = UpdateVarroaChartDateTo
                , onClearDateRange = ClearVarroaChartDateRange
                , onWholeSeason = VarroaWholeSeason
                , method = method
                , thresholds = model.config.varroaThresholds
                }
    in
    div [ attribute "data-testid" "varroa-chart-view" ]
        [ case model.commercialHive.varroaError of
            Just err ->
                div [ style "color" "#dc2626", style "font-size" "14px", style "margin-bottom" "12px" ] [ text err ]
            Nothing ->
                text ""
        , chartContent
        , div [ style "display" "flex", style "margin-top" "12px" ]
            [ span
                [ title chartInfoText
                , attribute "aria-label" chartInfoText
                , attribute "data-testid" "varroa-chart-info"
                , style "cursor" "help"
                , style "font-size" "12px"
                , style "color" (if model.shell.darkMode then "#888" else "#666")
                , style "border" "1px solid #888"
                , style "border-radius" "50%"
                , style "width" "18px"
                , style "height" "18px"
                , style "display" "inline-flex"
                , style "align-items" "center"
                , style "justify-content" "center"
                ]
                [ text "i" ]
            ]
        , if ignoredCount > 0 then
            p [ style "margin-top" "6px", style "font-size" "13px", style "color" (if model.shell.darkMode then "#fbbf24" else "#92400e"), attribute "data-testid" "varroa-ignored-count" ]
                [ text (t.localize "Pominięto " ++ String.fromInt ignoredCount ++ t.localize " pomiarów o nieprawidłowym formacie.") ]

          else
            text ""
        ]


pollenView : CommercialHivesTranslations -> { apiaryId : String, apiaryName : String } -> Model -> Html Msg
pollenView t info model =
    let
        apiaryId =
            info.apiaryId

        hives =
            List.filter (\hive -> hive.apiaryId == apiaryId) model.data.hives

        hiveOptions =
            List.map (\hive -> { id = hive.id, name = hive.name }) hives

        collections =
            if model.commercialHive.pollenLoadedApiaryId == Just apiaryId then
                case model.commercialHive.pollenCollections of
                    [] ->
                        List.map (\hive -> { hiveId = hive.id, hiveName = hive.name, entries = [] }) hives

                    entries ->
                        entries

            else
                List.map (\hive -> { hiveId = hive.id, hiveName = hive.name, entries = [] }) hives

        chartContent =
            PollenChart.chartView
                { apiaryId = apiaryId
                , hives = hiveOptions
                , collections = collections
                , selectedHiveId = model.commercialHive.pollenSelectedHiveId
                , loading = model.commercialHive.pollenLoading
                , error = model.commercialHive.pollenError
                , darkMode = model.shell.darkMode
                , localize = t.localize
                , dateFrom = model.commercialHive.pollenChartDateFrom
                , dateTo = model.commercialHive.pollenChartDateTo
                , onSelectHive = SelectPollenHive
                , onRefresh = PollenLoadCollections
                , onDateFromChange = UpdatePollenChartDateFrom
                , onDateToChange = UpdatePollenChartDateTo
                , onClearDateRange = ClearPollenChartDateRange
                , onWholeSeason = PollenWholeSeason
                }
    in
    div [ attribute "data-testid" "pollen-chart-view" ]
        [ chartContent
        , div [ style "margin-top" "12px", style "font-size" "13px", style "color" (if model.shell.darkMode then "#9ca3af" else "#4b5563"), attribute "data-testid" "pollen-chart-description" ]
            [ text (t.localize "Wykres zbiera pobrania pyłku ze wszystkich uli tej pasieki. Nowe pobranie zapiszesz w karcie ula, w zakładce „Poławianie pyłku”, albo szybką akcją „Pobrano pyłek”.") ]
        ]


hiveCardView : CommercialHivesTranslations -> String -> Model -> Hive -> Html Msg
hiveCardView t apiaryId model hive =
    let
        cardBg = if model.shell.darkMode then "#17231b" else "#f0fdf4"
        textColor = if model.shell.darkMode then "#e0e0e0" else "#333"
        headingColor = if model.shell.darkMode then "#ffffff" else "#2c3e50"
        borderColor = if model.shell.darkMode then "#333" else "#eee"
        metaBg = if model.shell.darkMode then "#2d2d2d" else "#f1f2f6"
        isDragging = model.shell.draggedOrderItem == Just { collection = CommercialHives, apiaryId = apiaryId, id = hive.id }
        hiveNotes = Dict.get hive.id model.data.notesByHive |> Maybe.withDefault []
        hasTodoNote = NoteTags.hasTodoTag hiveNotes
        pollenOverdue =
            List.head (List.filter (\apiary -> apiary.id == apiaryId) model.data.apiaries)
                |> Maybe.map (\apiary -> PollenAlert.isOverdue model.shell.currentDate apiary hive)
                |> Maybe.withDefault False
        stripsOverdue =
            not (List.isEmpty (VarroaTreatmentForm.overdueStripsTreatments model.shell.currentDate hiveNotes))
        cardOpacity = if hive.isActive then "1" else "0.6"
    in
    div [ class ("ui-card ui-card-interactive" ++ (if isDragging then " ui-card-dragging" else ""))
        , tabindex 0
        , attribute "role" "group"
        , attribute "aria-label"
            ((if t.isEnglish then
                "Hive " ++ hive.name ++ ". Use the up or down arrow keys to change its position."

              else
                "Ul " ++ hive.name ++ ". Użyj strzałek w górę lub w dół, aby zmienić kolejność."
             )
            )
        , style "opacity" cardOpacity
        , draggable "true"
        , on "dragstart" (Decode.succeed (StartOrderDrag CommercialHives apiaryId hive.id))
        , preventDefaultOn "dragover" (Decode.succeed ( OrderDragOver CommercialHives apiaryId hive.id, True ))
        , on "dragend" (Decode.succeed EndOrderDrag)
        , keyboardReorder apiaryId hive.id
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
                , if pollenOverdue then
                    span
                        [ class "hive-pollen-alert"
                        , attribute "data-testid" "commercial-hive-pollen-alert"
                        , attribute "role" "img"
                        , attribute "aria-label" (t.localize "Opróżnij poławiacz pyłku")
                        , title (t.localize "Opróżnij poławiacz pyłku")
                        ]
                        [ text "!" ]

                  else
                    text ""
                , if stripsOverdue then
                    span
                        [ class "hive-todo-indicator"
                        , attribute "data-testid" "commercial-hive-strips-alert"
                        , attribute "role" "img"
                        , attribute "aria-label" (t.localize "Wyjmij paski na warrozę")
                        , title (t.localize "Wyjmij paski na warrozę")
                        ]
                        [ text "!" ]

                  else
                    text ""
                ]
            , div [ class "flex items-center gap-2" ]
                [ Ui.compactButton Ui.Destructive [ attribute "data-testid" "delete-hive-trigger", stopPropagationOn "click" (Decode.succeed (OpenDeleteHiveModal apiaryId hive, True)), title t.delete, attribute "aria-label" t.delete ] [ text (t.localize "🗑️") ]
                ]
            ]
        , p [ style "margin" "5px 0", style "font-size" "14px", style "color" (if model.shell.darkMode then "#b0b0b0" else "#555") ] [ text (t.frameType ++ " " ++ hive.frameType) ]
        , div [ style "margin-top" "10px", style "font-size" "12px", style "background" metaBg, style "padding" "6px", style "border-radius" "4px", style "color" textColor ]
            [ text (t.localize "Matka: " ++ (if hive.queen.hasOpalit then t.localize "Opalitek " ++ t.localize hive.queen.color ++ " #" ++ hive.queen.number else t.localize "Brak opalitka"))
            , if String.trim hive.queen.breedLine /= "" then
                text ("  •  " ++ t.localize "Linia: " ++ hive.queen.breedLine)

              else
                text ""
            ]
        ]


apiarySettingsView : CommercialHivesTranslations -> { apiaryId : String, apiaryName : String } -> Model -> Html Msg
apiarySettingsView t info model =
    let
        inputBg = if model.shell.darkMode then "#2a2a2a" else "white"
        inputColor = if model.shell.darkMode then "#e0e0e0" else "#333"
        inputBorder = if model.shell.darkMode then "1px solid #444" else "1px solid #ccc"
        headingColor = if model.shell.darkMode then "#ffffff" else "#2c3e50"
        textColor = if model.shell.darkMode then "#e0e0e0" else "#333"
        cardBg = if model.shell.darkMode then "#1e1e1e" else "white"
    in
    case model.apiaryList.showEditApiaryModal of
        Just apiary ->
            div [ style "background" cardBg, style "padding" "20px", style "border-radius" "8px", style "color" textColor, attribute "data-testid" "apiary-settings-view" ]
                [ h3 [ style "color" headingColor, style "margin" "0 0 16px 0" ] [ text (t.localize "Ustawienia pasieczyska") ]
                , label [ style "display" "block", style "margin-bottom" "6px", style "color" textColor, style "font-weight" "600" ] [ text (t.localize "Nazwa pasieczyska:") ]
                , input [ class Ui.inputClass, type_ "text", value model.apiaryList.editApiaryNameInput, onInput UpdateEditApiaryNameInput, attribute "aria-label" (t.localize "Nazwa pasieczyska:"), style "width" "100%", style "padding" "8px 12px", style "margin-bottom" "12px", style "font-size" "15px", style "background" inputBg, style "color" inputColor, style "border" inputBorder, style "border-radius" "4px", style "box-sizing" "border-box" ] []
                , label [ style "display" "block", style "margin-bottom" "6px", style "color" textColor, style "font-weight" "600" ] [ text (t.localize "Metoda pomiaru warrozy") ]
                , select [ class Ui.selectClass, value model.apiaryList.editApiaryVarroaMethodInput, onInput UpdateEditApiaryVarroaMethodInput, attribute "data-testid" "apiary-varroa-method", attribute "aria-label" (t.localize "Metoda pomiaru warrozy"), style "width" "100%", style "padding" "8px 12px", style "margin-bottom" "12px", style "font-size" "15px", style "background" inputBg, style "color" inputColor, style "border" inputBorder, style "border-radius" "4px", style "box-sizing" "border-box" ]
                    [ option [ value "osyp", selected (model.apiaryList.editApiaryVarroaMethodInput == "osyp") ] [ text (t.localize "Naturalny osyp (szt./dzień)") ]
                    , option [ value "na100pszczol", selected (model.apiaryList.editApiaryVarroaMethodInput == "na100pszczol") ] [ text (t.localize "Test pudrowy (roztocze na 100 pszczół)") ]
                    ]
                , span [ style "font-size" "12px", style "opacity" "0.85", style "color" textColor ] [ text (t.localize "Wspólna dla wszystkich uli tej pasieki. Pomiary zapisane poprzednią metodą nie znikają — możesz je podejrzeć, wybierając metodę w selektorze podglądu na wykresie.") ]
                , label [ class "flex min-h-11 items-center gap-3 font-semibold", style "display" "flex", style "margin-top" "16px", style "margin-bottom" "8px", style "cursor" "pointer" ]
                    [ input
                        [ type_ "checkbox"
                        , checked model.apiaryList.editApiaryPollenTrappingEnabled
                        , onCheck UpdateEditApiaryPollenTrappingEnabled
                        , attribute "data-testid" "apiary-pollen-trapping-toggle"
                        , attribute "aria-label" (t.localize "Włącz poławianie pyłku")
                        , style "width" "20px"
                        , style "height" "20px"
                        , style "flex-shrink" "0"
                        ]
                        []
                    , text (t.localize "Włącz poławianie pyłku")
                    ]
                , if model.apiaryList.editApiaryPollenTrappingEnabled then
                    div []
                        [ label [ style "display" "block", style "margin-bottom" "6px", style "color" textColor, style "font-weight" "600" ] [ text (t.localize "Co ile dni opróżniać poławiacz dennicowy") ]
                        , input [ class Ui.inputClass, type_ "number", attribute "min" "1", value model.apiaryList.editApiaryPollenBottomInput, onInput UpdateEditApiaryPollenBottomInput, attribute "data-testid" "apiary-pollen-bottom-interval", attribute "aria-label" (t.localize "Co ile dni opróżniać poławiacz dennicowy"), style "display" "block", style "width" "100%", style "padding" "8px 12px", style "margin-top" "6px", style "margin-bottom" "12px", style "font-size" "15px", style "background" inputBg, style "color" inputColor, style "border" inputBorder, style "border-radius" "4px", style "box-sizing" "border-box" ] []
                        , label [ style "display" "block", style "margin-bottom" "6px", style "color" textColor, style "font-weight" "600" ] [ text (t.localize "Co ile dni opróżniać poławiacz powałkowy") ]
                        , input [ class Ui.inputClass, type_ "number", attribute "min" "1", value model.apiaryList.editApiaryPollenTopInput, onInput UpdateEditApiaryPollenTopInput, attribute "data-testid" "apiary-pollen-top-interval", attribute "aria-label" (t.localize "Co ile dni opróżniać poławiacz powałkowy"), style "display" "block", style "width" "100%", style "padding" "8px 12px", style "margin-top" "6px", style "margin-bottom" "12px", style "font-size" "15px", style "background" inputBg, style "color" inputColor, style "border" inputBorder, style "border-radius" "4px", style "box-sizing" "border-box" ] []
                        , case model.apiaryList.editApiaryPollenError of
                            Just err ->
                                div [ style "color" "#dc2626", style "font-size" "13px", style "margin-top" "4px", attribute "data-testid" "apiary-pollen-interval-error", attribute "role" "alert" ]
                                    [ text (t.localize err) ]
                            Nothing ->
                                text ""
                        ]
                  else
                    text ""
                , let
                    bulkDisabled =
                        model.apiaryList.editApiaryBulkPollenTrapInput == "" || apiary.hiveCount <= 0
                  in
                  div []
                    [ label [ style "display" "block", style "margin-top" "14px", style "margin-bottom" "6px", style "font-weight" "bold" ]
                        [ text (t.localize "Poławiacz pyłku dla całej pasieki") ]
                    , select
                        [ class Ui.selectClass
                        , value model.apiaryList.editApiaryBulkPollenTrapInput
                        , onInput UpdateEditApiaryBulkPollenTrapInput
                        , attribute "data-testid" "apiary-bulk-pollen-trap-select"
                        , attribute "aria-label" (t.localize "Poławiacz pyłku dla całej pasieki")
                        , style "display" "block"
                        , style "width" "100%"
                        , style "margin-top" "6px"
                        , style "margin-bottom" "6px"
                        , style "padding" "8px 10px"
                        , style "min-height" "44px"
                        , style "background" inputBg
                        , style "color" inputColor
                        , style "border" inputBorder
                        ]
                        [ option [ attribute "value" "" ] [ text (t.localize "Wybierz…") ]
                        , option [ value "powałkowy" ] [ text (t.localize "Powałkowy") ]
                        , option [ value "dennicowy" ] [ text (t.localize "Dennicowy") ]
                        , option [ value "brak" ] [ text (t.localize "Brak (wyłącz na całej pasiece)") ]
                        ]
                    , Ui.actionButton Ui.Primary
                        [ attribute "data-testid" "apiary-bulk-pollen-trap-apply"
                        , attribute "aria-label" (t.localize "Zastosuj do wszystkich uli")
                        , onClick OpenBulkPollenTrapConfirm
                        , disabled bulkDisabled
                        , attribute "aria-disabled" (if bulkDisabled then "true" else "false")
                        , style "display" "block"
                        , style "width" "100%"
                        , style "margin-top" "6px"
                        ]
                        [ text (t.localize "Zastosuj do wszystkich uli") ]
                    , if bulkDisabled && apiary.hiveCount <= 0 then
                        span [ style "font-size" "13px", style "opacity" "0.8", style "margin-top" "6px", style "display" "block" ]
                            [ text (t.localize "Pasieka nie ma jeszcze uli.") ]

                      else
                        text ""
                    ]
                , label [ style "display" "block", style "margin-bottom" "6px", style "color" textColor, style "font-weight" "600" ] [ text (t.localize "Link NFC pasieczyska") ]
                , input [ class Ui.inputClass, type_ "text", value (model.shell.baseUrl ++ "#apiary/" ++ apiary.id), readonly True, attribute "aria-label" (t.localize "Link NFC pasieczyska"), style "margin-bottom" "10px", style "width" "100%", style "padding" "8px 12px", style "font-size" "15px", style "background" inputBg, style "color" inputColor, style "border" inputBorder, style "border-radius" "4px", style "box-sizing" "border-box" ] []
                , div [ style "display" "flex", style "flex-wrap" "wrap", style "gap" "8px", style "margin-bottom" "12px" ]
                    ([ Ui.actionButton Ui.Nfc [ onClick CopyApiaryNfcLink ] [ text (t.localize "📋 Kopiuj link do NFC") ] ]
                        ++ (if model.shell.webNfcSupported then
                                [ Ui.actionButton Ui.Nfc
                                    [ onClick WriteApiaryNfcLink
                                    , attribute "data-testid" "apiary-nfc-write"
                                    , disabled (model.shell.nfcOperation /= "")
                                    , attribute "aria-disabled" (if model.shell.nfcOperation /= "" then "true" else "false")
                                    , attribute "aria-busy" (if model.shell.nfcOperation == "writing" then "true" else "false")
                                    ]
                                    [ text (if model.shell.nfcOperation == "writing" then (if t.isEnglish then "Writing…" else "Zapisuję…") else if t.isEnglish then "✍️ Write NFC tag" else "✍️ Zapisz tag NFC") ]
                                ]
                            else
                                []
                           )
                    )
                , if model.shell.webNfcSupported then text "" else p [ style "font-size" "13px", style "color" textColor ] [ text (t.localize "Ta przeglądarka nie obsługuje Web NFC. Link możesz skopiować ręcznie.") ]
                , div [ style "margin-top" "16px", style "padding-top" "12px", style "border-top" "1px solid", style "border-color" (if model.shell.darkMode then "#444" else "#ddd") ]
                    [ h3 [ style "color" headingColor, style "margin" "0 0 10px 0" ] [ text (t.localize "Aktywność uli") ]
                    , p [ style "font-size" "13px", style "color" textColor, style "margin-bottom" "10px" ] [ text (t.localize "Nieaktywne ule nie generują zadań w todo i są poszarzone na liście.") ]
                    , div []
                        (List.map
                            (\hive ->
                                label
                                    [ class "flex min-h-11 items-center gap-3 font-semibold"
                                    , style "display" "flex"
                                    , style "margin-bottom" "6px"
                                    , style "cursor" "pointer"
                                    ]
                                    [ input
                                        [ type_ "checkbox"
                                        , checked hive.isActive
                                        , onCheck (\enabled -> UpdateHiveField apiary.id hive.id "isActive" (if enabled then "true" else "false"))
                                        , attribute "data-testid" ("hive-active-toggle-" ++ hive.id)
                                        , attribute "aria-label" hive.name
                                        , style "width" "20px"
                                        , style "height" "20px"
                                        , style "flex-shrink" "0"
                                        ]
                                        []
                                    , text hive.name
                                    ]
                            )
                            (List.filter (\h -> h.apiaryId == apiary.id) model.data.hives)
                        )
                    ]
                , Ui.formActions
                    [ Ui.actionButton Ui.Secondary [ onClick CloseEditApiaryModal ] [ text (t.localize "Anuluj") ]
                    , Ui.actionButton Ui.Save [ onClick SubmitUpdateApiary ] [ text (t.localize "Zapisz") ]
                    ]
                ]

        Nothing ->
            div [ style "padding" "32px 16px", style "text-align" "center" ]
                [ p [ style "font-size" "15px", style "color" textColor ] [ text (t.localize "Brak danych pasieczyska.") ] ]

harvestView : CommercialHivesTranslations -> { apiaryId : String, apiaryName : String } -> Model -> Html Msg
harvestView t info model =
    let
        apiaryId =
            info.apiaryId

        hives =
            List.filter (\hive -> hive.apiaryId == apiaryId) model.data.hives

        hiveOptions =
            List.map (\hive -> { id = hive.id, name = hive.name }) hives

        collections =
            if model.commercialHive.harvestLoadedApiaryId == Just apiaryId then
                case model.commercialHive.harvestCollections of
                    [] ->
                        List.map (\hive -> { hiveId = hive.id, hiveName = hive.name, entries = [] }) hives

                    entries ->
                        entries

            else
                List.map (\hive -> { hiveId = hive.id, hiveName = hive.name, entries = [] }) hives

        chartContent =
            HarvestChart.chartView
                { apiaryId = apiaryId
                , hives = hiveOptions
                , collections = collections
                , selectedHiveId = model.commercialHive.harvestSelectedHiveId
                , hiddenHiveIds = model.commercialHive.harvestHiddenHiveIds
                , loading = model.commercialHive.harvestLoading
                , error = model.commercialHive.harvestError
                , darkMode = model.shell.darkMode
                , localize = t.localize
                , isEnglish = t.isEnglish
                , dateFrom = model.commercialHive.harvestChartDateFrom
                , dateTo = model.commercialHive.harvestChartDateTo
                , mode = if model.commercialHive.harvestChartMode == "Wydarzenia" then HarvestChart.HarvestEvents else HarvestChart.HarvestCumulative
                , onSelectHive = SelectHarvestHive
                , onToggleHive = ToggleHarvestHive
                , onRefresh = HarvestLoadCollections
                , onSetMode = SetHarvestChartMode
                , onDateFromChange = UpdateHarvestChartDateFrom
                , onDateToChange = UpdateHarvestChartDateTo
                , onClearDateRange = ClearHarvestChartDateRange
                , onWholeSeason = HarvestWholeSeason
                }
    in
    div [ attribute "data-testid" "harvest-chart-view" ]
        [ chartContent
        , div [ style "margin-top" "12px", style "font-size" "13px", style "color" (if model.shell.darkMode then "#9ca3af" else "#4b5563"), attribute "data-testid" "harvest-chart-description" ]
            [ text (t.zbiorInfoText) ]
        ]

