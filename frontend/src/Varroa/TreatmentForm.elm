module Varroa.TreatmentForm exposing
    ( FormErrors
    , FormInput
    , ParsedTreatment
    , TreatmentType(..)
    , ValidatedTreatment
    , allTreatmentTypes
    , amountUnit
    , appendStripsRemovedDate
    , buildNoteText
    , emptyErrors
    , formatAmount
    , hasErrors
    , hasMarker
    , isTreatmentNote
    , marker
    , overdueStripsTreatments
    , parseNote
    , parseText
    , treatmentTypeFromString
    , treatmentTypeKey
    , treatmentTypeLabel
    , usesDateRange
    , validateForm
    )

import Types.Note exposing (Note)


parseDate : String -> Maybe ( Int, Int, Int )
parseDate str =
    case String.split "-" (String.trim str) of
        [ yStr, mStr, dStr ] ->
            if String.length yStr == 4 && String.length mStr == 2 && String.length dStr == 2 then
                case ( String.toInt yStr, String.toInt mStr, String.toInt dStr ) of
                    ( Just y, Just m, Just d ) ->
                        let
                            maxDays =
                                List.drop (m - 1) (daysInMonthList y)
                                    |> List.head
                                    |> Maybe.withDefault 0
                        in
                        if y >= 1900 && m >= 1 && m <= 12 && d >= 1 && d <= maxDays then
                            Just ( y, m, d )

                        else
                            Nothing

                    _ ->
                        Nothing

            else
                Nothing

        _ ->
            Nothing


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


type TreatmentType
    = Apiwarol
    | OxalicAcid
    | FormicAcid
    | Strips


type alias FormInput =
    { treatmentType : TreatmentType
    , dateFrom : String
    , dateTo : String
    , amount : String
    }


type alias FormErrors =
    { dateFrom : Maybe String
    , dateTo : Maybe String
    , amount : Maybe String
    }


type alias ValidatedTreatment =
    { treatmentType : TreatmentType
    , dateFrom : String
    , dateTo : Maybe String
    , amount : Maybe Float
    , unit : Maybe String
    }


type alias ParsedTreatment =
    { treatmentType : TreatmentType
    , dateFrom : String
    , dateTo : Maybe String
    , amount : Maybe Float
    , unit : Maybe String
    , stripsRemoved : Bool
    , stripsRemovedDate : String
    }


marker : String
marker =
    "[BeeLog leczenie v1]"


allTreatmentTypes : List TreatmentType
allTreatmentTypes =
    [ Apiwarol
    , OxalicAcid
    , FormicAcid
    , Strips
    ]


emptyErrors : FormErrors
emptyErrors =
    { dateFrom = Nothing
    , dateTo = Nothing
    , amount = Nothing
    }


hasErrors : FormErrors -> Bool
hasErrors errors =
    errors.dateFrom /= Nothing || errors.dateTo /= Nothing || errors.amount /= Nothing


treatmentTypeKey : TreatmentType -> String
treatmentTypeKey treatmentType =
    case treatmentType of
        Apiwarol ->
            "apiwarol"

        OxalicAcid ->
            "oxalic_acid"

        FormicAcid ->
            "formic_acid"

        Strips ->
            "strips"


treatmentTypeFromString : String -> Maybe TreatmentType
treatmentTypeFromString raw =
    case String.toLower (String.trim raw) of
        "apiwarol" ->
            Just Apiwarol

        "odymianie apiwarolem" ->
            Just Apiwarol

        "oxalic_acid" ->
            Just OxalicAcid

        "sublimacja kwasu szczawiowego" ->
            Just OxalicAcid

        "formic_acid" ->
            Just FormicAcid

        "odparowywanie kwasu mrówkowego" ->
            Just FormicAcid

        "strips" ->
            Just Strips

        "zastosowanie pasków" ->
            Just Strips

        _ ->
            Nothing


treatmentTypeLabel : Bool -> TreatmentType -> String
treatmentTypeLabel english treatmentType =
    case treatmentType of
        Apiwarol ->
            if english then
                "Apiwarol fumigation"

            else
                "Odymianie Apiwarolem"

        OxalicAcid ->
            if english then
                "Oxalic acid sublimation"

            else
                "Sublimacja kwasu szczawiowego"

        FormicAcid ->
            if english then
                "Formic acid evaporation"

            else
                "Odparowywanie kwasu mrówkowego"

        Strips ->
            if english then
                "Application of strips"

            else
                "Zastosowanie pasków"


