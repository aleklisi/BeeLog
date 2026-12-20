module TodoTest exposing (suite)

import Dict
import Expect
import QueenRearing.Occupancy as Occupancy
import QueenRearing.Schedule as Schedule
import Test exposing (..)
import Todo.Rules as Rules
import Types.Core exposing (..)
import Types.Hive exposing (..)
import Types.Language exposing (..)
import Types.Note exposing (..)
import Types.Ulik exposing (..)
import Types.QueenRearing as QR
import Types.Todo exposing (..)


baseInput : Rules.TodoInput
baseInput =
    { apiaries = []
    , hives = []
    , notesByHive = Dict.empty
    , uliki = []
    , currentDate = "2026-06-15"
    , currentEpoch = 1781481600000 -- 2026-06-15T00:00:00Z
    , queenRearingData = QR.QueenRearingData [] [] [] [] []
    , language = PL
    }


baseNote : String -> String -> List String -> Note
baseNote id text tags =
    { id = id
    , text = text
    , authorId = "u1"
    , authorEmail = "a@b.pl"
    , timestamp = "2026-06-15T10:00:00Z"
    , timestampEpoch = 1781481600000
    , timestampDate = "2026-06-15"
    , tags = tags
    , stripsRemoved = False
    , stripsRemovedDate = ""
    }


baseHive : String -> String -> Hive
baseHive id name =    { id = id
    , apiaryId = "ap-1"
    , name = name
    , hiveType = "korpusowy"
    , frameType = "Wielkopolska"
    , broodFrameType = "Wielkopolska"
    , broodFrameCount = 10
    , maxBroodFrames = 24
    , hasSuper = False
    , superFrameType = "Wielkopolska 1/2"
    , superCount = 0
    , superFrameCount = 0
    , maxSuperFrames = 18
    , nfcLink = ""
    , queen = { hasOpalit = False, color = "biały", number = "", breedLine = "" }
    , pollenTrap = "brak"
    , pollenTrapSince = ""
    , lastPollenCollectionDate = ""
    , order = 0
    , korpusy = [ { id = "k1", hasQueen = True, hasExcluderAbove = False, hasFoilAbove = False, hasOpenEntrance = False } ]
    , usesWorkFrame = False
    , workFrameEnabledAt = ""
    , lastWorkFrameSection = 0
    , lastWorkFrameCutDate = ""
    , breedingEvaluationEnabled = False
    , varroaMonitoringEnabled = False
    , isActive = True
    }


baseUlik : String -> String -> String -> UlikWeselny
baseUlik id name state =
    { id = id
    , apiaryId = "ap-m1"
    , name = name
    , hiveType = "Mini plus"
    , hasQueen = False
    , queen = { breedLine = "", hasOpalit = False, color = "", number = "" }
    , state = state
    , expectedHatchDate = ""
    , expectedMatingDate = ""
    , queenIntroducedAt = Nothing
    , nfcLink = ""
    , order = 0
    , history = []
    , chambers = [], chambersCount = 1
    }


baseBatch : String -> String -> Schedule.BatchStatus -> QR.RepeatingBatch
baseBatch id number status =
    { id = id
    , number = number
    , status = status
    , breederQueenId = "bq-1"
    , breedingFrameId = Just "bf-1"
    , starterColonyId = Just "st-1"
    , finisherColonyId = Just "fn-1"
    , graftCount = 20
    , acceptedCount = Nothing
    , emergedCount = Nothing
    , incubatorBar = Just "A1"
    , graftedAt = "2026-06-10"
    , timeZone = "Europe/Warsaw"
    , starterDurationDays = 4
    , isolationDay = 10
    , emergenceDay = 12
    , starterTransferAt = Nothing
    , isolationAt = Nothing
    , emergenceAt = Nothing
    , deadlineEpoch = Nothing
    , trelloCardId = Nothing
    , trelloCardUrl = Nothing
    , trelloListId = Nothing
    , notes = ""
    , combinedFrom = []
    , combinedInto = Nothing
    }


