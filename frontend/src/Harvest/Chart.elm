module Harvest.Chart exposing (chartView, dateInRange, isInvalidDateRange, selectedSeries, xAxisRange, ChartModel, HiveHarvest, Entry, HarvestMode(..))

import Basics
import Html exposing (Html, button, div, h3, input, label, option, p, select, span, text)
import Html.Attributes exposing (attribute, class, selected, style, type_, value)
import Html.Events exposing (onClick, onInput)
import Svg exposing (Svg, circle, clipPath, defs, g, line, path, rect, svg, text_)
import Svg.Attributes as SvgAttr
import Types.Helpers exposing (dateToDays, daysToDate, parseDate)


type alias Entry =
    { date : String
    , frames : Int
    }


type alias HiveHarvest =
    { hiveId : String
    , hiveName : String
    , entries : List Entry
    }


type HarvestMode
    = HarvestEvents
    | HarvestCumulative


type alias ChartModel msg =
    { apiaryId : String
    , hives : List { id : String, name : String }
    , collections : List HiveHarvest
    , selectedHiveId : Maybe String
    , hiddenHiveIds : List String
    , loading : Bool
    , error : Maybe String
    , darkMode : Bool
    , localize : String -> String
    , isEnglish : Bool
    , dateFrom : String
    , dateTo : String
    , mode : HarvestMode
    , onSelectHive : Maybe String -> msg
    , onToggleHive : String -> msg
    , onRefresh : msg
    , onSetMode : String -> msg
    , onDateFromChange : String -> msg
    , onDateToChange : String -> msg
    , onClearDateRange : msg
    , onWholeSeason : msg
    }


type alias Pt =
    { x : Float
    , y : Float
    , date : String
    , frames : Int
    }


type alias HiveSeries =
    { hiveId : String
    , hiveName : String
    , color : String
    , points : List Pt
    }


palette : List String
palette =
    [ "#f59e0b", "#a855f7", "#0ea5e9", "#22c55e", "#ef4444", "#14b8a6", "#ec4899", "#6366f1" ]


parseDay : String -> Maybe Float
parseDay date =
    case parseDate date of
        Just ( yr, mo, dy ) ->
            Just (toFloat (dateToDays yr mo dy))

        Nothing ->
            Nothing


listLast : List a -> Maybe a
listLast list =
    case list of
        [] ->
            Nothing

        [ x ] ->
            Just x

        _ :: xs ->
            listLast xs


dropWhileFloat : (Float -> Bool) -> List Float -> List Float
dropWhileFloat predicate list =
    case list of
        [] ->
            []

        x :: xs ->
            if predicate x then
                dropWhileFloat predicate xs
            else
                x :: xs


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
        fromDay =
            if dateFrom /= "" then
                parseDay dateFrom

            else
                Nothing

        toDay =
            if dateTo /= "" then
                parseDay dateTo

            else
                Nothing
    in
    case ( ( fromDay, toDay ), ( List.minimum pointDays, List.maximum pointDays ) ) of
        ( ( Just mn, Just mx ), _ ) ->
            Just ( mn, mx )

        ( ( Just mn, Nothing ), ( _, Just mx ) ) ->
            Just ( mn, Basics.max mn mx )

        ( ( Nothing, Just mx ), ( Just mn, _ ) ) ->
            Just ( Basics.min mn mx, mx )

        ( ( Nothing, Nothing ), ( Just mn, Just mx ) ) ->
            Just ( mn, mx )

        _ ->
            Nothing


selectedSeries : ChartModel msg -> List HiveHarvest
selectedSeries model =
    let
        base =
            if List.isEmpty model.collections then
                List.map (\hive -> { hiveId = hive.id, hiveName = hive.name, entries = [] }) model.hives

            else
                model.collections
    in
    case model.selectedHiveId of
        Just sid ->
            List.filter (\entry -> entry.hiveId == sid) base

        Nothing ->
            List.filter (\entry -> not (List.isEmpty entry.entries)) base


