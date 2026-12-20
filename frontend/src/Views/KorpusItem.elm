module Views.KorpusItem exposing (korpusItemView)

import Html exposing (..)
import Html.Attributes exposing (..)
import Html.Events exposing (..)
import I18n.HiveDetail exposing (HiveDetailTranslations)
import Json.Decode as Decode
import Types.Core exposing (..)
import Types.Hive exposing (..)
import Ui.Components as Ui


korpusItemView : HiveDetailTranslations -> String -> String -> Int -> Model -> Korpus -> Html Msg
korpusItemView t apiaryId hiveId totalCount model korpus =
    let
        boxBg =
            if model.shell.darkMode then
                "#242424"

            else
                "#fdfefe"

        borderColor =
            if model.shell.darkMode then
                "#444"

            else
                "#dcdde1"

        textColor =
            if model.shell.darkMode then
                "#e0e0e0"

            else
                "#333"
    in
    div
        [ class
            ("transform-gpu transition-[transform,opacity,box-shadow] duration-300 ease-out "
                ++ (if model.hiveDetail.draggedKorpusId == Just korpus.id then
                        "scale-[1.02] -rotate-1 opacity-60 shadow-xl ring-2 ring-amber-400 z-10"

                    else
                        "scale-100 rotate-0 opacity-100 shadow-sm hover:shadow-md"
                   )
            )
        , attribute "data-korpus-id" korpus.id
        , attribute "data-korpus-card" (apiaryId ++ "|" ++ hiveId ++ "|" ++ korpus.id)
        ]
        [ if korpus.hasExcluderAbove then
            div
                [ style "display" "flex"
                , style "align-items" "center"
                , style "justify-content" "center"
                , style "padding" "6px"
                , style "background"
                    (if model.shell.darkMode then
                        "#332200"

                     else
                        "#fcf3cf"
                    )
                , style "border"
                    (if model.shell.darkMode then
                        "1px dashed #f39c12"

                     else
                        "1px dashed #f1c40f"
                    )
                , style "border-radius" "4px"
                , style "margin-bottom" "5px"
                , style "font-size" "13px"
                , style "font-weight" "bold"
                , style "color"
                    (if model.shell.darkMode then
                        "#f1c40f"

                     else
                        "#d68910"
                    )
                ]
                [ text (t.localize "🟧 Krata odgrodowa") ]

          else
            text (t.localize "")
        , if korpus.hasFoilAbove then
            div
                [ style "display" "flex"
                , style "align-items" "center"
                , style "justify-content" "center"
                , style "padding" "6px"
                , style "background"
                    (if model.shell.darkMode then
                        "#173344"

                     else
                        "#eaf2f8"
                    )
                , style "border"
                    (if model.shell.darkMode then
                        "1px dashed #5dade2"

                     else
                        "1px dashed #3498db"
                    )
                , style "border-radius" "4px"
                , style "margin-bottom" "5px"
                , style "font-size" "13px"
                , style "font-weight" "bold"
                , style "color"
                    (if model.shell.darkMode then
                        "#85c1e9"

                     else
                        "#2874a6"
                    )
                ]
                [ text (t.localize "🟦 Szczelna folia nad korpusem") ]

          else
            text (t.localize "")
        , div
            [ attribute "data-korpus-drop" (apiaryId ++ "|" ++ hiveId ++ "|" ++ korpus.id ++ "|before")
            , class "transition-[background-color,opacity] duration-200 ease-out"
            , title (t.localize "Upuść tutaj, aby przenieść korpus nad ten korpus")
            , style "height" "24px"
            , style "background"
                (if model.hiveDetail.draggedKorpusId == Nothing then
                    "transparent"

                 else
                    "#85c1e9"
                )
            , style "opacity"
                (if model.hiveDetail.draggedKorpusId == Nothing then
                    "0.35"

                 else
                    "1"
                )
            , style "border-radius" "4px"
            ]
            []
        , div [ style "background" boxBg, style "border" ("1px solid " ++ borderColor), style "padding" "14px", style "border-radius" "6px", style "color" textColor ]
            [ div [ style "display" "flex", style "justify-content" "space-between", style "align-items" "center", style "margin-bottom" "8px", style "flex-wrap" "wrap", style "gap" "8px" ]
                [ span [ style "font-weight" "bold" ] [ text (t.localize "Korpus #" ++ korpus.id) ]
                , Ui.compactButton Ui.Neutral
                    [ attribute "data-korpus-drag-handle" korpus.id
                    , attribute "aria-label" (t.localize ("Zmień kolejność korpusu " ++ korpus.id ++ ". Użyj strzałek w górę lub w dół."))
                    , draggable "true"
                    , class "transition-transform duration-150 hover:scale-110 active:scale-95 focus-visible:ring-2 focus-visible:ring-lime-500"
                    , on "dragstart" (Decode.succeed (StartKorpusDrag korpus.id))
                    , on "dragend" (Decode.succeed EndKorpusDrag)
                    , preventDefaultOn "keydown"
                        (Decode.field "key" Decode.string
                            |> Decode.andThen
                                (\key ->
                                    case key of
                                        "ArrowUp" ->
                                            Decode.succeed ( MoveKorpusByKeyboard apiaryId hiveId korpus.id -1, True )

                                        "ArrowDown" ->
                                            Decode.succeed ( MoveKorpusByKeyboard apiaryId hiveId korpus.id 1, True )

                                        _ ->
                                            Decode.fail "Not a reorder key"
                                )
                        )
                    , style "cursor"
                        (if model.hiveDetail.draggedKorpusId == Just korpus.id then
                            "grabbing"

                         else
                            "grab"
                        )
                    , style "font-size" "18px"
                    , title (t.localize "Przeciągnij korpus, aby zmienić jego położenie; użyj strzałek w górę lub w dół.")
                    ]
                    [ text "⠿" ]
                , Ui.itemActions
                    [ button [ class "korpus-action min-h-9 rounded-md bg-green-100 px-2.5 py-1.5 font-semibold text-green-900 shadow-sm transition-colors hover:bg-green-200 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-green-600", onClick (AddKorpusAbove apiaryId hiveId korpus.id), title (t.localize "Dodaj korpus nad") ] [ text (t.localize "+ ⬆️") ]
                    , button [ class "korpus-action min-h-9 rounded-md bg-green-100 px-2.5 py-1.5 font-semibold text-green-900 shadow-sm transition-colors hover:bg-green-200 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-green-600", onClick (AddKorpusBelow apiaryId hiveId korpus.id), title (t.localize "Dodaj korpus pod") ] [ text (t.localize "+ ⬇️") ]
                    , Ui.compactButton Ui.Destructive
                        [ onClick (DeleteKorpus apiaryId hiveId korpus.id)
                        , disabled (totalCount <= 1)
                        , attribute "aria-label" (t.localize "Usuń korpus")
                        , title
                            (t.localize
                                (if totalCount <= 1 then
                                    "W ulu musi pozostać co najmniej jeden korpus"

                                 else
                                    "Usuń ten korpus"
                                )
                            )
                        ]
                        [ text (t.localize "🗑️") ]
                    ]
                ]
            , div [ style "display" "flex", style "flex-direction" "column", style "gap" "8px", style "margin-top" "8px", style "border-top" ("1px solid " ++ borderColor), style "padding-top" "8px" ]
                [ div [ style "display" "flex", style "align-items" "center", style "gap" "8px" ]
                    [ label [ style "display" "flex", style "align-items" "center", style "gap" "8px", style "cursor" "pointer", style "font-size" "14px", style "padding" "4px 0" ]
                        [ input [ type_ "checkbox", checked korpus.hasQueen, onCheck (\_ -> ToggleKorpusQueen apiaryId hiveId korpus.id), style "width" "18px", style "height" "18px" ] []
                        , text (t.localize "Matka")
                        ]
                    , span
                        [ title (t.localize "matka jest w tym korpusie")
                        , style "cursor" "help"
                        , style "font-size" "12px"
                        , style "color"
                            (if model.shell.darkMode then
                                "#888"

                             else
                                "#666"
                            )
                        , style "border" "1px solid #888"
                        , style "border-radius" "50%"
                        , style "width" "18px"
                        , style "height" "18px"
                        , style "display" "inline-flex"
                        , style "align-items" "center"
                        , style "justify-content" "center"
                        ]
                        [ text (t.localize "i") ]
                    ]
                , div [ style "display" "flex", style "align-items" "center", style "gap" "8px" ]
                    [ label [ style "display" "flex", style "align-items" "center", style "gap" "8px", style "cursor" "pointer", style "font-size" "14px", style "padding" "4px 0" ]
                        [ input [ type_ "checkbox", checked korpus.hasExcluderAbove, onCheck (\_ -> ToggleKorpusExcluder apiaryId hiveId korpus.id), style "width" "18px", style "height" "18px" ] []
                        , text (t.localize "Krata odgrodowa nad korpusem")
                        ]
                    ]
                , div [ style "display" "flex", style "align-items" "center", style "gap" "8px" ]
                    [ label [ style "display" "flex", style "align-items" "center", style "gap" "8px", style "cursor" "pointer", style "font-size" "14px", style "padding" "4px 0" ]
                        [ input [ type_ "checkbox", checked korpus.hasFoilAbove, onCheck (\_ -> ToggleKorpusFoil apiaryId hiveId korpus.id), style "width" "18px", style "height" "18px" ] []
                        , text (t.localize "Folia na korpusie")
                        ]
                    , span
                        [ title (t.localize "Szczelna folia odcina korpusy położone nad nią od korpusów poniżej. Oznaczenie działa jak krata odgrodowa i znajduje się nad tym korpusem.")
                        , style "cursor" "help"
                        , style "font-size" "12px"
                        , style "color"
                            (if model.shell.darkMode then
                                "#888"

                             else
                                "#666"
                            )
                        , style "border" "1px solid #888"
                        , style "border-radius" "50%"
                        , style "width" "18px"
                        , style "height" "18px"
                        , style "display" "inline-flex"
                        , style "align-items" "center"
                        , style "justify-content" "center"
                        ]
                        [ text (t.localize "i") ]
                    ]
                , div [ style "display" "flex", style "align-items" "center", style "gap" "8px" ]
                    [ label [ style "display" "flex", style "align-items" "center", style "gap" "8px", style "cursor" "pointer", style "font-size" "14px", style "padding" "4px 0" ]
                        [ input [ type_ "checkbox", checked korpus.hasOpenEntrance, onCheck (\_ -> ToggleKorpusEntrance apiaryId hiveId korpus.id), style "width" "18px", style "height" "18px" ] []
                        , text (t.localize "Otwarty wylotek w korpusie")
                        ]
                    , span
                        [ title (t.localize "Otwiera wylotek w tym korpusie i pozwala prowadzić ul dwurodzinny.")
                        , style "cursor" "help"
                        , style "font-size" "12px"
                        , style "color"
                            (if model.shell.darkMode then
                                "#888"

                             else
                                "#666"
                            )
                        , style "border" "1px solid #888"
                        , style "border-radius" "50%"
                        , style "width" "18px"
                        , style "height" "18px"
                        , style "display" "inline-flex"
                        , style "align-items" "center"
                        , style "justify-content" "center"
                        ]
                        [ text (t.localize "i") ]
                    ]
                , div
                    [ attribute "data-korpus-drop" (apiaryId ++ "|" ++ hiveId ++ "|" ++ korpus.id ++ "|after")
                    , class "transition-[background-color,opacity] duration-200 ease-out"
                    , title (t.localize "Upuść tutaj, aby przenieść korpus pod ten korpus")
                    , style "height" "24px"
                    , style "background"
                        (if model.hiveDetail.draggedKorpusId == Nothing then
                            "transparent"

                         else
                            "#82e0aa"
                        )
                    , style "opacity"
                        (if model.hiveDetail.draggedKorpusId == Nothing then
                            "0.35"

                         else
                            "1"
                        )
                    , style "border-radius" "4px"
                    ]
                    []
                ]
            ]
        ]
