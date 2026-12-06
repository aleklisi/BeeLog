module Todo.Rules exposing
    ( TodoInput
    , todoItems
    , todoCriticalWarningCount
    )

import Dict exposing (Dict)
import Types.Core exposing (..)
import Types.Todo exposing (..)
import Types.Helpers exposing (parseDate, addDaysToDateString)
import QueenRearing.Domain as QueenDomain
import Types.QueenRearing as QR
import Views.Trutowisko exposing (ulikAttentionReasons)


type alias TodoInput =
    { apiaries : List Apiary
    , hives : List Hive
    , notesByHive : Dict String (List Note)
    , uliki : List UlikWeselny
    , currentDate : String
    , currentEpoch : Int
    , queenRearingData : QR.QueenRearingData
    , language : Language
    }


todoCriticalWarningCount : List TodoItem -> Int
todoCriticalWarningCount items =
    List.filter (\item -> item.severity == Critical || item.severity == Warning) items
        |> List.length


todoItems : TodoInput -> List TodoItem
todoItems input =
    let
        english = input.language == EN
        apiaryDict = List.foldl (\a dict -> Dict.insert a.id a dict) Dict.empty input.apiaries

        hiveItems = List.concatMap (hiveRules english input.notesByHive input.currentEpoch apiaryDict) input.hives
        ulikItems = List.concatMap (ulikRules english input.currentDate apiaryDict) input.uliki
        batchItems = queenRearingRules english input.queenRearingData input.currentDate input.currentEpoch

        allRaw = hiveItems ++ ulikItems ++ batchItems

        deduped = deduplicateItems allRaw

        sorted = sortItems deduped

        capped = List.take 200 sorted
    in
    capped


deduplicateItems : List TodoItem -> List TodoItem
deduplicateItems items =
    let
        foldFn item (seen, acc) =
            if Dict.member item.id seen then
                ( seen, acc )

            else
                ( Dict.insert item.id True seen, acc ++ [ item ] )
    in
    Tuple.second (List.foldl foldFn ( Dict.empty, [] ) items)


sortItems : List TodoItem -> List TodoItem
sortItems items =
    List.sortWith compareTodoItems items


compareTodoItems : TodoItem -> TodoItem -> Order
compareTodoItems a b =
    let
        sevOrder =
            compare (severityOrder a.severity) (severityOrder b.severity)
    in
    if sevOrder /= EQ then
        sevOrder

    else
        let
            dateOrder =
                case ( a.dueDate, b.dueDate ) of
                    ( Just da, Just db ) ->
                        compare da db

                    ( Just _, Nothing ) ->
                        LT

                    ( Nothing, Just _ ) ->
                        GT

                    ( Nothing, Nothing ) ->
                        EQ
        in
        if dateOrder /= EQ then
            dateOrder

        else
            compare (String.toLower a.title) (String.toLower b.title)


-- Hive Rules

