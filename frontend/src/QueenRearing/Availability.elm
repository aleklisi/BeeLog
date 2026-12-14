module QueenRearing.Availability exposing (AvailabilityBatchDetail, AvailabilityCountSource(..), AvailabilityEmptyReason(..), AvailabilityKind(..), AvailabilityRange, AvailabilityResult, AvailabilityRow, calculateLineAvailability, normalizeAvailabilityRange, queenLineLabel, resolveAvailabilityCount, resolveEmergedFallback, resolveMatedDate, resolveVirginDate)

import Dict
import QueenRearing.Dates exposing (..)
import QueenRearing.Schedule exposing (..)
import Set
import String


type AvailabilityKind
    = AvailabilityVirgin
    | AvailabilityMated


type AvailabilityCountSource
    = CountFromGraft
    | CountFromAccepted
    | CountFromEmerged


type AvailabilityEmptyReason
    = AvailabilityNoCurrentDate
    | AvailabilityEmptyPastRange
    | AvailabilityEmptyFiltered
    | AvailabilityEmptyNoBatches


type alias AvailabilityBatchDetail =
    { batchId : String
    , batchNumber : String
    , status : BatchStatus
    , breederHiveNumber : Maybe Int
    , kind : AvailabilityKind
    , date : String
    , count : Int
    , countSource : AvailabilityCountSource
    }


type alias AvailabilityRow =
    { date : String
    , line : String
    , virginCount : Int
    , matedCount : Int
    , totalCount : Int
    , details : List AvailabilityBatchDetail
    }


type alias AvailabilityRange =
    { startDate : String
    , endDate : String
    , wasClamped : Bool
    , wasNormalized : Bool
    }


type alias AvailabilityResult =
    { range : AvailabilityRange
    , availableLines : List String
    , rows : List AvailabilityRow
    , emptyReason : Maybe AvailabilityEmptyReason
    }


{-| Normalizes a local YYYY-MM-DD date range for daily availability:
defaults to [currentDate, currentDate + 29 days] (30 days total),
clamps endDate >= startDate, and caps the total span at 120 days (offset <= 119).
-}
normalizeAvailabilityRange : String -> String -> String -> AvailabilityRange
normalizeAvailabilityRange currentDate rawStart rawEnd =
    let
        cleanStart =
            String.left 10 (String.trim rawStart)

        cleanEnd =
            String.left 10 (String.trim rawEnd)

        startDate =
            if isValidDateStr cleanStart then
                cleanStart

            else
                currentDate

        initialEnd =
            if isValidDateStr cleanEnd then
                cleanEnd

            else if isValidDateStr startDate then
                addCalendarDays 29 startDate

            else
                ""

        ( afterOrderEnd, wasNormalized ) =
            if initialEnd /= "" && startDate /= "" && initialEnd < startDate then
                ( startDate, True )

            else
                ( initialEnd, False )

        ( finalEnd, wasClamped ) =
            case ( parseDate startDate, parseDate afterOrderEnd ) of
                ( Just s, Just e ) ->
                    let
                        diffDays =
                            dateToDays e.year e.month e.day - dateToDays s.year s.month s.day
                    in
                    if diffDays > 119 then
                        ( addCalendarDays 119 startDate, True )

                    else
                        ( afterOrderEnd, False )

                _ ->
                    ( afterOrderEnd, False )
    in
    { startDate = startDate
    , endDate = finalEnd
    , wasClamped = wasClamped
    , wasNormalized = wasNormalized
    }


{-| Resolves the expected queen count for a batch in precedence order:
graftCount -> acceptedCount -> emergedCount.
-}
resolveAvailabilityCount :
    { b | graftCount : Int, acceptedCount : Maybe Int, emergedCount : Maybe Int }
    -> Maybe ( Int, AvailabilityCountSource )
resolveAvailabilityCount batch =
    if batch.graftCount > 0 then
        Just ( batch.graftCount, CountFromGraft )

    else
        case batch.acceptedCount of
            Just accepted ->
                if accepted > 0 then
                    Just ( accepted, CountFromAccepted )

                else
                    resolveEmergedFallback batch.emergedCount

            Nothing ->
                resolveEmergedFallback batch.emergedCount


