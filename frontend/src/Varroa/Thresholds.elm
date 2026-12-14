module Varroa.Thresholds exposing (DraftRow, Levels, Thresholds, anchorsForYear, curvePoints, decode, defaults, draftFromThresholds, encode, isFiniteNumber, levelsFor, maxAlarmInRange, monthValue, months, parseDraft, thresholdsFromDraft, validate, valueAtDay)

import Json.Decode as Decode
import Json.Encode as Encode


type alias Levels =
    { safe : List Float
    , alarm : List Float
    }


type alias Thresholds =
    { osyp : Levels
    , na100pszczol : Levels
    }


type alias DraftRow =
    { month : Int
    , osypSafe : String
    , osypAlarm : String
    , powderSafe : String
    , powderAlarm : String
    }


months : List Int
months =
    List.range 3 11


defaults : Thresholds
defaults =
    { osyp =
        { safe = [ 0.5, 0.5, 0.5, 2, 2, 2, 0.5, 0.5, 0.5 ]
        , alarm = [ 1, 1, 1, 3, 3, 3, 1, 1, 1 ]
        }
    , na100pszczol =
        { safe = [ 1, 1, 1, 2, 2, 2, 1, 1, 1 ]
        , alarm = [ 1, 1, 1, 3, 3, 3, 2, 2, 2 ]
        }
    }


levelsFor : String -> Thresholds -> Levels
levelsFor method thresholds =
    if method == "na100pszczol" then
        thresholds.na100pszczol

    else
        thresholds.osyp


defaultLevelsFor : String -> Levels
defaultLevelsFor method =
    levelsFor method defaults


valueAtIndex : List Float -> Int -> Float -> Float
valueAtIndex values index fallback =
    case List.head (List.drop index values) of
        Just value ->
            if isFiniteNumber value && value >= 0 then
                value

            else
                fallback

        Nothing ->
            fallback


monthIndex : Int -> Int
monthIndex month =
    clamp 3 11 month - 3


monthValue : String -> String -> Int -> Thresholds -> Float
monthValue method_ level month thresholds =
    let
        levels =
            levelsFor method_ thresholds

        defLevels =
            defaultLevelsFor method_

        index =
            monthIndex month

        values =
            if level == "alarm" then
                levels.alarm

            else
                levels.safe

        defValues =
            if level == "alarm" then
                defLevels.alarm

            else
                defLevels.safe

        fallback =
            valueAtIndex defValues index 0
    in
    valueAtIndex values index fallback


isFiniteNumber : Float -> Bool
isFiniteNumber value =
    value == value && Basics.abs value <= 1.0e307


parseDraft : String -> Result String Float
parseDraft raw =
    let
        trimmed =
            String.trim raw
    in
    if trimmed == "" then
        Err "empty"

    else
        case String.toFloat (String.replace "," "." trimmed) of
            Nothing ->
                Err "invalid"

            Just value ->
                if not (isFiniteNumber value) then
                    Err "invalid"

                else if value < 0 then
                    Err "negative"

                else
                    Ok value


formatDraftValue : Bool -> Float -> String
formatDraftValue isEnglish value =
    let
        text =
            String.fromFloat value
    in
    if isEnglish then
        text

    else
        String.replace "." "," text


draftFromThresholds : Bool -> Thresholds -> List DraftRow
draftFromThresholds isEnglish thresholds =
    List.map
        (\month ->
            { month = month
            , osypSafe = formatDraftValue isEnglish (monthValue "osyp" "safe" month thresholds)
            , osypAlarm = formatDraftValue isEnglish (monthValue "osyp" "alarm" month thresholds)
            , powderSafe = formatDraftValue isEnglish (monthValue "na100pszczol" "safe" month thresholds)
            , powderAlarm = formatDraftValue isEnglish (monthValue "na100pszczol" "alarm" month thresholds)
            }
        )
        months


maxForMethod : String -> Float
maxForMethod method_ =
    if method_ == "na100pszczol" then
        100

    else
        1000


