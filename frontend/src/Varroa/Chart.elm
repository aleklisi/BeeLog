module Varroa.Chart exposing (chartView, dateInRange, isInvalidDateRange, xAxisRange)

import Basics
import Html exposing (Html, button, div, input, label, text)
import Html.Attributes exposing (attribute, class, disabled, style, type_, value)
import Html.Events exposing (onClick, onInput)
import Svg exposing (Svg, circle, clipPath, defs, g, line, path, rect, svg)
import Svg.Attributes as SvgAttr
import Types.Core
import Types.Hive exposing (Hive)
import Types.Helpers exposing (dateToDays, daysToDate, parseDate)
import Varroa.Thresholds as VarroaThresholds


type alias ChartModel msg =
    { apiaryId : String
    , hives : List Hive
    , measurements : List { hiveId : String, hiveName : String, measurements : List { date : String, result : Float, method : String } }
    , treatments : List TreatmentInput
    , selectedHiveId : Maybe String
    , loading : Bool
    , error : Maybe String
    , darkMode : Bool
    , localize : String -> String
    , isEnglish : Bool
    , unit : String
    , dateFrom : String
    , dateTo : String
    , onSelectHive : Maybe String -> msg
    , onSelectMethod : String -> msg
    , onRefresh : msg
    , onDateFromChange : String -> msg
    , onDateToChange : String -> msg
    , onClearDateRange : msg
    , onWholeSeason : msg
    , method : String
    , thresholds : VarroaThresholds.Thresholds
    }


type alias TreatmentInput =
    { hiveId : String
    , hiveName : String
    , label : String
    , dateFrom : String
    , dateTo : Maybe String
    }


type alias TreatmentMarker =
    { hiveId : String
    , hiveName : String
    , label : String
    , dateFrom : String
    , dateTo : String
    , startDay : Float
    , endDay : Float
    , isRange : Bool
    }


type alias Pt =
    { x : Float
    , y : Float
    , date : String
    , result : Float
    , hiveId : String
    , method : String
    }


type alias HiveSeries =
    { hiveId : String
    , hiveName : String
    , color : String
    , points : List Pt
    , trend : Maybe { curve : List Pt, doublingWeeks : Maybe Float }
    }


pointMethod : String -> String
pointMethod method =
    if method == "na100pszczol" then
        "na100pszczol"

    else
        "osyp"


isSingleMethodView : ChartModel msg -> Bool
isSingleMethodView _ =
    True


parseDay : String -> Maybe Float
parseDay date =
    case parseDate date of
        Just ( yr, mo, dy ) ->
            Just (toFloat (dateToDays yr mo dy))

        Nothing ->
            Nothing


dateInRange : String -> String -> String -> Bool
dateInRange from to date =
    case parseDay date of
        Nothing ->
            False

        Just day ->
            (case parseDay from of
                Nothing ->
                    True

                Just fromDay ->
                    day >= fromDay
            )
                && (case parseDay to of
                        Nothing ->
                            True

                        Just toDay ->
                            day <= toDay
                   )


isInvalidDateRange : String -> String -> Bool
isInvalidDateRange from to =
    case ( parseDay from, parseDay to ) of
        ( Just fromDay, Just toDay ) ->
            fromDay > toDay

        _ ->
            False


xAxisRange : String -> String -> List Float -> Maybe ( Float, Float )
xAxisRange dateFrom dateTo pointDays =
    let
        start =
            case parseDay dateFrom of
                Just day ->
                    Just day

                Nothing ->
                    List.minimum pointDays

        end =
            case parseDay dateTo of
                Just day ->
                    Just day

                Nothing ->
                    List.maximum pointDays
    in
    case ( start, end ) of
        ( Just mn, Just mx ) ->
            if mn <= mx then
                Just ( mn, mx )

            else
                Just ( mx, mn )

        _ ->
            Nothing


visibleTreatments : ChartModel msg -> Maybe ( Float, Float ) -> List TreatmentMarker
visibleTreatments model xRange =
    let
        selected hiveId =
            case model.selectedHiveId of
                Just selectedId ->
                    selectedId == hiveId

                Nothing ->
                    True

        parseMarker treatment =
            case parseDay treatment.dateFrom of
                Just startDay ->
                    let
                        maybeEnd =
                            case treatment.dateTo of
                                Just rawEnd ->
                                    parseDay rawEnd

                                Nothing ->
                                    Just startDay
                    in
                    case maybeEnd of
                        Just endDay ->
                            let
                                normalizedEnd =
                                    Basics.max startDay endDay
                            in
                            Just
                                { hiveId = treatment.hiveId
                                , hiveName = treatment.hiveName
                                , label = treatment.label
                                , dateFrom = treatment.dateFrom
                                , dateTo =
                                    case treatment.dateTo of
                                        Just rawEnd ->
                                            rawEnd

                                        Nothing ->
                                            treatment.dateFrom
                                , startDay = startDay
                                , endDay = normalizedEnd
                                , isRange = normalizedEnd > startDay
                                }

                        Nothing ->
                            Nothing

                Nothing ->
                    Nothing

        intersectsRange marker =
            case xRange of
                Just ( mn, mx ) ->
                    marker.endDay >= mn && marker.startDay <= mx

                Nothing ->
                    False
    in
    model.treatments
        |> List.filter (\treatment -> selected treatment.hiveId)
        |> List.filterMap parseMarker
        |> List.filter intersectsRange


palette : List String
palette =
    [ "#ef4444", "#f97316", "#eab308", "#84cc16", "#22c55e", "#10b981", "#14b8a6", "#06b6d4", "#0ea5e9", "#3b82f6", "#6366f1", "#a855f7", "#d946ef" ]


