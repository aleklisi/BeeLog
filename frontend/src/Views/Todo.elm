module Views.Todo exposing (todoView)

import Html exposing (..)
import Html.Attributes exposing (..)
import Html.Events exposing (..)
import Json.Decode as Decode
import Types.Core exposing (..)
import Types.Language exposing (..)
import Types.Todo exposing (TodoGroup, TodoItem, TodoSeverity(..), TodoTarget(..), TodoTimeCategory(..), todoTimeCategoryLabel, classifyTimeCategory)
import Todo.Rules as TodoRules exposing (TimeCategorySection, groupItemsBySeverity, groupItemsByTimeCategory)
import I18n.Common exposing (CommonTranslations)
import Ui.Components as Ui


todoView : CommonTranslations -> Model -> Html Msg
todoView t model =
    let
        english =
            model.shell.language == EN

        dark =
            model.shell.darkMode

        cardBg =
            if dark then "#17231b" else "#f0fdf4"

        textColor =
            if dark then "#e0e0e0" else "#333"

        headingColor =
            if dark then "#ffffff" else "#2c3e50"

        borderColor =
            if dark then "#333" else "#eee"

        items =
            model.todo.todoItems

        isDataLoaded =
            model.data.apiariesLoaded && model.data.queenRearingLoaded && model.todo.todoLoaded

        urgentCount =
            model.todo.todoUrgentCount

        currentDate =
            model.shell.currentDate

        timeSections =
            TodoRules.groupItemsByTimeCategory english currentDate items
                |> List.map
                    (\section ->
                        if model.todo.todoGroupByApiary then
                            { section | groups = List.concatMap (\group -> TodoRules.groupItemsByApiary english model.data.apiaries group.items) section.groups }
                        else
                            section
                    )
    in
    div [ attribute "data-testid" "todo-view" ]
        [ Ui.pageHeader
            [ Ui.backButton [] (NavigateBack ApiariesView) t.back
            , h2 [ class "text-2xl font-bold", style "margin" "0", style "color" headingColor ] [ text (todoTitle english) ]
            ]
            []
        , if not isDataLoaded then
            loadingState english cardBg textColor

          else if List.isEmpty items then
            emptyState english cardBg textColor headingColor borderColor

          else
            div [ style "display" "flex", style "flex-direction" "column", style "gap" "16px", style "margin-bottom" "20px" ]
                (groupByApiaryToggle english model.todo.todoGroupByApiary
                    :: capNotice english model.todo.todoTotalCount dark
                    :: List.map (timeCategorySection t english cardBg textColor headingColor borderColor currentDate) timeSections
                    ++ [ summaryBar english urgentCount dark ]
                )
        ]


groupByApiaryToggle : Bool -> Bool -> Html Msg
groupByApiaryToggle english enabled =
    label [ class "inline-flex min-h-11 items-center gap-2 text-sm font-medium", attribute "data-testid" "todo-group-by-apiary-toggle" ]
        [ input [ type_ "checkbox", checked enabled, onCheck SetTodoGroupByApiary ] []
        , text (if english then "Group by apiary" else "Grupuj po pasieczyskach")
        ]


todoTitle : Bool -> String
todoTitle english =
    if english then
        "To-Do"

    else
        "Zadania do zrobienia"


capNotice : Bool -> Int -> Bool -> Html Msg
capNotice english totalCount dark =
    if totalCount > 200 then
        div
            [ attribute "data-testid" "todo-cap-notice"
            , style "padding" "10px 14px"
            , style "border-radius" "6px"
            , style "background" (if dark then "#2c2511" else "#fff8e1")
            , style "border" ("1px solid " ++ (if dark then "#8a6d3b" else "#f1c40f"))
            , style "color" (if dark then "#f9e79f" else "#7d6608")
            , style "font-size" "14px"
            , style "font-weight" "600"
            ]
            [ text
                (if english then
                    "Showing 200 of " ++ String.fromInt totalCount

                 else
                    "Pokazano 200 z " ++ String.fromInt totalCount
                )
            ]

    else
        text ""


emptyState : Bool -> String -> String -> String -> String -> Html Msg
emptyState english cardBg textColor headingColor borderColor =
    div
        [ attribute "data-testid" "todo-empty-state"
        , style "padding" "48px 16px"
        , style "text-align" "center"
        , style "background" cardBg
        , style "border-radius" "8px"
        , style "border" ("1px dashed " ++ borderColor)
        , style "color" (if textColor == "#e0e0e0" then "#aaa" else "#666")
        ]
        [ h3 [ style "margin" "0", style "color" headingColor, style "font-size" "20px" ]
            [ text (if english then "No to-do items" else "Brak zadań do zrobienia") ]
        , p [ style "margin-top" "8px", style "color" textColor, style "font-size" "15px" ]
            [ text (if english then "All hives, mating hives and breeding series are up to date." else "Wszystkie ule, uliki i serie hodowlane są na bieżąco.") ]
        ]


