module Pollen.Chart exposing (chartView, dateInRange, isInvalidDateRange, selectedSeries)

import Basics
import Html exposing (Html, button, div, input, label, option, select, span, text)
import Html.Attributes exposing (attribute, class, selected, style, type_, value)
import Html.Events exposing (onClick, onInput)
import Svg exposing (Svg, circle, clipPath, defs, g, line, path, rect, svg, text_)
import Svg.Attributes as SvgAttr
import Types.Helpers exposing (dateToDays, daysToDate, parseDate)


type alias Entry =
    { date : String
    , grams : Float
    }


type alias HivePollen =
    { hiveId : String
    , hiveName : String
    , entries : List Entry
    }


type alias ChartModel msg =
    { apiaryId : String
    , hives : List { id : String, name : String }
    , collections : List HivePollen
    , selectedHiveId : Maybe String
    , loading : Bool
    , error : Maybe String
    , darkMode : Bool
    , localize : String -> String
    , dateFrom : String
    , dateTo : String
    , onSelectHive : Maybe String -> msg
    , onRefresh : msg
    , onDateFromChange : String -> msg
    , onDateToChange : String -> msg
    , onClearDateRange : msg
    , onWholeSeason : msg
    }


type alias Pt =
    { x : Float
    , y : Float
    , date : String
    , grams : Float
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


selectedSeries : ChartModel msg -> List HivePollen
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

        point yM date grams =
            case parseDay date of
                Just day ->
                    Just { x = day, y = yM, date = date, grams = grams }

                Nothing ->
                    Nothing
    in
    indexed
        |> List.filterMap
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
                            List.filterMap (\e -> point e.grams e.date e.grams) validEntries
                        }
            )