chartView : ChartModel msg -> Html msg
chartView model =
    if model.loading then
        div [ style "display" "flex", style "justify-content" "center", style "padding" "40px", style "color" (axisColor model) ]
            [ text (model.localize "Ładowanie pomiarów warrozy…") ]

    else
        case model.error of
            Just err ->
                div
                    [ style "padding" "12px"
                    , style "color" "#dc2626"
                    , style "background" (bgColor model)
                    , style "border" "1px solid"
                    , style "border-color" (borderColor model)
                    , style "border-radius" "6px"
                    , style "margin-bottom" "12px"
                    ]
                    [ text err
                    , div [ style "margin-top" "8px" ]
                        [ button
                            [ onClick model.onRefresh
                            , style "font-size" "14px"
                            , style "color" (accentColor model)
                            , style "background" "none"
                            , style "border" "none"
                            , style "cursor" "pointer"
                            ]
                            [ text (model.localize "Odśwież") ]
                        ]
                    ]

            Nothing ->
                let
                    series =
                        buildSeries model

                    allPoints =
                        List.concatMap .points series

                    parsedPoints =
                        List.map
                            (\p ->
                                case parseDate p.date of
                                    Just ( yr, mo, dy ) ->
                                        Just { p | x = toFloat (dateToDays yr mo dy) }

                                    Nothing ->
                                        Nothing
                            )
                            allPoints

                    validPoints =
                        List.filterMap identity parsedPoints

                    hasData =
                        not (List.isEmpty validPoints)

                    chartWidth =
                        700

                    chartHeight =
                        340

                    margin =
                        { top = 30, right = 20, bottom = 70, left = 70 }

                    plotWidth =
                        toFloat chartWidth - toFloat margin.left - toFloat margin.right

                    plotHeight =
                        toFloat chartHeight - toFloat margin.top - toFloat margin.bottom

                    xRange =
                        xAxisRange model.dateFrom model.dateTo (List.map .x validPoints)

                    treatmentMarkers =
                        visibleTreatments model xRange

                    hasChart =
                        hasData || (not (List.isEmpty treatmentMarkers) && xRange /= Nothing)

                    thresholdAlarmMax =
                        if not hasData || not (isSingleMethodView model) then
                            0

                        else
                            case xRange of
                                Just ( mn, mx ) ->
                                    VarroaThresholds.maxAlarmInRange model.method model.thresholds (round mn) (round mx)

                                Nothing ->
                                    0

                    safeCurve =
                        if not hasData || not (isSingleMethodView model) then
                            []

                        else
                            case xRange of
                                Just ( mn, mx ) ->
                                    VarroaThresholds.curvePoints model.method "safe" model.thresholds (round mn) (round mx)

                                Nothing ->
                                    []

                    alarmCurve =
                        if not hasData || not (isSingleMethodView model) then
                            []

                        else
                            case xRange of
                                Just ( mn, mx ) ->
                                    VarroaThresholds.curvePoints model.method "alarm" model.thresholds (round mn) (round mx)

                                Nothing ->
                                    []

                    yMax =
                        case validPoints of
                            [] ->
                                1

                            pts ->
                                Basics.max (Maybe.withDefault 0 (List.maximum (List.map .result pts))) thresholdAlarmMax + 1

                    xPos dateDays =
                        case xRange of
                            Just ( mn, mx ) ->
                                if mn == mx then
                                    toFloat margin.left + plotWidth / 2

                                else
                                    toFloat margin.left + ((dateDays - mn) / (mx - mn)) * plotWidth

                            Nothing ->
                                toFloat margin.left + plotWidth / 2

                    yPos result =
                        toFloat margin.top + plotHeight - ((result / yMax) * plotHeight)

                    xTicks =
                        case xRange of
                            Just ( mn, mx ) ->
                                List.range 0 4
                                    |> List.map (\i -> mn + toFloat i * (mx - mn) / 4.0)
                                    |> dedupeFloats

                            Nothing ->
                                []

                    yTicks =
                        List.map (\i -> toFloat i * yMax / 4.0) (List.range 0 4)
                in
                div []
                    [ dateFilterEl model
                    , if hasChart then
                        div
                            [ style "width" "100%"
                            , style "overflow" "hidden"
                            , attribute "data-testid" "varroa-chart-svg"
                            , attribute "role" "img"
                            , attribute "aria-label" (chartDescription model series)
                            ]
                            [ svg
                                [ SvgAttr.viewBox ("0 0 " ++ String.fromInt chartWidth ++ " " ++ String.fromInt chartHeight)
                                , SvgAttr.preserveAspectRatio "xMidYMid meet"
                                , style "display" "block"
                                , style "width" "100%"
                                , style "height" "auto"
                                , style "font-family" "system-ui, -apple-system, sans-serif"
                                , style "font-size" "12px"
                                ]
                                [ defsEl chartWidth chartHeight margin plotWidth plotHeight
                                , g []
                                    [ axesEl model margin plotWidth plotHeight xTicks yTicks xPos yPos
                                    , g [ attribute "clip-path" "url(#varroa-clip)" ]
                                    (treatmentRangesEl model treatmentMarkers xRange xPos margin plotHeight
                                        ++ thresholdZonesEl model margin plotWidth plotHeight xPos yPos safeCurve alarmCurve
                                        ++ thresholdLinesEl model xPos yPos safeCurve alarmCurve
                                        ++ treatmentMarkersEl model treatmentMarkers xPos margin plotHeight
                                        ++ List.concatMap
                                            (\s ->
                                                case s.trend of
                                                    Just trend ->
                                                        [ trendPath s trend xPos yPos, pointsEl s xPos yPos model ]

                                                    Nothing ->
                                                        [ pointsEl s xPos yPos model ]
                                            )
                                            series
                                            ++ [ referenceBandEl series xPos yPos model ]
                                    )
                                    ]
                                ]
                            , hiddenDataTable model series
                            ]

                      else
                        emptyStateView model
                    , lineLegendEl series treatmentMarkers model
                    , methodSelectorEl model
                    , legendEl series model
                    , doublingSummary series model
                    , div
                        [ style "margin-top" "10px"
                        , style "font-size" "13px"
                        , style "color" (axisColor model)
                        , attribute "data-testid" "varroa-chart-description"
                        ]
                        [ text
                            ((case model.selectedHiveId of
                                Just _ ->
                                    model.localize "Wybrano jeden ul – pasmo odniesienia 3–4 tygodnie widoczne. Oczekiwane podwojenie populacji to 3–4 tygodnie."

                                Nothing ->
                                    model.localize "Wszystkie serie widoczne. Oczekiwane podwojenie populacji to 3–4 tygodnie. Kliknij nazwę ula w legendzie, aby filtrować."
                             )
                                ++ (if hasData && isSingleMethodView model then
                                        " " ++ model.localize "Zielone i czerwone linie oraz strefy pokazują bezpieczny i alarmowy próg porażenia z Ustawień (wspólne dla wszystkich pasieczysk), interpolowane między miesiącami."

                                    else
                                        ""
                                   )
                            )
                        ]
                    ]