buildSeries : ChartModel msg -> List HiveSeries
buildSeries model =
    let
        indexed =
            List.indexedMap (\i entry -> ( i, entry )) (selectedSeries model)

        point frames date =
            case parseDay date of
                Just day ->
                    Just { x = day, y = toFloat frames, date = date, frames = frames }

                Nothing ->
                    Nothing
    in
    List.filterMap
        (\( i, entry ) ->
            let
                validEntries =
                    entry.entries
                        |> List.filter (\e -> dateInRange model.dateFrom model.dateTo e.date)
                        |> List.sortBy .date
            in
            if List.isEmpty validEntries then
                Nothing

            else
                Just
                    { hiveId = entry.hiveId
                    , hiveName = entry.hiveName
                    , color =
                        List.head (List.drop (modBy (List.length palette) i) palette)
                            |> Maybe.withDefault "#f59e0b"
                    , points =
                        List.filterMap (\e -> point e.frames e.date) validEntries
                    }
        )
        indexed


buildCumulativeSeries : ChartModel msg -> List HiveSeries
buildCumulativeSeries model =
    let
        indexed =
            List.indexedMap (\i entry -> ( i, entry )) (selectedSeries model)

        point frames date =
            case parseDay date of
                Just day ->
                    Just { x = day, y = toFloat frames, date = date, frames = frames }

                Nothing ->
                    Nothing

        seasonStartDay =
            model.dateFrom
                |> parseDay
                |> Maybe.withDefault 0
    in
    List.filterMap
        (\( i, entry ) ->
            let
                validEntries =
                    entry.entries
                        |> List.filter (\e -> dateInRange model.dateFrom model.dateTo e.date)
                        |> List.sortBy .date

                cumulativePoints =
                    List.foldl
                        (\e acc ->
                            let
                                day =
                                    parseDay e.date |> Maybe.withDefault seasonStartDay
                                runningTotal =
                                    (acc |> List.head |> Maybe.map .frames |> Maybe.withDefault 0) + e.frames
                            in
                            { x = day, y = toFloat runningTotal, date = e.date, frames = runningTotal } :: acc
                        )
                        []
                        validEntries
                        |> List.reverse
            in
            if List.isEmpty validEntries then
                Nothing

            else
                Just
                    { hiveId = entry.hiveId
                    , hiveName = entry.hiveName
                    , color =
                        List.head (List.drop (modBy (List.length palette) i) palette)
                            |> Maybe.withDefault "#f59e0b"
                    , points = cumulativePoints
                    }
        )
        indexed


chartView : ChartModel msg -> Html msg
chartView model =
    if model.loading then
        div
            [ style "display" "flex"
            , style "justify-content" "center"
            , style "padding" "40px"
            , style "color" (axisColor model)
            , attribute "data-testid" "harvest-chart-loading"
            ]
            [ text (model.localize "Ładowanie statystyk zbiorów…") ]

    else
        div []
            [ controlsView model
            , case model.error of
                Just err ->
                    div
                        [ style "padding" "12px"
                        , style "color" "#dc2626"
                        , style "background" (bgColor model)
                        , style "border" "1px solid #fca5a5"
                        , style "border-radius" "6px"
                        , style "margin-bottom" "12px"
                        , attribute "data-testid" "harvest-chart-error"
                        , attribute "role" "alert"
                        ]
                        [ text err
                        , div [ style "margin-top" "8px" ]
                            [ button
                                [ type_ "button"
                                , class "ui-btn ui-btn-secondary ui-btn-sm"
                                , style "min-height" "44px"
                                , onClick model.onRefresh
                                , attribute "data-testid" "harvest-chart-refresh"
                                ]
                                [ text (model.localize "Ponów") ]
                            ]
                        ]

                Nothing ->
                    let
                        series =
                            case model.mode of
                                HarvestEvents ->
                                    buildSeries model

                                HarvestCumulative ->
                                    buildCumulativeSeries model

                        visibleSeries =
                            List.filter (\s -> not (List.member s.hiveId model.hiddenHiveIds)) series

                        allPoints =
                            List.concatMap .points visibleSeries

                        hasData =
                            not (List.isEmpty allPoints)
                    in
                    if hasData then
                        chartSvgView model visibleSeries allPoints

                    else
                        emptyStateView model
            , legendView model
            ]