usesDateRange : TreatmentType -> Bool
usesDateRange treatmentType =
    case treatmentType of
        FormicAcid ->
            True

        Strips ->
            True

        Apiwarol ->
            False

        OxalicAcid ->
            False


amountUnit : TreatmentType -> Maybe String
amountUnit treatmentType =
    case treatmentType of
        OxalicAcid ->
            Just "g"

        FormicAcid ->
            Just "ml"

        Apiwarol ->
            Nothing

        Strips ->
            Nothing


validateForm : Bool -> FormInput -> Result FormErrors ValidatedTreatment
validateForm english input =
    let
        trimmedFrom =
            String.trim input.dateFrom

        trimmedTo =
            String.trim input.dateTo

        parsedFrom =
            parseDate trimmedFrom

        dateFromError =
            case parsedFrom of
                Just _ ->
                    Nothing

                Nothing ->
                    Just
                        (if english then
                            "Enter a valid date (YYYY-MM-DD)."

                         else
                            "Podaj poprawną datę (RRRR-MM-DD)."
                        )

        ( validDateTo, dateToError ) =
            if usesDateRange input.treatmentType then
                case ( parsedFrom, parseDate trimmedTo ) of
                    ( Just ( fy, fm, fd ), Just ( ty, tm, td ) ) ->
                        if dateToDays ty tm td < dateToDays fy fm fd then
                            ( Nothing
                            , Just
                                (if english then
                                    "End date cannot be earlier than start date."

                                 else
                                    "Data do nie może być wcześniejsza niż data od."
                                )
                            )

                        else
                            ( Just trimmedTo, Nothing )

                    ( Nothing, Just _ ) ->
                        ( Just trimmedTo, Nothing )

                    ( _, Nothing ) ->
                        ( Nothing
                        , Just
                            (if english then
                                "Enter a valid end date (YYYY-MM-DD)."

                             else
                                "Podaj poprawną datę do (RRRR-MM-DD)."
                            )
                        )

            else
                ( Nothing, Nothing )

        ( validAmount, validUnit, amountError ) =
            case amountUnit input.treatmentType of
                Just unit ->
                    let
                        normalized =
                            String.replace "," "." (String.trim input.amount)
                    in
                    case String.toFloat normalized of
                        Just val ->
                            if val > 0 then
                                ( Just val, Just unit, Nothing )

                            else
                                ( Nothing
                                , Just unit
                                , Just
                                    (if english then
                                        "Enter a positive amount (> 0)."

                                     else
                                        "Podaj dodatnią ilość środka (> 0)."
                                    )
                                )

                        Nothing ->
                            ( Nothing
                            , Just unit
                            , Just
                                (if english then
                                    "Enter a positive amount (> 0)."

                                 else
                                    "Podaj dodatnią ilość środka (> 0)."
                                )
                            )

                Nothing ->
                    ( Nothing, Nothing, Nothing )

        errors =
            { dateFrom = dateFromError
            , dateTo = dateToError
            , amount = amountError
            }
    in
    if hasErrors errors then
        Err errors

    else
        Ok
            { treatmentType = input.treatmentType
            , dateFrom = trimmedFrom
            , dateTo = validDateTo
            , amount = validAmount
            , unit = validUnit
            }


formatAmount : Float -> String
formatAmount value =
    let
        rounded =
            toFloat (round (value * 100)) / 100

        asInt =
            round rounded
    in
    if toFloat asInt == rounded then
        String.fromInt asInt

    else
        String.fromFloat rounded


buildNoteText : ValidatedTreatment -> String
buildNoteText treatment =
    let
        header =
            [ marker
            , "[ZABIEG] " ++ treatmentTypeLabel False treatment.treatmentType
            , "[TYP] " ++ treatmentTypeKey treatment.treatmentType
            ]

        dates =
            case treatment.dateTo of
                Just dateTo ->
                    [ "[DATA-OD] " ++ treatment.dateFrom
                    , "[DATA-DO] " ++ dateTo
                    ]

                Nothing ->
                    [ "[DATA] " ++ treatment.dateFrom ]

        amountLines =
            case ( treatment.amount, treatment.unit ) of
                ( Just amount, Just unit ) ->
                    [ "[ILOSC] " ++ formatAmount amount ++ " " ++ unit ]

                _ ->
                    []
    in
    String.join "\n" (header ++ dates ++ amountLines)