dateFilterEl : ChartModel msg -> Html msg
dateFilterEl model =
    let
        hasRange =
            model.dateFrom /= "" || model.dateTo /= ""

        invalidRange =
            isInvalidDateRange model.dateFrom model.dateTo
    in
    div
        [ style "display" "flex"
        , style "flex-wrap" "wrap"
        , style "gap" "10px"
        , style "align-items" "flex-end"
        , style "margin-bottom" "12px"
        , attribute "data-testid" "varroa-chart-date-filter"
        ]
        [ label [ class "flex flex-col gap-1 text-sm", style "color" (axisColor model) ]
            [ text (model.localize "Od")
            , input
                [ class "ui-input"
                , type_ "date"
                , attribute "id" "varroa-chart-date-from"
                , value model.dateFrom
                , onInput model.onDateFromChange
                , attribute "data-testid" "varroa-chart-date-from"
                , attribute "aria-label" (model.localize "Od")
                ]
                []
            ]
        , label [ class "flex flex-col gap-1 text-sm", style "color" (axisColor model) ]
            [ text (model.localize "Do")
            , input
                [ class "ui-input"
                , type_ "date"
                , attribute "id" "varroa-chart-date-to"
                , value model.dateTo
                , onInput model.onDateToChange
                , attribute "data-testid" "varroa-chart-date-to"
                , attribute "aria-label" (model.localize "Do")
                ]
                []
            ]
        , if hasRange then
            button
                [ type_ "button"
                , class "ui-btn ui-btn-neutral ui-btn-sm"
                , style "padding" "4px 10px"
                , style "font-size" "13px"
                , style "color" (axisColor model)
                , onClick model.onClearDateRange
                , attribute "data-testid" "varroa-chart-date-clear"
                ]
                [ text (model.localize "Wyczyść") ]

          else
            text ""

        , button
            [ type_ "button"
            , class "ui-btn ui-btn-neutral ui-btn-sm"
            , style "padding" "4px 10px"
            , style "font-size" "13px"
            , style "color" (axisColor model)
            , onClick model.onWholeSeason
            , attribute "data-testid" "varroa-chart-whole-season"
            ]
            [ text (model.localize "Cały sezon") ]

        , if invalidRange then
            div
                [ style "color" "#dc2626"
                , style "font-size" "13px"
                , attribute "data-testid" "varroa-chart-date-error"
                , attribute "role" "alert"
                ]
                [ text (model.localize "Data „od” nie może być późniejsza niż data „do”.") ]

          else
            text ""
        ]


emptyStateView : ChartModel msg -> Html msg
emptyStateView model =
    let
        hasRange =
            model.dateFrom /= "" || model.dateTo /= ""

        ( heading, hint ) =
            if hasRange then
                ( model.localize "Brak pomiarów warrozy w wybranym zakresie dat."
                , model.localize "Wyczyść zakres dat, aby zobaczyć wszystkie pomiary."
                )

            else
                ( model.localize "Brak pomiarów warrozy."
                , model.localize "Dodaj pierwszy pomiar w karcie ula, w sekcji „Monitorowanie warrozy”."
                )
    in
    div
        [ style "display" "flex"
        , style "flex-direction" "column"
        , style "align-items" "center"
        , style "justify-content" "center"
        , style "gap" "6px"
        , style "min-height" "220px"
        , style "color" (axisColor model)
        , attribute "data-testid" "varroa-chart-empty"
        ]
        [ text heading
        , text hint
        ]


defsEl : Int -> Int -> { top : Int, right : Int, bottom : Int, left : Int } -> Float -> Float -> Svg msg
defsEl _ _ margin plotWidth plotHeight =
    defs []
        [ clipPath [ SvgAttr.id "varroa-clip" ]
            [ rect
                [ SvgAttr.x (String.fromInt margin.left)
                , SvgAttr.y (String.fromInt margin.top)
                , SvgAttr.width (floatToStr plotWidth)
                , SvgAttr.height (floatToStr plotHeight)
                ]
                []
            ]
        ]


axesEl : ChartModel msg -> { top : Int, right : Int, bottom : Int, left : Int } -> Float -> Float -> List Float -> List Float -> (Float -> Float) -> (Float -> Float) -> Svg msg
axesEl model margin plotWidth plotHeight xTicks yTicks xPos yPos =
    let
        ac =
            axisColor model

        left =
            toFloat margin.left

        right =
            left + plotWidth

        top =
            toFloat margin.top

        bottom =
            top + plotHeight

        dateLabel days =
            let
                ( year, month, day ) =
                    daysToDate (round days)
            in
            String.fromInt day ++ "." ++ String.fromInt month ++ "." ++ String.fromInt year

        xTickEl days =
            g []
                [ line
                    [ SvgAttr.x1 (floatToStr (xPos days))
                    , SvgAttr.y1 (floatToStr top)
                    , SvgAttr.x2 (floatToStr (xPos days))
                    , SvgAttr.y2 (floatToStr bottom)
                    , SvgAttr.stroke (gridColor model)
                    , attribute "stroke-width" "1"
                    , attribute "opacity" "0.6"
                    ]
                    []
                , Svg.text_
                    [ SvgAttr.x (floatToStr (xPos days))
                    , SvgAttr.y (floatToStr (bottom + 18.0))
                    , SvgAttr.textAnchor "middle"
                    , SvgAttr.fill ac
                    , attribute "data-testid" "varroa-axis-x-tick"
                    ]
                    [ Svg.text (dateLabel days) ]
                ]

        yTickEl value =
            g []
                [ line
                    [ SvgAttr.x1 (floatToStr left)
                    , SvgAttr.y1 (floatToStr (yPos value))
                    , SvgAttr.x2 (floatToStr right)
                    , SvgAttr.y2 (floatToStr (yPos value))
                    , SvgAttr.stroke (gridColor model)
                    , attribute "stroke-width" "1"
                    , attribute "opacity" "0.6"
                    ]
                    []
                , Svg.text_
                    [ SvgAttr.x (floatToStr (left - 8.0))
                    , SvgAttr.y (floatToStr (yPos value + 4.0))
                    , SvgAttr.textAnchor "end"
                    , SvgAttr.fill ac
                    , attribute "data-testid" "varroa-axis-y-tick"
                    ]
                    [ Svg.text (formatNumber model.isEnglish value) ]
                ]
    in
    g []
        (List.map yTickEl yTicks
            ++ List.map xTickEl xTicks
            ++ [ line
                    [ SvgAttr.x1 (floatToStr left)
                    , SvgAttr.y1 (floatToStr bottom)
                    , SvgAttr.x2 (floatToStr right)
                    , SvgAttr.y2 (floatToStr bottom)
                    , SvgAttr.stroke ac
                    , attribute "stroke-width" "1.5"
                    ]
                    []
               , line
                    [ SvgAttr.x1 (floatToStr left)
                    , SvgAttr.y1 (floatToStr top)
                    , SvgAttr.x2 (floatToStr right)
                    , SvgAttr.y2 (floatToStr top)
                    , SvgAttr.stroke ac
                    , attribute "stroke-width" "1"
                    ]
                    []
               , line
                    [ SvgAttr.x1 (floatToStr left)
                    , SvgAttr.y1 (floatToStr top)
                    , SvgAttr.x2 (floatToStr left)
                    , SvgAttr.y2 (floatToStr bottom)
                    , SvgAttr.stroke ac
                    , attribute "stroke-width" "1"
                    ]
                    []
               , Svg.text_
                    [ SvgAttr.x (floatToStr ((left + right) / 2.0))
                    , SvgAttr.y (floatToStr (bottom + 42.0))
                    , SvgAttr.textAnchor "middle"
                    , SvgAttr.fill ac
                    , SvgAttr.fontWeight "600"
                    , attribute "data-testid" "varroa-axis-x-title"
                    ]
                    [ Svg.text (model.localize "Dzień pomiaru") ]
               , Svg.text_
                    [ SvgAttr.x (floatToStr (left - 48.0))
                    , SvgAttr.y (floatToStr ((top + bottom) / 2.0))
                    , SvgAttr.transform ("rotate(-90 " ++ floatToStr (left - 48.0) ++ " " ++ floatToStr ((top + bottom) / 2.0) ++ ")")
                    , SvgAttr.textAnchor "middle"
                    , SvgAttr.fill ac
                    , SvgAttr.fontWeight "600"
                    , attribute "data-testid" "varroa-axis-y-title"
                    ]
                    [ Svg.text (model.localize "Liczba roztoczy" ++ " (" ++ model.unit ++ ")") ]
               ]
        )


