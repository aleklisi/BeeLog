module Varroa.Chart exposing (chartView)

import Html
import Html exposing (Html, div, button)
import Html.Attributes exposing (..)
import Html.Events exposing (onClick)
import Svg exposing (Svg, svg, circle, line, path, rect, g, defs, clipPath, node, text)
import Svg.Attributes exposing (cx, cy, r, d, stroke, fill, x1, y1, x2, y2, x, y, transform)
import Types.Core exposing (Hive)
import Types.Helpers exposing (parseDate, dateToDays)
import Basics

type alias ChartModel msg =
    { apiaryId : String
    , hives : List Hive
    , measurements : List { hiveId : String, hiveName : String, measurements : List { date : String, result : Float } }
    , selectedHiveId : Maybe String
    , loading : Bool
    , error : Maybe String
    , darkMode : Bool
    , onSelectHive : Maybe String -> msg
    , onRefresh : msg
    }

type alias Pt =
    { x : Float
    , y : Float
    , date : String
    , result : Float
    , hiveId : String
    }

type alias HiveSeries =
    { hiveId : String
    , hiveName : String
    , color : String
    , points : List Pt
    , trend : Maybe (List Pt, Maybe Float)
    }

palette : List String
palette =
    [ "#ef4444", "#f97316", "#eab308", "#84cc16", "#22c55e", "#10b981", "#14b8a6", "#06b6d4", "#0ea5e9", "#3b82f6", "#6366f1", "#a855f7", "#d946ef" ]

chartView : ChartModel msg -> Html msg
chartView model =
    let
        errorMsg =
            case model.error of
                Just e ->
                    e

                Nothing ->
                    ""

        errorView =
            div [ style "padding" "12px", style "color" "#dc2626", style "background" (bgColor model), style "border" "1px solid", style "border-color" (borderColor model), style "border-radius" "6px", style "margin-bottom" "12px" ]
                [ Html.text errorMsg
                , div [ style "margin-top" "8px" ]
                    [ button [ onClick model.onRefresh, style "font-size" "14px", style "color" (accentColor model), style "background" "none", style "border" "none", style "cursor" "pointer" ] [ Html.text "Odśwież" ] ]
                ]
    in
    if model.loading then
        div [ style "display" "flex", style "justify-content" "center", style "padding" "40px", style "color" (axisColor model) ] [ Html.text "Ładowanie pomiarów warrozy…" ]

    else if model.error /= Nothing then
        errorView

    else
        let
            series =
                buildSeries model

            hasData =
                List.any (\s -> List.length s.points > 0) series

            allPoints =
                List.concatMap .points series

            parsedPoints =
                List.map
                    (\p ->
                        case parseDate p.date of
                            Just (yr, mo, dy) ->
                                Just { p | x = toFloat (dateToDays yr mo dy) }

                            Nothing ->
                                Nothing
                    )
                    allPoints

            validPoints =
                List.filterMap identity parsedPoints

            minMaxDates =
                case validPoints of
                    [] ->
                        Nothing

                    pts ->
                        let
                            xs = List.map .x pts
                            mn = Maybe.withDefault 0 (List.minimum xs)
                            mx = Maybe.withDefault 0 (List.maximum xs)
                        in
                        Just (mn, mx)

            minMaxResults =
                case validPoints of
                    [] ->
                        Nothing

                    pts ->
                        let
                            rs = List.map .result pts
                            mn = Maybe.withDefault 0 (List.minimum rs)
                            mx = Maybe.withDefault 0 (List.maximum rs)
                        in
                        Just (mn, mx)

            chartWidth = 700
            chartHeight = 320
            margin = { top = 30, right = 20, bottom = 70, left = 60 }
            plotWidth = toFloat chartWidth - toFloat margin.left - toFloat margin.right
            plotHeight = toFloat chartHeight - toFloat margin.top - toFloat margin.bottom

            xPos dateDays =
                case minMaxDates of
                    Just (mn, mx) ->
                        if mn == mx then
                            toFloat margin.left + plotWidth / 2

                        else
                            toFloat margin.left + ((dateDays - mn) / (mx - mn)) * plotWidth

                    _ ->
                        toFloat margin.left + plotWidth / 2

            yPos result =
                case minMaxResults of
                    Just (mn, mx) ->
                        if mn == mx then
                            toFloat margin.top + plotHeight / 2

                        else
                            toFloat margin.top + plotHeight - ((result - mn) / (mx - mn)) * plotHeight

                    _ ->
                        toFloat margin.top + plotHeight / 2

            svgContent =
                if not hasData then
                    emptyStateSvg chartWidth chartHeight model

                else
                    div [ style "position" "relative", style "width" (String.fromInt chartWidth ++ "px") ]
                        [ svg
                            [ Svg.Attributes.width (String.fromInt chartWidth)
                            , Svg.Attributes.height (String.fromInt chartHeight)
                            , style "font-family" "system-ui, -apple-system, sans-serif"
                            , style "font-size" "12px"
                            ]
                            [ defsEl
                            , axesEl minMaxDates minMaxResults model
                            , gridEl minMaxDates minMaxResults model
                            , g [ transform (transformStr margin.left margin.top), attribute "clip-path" "url(#clip)" ]
                                (List.concatMap
                                    (\s ->
                                        [ trendPath s xPos yPos model
                                        , pointsEl s xPos yPos model
                                        ]
                                    )
                                    series
                                )
                            , referenceBandEl series minMaxDates minMaxResults xPos yPos model
                            ]
                        ]

        in
        div []
            [ svgContent
            , legendEl series model
            , div [ style "margin-top" "10px", style "font-size" "13px", style "color" (axisColor model) ]
                [ Html.text (case model.selectedHiveId of
                    Just _ ->
                        "Wybrano jeden ul – pasmo odniesienia 3–4 tygodnie widoczne."

                    Nothing ->
                        "Wszystkie serie widoczne. Kliknij nazwę ula w legendzie, aby filtrować."
                ) ]
            ]