chartSvgView : ChartModel msg -> List HiveSeries -> List Pt -> Html msg
chartSvgView model series allPoints =
    let
        chartWidth =
            700

        chartHeight =
            320

        margin =
            { top = 24, right = 20, bottom = 56, left = 64 }

        plotWidth =
            toFloat chartWidth - toFloat margin.left - toFloat margin.right

        plotHeight =
            toFloat chartHeight - toFloat margin.top - toFloat margin.bottom

        xRange =
            xAxisRange model.dateFrom model.dateTo (List.map .x allPoints)

        yMax =
            Basics.max 1 (Maybe.withDefault 0 (List.maximum (List.map (\p -> toFloat p.frames) allPoints)) * 1.05)

        xPos dateDays =
            case xRange of
                Just ( mn, mx ) ->
                    if mn == mx then
                        toFloat margin.left + plotWidth / 2

                    else
                        toFloat margin.left + ((dateDays - mn) / (mx - mn)) * plotWidth

                Nothing ->
                    toFloat margin.left + plotWidth / 2

        yPos frames =
            toFloat margin.top + plotHeight - ((frames / yMax) * plotHeight)

        xTicks =
            case xRange of
                Just ( mn, mx ) ->
                    if mn == mx then
                        [ mn ]

                    else
                        List.range 0 4
                            |> List.map (\i -> mn + toFloat i * (mx - mn) / 4.0)
                            |> dedupeFloats

                Nothing ->
                    []

        yTicks =
            List.map (\i -> toFloat i * yMax / 4.0) (List.range 0 4)

        labelStep =
            Basics.max 1 (ceiling (toFloat (List.length xTicks) / 5.0))

        chartSvg =
            svg
                [ SvgAttr.viewBox ("0 0 " ++ String.fromInt chartWidth ++ " " ++ String.fromInt chartHeight)
                , SvgAttr.preserveAspectRatio "xMidYMid meet"
                , style "display" "block"
                , style "width" "100%"
                , style "height" "auto"
                , style "font-family" "system-ui, -apple-system, sans-serif"
                , style "font-size" "12px"
                ]
                [ defs []
                    [ clipPath [ SvgAttr.id "harvest-clip" ]
                        [ rect
                            [ SvgAttr.x (String.fromInt margin.left)
                            , SvgAttr.y (String.fromInt margin.top)
                            , SvgAttr.width (floatToStr plotWidth)
                            , SvgAttr.height (floatToStr plotHeight)
                            ]
                            []
                        ]
                    ]
                , g []
                    (axesElSvg model margin plotWidth plotHeight xTicks yTicks xPos yPos labelStep
                        ++ [ g [ attribute "clip-path" "url(#harvest-clip)" ]
                            (case model.mode of
                                HarvestEvents ->
                                    List.concatMap (barSeriesEl chartWidth margin plotHeight yMax xPos yPos) series

                                HarvestCumulative ->
                                    List.concatMap (lineSeriesEl chartWidth margin plotHeight yMax xPos yPos) series
                            )
                        ]
                    )
                ]
    in
    div
        [ style "width" "100%"
        , style "overflow" "hidden"
        , attribute "data-testid" "harvest-chart-svg"
        , attribute "role" "img"
        , attribute "aria-label" (chartDescription model series)
        ]
        [ chartSvg ]