thresholdSafeLineColor : ChartModel msg -> String
thresholdSafeLineColor model =
    if model.darkMode then
        "#4ade80"

    else
        "#16a34a"


thresholdAlarmLineColor : ChartModel msg -> String
thresholdAlarmLineColor model =
    if model.darkMode then
        "#f87171"

    else
        "#dc2626"


thresholdZoneColor : ChartModel msg -> String -> String
thresholdZoneColor model zone =
    case ( model.darkMode, zone ) of
        ( False, "safe" ) ->
            "#bbf7d0"

        ( False, "warning" ) ->
            "#fde68a"

        ( False, _ ) ->
            "#fecaca"

        ( True, "safe" ) ->
            "#14532d"

        ( True, "warning" ) ->
            "#78350f"

        ( True, _ ) ->
            "#7f1d1d"


curveToPixels : (Float -> Float) -> (Float -> Float) -> List ( Int, Float ) -> List { x : Float, y : Float }
curveToPixels xPos yPos curve =
    List.map (\( day, value ) -> { x = xPos (toFloat day), y = yPos value }) curve


thresholdZonesEl : ChartModel msg -> { top : Int, right : Int, bottom : Int, left : Int } -> Float -> Float -> (Float -> Float) -> (Float -> Float) -> List ( Int, Float ) -> List ( Int, Float ) -> List (Svg msg)
thresholdZonesEl model margin plotWidth plotHeight xPos yPos safeCurve alarmCurve =
    if List.isEmpty safeCurve || List.isEmpty alarmCurve then
        []

    else
        let
            safePx =
                curveToPixels xPos yPos safeCurve

            alarmPx =
                curveToPixels xPos yPos alarmCurve

            top =
                toFloat margin.top

            bottom =
                top + plotHeight

            left =
                toFloat margin.left

            right =
                left + plotWidth

            firstX =
                Maybe.withDefault left (List.head (List.map .x safePx))

            lastX =
                Maybe.withDefault right (List.head (List.reverse (List.map .x safePx)))

            sameCurve =
                List.all identity (List.map2 (\s a -> s == a) safeCurve alarmCurve)

            zoneEl testId zone points =
                path
                    [ attribute "d" (pathData identity points ++ " Z")
                    , SvgAttr.fill (thresholdZoneColor model zone)
                    , attribute "fill-opacity" "0.35"
                    , SvgAttr.stroke "none"
                    , attribute "data-testid" testId
                    , attribute "aria-hidden" "true"
                    ]
                    []

            safeZone =
                zoneEl "varroa-threshold-zone-safe" "safe" (safePx ++ [ { x = lastX, y = bottom }, { x = firstX, y = bottom } ])

            dangerZone =
                zoneEl "varroa-threshold-zone-danger" "danger" (alarmPx ++ [ { x = lastX, y = top }, { x = firstX, y = top } ])

            warningZone =
                if sameCurve then
                    g [] []

                else
                    zoneEl "varroa-threshold-zone-warning" "warning" (safePx ++ List.reverse alarmPx)
        in
        [ safeZone, warningZone, dangerZone ]


thresholdLinesEl : ChartModel msg -> (Float -> Float) -> (Float -> Float) -> List ( Int, Float ) -> List ( Int, Float ) -> List (Svg msg)
thresholdLinesEl model xPos yPos safeCurve alarmCurve =
    let
        lineEl testId color curve =
            path
                [ attribute "d" (pathData identity (curveToPixels xPos yPos curve))
                , SvgAttr.stroke color
                , SvgAttr.fill "none"
                , attribute "stroke-width" "2"
                , attribute "data-testid" testId
                , attribute "aria-hidden" "true"
                ]
                []
    in
    if List.isEmpty safeCurve then
        []

    else
        [ lineEl "varroa-threshold-safe-line" (thresholdSafeLineColor model) safeCurve
        , lineEl "varroa-threshold-alarm-line" (thresholdAlarmLineColor model) alarmCurve
        ]


treatmentColor : ChartModel msg -> String
treatmentColor model =
    if model.darkMode then
        "#c4b5fd"

    else
        "#7c3aed"


treatmentRangeColor : ChartModel msg -> String
treatmentRangeColor model =
    if model.darkMode then
        "#4c1d95"

    else
        "#ddd6fe"


treatmentRangeOpacity : ChartModel msg -> String
treatmentRangeOpacity model =
    if model.darkMode then
        "0.45"

    else
        "0.65"


clampDay : ( Float, Float ) -> Float -> Float
clampDay ( mn, mx ) day =
    Basics.max mn (Basics.min mx day)