loadingState : Bool -> String -> String -> Html Msg
loadingState english cardBg textColor =
    div
        [ attribute "data-testid" "todo-loading-state"
        , style "padding" "48px 16px"
        , style "text-align" "center"
        , style "background" cardBg
        , style "border-radius" "8px"
        , style "color" textColor
        ]
        [ p [ style "margin" "0", style "font-size" "15px" ]
            [ text (if english then "Loading to-do items…" else "Ładowanie zadań do zrobienia…") ]
        ]


groupSection : CommonTranslations -> Bool -> String -> String -> String -> String -> String -> TodoGroup -> Html Msg
groupSection t english cardBg textColor headingColor borderColor currentDate group =
    section
        [ attribute "aria-label" group.sectionTitle
        , style "margin-bottom" "8px"
        ]
        [ div [ style "display" "flex", style "justify-content" "space-between", style "align-items" "center", style "margin-bottom" "10px", style "flex-wrap" "wrap", style "gap" "8px" ]
            [ h3 [ style "margin" "0", style "color" headingColor, style "font-size" "17px", style "font-weight" "700" ]
                [ text group.sectionTitle ]
            ]
        , div [ style "display" "flex", style "flex-direction" "column", style "gap" "10px" ]
            (List.map (\item -> todoItemView t english cardBg textColor headingColor borderColor currentDate item) group.items)
        ]


timeCategorySection : CommonTranslations -> Bool -> String -> String -> String -> String -> String -> TimeCategorySection -> Html Msg
timeCategorySection t english cardBg textColor headingColor borderColor currentDate section =
    let
        categoryKey =
            case section.category of
                Just Today ->
                    "dzis"

                Just Tomorrow ->
                    "jutro"

                Just Overdue ->
                    "zalegle"

                Just NoDueDate ->
                    "bez-terminu"

                Nothing ->
                    "inne"

        headerNodes =
            case section.category of
                Just category ->
                    let
                        label =
                            todoTimeCategoryLabel english category

                        count =
                            List.sum (List.map (\group -> List.length group.items) section.groups)
                    in
                    [ div [ attribute "data-testid" ("todo-time-section-" ++ categoryKey), style "display" "flex", style "justify-content" "space-between", style "align-items" "center", style "margin-bottom" "10px", style "flex-wrap" "wrap", style "gap" "8px" ]
                        [ h3 [ style "margin" "0", style "color" headingColor, style "font-size" "17px", style "font-weight" "700" ] [ text label ]
                        , span [ attribute "data-testid" ("todo-time-section-counter-" ++ categoryKey), style "color" (if textColor == "#e0e0e0" then "#aaa" else "#666"), style "font-size" "14px", style "font-weight" "600" ] [ text ("(" ++ String.fromInt count ++ ")") ]
                        ]
                    ]

                Nothing ->
                    []
    in
    div [ style "margin-bottom" "8px" ]
        ( headerNodes
            ++ List.map (groupSection t english cardBg textColor headingColor borderColor currentDate) section.groups
        )