barSeriesEl : Int -> { top : Int, right : Int, bottom : Int, left : Int } -> Float -> Float -> (Float -> Float) -> (Float -> Float) -> HiveSeries -> List (Svg msg)
barSeriesEl chartWidth margin plotHeight yMax xPos yPos series =
    let
        barWidth =
            8.0

        pointElements =
            List.map
                (\pt ->
                    rect
                        [ SvgAttr.x (floatToStr (xPos pt.x - barWidth / 2))
                        , SvgAttr.y (floatToStr (yPos (toFloat pt.frames)))
                        , SvgAttr.width (floatToStr barWidth)
                        , SvgAttr.height (floatToStr (plotHeight - (yPos (toFloat pt.frames) - toFloat margin.top)))
                        , SvgAttr.fill series.color
                        , SvgAttr.stroke "none"
                        , attribute "data-date" pt.date
                        , attribute "data-hive" series.hiveName
                        , attribute "data-frames" (String.fromInt pt.frames)
                        ]
                        []
                )
                series.points
    in
    pointElements


lineSeriesEl : Int -> { top : Int, right : Int, bottom : Int, left : Int } -> Float -> Float -> (Float -> Float) -> (Float -> Float) -> HiveSeries -> List (Svg msg)
lineSeriesEl chartWidth margin plotHeight yMax xPos yPos series =
    let
        linePath =
            case series.points of
                [] ->
                    ""

                pts ->
                    "M " ++ String.join " L " (List.map (\pt -> floatToStr (xPos pt.x) ++ " " ++ floatToStr (yPos (toFloat pt.frames))) pts)

        areaPath =
            case series.points of
                [] ->
                    ""

                pts ->
                    let
                        lastPt =
                            listLast pts
                                |> Maybe.withDefault (List.head pts |> Maybe.withDefault { x = 0, y = 0, date = "", frames = 0 })

                        firstPt =
                            List.head pts |> Maybe.withDefault { x = 0, y = 0, date = "", frames = 0 }

                        baseline =
                            toFloat margin.top + plotHeight
                    in
                    "M " ++ floatToStr (xPos firstPt.x) ++ " " ++ floatToStr baseline
                        ++ " L " ++ linePath
                        ++ " L " ++ floatToStr (xPos lastPt.x) ++ " " ++ floatToStr baseline
                        ++ " Z"

        circles =
            List.map
                (\pt ->
                    circle
                        [ SvgAttr.cx (floatToStr (xPos pt.x))
                        , SvgAttr.cy (floatToStr (yPos (toFloat pt.frames)))
                        , SvgAttr.r "4"
                        , SvgAttr.fill series.color
                        , SvgAttr.stroke "white"
                        , SvgAttr.strokeWidth "1.5"
                        , attribute "data-date" pt.date
                        , attribute "data-hive" series.hiveName
                        , attribute "data-frames" (String.fromInt pt.frames)
                        ]
                        []
                )
                series.points
    in
    [ path
        [ SvgAttr.d areaPath
        , SvgAttr.fill (series.color ++ "33")
        , SvgAttr.stroke "none"
        ]
        []
    , path
        [ SvgAttr.d linePath
        , SvgAttr.fill "none"
        , SvgAttr.stroke series.color
        , SvgAttr.strokeWidth "2.5"
        , SvgAttr.strokeLinecap "round"
        , SvgAttr.strokeLinejoin "round"
        ]
        []
    ] ++ circles