defsEl : Svg msg
defsEl =
    defs []
        [ clipPath [ id "clip" ]
            [ rect [ x "60", y "30", Svg.Attributes.width "620", Svg.Attributes.height "220" ] []
            ]
        ]


axesEl : Maybe (Float, Float) -> Maybe (Float, Float) -> ChartModel msg -> Svg msg
axesEl _ _ model =
    let
        ac = axisColor model
    in
    g []
        [ line [ x1 "60", y1 "30", x2 "680", y2 "30", stroke ac, attribute "stroke-width" "1" ] []
        , line [ x1 "60", y1 "30", x2 "60", y2 "250", stroke ac, attribute "stroke-width" "1" ] []
        , g [ transform "translate(370, 340)" ] [ text "Data" ]
        , g [ transform "translate(25, 160) rotate(-90)" ] [ text "Wynik" ]
        ]


gridEl : Maybe (Float, Float) -> Maybe (Float, Float) -> ChartModel msg -> Svg msg
gridEl _ _ model =
    g [ stroke (gridColor model), attribute "stroke-width" "1", attribute "opacity" "0.5" ]
        []


trendPath : HiveSeries -> (Float -> Float) -> (Float -> Float) -> ChartModel msg -> Svg msg
trendPath series xPos yPos model =
    case series.trend of
        Just (trendPts, _) ->
            let
                d =
                    List.foldl
                        (\pt acc ->
                            let
                                nx = xPos pt.x
                                ny = yPos pt.result
                            in
                            acc ++ " " ++ (if acc == "" then "M" else "L") ++ " " ++ floatToStr nx ++ "," ++ floatToStr ny
                        )
                        ""
                        trendPts
            in
            path [ attribute "d" d, stroke series.color, attribute "stroke-width" "2", fill "none", attribute "stroke-dasharray" "6,4" ] []

        Nothing ->
            node "text" [] []