treatmentRangesEl : ChartModel msg -> List TreatmentMarker -> Maybe ( Float, Float ) -> (Float -> Float) -> { top : Int, right : Int, bottom : Int, left : Int } -> Float -> List (Svg msg)
treatmentRangesEl model markers xRange xPos margin plotHeight =
    let
        top =
            toFloat margin.top

        bottom =
            top + plotHeight

        rangeEl marker =
            case xRange of
                Just bounds ->
                    let
                        startX =
                            xPos (clampDay bounds marker.startDay)

                        endX =
                            xPos (clampDay bounds marker.endDay)

                        left =
                            Basics.min startX endX

                        width =
                            Basics.max 1 (abs (endX - startX))

                        titleText =
                            marker.hiveName ++ ": " ++ marker.label ++ " (" ++ marker.dateFrom ++ " – " ++ marker.dateTo ++ ")"
                    in
                    Just
                        (g
                            [ attribute "data-testid" "varroa-treatment-range-group"
                            , attribute "data-hive-id" marker.hiveId
                            , attribute "data-start" marker.dateFrom
                            , attribute "data-end" marker.dateTo
                            ]
                            [ Svg.title [] [ Svg.text titleText ]
                            , rect
                                [ SvgAttr.x (floatToStr left)
                                , SvgAttr.y (floatToStr top)
                                , SvgAttr.width (floatToStr width)
                                , SvgAttr.height (floatToStr plotHeight)
                                , SvgAttr.fill (treatmentRangeColor model)
                                , attribute "fill-opacity" (treatmentRangeOpacity model)
                                , attribute "stroke" (treatmentColor model)
                                , attribute "stroke-width" "1"
                                , attribute "stroke-dasharray" "4,3"
                                , attribute "data-testid" "varroa-treatment-range"
                                , attribute "data-hive-id" marker.hiveId
                                , attribute "data-start" marker.dateFrom
                                , attribute "data-end" marker.dateTo
                                ]
                                []
                            ]
                        )

                Nothing ->
                    Nothing
    in
    markers
        |> List.filter .isRange
        |> List.filterMap rangeEl


treatmentMarkersEl : ChartModel msg -> List TreatmentMarker -> (Float -> Float) -> { top : Int, right : Int, bottom : Int, left : Int } -> Float -> List (Svg msg)
treatmentMarkersEl model markers xPos margin plotHeight =
    let
        top =
            toFloat margin.top

        bottom =
            top + plotHeight

        markerEl marker =
            let
                x =
                    xPos marker.startDay

                titleText =
                    marker.hiveName ++ ": " ++ marker.label ++ " – " ++ marker.dateFrom
            in
            g
                [ attribute "data-testid" "varroa-treatment-marker-group"
                , attribute "data-hive-id" marker.hiveId
                , attribute "data-date" marker.dateFrom
                ]
                [ Svg.title [] [ Svg.text titleText ]
                , line
                    [ SvgAttr.x1 (floatToStr x)
                    , SvgAttr.y1 (floatToStr top)
                    , SvgAttr.x2 (floatToStr x)
                    , SvgAttr.y2 (floatToStr bottom)
                    , SvgAttr.stroke (treatmentColor model)
                    , attribute "stroke-width" "2"
                    , attribute "stroke-dasharray" "5,3"
                    , attribute "data-testid" "varroa-treatment-marker"
                    , attribute "data-hive-id" marker.hiveId
                    , attribute "data-date" marker.dateFrom
                    ]
                    []
                , circle
                    [ SvgAttr.cx (floatToStr x)
                    , SvgAttr.cy (floatToStr (top + 8.0))
                    , SvgAttr.r "4"
                    , SvgAttr.fill (treatmentColor model)
                    ]
                    []
                ]
    in
    markers
        |> List.filter (\marker -> not marker.isRange)
        |> List.map markerEl


trendPath : HiveSeries -> { curve : List Pt, doublingWeeks : Maybe Float } -> (Float -> Float) -> (Float -> Float) -> Svg msg
trendPath series trend xPos yPos =
    path
        [ attribute "d" (pathData (\pt -> { x = xPos pt.x, y = yPos pt.result }) trend.curve)
        , SvgAttr.stroke series.color
        , attribute "stroke-width" "2.5"
        , SvgAttr.fill "none"
        , attribute "stroke-dasharray" "6,4"
        , attribute "data-testid" "varroa-trend-line"
        , attribute "data-hive-id" series.hiveId
        ]
        []


pointsEl : HiveSeries -> (Float -> Float) -> (Float -> Float) -> ChartModel msg -> Svg msg
pointsEl series xPos yPos model =
    let
        pointEl pt =
            let
                cx =
                    xPos pt.x

                cy =
                    yPos pt.result

                testId =
                    "varroa-point-" ++ pt.method
            in
            circle
                [ SvgAttr.cx (floatToStr cx)
                , SvgAttr.cy (floatToStr cy)
                , SvgAttr.r "4"
                , SvgAttr.fill series.color
                , SvgAttr.stroke (strokeColor model)
                , attribute "stroke-width" "1.5"
                , attribute "data-testid" testId
                , attribute "data-method" pt.method
                ]
                []
    in
    g [] (List.map pointEl series.points)


