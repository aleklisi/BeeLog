module Pollen.Alert exposing (daysSince, enabledForApiaryId, enabledForHive, hasTrap, intervalDays, isOverdue, pollenEnabled, referenceDate)

import Types.Core exposing (Apiary)
import Types.Helpers exposing (dateToDays, parseDate)
import Types.Hive exposing (Hive)


pollenEnabled : Apiary -> Bool
pollenEnabled apiary =
    apiary.pollenTrappingEnabled && apiary.apiaryType /= "trutowisko"


enabledForApiaryId : List Apiary -> String -> Bool
enabledForApiaryId apiaries apiaryId =
    case List.head (List.filter (\a -> a.id == apiaryId) apiaries) of
        Just apiary ->
            pollenEnabled apiary

        Nothing ->
            False


enabledForHive : List Apiary -> Hive -> Bool
enabledForHive apiaries hive =
    enabledForApiaryId apiaries hive.apiaryId


hasTrap : Hive -> Bool
hasTrap hive =
    let
        trap =
            String.trim hive.pollenTrap
    in
    trap /= "" && trap /= "brak"


intervalDays : Apiary -> Hive -> Int
intervalDays apiary hive =
    let
        configured =
            case String.trim hive.pollenTrap of
                "dennicowy" ->
                    apiary.pollenBottomTrapIntervalDays

                "powałkowy" ->
                    apiary.pollenTopTrapIntervalDays

                _ ->
                    0
    in
    Basics.max 1 configured


referenceDate : Hive -> String
referenceDate hive =
    let
        lastCollection =
            String.left 10 (String.trim hive.lastPollenCollectionDate)
    in
    if lastCollection /= "" then
        lastCollection

    else
        String.left 10 (String.trim hive.pollenTrapSince)


daysSince : String -> String -> Maybe Int
daysSince reference currentDate =
    case ( parseDate reference, parseDate (String.left 10 currentDate) ) of
        ( Just ( ry, rm, rd ), Just ( cy, cm, cd ) ) ->
            Just (dateToDays cy cm cd - dateToDays ry rm rd)

        _ ->
            Nothing


isOverdue : String -> Apiary -> Hive -> Bool
isOverdue currentDate apiary hive =
    if not (pollenEnabled apiary) || not (hasTrap hive) then
        False

    else
        case daysSince (referenceDate hive) currentDate of
            Just diff ->
                diff >= intervalDays apiary hive

            Nothing ->
                False
