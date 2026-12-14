module QueenRearing.Csv exposing (availability, resources, series, escapeField)

import QueenRearing.Availability as Availability
import QueenRearing.Occupancy as Occupancy
import QueenRearing.Schedule as Schedule
import Types.QueenRearing as QR


series : Bool -> QR.QueenRearingData -> String
series english data =
    let
        headers =
            [ "Numer serii", "Status", "Rasa/linia", "Numer ula matki reproduktorki", "Numer ramki hodowlanej", "Starter", "Finisher", "Data przełożenia larw", "Data transferu do startera", "Data izolacji", "Data wygryzienia", "Liczba przełożonych larw", "Liczba przyjętych mateczników", "Liczba wygryzionych matek", "Numer listwy w cieplarce", "Link do karty Trello" ]
                |> List.map (translate english)
        rows =
            List.map (\batch ->
                let
                    queen = find batch.breederQueenId data.breederQueens
                    frame = batch.breedingFrameId |> Maybe.andThen (\id -> find id data.breedingFrames)
                    starter = batch.starterColonyId |> Maybe.andThen (\id -> find id data.starterColonies)
                    finisher = batch.finisherColonyId |> Maybe.andThen (\id -> find id data.finisherColonies)
                in
                [ batch.number, status english batch.status
                , Maybe.map (\q -> String.join " " (List.filter ((/=) "") [ q.breed, q.line ])) queen |> Maybe.withDefault ""
                , Maybe.map (.hiveNumber >> String.fromInt) queen |> Maybe.withDefault ""
                , Maybe.map .number frame |> Maybe.withDefault ""
                , Maybe.map (.hiveNumber >> String.fromInt) starter |> Maybe.withDefault ""
                , Maybe.map (.hiveNumber >> String.fromInt) finisher |> Maybe.withDefault ""
                , localDate batch.graftedAt, maybeDate batch.starterTransferAt, maybeDate batch.isolationAt, maybeDate batch.emergenceAt
                , String.fromInt batch.graftCount, maybeInt batch.acceptedCount, maybeInt batch.emergedCount
                , Maybe.withDefault "" batch.incubatorBar, Maybe.withDefault "" batch.trelloCardUrl
                ]) data.rearingBatches
    in
    csv headers rows


resources : Bool -> QR.QueenRearingData -> String
resources english data =
    let
        headers = [ "Typ zasobu", "Identyfikator", "Numer ula", "Nazwa", "Rasa", "Linia", "Kolor opalitka", "Numer opalitka", "Status aktywności matki reproduktorki", "Dostępność", "Liczba ukończonych serii", "Aktywna seria", "Numer ramki", "Liczba larw", "Kod NFC", "Link NFC" ] |> List.map (translate english)
        queenRows = List.map (\q -> [ translate english "Matka reproduktorka", q.id, String.fromInt q.hiveNumber, "", q.breed, q.line, q.markingColor, q.markingCode, translate english (if q.active then "Aktywna" else "Nieaktywna"), "", "", "", "", "", "", "" ]) data.breederQueens
        colonyRows kind colonies = List.map (\c -> [ translate english kind, c.id, String.fromInt c.hiveNumber, c.name, "", "", "", "", "", translate english (if c.availability == Occupancy.Available then "Pusty" else "Zajęty"), String.fromInt c.completedSeries, c.activeBatchId |> Maybe.andThen (\id -> find id data.rearingBatches) |> Maybe.map .number |> Maybe.withDefault "", "", "", "", "" ]) colonies
        frameRows = List.map (\f -> [ translate english "Ramka hodowlana", f.id, "", "", "", "", "", "", "", "", "", "", f.number, String.fromInt f.larvaeCount, f.nfcTagId, f.nfcLink ]) data.breedingFrames
    in
    csv headers (queenRows ++ colonyRows "Starter" data.starterColonies ++ colonyRows "Finisher" data.finisherColonies ++ frameRows)


