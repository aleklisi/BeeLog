module Todo.Rules exposing
    ( TodoInput
    , TodoResult
    , todoResult
    , todoItems
    , todoCriticalWarningCount
    , groupItemsBySeverity
    )

import Dict exposing (Dict)
import Notes.Tags as NoteTags
import Types.Core exposing (..)
import Types.Todo exposing (..)
import Types.Helpers exposing (parseDate, dateToDays, daysToDate, addDaysToDateString, isDateReached, nextWorkFrameSection)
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


type alias TodoResult =
    { items : List TodoItem
    , totalCount : Int
    , urgentCount : Int
    }


todoCriticalWarningCount : List TodoItem -> Int
todoCriticalWarningCount items =
    List.filter (\item -> item.severity == Critical || item.severity == Warning) items
        |> List.length


todoItems : TodoInput -> List TodoItem
todoItems input =
    (todoResult input).items


todoResult : TodoInput -> TodoResult
todoResult input =
    let
        english =
            input.language == EN

        apiaryDict =
            List.foldl (\a dict -> Dict.insert a.id a dict) Dict.empty input.apiaries

        allHives =
            mergeById .id (List.concatMap .hives input.apiaries) input.hives

        allUliki =
            mergeById .id (List.concatMap .uliki input.apiaries) input.uliki

        hiveItems =
            List.concatMap (hiveRules english input.notesByHive input.currentEpoch input.currentDate apiaryDict) allHives

        ulikItems =
            List.concatMap (ulikRules english input.currentDate apiaryDict) allUliki

        batchItems =
            queenRearingRules english input.queenRearingData input.currentDate input.currentEpoch

        allRaw =
            hiveItems ++ ulikItems ++ batchItems

        deduped =
            deduplicateItems allRaw

        sorted =
            sortItems deduped

        totalCount =
            List.length sorted

        urgentCount =
            todoCriticalWarningCount sorted

        capped =
            List.take 200 sorted
    in
    { items = capped
    , totalCount = totalCount
    , urgentCount = urgentCount
    }


mergeById : (a -> String) -> List a -> List a -> List a
mergeById getId baseList overrideList =
    let
        baseDict =
            List.foldl (\item dict -> Dict.insert (getId item) item dict) Dict.empty baseList

        mergedDict =
            List.foldl (\item dict -> Dict.insert (getId item) item dict) baseDict overrideList
    in
    Dict.values mergedDict


deduplicateItems : List TodoItem -> List TodoItem
deduplicateItems items =
    let
        foldFn item ( seen, acc ) =
            if Dict.member item.id seen then
                ( seen, acc )

            else
                ( Dict.insert item.id True seen, item :: acc )
    in
    Tuple.second (List.foldl foldFn ( Dict.empty, [] ) items)
        |> List.reverse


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


groupItemsBySeverity : Bool -> List TodoItem -> List TodoGroup
groupItemsBySeverity english items =
    let
        criticalItems =
            List.filter (\i -> i.severity == Critical) items

        warningItems =
            List.filter (\i -> i.severity == Warning) items

        infoItems =
            List.filter (\i -> i.severity == Info) items

        buildGroup sev list =
            if List.isEmpty list then
                Nothing

            else
                Just
                    { sectionTitle = severityGroupTitle english sev ++ " (" ++ String.fromInt (List.length list) ++ ")"
                    , items = list
                    }
    in
    List.filterMap identity
        [ buildGroup Critical criticalItems
        , buildGroup Warning warningItems
        , buildGroup Info infoItems
        ]


severityGroupTitle : Bool -> TodoSeverity -> String
severityGroupTitle english severity =
    case severity of
        Critical ->
            if english then "Critical" else "Krytyczne"

        Warning ->
            if english then "Warnings" else "Ostrzeżenia"

        Info ->
            if english then "Info" else "Informacje"


-- Hive Rules