axesElSvg : ChartModel msg -> { top : Int, right : Int, bottom : Int, left : Int } -> Float -> Float -> List Float -> List Float -> (Float -> Float) -> (Float -> Float) -> Int -> List (Svg msg)
axesElSvg model margin plotWidth plotHeight xTicks yTicks xPos yPos labelStep =
    let
        axisColorStr =
            axisColor model

        gridColorStr =
            gridColor model

        xAxisY =
            toFloat margin.top + plotHeight

        yAxisX =
            toFloat margin.left
    in
    [ line
        [ SvgAttr.x1 (floatToStr yAxisX)
        , SvgAttr.y1 (floatToStr (toFloat margin.top))
        , SvgAttr.x2 (floatToStr yAxisX)
        , SvgAttr.y2 (floatToStr xAxisY)
        , SvgAttr.stroke axisColorStr
        , SvgAttr.strokeWidth "1"
        ]
        []
    , line
        [ SvgAttr.x1 (floatToStr yAxisX)
        , SvgAttr.y1 (floatToStr xAxisY)
        , SvgAttr.x2 (floatToStr (yAxisX + plotWidth))
        , SvgAttr.y2 (floatToStr xAxisY)
        , SvgAttr.stroke axisColorStr
        , SvgAttr.strokeWidth "1"
        ]
        []
    ] ++
    List.concatMap
        (\tick ->
            [ line
                [ SvgAttr.x1 (floatToStr (xPos tick))
                , SvgAttr.y1 (floatToStr xAxisY)
                , SvgAttr.x2 (floatToStr (xPos tick))
                , SvgAttr.y2 (floatToStr (xAxisY + 6))
                , SvgAttr.stroke axisColorStr
                , SvgAttr.strokeWidth "1"
                ]
                []
            , text_
                [ SvgAttr.x (floatToStr (xPos tick))
                , SvgAttr.y (floatToStr (xAxisY + 18))
                , SvgAttr.fill axisColorStr
                , SvgAttr.style "font-size: 11px; text-anchor: middle;"
                ]
                [ text (formatTickDate tick) ]
            ]
        )
        (List.filterMap (\tick -> if tick >= 0 then Just tick else Nothing) xTicks
            |> List.indexedMap (\i tick -> if modBy labelStep i == 0 then Just tick else Nothing)
            |> List.filterMap identity
        )
    ++
    List.concatMap
        (\tick ->
            [ line
                [ SvgAttr.x1 (floatToStr (yAxisX - 6))
                , SvgAttr.y1 (floatToStr (yPos tick))
                , SvgAttr.x2 (floatToStr yAxisX)
                , SvgAttr.y2 (floatToStr (yPos tick))
                , SvgAttr.stroke axisColorStr
                , SvgAttr.strokeWidth "1"
                ]
                []
            , line
                [ SvgAttr.x1 (floatToStr yAxisX)
                , SvgAttr.y1 (floatToStr (yPos tick))
                , SvgAttr.x2 (floatToStr (yAxisX + plotWidth))
                , SvgAttr.y2 (floatToStr (yPos tick))
                , SvgAttr.stroke gridColorStr
                , SvgAttr.strokeWidth "0.5"
                , SvgAttr.strokeDasharray "4,4"
                ]
                []
            , text_
                [ SvgAttr.x (floatToStr (yAxisX - 10))
                , SvgAttr.y (floatToStr (yPos tick + 4))
                , SvgAttr.fill axisColorStr
                , SvgAttr.style "font-size: 11px; text-anchor: end;"
                ]
                [ text (String.fromInt (round tick)) ]
            ]
        )
        yTicks


