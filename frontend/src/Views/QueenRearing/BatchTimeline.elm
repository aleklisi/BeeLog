module Views.QueenRearing.BatchTimeline exposing (batchTimeline, dateOrdinal, remainingText)

import Html exposing (..)
import Html.Attributes exposing (..)
import Html.Events exposing (..)
import I18n.Common exposing (CommonTranslations)
import QueenRearing.Schedule as Schedule
import String
import Types.Core exposing (..)
import Types.QueenRearing as QueenRearing
import Ui.Components as Ui


batchTimeline : Bool -> String -> QueenRearing.RepeatingBatch -> String -> String -> String -> String -> Html Msg
batchTimeline english today batch graftDate starterDate finisherDate emergenceDate =
    let
        tr en pl =
            if english then
                en

            else
                pl

        graftDay =
            dateOrdinal graftDate

        starterDay =
            dateOrdinal starterDate

        finisherDay =
            dateOrdinal finisherDate

        emergenceDay =
            dateOrdinal emergenceDate

        todayDay =
            dateOrdinal today

        valid =
            graftDay >= 0 && starterDay >= graftDay && finisherDay >= starterDay && emergenceDay >= finisherDay

        spanDays =
            Basics.max 1 (emergenceDay - graftDay + 2)

        pct day =
            clamp 0 100 (toFloat (day - graftDay) / toFloat spanDays * 100)

        graftPct =
            pct graftDay

        starterPct =
            pct starterDay

        finisherPct =
            pct finisherDay

        emergencePct =
            pct emergenceDay

        usesIncubator =
            batch.status == Schedule.InIncubator || (batch.status == Schedule.Completed && batch.incubatorBar /= Nothing)

        segment left width color label =
            div [ style "position" "absolute", style "top" "0", style "left" (String.fromFloat left ++ "%"), style "width" (String.fromFloat (Basics.max 0 width) ++ "%"), style "height" "100%", style "background" color, title label ] []
    in
    if not valid then
        text ""

    else
        div [ attribute "data-testid" ("qr-timeline-" ++ batch.id), style "margin" "10px 0", style "font-size" "12px" ]
            [ div [ style "font-weight" "bold", style "margin-bottom" "4px" ] [ text (tr "Batch timeline" "Oś czasu serii") ]
            , div [ style "position" "relative", style "height" "16px", style "background" "#e0e0e0", style "border-radius" "8px", style "overflow" "hidden" ]
                ([ segment graftPct (starterPct - graftPct) "#f7dc6f" (tr "Starter" "Starter")
                 , segment starterPct (finisherPct - starterPct) "#d4ac0d" (tr "Finisher" "Finisher")
                 , segment finisherPct
                    (emergencePct - finisherPct)
                    (if usesIncubator then
                        "#27ae60"

                     else
                        "#82c8a5"
                    )
                    (if usesIncubator then
                        tr "Incubation" "Inkubacja"

                     else
                        tr "Finisher" "Finisher"
                    )
                 , if batch.status == Schedule.Completed && Maybe.withDefault 0 batch.emergedCount > 0 || (todayDay >= emergenceDay && todayDay >= 0) then
                    segment emergencePct (100 - emergencePct) "#e74c3c" (tr "Emerged" "Wygryzione")

                   else
                    text ""
                 ]
                    ++ (if todayDay >= graftDay && todayDay <= emergenceDay then
                            [ div [ style "position" "absolute", style "top" "0", style "left" (String.fromFloat (pct todayDay) ++ "%"), style "width" "3px", style "height" "100%", style "background" "#3498db", style "z-index" "2", title (tr "Today" "Dzisiaj") ] [] ]

                        else
                            []
                       )
                )
            , div [ style "display" "flex", style "justify-content" "space-between", style "font-size" "10px" ]
                [ span [] [ text (tr "Grafting " "Przekładanie " ++ graftDate) ]
                , span [] [ text (tr "Starter " "Starter " ++ starterDate) ]
                , span []
                    [ text
                        ((if usesIncubator then
                            tr "Incubator " "Inkubator "

                          else
                            tr "Finisher " "Finisher "
                         )
                            ++ finisherDate
                        )
                    ]
                , span [] [ text (tr "Emergence " "Wygryzienie " ++ emergenceDate) ]
                ]
            ]


dateOrdinal : String -> Int
dateOrdinal date =
    case String.split "-" (String.left 10 date) |> List.filterMap String.toInt of
        [ year, month, day ] ->
            let
                years =
                    year - 1

                leapYears =
                    years // 4 - years // 100 + years // 400

                monthDays =
                    List.take (Basics.max 0 (month - 1))
                        [ 31
                        , if modBy 400 year == 0 || (modBy 4 year == 0 && modBy 100 year /= 0) then
                            29

                          else
                            28
                        , 31
                        , 30
                        , 31
                        , 30
                        , 31
                        , 31
                        , 30
                        , 31
                        , 30
                        , 31
                        ]
                        |> List.sum
            in
            years * 365 + leapYears + monthDays + day - 1

        _ ->
            -1


remainingText : Int -> String
remainingText milliseconds =
    let
        hour =
            60 * 60 * 1000

        day =
            24 * hour
    in
    if milliseconds < day then
        String.fromInt ((milliseconds + hour - 1) // hour) ++ " h"

    else
        String.fromInt ((milliseconds + day - 1) // day) ++ " d"
