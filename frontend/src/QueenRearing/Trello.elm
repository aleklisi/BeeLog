module QueenRearing.Trello exposing (TrelloBatchExport, TrelloCardPayload, TrelloChecklistItem, TrelloLabelSpec, TrelloResourceAssignment, TrelloSettings, batchStatusLabel, buildTrelloBatchExport, buildTrelloCardPayload, extractTrelloBoardIdFromUrl, formatTrelloChecklistDate, resolveTrelloTargetListId)

import QueenRearing.Analytics exposing (..)
import QueenRearing.Dates exposing (..)
import QueenRearing.Occupancy exposing (..)
import QueenRearing.Schedule exposing (..)
import String


type alias TrelloResourceAssignment =
    { colonyId : String
    , colonyName : String
    , hiveNumber : Int
    , startDate : String
    , endDate : String
    , conflictStatus : String
    , conflictBatchNumbers : List String
    , handoverBatchNumbers : List String
    }


type alias TrelloBatchExport =
    { batchId : String
    , batchNumber : String
    , status : String
    , graftedAt : String
    , starterTransferAt : Maybe String
    , isolationAt : Maybe String
    , emergenceAt : Maybe String
    , starter : Maybe TrelloResourceAssignment
    , finisher : Maybe TrelloResourceAssignment
    , labels : List String
    , description : String
    }


batchStatusLabel : BatchStatus -> String
batchStatusLabel status =
    case status of
        Planned ->
            "ZAPLANOWANA"

        InStarter ->
            "W_STARTERZE"

        InFinisher ->
            "W_FINISHERZE"

        InIncubator ->
            "W_CIEPLARCE"

        Completed ->
            "ZAKONCZONA"


buildTrelloBatchExport :
    { a
        | id : String
        , number : String
        , status : BatchStatus
        , graftedAt : String
        , starterDurationDays : Int
        , isolationDay : Int
        , starterTransferAt : Maybe String
        , isolationAt : Maybe String
        , emergenceAt : Maybe String
        , starterColonyId : Maybe String
        , finisherColonyId : Maybe String
    }
    -> List { c | id : String, name : String, hiveNumber : Int }
    -> List { d | id : String, name : String, hiveNumber : Int }
    ->
        List
            { b
                | id : String
                , number : String
                , status : BatchStatus
                , graftedAt : String
                , starterDurationDays : Int
                , isolationDay : Int
                , starterTransferAt : Maybe String
                , isolationAt : Maybe String
                , starterColonyId : Maybe String
                , finisherColonyId : Maybe String
            }
    -> TrelloBatchExport
