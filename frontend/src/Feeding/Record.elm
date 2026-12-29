module Feeding.Record exposing (..)


import Dict


type alias FeedingFormInput =
    { date : String
    , feedType : String
    , amount : String
    , unit : String
    , note : String
    }


type alias WinteringFormInput =
    { date : String
    , season : String
    , status : String
    , strength : String
    , cleansingFlightDate : String
    , lossReason : String
    , note : String
    }


type alias FeedingRecord =
    { date : String
    , feedType : String
    , amount : Float
    , unit : String
    , season : String
    , note : String
    }


type alias WinteringRecord =
    { date : String
    , season : String
    , status : String
    , strength : Maybe Int
    , cleansingFlightDate : Maybe String
    , lossReason : Maybe String
    , note : String
    }


type alias HiveRef =
    { id : String
    , name : String
    }


type alias FeedingTotals =
    { totalLiters : Float
    , totalKg : Float
    , count : Int
    }


type alias HiveFeedingTotal =
    { hive : HiveRef
    , totalLiters : Float
    , totalKg : Float
    , count : Int
    }


type alias WinteringCounts =
    { survived : Int
    , lost : Int
    , totalEvaluated : Int
    , lossPercent : Float
    }


type alias HiveWintering =
    { hive : HiveRef
    , latest : Maybe WinteringRecord
    }


type alias SummaryRow =
    { hive : HiveRef
    , totalLiters : Float
    , totalKg : Float
    , feedingCount : Int
    , latestWintering : Maybe WinteringRecord
    }


feedingTypes : List String
feedingTypes =
    [ "Syrop 3:2", "Syrop 1:1", "Inwert", "Ciasto", "Inny" ]


winteringStatuses : List String
winteringStatuses =
    [ "przygotowanie", "obserwowana", "przezimowala", "strata_zimowa"]


outcomeStatuses : List String
outcomeStatuses =
    [ "przezimowala", "strata_zimowa"]


isFeedingType : String -> Bool
isFeedingType value =
    List.member value feedingTypes


isWinteringStatus : String -> Bool
isWinteringStatus value =
    List.member value winteringStatuses


isValidDate : String -> Bool
isValidDate value =
    let
        parts =
            String.split "-" value

        isDigits s =
            String.length s > 0 && (String.toList s |> List.all Char.isDigit)
    in
    case parts of
        [ year, month, day ] ->
            if String.length year /= 4 || String.length month /= 2 || String.length day /= 2 || not (isDigits year && isDigits month && isDigits day) then
                False

            else
                let
                    y = String.toInt year |> Maybe.withDefault 0
                    m = String.toInt month |> Maybe.withDefault 0
                    d = String.toInt day |> Maybe.withDefault 0
                    leapYear = modBy 400 y == 0 || (modBy 4 y == 0 && modBy 100 y /= 0)
                    daysInMonth =
                        case m of
                            2 -> if leapYear then 29 else 28
                            4 -> 30
                            6 -> 30
                            9 -> 30
                            11 -> 30
                            1 -> 31
                            3 -> 31
                            5 -> 31
                            7 -> 31
                            8 -> 31
                            10 -> 31
                            12 -> 31
                            _ -> 0
                in
                d >= 1 && d <= daysInMonth

        _ ->
            False


isValidAmount : String -> Bool
isValidAmount value =
    case String.toFloat (String.trim value) of
        Just amount ->
            amount > 0

        Nothing ->
            False


isValidStrength : String -> Bool
isValidStrength value =
    case String.toInt value of
        Just strength ->
            strength >= 1 && strength <= 5

        Nothing ->
            False


parseAmount : String -> Maybe Float
parseAmount value =
    String.trim value |> String.toFloat


fieldValue : String -> String -> Maybe String
fieldValue key text =
    let
        prefix =
            "[" ++ key ++ "]"
    in
    text
        |> String.lines
        |> List.filter (String.startsWith prefix)
        |> List.head
        |> Maybe.map (\line -> String.trim (String.dropLeft (String.length prefix) line))


optionalField : String -> String -> Maybe String
optionalField key text =
    case fieldValue key text of
        Just value ->
            if String.isEmpty value then
                Nothing

            else
                Just value

        Nothing ->
            Nothing