todoItemView : CommonTranslations -> Bool -> String -> String -> String -> String -> String -> TodoItem -> Html Msg
todoItemView t english cardBg textColor headingColor borderColor currentDate item =
    let
        onClickMsg =
            targetMsg item.target

        severityText =
            Types.Todo.severityLabel english item.severity

        severityIcon =
            case item.severity of
                Critical ->
                    "⛔"

                Warning ->
                    "⚠"

                Info ->
                    "ℹ"

        isOverdue =
            case classifyTimeCategory currentDate item of
                Just Overdue ->
                    True

                _ ->
                    False

        dueText =
            case item.dueDate of
                Just date ->
                    if english then
                        "Due: " ++ date

                    else
                        "Termin: " ++ date

                Nothing ->
                    if english then
                        "No due date"

                    else
                        "Brak terminu"

        itemBg =
            case item.severity of
                Critical ->
                    if cardBg == "#17231b" then "#3a1a1a" else "#fdedec"

                Warning ->
                    if cardBg == "#17231b" then "#3a331a" else "#fdf3e0"

                Info ->
                    if cardBg == "#17231b" then "#1a333a" else "#e3f2fd"

        badgeTextColor =
            case item.severity of
                Warning ->
                    "#1f2937"

                _ ->
                    "#ffffff"

        onKeyDownActivate =
            preventDefaultOn "keydown"
                (Decode.field "key" Decode.string
                    |> Decode.andThen
                        (\key ->
                            if key == "Enter" || key == " " then
                                Decode.succeed ( onClickMsg, True )

                            else
                                Decode.fail "ignore"
                        )
                )
    in
    Ui.card
        [ class "todo-item-card"
        , tabindex 0
        , attribute "role" "button"
        , attribute "aria-label" (item.title ++ " — " ++ severityText)
        , style "background" itemBg
        , style "border-left" ("4px solid " ++ (if isOverdue then "#e74c3c" else Types.Todo.severityColor item.severity))
        , attribute "data-testid" ("todo-item-" ++ item.id)
        , attribute "data-severity"
            (case item.severity of
                Critical ->
                    "critical"

                Warning ->
                    "warning"

                Info ->
                    "info"
            )
        , onClick onClickMsg
        , onKeyDownActivate
        , style "cursor" "pointer"
        ]
        [ div [ style "display" "flex", style "justify-content" "space-between", style "align-items" "flex-start", style "gap" "10px", style "flex-wrap" "wrap" ]
            [ div [ style "flex" "1", style "min-width" "180px" ]
                [ h4 [ style "margin" "0", style "color" (if isOverdue then "#e74c3c" else headingColor), style "font-size" "15px", style "font-weight" "700", style "line-height" "1.3" ] [ text ((if isOverdue then "❗ " else "") ++ item.title) ]
                , p [ style "margin" "4px 0 0 0", style "color" textColor, style "font-size" "13px", style "line-height" "1.4" ] [ text item.description ]
                ]
            , div [ style "display" "flex", style "flex-direction" "column", style "align-items" "flex-end", style "gap" "6px", style "flex-shrink" "0" ]
                [ span
                    [ attribute "data-testid" ("todo-severity-" ++ item.id)
                    , style "display" "inline-flex"
                    , style "align-items" "center"
                    , style "gap" "5px"
                    , style "padding" "2px 8px"
                    , style "border-radius" "10px"
                    , style "font-size" "11px"
                    , style "font-weight" "700"
                    , style "background" (severityBadgeBg item.severity)
                    , style "color" badgeTextColor
                    , style "text-transform" "uppercase"
                    , style "letter-spacing" "0.4px"
                    ]
                    [ span [ attribute "aria-hidden" "true", style "color" (if isOverdue then "#e74c3c" else "#ffffff"), style "margin-right" "4px" ] [ text (if isOverdue then "❗" else "") ]
                    , span [ attribute "aria-hidden" "true" ] [ text severityIcon ]
                    , text severityText
                    ]
                , div [ style "display" "flex", style "align-items" "center", style "gap" "6px", style "font-size" "12px", style "color" (if isOverdue then "#e74c3c" else textColor) ]
                    [ text (t.localize "📅 " ++ dueText) ]
                , Ui.itemActions
                    [ Ui.compactButton Ui.Primary
                        [ stopPropagationOn "click" (Decode.succeed ( onClickMsg, True ))
                        ]
                        [ text item.actionLabel ]
                    ]
                ]
            ]
        ]


targetMsg : TodoTarget -> Msg
targetMsg target =
    case target of
        TodoHive info ->
            NavigateTo (HiveDetailView { apiaryId = info.apiaryId, hiveId = info.hiveId, hiveName = info.hiveName })

        TodoUlik info ->
            NavigateTo (UlikDetailView { apiaryId = info.apiaryId, ulikId = info.ulikId, ulikName = info.ulikName })

        TodoBatch info ->
            NavigateTo (QueenRearingBatchView info.batchId)

        TodoApiary info ->
            if info.apiaryType == "trutowisko" then
                NavigateTo (UlikListView { apiaryId = info.apiaryId, apiaryName = info.apiaryName })

            else
                NavigateTo (HiveListView { apiaryId = info.apiaryId, apiaryName = info.apiaryName })


severityBadgeBg : TodoSeverity -> String
severityBadgeBg severity =
    case severity of
        Critical ->
            "#c0392b"

        Warning ->
            "#f1c40f"

        Info ->
            "#2980b9"


summaryBar : Bool -> Int -> Bool -> Html Msg
summaryBar english urgentCount dark =
    let
        bg =
            if dark then "#1a1a1a" else "#f8fafc"

        border =
            if dark then "#333" else "#ddd"

        color =
            if dark then "#e0e0e0" else "#333"
    in
    div
        [ attribute "data-testid" "todo-summary-bar"
        , style "padding" "12px 16px"
        , style "background" bg
        , style "border-radius" "6px"
        , style "border" ("1px solid " ++ border)
        , style "color" color
        , style "font-size" "14px"
        , style "display" "flex"
        , style "justify-content" "space-between"
        , style "align-items" "center"
        , style "flex-wrap" "wrap"
        , style "gap" "10px"
        ]
        [ text
            (if english then
                "Urgent items (critical & warnings): " ++ String.fromInt urgentCount

             else
                "Pilne zadania (krytyczne i ostrzeżenia): " ++ String.fromInt urgentCount
            )
        ]