hiveRules : Bool -> Dict String (List Note) -> Int -> String -> Dict String Apiary -> Hive -> List TodoItem
hiveRules english notesByHive currentEpoch currentDate apiaryDict hive =
    let
        apiaryId =
            hive.apiaryId

        _ =
            Dict.get apiaryId apiaryDict

        target =
            TodoHive { apiaryId = apiaryId, hiveId = hive.id, hiveName = hive.name }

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

                "lezak" ->
                    if String.trim hive.broodFrameType == "" then
                        Just
                            { id = todoItemId "hive" hive.id "missing-brood-frame"
                            , severity = Warning
                            , title = if english then "Missing brood frame type: " ++ hive.name else "Brak typu ramki gniazdowej: " ++ hive.name
                            , description = if english then "Horizontal hive has no brood frame type specified." else "Ul leżak nie ma podanego typu ramki gniazdowej."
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
                            , description = if english then "Horizontal hive has no brood frame type specified." else "Ul leżak nie ma podanego typu ramki gniazdowej."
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

        -- 3. Overdue inspection > 30 days (timestampEpoch is in ms)
        notes =
            Dict.get hive.id notesByHive |> Maybe.withDefault []

        latestNote =
            List.sortBy .timestampEpoch notes
                |> List.reverse
                |> List.head

        inspectionItem =
            case latestNote of
                Just note ->
                    if currentEpoch > 0 && note.timestampEpoch > 0 then
                        let
                            diffDays =
                                (currentEpoch - note.timestampEpoch) // 86400000
                        in
                        if diffDays > 30 then
                            let
                                baseDate =
                                    noteDateString note

                                dueDate =
                                    if baseDate /= "" then
                                        addDaysToDateString 30 (String.left 10 baseDate)

                                    else
                                        ""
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

                    else
                        Nothing

                Nothing ->
                    Nothing

        -- 4. Work frame section overdue > 7 days
        workFrameItem =
            if not hive.usesWorkFrame then
                Nothing

            else
                let
                    reference =
                        if String.trim hive.lastWorkFrameCutDate /= "" then
                            hive.lastWorkFrameCutDate

                        else
                            hive.workFrameEnabledAt

                    referenceDate =
                        String.left 10 (String.trim reference)

                    nextSection =
                        nextWorkFrameSection hive.lastWorkFrameSection

                    dueDate =
                        addDaysToDateString 7 referenceDate
                in
                case dateDiffDays referenceDate currentDate of
                    Just diff ->
                        if diff > 7 then
                            Just
                                { id = todoItemId "hive" hive.id "work-frame-overdue"
                                , severity = Critical
                                , title = if english then "Work frame overdue: " ++ hive.name else "Zaległa ramka pracy: " ++ hive.name
                                , description =
                                    if english then
                                        "Next section to cut: " ++ String.fromInt nextSection ++ "."

                                    else
                                        "Kolejna sekcja do wycięcia: " ++ String.fromInt nextSection ++ "."
                                , target = target
                                , dueDate = if dueDate /= "" then Just dueDate else Nothing
                                , actionLabel = if english then "Open Hive" else "Otwórz ul"
                                }

                        else
                            Nothing

                    Nothing ->
                        Nothing
        todoNoteItems =
            notes
                |> List.filter (\note -> NoteTags.containsTag NoteTags.todoTag note.tags)
                |> List.map
                    (\note ->
                        { id = todoItemId "hive" hive.id ("todo-note-" ++ note.id)
                        , severity = Info
                        , title = if english then "To do: " ++ hive.name else "Do zrobienia: " ++ hive.name
                        , description = todoNoteDescription english note
                        , target = target
                        , dueDate = Nothing
                        , actionLabel = if english then "Open Hive" else "Otwórz ul"
                        }
                    )
    in
    List.filterMap identity [ noQueenItem, frameTypeItem, inspectionItem, workFrameItem ] ++ todoNoteItems


todoNoteDescription : Bool -> Note -> String
todoNoteDescription english note =
    let
        trimmed =
            String.trim note.text
    in
    if String.isEmpty trimmed then
        if english then
            "A note is tagged as to-do."

        else
            "Notatka oznaczona tagiem „Do zrobienia”."

    else if english then
        "Note: " ++ trimmed

    else
        "Notatka: " ++ trimmed


noteDateString : Note -> String
noteDateString note =
    if note.timestampDate /= "" then
        note.timestampDate

    else if String.length note.timestamp >= 10 then
        String.left 10 note.timestamp

    else
        ""


-- Ulik Rules


ulikRules : Bool -> String -> Dict String Apiary -> UlikWeselny -> List TodoItem
ulikRules english currentDate apiaryDict ulik =
    let
        apiaryId =
            ulik.apiaryId

        _ =
            Dict.get apiaryId apiaryDict

        target =
            TodoUlik { apiaryId = apiaryId, ulikId = ulik.id, ulikName = ulik.name }

        reasons =
            ulikAttentionReasons currentDate ulik

        reasonToItem reason =
            if reason == "Brak matki w ulu" then
                let
                    bezmatekEntries =
                        List.filter (\h -> String.contains "bezmatek" (String.toLower h.state)) ulik.history
                            |> List.sortBy .timestamp
                            |> List.reverse

                    latestBezmatek =
                        List.head bezmatekEntries
                in
                case latestBezmatek of
                    Just h ->
                        let
                            startDate =
                                String.left 10 h.timestamp

                            dueDate =
                                addDaysToDateString 3 startDate
                        in
                        if dueDate /= "" && isStrictlyAfter currentDate dueDate then
                            Just
                                { id = todoItemId "ulik" ulik.id "bezmatek-3days"
                                , severity = Critical
                                , title = if english then "Queenless mating hive (>3 days): " ++ ulik.name else "Bezmatek w uliku (>3 dni): " ++ ulik.name
                                , description = if english then "Mating hive without queen for over 3 days." else "Ulik bez matki trwający ponad 3 dni."
                                , target = target
                                , dueDate = Just dueDate
                                , actionLabel = if english then "Open Mating Hive" else "Otwórz ulik"
                                }

                        else
                            Nothing

                    Nothing ->
                        Nothing

            else if reason == "Sprawdź, czy matka się wygryzła" then
                Just
                    { id = todoItemId "ulik" ulik.id "hatch-exceeded"
                    , severity = Warning
                    , title = if english then "Queen cell hatch overdue: " ++ ulik.name else "Matecznik po terminie wygryzienia: " ++ ulik.name
                    , description = if english then "Expected hatch date has passed. Check if queen has hatched." else "Termin wygryzienia minął. Sprawdź, czy matka się wygryzła."
                    , target = target
                    , dueDate = if ulik.expectedHatchDate /= "" then Just ulik.expectedHatchDate else Nothing
                    , actionLabel = if english then "Open Mating Hive" else "Otwórz ulik"
                    }

            else if reason == "Minął oczekiwany termin unasiennienia matki" then
                Just
                    { id = todoItemId "ulik" ulik.id "mating-exceeded"
                    , severity = Warning
                    , title = if english then "Unmated queen overdue: " ++ ulik.name else "Matka nieunasienniona po terminie: " ++ ulik.name
                    , description = if english then "Expected mating date has passed." else "Oczekiwany termin unasiennienia minął."
                    , target = target
                    , dueDate = if ulik.expectedMatingDate /= "" then Just ulik.expectedMatingDate else Nothing
                    , actionLabel = if english then "Open Mating Hive" else "Otwórz ulik"
                    }

            else if reason == "Minął deadline 30 dni od wygryzienia – matka nadal nieunasienniona" then
                let
                    dueDate =
                        addDaysToDateString 30 ulik.expectedHatchDate
                in
                Just
                    { id = todoItemId "ulik" ulik.id "deadline-30days"
                    , severity = Critical
                    , title = if english then "30-day mating deadline exceeded: " ++ ulik.name else "Przekroczony deadline 30 dni: " ++ ulik.name
                    , description = if english then "30 days after expected hatch date have passed and the queen is still unmated." else "Minęło ponad 30 dni od wygryzienia — matka nadal jest nieunasienniona."
                    , target = target
                    , dueDate = if dueDate /= "" then Just dueDate else Nothing
                    , actionLabel = if english then "Open Mating Hive" else "Otwórz ulik"
                    }

            else
                Nothing

        attentionItems =
            List.filterMap reasonToItem reasons

        readyItem =
            if Types.Helpers.getUlikState ulik == MatkaCzerwi && ulik.expectedMatingDate /= "" && isDateReached ulik.expectedMatingDate currentDate then
                [ { id = todoItemId "ulik" ulik.id "queen-ready"
                  , severity = Info
                  , title = if english then "Mated queen ready for transfer: " ++ ulik.name else "Matka unasienniona gotowa do przeniesienia: " ++ ulik.name
                  , description = if english then "Mated queen is laying and ready to be transferred." else "Matka czerwiąca jest gotowa do przeniesienia."
                  , target = target
                  , dueDate = Just ulik.expectedMatingDate
                  , actionLabel = if english then "Transfer queen" else "Przenieś matkę"
                  }
                ]

            else
                []
    in
    attentionItems ++ readyItem


isStrictlyAfter : String -> String -> Bool
isStrictlyAfter laterDate earlierDate =
    case ( parseDate (String.left 10 laterDate), parseDate (String.left 10 earlierDate) ) of
        ( Just ( ly, lm, ld ), Just ( ey, em, ed ) ) ->
            dateToDays ly lm ld > dateToDays ey em ed

        _ ->
            False


-- Queen Rearing Rules


queenRearingRules : Bool -> QR.QueenRearingData -> String -> Int -> List TodoItem
queenRearingRules english qrData currentDate currentEpoch =
    let
        breederDict =
            List.foldl (\b d -> Dict.insert b.id b d) Dict.empty qrData.breederQueens

        starterDict =
            List.foldl (\s d -> Dict.insert s.id s d) Dict.empty qrData.starterColonies

        finisherDict =
            List.foldl (\f d -> Dict.insert f.id f d) Dict.empty qrData.finisherColonies

        frameDict =
            List.foldl (\f d -> Dict.insert f.id f d) Dict.empty qrData.breedingFrames
    in
    List.concatMap (batchRules english breederDict starterDict finisherDict frameDict currentDate currentEpoch) qrData.rearingBatches


batchRules :
    Bool
    -> Dict String QR.BreederQueen
    -> Dict String QR.Colony
    -> Dict String QR.Colony
    -> Dict String QR.BreedingFrame
    -> String
    -> Int
    -> QR.RepeatingBatch
    -> List TodoItem
batchRules english breederDict starterDict finisherDict frameDict currentDate currentEpoch batch =
    let
        target =
            TodoBatch { batchId = batch.id, batchNumber = batch.number }

        nextAct =
            QueenDomain.nextAction batch

        nextActionItem =
            case nextAct of
                Just ( stage, dueDate ) ->
                    case dateDiffDays currentDate dueDate of
                        Just diff ->
                            if diff < 0 then
                                Just
                                    { id = todoItemId "batch" batch.id "next-action"
                                    , severity = Critical
                                    , title = if english then "Overdue breeding action: " ++ batch.number else "Zaległe działanie hodowlane: " ++ batch.number
                                    , description = QueenDomain.stageLabel english stage
                                    , target = target
                                    , dueDate = Just dueDate
                                    , actionLabel = if english then "Open Breeding Batch" else "Otwórz serię"
                                    }

                            else if diff == 0 || diff == 1 then
                                Just
                                    { id = todoItemId "batch" batch.id "next-action"
                                    , severity = Warning
                                    , title = if english then "Upcoming breeding action (24h): " ++ batch.number else "Pilne działanie hodowlane (24h): " ++ batch.number
                                    , description = QueenDomain.stageLabel english stage
                                    , target = target
                                    , dueDate = Just dueDate
                                    , actionLabel = if english then "Open Breeding Batch" else "Otwórz serię"
                                    }

                            else
                                Nothing

                        Nothing ->
                            Nothing

                Nothing ->
                    Nothing

        deadlineItem =
            case ( nextActionItem, batch.deadlineEpoch ) of
                ( Nothing, Just dlEpoch ) ->
                    if batch.status /= QueenDomain.Completed && currentEpoch > 0 && dlEpoch < currentEpoch then
                        Just
                            { id = todoItemId "batch" batch.id "deadline-exceeded"
                            , severity = Critical
                            , title = if english then "Breeding batch deadline exceeded: " ++ batch.number else "Przekroczony termin serii: " ++ batch.number
                            , description = if english then "Batch deadline has passed." else "Minął wyznaczony termin realizacji serii hodowlanej."
                            , target = target
                            , dueDate = Just (epochMsToDateString dlEpoch)
                            , actionLabel = if english then "Open Breeding Batch" else "Otwórz serię"
                            }

                    else
                        Nothing

                _ ->
                    Nothing

        hasBreeder =
            batch.breederQueenId /= "" && Dict.member batch.breederQueenId breederDict

        hasFrame =
            case batch.breedingFrameId of
                Just fid ->
                    fid /= "" && Dict.member fid frameDict

                Nothing ->
                    False

        hasStarter =
            case batch.starterColonyId of
                Just sid ->
                    sid /= "" && Dict.member sid starterDict

                Nothing ->
                    False

        hasFinisher =
            case batch.finisherColonyId of
                Just fid ->
                    fid /= "" && Dict.member fid finisherDict

                Nothing ->
                    False

        hasBar =
            case batch.incubatorBar of
                Just bar ->
                    String.trim bar /= ""

                Nothing ->
                    False

        missingResources =
            case batch.status of
                QueenDomain.InStarter ->
                    not (hasStarter && hasBreeder && hasFrame)

                QueenDomain.InFinisher ->
                    not (hasFinisher && hasBreeder && hasFrame)

                QueenDomain.InIncubator ->
                    not (hasBar && hasBreeder && hasFrame)

                QueenDomain.Planned ->
                    False

                QueenDomain.Completed ->
                    False

        resourceItem =
            if missingResources then
                Just
                    { id = todoItemId "batch" batch.id "missing-resources"
                    , severity = Warning
                    , title = if english then "Incomplete batch resources: " ++ batch.number else "Niekompletne zasoby serii: " ++ batch.number
                    , description = if english then "Active breeding batch is missing required resources." else "Aktywna seria hodowlana nie ma przypisanych wszystkich wymaganych zasobów."
                    , target = target
                    , dueDate = Nothing
                    , actionLabel = if english then "Open Breeding Batch" else "Otwórz serię"
                    }

            else
                Nothing
    in
    List.filterMap identity [ nextActionItem, deadlineItem, resourceItem ]


dateDiffDays : String -> String -> Maybe Int
dateDiffDays fromDate toDate =
    case ( parseDate (String.left 10 fromDate), parseDate (String.left 10 toDate) ) of
        ( Just ( fy, fm, fd ), Just ( ty, tm, td ) ) ->
            Just (dateToDays ty tm td - dateToDays fy fm fd)

        _ ->
            Nothing


epochMsToDateString : Int -> String
epochMsToDateString epochMs =
    let
        epochDays =
            epochMs // 86400000

        ( y, m, d ) =
            daysToDate (dateToDays 1970 1 1 + epochDays)

        pad n =
            (if n < 10 then "0" else "") ++ String.fromInt n
    in
    String.fromInt y ++ "-" ++ pad m ++ "-" ++ pad d