validate : Thresholds -> Result (List String) Thresholds
validate thresholds =
    let
        checkList method_ level values =
            let
                maxValue =
                    maxForMethod method_
            in
            if List.length values /= 9 then
                [ errorTag 3 method_ level "length" ]

            else
                List.indexedMap
                    (\index value ->
                        if not (isFiniteNumber value) then
                            Just (errorTag (index + 3) method_ level "invalid")
                        else if value < 0 then
                            Just (errorTag (index + 3) method_ level "negative")
                        else if value > maxValue then
                            Just (errorTag (index + 3) method_ level "range")
                        else
                            Nothing
                    )
                    values
                    |> List.filterMap identity

        safeAboveAlarm method_ =
            let
                levels =
                    levelsFor method_ thresholds
            in
            List.indexedMap
                (\index month ->
                    let
                        safe =
                            valueAtIndex levels.safe index 0
                        alarm =
                            valueAtIndex levels.alarm index 0
                    in
                    if safe > alarm then
                        Just (errorTag month method_ "both" "safeAboveAlarm")

                    else
                        Nothing
                )
                months
                |> List.filterMap identity

        errors =
            checkList "osyp" "safe" thresholds.osyp.safe
                ++ checkList "osyp" "alarm" thresholds.osyp.alarm
                ++ checkList "na100pszczol" "safe" thresholds.na100pszczol.safe
                ++ checkList "na100pszczol" "alarm" thresholds.na100pszczol.alarm
                ++ safeAboveAlarm "osyp"
                ++ safeAboveAlarm "na100pszczol"
    in
    if List.isEmpty errors then
        Ok thresholds

    else
        Err errors


errorTag : Int -> String -> String -> String -> String
errorTag month method_ level code =
    String.fromInt month ++ ":" ++ method_ ++ ":" ++ level ++ ":" ++ code


thresholdsFromDraft : List DraftRow -> Result (List String) Thresholds
thresholdsFromDraft rows =
    let
        collect field getter method_ level =
            List.map
                (\row ->
                    case parseDraft (getter row) of
                        Ok value ->
                            Ok value

                        Err code ->
                            Err (errorTag row.month method_ level code)
                )
                rows

        harvest : List (Result String Float) -> { values : List Float, errors : List String }
        harvest results =
            List.foldl
                (\result acc ->
                    case result of
                        Ok singleValue ->
                            { acc | values = acc.values ++ [ singleValue ], errors = acc.errors }

                        Err error ->
                            { acc | errors = acc.errors ++ [ error ] }
                )
                { values = [], errors = [] }
                results

        osypSafe =
            harvest (collect .osypSafe .osypSafe "osyp" "safe")

        osypAlarm =
            harvest (collect .osypAlarm .osypAlarm "osyp" "alarm")

        powderSafe =
            harvest (collect .powderSafe .powderSafe "na100pszczol" "safe")

        powderAlarm =
            harvest (collect .powderAlarm .powderAlarm "na100pszczol" "alarm")

        errors =
            osypSafe.errors ++ osypAlarm.errors ++ powderSafe.errors ++ powderAlarm.errors

        parsed =
            { osyp = { safe = osypSafe.values, alarm = osypAlarm.values }
            , na100pszczol = { safe = powderSafe.values, alarm = powderAlarm.values }
            }
    in
    if not (List.isEmpty errors) then
        Err errors

    else
        validate parsed


decode : Decode.Value -> Thresholds
decode value =
    { osyp =
        { safe = decodeLevel value "osyp" "safe" defaults.osyp.safe
        , alarm = decodeLevel value "osyp" "alarm" defaults.osyp.alarm
        }
    , na100pszczol =
        { safe = decodeLevel value "na100pszczol" "safe" defaults.na100pszczol.safe
        , alarm = decodeLevel value "na100pszczol" "alarm" defaults.na100pszczol.alarm
        }
    }


decodeLevel : Decode.Value -> String -> String -> List Float -> List Float
decodeLevel value method_ level fallbackValues =
    case Decode.decodeValue (Decode.field method_ (Decode.field level (Decode.list Decode.value))) value of
        Ok rawValues ->
            normalizeList fallbackValues
                (List.indexedMap
                    (\index raw ->
                        case decodeNumber raw of
                            Just number ->
                                if number >= 0 && isFiniteNumber number then
                                    number

                                else
                                    valueAtIndex fallbackValues index 0

                            Nothing ->
                                valueAtIndex fallbackValues index 0
                    )
                    rawValues
                )

        Err _ ->
            fallbackValues


decodeNumber : Decode.Value -> Maybe Float
decodeNumber value =
    case Decode.decodeValue (Decode.oneOf [ Decode.float, Decode.int |> Decode.map toFloat ]) value of
        Ok number ->
            Just number

        Err _ ->
            case Decode.decodeValue Decode.string value of
                Ok text ->
                    case parseDraft text of
                        Ok number ->
                            Just number

                        Err _ ->
                            Nothing

                Err _ ->
                    Nothing


normalizeList : List Float -> List Float -> List Float
normalizeList fallbackValues values =
    let
        padded =
            List.indexedMap (\index _ -> valueAtIndex values index (valueAtIndex fallbackValues index 0)) (List.range 0 8)
    in
    padded


