module Todo.HiveRules exposing (hiveRules, noteDateString, todoNoteDescription)

import Dict exposing (Dict)
import Notes.Tags as NoteTags
import Pollen.Alert as PollenAlert
import Todo.QueenRearingRules exposing (batchRules, dateDiffDays, epochMsToDateString, queenRearingRules)
import Types.Core exposing (..)
import Types.Hive exposing (..)
import Types.Note exposing (..)
import Types.Helpers exposing (addDaysToDateString, nextWorkFrameSection)
import Types.Todo exposing (..)
import Varroa.TreatmentForm as VarroaTreatmentForm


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
                    , title =
                        if english then
                            "Hive without queen: " ++ hive.name

                        else
                            "Ul bez matki: " ++ hive.name
                    , description =
                        if english then
                            "No queen present in any korpus."

                        else
                            "Żaden korpus nie ma matki pszczelej."
                    , target = target
                    , dueDate = Nothing
                    , actionLabel =
                        if english then
                            "Open Hive"

                        else
                            "Otwórz ul"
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
                            , title =
                                if english then
                                    "Missing frame type: " ++ hive.name

                                else
                                    "Brak typu ramki: " ++ hive.name
                            , description =
                                if english then
                                    "Multi-story hive has no frame type specified."

                                else
                                    "Ul korpusowy nie ma podanego typu ramki."
                            , target = target
                            , dueDate = Nothing
                            , actionLabel =
                                if english then
                                    "Open Hive"

                                else
                                    "Otwórz ul"
                            }

                    else
                        Nothing

                "lezak" ->
                    if String.trim hive.broodFrameType == "" then
                        Just
                            { id = todoItemId "hive" hive.id "missing-brood-frame"
                            , severity = Warning
                            , title =
                                if english then
                                    "Missing brood frame type: " ++ hive.name

                                else
                                    "Brak typu ramki gniazdowej: " ++ hive.name
                            , description =
                                if english then
                                    "Horizontal hive has no brood frame type specified."

                                else
                                    "Ul leżak nie ma podanego typu ramki gniazdowej."
                            , target = target
                            , dueDate = Nothing
                            , actionLabel =
                                if english then
                                    "Open Hive"

                                else
                                    "Otwórz ul"
                            }

                    else
                        Nothing

                "leżak" ->
                    if String.trim hive.broodFrameType == "" then
                        Just
                            { id = todoItemId "hive" hive.id "missing-brood-frame"
                            , severity = Warning
                            , title =
                                if english then
                                    "Missing brood frame type: " ++ hive.name

                                else
                                    "Brak typu ramki gniazdowej: " ++ hive.name
                            , description =
                                if english then
                                    "Horizontal hive has no brood frame type specified."

                                else
                                    "Ul leżak nie ma podanego typu ramki gniazdowej."
                            , target = target
                            , dueDate = Nothing
                            , actionLabel =
                                if english then
                                    "Open Hive"

                                else
                                    "Otwórz ul"
                            }

                    else
                        Nothing

                "kombinowany" ->
                    if hive.hasSuper && String.trim hive.superFrameType == "" then
                        Just
                            { id = todoItemId "hive" hive.id "missing-super-frame"
                            , severity = Warning
                            , title =
                                if english then
                                    "Missing super frame type: " ++ hive.name

                                else
                                    "Brak typu ramki nadstawkowej: " ++ hive.name
                            , description =
                                if english then
                                    "Combined hive with super has no super frame type specified."

                                else
                                    "Ul kombinowany z nadstawką nie ma typu ramki nadstawkowej."
                            , target = target
                            , dueDate = Nothing
                            , actionLabel =
                                if english then
                                    "Open Hive"

                                else
                                    "Otwórz ul"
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
                                , title =
                                    if english then
                                        "Overdue inspection: " ++ hive.name

                                    else
                                        "Zaległa inspekcja: " ++ hive.name
                                , description =
                                    if english then
                                        "More than 30 days since last inspection."

                                    else
                                        "Minęło ponad 30 dni od ostatniej inspekcji."
                                , target = target
                                , dueDate =
                                    if dueDate /= "" then
                                        Just dueDate

                                    else
                                        Nothing
                                , actionLabel =
                                    if english then
                                        "Open Hive"

                                    else
                                        "Otwórz ul"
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
                                , title =
                                    if english then
                                        "Work frame overdue: " ++ hive.name

                                    else
                                        "Zaległa ramka pracy: " ++ hive.name
                                , description =
                                    if english then
                                        "Next section to cut: " ++ String.fromInt nextSection ++ "."

                                    else
                                        "Kolejna sekcja do wycięcia: " ++ String.fromInt nextSection ++ "."
                                , target = target
                                , dueDate =
                                    if dueDate /= "" then
                                        Just dueDate

                                    else
                                        Nothing
                                , actionLabel =
                                    if english then
                                        "Open Hive"

                                    else
                                        "Otwórz ul"
                                }

                        else
                            Nothing

                    Nothing ->
                        Nothing

        pollenTrapItem =
            case Dict.get apiaryId apiaryDict of
                Just apiary ->
                    if PollenAlert.isOverdue currentDate apiary hive then
                        let
                            reference =
                                PollenAlert.referenceDate hive

                            interval =
                                PollenAlert.intervalDays apiary hive

                            dueDate =
                                addDaysToDateString interval reference

                            elapsed =
                                PollenAlert.daysSince reference currentDate
                                    |> Maybe.withDefault interval

                            trapLabel =
                                if hive.pollenTrap == "dennicowy" then
                                    if english then
                                        "bottom-mounted"

                                    else
                                        "dennicowy"

                                else if english then
                                    "top-mounted"

                                else
                                    "powałkowy"
                        in
                        Just
                            { id = todoItemId "hive" hive.id "pollen-trap-overdue"
                            , severity = Warning
                            , title =
                                if english then
                                    "Empty pollen trap: " ++ hive.name

                                else
                                    "Opróżnij poławiacz pyłku: " ++ hive.name
                            , description =
                                if english then
                                    "The " ++ trapLabel ++ " pollen trap has not been emptied for " ++ String.fromInt elapsed ++ " days (interval: " ++ String.fromInt interval ++ ")."

                                else
                                    "Poławiacz " ++ trapLabel ++ " nie był opróżniany od " ++ String.fromInt elapsed ++ " dni (interwał: " ++ String.fromInt interval ++ ")."
                            , target = target
                            , dueDate =
                                if dueDate /= "" then
                                    Just dueDate

                                else
                                    Nothing
                            , actionLabel =
                                if english then
                                    "Open Hive"

                                else
                                    "Otwórz ul"
                            }

                    else
                        Nothing

                Nothing ->
                    Nothing

        overdueStripsItems =
            VarroaTreatmentForm.overdueStripsTreatments currentDate notes
                |> List.head
                |> Maybe.map
                    (\parsed ->
                        let
                            dueDateStr =
                                parsed.dateTo |> Maybe.withDefault ""
                        in
                        { id = todoItemId "hive" hive.id "varroa-strips-overdue"
                        , severity = Critical
                        , title =
                            if english then
                                "Remove varroa strips: " ++ hive.name

                            else
                                "Wyjmij paski na warrozę: " ++ hive.name
                        , description =
                            if english then
                                "Varroa strips removal date passed (" ++ dueDateStr ++ "). Mark strips as removed in the Varroa Treatment tab."

                            else
                                "Termin wyjęcia pasków minął (" ++ dueDateStr ++ "). Odnotuj wyjęcie pasków w zakładce Zwalczanie Warrozy."
                        , target = target
                        , dueDate =
                            if dueDateStr /= "" then
                                Just dueDateStr

                            else
                                Nothing
                        , actionLabel =
                            if english then
                                "Open Hive"

                            else
                                "Otwórz ul"
                        }
                    )

        todoNoteItems =
            notes
                |> List.filter (\note -> NoteTags.containsTag NoteTags.todoTag note.tags)
                |> List.map
                    (\note ->
                        { id = todoItemId "hive" hive.id ("todo-note-" ++ note.id)
                        , severity = Info
                        , title =
                            if english then
                                "To do: " ++ hive.name

                            else
                                "Do zrobienia: " ++ hive.name
                        , description = todoNoteDescription english note
                        , target = target
                        , dueDate = Nothing
                        , actionLabel =
                            if english then
                                "Open Hive"

                            else
                                "Otwórz ul"
                        }
                    )
    in
    if not hive.isActive then
        []

    else
        List.filterMap identity [ noQueenItem, frameTypeItem, inspectionItem, workFrameItem, pollenTrapItem, overdueStripsItems ] ++ todoNoteItems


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
