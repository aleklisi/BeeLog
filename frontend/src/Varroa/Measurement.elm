module Varroa.Measurement exposing (Measurement, parseNote, formatNoteOsyp, formatNotePowder, calcOsypResult, calcPowderResult, marker)

import Types.Core exposing (Note)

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
        text =
            note.text

        markerIndex =
            String.indices marker text
                |> List.head
                |> Maybe.withDefault (-1)

        result =
            if markerIndex < 0 then
                Nothing

            else
                let
                    payload =
                        String.dropLeft (markerIndex + String.length marker) text
                in
                parsePayload payload
    in
    result


parsePayload : String -> Maybe Measurement
parsePayload payload =
    let
        pairs =
            String.split ";" payload
            |> List.map (String.trim >> String.split ":")
            |> List.filter (\p -> List.length p == 2)
            |> List.map (\p -> ( List.head p |> Maybe.withDefault "", List.head (List.drop 1 p) |> Maybe.withDefault "" ))

        method =
            List.filter (\( k, _ ) -> k == "metoda") pairs
            |> List.head
            |> Maybe.map Tuple.second
            |> Maybe.withDefault ""

        date =
            case method of
                "osyp" ->
                    List.filter (\( k, _ ) -> k == "wyjecie") pairs
                        |> List.head
                        |> Maybe.map Tuple.second
                        |> Maybe.withDefault ""

                "na100pszczol" ->
                    List.filter (\( k, _ ) -> k == "data") pairs
                        |> List.head
                        |> Maybe.map Tuple.second
                        |> Maybe.withDefault ""

                _ ->
                    ""

        resultStr =
            List.filter (\( k, _ ) -> k == "wynik") pairs
                |> List.head
                |> Maybe.map Tuple.second
                |> Maybe.withDefault ""

        result =
            String.toFloat resultStr
    in
    case ( date, result ) of
        ( "", _ ) ->
            Nothing

        ( _, Nothing ) ->
            Nothing

        ( d, Just r ) ->
            Just { date = d, result = r }


formatNoteOsyp : String -> String -> Int -> Float -> String
formatNoteOsyp insertionDate removalDate miteCount dailyResult =
    marker ++ " metoda: osyp; wlozenie: " ++ insertionDate ++ "; wyjecie: " ++ removalDate ++ "; roztocze: " ++ String.fromInt miteCount ++ "; wynik: " ++ String.fromFloat dailyResult


formatNotePowder : String -> Int -> Int -> Float -> String
formatNotePowder date beeCount miteCount result =
    marker ++ " metoda: na100pszczol; data: " ++ date ++ "; pszczoły: " ++ String.fromInt beeCount ++ "; roztocze: " ++ String.fromInt miteCount ++ "; wynik: " ++ String.fromFloat result


calcOsypResult : Int -> Int -> Float
calcOsypResult miteCount days =
    toFloat miteCount / toFloat days


calcPowderResult : Int -> Int -> Float
calcPowderResult miteCount beeCount =
    if beeCount <= 0 then
        0

    else
        toFloat (ceiling (toFloat miteCount * 100.0 / toFloat beeCount))