buildTrelloBatchExport batch starterColonies finisherColonies allBatches =
    let
        resolveAssignment isStarter maybeColonyId colonies maybePeriod =
            maybeColonyId
                |> Maybe.map
                    (\colonyId ->
                        let
                            maybeColony =
                                List.filter (\c -> c.id == colonyId) colonies |> List.head

                            colonyName =
                                case maybeColony of
                                    Just col ->
                                        if String.trim col.name == "" then
                                            "Ul " ++ String.fromInt col.hiveNumber

                                        else
                                            col.name ++ " (Ul " ++ String.fromInt col.hiveNumber ++ ")"

                                    Nothing ->
                                        colonyId

                            hiveNum =
                                maybeColony |> Maybe.map .hiveNumber |> Maybe.withDefault 0

                            ( startDate, endDate ) =
                                case maybePeriod of
                                    Just p ->
                                        ( p.startDate, p.endDate )

                                    Nothing ->
                                        ( "", "" )

                            check =
                                checkColonyAssignment colonyId isStarter (Just batch.id) { startDate = startDate, endDate = endDate } allBatches

                            conflictStatus =
                                if not (List.isEmpty check.conflicts) then
                                    "conflict"

                                else if not (List.isEmpty check.handovers) then
                                    "handover"

                                else
                                    "none"
                        in
                        { colonyId = colonyId
                        , colonyName = colonyName
                        , hiveNumber = hiveNum
                        , startDate = startDate
                        , endDate = endDate
                        , conflictStatus = conflictStatus
                        , conflictBatchNumbers = List.map .batchNumber check.conflicts
                        , handoverBatchNumbers = List.map .batchNumber check.handovers
                        }
                    )

        starterAssignment =
            resolveAssignment True batch.starterColonyId starterColonies (starterOccupancyPeriod batch)

        finisherAssignment =
            resolveAssignment False batch.finisherColonyId finisherColonies (finisherOccupancyPeriod batch)

        formatResourceLine role assignment =
            let
                dates =
                    if assignment.startDate /= "" && assignment.endDate /= "" then
                        assignment.startDate ++ " – " ++ assignment.endDate

                    else
                        "brak terminu"

                statusNote =
                    case assignment.conflictStatus of
                        "conflict" ->
                            " [KONFLIKT: " ++ String.join ", " assignment.conflictBatchNumbers ++ "]"

                        "handover" ->
                            " [HANDOVER: " ++ String.join ", " assignment.handoverBatchNumbers ++ "]"

                        _ ->
                            " [OK]"
            in
            role ++ ": " ++ assignment.colonyName ++ " (" ++ dates ++ ")" ++ statusNote

        hasConflict =
            (starterAssignment |> Maybe.map (\a -> a.conflictStatus == "conflict") |> Maybe.withDefault False)
                || (finisherAssignment |> Maybe.map (\a -> a.conflictStatus == "conflict") |> Maybe.withDefault False)

        hasHandover =
            (starterAssignment |> Maybe.map (\a -> a.conflictStatus == "handover") |> Maybe.withDefault False)
                || (finisherAssignment |> Maybe.map (\a -> a.conflictStatus == "handover") |> Maybe.withDefault False)

        labels =
            List.filterMap identity
                [ starterAssignment |> Maybe.map (\a -> "Starter: " ++ a.colonyName)
                , finisherAssignment |> Maybe.map (\a -> "Finisher: " ++ a.colonyName)
                , if hasConflict then
                    Just "Konflikt zasobów"

                  else
                    Nothing
                , if not hasConflict && hasHandover then
                    Just "Handover"

                  else
                    Nothing
                ]

        descriptionLines =
            List.filterMap identity
                [ Just ("Seria: " ++ batch.number ++ " (" ++ batchStatusLabel batch.status ++ ")")
                , if String.trim batch.graftedAt /= "" then
                    Just ("Szczepienie: " ++ String.left 10 (String.trim batch.graftedAt))

                  else
                    Nothing
                , starterAssignment |> Maybe.map (formatResourceLine "Starter")
                , finisherAssignment |> Maybe.map (formatResourceLine "Finisher")
                ]
    in
    { batchId = batch.id
    , batchNumber = batch.number
    , status = batchStatusLabel batch.status
    , graftedAt = String.left 10 (String.trim batch.graftedAt)
    , starterTransferAt = batch.starterTransferAt
    , isolationAt = batch.isolationAt
    , emergenceAt = batch.emergenceAt
    , starter = starterAssignment
    , finisher = finisherAssignment
    , labels = labels
    , description = String.join "\n" descriptionLines
    }


type alias TrelloSettings =
    { apiKey : String
    , token : String
    , boardId : String
    , listId : String
    , listStarterId : String
    , listFinisherId : String
    , listIncubatorId : String
    , listCompletedId : String
    }


type alias TrelloChecklistItem =
    { name : String
    , checked : Bool
    }


type alias TrelloLabelSpec =
    { name : String
    , color : String
    }


type alias TrelloCardPayload =
    { batchId : String
    , name : String
    , description : String
    , due : Maybe String
    , labels : List TrelloLabelSpec
    , checklistName : String
    , checklistItems : List TrelloChecklistItem
    , targetListId : String
    }


