module QueenRearing.Analytics exposing (AnalyticsFilter, OutcomeRate, OutcomeSummary, calculateOutcomeSummary, filterCompletedBatchesForAnalytics, formatPercentage)

import QueenRearing.Dates exposing (..)
import QueenRearing.Schedule exposing (..)
import String


type alias AnalyticsFilter =
    { startDate : String
    , endDate : String
    , breederQueenId : String
    }


type alias OutcomeRate =
    { numerator : Int
    , denominator : Int
    , percentage : Maybe Float
    }


type alias OutcomeSummary b =
    { batches : List b
    , batchCount : Int
    , totalGrafted : Int
    , totalAccepted : Int
    , totalEmerged : Int
    , acceptanceRate : OutcomeRate
    , emergenceRate : OutcomeRate
    }


filterCompletedBatchesForAnalytics :
    AnalyticsFilter
    -> List { b | status : BatchStatus, graftedAt : String, breederQueenId : String }
    -> List { b | status : BatchStatus, graftedAt : String, breederQueenId : String }
filterCompletedBatchesForAnalytics filter batches =
    let
        startDate =
            String.trim filter.startDate

        endDate =
            String.trim filter.endDate

        hasStart =
            isValidDateStr startDate

        hasEnd =
            isValidDateStr endDate

        breederFilter =
            String.trim filter.breederQueenId

        matchesBatch batch =
            let
                graftDate =
                    String.left 10 (String.trim batch.graftedAt)

                matchesStart =
                    if hasStart then
                        isValidDateStr graftDate && graftDate >= startDate

                    else
                        True

                matchesEnd =
                    if hasEnd then
                        isValidDateStr graftDate && graftDate <= endDate

                    else
                        True

                matchesBreeder =
                    if breederFilter == "" || breederFilter == "all" then
                        True

                    else
                        batch.breederQueenId == breederFilter
            in
            batch.status == Completed && matchesStart && matchesEnd && matchesBreeder
    in
    List.filter matchesBatch batches


calculateOutcomeSummary :
    AnalyticsFilter
    ->
        List
            { b
                | status : BatchStatus
                , graftedAt : String
                , breederQueenId : String
                , graftCount : Int
                , acceptedCount : Maybe Int
                , emergedCount : Maybe Int
            }
    ->
        OutcomeSummary
            { b
                | status : BatchStatus
                , graftedAt : String
                , breederQueenId : String
                , graftCount : Int
                , acceptedCount : Maybe Int
                , emergedCount : Maybe Int
            }
calculateOutcomeSummary filter batches =
    let
        includedBatches =
            filterCompletedBatchesForAnalytics filter batches

        totalGrafted =
            includedBatches
                |> List.map (\b -> max 0 b.graftCount)
                |> List.sum

        totalAccepted =
            includedBatches
                |> List.filterMap .acceptedCount
                |> List.map (max 0)
                |> List.sum

        totalEmerged =
            includedBatches
                |> List.filterMap .emergedCount
                |> List.map (max 0)
                |> List.sum

        buildRate pairs =
            let
                num =
                    pairs |> List.map Tuple.first |> List.sum

                den =
                    pairs |> List.map Tuple.second |> List.sum
            in
            { numerator = num
            , denominator = den
            , percentage =
                if den > 0 then
                    Just (toFloat num / toFloat den * 100)

                else
                    Nothing
            }

        acceptancePairs =
            includedBatches
                |> List.filterMap
                    (\b ->
                        if b.graftCount > 0 then
                            Maybe.map (\acc -> ( max 0 acc, b.graftCount )) b.acceptedCount

                        else
                            Nothing
                    )

        emergencePairs =
            includedBatches
                |> List.filterMap
                    (\b ->
                        Maybe.map2
                            (\acc em ->
                                if acc > 0 then
                                    Just ( max 0 em, acc )

                                else
                                    Nothing
                            )
                            b.acceptedCount
                            b.emergedCount
                            |> Maybe.andThen identity
                    )
    in
    { batches = includedBatches
    , batchCount = List.length includedBatches
    , totalGrafted = totalGrafted
    , totalAccepted = totalAccepted
    , totalEmerged = totalEmerged
    , acceptanceRate = buildRate acceptancePairs
    , emergenceRate = buildRate emergencePairs
    }


formatPercentage : Float -> String
formatPercentage pct =
    let
        tenths =
            round (pct * 10)

        whole =
            tenths // 10

        frac =
            modBy 10 tenths
    in
    if frac == 0 then
        String.fromInt whole ++ "%"

    else
        String.fromInt whole ++ "." ++ String.fromInt frac ++ "%"
