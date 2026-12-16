module Varroa.Treatment exposing (TreatmentEffectiveness, efficacyForTreatment, efficacyPercent)

import Varroa.Measurement as Measurement


type alias TreatmentEffectiveness =
    { before : Maybe Measurement.Measurement
    , after : Maybe Measurement.Measurement
    , percent : Maybe Int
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
efficacyForTreatment : { dateFrom : String, dateTo : Maybe String } -> List Measurement.Measurement -> TreatmentEffectiveness
efficacyForTreatment treatment measurements =
    let
        startDate =
            treatment.dateFrom

        endDate =
            Maybe.withDefault startDate treatment.dateTo

        before =
            measurements
                |> List.filter (\m -> m.date < startDate)
                |> List.sortBy .date
                |> List.reverse
                |> List.head

        after =
            measurements
                |> List.filter (\m -> m.date > endDate)
                |> List.sortBy .date
                |> List.head

        percent =
            case ( before, after ) of
                ( Just b, Just a ) ->
                    if b.method == a.method then
                        efficacyPercent b.result a.result

                    else
                        Nothing

                _ ->
                    Nothing
    in
    { before = before, after = after, percent = percent }
