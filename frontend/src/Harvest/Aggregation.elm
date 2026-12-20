module Harvest.Aggregation exposing
    ( cumulativeSum
    , dailyAggregate
    , harvestSeasonRange
    , seasonRange
    )


type alias HarvestEntry =
    { date : String
    , frames : Int
    }


type alias AggregatedDay =
    { date : String
    , frames : Int
    }


type alias HarvestHive =
    { hiveId : String
    , hiveName : String
    , entries : List HarvestEntry
    }


type HarvestMode
    = HarvestEvents
    | HarvestCumulative


dailyAggregate : List HarvestEntry -> List AggregatedDay
dailyAggregate entries =
    let
        grouped =
            List.foldl
                (\entry acc ->
                    case List.filter (\d -> d.date == entry.date) acc of
                        [] ->
                            { date = entry.date, frames = entry.frames } :: acc

                        day :: rest ->
                            { date = entry.date, frames = day.frames + entry.frames } :: rest
                    )
                []
                entries
    in
    List.sortBy .date grouped


cumulativeSum : List AggregatedDay -> List { date : String, frames : Int }
cumulativeSum days =
    List.foldl
        (\day acc ->
            let
                previousTotal =
                    case List.head acc of
                        Just prev ->
                            prev.frames

                        Nothing ->
                            0
            in
            { date = day.date, frames = previousTotal + day.frames } :: acc
        )
        []
        days
        |> List.reverse


seasonRange : String -> ( String, String )
seasonRange currentDate =
    let
        year =
            String.left 4 (String.trim currentDate)
    in
    if String.length year == 4 then
        ( year ++ "-01-01", year ++ "-12-31" )

    else
        ( "", "" )


harvestSeasonRange : String -> ( String, String )
harvestSeasonRange currentDate =
    seasonRange currentDate


cumulativeSeasonRange : String -> ( String, String )
cumulativeSeasonRange currentDate =
    let
        year =
            String.left 4 (String.trim currentDate)
    in
    if String.length year == 4 then
        ( year ++ "-01-01", currentDate )

    else
        ( "", "" )
