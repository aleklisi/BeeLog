module Varroa.Measurement exposing (Measurement, parseNote, formatNoteOsyp, formatNotePowder, calcOsypResult, calcPowderResult, dateDifference, marker)

import Types.Core
import Types.Note exposing (Note)
import Types.Helpers exposing (isValidWorkFrameDate)


marker : String
marker =
    "[BeeLog warroza v1]"


type alias Measurement =
    { date : String
    , result : Float
    }


parseNote : Note -> Maybe Measurement
parseNote note =
    let
        lines =
            String.lines note.text
                |> List.map String.trim

        field key =
            List.filterMap
                (\line ->
                    let
                        prefix =
                            "[" ++ key ++ "]"
                    in
                    if String.startsWith prefix line then
                        Just (String.trim (String.dropLeft (String.length prefix) line))

                    else
                        Nothing
                )
                lines
                |> List.head
                |> Maybe.withDefault ""

        method =
            field "METODA"

        date =
            case method of
                "osyp" ->
                    field "DATA-WYJECIA"

                "na100pszczol" ->
                    field "DATA"

                _ ->
                    ""

        result =
            String.replace "," "." (field "WYNIK")
                |> String.toFloat
    in
    if not (List.member marker lines) then
        Nothing

    else
        case ( method, date, result ) of
            ( "osyp", d, Just r ) ->
                if isValidWorkFrameDate d && r >= 0 then
                    Just { date = d, result = r }

                else
                    Nothing

            ( "na100pszczol", d, Just r ) ->
                if isValidWorkFrameDate d && r >= 0 then
                    Just { date = d, result = r }

                else
                    Nothing

            _ ->
                Nothing


formatNoteOsyp : String -> String -> Float -> Float -> String
formatNoteOsyp insertionDate removalDate miteCount dailyResult =
    marker
        ++ "\n[METODA] osyp"
        ++ "\n[DATA-WSADZENIA] "
        ++ insertionDate
        ++ "\n[DATA-WYJECIA] "
        ++ removalDate
        ++ "\n[DNI] "
        ++ String.fromInt (max 1 (dateDifference insertionDate removalDate))
        ++ "\n[ROZTOCZE] "
        ++ String.fromFloat miteCount
        ++ "\n[WYNIK] "
        ++ String.fromFloat dailyResult


formatNotePowder : String -> Int -> Float -> Float -> String
formatNotePowder date beeCount miteCount result =
    marker
        ++ "\n[METODA] na100pszczol"
        ++ "\n[DATA] "
        ++ date
        ++ "\n[PSZCZOLY] "
        ++ String.fromInt beeCount
        ++ "\n[ROZTOCZE] "
        ++ String.fromFloat miteCount
        ++ "\n[WYNIK] "
        ++ String.fromFloat result


calcOsypResult : Float -> Int -> Float
calcOsypResult miteCount days =
    if days <= 0 then
        0

    else
        miteCount / toFloat days


calcPowderResult : Float -> Int -> Float
calcPowderResult miteCount beeCount =
    if beeCount <= 0 then
        0

    else
        toFloat (ceiling (miteCount * 100.0 / toFloat beeCount))


dateDifference : String -> String -> Int
dateDifference fromDate toDate =
    case ( parseDateParts fromDate, parseDateParts toDate ) of
        ( Just ( fy, fm, fd ), Just ( ty, tm, td ) ) ->
            dateToDays ty tm td - dateToDays fy fm fd

        _ ->
            0


parseDateParts : String -> Maybe ( Int, Int, Int )
parseDateParts value =
    case String.split "-" value of
        [ y, m, d ] ->
            Maybe.map3 (\year month day -> ( year, month, day ))
                (String.toInt y)
                (String.toInt m)
                (String.toInt d)

        _ ->
            Nothing


dateToDays : Int -> Int -> Int -> Int
dateToDays y m d =
    let
        prevYears =
            y - 1

        leapYears =
            prevYears // 4 - prevYears // 100 + prevYears // 400

        daysInYears =
            prevYears * 365 + leapYears

        daysInPrevMonths =
            List.sum (List.take (m - 1) (daysInMonthList y))
    in
    daysInYears + daysInPrevMonths + d


daysInMonthList : Int -> List Int
daysInMonthList y =
    let
        leap =
            (modBy 4 y == 0 && modBy 100 y /= 0) || modBy 400 y == 0
    in
    [ 31
    , if leap then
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
