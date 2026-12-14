module QueenRearing.Dates exposing (DateParts, addCalendarDays, dateToDays, dayOfWeekFromDate, daysInMonthList, daysToDate, formatDate, isValidDateStr, parseDate)

import String


daysInMonthList : Int -> List Int
daysInMonthList y =
    let
        leap =
            (modBy 4 y == 0 && modBy 100 y /= 0) || (modBy 400 y == 0)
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


daysToDate : Int -> DateParts
daysToDate totalDays =
    let
        approxY =
            Basics.max 1 (totalDays // 365)

        findY yr =
            if dateToDays (yr + 1) 1 1 > totalDays then
                yr

            else
                findY (yr + 1)

        y =
            findY (approxY - 1)

        dayOfYear =
            totalDays - dateToDays y 1 1 + 1

        mList =
            daysInMonthList y

        cumDays =
            Tuple.second
                (List.foldl
                    (\x ( acc, res ) ->
                        let
                            newAcc =
                                acc + x
                        in
                        ( newAcc, res ++ [ newAcc ] )
                    )
                    ( 0, [] )
                    mList
                )

        findM mo lst prevCum =
            case lst of
                c :: rest ->
                    if dayOfYear <= c then
                        ( mo, dayOfYear - prevCum )

                    else
                        findM (mo + 1) rest c

                [] ->
                    ( 12, 31 )

        ( m, d ) =
            findM 1 cumDays 0
    in
    { year = y, month = m, day = d }


addCalendarDays : Int -> String -> String
addCalendarDays offset localDate =
    case String.split "-" (String.left 10 localDate) |> List.filterMap String.toInt of
        [ year, month, day ] ->
            let
                total =
                    dateToDays year month day + offset
            in
            if total < 1 then
                localDate

            else
                formatDate (daysToDate total)

        _ ->
            localDate


dayOfWeekFromDate : String -> Int
dayOfWeekFromDate localDate =
    case String.split "-" (String.left 10 localDate) |> List.filterMap String.toInt of
        [ year, month, day ] ->
            let
                total =
                    dateToDays year month day

                m =
                    modBy 7 total
            in
            if m == 0 then
                7

            else
                m

        _ ->
            1


type alias DateParts =
    { year : Int, month : Int, day : Int }


formatDate : DateParts -> String
formatDate date =
    String.padLeft 4 '0' (String.fromInt date.year)
        ++ "-"
        ++ String.padLeft 2 '0' (String.fromInt date.month)
        ++ "-"
        ++ String.padLeft 2 '0' (String.fromInt date.day)


parseDate : String -> Maybe DateParts
parseDate s =
    case String.split "-" (String.left 10 (String.trim s)) |> List.filterMap String.toInt of
        [ y, m, d ] ->
            if y > 0 && m >= 1 && m <= 12 && d >= 1 && d <= 31 then
                Just { year = y, month = m, day = d }

            else
                Nothing

        _ ->
            Nothing


isValidDateStr : String -> Bool
isValidDateStr s =
    parseDate s /= Nothing