optionalInt : Maybe String -> Maybe Int
optionalInt value =
    value |> Maybe.andThen String.toInt


optionalString : Maybe String -> Maybe String
optionalString value =
    case value of
        Just raw ->
            if String.isEmpty (String.trim raw) then
                Nothing

            else
                Just (String.trim raw)

        Nothing ->
            Nothing


parseFeedingNote : String -> Maybe FeedingRecord
parseFeedingNote text =
    let
        trimmed =
            String.trim text
    in
    if String.startsWith "[BeeLog karmienie v1]" trimmed then
        let
            date =
                fieldValue "DATA" trimmed

            feedType =
                fieldValue "TYP" trimmed

            amount =
                fieldValue "ILOSC" trimmed |> Maybe.andThen parseAmount

            unit =
                fieldValue "JEDNOSTKA" trimmed

            season =
                fieldValue "SEZON" trimmed |> Maybe.withDefault ""

            note =
                fieldValue "UWAGI" trimmed |> Maybe.withDefault ""
        in
        case ( date, feedType ) of
            ( Just d, Just f ) ->
                case ( amount, unit ) of
                    ( Just a, Just u ) ->
                        if isValidDate d && isFeedingType f && (u == "l" || u == "kg") && a > 0 then
                            Just { date = d, feedType = f, amount = a, unit = u, season = season, note = note }

                        else
                            Nothing

                    _ ->
                        Nothing

            _ ->
                Nothing

    else
        Nothing


parseWinteringNote : String -> Maybe WinteringRecord
parseWinteringNote text =
    let
        trimmed =
            String.trim text
    in
    if String.startsWith "[BeeLog zimowla v1]" trimmed then
        let
            date =
                fieldValue "DATA" trimmed

            season =
                fieldValue "SEZON" trimmed |> Maybe.withDefault ""

            status =
                fieldValue "STATUS" trimmed

            strength =
                fieldValue "SILA" trimmed |> optionalInt

            cleansingFlightDate =
                fieldValue "OBLOT" trimmed |> optionalString

            lossReason =
                fieldValue "PRZYCZYNA" trimmed |> optionalString

            note =
                fieldValue "UWAGI" trimmed |> Maybe.withDefault ""
        in
        case ( date, status ) of
            ( Just d, Just st ) ->
                if isValidDate d && isWinteringStatus st && season /= "" then
                    Just
                        { date = d
                        , season = season
                        , status = st
                        , strength = strength
                        , cleansingFlightDate = cleansingFlightDate
                        , lossReason = lossReason
                        , note = note
                        }

                else
                    Nothing

            _ ->
                Nothing

    else
        Nothing


formatNumber : Float -> String
formatNumber value =
    let
        rounded =
            toFloat (round (value * 100)) / 100
    in
    String.fromFloat rounded


formatFeedingNote : FeedingRecord -> String
formatFeedingNote record =
    String.join "\n"
        [ "[BeeLog karmienie v1]"
        , "[DATA] " ++ record.date
        , "[TYP] " ++ record.feedType
        , "[ILOSC] " ++ formatNumber record.amount
        , "[JEDNOSTKA] " ++ record.unit
        , "[SEZON] " ++ record.season
        , "[UWAGI] " ++ record.note
        ]


formatWinteringNote : WinteringRecord -> String
formatWinteringNote record =
    String.join "\n"
        [ "[BeeLog zimowla v1]"
        , "[DATA] " ++ record.date
        , "[SEZON] " ++ record.season
        , "[STATUS] " ++ record.status
        , "[SILA] " ++ (record.strength |> Maybe.map String.fromInt |> Maybe.withDefault "")
        , "[OBLOT] " ++ (record.cleansingFlightDate |> Maybe.withDefault "")
        , "[PRZYCZYNA] " ++ (record.lossReason |> Maybe.withDefault "")
        , "[UWAGI] " ++ record.note
        ]


feedingSeasonForDate : String -> String
feedingSeasonForDate date =
    String.left 4 date


feedingSeasonBounds : String -> ( String, String )
feedingSeasonBounds season =
    if String.length season == 4 then
        ( season ++ "-01-01", season ++ "-12-31" )

    else
        ( "", "" )