fullQrData : List QR.RepeatingBatch -> QR.QueenRearingData
fullQrData batches =
    { breederQueens = [ { id = "bq-1", breed = "Carnica", line = "Galicja", markingColor = "biały", markingCode = "1", hiveNumber = 1, active = True } ]
    , starterColonies = [ { id = "st-1", name = "Starter 1", hiveNumber = 2, availability = Occupancy.Reserved, completedSeries = 0, activeBatchId = Nothing } ]
    , finisherColonies = [ { id = "fn-1", name = "Finisher 1", hiveNumber = 3, availability = Occupancy.Reserved, completedSeries = 0, activeBatchId = Nothing } ]
    , breedingFrames = [ { id = "bf-1", number = "RH-1", larvaeCount = 20, nfcTagId = "", nfcLink = "" } ]
    , rearingBatches = batches
    }


mkHistory : String -> String -> UlikHistoryEntry
mkHistory ts st =
    { timestamp = ts
    , prevState = ""
    , state = st
    , description = ""
    , breedLine = ""
    , expectedHatchDate = ""
    , expectedMatingDate = ""
    , hasOpalit = False
    , color = ""
    , number = ""
    }


mkTodoItem : String -> Maybe String -> TodoItem
mkTodoItem id due =
    { id = id
    , severity = Info
    , title = "T " ++ id
    , description = ""
    , target = TodoHive { apiaryId = "ap-1", hiveId = id, hiveName = "H " ++ id }
    , dueDate = due
    , actionLabel = "Zobacz"
    }