{-| Formats an ISO date string (YYYY-MM-DD...) as `[DD/MM/YYYY]` for Trello checklists.
-}
formatTrelloChecklistDate : String -> String
formatTrelloChecklistDate rawDate =
    let
        dateStr =
            String.left 10 (String.trim rawDate)
    in
    if isValidDateStr dateStr then
        let
            year =
                String.slice 0 4 dateStr

            month =
                String.slice 5 7 dateStr

            day =
                String.slice 8 10 dateStr
        in
        "[" ++ day ++ "/" ++ month ++ "/" ++ year ++ "]"

    else
        ""


{-| Resolves the target Trello list ID for a given batch status, falling back to the default list ID.
-}
resolveTrelloTargetListId : TrelloSettings -> BatchStatus -> String
resolveTrelloTargetListId settings status =
    let
        pick configured =
            if String.trim configured /= "" then
                String.trim configured

            else
                String.trim settings.listId
    in
    case status of
        Planned ->
            String.trim settings.listId

        InStarter ->
            pick settings.listStarterId

        InFinisher ->
            pick settings.listFinisherId

        InIncubator ->
            pick settings.listIncubatorId

        Completed ->
            pick settings.listCompletedId


{-| Builds a Free-Tier Trello card payload (name, rich text description, due date, labels, dated checklist, target list).
-}
buildTrelloCardPayload :
    Bool
    -> TrelloSettings
    ->
        { a
            | id : String
            , number : String
            , status : BatchStatus
            , breederQueenId : String
            , breedingFrameId : Maybe String
            , graftCount : Int
            , acceptedCount : Maybe Int
            , emergedCount : Maybe Int
            , incubatorBar : Maybe String
            , graftedAt : String
            , starterDurationDays : Int
            , isolationDay : Int
            , emergenceDay : Int
            , starterTransferAt : Maybe String
            , isolationAt : Maybe String
            , emergenceAt : Maybe String
            , starterColonyId : Maybe String
            , finisherColonyId : Maybe String
        }
    -> List { q | id : String, breed : String, line : String, hiveNumber : Int, markingColor : String, markingCode : String }
    -> List { c | id : String, name : String, hiveNumber : Int }
    -> List { d | id : String, name : String, hiveNumber : Int }
    -> List { f | id : String, number : String, larvaeCount : Int }
    ->
        List
            { b
                | id : String
                , number : String
                , status : BatchStatus
                , graftedAt : String
                , starterDurationDays : Int
                , isolationDay : Int
                , starterTransferAt : Maybe String
                , isolationAt : Maybe String
                , starterColonyId : Maybe String
                , finisherColonyId : Maybe String
            }
    -> TrelloCardPayload