effectiveFeedingSeason : String -> String -> String
effectiveFeedingSeason season currentDate =
    if String.trim season == "" then
        String.left 4 currentDate

    else
        season


effectiveWinteringSeason : String -> String -> String
effectiveWinteringSeason season currentDate =
    if String.trim season == "" then
        defaultWinteringSeason currentDate

    else
        season


winteringSeasonForDate : String -> String
winteringSeasonForDate date =
    let
        parts = String.split "-" date
    in
    case parts of
        [ yearText, monthText, _ ] ->
            let
                year = String.toInt yearText |> Maybe.withDefault 0
                month = String.toInt monthText |> Maybe.withDefault 1
            in
            if month >= 9 then
                String.fromInt year ++ "/" ++ String.fromInt (year + 1)

            else
                String.fromInt (year - 1) ++ "/" ++ String.fromInt year

        _ ->
            ""


defaultWinteringSeason : String -> String
defaultWinteringSeason currentDate =
    let
        parts =
            String.split "-" currentDate
    in
    case parts of
        [ year, month, _ ] ->
            let
                yearInt =
                    String.toInt year |> Maybe.withDefault 0

                monthInt =
                    String.toInt month |> Maybe.withDefault 1
            in
            if monthInt >= 9 then
                String.fromInt yearInt ++ "/" ++ String.fromInt (yearInt + 1)

            else
                String.fromInt (yearInt - 1) ++ "/" ++ String.fromInt yearInt

        _ ->
            String.fromInt (String.toInt currentDate |> Maybe.withDefault 0) ++ "/0000"


feedingTotals : String -> String -> String -> List FeedingRecord -> FeedingTotals
feedingTotals season dateFrom dateTo records =
    let
        selected =
            records
                |> List.filter (\record ->
                    -- Feeding totals are calendar-year totals. Use the entry date
                    -- as the source of truth so an old or edited SEZON field
                    -- cannot carry last year's feed into this year's total.
                    feedingSeasonForDate record.date == season
                        && (dateFrom == "" || record.date >= dateFrom)
                        && (dateTo == "" || record.date <= dateTo)
                )
        liters =
            selected |> List.map (\record -> if record.unit == "l" then record.amount else 0) |> List.sum
        kilograms =
            selected |> List.map (\record -> if record.unit == "kg" then record.amount else 0) |> List.sum
    in
    { totalLiters = liters, totalKg = kilograms, count = List.length selected }


feedingTotalsPerHive : String -> String -> String -> List ( HiveRef, List FeedingRecord ) -> List HiveFeedingTotal
feedingTotalsPerHive season dateFrom dateTo entries =
    entries
        |> List.map (\( hive, records ) ->
            let
                totals =
                    feedingTotals season dateFrom dateTo records
            in
            { hive = hive, totalLiters = totals.totalLiters, totalKg = totals.totalKg, count = totals.count }
        )


latestWinteringForSeason : String -> String -> String -> List WinteringRecord -> Maybe WinteringRecord
latestWinteringForSeason season dateFrom dateTo records =
    records
        |> List.filter (\record ->
            record.season == season
                && (dateFrom == "" || record.date >= dateFrom)
                && (dateTo == "" || record.date <= dateTo)
        )
        |> List.sortBy .date
        |> List.reverse
        |> List.head


winteringPerHive : String -> String -> String -> List ( HiveRef, List WinteringRecord ) -> List HiveWintering
winteringPerHive season dateFrom dateTo entries =
    entries
        |> List.map (\( hive, records ) ->
            { hive = hive, latest = latestWinteringForSeason season dateFrom dateTo records }
        )


isOutcomeStatus : String -> Bool
isOutcomeStatus status =
    List.member status outcomeStatuses


winteringCounts : List HiveWintering -> WinteringCounts
winteringCounts hives =
    let
        evaluated =
            hives |> List.filter (\entry -> entry.latest |> Maybe.map .status |> Maybe.map isOutcomeStatus |> Maybe.withDefault False)

        survived =
            evaluated |> List.filter (\entry -> (entry.latest |> Maybe.map .status) == Just "przezimowala") |> List.length

        lost =
            evaluated |> List.filter (\entry -> (entry.latest |> Maybe.map .status) == Just "strata_zimowa") |> List.length
    in
    { survived = survived, lost = lost, totalEvaluated = survived + lost, lossPercent = lossPercent lost (survived + lost) }