availability : Bool -> List Availability.AvailabilityRow -> String
availability english rows =
    let
        headers =
            if english then
                [ "Date", "Line", "Virgin (N)", "Mated (UNC)", "Total" ]

            else
                [ "Data", "Linia", "Nieunasiennione (N)", "Unasiennione (UNC)", "Suma" ]

        encodedRows =
            List.map
                (\row ->
                    [ row.date
                    , row.line
                    , String.fromInt row.virginCount
                    , String.fromInt row.matedCount
                    , String.fromInt row.totalCount
                    ]
                )
                rows
    in
    csv headers encodedRows


csv : List String -> List (List String) -> String
csv headers rows =
    "\u{FEFF}" ++ String.join "\r\n" (List.map encodeRow (headers :: rows)) ++ "\r\n"


encodeRow : List String -> String
encodeRow =
    List.map escapeField >> String.join ";"


escapeField : String -> String
escapeField value =
    if String.contains ";" value || String.contains "\"" value || String.contains "\r" value || String.contains "\n" value then
        "\"" ++ String.replace "\"" "\"\"" value ++ "\""
    else
        value


translate : Bool -> String -> String
translate english polish =
    if not english then polish else
        case polish of
            "Numer serii" -> "Series number"
            "Status" -> "Status"
            "Rasa/linia" -> "Breed/line"
            "Numer ula matki reproduktorki" -> "Breeder queen hive number"
            "Numer ramki hodowlanej" -> "Breeding frame number"
            "Starter" -> "Starter"
            "Finisher" -> "Finisher"
            "Data przełożenia larw" -> "Grafting date"
            "Data transferu do startera" -> "Starter transfer date"
            "Data izolacji" -> "Isolation date"
            "Data wygryzienia" -> "Emergence date"
            "Liczba przełożonych larw" -> "Grafted larvae"
            "Liczba przyjętych mateczników" -> "Accepted cells"
            "Liczba wygryzionych matek" -> "Emerged queens"
            "Numer listwy w cieplarce" -> "Incubator bar number"
            "Link do karty Trello" -> "Trello card link"
            "Typ zasobu" -> "Resource type"
            "Identyfikator" -> "Identifier"
            "Numer ula" -> "Hive number"
            "Nazwa" -> "Name"
            "Rasa" -> "Breed"
            "Linia" -> "Line"
            "Kolor opalitka" -> "Marking color"
            "Numer opalitka" -> "Marking number"
            "Status aktywności matki reproduktorki" -> "Breeder queen activity"
            "Dostępność" -> "Availability"
            "Liczba ukończonych serii" -> "Completed series"
            "Aktywna seria" -> "Active series"
            "Numer ramki" -> "Frame number"
            "Liczba larw" -> "Larvae count"
            "Kod NFC" -> "NFC code"
            "Link NFC" -> "NFC link"
            "Matka reproduktorka" -> "Breeder queen"
            "Aktywna" -> "Active"
            "Nieaktywna" -> "Inactive"
            "Pusty" -> "Available"
            "Zajęty" -> "Reserved"
            "Ramka hodowlana" -> "Breeding frame"
            "Zaplanowana" -> "Planned"
            "W starterze" -> "In starter"
            "W finisherze" -> "In finisher"
            "W cieplarce" -> "In incubator"
            "Zakończona" -> "Completed"
            _ -> polish


status : Bool -> Schedule.BatchStatus -> String
status english batchStatus =
    case batchStatus of
        Schedule.Planned -> translate english "Zaplanowana"
        Schedule.InStarter -> translate english "W starterze"
        Schedule.InFinisher -> translate english "W finisherze"
        Schedule.InIncubator -> translate english "W cieplarce"
        Schedule.Completed -> translate english "Zakończona"


localDate : String -> String
localDate value =
    String.left 10 value


maybeDate : Maybe String -> String
maybeDate = Maybe.map localDate >> Maybe.withDefault ""


maybeInt : Maybe Int -> String
maybeInt = Maybe.map String.fromInt >> Maybe.withDefault ""


find : String -> List { a | id : String } -> Maybe { a | id : String }
find id = List.filter (\item -> item.id == id) >> List.head
