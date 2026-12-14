module Views.QueenRearing.Calendar exposing (calendarView)

import Html exposing (..)
import Html.Attributes exposing (..)
import Html.Events exposing (..)
import I18n.Common exposing (CommonTranslations)
import QueenRearing.Schedule as Schedule
import Types.Core exposing (..)
import Types.Hive exposing (..)
import Views.QueenRearing.Shared as Shared


calendarView : CommonTranslations -> Model -> Html Msg
calendarView t model =
    let
        english =
            t.isEnglish

        tr =
            Shared.tr t

        section =
            Shared.section model
    in
    let
        allEvents =
            Schedule.calculateCalendarEvents model.queenRearingData.rearingBatches

        calendarWeek =
            Schedule.getCalendarWeek model.currentDate model.queenRearingCalendarWeekOffset allEvents

        totalWeekEvents =
            List.sum (List.map (List.length << .events) calendarWeek.days)

        dayShort dayOfWeek =
            case dayOfWeek of
                1 ->
                    tr "Mon" "Pn"

                2 ->
                    tr "Tue" "Wt"

                3 ->
                    tr "Wed" "Śr"

                4 ->
                    tr "Thu" "Cz"

                5 ->
                    tr "Fri" "Pt"

                6 ->
                    tr "Sat" "Sb"

                7 ->
                    tr "Sun" "Nd"

                _ ->
                    ""

        navBtnStyle =
            "qr-custom-btn px-3 py-1.5 text-sm font-medium rounded-md transition-colors cursor-pointer "
                ++ (if model.darkMode then
                        "bg-slate-800 hover:bg-slate-700 text-slate-200 border border-slate-600"

                    else
                        "bg-white hover:bg-slate-100 text-slate-800 border border-slate-300 shadow-xs"
                   )

        todayBtnStyle =
            "qr-custom-btn px-3 py-1.5 text-sm font-medium rounded-md transition-colors cursor-pointer bg-emerald-700 hover:bg-emerald-800 text-white shadow-xs"

        renderEvent event =
            let
                timing =
                    Schedule.classifyEventTiming model.currentDate event.date

                styleConfig =
                    case timing of
                        Schedule.EventOverdue ->
                            { cardBg =
                                if model.darkMode then
                                    "bg-red-950/40"

                                else
                                    "bg-red-50"
                            , cardBorder =
                                if model.darkMode then
                                    "border-red-800/80"

                                else
                                    "border-red-300"
                            , textCol =
                                if model.darkMode then
                                    "text-red-200"

                                else
                                    "text-red-900"
                            , badgeBg = "bg-red-600 text-white"
                            , badgeLabel = tr "Overdue" "Zaległe"
                            , timingTestId = "qr-event-overdue"
                            }

                        Schedule.EventToday ->
                            { cardBg =
                                if model.darkMode then
                                    "bg-amber-950/40"

                                else
                                    "bg-amber-50"
                            , cardBorder =
                                if model.darkMode then
                                    "border-amber-800/80"

                                else
                                    "border-amber-300"
                            , textCol =
                                if model.darkMode then
                                    "text-amber-200"

                                else
                                    "text-amber-900"
                            , badgeBg = "bg-amber-600 text-white"
                            , badgeLabel = tr "Today" "Dziś"
                            , timingTestId = "qr-event-today"
                            }

                        Schedule.EventFuture ->
                            { cardBg =
                                if model.darkMode then
                                    "bg-slate-800/80"

                                else
                                    "bg-slate-50"
                            , cardBorder =
                                if model.darkMode then
                                    "border-slate-700"

                                else
                                    "border-slate-200"
                            , textCol =
                                if model.darkMode then
                                    "text-slate-100"

                                else
                                    "text-slate-900"
                            , badgeBg =
                                if model.darkMode then
                                    "bg-slate-700 text-slate-200"

                                else
                                    "bg-slate-200 text-slate-700"
                            , badgeLabel = tr "Upcoming" "Planowane"
                            , timingTestId = "qr-event-future"
                            }

                stage =
                    Schedule.stageLabel english event.stage
            in
            button
                [ onClick (NavigateTo (QueenRearingBatchView event.batchId))
                , type_ "button"
                , attribute "data-testid" ("qr-calendar-event-" ++ event.batchId)
                , attribute "data-timing" styleConfig.timingTestId
                , class
                    ("qr-custom-btn w-full text-left p-2.5 rounded-lg border text-sm cursor-pointer block hover:brightness-95 dark:hover:brightness-110 "
                        ++ styleConfig.cardBg
                        ++ " "
                        ++ styleConfig.cardBorder
                    )
                ]
                [ div [ class "flex items-center justify-between gap-1 mb-1" ]
                    [ span [ class ("text-[10px] uppercase tracking-wider font-bold px-1.5 py-0.5 rounded " ++ styleConfig.badgeBg), attribute "data-testid" styleConfig.timingTestId ]
                        [ text styleConfig.badgeLabel ]
                    , span [ class "text-xs font-mono font-bold opacity-80" ]
                        [ text event.batchNumber ]
                    ]
                , div [ class ("font-semibold text-sm " ++ styleConfig.textCol) ]
                    [ text stage ]
                , div [ class "text-xs opacity-70 mt-0.5" ]
                    [ text (tr "Series: " "Seria: " ++ event.batchNumber) ]
                ]

        renderDay day =
            let
                isToday =
                    day.isToday

                dayBg =
                    if model.darkMode then
                        if isToday then
                            "bg-slate-900 border-blue-500 ring-2 ring-blue-500/30"

                        else
                            "bg-slate-900/60 border-slate-700/80"

                    else if isToday then
                        "bg-white border-blue-500 ring-2 ring-blue-400/30 shadow-sm"

                    else
                        "bg-white border-slate-200 shadow-xs"
            in
            div
                [ class ("rounded-xl border p-3 flex flex-col " ++ dayBg)
                , attribute "data-testid" ("qr-calendar-day-" ++ day.date)
                ]
                [ div [ class "flex items-center justify-between border-b pb-2 mb-2 border-slate-200 dark:border-slate-700" ]
                    [ div [ class "flex items-baseline gap-2" ]
                        [ span [ class "font-bold text-sm" ] [ text (dayShort day.dayOfWeek) ]
                        , span [ class "text-xs text-slate-500 dark:text-slate-400 font-mono" ] [ text day.date ]
                        ]
                    , if isToday then
                        span
                            [ class "text-xs font-bold px-2 py-0.5 rounded-full bg-blue-600 text-white"
                            , attribute "data-testid" "qr-calendar-day-today"
                            ]
                            [ text (tr "Today" "Dziś") ]

                      else
                        text ""
                    ]
                , if List.isEmpty day.events then
                    div [ class "flex items-center text-xs text-slate-400 dark:text-slate-500 italic py-2" ]
                        [ text (tr "No tasks" "Brak zadań") ]

                  else
                    div [ class "flex flex-col gap-1.5" ]
                        (List.map renderEvent day.events)
                ]
    in
    section (tr "Queen Rearing Calendar" "Kalendarz prac w hodowli matek")
        [ div [ class "flex flex-wrap items-center justify-between gap-3 mb-4" ]
            [ div [ class "flex items-center gap-2" ]
                [ button
                    [ onClick (ChangeQueenRearingCalendarWeek -1)
                    , attribute "data-testid" "qr-calendar-prev-week"
                    , class navBtnStyle
                    ]
                    [ text (tr "← Previous week" "← Poprzedni tydzień") ]
                , button
                    [ onClick ResetQueenRearingCalendarWeek
                    , attribute "data-testid" "qr-calendar-current-week"
                    , class todayBtnStyle
                    ]
                    [ text (tr "Current week" "Bieżący tydzień") ]
                , button
                    [ onClick (ChangeQueenRearingCalendarWeek 1)
                    , attribute "data-testid" "qr-calendar-next-week"
                    , class navBtnStyle
                    ]
                    [ text (tr "Next week →" "Następny tydzień →") ]
                ]
            , div [ class "text-sm font-semibold text-slate-700 dark:text-slate-300 font-mono" ]
                [ text (calendarWeek.startDate ++ "  —  " ++ calendarWeek.endDate) ]
            ]
        , if totalWeekEvents == 0 then
            div
                [ attribute "data-testid" "qr-calendar-empty"
                , class "p-8 text-center rounded-xl border border-dashed border-slate-300 dark:border-slate-700 my-4 bg-slate-50/50 dark:bg-slate-800/30"
                ]
                [ p [ class "text-base font-medium text-slate-600 dark:text-slate-400 m-0" ]
                    [ text (tr "No scheduled tasks this week." "Brak zaplanowanych prac w tym tygodniu.") ]
                , p [ class "text-xs text-slate-400 dark:text-slate-500 mt-1 m-0" ]
                    [ text (tr "Batches with active or planned milestones will appear in their scheduled weeks." "Serie z zaplanowanymi etapami pojawią się w odpowiednich tygodniach.") ]
                ]

          else
            text ""
        , div
            [ class "flex flex-col gap-3 mt-4"
            , attribute "data-testid" "qr-calendar-week-grid"
            ]
            (List.map renderDay calendarWeek.days)
        ]