lossPercent : Int -> Int -> Float
lossPercent lost total =
    if total == 0 then
        0

    else
        toFloat lost / toFloat total * 100


buildSummaryRows : String -> String -> String -> String -> List HiveRef -> List ( HiveRef, List FeedingRecord ) -> List ( HiveRef, List WinteringRecord ) -> List SummaryRow
buildSummaryRows feedingSeason feedingFrom feedingTo winteringSeason hives feedingEntries winteringEntries =
    let
        feedingTotalsByHive =
            feedingTotalsPerHive feedingSeason feedingFrom feedingTo feedingEntries

        winteringByHive =
            winteringPerHive winteringSeason feedingFrom feedingTo winteringEntries

        feedingMap =
            Dict.fromList (List.map (\entry -> ( entry.hive.id, entry )) feedingTotalsByHive)

        winteringMap =
            Dict.fromList (List.map (\entry -> ( entry.hive.id, entry )) winteringByHive)
    in
    hives
        |> List.map
            (\hive ->
                let
                    feeding =
                        Dict.get hive.id feedingMap |> Maybe.withDefault { hive = hive, totalLiters = 0, totalKg = 0, count = 0 }

                    wintering =
                        Dict.get hive.id winteringMap |> Maybe.withDefault { hive = hive, latest = Nothing }
                in
                { hive = hive
                , totalLiters = feeding.totalLiters
                , totalKg = feeding.totalKg
                , feedingCount = feeding.count
                , latestWintering = wintering.latest
                }
            )


csvCell : String -> String
csvCell value =
    let
        needsQuotes =
            String.contains ";" value || String.contains "\"" value || String.contains "\n" value || String.contains "\r" value
    in
    if needsQuotes then
        "\"" ++ String.replace "\"" "\"\"" value ++ "\""

    else
        value


statusLabel : Bool -> String -> String
statusLabel isEnglish status =
    if isEnglish then
        case status of
            "przygotowanie" ->
                "Preparation"

            "obserwowana" ->
                "Observed"

            "przezimowala" ->
                "Survived"

            "strata_zimowa" ->
                "Winter loss"

            _ ->
                status

    else
        case status of
            "przygotowanie" ->
                "Przygotowanie"

            "obserwowana" ->
                "Obserwowana"

            "przezimowala" ->
                "Przezimowała"

            "strata_zimowa" ->
                "Strata zimowa"

            _ ->
                status


csvRow : Bool -> SummaryRow -> List String
csvRow isEnglish row =
    let
        latest =
            row.latestWintering
    in
    [ row.hive.name
    , formatNumber row.totalLiters
    , formatNumber row.totalKg
    , String.fromInt row.feedingCount
    , latest |> Maybe.map .status |> Maybe.map (statusLabel isEnglish) |> Maybe.withDefault ""
    , latest |> Maybe.map .strength |> Maybe.andThen identity |> Maybe.map String.fromInt |> Maybe.withDefault ""
    , latest |> Maybe.map .cleansingFlightDate |> Maybe.andThen identity |> Maybe.withDefault ""
    , latest |> Maybe.map .lossReason |> Maybe.andThen identity |> Maybe.withDefault ""
    ]


feedingWinteringCsv : Bool -> List SummaryRow -> String
feedingWinteringCsv isEnglish rows =
    let
        header =
            if isEnglish then
                [ "Hive", "Feeding (l)", "Feeding (kg)", "Feeding count", "Latest wintering status", "Strength (1-5)", "Cleansing flight date", "Loss reason" ]

            else
                [ "Ul", "Karmienie (l)", "Karmienie (kg)", "Liczba karmień", "Ostatni status zimowli", "Siła (1-5)", "Data oblotu", "Przyczyna straty" ]

        lines =
            header :: List.map (csvRow isEnglish) rows
    in
    "\u{FEFF}"
        ++ (lines
                |> List.map (List.map csvCell >> String.join ";")
                |> String.join "\r\n"
           )
        ++ "\r\n"
