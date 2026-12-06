module Views.Todo exposing (todoView)

import Dict exposing (Dict)
import Html exposing (..)
import Html.Attributes exposing (..)
import Html.Events exposing (..)
import Json.Decode as Decode
import Types.Core exposing (..)
import Types.Todo exposing (TodoItem, TodoSeverity(..), TodoTarget(..))
import I18n exposing (Translations)
import Ui.Components as Ui


todoView : Translations -> Model -> Html Msg
todoView t model =
    let
        english = model.language == EN
        dark = model.darkMode
        cardBg = if dark then "#17231b" else "#f0fdf4"
        textColor = if dark then "#e0e0e0" else "#333"
        headingColor = if dark then "#ffffff" else "#2c3e50"
        borderColor = if dark then "#333" else "#eee"
        metaBg = if dark then "#2d2d2d" else "#f1f2f6"

        items = model.todoItems

        ( batchItems, apiaryItems ) =
            List.partition (\item -> isBatchItem item.target) items

        apiaryGroups =
            groupByApiary t english cardBg textColor headingColor borderColor metaBg apiaryItems

        urgentCount =
            List.filter (\item -> item.severity == Critical || item.severity == Warning) items
                |> List.length

        criticalCount =
            List.filter (\item -> item.severity == Critical) items |> List.length
    in
    div []
        [ Ui.pageHeader
            [ Ui.actionButton Ui.Secondary [ onClick (NavigateTo ApiariesView), attribute "aria-label" t.back ] [ text t.back ]
            , h2 [ style "margin" "0", style "color" headingColor ] [ text (todoTitle english) ]
            ]
            []
        , if model.todoLoaded && List.isEmpty items then
            emptyState t english cardBg textColor headingColor borderColor

          else if not model.todoLoaded then
            loadingState t english cardBg textColor

          else
            div [ style "display" "flex", style "flex-direction" "column", style "gap" "16px", style "margin-bottom" "20px" ]
                ( List.concat
                    [ [ hodowlaMatekSection t english cardBg textColor headingColor borderColor metaBg batchItems urgentCount criticalCount ]
                      , apiaryGroups
                    ]
                    ++ [ summaryBar t english urgentCount cardBg textColor headingColor borderColor ]
                )
        ]


todoTitle : Bool -> String
todoTitle english =
    if english then
        "To-Do"

    else
        "Zadania do zrobienia"


emptyState : Translations -> Bool -> String -> String -> String -> String -> Html Msg
emptyState t english cardBg textColor headingColor borderColor =
    div [ style "padding" "48px 16px", style "text-align" "center", style "background" cardBg, style "border-radius" "8px", style "border" ("1px dashed " ++ borderColor), style "color" (if textColor == "#e0e0e0" then "#aaa" else "#666") ]
        [ h3 [ style "margin" "0", style "color" headingColor, style "font-size" "20px" ] [ text (if english then "No to-do items" else "Brak zadań do zrobienia") ]
        , p [ style "margin-top" "8px", style "color" textColor, style "font-size" "15px" ] [ text (if english then "All hives, mating hives and breeding series are up to date." else "Wszystkie ule, uliki i serie hodowlane są na bieżąco.") ]
        ]


loadingState : Translations -> Bool -> String -> String -> Html Msg
loadingState t english cardBg textColor =
    div [ style "padding" "48px 16px", style "text-align" "center", style "background" cardBg, style "border-radius" "8px", style "color" textColor ]
        [ p [ style "margin" "0", style "font-size" "15px" ] [ text (if english then "Loading to-do items…" else "Ładowanie zadań do zrobienia…") ]
        ]


hodowlaMatekSection :
    Translations
    -> Bool
    -> String
    -> String
    -> String
    -> String
    -> String
    -> List TodoItem
    -> Int
    -> Int
    -> Html Msg