lineLegendEl : List HiveSeries -> List TreatmentMarker -> ChartModel msg -> Html msg
lineLegendEl series treatments model =
    let
        hasPoints =
            List.any (\s -> not (List.isEmpty s.points)) series

        hasTrend =
            List.any (\s -> s.trend /= Nothing) series

        hasOneDayTreatment =
            List.any (\marker -> not marker.isRange) treatments

        hasRangeTreatment =
            List.any .isRange treatments

        showThresholdLegend =
            hasPoints

        showReference =
            List.any
                (\s ->
                    model.selectedHiveId == Just s.hiveId
                        && List.any (\p -> p.result > 0) s.points
                )
                series

        item : String -> Html msg -> String -> Html msg
        item testId sample labelText =
            div
                [ style "display" "flex"
                , style "align-items" "center"
                , style "gap" "8px"
                , attribute "data-testid" testId
                ]
                [ sample
                , div [ style "font-size" "13px", style "color" (axisColor model) ] [ text labelText ]
                ]

        whenItem : Bool -> Html msg -> List (Html msg)
        whenItem condition el =
            if condition then
                [ el ]

            else
                []
    in
    if hasPoints || hasTrend || showReference || hasOneDayTreatment || hasRangeTreatment then
        div
            [ style "display" "flex"
            , style "flex-direction" "column"
            , style "gap" "6px"
            , style "margin-top" "12px"
            , attribute "data-testid" "varroa-line-legend"
            ]
            ([ div [ style "font-size" "13px", style "font-weight" "600", style "color" (axisColor model) ] [ text (model.localize "Legenda") ] ]
                ++ whenItem hasPoints
                    (item "varroa-legend-measurement"
                        (legendPointSample "#6b7280")
                        (model.localize "Pojedynczy pomiar warrozy (kolor = ul)")
                    )
                ++ whenItem hasTrend
                    (item "varroa-legend-trend"
                        (legendLineSample "#6b7280" "6,4")
                        (model.localize "Trend wykładniczy ula (linia przerywana w kolorze ula)")
                    )
                ++ whenItem showReference
                    (item "varroa-legend-reference-3w"
                        (legendLineSample "#10b981" "4,4")
                        (model.localize "Oczekiwane podwojenie populacji co 3 tygodnie")
                    )
                ++ whenItem showReference
                    (item "varroa-legend-reference-4w"
                        (legendLineSample "#f59e0b" "4,4")
                        (model.localize "Oczekiwane podwojenie populacji co 4 tygodnie")
                    )
                ++ whenItem showThresholdLegend
                    (item "varroa-legend-threshold-safe"
                        (legendLineSample (thresholdSafeLineColor model) "")
                        (model.localize "Bezpieczny próg porażenia" ++ " (" ++ model.unit ++ ")")
                    )
                ++ whenItem showThresholdLegend
                    (item "varroa-legend-threshold-alarm"
                        (legendLineSample (thresholdAlarmLineColor model) "")
                        (model.localize "Próg alarmowy" ++ " (" ++ model.unit ++ ")")
                    )
                ++ whenItem showThresholdLegend
                    (item "varroa-legend-zone-safe"
                        (legendZoneSample (thresholdZoneColor model "safe"))
                        (model.localize "Strefa bezpieczna")
                    )
                ++ whenItem showThresholdLegend
                    (item "varroa-legend-zone-warning"
                        (legendZoneSample (thresholdZoneColor model "warning"))
                        (model.localize "Strefa ostrzegawcza")
                    )
                ++ whenItem showThresholdLegend
                    (item "varroa-legend-zone-danger"
                        (legendZoneSample (thresholdZoneColor model "danger"))
                        (model.localize "Strefa ryzyka")
                    )
                ++ whenItem hasOneDayTreatment
                    (item "varroa-legend-treatment-marker"
                        (legendTreatmentMarkerSample model)
                        (model.localize "Zabieg leczenia warrozy (jednodniowy)")
                    )
                ++ whenItem hasRangeTreatment
                    (item "varroa-legend-treatment-range"
                        (legendTreatmentRangeSample model)
                        (model.localize "Zabieg leczenia warrozy (okres od–do)")
                    )
            )

          else
            text ""


legendLineSample : String -> String -> Html msg
legendLineSample color dashArray =
    let
        dashAttrs =
            if dashArray == "" then
                []

            else
                [ attribute "stroke-dasharray" dashArray ]
    in
    Svg.svg
        [ SvgAttr.viewBox "0 0 36 12"
        , SvgAttr.width "36"
        , SvgAttr.height "12"
        , attribute "aria-hidden" "true"
        , attribute "data-testid" "varroa-legend-line-sample"
        ]
        [ Svg.line
            ([ SvgAttr.x1 "2"
             , SvgAttr.y1 "6"
             , SvgAttr.x2 "34"
             , SvgAttr.y2 "6"
             , SvgAttr.stroke color
             , attribute "stroke-width" "2.5"
             ]
                ++ dashAttrs
            )
            []
        ]


legendZoneSample : String -> Html msg
legendZoneSample color =
    div
        [ attribute "aria-hidden" "true"
        , attribute "data-testid" "varroa-legend-zone-sample"
        , style "width" "36px"
        , style "height" "12px"
        , style "background" color
        , style "border" "1px solid #9ca3af"
        , style "box-sizing" "border-box"
        , style "flex-shrink" "0"
        ]
        []


legendPointSample : String -> Html msg
legendPointSample color =
    Svg.svg
        [ SvgAttr.viewBox "0 0 36 12"
        , SvgAttr.width "36"
        , SvgAttr.height "12"
        , attribute "aria-hidden" "true"
        , attribute "data-testid" "varroa-legend-point-sample"
        ]
        [ Svg.line
            [ SvgAttr.x1 "2"
            , SvgAttr.y1 "6"
            , SvgAttr.x2 "34"
            , SvgAttr.y2 "6"
            , SvgAttr.stroke color
            , attribute "stroke-width" "2.5"
            ]
            []
        , Svg.circle
            [ SvgAttr.cx "18"
            , SvgAttr.cy "6"
            , SvgAttr.r "4"
            , SvgAttr.fill color
            ]
            []
        ]


legendTreatmentMarkerSample : ChartModel msg -> Html msg
legendTreatmentMarkerSample model =
    Svg.svg
        [ SvgAttr.viewBox "0 0 36 12"
        , SvgAttr.width "36"
        , SvgAttr.height "12"
        , attribute "aria-hidden" "true"
        , attribute "data-testid" "varroa-legend-treatment-marker-sample"
        ]
        [ Svg.line
            [ SvgAttr.x1 "18"
            , SvgAttr.y1 "1"
            , SvgAttr.x2 "18"
            , SvgAttr.y2 "11"
            , SvgAttr.stroke (treatmentColor model)
            , attribute "stroke-width" "2"
            , attribute "stroke-dasharray" "3,2"
            ]
            []
        ]


legendTreatmentRangeSample : ChartModel msg -> Html msg
legendTreatmentRangeSample model =
    div
        [ attribute "aria-hidden" "true"
        , attribute "data-testid" "varroa-legend-treatment-range-sample"
        , style "width" "36px"
        , style "height" "12px"
        , style "background" (treatmentRangeColor model)
        , style "border" ("1px dashed " ++ treatmentColor model)
        , style "box-sizing" "border-box"
        , style "flex-shrink" "0"
        ]
        []


methodSelectorEl : ChartModel msg -> Html msg
methodSelectorEl model =
    let
        optionButton methodValue testId label =
            let
                active =
                    model.method == methodValue
            in
            button
                [ type_ "button"
                , attribute "data-testid" testId
                , attribute "aria-pressed" (if active then "true" else "false")
                , onClick (model.onSelectMethod methodValue)
                , class (if active then "settings-primary-action" else "ui-btn ui-btn-neutral ui-btn-sm")
                , style "padding" "4px 10px"
                , style "font-size" "13px"
                , style "color" (if active then "#ffffff" else axisColor model)
                , style "border-color" (if active then "#2563eb" else "transparent")
                ]
                [ text label ]
    in
    div [ attribute "data-testid" "varroa-method-selector", style "display" "flex", style "flex-wrap" "wrap", style "gap" "10px", style "margin-top" "12px" ]
        [ optionButton "osyp" "varroa-method-option-osyp" (model.localize "Naturalny osyp (szt./dzień)")
        , optionButton "na100pszczol" "varroa-method-option-na100pszczol" (model.localize "Test pudrowy (roztocze na 100 pszczół)")
        ]