pointsEl : HiveSeries -> (Float -> Float) -> (Float -> Float) -> ChartModel msg -> Svg msg
pointsEl series xPos yPos model =
    let
        pts = series.points
    in
    g []
        (List.map
            (\pt ->
                let
                    nx = xPos pt.x
                    ny = yPos pt.result
                in
                circle [ cx (floatToStr nx), cy (floatToStr ny), r "4", fill series.color, stroke (strokeColor model), attribute "stroke-width" "1.5" ] []
            )
            pts
        )


emptyStateSvg : Int -> Int -> ChartModel msg -> Html msg
emptyStateSvg w h model =
    div [ style "width" (String.fromInt w ++ "px"), style "height" (String.fromInt h ++ "px"), style "display" "flex", style "align-items" "center", style "justify-content" "center", style "color" (axisColor model) ]
        [ Html.text "Brak pomiarów warrozy." ]


legendEl : List HiveSeries -> ChartModel msg -> Html msg
legendEl series model =
    let
        entries =
            List.filter (\s -> List.length s.points > 0 || model.selectedHiveId == Just s.hiveId) series
    in
    div [ style "display" "flex", style "flex-wrap" "wrap", style "gap" "10px", style "margin-top" "12px" ]
        ( button
            [ type_ "button"
            , attribute "data-testid" "varroa-legend-all"
            , attribute "aria-pressed" (if model.selectedHiveId == Nothing then "true" else "false")
            , onClick (model.onSelectHive Nothing)
            , class (if model.selectedHiveId == Nothing then "settings-primary-action" else "ui-btn ui-btn-neutral ui-btn-sm")
            , style "padding" "4px 10px"
            , style "font-size" "13px"
            , style "color" (if model.selectedHiveId == Nothing then "#ffffff" else (axisColor model))
            , style "border-color" (if model.selectedHiveId == Nothing then "#2563eb" else "transparent")
            ]
            [ Html.text "Wszystkie" ]
          ::
        List.map
            (\s ->
                let
                    active = model.selectedHiveId == Just s.hiveId
                in
                button
                    [ type_ "button"
                    , attribute "data-testid" "varroa-legend-hive"
                    , attribute "data-hive-id" s.hiveId
                    , attribute "aria-pressed" (if active then "true" else "false")
                    , onClick (model.onSelectHive (if active then Nothing else Just s.hiveId))
                    , class (if active then "settings-primary-action" else "ui-btn ui-btn-neutral ui-btn-sm")
                    , style "padding" "4px 10px"
                    , style "font-size" "13px"
                    , style "color" (if active then "#ffffff" else (axisColor model))
                    , style "border-color" s.color
                    ]
                    [ div [ style "display" "flex", style "align-items" "center", style "gap" "6px" ]
                        [ div [ style "width" "10px", style "height" "10px", style "background" s.color, style "border-radius" "2px" ] []
                        , Html.text s.hiveName
                        ]
                    ]
            )
            entries
        )


referenceBandEl : List HiveSeries -> Maybe (Float, Float) -> Maybe (Float, Float) -> (Float -> Float) -> (Float -> Float) -> ChartModel msg -> Svg msg
referenceBandEl series _ _ _ _ model =
    case model.selectedHiveId of
        Just selectedId ->
            case List.filter (\s -> s.hiveId == selectedId) series of
                (s :: _) ->
                    case List.filter (\p -> p.result > 0) s.points of
                        (firstPositive :: _) ->
                            let
                                firstX = firstPositive.x
                                firstY = firstPositive.result
                                bandPoints21 = List.map (\d -> { x = firstX + toFloat d, y = firstY * (Basics.e ^ (Basics.logBase Basics.e 2 * toFloat d / 21.0)) }) [0,7,14,21,28,35,42]
                                bandPoints28 = List.map (\d -> { x = firstX + toFloat d, y = firstY * (Basics.e ^ (Basics.logBase Basics.e 2 * toFloat d / 28.0)) }) [0,7,14,21,28,35,42]
                                path21 = pathData bandPoints21
                                path28 = pathData bandPoints28
                            in
                            g []
                                [ path [ d path21, stroke "#10b981", attribute "stroke-width" "1.5", fill "none", attribute "stroke-dasharray" "4,4" ] []
                                , path [ d path28, stroke "#f59e0b", attribute "stroke-width" "1.5", fill "none", attribute "stroke-dasharray" "4,4" ] []
                                ]

                        _ ->
                            g [ transform "translate(70, 40)" ] [ text "Brak dodatniego pomiaru – pasmo niedostępne." ]

                _ ->
                    g [] []

        Nothing ->
            g [] []


