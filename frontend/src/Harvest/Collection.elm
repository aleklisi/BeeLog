module Harvest.Collection exposing
    ( Entry
    , buildNoteText
    , formatFrames
    , hasMarker
    , isHarvestNote
    , marker
    , parseNote
    , parseText
    , validateDate
    , validateFrames
    )

import Types.Helpers exposing (dateToDays, parseDate)
import Types.Language exposing (Language(..))
import Types.Note exposing (Note)


{-| Marker stored in the first line of every harvest (Miodobranie) action note.
-}
marker : String
marker =
    "[BeeLog akcja ula]"


type alias Entry =
    { date : String
    , frames : Int
    }


buildNoteText : { date : String, frames : Int, authorEmail : String } -> String
buildNoteText data =
    String.join "\n"
        [ marker
        , "[AKCJA] " ++ hiveActionLabel PL data.frames
        , "[DATA] " ++ data.date
        , "[RAMEK] " ++ String.fromInt data.frames
        , "[AUTOR] " ++ data.authorEmail
        ]


formatFrames : Int -> String
formatFrames frames =
    String.fromInt frames


hasMarker : String -> Bool
hasMarker text =
    text
        |> String.lines
        |> List.any (\line -> String.trim line == marker)


parseNote : Note -> Maybe Entry
parseNote note =
    parseText note.text


isHarvestNote : Note -> Bool
isHarvestNote note =
    hasMarker note.text
        && (String.contains "[AKCJA] Miodobranie" note.text || String.contains "[AKCJA] Honey harvest" note.text)


parseText : String -> Maybe Entry
parseText text =
    if not (hasMarker text) then
        Nothing

    else if not (String.contains "[AKCJA] Miodobranie" text || String.contains "[AKCJA] Honey harvest" text) then
        Nothing

    else
        let
            lines =
                String.lines text

            maybeDate =
                lines
                    |> List.filterMap dateFromLine
                    |> List.head

            maybeFrames =
                lines
                    |> List.filterMap framesFromLine
                    |> List.head
        in
        case ( maybeDate, maybeFrames ) of
            ( Just date, Just frames ) ->
                Just { date = date, frames = frames }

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


framesFromLine : String -> Maybe Int
framesFromLine line =
    let
        trimmed =
            String.trim line
    in
    if String.startsWith "[RAMEK]" trimmed then
        trimmed
            |> String.dropLeft (String.length "[RAMEK]")
            |> String.trim
            |> String.toInt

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
        Err "Podaj datę zbioru."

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
                                Err "Data zbioru nie może być w przyszłości."

                            else
                                Ok trimmed

                        Nothing ->
                            Ok trimmed


validateFrames : String -> Result String Int
validateFrames value =
    let
        normalized =
            String.trim value
    in
    if String.isEmpty normalized then
        Err "Podaj liczbę ramionek."

    else
        case String.toInt normalized of
            Nothing ->
                Err "Podaj prawidłową liczbę ramionek."

            Just frames ->
                if frames < 0 then
                    Err "Liczba ramionek nie może być ujemna."

                else
                    Ok frames


hiveActionLabel : Language -> Int -> String
hiveActionLabel language _ =
    case language of
        PL ->
            "Miodobranie"

        EN ->
            "Honey harvest"
