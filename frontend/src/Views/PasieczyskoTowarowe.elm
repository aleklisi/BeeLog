module Views.PasieczyskoTowarowe exposing (hiveListView)

import Html exposing (..)
import Html.Attributes exposing (..)
import Html.Events exposing (..)
import Json.Decode as Decode
import Types.Core exposing (..)
import Types.Decoders exposing (..)
import Types.Helpers exposing (..)
import Views.HiveDetail exposing (hiveDetailView)
import I18n exposing (Translations)
import Ui.Components as Ui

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
            [ Ui.actionButton Ui.Primary [ onClick OpenNewHiveModal ] [ text t.addHive ]
            ]
        , div [ style "display" "flex", style "flex-direction" "column", style "gap" "15px" ]
            (List.map (hiveCardView t info.apiaryId model) (List.filter (\hive -> hive.apiaryId == info.apiaryId) model.hives))
        , if model.hivesHasMore then
            div [ style "display" "flex", style "justify-content" "center", style "margin-top" "15px" ]
                [ Ui.actionButton Ui.Secondary [ onClick LoadMoreHives, attribute "data-testid" "load-more-hives" ] [ text (t.localize "Pokaż więcej") ] ]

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
            [ h3 [ style "margin" "0", style "color" headingColor, style "min-width" "0", style "overflow-wrap" "anywhere" ] [ text hive.name ]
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