chartView : ChartModel msg -> Html msg
chartView model =
    if model.loading then
        div
            [ style "display" "flex"
            , style "justify-content" "center"
            , style "padding" "40px"
            , style "color" (axisColor model)
            , attribute "data-testid" "pollen-chart-loading"
            ]
            [ text (model.localize "Ładowanie zbiorów pyłku…") ]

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
                        , attribute "data-testid" "pollen-chart-error"
                        , attribute "role" "alert"
                        ]
                        [ text err
                        , div [ style "margin-top" "8px" ]
                            [ button
                                [ type_ "button"
                                , class "ui-btn ui-btn-secondary ui-btn-sm"
                                , style "min-height" "44px"
                                , onClick model.onRefresh
                                , attribute "data-testid" "pollen-chart-refresh"
                                ]
                                [ text (model.localize "Ponów") ]
                            ]
                        ]

                Nothing ->
                    let
                        series =
                            buildSeries model

                        allPoints =
                            List.concatMap .points series

                        hasData =
                            not (List.isEmpty allPoints)
                    in
                    if hasData then
                        chartSvgView model series allPoints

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
            Basics.max 1 (Maybe.withDefault 0 (List.maximum (List.map .grams allPoints)) * 1.05)

        xPos dateDays =
            case xRange of
                Just ( mn, mx ) ->
                    if mn == mx then
                        toFloat margin.left + plotWidth / 2

                    else
                        toFloat margin.left + ((dateDays - mn) / (mx - mn)) * plotWidth

                Nothing ->
                    toFloat margin.left + plotWidth / 2

        yPos grams =
            toFloat margin.top + plotHeight - ((grams / yMax) * plotHeight)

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
    in
    div
        [ style "width" "100%"
        , style "overflow" "hidden"
        , attribute "data-testid" "pollen-chart-svg"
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
            [ defs []
                [ clipPath [ SvgAttr.id "pollen-clip" ]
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
                [ axesEl model margin plotWidth plotHeight xTicks yTicks xPos yPos labelStep
                , g [ attribute "clip-path" "url(#pollen-clip)" ]
                    (List.concatMap (seriesEl xPos yPos) series)
                ]
            ]
        ]


seriesEl : (Float -> Float) -> (Float -> Float) -> HiveSeries -> List (Svg msg)
seriesEl xPos yPos series =
    let
        pointElements =
            List.map
                (\p ->
                    circle
                        [ SvgAttr.cx (floatToStr (xPos p.x))
                        , SvgAttr.cy (floatToStr (yPos p.grams))
                        , SvgAttr.r "4"
                        , SvgAttr.fill series.color
                        ]
                        []
                )
                series.points

        lineElements =
            if List.length series.points > 1 then
                [ path
                    [ SvgAttr.d (pathData xPos yPos series.points)
                    , SvgAttr.fill "none"
                    , SvgAttr.stroke series.color
                    , SvgAttr.strokeWidth "2"
                    ]
                    []
                ]

            else
                []
    in
    lineElements ++ pointElements


axesEl : ChartModel msg -> { top : Int, right : Int, bottom : Int, left : Int } -> Float -> Float -> List Float -> List Float -> (Float -> Float) -> (Float -> Float) -> Int -> Svg msg
axesEl model margin plotWidth plotHeight xTicks yTicks xPos yPos labelStep =
    let
        axisColorValue =
            axisColor model

        gridColor =
            if model.darkMode then
                "#333"

            else
                "#e5e7eb"

        xLabels =
            List.indexedMap
                (\i day ->
                    if modBy labelStep i == 0 then
                        text_
                            [ SvgAttr.x (floatToStr (xPos day))
                            , SvgAttr.y (String.fromInt (margin.top + round plotHeight + 18))
                            , SvgAttr.textAnchor "middle"
                            , SvgAttr.fill axisColorValue
                            , SvgAttr.fontSize "11"
                            ]
                            [ Svg.text (tickLabel day) ]

                    else
                        text_ [] []
                )
                xTicks

        yLabels =
            List.map
                (\tick ->
                    g []
                        [ line
                            [ SvgAttr.x1 (String.fromInt margin.left)
                            , SvgAttr.x2 (floatToStr (toFloat margin.left + plotWidth))
                            , SvgAttr.y1 (floatToStr (yPos tick))
                            , SvgAttr.y2 (floatToStr (yPos tick))
                            , SvgAttr.stroke gridColor
                            , SvgAttr.strokeWidth "1"
                            ]
                            []
                        , text_
                            [ SvgAttr.x (String.fromInt (margin.left - 8))
                            , SvgAttr.y (floatToStr (yPos tick + 4.0))
                            , SvgAttr.textAnchor "end"
                            , SvgAttr.fill axisColorValue
                            , SvgAttr.fontSize "11"
                            ]
                            [ Svg.text (formatNumber tick) ]
                        ]
                )
                yTicks
    in
    g []
        (yLabels
            ++ xLabels
            ++ [ text_
                    [ SvgAttr.x (String.fromInt (margin.left + round (plotWidth / 2)))
                    , SvgAttr.y (String.fromInt (margin.top + round plotHeight + 42))
                    , SvgAttr.textAnchor "middle"
                    , SvgAttr.fill axisColorValue
                    , SvgAttr.fontSize "12"
                    ]
                    [ Svg.text (model.localize "Data") ]
               , text_
                    [ SvgAttr.x "14"
                    , SvgAttr.y (String.fromInt (margin.top + round (plotHeight / 2)))
                    , SvgAttr.transform ("rotate(-90 14 " ++ String.fromInt (margin.top + round (plotHeight / 2)) ++ ")")
                    , SvgAttr.textAnchor "middle"
                    , SvgAttr.fill axisColorValue
                    , SvgAttr.fontSize "12"
                    ]
                    [ Svg.text (model.localize "Ilość pyłku (g)") ]
               ]
        )


controlsView : ChartModel msg -> Html msg
controlsView model =
    let
        invalidRange =
            isInvalidDateRange model.dateFrom model.dateTo

        hasRange =
            model.dateFrom /= "" || model.dateTo /= ""
    in
    div
        [ style "display" "flex"
        , style "flex-wrap" "wrap"
        , style "gap" "10px"
        , style "align-items" "flex-end"
        , style "margin-bottom" "12px"
        , attribute "data-testid" "pollen-chart-controls"
        ]
        [ label [ class "flex flex-col gap-1 text-sm", style "color" (axisColor model) ]
            [ text (model.localize "Ul")
            , select
                [ class "ui-select"
                , attribute "data-testid" "pollen-hive-select"
                , attribute "aria-label" (model.localize "Wybierz ul")
                , style "min-height" "44px"
                , onInput
                    (\raw ->
                        if raw == "" then
                            model.onSelectHive Nothing

                        else
                            model.onSelectHive (Just raw)
                    )
                ]
                (option [ value "", selected (model.selectedHiveId == Nothing) ] [ text (model.localize "Wszystkie ule") ]
                    :: List.map
                        (\hive ->
                            option
                                [ value hive.id
                                , selected (model.selectedHiveId == Just hive.id)
                                ]
                                [ text hive.name ]
                        )
                        model.hives
                )
            ]
        , label [ class "flex flex-col gap-1 text-sm", style "color" (axisColor model) ]
            [ text (model.localize "Od")
            , input
                [ class "ui-input"
                , type_ "date"
                , value model.dateFrom
                , onInput model.onDateFromChange
                , attribute "data-testid" "pollen-chart-date-from"
                , attribute "aria-label" (model.localize "Od")
                , style "min-height" "44px"
                ]
                []
            ]
        , label [ class "flex flex-col gap-1 text-sm", style "color" (axisColor model) ]
            [ text (model.localize "Do")
            , input
                [ class "ui-input"
                , type_ "date"
                , value model.dateTo
                , onInput model.onDateToChange
                , attribute "data-testid" "pollen-chart-date-to"
                , attribute "aria-label" (model.localize "Do")
                , style "min-height" "44px"
                ]
                []
            ]
        , if hasRange then
            button
                [ type_ "button"
                , class "ui-btn ui-btn-neutral ui-btn-sm"
                , style "min-height" "44px"
                , style "color" (axisColor model)
                , onClick model.onClearDateRange
                , attribute "data-testid" "pollen-chart-date-clear"
                ]
                [ text (model.localize "Wyczyść") ]

          else
            text ""
        , button
            [ type_ "button"
            , class "ui-btn ui-btn-neutral ui-btn-sm"
            , style "min-height" "44px"
            , style "color" (axisColor model)
            , onClick model.onWholeSeason
            , attribute "data-testid" "pollen-chart-whole-season"
            ]
            [ text (model.localize "Cały sezon") ]
        , if invalidRange then
            div
                [ style "color" "#dc2626"
                , style "font-size" "13px"
                , attribute "data-testid" "pollen-chart-date-error"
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
                ( model.localize "Brak pobrań pyłku w wybranym zakresie dat."
                , model.localize "Wyczyść zakres dat, aby zobaczyć wszystkie pobrania."
                )

            else
                ( model.localize "Brak pobrań pyłku."
                , model.localize "Dodaj pobranie pyłku w zakładce „Poławianie pyłku” karty ula."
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
        , attribute "data-testid" "pollen-chart-empty"
        ]
        [ text heading
        , text hint
        ]


legendView : ChartModel msg -> Html msg
legendView model =
    let
        series =
            buildSeries model
    in
    if List.isEmpty series then
        text ""

    else
        div
            [ style "display" "flex"
            , style "flex-wrap" "wrap"
            , style "gap" "8px"
            , style "margin-top" "10px"
            , attribute "data-testid" "pollen-chart-legend"
            ]
            (List.map
                (\s ->
                    button
                        [ type_ "button"
                        , class "ui-btn ui-btn-neutral ui-btn-sm"
                        , style "display" "inline-flex"
                        , style "align-items" "center"
                        , style "gap" "6px"
                        , style "min-height" "44px"
                        , onClick
                            (if model.selectedHiveId == Just s.hiveId then
                                model.onSelectHive Nothing

                             else
                                model.onSelectHive (Just s.hiveId)
                            )
                        , attribute "data-testid" ("pollen-chart-legend-" ++ s.hiveId)
                        ]
                        [ span [ style "display" "inline-block", style "width" "10px", style "height" "10px", style "border-radius" "50%", style "background" s.color ] []
                        , text s.hiveName
                        ]
                )
                series
            )


chartDescription : ChartModel msg -> List HiveSeries -> String
chartDescription model series =
    let
        pointCount =
            List.sum (List.map (\s -> List.length s.points) series)
    in
    model.localize "Wykres pobrań pyłku (g) w kolejnych datach."
        ++ " "
        ++ model.localize "Punkty: "
        ++ String.fromInt pointCount


tickLabel : Float -> String
tickLabel day =
    let
        i =
            round day

        ( y, m, d ) =
            daysToDate i

        pad n =
            if n < 10 then
                "0" ++ String.fromInt n

            else
                String.fromInt n
    in
    String.fromInt y ++ "-" ++ pad m ++ "-" ++ pad d


pathData : (Float -> Float) -> (Float -> Float) -> List Pt -> String
pathData xPos yPos points =
    points
        |> List.indexedMap
            (\i p ->
                (if i == 0 then
                    "M"

                 else
                    "L"
                )
                    ++ floatToStr (xPos p.x)
                    ++ ","
                    ++ floatToStr (yPos p.grams)
            )
        |> String.join " "


dedupeFloats : List Float -> List Float
dedupeFloats values =
    List.foldl
        (\v acc ->
            if List.member v acc then
                acc

            else
                acc ++ [ v ]
        )
        []
        values


formatNumber : Float -> String
formatNumber n =
    let
        rounded =
            (toFloat (round (n * 10))) / 10
    in
    if toFloat (round rounded) == rounded then
        String.fromInt (round rounded)

    else
        String.fromFloat rounded


floatToStr : Float -> String
floatToStr n =
    let
        rounded =
            (toFloat (round (n * 100))) / 100
    in
    if toFloat (round rounded) == rounded then
        String.fromInt (round rounded)

    else
        String.fromFloat rounded


axisColor : ChartModel msg -> String
axisColor model =
    if model.darkMode then
        "#cbd5e1"

    else
        "#475569"


bgColor : ChartModel msg -> String
bgColor model =
    if model.darkMode then
        "#1f2937"

    else
        "#f8fafc"