appendStripsRemovedDate : String -> String -> String
appendStripsRemovedDate removedDate text =
    let
        cleanedLines =
            text
                |> String.lines
                |> List.filter (\line -> not (String.startsWith "[DATA-WYJECIA]" (String.trim line)))
    in
    String.join "\n" (cleanedLines ++ [ "[DATA-WYJECIA] " ++ String.trim removedDate ])


hasMarker : String -> Bool
hasMarker text =
    text
        |> String.lines
        |> List.any (\line -> String.trim line == marker)


isTreatmentNote : Note -> Bool
isTreatmentNote note =
    hasMarker note.text || List.any (\tag -> String.toLower (String.trim tag) == "leczenie") note.tags


parseNote : Note -> Maybe ParsedTreatment
parseNote note =
    case parseText note.text of
        Just parsed ->
            let
                removedDate =
                    if String.trim note.stripsRemovedDate /= "" then
                        String.trim note.stripsRemovedDate

                    else
                        parsed.stripsRemovedDate

                removed =
                    note.stripsRemoved || parsed.stripsRemoved || removedDate /= ""
            in
            Just
                { parsed
                    | stripsRemoved = removed
                    , stripsRemovedDate = removedDate
                }

        Nothing ->
            Nothing


parseText : String -> Maybe ParsedTreatment
parseText text =
    if not (hasMarker text) then
        Nothing

    else
        let
            lines =
                String.lines text
                    |> List.map String.trim

            fieldValue prefix =
                lines
                    |> List.filterMap
                        (\line ->
                            if String.startsWith prefix line then
                                Just (String.trim (String.dropLeft (String.length prefix) line))

                            else
                                Nothing
                        )
                    |> List.head

            maybeType =
                case fieldValue "[TYP]" of
                    Just rawType ->
                        treatmentTypeFromString rawType

                    Nothing ->
                        fieldValue "[ZABIEG]"
                            |> Maybe.andThen treatmentTypeFromString

            maybeDateFrom =
                case fieldValue "[DATA-OD]" of
                    Just d ->
                        Just d

                    Nothing ->
                        fieldValue "[DATA]"

            maybeDateTo =
                fieldValue "[DATA-DO]"

            ( parsedAmount, parsedUnit ) =
                case fieldValue "[ILOSC]" of
                    Just raw ->
                        let
                            parts =
                                String.words (String.replace "," "." raw)
                        in
                        case parts of
                            numStr :: unitStr :: _ ->
                                ( String.toFloat numStr, Just unitStr )

                            numStr :: [] ->
                                ( String.toFloat numStr, Nothing )

                            _ ->
                                ( Nothing, Nothing )

                    Nothing ->
                        ( Nothing, Nothing )

            removedDate =
                fieldValue "[DATA-WYJECIA]" |> Maybe.withDefault ""
        in
        case ( maybeType, maybeDateFrom ) of
            ( Just treatmentType, Just dateFrom ) ->
                if parseDate dateFrom == Nothing then
                    Nothing

                else
                    Just
                        { treatmentType = treatmentType
                        , dateFrom = dateFrom
                        , dateTo =
                            maybeDateTo
                                |> Maybe.andThen
                                    (\d ->
                                        if parseDate d /= Nothing then
                                            Just d

                                        else
                                            Nothing
                                    )
                        , amount = parsedAmount
                        , unit =
                            case parsedUnit of
                                Just u ->
                                    Just u

                                Nothing ->
                                    amountUnit treatmentType
                        , stripsRemoved = removedDate /= ""
                        , stripsRemovedDate = removedDate
                        }

            _ ->
                Nothing


overdueStripsTreatments : String -> List Note -> List ParsedTreatment
overdueStripsTreatments currentDate notes =
    case parseDate (String.trim currentDate) of
        Just ( cy, cm, cd ) ->
            let
                currentDays =
                    dateToDays cy cm cd
            in
            notes
                |> List.filterMap parseNote
                |> List.filter
                    (\treatment ->
                        treatment.treatmentType
                            == Strips
                            && not treatment.stripsRemoved
                            && (case treatment.dateTo |> Maybe.andThen parseDate of
                                    Just ( ty, tm, td ) ->
                                        currentDays > dateToDays ty tm td

                                    Nothing ->
                                        False
                               )
                    )

        Nothing ->
            []
