module Pollen.Collection exposing
    ( Collection
    , buildNoteText
    , formatGrams
    , hasMarker
    , isPollenNote
    , laterDate
    , marker
    , parseNote
    , parseText
    , validateDate
    , validateGrams
    )

import Types.Helpers exposing (dateToDays, parseDate)
import Types.Note exposing (Note)


{-| Marker stored in the first line of every pollen collection note.
-}
marker : String
marker =
    "[BeeLog pylek v1]"


type alias Collection =
    { date : String
    , grams : Float
    }


buildNoteText : { date : String, grams : Float, authorEmail : String } -> String
buildNoteText data =
    String.join "\n"
        [ marker
        , "[DATA] Data pobrania: " ++ data.date
        , "[ILOSC] Szacowana ilość: " ++ formatGrams data.grams ++ " g"
        , "[AUTOR] Autor: " ++ data.authorEmail
        ]


formatGrams : Float -> String
formatGrams grams =
    let
        rounded =
            (toFloat (round (grams * 10))) / 10

        asInt =
            round rounded

        base =
            if toFloat asInt == rounded then
                String.fromInt asInt

            else
                String.fromFloat rounded
    in
    String.replace "." "," base


laterDate : String -> String -> String
laterDate existing candidate =
    let
        normalizedExisting =
            String.left 10 (String.trim existing)

        normalizedCandidate =
            String.left 10 (String.trim candidate)
    in
    case ( parseDate normalizedExisting, parseDate normalizedCandidate ) of
        ( Just ( ey, em, ed ), Just ( cy, cm, cd ) ) ->
            if dateToDays cy cm cd >= dateToDays ey em ed then
                normalizedCandidate

            else
                normalizedExisting

        ( Nothing, Just _ ) ->
            normalizedCandidate

        _ ->
            normalizedExisting


hasMarker : String -> Bool
hasMarker text =
    text
        |> String.lines
        |> List.any (\line -> String.trim line == marker)


parseNote : Note -> Maybe Collection
parseNote note =
    parseText note.text


isPollenNote : Note -> Bool
isPollenNote note =
    hasMarker note.text


parseText : String -> Maybe Collection
parseText text =
    if not (hasMarker text) then
        Nothing

    else
        let
            lines =
                String.lines text

            maybeDate =
                lines
                    |> List.filterMap dateFromLine
                    |> List.head

            maybeGrams =
                lines
                    |> List.filterMap gramsFromLine
                    |> List.head
        in
        case ( maybeDate, maybeGrams ) of
            ( Just date, Just grams ) ->
                Just { date = date, grams = grams }

            _ ->
                Nothing


dateFromLine : String -> Maybe String
dateFromLine line =
    let
        trimmed =
            String.trim line
    in
    if String.startsWith "[DATA]" trimmed then
        trimmed
            |> String.dropLeft (String.length "[DATA]")
            |> String.words
            |> List.filterMap (\token -> Maybe.map (\_ -> stripTrailingPunctuation token) (parseDate token))
            |> List.head

    else
        Nothing


gramsFromLine : String -> Maybe Float
gramsFromLine line =
    let
        trimmed =
            String.trim line
    in
    if String.startsWith "[ILOSC]" trimmed then
        trimmed
            |> String.dropLeft (String.length "[ILOSC]")
            |> String.replace "," "."
            |> String.words
            |> List.filterMap String.toFloat
            |> List.head

    else
        Nothing


stripTrailingPunctuation : String -> String
stripTrailingPunctuation token =
    token
        |> String.replace "," ""
        |> String.replace ";" ""
        |> String.replace "." ""


{-| Returns an error key (Polish) that the view localizes.
-}
validateDate : String -> String -> Result String String
validateDate currentDate value =
    let
        trimmed =
            String.trim value
    in
    if String.isEmpty trimmed then
        Err "Podaj datę pobrania pyłku."

    else
        case parseDate trimmed of
            Nothing ->
                Err "Podaj prawidłową datę (RRRR-MM-DD)."

            Just ( year, month, day ) ->
                if year < 1900 || month < 1 || month > 12 || day < 1 || day > 31 then
                    Err "Podaj prawidłową datę (RRRR-MM-DD)."

                else
                    case parseDate (String.left 10 currentDate) of
                        Just ( cy, cm, cd ) ->
                            if dateToDays year month day > dateToDays cy cm cd then
                                Err "Data pobrania nie może być w przyszłości."

                            else
                                Ok trimmed

                        Nothing ->
                            Ok trimmed


validateGrams : String -> Result String Float
validateGrams value =
    let
        normalized =
            String.trim value |> String.replace "," "." |> String.replace " " ""
    in
    if String.isEmpty normalized then
        Err "Podaj ilość pobranego pyłku w gramach."

    else
        case String.toFloat normalized of
            Nothing ->
                Err "Podaj prawidłową ilość pyłku w gramach."

            Just grams ->
                if grams < 0 then
                    Err "Ilość pyłku nie może być ujemna."

                else
                    Ok grams
