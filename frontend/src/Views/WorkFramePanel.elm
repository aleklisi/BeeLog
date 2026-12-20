module Views.WorkFramePanel exposing (workFramePanel)

import Html exposing (..)
import Html.Attributes exposing (..)
import Html.Events exposing (..)
import I18n.HiveDetail exposing (HiveDetailTranslations)
import Types.Core exposing (..)
import Types.Hive exposing (..)
import Types.Helpers exposing (..)
import Ui.Components as Ui


workFramePanel : HiveDetailTranslations -> Model -> Hive -> String -> Html Msg
workFramePanel t model hive apiaryId =
    let
        nextSection =
            nextWorkFrameSection hive.lastWorkFrameSection

        selectedSection =
            if model.hiveDetail.workFrameSelectedSection >= 1 && model.hiveDetail.workFrameSelectedSection <= 3 then
                model.hiveDetail.workFrameSelectedSection

            else
                nextSection

        cutDate =
            if String.trim model.hiveDetail.workFrameCutDate == "" then
                model.shell.currentDate

            else
                model.hiveDetail.workFrameCutDate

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
    in
    div [ attribute "data-testid" "work-frame-panel" ]
        [ p [ style "margin-top" "0", style "font-weight" "bold", attribute "data-testid" "work-frame-next" ]
                [ text (t.localize "Kolejna sekcja do wycięcia: " ++ String.fromInt nextSection) ]
            , label [ style "display" "block", style "margin-bottom" "6px" ] [ text (t.localize "Sekcja do wycięcia:") ]
            , select
                [ onInput (\val -> UpdateWorkFrameSection (Maybe.withDefault nextSection (String.toInt val)))
                , value (String.fromInt selectedSection)
                , attribute "data-testid" "work-frame-section"
                , style "width" "100%"
                , style "padding" "10px"
                , style "font-size" "16px"
                , style "margin-bottom" "10px"
                , style "background" inputBg
                , style "color" inputColor
                , style "border" inputBorder
                , style "box-sizing" "border-box"
                ]
                (List.map
                    (\section ->
                        option [ value (String.fromInt section), selected (selectedSection == section) ]
                            [ text (t.localize "Sekcja " ++ String.fromInt section) ]
                    )
                    [ 1, 2, 3 ]
                )
            , label [ style "display" "block", style "margin-bottom" "6px" ] [ text (t.localize "Data wycięcia:") ]
            , input
                [ type_ "date"
                , value cutDate
                , onInput UpdateWorkFrameCutDate
                , attribute "data-testid" "work-frame-date"
                , style "width" "100%"
                , style "padding" "10px"
                , style "font-size" "16px"
                , style "margin-bottom" "10px"
                , style "background" inputBg
                , style "color" inputColor
                , style "border" inputBorder
                , style "box-sizing" "border-box"
                ]
                []
            , case model.hiveDetail.workFrameError of
                Just message ->
                    p [ style "color" "#e74c3c", style "margin-top" "0", attribute "data-testid" "work-frame-error" ] [ text message ]

                Nothing ->
                    text ""
            , Ui.actionButton Ui.Primary
                [ onClick (CutWorkFrameSection apiaryId hive.id)
                , disabled model.hiveDetail.workFrameSaving
                , attribute "data-testid" "work-frame-cut"
                ]
                [ text (t.localize "Wytnij sekcję " ++ String.fromInt selectedSection) ]
            , if String.trim hive.lastWorkFrameCutDate == "" then
                text ""

              else
                p [ style "margin-bottom" "0", style "font-size" "13px", style "opacity" "0.8" ]
                    [ text
                        (t.localize "Ostatnie wycięcie: "
                            ++ hive.lastWorkFrameCutDate
                            ++ t.localize " (sekcja "
                            ++ String.fromInt hive.lastWorkFrameSection
                            ++ ")"
                        )
                    ]
        ]