resolveEmergedFallback : Maybe Int -> Maybe ( Int, AvailabilityCountSource )
resolveEmergedFallback maybeEmerged =
    case maybeEmerged of
        Just emerged ->
            if emerged > 0 then
                Just ( emerged, CountFromEmerged )

            else
                Nothing

        Nothing ->
            Nothing


{-| Resolves the expected virgin queen (N) emergence date as a local YYYY-MM-DD string.
Uses emergenceAt if valid, otherwise graftedAt + emergenceDay.
-}
resolveVirginDate :
    { b | emergenceAt : Maybe String, graftedAt : String, emergenceDay : Int }
    -> Maybe String
resolveVirginDate batch =
    let
        explicitEmergence =
            batch.emergenceAt
                |> Maybe.map (String.trim >> String.left 10)
                |> Maybe.andThen
                    (\d ->
                        if isValidDateStr d then
                            Just d

                        else
                            Nothing
                    )
    in
    case explicitEmergence of
        Just d ->
            Just d

        Nothing ->
            let
                graftDate =
                    String.left 10 (String.trim batch.graftedAt)
            in
            if isValidDateStr graftDate then
                let
                    computed =
                        addCalendarDays batch.emergenceDay graftDate
                in
                if isValidDateStr computed then
                    Just computed

                else
                    Nothing

            else
                Nothing


{-| Resolves the expected mated queen (UNC) date as a local YYYY-MM-DD string.
Uses virginDate + hatchingToMatingDays, or isolationAt + hatchingToMatingDays if virginDate is missing.
-}
resolveMatedDate :
    Int
    -> Maybe String
    -> { b | isolationAt : Maybe String }
    -> Maybe String
resolveMatedDate hatchingToMatingDays maybeVirginDate batch =
    let
        baseDate =
            case maybeVirginDate of
                Just d ->
                    Just d

                Nothing ->
                    batch.isolationAt
                        |> Maybe.map (String.trim >> String.left 10)
                        |> Maybe.andThen
                            (\d ->
                                if isValidDateStr d then
                                    Just d

                                else
                                    Nothing
                            )
    in
    baseDate
        |> Maybe.andThen
            (\d ->
                let
                    computed =
                        addCalendarDays hatchingToMatingDays d
                in
                if isValidDateStr computed then
                    Just computed

                else
                    Nothing
            )


{-| Formats the breeding line label as `breed ++ " " ++ line`, falling back to `missingLineLabel`.
-}
queenLineLabel : String -> Maybe { q | breed : String, line : String } -> String
queenLineLabel missingLineLabel maybeQueen =
    case maybeQueen of
        Nothing ->
            missingLineLabel

        Just queen ->
            let
                joined =
                    [ String.trim queen.breed, String.trim queen.line ]
                        |> List.filter ((/=) "")
                        |> String.join " "
            in
            if joined == "" then
                missingLineLabel

            else
                joined


{-| Calculates daily queen availability grouped by (date, line) for non-completed batches
within the normalized future date range.
-}
calculateLineAvailability :
    { currentDate : String
    , startDate : String
    , endDate : String
    , hatchingToMatingDays : Int
    , selectedLines : List String
    , missingLineLabel : String
    }
    -> List { q | id : String, breed : String, line : String, hiveNumber : Int }
    ->
        List
            { b
                | id : String
                , number : String
                , status : BatchStatus
                , breederQueenId : String
                , graftCount : Int
                , acceptedCount : Maybe Int
                , emergedCount : Maybe Int
                , graftedAt : String
                , emergenceDay : Int
                , isolationAt : Maybe String
                , emergenceAt : Maybe String
            }
    -> AvailabilityResult
