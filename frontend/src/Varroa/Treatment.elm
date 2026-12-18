module Varroa.Treatment exposing (TreatmentEffectiveness, efficacyForTreatment, efficacyPercent)

import Varroa.Measurement as Measurement


type alias TreatmentEffectiveness =
    { before : Maybe Measurement.Measurement
    , after : Maybe Measurement.Measurement
    , percent : Maybe Int
    }


type alias PairCandidate =
    { before : Measurement.Measurement
    , after : Measurement.Measurement
    , distance : Int
    , method : String
    }


efficacyPercent : Float -> Float -> Maybe Int
efficacyPercent before after =
    if before > 0 then
        Just (round ((before - after) / before * 100))

    else
        Nothing


-- Skuteczność zabiegu wyliczana automatycznie z istniejących pomiarów warrozy:
-- najbliższy pomiar przed datą rozpoczęcia zabiegu i najbliższy pomiar po dacie zakończenia,
-- oba tej samej metody. Dla zabiegu jednodniowego data od == data do.
-- Pomiary dokładnie w dniu rozpoczęcia/zakończenia lub w trakcie zabiegu nie są brane pod uwagę.
efficacyForTreatment : { dateFrom : String, dateTo : Maybe String } -> List Measurement.Measurement -> TreatmentEffectiveness
efficacyForTreatment treatment measurements =
    let
        startDate =
            treatment.dateFrom

        endDate =
            Maybe.withDefault startDate treatment.dateTo

        closestBefore method =
            measurements
                |> List.filter (\m -> m.method == method && m.date < startDate)
                |> List.sortBy .date
                |> List.reverse
                |> List.head

        closestAfter method =
            measurements
                |> List.filter (\m -> m.method == method && m.date > endDate)
                |> List.sortBy .date
                |> List.head

        globalBefore =
            measurements
                |> List.filter (\m -> m.date < startDate)
                |> List.sortBy .date
                |> List.reverse
                |> List.head

        globalAfter =
            measurements
                |> List.filter (\m -> m.date > endDate)
                |> List.sortBy .date
                |> List.head

        candidates =
            [ "osyp", "na100pszczol" ]
                |> List.filterMap
                    (\method ->
                        case ( closestBefore method, closestAfter method ) of
                            ( Just before, Just after ) ->
                                Just
                                    { before = before
                                    , after = after
                                    , distance = Measurement.dateDifference before.date startDate + Measurement.dateDifference endDate after.date
                                    , method = method
                                    }

                            _ ->
                                Nothing
                    )

        chosen =
            candidates
                |> List.sortWith
                    (\a b ->
                        if a.distance /= b.distance then
                            compare a.distance b.distance

                        else
                            compare a.method b.method
                    )
                |> List.head

        percentFor before after =
            if before.method == after.method then
                efficacyPercent before.result after.result

            else
                Nothing
    in
    case chosen of
        Just pair ->
            { before = Just pair.before
            , after = Just pair.after
            , percent = efficacyPercent pair.before.result pair.after.result
            }

        Nothing ->
            { before = globalBefore
            , after = globalAfter
            , percent =
                case ( globalBefore, globalAfter ) of
                    ( Just before, Just after ) ->
                        percentFor before after

                    _ ->
                        Nothing
            }