controlsView : ChartModel msg -> Html msg
controlsView model =
    div
        [ style "display" "flex"
        , style "flex-wrap" "wrap"
        , style "gap" "12px"
        , style "align-items" "flex-end"
        , style "margin-bottom" "12px"
        ]
        [ div [ style "display" "flex", style "flex-direction" "column", style "gap" "4px" ]
            [ label [ style "font-size" "13px", style "font-weight" "600", style "color" (textColor model) ] [ text (model.localize "Tryb wykresu") ]
            , div [ style "display" "flex", style "gap" "8px" ]
                [ button
                    [ type_ "button"
                    , class (if model.mode == HarvestEvents then "ui-btn ui-btn-primary ui-btn-sm" else "ui-btn ui-btn-neutral ui-btn-sm")
                    , onClick (model.onSetMode "Wydarzenia")
                    , attribute "data-testid" "harvest-mode-events"
                    ]
                    [ text (model.localize "Wydarzenia") ]
                , button
                    [ type_ "button"
                    , class (if model.mode == HarvestCumulative then "ui-btn ui-btn-primary ui-btn-sm" else "ui-btn ui-btn-neutral ui-btn-sm")
                    , onClick (model.onSetMode "Skumulowane")
                    , attribute "data-testid" "harvest-mode-cumulative"
                    ]
                    [ text (model.localize "Skumulowane") ]
                ]
            ]
        , div [ style "display" "flex", style "flex-direction" "column", style "gap" "4px" ]
            [ label [ style "font-size" "13px", style "font-weight" "600", style "color" (textColor model) ] [ text (model.localize "Ul") ]
            , select
                [ class "ui-select"
                , value (Maybe.withDefault "" model.selectedHiveId)
                , onInput (\v -> if v == "" then model.onSelectHive Nothing else model.onSelectHive (Just v))
                , attribute "data-testid" "harvest-hive-select"
                ]
                (option [ value "" ] [ text (model.localize "Wszystkie ule") ]
                    :: List.map
                        (\hive -> option [ value hive.id, selected (model.selectedHiveId == Just hive.id) ] [ text hive.name ])
                        model.hives
                )
            ]
        , div [ style "display" "flex", style "flex-direction" "column", style "gap" "4px" ]
            [ label [ style "font-size" "13px", style "font-weight" "600", style "color" (textColor model) ] [ text (model.localize "Od") ]
            , input
                [ class "ui-input"
                , type_ "date"
                , value model.dateFrom
                , onInput model.onDateFromChange
                , attribute "data-testid" "harvest-chart-date-from"
                , attribute "aria-label" (model.localize "Data od")
                ]
                []
            ]
        , div [ style "display" "flex", style "flex-direction" "column", style "gap" "4px" ]
            [ label [ style "font-size" "13px", style "font-weight" "600", style "color" (textColor model) ] [ text (model.localize "Do") ]
            , input
                [ class "ui-input"
                , type_ "date"
                , value model.dateTo
                , onInput model.onDateToChange
                , attribute "data-testid" "harvest-chart-date-to"
                , attribute "aria-label" (model.localize "Data do")
                ]
                []
            ]
        , if isInvalidDateRange model.dateFrom model.dateTo then
            div [ style "color" "#dc2626", style "font-size" "12px", style "align-self" "flex-end", attribute "data-testid" "harvest-chart-date-error" ]
                [ text (model.localize "Data \"od\" nie może być późniejsza niż data \"do\".") ]

          else
            text ""
        , div [ style "display" "flex", style "flex-direction" "column", style "gap" "4px" ]
            [ text ""
            , div [ style "display" "flex", style "gap" "4px" ]
                [ button
                    [ type_ "button"
                    , class "ui-btn ui-btn-secondary ui-btn-sm"
                    , onClick model.onClearDateRange
                    , attribute "data-testid" "harvest-chart-date-clear"
                    ]
                    [ text (model.localize "Wyczyść") ]
                , button
                    [ type_ "button"
                    , class "ui-btn ui-btn-secondary ui-btn-sm"
                    , onClick model.onWholeSeason
                    , attribute "data-testid" "harvest-chart-whole-season"
                    ]
                    [ text (model.localize "Cały sezon") ]
                ]
            ]
        , button
            [ type_ "button"
            , class "ui-btn ui-btn-secondary ui-btn-sm"
            , onClick model.onRefresh
            , attribute "data-testid" "harvest-chart-refresh"
            ]
            [ text (model.localize "Odśwież") ]
        ]