calculateLineAvailability config breederQueens batches =
    let
        cleanCurrentDate =
            String.left 10 (String.trim config.currentDate)

        queenDict =
            breederQueens
                |> List.map (\q -> ( q.id, q ))
                |> Dict.fromList

        activeBatches =
            List.filter (\b -> b.status /= Completed) batches

        lineForBatch batch =
            Dict.get batch.breederQueenId queenDict
                |> queenLineLabel config.missingLineLabel

        availableLines =
            (List.map (\q -> queenLineLabel config.missingLineLabel (Just q)) breederQueens
                ++ List.map lineForBatch activeBatches
            )
                |> Set.fromList
                |> Set.toList
                |> List.sort
    in
    if not (isValidDateStr cleanCurrentDate) then
        { range = { startDate = "", endDate = "", wasClamped = False, wasNormalized = False }
        , availableLines = availableLines
        , rows = []
        , emptyReason = Just AvailabilityNoCurrentDate
        }

    else
        let
            range =
                normalizeAvailabilityRange cleanCurrentDate config.startDate config.endDate
        in
        if range.endDate < cleanCurrentDate then
            { range = range
            , availableLines = availableLines
            , rows = []
            , emptyReason = Just AvailabilityEmptyPastRange
            }

        else
            let
                effectiveStart =
                    if range.startDate < cleanCurrentDate then
                        cleanCurrentDate

                    else
                        range.startDate

                inVisibleRange d =
                    d >= effectiveStart && d <= range.endDate

                addEntry entry acc =
                    let
                        key =
                            ( entry.date, entry.line )
                    in
                    Dict.update key
                        (\maybeExisting ->
                            let
                                existing =
                                    Maybe.withDefault
                                        { date = entry.date
                                        , line = entry.line
                                        , virginCount = 0
                                        , matedCount = 0
                                        , totalCount = 0
                                        , details = []
                                        }
                                        maybeExisting

                                ( addVirgin, addMated ) =
                                    case entry.detail.kind of
                                        AvailabilityVirgin ->
                                            ( entry.detail.count, 0 )

                                        AvailabilityMated ->
                                            ( 0, entry.detail.count )

                                newVirgin =
                                    existing.virginCount + addVirgin

                                newMated =
                                    existing.matedCount + addMated
                            in
                            Just
                                { existing
                                    | virginCount = newVirgin
                                    , matedCount = newMated
                                    , totalCount = newVirgin + newMated
                                    , details = entry.detail :: existing.details
                                }
                        )
                        acc

                batchEntries batch =
                    case resolveAvailabilityCount batch of
                        Nothing ->
                            []

                        Just ( count, countSource ) ->
                            let
                                maybeQueen =
                                    Dict.get batch.breederQueenId queenDict

                                line =
                                    queenLineLabel config.missingLineLabel maybeQueen

                                breederHiveNumber =
                                    Maybe.map .hiveNumber maybeQueen

                                virginDate =
                                    resolveVirginDate batch

                                matedDate =
                                    resolveMatedDate config.hatchingToMatingDays virginDate batch

                                mkEntry kind date =
                                    { date = date
                                    , line = line
                                    , detail =
                                        { batchId = batch.id
                                        , batchNumber = batch.number
                                        , status = batch.status
                                        , breederHiveNumber = breederHiveNumber
                                        , kind = kind
                                        , date = date
                                        , count = count
                                        , countSource = countSource
                                        }
                                    }
                            in
                            List.filterMap identity
                                [ virginDate
                                    |> Maybe.andThen
                                        (\d ->
                                            if inVisibleRange d then
                                                Just (mkEntry AvailabilityVirgin d)

                                            else
                                                Nothing
                                        )
                                , matedDate
                                    |> Maybe.andThen
                                        (\d ->
                                            if inVisibleRange d then
                                                Just (mkEntry AvailabilityMated d)

                                            else
                                                Nothing
                                        )
                                ]

                groupedDict =
                    activeBatches
                        |> List.concatMap batchEntries
                        |> List.foldl addEntry Dict.empty

                kindOrder kind =
                    case kind of
                        AvailabilityVirgin ->
                            0

                        AvailabilityMated ->
                            1

                allRows =
                    groupedDict
                        |> Dict.values
                        |> List.map
                            (\row ->
                                { row
                                    | details =
                                        List.sortBy
                                            (\d -> ( d.batchNumber, kindOrder d.kind ))
                                            row.details
                                }
                            )
                        |> List.sortBy (\row -> ( row.date, row.line ))

                filteredRows =
                    if List.isEmpty config.selectedLines then
                        allRows

                    else
                        List.filter (\row -> List.member row.line config.selectedLines) allRows

                emptyReason =
                    if List.isEmpty filteredRows then
                        if not (List.isEmpty config.selectedLines) then
                            Just AvailabilityEmptyFiltered

                        else
                            Just AvailabilityEmptyNoBatches

                    else
                        Nothing
            in
            { range = range
            , availableLines = availableLines
            , rows = filteredRows
            , emptyReason = emptyReason
            }