hiveRules : Bool -> Dict String (List Note) -> Int -> Dict String Apiary -> Hive -> List TodoItem
hiveRules english notesByHive currentEpoch apiaryDict hive =
    let
        apiaryId = hive.apiaryId
        apiaryName =
            case Dict.get apiaryId apiaryDict of
                Just a -> a.name
                Nothing -> "Apiary"

        target = TodoHive { apiaryId = apiaryId, hiveId = hive.id, hiveName = hive.name }

        -- 1. Missing queen in any korpus
        hasAnyQueen =
            List.any .hasQueen hive.korpusy

        noQueenItem =
            if not (List.isEmpty hive.korpusy) && not hasAnyQueen then
                Just
                    { id = todoItemId "hive" hive.id "no-queen"
                    , severity = Critical
                    , title = if english then "Hive without queen: " ++ hive.name else "Ul bez matki: " ++ hive.name
                    , description = if english then "No queen present in any korpus." else "Żaden korpus nie ma matki pszczelej."
                    , target = target
                    , dueDate = Nothing
                    , actionLabel = if english then "Open Hive" else "Otwórz ul"
                    }

            else
                Nothing

        -- 2. Frame type checks
        frameTypeItem =
            case hive.hiveType of
                "korpusowy" ->
                    if String.trim hive.frameType == "" then
                        Just
                            { id = todoItemId "hive" hive.id "missing-frame-type"
                            , severity = Warning
                            , title = if english then "Missing frame type: " ++ hive.name else "Brak typu ramki: " ++ hive.name
                            , description = if english then "Multi-story hive has no frame type specified." else "Ul korpusowy nie ma podanego typu ramki."
                            , target = target
                            , dueDate = Nothing
                            , actionLabel = if english then "Open Hive" else "Otwórz ul"
                            }
                    else
                        Nothing

                "leżak" ->
                    if String.trim hive.broodFrameType == "" then
                        Just
                            { id = todoItemId "hive" hive.id "missing-brood-frame"
                            , severity = Warning
                            , title = if english then "Missing brood frame type: " ++ hive.name else "Brak typu ramki gniazdowej: " ++ hive.name
                            , description = if english then "Ležak hive has no brood frame type specified." else "Ul leżak nie ma podanego typu ramki gniazdowej."
                            , target = target
                            , dueDate = Nothing
                            , actionLabel = if english then "Open Hive" else "Otwórz ul"
                            }
                    else
                        Nothing

                "kombinowany" ->
                    if hive.hasSuper && String.trim hive.superFrameType == "" then
                        Just
                            { id = todoItemId "hive" hive.id "missing-super-frame"
                            , severity = Warning
                            , title = if english then "Missing super frame type: " ++ hive.name else "Brak typu ramki nadstawkowej: " ++ hive.name
                            , description = if english then "Combined hive with super has no super frame type specified." else "Ul kombinowany z nadstawką nie ma typu ramki nadstawkowej."
                            , target = target
                            , dueDate = Nothing
                            , actionLabel = if english then "Open Hive" else "Otwórz ul"
                            }
                    else
                        Nothing

                _ ->
                    Nothing

        -- 3. Overdue inspection > 30 days
        notes = Dict.get hive.id notesByHive |> Maybe.withDefault []
        latestNote =
            List.sortBy .timestamp notes
                |> List.reverse
                |> List.head

        inspectionItem =
            case latestNote of
                Just note ->
                    let
                        diffDays = (currentEpoch - note.timestampEpoch) // 86400
                    in
                    if diffDays > 30 then
                        let
                            dueDate = addDaysToDateString 30 (String.left 10 (noteDateString note))
                        in
                        Just
                            { id = todoItemId "hive" hive.id "overdue-inspection"
                            , severity = Warning
                            , title = if english then "Overdue inspection: " ++ hive.name else "Zaległa inspekcja: " ++ hive.name
                            , description = if english then "More than 30 days since last inspection." else "Minęło ponad 30 dni od ostatniej inspekcji."
                            , target = target
                            , dueDate = if dueDate /= "" then Just dueDate else Nothing
                            , actionLabel = if english then "Open Hive" else "Otwórz ul"
                            }
                    else
                        Nothing

                Nothing ->
                    Nothing
    in
    List.filterMap identity [ noQueenItem, frameTypeItem, inspectionItem ]


noteDateString : Note -> String
noteDateString note =
    if note.timestampDate /= "" then
        note.timestampDate
    else
        "2026-01-01"


-- Ulik Rules