pathData : List { x : Float, y : Float } -> String
pathData pts =
    List.foldl
        (\pt acc ->
            let
                nx = floatToStr pt.x
                ny = floatToStr pt.y
            in
            acc ++ " " ++ (if acc == "" then "M" else "L") ++ " " ++ nx ++ "," ++ ny
        )
        ""
        pts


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
                                Just (yr, mo, dy) ->
                                    Just { x = toFloat (dateToDays yr mo dy), y = 0, date = me.date, result = me.result, hiveId = entry.hiveId }

                                Nothing ->
                                    Nothing
                        )
                        entry.measurements

                validPts = List.filterMap identity pts
                positivePts = List.filter (\p -> p.result > 0) validPts

                trend =
                    if List.length positivePts >= 2 then
                        Just (calcTrendCurve positivePts, calcDoublingWeeks positivePts)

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
        n = toFloat (List.length pts)
        sumX = List.sum (List.map .x pts)
        sumY = List.sum (List.map (\p -> safeLog p.result) pts)
        sumXY = List.sum (List.map2 (\p x -> p.x * safeLog x.result) pts pts)
        sumX2 = List.sum (List.map (\p -> p.x * p.x) pts)

        denom = n * sumX2 - sumX * sumX
    in
    if denom == 0 then
        []

    else
        let
            b = (n * sumXY - sumX * sumY) / denom
            a = (sumY - b * sumX) / n

            minX = Maybe.withDefault 0 (List.minimum (List.map .x pts))
            maxX = Maybe.withDefault 0 (List.maximum (List.map .x pts))
            step = (maxX - minX) / 10
        in
        List.map
            (\i ->
                let
                    x = minX + toFloat i * step
                    y = Basics.e ^ (a + b * x)
                in
                { x = x, y = y, date = "", result = y, hiveId = "" }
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
        n = toFloat (List.length pts)
        sumX = List.sum (List.map .x pts)
        sumY = List.sum (List.map (\p -> safeLog p.result) pts)
        sumXY = List.sum (List.map2 (\p x -> p.x * safeLog x.result) pts pts)
        sumX2 = List.sum (List.map (\p -> p.x * p.x) pts)

        denom = n * sumX2 - sumX * sumX
    in
    if denom == 0 then
        Nothing

    else
        let
            b = (n * sumXY - sumX * sumY) / denom
        in
        if b <= 0 then
            Nothing

        else
            Just (Basics.logBase Basics.e 2 / b / 7.0)


floatToStr : Float -> String
floatToStr f =
    String.fromFloat f


transformStr : Int -> Int -> String
transformStr l t =
    "translate(" ++ String.fromInt l ++ "," ++ String.fromInt t ++ ")"


strokeColor : ChartModel msg -> String
strokeColor model =
    if model.darkMode then "#ffffff" else "#333"

gridColor : ChartModel msg -> String
gridColor model =
    if model.darkMode then "#333" else "#e5e7eb"

axisColor : ChartModel msg -> String
axisColor model =
    if model.darkMode then "#9ca3af" else "#6b7280"

bgColor : ChartModel msg -> String
bgColor model =
    if model.darkMode then "#1e1b4b" else "#fef2f2"

borderColor : ChartModel msg -> String
borderColor model =
    if model.darkMode then "#4c1d95" else "#fecaca"

accentColor : ChartModel msg -> String
accentColor model =
    if model.darkMode then "#a78bfa" else "#2563eb"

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