encode : Thresholds -> Encode.Value
encode thresholds =
    let
        encodeLevels levels =
            Encode.object
                [ ( "safe", Encode.list Encode.float levels.safe )
                , ( "alarm", Encode.list Encode.float levels.alarm )
                ]
    in
    Encode.object
        [ ( "version", Encode.int 1 )
        , ( "osyp", encodeLevels thresholds.osyp )
        , ( "na100pszczol", encodeLevels thresholds.na100pszczol )
        ]


daysInMonth : Int -> List Int
daysInMonth year =
    let
        leap =
            (modBy 4 year == 0 && modBy 100 year /= 0) || modBy 400 year == 0
    in
    [ 31, (if leap then 29 else 28), 31, 30, 31, 30, 31, 31, 30, 31, 30, 31 ]


dateToDayNumber : Int -> Int -> Int -> Int
dateToDayNumber year month day =
    let
        prevYears =
            year - 1

        leapYears =
            prevYears // 4 - prevYears // 100 + prevYears // 400

        daysInPrevMonths =
            List.sum (List.take (month - 1) (daysInMonth year))
    in
    prevYears * 365 + leapYears + daysInPrevMonths + day


dayNumberToParts : Int -> ( Int, Int, Int )
dayNumberToParts totalDays =
    let
        approxYear =
            max 1 (totalDays // 365)

        findYear candidate =
            if dateToDayNumber (candidate + 1) 1 1 > totalDays then
                max 1 candidate

            else
                findYear (candidate + 1)

        year =
            findYear (approxYear - 1)

        dayOfYear =
            totalDays - dateToDayNumber year 1 1 + 1

        cumulative =
            List.foldl
                (\days acc ->
                    case acc of
                        [] ->
                            [ days ]

                        last :: _ ->
                            (last + days) :: acc
                )
                []
                (daysInMonth year)
                |> List.reverse

        findMonth currentMonth cumDays prevCum =
            case cumDays of
                current :: rest ->
                    if dayOfYear <= current then
                        ( currentMonth, dayOfYear - prevCum )

                    else
                        findMonth (currentMonth + 1) rest current

                [] ->
                    ( 12, 31 )

        ( month, day ) =
            findMonth 1 cumulative 0
    in
    ( year, month, day )


valueAtDay : String -> String -> Thresholds -> Int -> Float
valueAtDay method_ level thresholds dayNumber =
    let
        ( year, month, _ ) =
            dayNumberToParts dayNumber
    in
    if month <= 2 then
        monthValue method_ level 3 thresholds

    else if month == 12 then
        monthValue method_ level 11 thresholds

    else if month == 11 then
        monthValue method_ level 11 thresholds

    else
        let
            startDay =
                dateToDayNumber year month 1

            nextDay =
                dateToDayNumber year (month + 1) 1

            current =
                monthValue method_ level month thresholds

            next =
                monthValue method_ level (month + 1) thresholds

            span =
                toFloat (nextDay - startDay)

            progress =
                if span == 0 then
                    0

                else
                    toFloat (dayNumber - startDay) / span
        in
        current + (next - current) * progress


anchorsForYear : String -> String -> Thresholds -> Int -> List ( Int, Float )
anchorsForYear method_ level thresholds year =
    let
        monthAnchors =
            List.map
                (\month -> ( dateToDayNumber year month 1, monthValue method_ level month thresholds ))
                months

        marchValue =
            monthValue method_ level 3 thresholds

        novemberValue =
            monthValue method_ level 11 thresholds
    in
    ( dateToDayNumber year 1 1, marchValue )
        :: monthAnchors
        ++ [ ( dateToDayNumber year 12 31, novemberValue ) ]


curvePoints : String -> String -> Thresholds -> Int -> Int -> List ( Int, Float )
curvePoints method_ level thresholds xMin xMax =
    let
        ( startYear, _, _ ) =
            dayNumberToParts xMin

        ( endYear, _, _ ) =
            dayNumberToParts xMax

        anchors =
            List.concatMap (anchorsForYear method_ level thresholds) (List.range startYear endYear)

        inside =
            List.filter (\( day, _ ) -> day > xMin && day < xMax) anchors
    in
    if xMin == xMax then
        [ ( xMin, valueAtDay method_ level thresholds xMin ) ]

    else
        ( xMin, valueAtDay method_ level thresholds xMin )
            :: inside
            ++ [ ( xMax, valueAtDay method_ level thresholds xMax ) ]


maxAlarmInRange : String -> Thresholds -> Int -> Int -> Float
maxAlarmInRange method_ thresholds xMin xMax =
    let
        points =
            curvePoints method_ "alarm" thresholds xMin xMax

        values =
            List.map Tuple.second points
    in
    Maybe.withDefault 0 (List.maximum values)