hodowlaMatekSection t english cardBg textColor headingColor borderColor metaBg batchItems _ criticalCount =
    let
        title =
            if english then
                "Queen breeding (" ++ String.fromInt (List.length batchItems) ++ ")"

            else
                "Hodowla matek (" ++ String.fromInt (List.length batchItems) ++ ")"
    in
    section
        [ attribute "aria-label" title
        , style "margin-bottom" "16px"
        ]
        [ div [ style "display" "flex", style "justify-content" "space-between", style "align-items" "center", style "margin-bottom" "10px", style "flex-wrap" "wrap", style "gap" "8px" ]
            [ h3 [ style "margin" "0", style "color" headingColor, style "font-size" "17px", style "font-weight" "700" ] [ text title ]
            , if List.isEmpty batchItems then
                text ""

              else
                urgentBadge criticalCount
            ]
        , if List.isEmpty batchItems then
            div [ style "padding" "24px 16px", style "text-align" "center", style "background" metaBg, style "border-radius" "6px", style "color" (if textColor == "#e0e0e0" then "#888" else "#666"), style "font-size" "14px" ]
                [ text (if english then "No queen-rearing items." else "Brak pozycji hodowli matek.") ]

          else
            div [ style "display" "flex", style "flex-direction" "column", style "gap" "10px" ]
                (List.map
                    (\item ->
                        todoItemView
                            t
                            english
                            cardBg
                            textColor
                            headingColor
                            borderColor
                            metaBg
                            item
                    )
                    batchItems
                )
        ]


todoItemView :
    Translations -> Bool -> String -> String -> String -> String -> String -> TodoItem -> Html Msg
todoItemView t english cardBg textColor headingColor borderColor _ item =
    let
        onClickMsg =
            case item.target of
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

        severityText =
            Types.Todo.severityLabel english item.severity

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
    in
    Ui.card
        [ style "background" itemBg
        , style "border-left" ("4px solid " ++ Types.Todo.severityColor item.severity)
        , attribute "data-testid" ("todo-item-" ++ item.id)
        , attribute "data-severity" (case item.severity of
                Critical ->
                    "critical"

                Warning ->
                    "warning"

                Info ->
                    "info"
            )
        , onClick onClickMsg
        , style "cursor" "pointer"
        ]
        [ div [ style "display" "flex", style "justify-content" "space-between", style "align-items" "flex-start", style "gap" "10px", style "flex-wrap" "wrap" ]
            [ div [ style "flex" "1", style "min-width" "0" ]
                [ h3 [ style "margin" "0", style "color" headingColor, style "font-size" "15px", style "font-weight" "700", style "line-height" "1.3" ] [ text item.title ]
                , p [ style "margin" "4px 0 0 0", style "color" textColor, style "font-size" "13px", style "line-height" "1.4" ] [ text item.description ]
                ]
            , div [ style "display" "flex", style "flex-direction" "column", style "align-items" "flex-end", style "gap" "6px", style "flex-shrink" "0" ]
                [ span [ style "display" "inline-flex", style "align-items" "center", style "gap" "6px", style "padding" "2px 8px", style "border-radius" "10px", style "font-size" "11px", style "font-weight" "700", style "background" (severityBadgeBg item.severity), style "color" "#ffffff", style "text-transform" "uppercase", style "letter-spacing" "0.4px" ]
                    [ span [ style "width" "8px", style "height" "8px", style "border-radius" "50%", style "background" "#ffffff", style "display" "inline-block" ] []
                    , text severityText
                    ]
                , div [ style "display" "flex", style "align-items" "center", style "gap" "6px", style "font-size" "12px", style "color" textColor ]
                    [ text (t.localize "📅 " ++ dueText) ]
                , Ui.itemActions
                    [ Ui.compactButton Ui.Primary [ onClick onClickMsg, stopPropagationOn "click" (Decode.succeed ( NoOp, True )) ] [ text item.actionLabel ]
                    ]
                ]
            ]
        ]


severityBadgeBg : TodoSeverity -> String
severityBadgeBg severity =
    case severity of
        Critical ->
            "#e74c3c"

        Warning ->
            "#f1c40f"

        Info ->
            "#3498db"