suite : Test
suite =
    describe "Todo.Rules"
        [ describe "stable IDs and model"
            [ test "IDs are deterministic and independent of language" <|
                \_ ->
                    let
                        hive =
                            let
                                h = baseHive "h-1" "Ul 1"
                            in
                            { h | korpusy = [ { id = "k1", hasQueen = False, hasExcluderAbove = False, hasFoilAbove = False, hasOpenEntrance = False } ] }

                        plItems = Rules.todoItems { baseInput | hives = [ hive ], language = PL }
                        enItems = Rules.todoItems { baseInput | hives = [ hive ], language = EN }
                    in
                    Expect.all
                        [ \_ -> Expect.equal (List.map .id plItems) (List.map .id enItems)
                        , \_ -> Expect.equal [ "hive:h-1:no-queen" ] (List.map .id plItems)
                        , \_ -> Expect.notEqual (List.map .title plItems) (List.map .title enItems)
                        ]
                        ()
            ]
        , describe "commercial hive rules"
            [ test "hive without queen in any korpus produces Critical TodoHive" <|
                \_ ->
                    let
                        h0 = baseHive "h-noq" "Ul 7"
                        hive = { h0 | korpusy = [ { id = "k1", hasQueen = False, hasExcluderAbove = False, hasFoilAbove = False, hasOpenEntrance = False } ] }
                        items = Rules.todoItems { baseInput | hives = [ hive ] }
                    in
                    Expect.all
                        [ \_ -> Expect.equal 1 (List.length items)
                        , \_ -> Expect.equal (Just Critical) (Maybe.map .severity (List.head items))
                        , \_ -> Expect.equal (Just (TodoHive { apiaryId = "ap-1", hiveId = "h-noq", hiveName = "Ul 7" })) (Maybe.map .target (List.head items))
                        ]
                        ()
            , test "nieaktywny ul bez matki nie generuje pozycji todo" <|
                \_ ->
                    let
                        h0 = baseHive "h-off" "Ul Wyłączony"
                        hive =
                            { h0 | isActive = False
                            , korpusy = [ { id = "k1", hasQueen = False, hasExcluderAbove = False, hasFoilAbove = False, hasOpenEntrance = False } ]
                            }
                        items = Rules.todoItems { baseInput | hives = [ hive ] }
                    in
                    Expect.equal 0 (List.length items)

            , test "ponownie aktywowany ul bez matki generuje pozycję todo" <|
                \_ ->
                    let
                        h0 = baseHive "h-off" "Ul Wyłączony"
                        hive =
                            { h0 | isActive = True
                            , korpusy = [ { id = "k1", hasQueen = False, hasExcluderAbove = False, hasFoilAbove = False, hasOpenEntrance = False } ]
                            }
                        items = Rules.todoItems { baseInput | hives = [ hive ] }
                    in
                    Expect.all
                        [ \_ -> Expect.equal 1 (List.length items)
                        , \_ -> Expect.equal (Just Critical) (Maybe.map .severity (List.head items))
                        ]
                        ()

            , test "overdue inspection > 30 days produces Warning with dueDate = lastNote + 30d; no notes skips rule" <|
                \_ ->
                    let
                        hOverdue = baseHive "h-old" "Ul Stary"
                        hNoNotes = baseHive "h-nonotes" "Ul Bez Notatek"
                        oldEpoch = baseInput.currentEpoch - (35 * 86400000)
                        oldNote =
                            { id = "n1"
                            , text = "ok"
                            , authorId = "u1"
                            , authorEmail = "a@b.pl"
                            , timestamp = "2026-05-11T00:00:00Z"
                            , timestampEpoch = oldEpoch
                            , timestampDate = "2026-05-11"
                            , tags = []
                            , stripsRemoved = False
                            , stripsRemovedDate = ""
                            }
                        items =
                            Rules.todoItems
                                { baseInput
                                    | hives = [ hOverdue, hNoNotes ]
                                    , notesByHive = Dict.fromList [ ( "h-old", [ oldNote ] ) ]
                                }
                    in
                    Expect.all
                        [ \_ -> Expect.equal [ "hive:h-old:overdue-inspection" ] (List.map .id items)
                        , \_ -> Expect.equal [ Warning ] (List.map .severity items)
                        , \_ -> Expect.equal [ Just "2026-06-10" ] (List.map .dueDate items)
                        ]
                        ()
            , test "todo-tagged notes produce Info items pointing to the hive" <|
                \_ ->
                    let
                        hive = baseHive "h-todo" "Ul TODO"
                        notes =
                            [ baseNote "n1" "Wymienić ramkę" [ "todo" ]
                            , baseNote "n2" "Zwykła notatka" [ "warroza" ]
                            , baseNote "n3" "Dokarmić" [ "Do zrobienia" ]
                            ]
                        items =
                            Rules.todoItems
                                { baseInput
                                    | hives = [ hive ]
                                    , notesByHive = Dict.fromList [ ( "h-todo", notes ) ]
                                }
                    in
                    Expect.all
                        [ \_ -> Expect.equal [ "hive:h-todo:todo-note-n1", "hive:h-todo:todo-note-n3" ] (List.map .id items)
                        , \_ -> Expect.equal [ Info, Info ] (List.map .severity items)
                        , \_ -> Expect.equal [ Nothing, Nothing ] (List.map .dueDate items)
                        , \_ -> Expect.equal (List.repeat 2 (TodoHive { apiaryId = "ap-1", hiveId = "h-todo", hiveName = "Ul TODO" })) (List.map .target items)
                        , \_ -> Expect.equal [ "Notatka: Wymienić ramkę", "Notatka: Dokarmić" ] (List.map .description items)
                        ]
                        ()
            , test "todo note items use English copy and disappear when the tag is removed" <|
                \_ ->
                    let
                        hive = baseHive "h-todo-en" "Todo Hive"
                        itemsEn =
                            Rules.todoItems
                                { baseInput
                                    | hives = [ hive ]
                                    , notesByHive = Dict.fromList [ ( "h-todo-en", [ baseNote "n1" "Replace frame" [ "todo" ] ] ) ]
                                    , language = EN
                                }
                        itemsAfterRemoval =
                            Rules.todoItems
                                { baseInput
                                    | hives = [ hive ]
                                    , notesByHive = Dict.fromList [ ( "h-todo-en", [ baseNote "n1" "Replace frame" [] ] ) ]
                                }
                    in
                    Expect.all
                        [ \_ -> Expect.equal [ "To do: Todo Hive" ] (List.map .title itemsEn)
                        , \_ -> Expect.equal [ "Note: Replace frame" ] (List.map .description itemsEn)
                        , \_ -> Expect.equal [] (List.map .id itemsAfterRemoval)
                        ]
                        ()
            , test "missing frame types detected for korpusowy, lezak, and kombinowany with super" <|
                \_ ->
                    let
                        hKorp =
                            let
                                h = baseHive "h1" "Korp"
                            in
                            { h | hiveType = "korpusowy", frameType = "" }

                        hLezak =
                            let
                                h = baseHive "h2" "Lezak"
                            in
                            { h | hiveType = "lezak", broodFrameType = "" }

                        hKombSuper =
                            let
                                h = baseHive "h3" "KombSuper"
                            in
                            { h | hiveType = "kombinowany", hasSuper = True, superFrameType = "" }

                        hKombNoSuper =
                            let
                                h = baseHive "h4" "KombNoSuper"
                            in
                            { h | hiveType = "kombinowany", hasSuper = False, superFrameType = "" }

                        hComplete = baseHive "h5" "Complete"

                        items = Rules.todoItems { baseInput | hives = [ hKorp, hLezak, hKombSuper, hKombNoSuper, hComplete ] }
                    in
                    Expect.equalLists
                        [ "hive:h2:missing-brood-frame"
                        , "hive:h3:missing-super-frame"
                        , "hive:h1:missing-frame-type"
                        ]
                        (List.map .id items)
            , test "work frame overdue after more than 7 days produces Critical with next section and due date" <|
                \_ ->
                    let
                        hive =
                            let
                                h = baseHive "h-wf" "Ul Ramka"
                            in
                            { h | usesWorkFrame = True, lastWorkFrameSection = 2, lastWorkFrameCutDate = "2026-06-07" }

                        items = Rules.todoItems { baseInput | hives = [ hive ] }
                    in
                    Expect.all
                        [ \_ -> Expect.equal [ "hive:h-wf:work-frame-overdue" ] (List.map .id items)
                        , \_ -> Expect.equal [ Critical ] (List.map .severity items)
                        , \_ -> Expect.equal [ Just "2026-06-14" ] (List.map .dueDate items)
                        , \_ -> Expect.equal [ "Kolejna sekcja do wycięcia: 3." ] (List.map .description items)
                        ]
                        ()
            , test "work frame exactly 7 days after cut does not alert" <|
                \_ ->
                    let
                        hive =
                            let
                                h = baseHive "h-wf7" "Ul Ramka 7"
                            in
                            { h | usesWorkFrame = True, lastWorkFrameSection = 1, lastWorkFrameCutDate = "2026-06-08" }

                        items = Rules.todoItems { baseInput | hives = [ hive ] }
                    in
                    Expect.equal [] (List.map .id items)
            , test "work frame before first cut counts from enabling date and suggests section 1" <|
                \_ ->
                    let
                        hive =
                            let
                                h = baseHive "h-wfenabled" "Ul Ramka On"
                            in
                            { h | usesWorkFrame = True, lastWorkFrameSection = 0, workFrameEnabledAt = "2026-06-05" }

                        items = Rules.todoItems { baseInput | hives = [ hive ] }
                    in
                    Expect.all
                        [ \_ -> Expect.equal [ "hive:h-wfenabled:work-frame-overdue" ] (List.map .id items)
                        , \_ -> Expect.equal [ Just "2026-06-12" ] (List.map .dueDate items)
                        , \_ -> Expect.equal [ "Kolejna sekcja do wycięcia: 1." ] (List.map .description items)
                        ]
                        ()
            , test "work frame does not alert without reference date or when disabled" <|
                \_ ->
                    let
                        noDate =
                            let
                                h = baseHive "h-wfnd" "Bez daty"
                            in
                            { h | usesWorkFrame = True }
                        disabled =
                            let
                                h = baseHive "h-wfoff" "Wyłączona"
                            in
                            { h | usesWorkFrame = False, lastWorkFrameCutDate = "2026-01-01" }

                        items = Rules.todoItems { baseInput | hives = [ noDate, disabled ] }
                    in
                    Expect.equal [] (List.map .id items)
            , test "work frame alert disappears after a fresh cut" <|
                \_ ->
                    let
                        hive =
                            let
                                h = baseHive "h-wfdone" "Ul Wycięty"
                            in
                            { h | usesWorkFrame = True, lastWorkFrameSection = 3, lastWorkFrameCutDate = "2026-06-15" }

                        items = Rules.todoItems { baseInput | hives = [ hive ] }
                    in
                    Expect.equal [] (List.map .id items)
            ]
        , describe "mating hive (ulik) rules"
            [ test "bezmatek > 3 days generates Critical; bezmatek without history generates nothing" <|
                \_ ->
                    let
                        uOld =
                            let
                                u = baseUlik "u1" "Ulik 1" "bezmatek"
                            in
                            { u | history = [ mkHistory "2026-06-10T10:00:00Z" "bezmatek" ] }

                        uNoHist = baseUlik "u2" "Ulik 2" "bezmatek"

                        items = Rules.todoItems { baseInput | uliki = [ uOld, uNoHist ] }
                    in
                    Expect.all
                        [ \_ -> Expect.equal [ "ulik:u1:bezmatek-3days" ] (List.map .id items)
                        , \_ -> Expect.equal [ Critical ] (List.map .severity items)
                        , \_ -> Expect.equal [ Just "2026-06-13" ] (List.map .dueDate items)
                        ]
                        ()
            , test "hatch exceeded, mating exceeded, 30-day deadline, and ready mated queen" <|
                \_ ->
                    let
                        uHatch =
                            let
                                u = baseUlik "u-h" "Hatch" "z_matecznikiem"
                            in
                            { u | expectedHatchDate = "2026-06-15" }

                        uMating =
                            let
                                u = baseUlik "u-m" "Mating" "matka_wygryziona"
                            in
                            { u | expectedHatchDate = "2026-06-01", expectedMatingDate = "2026-06-14" }

                        uDeadline =
                            let
                                u = baseUlik "u-d" "Deadline" "matka_wygryziona"
                            in
                            { u | expectedHatchDate = "2026-05-10", expectedMatingDate = "2026-06-20" }

                        uReady =
                            let
                                u = baseUlik "u-r" "Ready" "matka_czerwi"
                            in
                            { u | expectedMatingDate = "2026-06-15" }

                        uHealthy =
                            let
                                u = baseUlik "u-ok" "Healthy" "z_matecznikiem"
                            in
                            { u | expectedHatchDate = "2026-06-20" }

                        items = Rules.todoItems { baseInput | uliki = [ uHatch, uMating, uDeadline, uReady, uHealthy ] }
                    in
                    Expect.equalLists
                        [ "ulik:u-d:deadline-30days"
                        , "ulik:u-m:mating-exceeded"
                        , "ulik:u-h:hatch-exceeded"
                        , "ulik:u-r:queen-ready"
                        ]
                        (List.map .id items)
            ]
        , describe "queen rearing batch rules"
            [ test "overdue nextAction -> Critical, 24h nextAction -> Warning, deadlineEpoch fallback -> Critical" <|
                \_ ->
                    let
                        bOverdue =
                            let
                                b = baseBatch "b1" "S-01" Schedule.InStarter
                            in
                            { b | starterTransferAt = Just "2026-06-14" }

                        bSoon =
                            let
                                b = baseBatch "b2" "S-02" Schedule.InStarter
                            in
                            { b | starterTransferAt = Just "2026-06-15" }

                        bDeadline =
                            let
                                b = baseBatch "b3" "S-03" Schedule.InIncubator
                            in
                            { b
                                | emergenceAt = Nothing
                                , deadlineEpoch = Just (baseInput.currentEpoch - 86400000)
                            }

                        items =
                            Rules.todoItems
                                { baseInput
                                    | queenRearingData = fullQrData [ bOverdue, bSoon, bDeadline ]
                                }
                    in
                    Expect.all
                        [ \_ -> Expect.equal [ "batch:b3:deadline-exceeded", "batch:b1:next-action", "batch:b2:next-action" ] (List.map .id items)
                        , \_ -> Expect.equal [ Critical, Critical, Warning ] (List.map .severity items)
                        ]
                        ()
            , test "missing resources flagged for active statuses but not Planned" <|
                \_ ->
                    let
                        bStarter =
                            let
                                b = baseBatch "bs" "S-ST" Schedule.InStarter
                            in
                            { b | graftedAt = "2026-06-15", starterDurationDays = 5, starterColonyId = Nothing }

                        bFinisher =
                            let
                                b = baseBatch "bf" "S-FN" Schedule.InFinisher
                            in
                            { b | graftedAt = "2026-06-15", isolationDay = 10, finisherColonyId = Nothing }

                        bIncubator =
                            let
                                b = baseBatch "bi" "S-IN" Schedule.InIncubator
                            in
                            { b | graftedAt = "2026-06-15", emergenceDay = 12, incubatorBar = Nothing }

                        bPlanned =
                            let
                                b = baseBatch "bp" "S-PL" Schedule.Planned
                            in
                            { b | starterColonyId = Nothing, breedingFrameId = Nothing }

                        items =
                            Rules.todoItems
                                { baseInput
                                    | queenRearingData = fullQrData [ bStarter, bFinisher, bIncubator, bPlanned ]
                                }
                    in
                    Expect.equalLists
                        [ "batch:bf:missing-resources"
                        , "batch:bi:missing-resources"
                        , "batch:bs:missing-resources"
                        ]
                        (List.map .id items)
            ]
        , describe "sorting, deduplication, 200-item cap, grouping, and badge count"
            [ test "sorts by severity, then dueDate (Nothing last), then title case-insensitively" <|
                \_ ->
                    let
                        hNoQueenNoDate =
                            let
                                h = baseHive "h-a" "beta"
                            in
                            { h | korpusy = [ { id = "k1", hasQueen = False, hasExcluderAbove = False, hasFoilAbove = False, hasOpenEntrance = False } ] }

                        hNoQueenAlpha =
                            let
                                h = baseHive "h-b" "Alpha"
                            in
                            { h | korpusy = [ { id = "k1", hasQueen = False, hasExcluderAbove = False, hasFoilAbove = False, hasOpenEntrance = False } ] }

                        uCriticalDated =
                            let
                                u = baseUlik "u-c" "Ulik C" "bezmatek"
                            in
                            { u | history = [ mkHistory "2026-06-10T10:00:00Z" "bezmatek" ] }

                        uInfo =
                            let
                                u = baseUlik "u-i" "Ulik Info" "matka_czerwi"
                            in
                            { u | expectedMatingDate = "2026-06-15" }

                        hWarning =
                            let
                                h = baseHive "h-w" "Warn"
                            in
                            { h | frameType = "" }

                        items =
                            Rules.todoItems
                                { baseInput
                                    | hives = [ hNoQueenNoDate, hNoQueenAlpha, hWarning ]
                                    , uliki = [ uInfo, uCriticalDated ]
                                }
                    in
                    Expect.equal
                        [ "ulik:u-c:bezmatek-3days"
                        , "hive:h-b:no-queen"
                        , "hive:h-a:no-queen"
                        , "hive:h-w:missing-frame-type"
                        , "ulik:u-i:queen-ready"
                        ]
                        (List.map .id items)
            , test "deduplicates duplicate records with same ID" <|
                \_ ->
                    let
                        h =
                            let
                                x = baseHive "dup-1" "Dup"
                            in
                            { x | frameType = "" }

                        items = Rules.todoItems { baseInput | hives = [ h, h ] }
                    in
                    Expect.equal 1 (List.length items)
            , test "caps display at 200 items while preserving totalCount and full urgentCount" <|
                \_ ->
                    let
                        manyHives =
                            List.range 1 205
                                |> List.map
                                    (\i ->
                                        let
                                            h = baseHive ("h-" ++ String.fromInt i) ("Ul " ++ String.fromInt i)
                                        in
                                        { h | korpusy = [ { id = "k1", hasQueen = False, hasExcluderAbove = False, hasFoilAbove = False, hasOpenEntrance = False } ] }
                                    )

                        manyInfoUliki =
                            List.range 1 5
                                |> List.map
                                    (\i ->
                                        let
                                            u = baseUlik ("ui-" ++ String.fromInt i) ("Ulik " ++ String.fromInt i) "matka_czerwi"
                                        in
                                        { u | expectedMatingDate = "2026-06-15" }
                                    )

                        res = Rules.todoResult { baseInput | hives = manyHives, uliki = manyInfoUliki }
                    in
                    Expect.all
                        [ \_ -> Expect.equal 200 (List.length res.items)
                        , \_ -> Expect.equal 210 res.totalCount
                        , \_ -> Expect.equal 205 res.urgentCount
                        ]
                        ()
            , test "groups by severity with counts and badge excludes Info" <|
                \_ ->
                    let
                        hCrit =
                            let
                                h = baseHive "hc" "Crit"
                            in
                            { h | korpusy = [ { id = "k1", hasQueen = False, hasExcluderAbove = False, hasFoilAbove = False, hasOpenEntrance = False } ] }

                        hWarn =
                            let
                                h = baseHive "hw" "Warn"
                            in
                            { h | frameType = "" }

                        uInfo =
                            let
                                u = baseUlik "ui" "Info" "matka_czerwi"
                            in
                            { u | expectedMatingDate = "2026-06-15" }

                        items = Rules.todoItems { baseInput | hives = [ hCrit, hWarn ], uliki = [ uInfo ] }
                        groups = Rules.groupItemsBySeverity False items
                    in
                    Expect.all
                        [ \_ -> Expect.equal 2 (Rules.todoCriticalWarningCount items)
                        , \_ -> Expect.equal [ "Krytyczne (1)", "Ostrzeżenia (1)", "Informacje (1)" ] (List.map .sectionTitle groups)
                        ]
                        ()
            ]
        , describe "time categories"
            [ test "classifyTimeCategory sorts due dates into Today / Tomorrow / Overdue / NoDueDate" <|
                \_ ->
                    let
                        today = mkTodoItem "t1" (Just "2026-06-15")
                        tomorrow = mkTodoItem "t2" (Just "2026-06-16")
                        overdue = mkTodoItem "t3" (Just "2026-06-14")
                        older = mkTodoItem "t4" (Just "2026-06-10")
                        noDate = mkTodoItem "t5" Nothing
                        future = mkTodoItem "t6" (Just "2026-06-20")
                    in
                    Expect.all
                        [ \_ -> Expect.equal (Just Today) (classifyTimeCategory "2026-06-15" today)
                        , \_ -> Expect.equal (Just Tomorrow) (classifyTimeCategory "2026-06-15" tomorrow)
                        , \_ -> Expect.equal (Just Overdue) (classifyTimeCategory "2026-06-15" overdue)
                        , \_ -> Expect.equal (Just Overdue) (classifyTimeCategory "2026-06-15" older)
                        , \_ -> Expect.equal (Just NoDueDate) (classifyTimeCategory "2026-06-15" noDate)
                        , \_ -> Expect.equal Nothing (classifyTimeCategory "2026-06-15" future)
                        ]
                        ()
            , test "todoTimeCategoryLabel returns Polish and English labels" <|
                \_ ->
                    Expect.all
                        [ \_ -> Expect.equal "Dziś" (todoTimeCategoryLabel False Today)
                        , \_ -> Expect.equal "Jutro" (todoTimeCategoryLabel False Tomorrow)
                        , \_ -> Expect.equal "Zaległe" (todoTimeCategoryLabel False Overdue)
                        , \_ -> Expect.equal "Bez terminu" (todoTimeCategoryLabel False NoDueDate)
                        , \_ -> Expect.equal "Today" (todoTimeCategoryLabel True Today)
                        , \_ -> Expect.equal "Tomorrow" (todoTimeCategoryLabel True Tomorrow)
                        , \_ -> Expect.equal "Overdue" (todoTimeCategoryLabel True Overdue)
                        , \_ -> Expect.equal "No due date" (todoTimeCategoryLabel True NoDueDate)
                        ]
                        ()
            , test "groupItemsByTimeCategory creates sections with counters" <|
                \_ ->
                    let
                        items =
                            [ mkTodoItem "a" (Just "2026-06-15")
                            , mkTodoItem "b" (Just "2026-06-15")
                            , mkTodoItem "c" (Just "2026-06-16")
                            , mkTodoItem "d" (Just "2026-06-14")
                            , mkTodoItem "e" Nothing
                            ]
                        sections = Rules.groupItemsByTimeCategory False "2026-06-15" items
                        sectionTitle section =
                            case section.category of
                                Just category ->
                                    todoTimeCategoryLabel False category
                                        ++ " ("
                                        ++ String.fromInt (List.sum (List.map (\g -> List.length g.items) section.groups))
                                        ++ ")"

                                Nothing ->
                                    ""
                    in
                    Expect.all
                        [ \_ -> Expect.equal 4 (List.length sections)
                        , \_ -> Expect.equal [ "Dziś (2)", "Jutro (1)", "Zaległe (1)", "Bez terminu (1)" ] (List.map sectionTitle sections)
                        ]
                        ()
            ]
        ]