buildTrelloCardPayload isEnglish settings batch breederQueens starterColonies finisherColonies breedingFrames allBatches =
    let
        tr en pl =
            if isEnglish then
                en

            else
                pl

        baseExport =
            buildTrelloBatchExport batch starterColonies finisherColonies allBatches

        maybeQueen =
            List.filter (\q -> q.id == batch.breederQueenId) breederQueens
                |> List.head

        queenNameForTitle =
            case maybeQueen of
                Just q ->
                    String.join " "
                        (List.filter (\s -> s /= "")
                            [ String.trim q.breed
                            , String.trim q.line
                            , String.fromInt q.hiveNumber
                            ]
                        )

                Nothing ->
                    batch.breederQueenId

        queenDetail =
            case maybeQueen of
                Just q ->
                    queenNameForTitle
                        ++ " ("
                        ++ tr "Hive " "Ul "
                        ++ String.fromInt q.hiveNumber
                        ++ (if String.trim q.markingCode /= "" then
                                ", " ++ String.trim q.markingColor ++ " " ++ String.trim q.markingCode

                            else
                                ""
                           )
                        ++ ")"

                Nothing ->
                    batch.breederQueenId

        maybeFrame =
            batch.breedingFrameId
                |> Maybe.andThen (\fid -> List.filter (\f -> f.id == fid) breedingFrames |> List.head)

        graftDate =
            String.left 10 (String.trim batch.graftedAt)

        transferDate =
            if isValidDateStr graftDate then
                resolveMilestoneDate batch.starterTransferAt batch.starterDurationDays graftDate

            else
                ""

        isolationDate =
            if isValidDateStr graftDate then
                resolveMilestoneDate batch.isolationAt batch.isolationDay graftDate

            else
                ""

        emergenceDate =
            if isValidDateStr graftDate then
                resolveMilestoneDate batch.emergenceAt batch.emergenceDay graftDate

            else
                ""

        dueIso =
            if isValidDateStr emergenceDate then
                Just (emergenceDate ++ "T12:00:00.000Z")

            else
                Nothing

        cardName =
            tr "Batch #" "Seria #" ++ batch.number ++ " - " ++ tr "Queen: " "Matka: " ++ queenNameForTitle

        acceptedLine =
            case batch.acceptedCount of
                Just count ->
                    let
                        rate =
                            if batch.graftCount > 0 then
                                " (" ++ formatPercentage (toFloat count / toFloat batch.graftCount * 100.0) ++ ")"

                            else
                                ""
                    in
                    Just (tr "Accepted: " "Przyjęcia: " ++ String.fromInt count ++ " / " ++ String.fromInt batch.graftCount ++ rate)

                Nothing ->
                    Nothing

        emergedLine =
            case batch.emergedCount of
                Just count ->
                    let
                        denom =
                            Maybe.withDefault batch.graftCount batch.acceptedCount

                        rate =
                            if denom > 0 then
                                " (" ++ formatPercentage (toFloat count / toFloat denom * 100.0) ++ ")"

                            else
                                ""
                    in
                    Just (tr "Emerged: " "Wygryzienia: " ++ String.fromInt count ++ " / " ++ String.fromInt denom ++ rate)

                Nothing ->
                    Nothing

        starterDescLine =
            case baseExport.starter of
                Just s ->
                    "Starter: " ++ s.colonyName ++ " (" ++ s.startDate ++ " – " ++ s.endDate ++ ")"

                Nothing ->
                    "Starter: —"

        finisherDescLine =
            case baseExport.finisher of
                Just f ->
                    "Finisher: " ++ f.colonyName ++ " (" ++ f.startDate ++ " – " ++ f.endDate ++ ")"

                Nothing ->
                    "Finisher: —"

        incubatorBarTrimmed =
            batch.incubatorBar
                |> Maybe.map String.trim
                |> Maybe.withDefault ""

        descriptionLines =
            List.filterMap identity
                [ Just (tr "Batch: " "Seria: " ++ batch.number ++ " (" ++ baseExport.status ++ ")")
                , Just (tr "Breeder queen: " "Matka reproduktorka: " ++ queenDetail)
                , maybeFrame |> Maybe.map (\f -> tr "Breeding frame: " "Ramka hodowlana: " ++ f.number ++ " (" ++ String.fromInt f.larvaeCount ++ " " ++ tr "larvae" "larw" ++ ")")
                , if isValidDateStr graftDate then
                    Just (tr "Grafting date: " "Data szczepienia: " ++ graftDate)

                  else
                    Nothing
                , Just (tr "Grafted larvae: " "Liczba larw (przełożono): " ++ String.fromInt batch.graftCount)
                , acceptedLine
                , emergedLine
                , Just starterDescLine
                , Just finisherDescLine
                , Just
                    (tr "Incubator bar: " "Nr listwy w cieplarce: "
                        ++ (if incubatorBarTrimmed /= "" then
                                incubatorBarTrimmed

                            else
                                "—"
                           )
                    )
                , if isValidDateStr emergenceDate then
                    Just (tr "Expected emergence: " "Planowane wygryzienie: " ++ emergenceDate)

                  else
                    Nothing
                ]

        labels =
            List.filterMap identity
                [ Just
                    { name = tr "Queen: " "Matka: " ++ queenNameForTitle
                    , color = "purple"
                    }
                , baseExport.starter
                    |> Maybe.map
                        (\s ->
                            { name = "Starter: " ++ s.colonyName
                            , color = "green"
                            }
                        )
                , baseExport.finisher
                    |> Maybe.map
                        (\f ->
                            { name = "Finisher: " ++ f.colonyName
                            , color = "blue"
                            }
                        )
                , if incubatorBarTrimmed /= "" then
                    Just
                        { name = tr "Incubator bar: " "Listwa w cieplarce: " ++ incubatorBarTrimmed
                        , color = "orange"
                        }

                  else
                    Nothing
                ]

        starterNameText =
            baseExport.starter |> Maybe.map .colonyName |> Maybe.withDefault (tr "starter" "startera")

        finisherNameText =
            baseExport.finisher |> Maybe.map .colonyName |> Maybe.withDefault (tr "finisher" "finishera")

        stepItem dateStr actionText isChecked =
            let
                prefix =
                    formatTrelloChecklistDate dateStr
            in
            if prefix /= "" then
                Just { name = prefix ++ " - " ++ actionText, checked = isChecked }

            else
                Nothing

        checklistItems =
            List.filterMap identity
                [ stepItem graftDate
                    (tr ("Grafting and placement in starter " ++ starterNameText) ("Szczepienie i umieszczenie w starterze " ++ starterNameText))
                    (batch.status /= Planned)
                , stepItem transferDate
                    (tr ("Transfer from starter " ++ starterNameText ++ " to finisher " ++ finisherNameText) ("Przełóż ze startera " ++ starterNameText ++ " do finishera " ++ finisherNameText))
                    (List.member batch.status [ InFinisher, InIncubator, Completed ])
                , stepItem isolationDate
                    (tr
                        ("Transfer from finisher " ++ finisherNameText ++ " to incubator"
                            ++ (if incubatorBarTrimmed /= "" then
                                    " (bar " ++ incubatorBarTrimmed ++ ")"

                                else
                                    ""
                               )
                        )
                        ("Przełóż z finishera " ++ finisherNameText ++ " do cieplarki"
                            ++ (if incubatorBarTrimmed /= "" then
                                    " (listwa " ++ incubatorBarTrimmed ++ ")"

                                else
                                    ""
                               )
                        )
                    )
                    (List.member batch.status [ InIncubator, Completed ])
                , stepItem emergenceDate
                    (tr "Queen emergence" "Wygryzienie matek")
                    (batch.status == Completed)
                ]
    in
    { batchId = batch.id
    , name = cardName
    , description = String.join "\n" descriptionLines
    , due = dueIso
    , labels = labels
    , checklistName = tr "Schedule" "Harmonogram"
    , checklistItems = checklistItems
    , targetListId = resolveTrelloTargetListId settings batch.status
    }


{-| Extracts the Trello board shortLink/ID from a Trello board URL (e.g. `https://trello.com/b/AbCd1234/board-name` -> `AbCd1234`), or returns the trimmed input if it's already an ID.
-}
extractTrelloBoardIdFromUrl : String -> String
extractTrelloBoardIdFromUrl rawInput =
    let
        trimmed =
            String.trim rawInput
                |> String.split "?"
                |> List.head
                |> Maybe.withDefault ""
                |> String.split "#"
                |> List.head
                |> Maybe.withDefault ""
    in
    if trimmed == "" then
        ""

    else
        case String.split "/b/" trimmed of
            _ :: rest :: _ ->
                rest
                    |> String.split "/"
                    |> List.head
                    |> Maybe.withDefault ""
                    |> String.trim

            _ ->
                if String.contains "://" trimmed || String.contains "/" trimmed then
                    ""

                else
                    trimmed



-- QUEEN LINE DAILY AVAILABILITY