emptyStateView : ChartModel msg -> Html msg
emptyStateView model =
    div
        [ style "display" "flex"
        , style "flex-direction" "column"
        , style "align-items" "center"
        , style "justify-content" "center"
        , style "padding" "48px 16px"
        , style "color" (textColor model)
        , attribute "data-testid" "harvest-chart-empty"
        ]
        [ div [ style "font-size" "48px", style "margin-bottom" "16px" ] [ text "🍯" ]
        , h3 [ style "margin" "0 0 8px 0", style "font-size" "18px" ] [ text (model.localize "Brak danych o zbiorach") ]
        , p [ style "margin" "0", style "font-size" "14px", style "color" (mutedColor model), style "text-align" "center" ]
            [ text (model.localize "Wykres zbiera zbiory miodu z akcji „Miodobranie” we wszystkich ulach tej pasieki. Nowy zbiór dodasz w karcie ula, w sekcji „Szybka notatka”.") ]
        ]


legendView : ChartModel msg -> Html msg
legendView model =
    let
        series =
            case model.mode of
                HarvestEvents ->
                    buildSeries model

                HarvestCumulative ->
                    buildCumulativeSeries model

        hasSeries =
            not (List.isEmpty series)
    in
    if hasSeries then
        div
            [ style "display" "flex"
            , style "flex-wrap" "wrap"
            , style "gap" "8px"
            , style "margin-top" "12px"
            , style "padding-top" "12px"
            , style "border-top" "1px solid"
            , style "border-color" (if model.darkMode then "#333" else "#ddd")
            , attribute "data-testid" "harvest-chart-legend"
            ]
            (List.map
                (\s ->
                    let
                        isVisible =
                            not (List.member s.hiveId model.hiddenHiveIds)
                    in
                    button
                        [ type_ "button"
                        , class (if isVisible then "ui-btn ui-btn-primary ui-btn-xs" else "ui-btn ui-btn-neutral ui-btn-xs")
                        , style "opacity" (if isVisible then "1" else "0.5")
                        , onClick (model.onToggleHive s.hiveId)
                        , attribute "data-testid" ("harvest-chart-legend-" ++ s.hiveId)
                        , attribute "aria-pressed" (if isVisible then "true" else "false")
                        ]
                        [ span [ style "display" "inline-block", style "width" "12px", style "height" "12px", style "border-radius" "50%", style "background" s.color, style "margin-right" "6px" ] []
                        , text s.hiveName
                        ]
                )
                series
            )

      else
        text ""


chartDescription : ChartModel msg -> List HiveSeries -> String
chartDescription model series =
    let
        modeLabel =
            case model.mode of
                HarvestEvents ->
                    model.localize "Wydarzenia"

                HarvestCumulative ->
                    model.localize "Skumulowane"

        seriesDescriptions =
            List.map
                (\s ->
                    model.localize "Ul " ++ s.hiveName ++ ": " ++ String.fromInt (List.length s.points) ++ " " ++ model.localize "punktów"
                )
                series
    in
    model.localize "Wykres zbiorów miodu, tryb " ++ modeLabel ++ ". " ++ String.join ". " seriesDescriptions ++ "."


axisColor : ChartModel msg -> String
axisColor model =
    if model.darkMode then "#9ca3af" else "#6b7280"


gridColor : ChartModel msg -> String
gridColor model =
    if model.darkMode then "#374151" else "#e5e7eb"


bgColor : ChartModel msg -> String
bgColor model =
    if model.darkMode then "#1e1e1e" else "#fefefe"


textColor : ChartModel msg -> String
textColor model =
    if model.darkMode then "#e0e0e0" else "#333"


mutedColor : ChartModel msg -> String
mutedColor model =
    if model.darkMode then "#888" else "#666"


floatToStr : Float -> String
floatToStr f =
    String.fromFloat f


formatTickDate : Float -> String
formatTickDate day =
    case daysToDate (round day) of
        ( y, m, d ) ->
            String.fromInt m ++ "." ++ String.fromInt d


dedupeFloats : List Float -> List Float
dedupeFloats list =
    case list of
        [] ->
            []

        x :: xs ->
            x :: dedupeFloats (dropWhileFloat (\y -> Basics.abs (y - x) < 0.001) xs)