ulikRules : Bool -> String -> Dict String Apiary -> UlikWeselny -> List TodoItem
ulikRules english currentDate apiaryDict ulik =
    let
        apiaryId = ulik.apiaryId
        target = TodoUlik { apiaryId = apiaryId, ulikId = ulik.id, ulikName = ulik.name }
        state = Types.Helpers.getUlikState ulik
    in
    case state of
        Bezmatek ->
            let
                bezmatekEntries = List.filter (\h -> String.contains "bezmatek" (String.toLower h.state)) ulik.history
                oldestBezmatek = List.head bezmatekEntries
            in
            case oldestBezmatek of
                Just h ->
                    let
                        dueDate = addDaysToDateString 3 (String.left 10 h.timestamp)
                    in
                    [ { id = todoItemId "ulik" ulik.id "bezmatek-3days"
                      , severity = Critical
                      , title = if english then "Queenless mating hive: " ++ ulik.name else "Bezmatek w uliku: " ++ ulik.name
                      , description = if english then "Mating hive without queen for over 3 days." else "Ulik bez matki trwający ponad 3 dni."
                      , target = target
                      , dueDate = Just dueDate
                      , actionLabel = if english then "Open Mating Hive" else "Otwórz ulik"
                      }
                    ]
                Nothing ->
                    []

        ZMatecznikiem ->
            if ulik.expectedHatchDate /= "" && ulik.expectedHatchDate <= currentDate then
                [ { id = todoItemId "ulik" ulik.id "hatch-exceeded"
                  , severity = Warning
                  , title = if english then "Queen cell hatch overdue: " ++ ulik.name else "Matecznik po terminie wygryzienia: " ++ ulik.name
                  , description = if english then "Expected hatch date has passed. Check if queen has hatched." else "Termin wygryzienia minął. Sprawdź, czy matka się wygryzła."
                  , target = target
                  , dueDate = Just ulik.expectedHatchDate
                  , actionLabel = if english then "Open Mating Hive" else "Otwórz ulik"
                  }
                ]
            else
                []

        MatkaWygryziona ->
            if ulik.expectedMatingDate /= "" && ulik.expectedMatingDate <= currentDate then
                [ { id = todoItemId "ulik" ulik.id "mating-exceeded"
                  , severity = Warning
                  , title = if english then "Unmated queen overdue: " ++ ulik.name else "Matka nieunasienniona po terminie: " ++ ulik.name
                  , description = if english then "Expected mating date has passed." else "Oczekiwany termin unasiennienia minął."
                  , target = target
                  , dueDate = Just ulik.expectedMatingDate
                  , actionLabel = if english then "Open Mating Hive" else "Otwórz ulik"
                  }
                ]
            else
                []

        MatkaCzerwi ->
            if ulik.expectedMatingDate /= "" && ulik.expectedMatingDate <= currentDate then
                [ { id = todoItemId "ulik" ulik.id "queen-ready"
                  , severity = Info
                  , title = if english then "Mated queen ready for transfer: " ++ ulik.name else "Matka unasienniona gotowa do przeniesienia: " ++ ulik.name
                  , description = if english then "Mated queen is laying and ready to be transferred." else "Matka czerwiąca jest gotowa do przeniesienia."
                  , target = target
                  , dueDate = Just ulik.expectedMatingDate
                  , actionLabel = if english then "Open Mating Hive" else "Otwórz ulik"
                  }
                ]
            else
                []

        PotentiallyUnmated ->
            let
                isHatchOverdue =
                    ulik.expectedHatchDate /= "" && ulik.expectedHatchDate <= currentDate

                isMatingOverdue =
                    ulik.expectedMatingDate /= "" && ulik.expectedMatingDate <= currentDate
            in
            if isMatingOverdue then
                [ { id = todoItemId "ulik" ulik.id "mating-exceeded"
                  , severity = Warning
                  , title = if english then "Unmated queen overdue: " ++ ulik.name else "Matka nieunasienniona po terminie: " ++ ulik.name
                  , description = if english then "Expected mating date has passed." else "Oczekiwany termin unasiennienia minął."
                  , target = target
                  , dueDate = Just ulik.expectedMatingDate
                  , actionLabel = if english then "Open Mating Hive" else "Otwórz ulik"
                  }
                ]
            else if isHatchOverdue then
                [ { id = todoItemId "ulik" ulik.id "hatch-exceeded"
                  , severity = Warning
                  , title = if english then "Queen cell hatch overdue: " ++ ulik.name else "Matecznik po terminie wygryzienia: " ++ ulik.name
                  , description = if english then "Expected hatch date has passed. Check if queen has hatched." else "Termin wygryzienia minął. Sprawdź, czy matka się wygryzła."
                  , target = target
                  , dueDate = Just ulik.expectedHatchDate
                  , actionLabel = if english then "Open Mating Hive" else "Otwórz ulik"
                  }
                ]
            else
                []

        PotentiallyMatedLaying ->
            let
                isHatchOverdue =
                    ulik.expectedHatchDate /= "" && ulik.expectedHatchDate <= currentDate
            in
            if isHatchOverdue then
                [ { id = todoItemId "ulik" ulik.id "hatch-exceeded"
                  , severity = Warning
                  , title = if english then "Queen cell hatch overdue: " ++ ulik.name else "Matecznik po terminie wygryzienia: " ++ ulik.name
                  , description = if english then "Expected hatch date has passed. Check if queen has hatched." else "Termin wygryzienia minął. Sprawdź, czy matka się wygryzła."
                  , target = target
                  , dueDate = Just ulik.expectedHatchDate
                  , actionLabel = if english then "Open Mating Hive" else "Otwórz ulik"
                  }
                ]
            else
                []

        PustyUlik ->
            []


-- Queen Rearing Rules

queenRearingRules : Bool -> QR.QueenRearingData -> String -> Int -> List TodoItem
queenRearingRules english qrData currentDate currentEpoch =
    let
        batches = qrData.rearingBatches
    in
    List.concatMap (batchRules english currentDate currentEpoch) batches


batchRules : Bool -> String -> Int -> QR.RepeatingBatch -> List TodoItem
batchRules english currentDate currentEpoch batch =
    let
        target = TodoBatch { batchId = batch.id, batchNumber = batch.number }
        nextAct = QueenDomain.nextAction batch
    in
    case nextAct of
        Just ( stage, dueDate ) ->
            let
                severity =
                    if dueDate < currentDate then
                        Critical
                    else if dueDate == currentDate then
                        Warning
                    else
                        Info
            in
            [ { id = todoItemId "batch" batch.id "next-action"
              , severity = severity
              , title = if english then "Queen breeding action: " ++ batch.number else "Działanie hodowlane: " ++ batch.number
              , description = QueenDomain.stageLabel english stage
              , target = target
              , dueDate = Just dueDate
              , actionLabel = if english then "Open Breeding Batch" else "Otwórz serię"
              }
            ]

        Nothing ->
            []