legendEl : List HiveSeries -> ChartModel msg -> Html msg
legendEl series model =
    div [ style "display" "flex", style "flex-wrap" "wrap", style "gap" "10px", style "margin-top" "12px" ]
        (button
            [ type_ "button"
            , attribute "data-testid" "varroa-legend-all"
            , attribute "aria-pressed" (if model.selectedHiveId == Nothing then "true" else "false")
            , onClick (model.onSelectHive Nothing)
            , class (if model.selectedHiveId == Nothing then "settings-primary-action" else "ui-btn ui-btn-neutral ui-btn-sm")
            , style "padding" "4px 10px"
            , style "font-size" "13px"
            , style "color" (if model.selectedHiveId == Nothing then "#ffffff" else axisColor model)
            , style "border-color" (if model.selectedHiveId == Nothing then "#2563eb" else "transparent")
            ]
            [ text (model.localize "Wszystkie") ]
            ::
                List.map
                    (\s ->
                        let
                            active =
                                model.selectedHiveId == Just s.hiveId

                            hasData =
                                not (List.isEmpty s.points)
                        in
                        button
                            [ type_ "button"
                            , attribute "data-testid" "varroa-legend-hive"
                            , attribute "data-hive-id" s.hiveId
                            , attribute "aria-pressed" (if active then "true" else "false")
                            , attribute "aria-disabled" (if hasData then "false" else "true")
                            , disabled (not hasData)
                            , onClick (model.onSelectHive (if active then Nothing else Just s.hiveId))
                            , class (if active then "settings-primary-action" else "ui-btn ui-btn-neutral ui-btn-sm")
                            , style "padding" "4px 10px"
                            , style "font-size" "13px"
                            , style "opacity" (if hasData then "1" else "0.45")
                            , style "color" (if active then "#ffffff" else axisColor model)
                            , style "border-color" s.color
                            ]
                            [ div [ style "display" "flex", style "align-items" "center", style "gap" "6px" ]
                                [ legendPointSample s.color
                                , text s.hiveName
                                ]
                            ]
                    )
                    series
        )


doublingSummary : List HiveSeries -> ChartModel msg -> Html msg
doublingSummary series model =
    let
        withData =
            List.filter (\s -> not (List.isEmpty s.points)) series

        entry s =
            let
                positiveCount =
                    List.length (List.filter (\p -> p.result > 0) s.points)
            in
            if positiveCount >= 2 then
                s.hiveName ++ ": " ++ model.localize "brak dopasowanego trendu"

            else
                s.hiveName ++ ": " ++ model.localize "za mało dodatnich pomiarów do trendu"

        entriesForSeries s =
            case s.trend of
                Nothing ->
                    [ entry s ]

                Just trend ->
                    [ case trend.doublingWeeks of
                        Just weeks ->
                            s.hiveName ++ ": " ++ model.localize "podwojenie co " ++ formatNumber model.isEnglish weeks ++ model.localize " tyg."

                        Nothing ->
                            s.hiveName ++ ": " ++ model.localize "trend nie rośnie – brak czasu podwojenia"
                    ]

        content =
            if List.isEmpty withData then
                [ text (model.localize "Brak pomiarów do wyliczenia trendu.") ]

            else
                List.concatMap (\s -> List.map (\line -> div [] [ text line ]) (entriesForSeries s)) withData
    in
    div
        [ style "margin-top" "8px"
        , style "font-size" "13px"
        , style "color" (axisColor model)
        , style "display" "flex"
        , style "flex-direction" "column"
        , style "gap" "2px"
        , attribute "data-testid" "varroa-doubling-summary"
        ]
        content


referenceBandEl : List HiveSeries -> (Float -> Float) -> (Float -> Float) -> ChartModel msg -> Svg msg
referenceBandEl series xPos yPos model =
    case model.selectedHiveId of
        Just selectedId ->
            case List.filter (\s -> s.hiveId == selectedId) series of
                s :: _ ->
                    case List.filter (\p -> p.result > 0) s.points of
                        firstPositive :: _ ->
                            let
                                bandPoints weeks =
                                    List.map
                                        (\d ->
                                            { x = xPos (firstPositive.x + toFloat d)
                                            , y = yPos (firstPositive.result * (Basics.e ^ (Basics.logBase Basics.e 2 * toFloat d / weeks)))
                                            }
                                        )
                                        [ 0, 7, 14, 21, 28, 35, 42 ]
                            in
                            g []
                                [ path
                                    [ attribute "d" (pathData identity (bandPoints 21.0))
                                    , SvgAttr.stroke "#10b981"
                                    , attribute "stroke-width" "1.5"
                                    , SvgAttr.fill "none"
                                    , attribute "stroke-dasharray" "4,4"
                                    ]
                                    []
                                , path
                                    [ attribute "d" (pathData identity (bandPoints 28.0))
                                    , SvgAttr.stroke "#f59e0b"
                                    , attribute "stroke-width" "1.5"
                                    , SvgAttr.fill "none"
                                    , attribute "stroke-dasharray" "4,4"
                                    ]
                                    []
                                ]

                        _ ->
                            g [] []

                _ ->
                    g [] []

        Nothing ->
            g [] []


pathData : (a -> { x : Float, y : Float }) -> List a -> String
pathData toPoint pts =
    List.foldl
        (\pt acc ->
            let
                point =
                    toPoint pt
            in
            acc
                ++ " "
                ++ (if acc == "" then "M" else "L")
                ++ " "
                ++ floatToStr point.x
                ++ ","
                ++ floatToStr point.y
        )
        ""
        pts


hiddenDataTable : ChartModel msg -> List HiveSeries -> Html msg
hiddenDataTable model series =
    let
        hiddenStyle =
            [ style "position" "absolute"
            , style "width" "1px"
            , style "height" "1px"
            , style "padding" "0"
            , style "margin" "-1px"
            , style "overflow" "hidden"
            , style "clip" "rect(0, 0, 0, 0)"
            , style "white-space" "nowrap"
            , style "border" "0"
            ]

        rows =
            List.concatMap
                (\s ->
                    List.map
                        (\p ->
                            Html.tr []
                                [ Html.td [] [ text s.hiveName ]
                                , Html.td [] [ text p.date ]
                                , Html.td [] [ text (formatNumber model.isEnglish p.result ++ " " ++ model.unit) ]
                                ]
                        )
                        s.points
                )
                series
    in
    Html.div (attribute "data-testid" "varroa-data-table-wrapper" :: hiddenStyle)
        [ Html.table [ attribute "data-testid" "varroa-data-table" ]
            [ Html.caption [] [ text (model.localize "Dane wykresu warrozy") ]
            , Html.thead []
                [ Html.tr []
                    [ Html.th [] [ text (model.localize "Ul") ]
                    , Html.th [] [ text (model.localize "Data") ]
                    , Html.th [] [ text (model.localize "Liczba roztoczy") ]
                    ]
                ]
            , Html.tbody [] rows
            ]
        ]