urgentBadge : Int -> Html Msg
urgentBadge count =
    div [ style "display" "inline-flex", style "align-items" "center", style "gap" "4px", style "padding" "2px 8px", style "border-radius" "10px", style "background" "#e74c3c", style "color" "#ffffff", style "font-size" "12px", style "font-weight" "700" ]
        [ text ("⚠ " ++ String.fromInt count) ]


urgentOrEmpty : Int -> Html Msg
urgentOrEmpty count =
    if count > 0 then
        urgentBadge count

    else
        text ""


groupByApiary :
    Translations
    -> Bool
    -> String
    -> String
    -> String
    -> String
    -> String
    -> List TodoItem
    -> List (Html Msg)
groupByApiary t english cardBg textColor headingColor borderColor metaBg items =
    let
        ordered =
            List.foldl
                (\item acc ->
                    let
                        key =
                            apiaryKey item.target
                    in
                    if List.any (\( existingKey, _ ) -> existingKey == key) acc then
                        List.map
                            (\( existingKey, existingItems ) ->
                                if existingKey == key then
                                    ( existingKey, item :: existingItems )

                                else
                                    ( existingKey, existingItems )
                            )
                            acc

                    else
                        ( key, [ item ] ) :: acc
                )
                []
                items

        renderGroup ( groupKey, groupItems ) =
            let
                firstItem = List.head groupItems |> Maybe.map .target
                title =
                    case firstItem of
                        Just (TodoApiary info) ->
                            info.apiaryName

                        Just (TodoHive info) ->
                            "Ul: " ++ info.hiveName

                        Just (TodoUlik info) ->
                            "Ulik: " ++ info.ulikName

                        _ ->
                            "Pasieka"

                critical =
                    List.filter (\i -> i.severity == Critical) groupItems |> List.length
            in
            section
                [ attribute "aria-label" title
                , style "margin-bottom" "16px"
                ]
                [ div [ style "display" "flex", style "justify-content" "space-between", style "align-items" "center", style "margin-bottom" "10px", style "flex-wrap" "wrap", style "gap" "8px" ]
                    [ h3 [ style "margin" "0", style "color" headingColor, style "font-size" "17px", style "font-weight" "700" ] [ text title ]
                    , urgentOrEmpty critical
                    ]
                , div [ style "display" "flex", style "flex-direction" "column", style "gap" "10px" ]
                    (List.map (\item -> todoItemView t english cardBg textColor headingColor borderColor metaBg item) groupItems)
                ]
    in
    List.map renderGroup ordered


apiaryKey : TodoTarget -> String
apiaryKey target =
    case target of
        TodoHive info ->
            info.apiaryId

        TodoUlik info ->
            info.apiaryId

        TodoApiary info ->
            info.apiaryId

        TodoBatch _ ->
            "hodowla-matek"


isBatchItem : TodoTarget -> Bool
isBatchItem target =
    case target of
        TodoBatch _ ->
            True

        _ ->
            False


summaryBar : Translations -> Bool -> Int -> String -> String -> String -> String -> Html Msg
summaryBar t english urgentCount cardBg textColor headingColor borderColor =
    let
        bg =
            if textColor == "#e0e0e0" then
                "#1a1a1a"

            else
                "#f8fafc"

        border =
            if textColor == "#e0e0e0" then
                "#333"

            else
                "#ddd"

        color =
            if textColor == "#e0e0e0" then
                "#e0e0e0"

            else
                "#333"
    in
    div [ style "padding" "12px 16px", style "background" bg, style "border-radius" "6px", style "border" ("1px solid " ++ border), style "color" color, style "font-size" "14px", style "display" "flex", style "justify-content" "space-between", style "align-items" "center", style "flex-wrap" "wrap", style "gap" "10px" ]
        [ text (if english then "Items requiring attention: " else "Zadania wymagające uwagi: " ++ String.fromInt urgentCount)
        , if urgentCount > 0 then
            text (String.fromInt urgentCount)

          else
            text ""
        ]