buildSeries : ChartModel msg -> List HiveSeries
buildSeries model =
    let
        hiveColorMap =
            List.indexedMap
                (\i entry ->
                    ( entry.id, safeIndex "#9ca3af" i palette )
                )
                model.hives

        colorFor hiveId =
            case List.filter (\( id, _ ) -> id == hiveId) hiveColorMap of
                ( _, c ) :: _ ->
                    c

                _ ->
                    "#9ca3af"

        isSelected hiveId =
            case model.selectedHiveId of
                Just sid ->
                    sid == hiveId

                Nothing ->
                    True

        filteredMeasurements =
            List.map
                (\entry ->
                    { entry | measurements = List.filter (\_ -> isSelected entry.hiveId || model.selectedHiveId == Nothing) entry.measurements }
                )
                model.measurements
    in
    List.map
        (\entry ->
            let
                pts =
                    List.map
                        (\me ->
                            case parseDate me.date of
                                Just ( yr, mo, dy ) ->
                                    Just { x = toFloat (dateToDays yr mo dy), y = 0, date = me.date, result = me.result, hiveId = entry.hiveId, method = pointMethod me.method }

                                Nothing ->
                                    Nothing
                        )
                        entry.measurements

                validPts =
                    List.filterMap identity pts
                        |> List.filter (\p -> dateInRange model.dateFrom model.dateTo p.date)

                positivePts =
                    List.filter (\p -> p.result > 0) validPts

                trend =
                    if List.length positivePts >= 2 then
                        Just { curve = calcTrendCurve positivePts, doublingWeeks = calcDoublingWeeks positivePts }

                    else
                        Nothing
            in
            { hiveId = entry.hiveId
            , hiveName = entry.hiveName
            , color = colorFor entry.hiveId
            , points = validPts
            , trend = trend
            }
        )
        filteredMeasurements


calcTrendCurve : List Pt -> List Pt
calcTrendCurve pts =
    let
        n =
            toFloat (List.length pts)

        sumX =
            List.sum (List.map .x pts)

        sumY =
            List.sum (List.map (\p -> safeLog p.result) pts)

        sumXY =
            List.sum (List.map2 (\p x -> p.x * safeLog x.result) pts pts)

        sumX2 =
            List.sum (List.map (\p -> p.x * p.x) pts)

        denom =
            n * sumX2 - sumX * sumX
    in
    if denom == 0 then
        []

    else
        let
            b =
                (n * sumXY - sumX * sumY) / denom

            a =
                (sumY - b * sumX) / n

            minX =
                Maybe.withDefault 0 (List.minimum (List.map .x pts))

            maxX =
                Maybe.withDefault 0 (List.maximum (List.map .x pts))

            step =
                (maxX - minX) / 10
        in
        List.map
            (\i ->
                let
                    x =
                        minX + toFloat i * step

                    y =
                        Basics.e ^ (a + b * x)
                in
                { x = x, y = y, date = "", result = y, hiveId = "", method = "osyp" }
            )
            (List.range 0 10)


safeLog : Float -> Float
safeLog x =
    if x <= 0 then
        0

    else
        Basics.logBase Basics.e x


calcDoublingWeeks : List Pt -> Maybe Float
calcDoublingWeeks pts =
    let
        n =
            toFloat (List.length pts)

        sumX =
            List.sum (List.map .x pts)

        sumY =
            List.sum (List.map (\p -> safeLog p.result) pts)

        sumXY =
            List.sum (List.map2 (\p x -> p.x * safeLog x.result) pts pts)

        sumX2 =
            List.sum (List.map (\p -> p.x * p.x) pts)

        denom =
            n * sumX2 - sumX * sumX
    in
    if denom == 0 then
        Nothing

    else
        let
            b =
                (n * sumXY - sumX * sumY) / denom
        in
        if b <= 0 then
            Nothing

        else
            Just (Basics.logBase Basics.e 2 / b / 7.0)


chartDescription : ChartModel msg -> List HiveSeries -> String
chartDescription model series =
    let
        parts =
            List.map
                (\s ->
                    s.hiveName
                        ++ ": "
                        ++ String.fromInt (List.length s.points)
                        ++ " "
                        ++ model.localize "pomiarów"
                )
                series
    in
    model.localize "Wykres warrozy"
        ++ " ("
        ++ model.localize "Liczba roztoczy"
        ++ " "
        ++ model.unit
        ++ "). "
        ++ String.join "; " parts


dedupeFloats : List Float -> List Float
dedupeFloats xs =
    case xs of
        [] ->
            []

        x :: rest ->
            x :: dedupeFloats (List.filter ((/=) x) rest)


formatNumber : Bool -> Float -> String
formatNumber isEnglish value =
    let
        rounded =
            toFloat (round (value * 100)) / 100
    in
    if isEnglish then
        String.fromFloat rounded

    else
        String.replace "." "," (String.fromFloat rounded)


floatToStr : Float -> String
floatToStr =
    String.fromFloat


strokeColor : ChartModel msg -> String
strokeColor model =
    if model.darkMode then
        "#ffffff"

    else
        "#333"


gridColor : ChartModel msg -> String
gridColor model =
    if model.darkMode then
        "#333"

    else
        "#e5e7eb"


axisColor : ChartModel msg -> String
axisColor model =
    if model.darkMode then
        "#9ca3af"

    else
        "#6b7280"


bgColor : ChartModel msg -> String
bgColor model =
    if model.darkMode then
        "#1e1b4b"

    else
        "#fef2f2"


borderColor : ChartModel msg -> String
borderColor model =
    if model.darkMode then
        "#4c1d95"

    else
        "#fecaca"


accentColor : ChartModel msg -> String
accentColor model =
    if model.darkMode then
        "#a78bfa"

    else
        "#2563eb"


safeIndex : a -> Int -> List a -> a
safeIndex fallback n xs =
    case xs of
        x :: rest ->
            if n == 0 then
                x

            else if n < 0 then
                x

            else
                safeIndex fallback (n - 1) rest

        [] ->
            fallback
