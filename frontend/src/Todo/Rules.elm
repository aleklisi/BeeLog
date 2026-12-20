module Todo.Rules exposing
    ( TodoInput
    , TodoResult
    , TimeCategorySection
    , groupItemsBySeverity
    , groupItemsByTimeCategory
    , groupItemsByApiary
    , todoCriticalWarningCount
    , todoItems
    , todoResult
    )

import Dict exposing (Dict)
import Todo.HiveRules exposing (hiveRules, noteDateString, todoNoteDescription)
import Todo.QueenRearingRules exposing (batchRules, dateDiffDays, epochMsToDateString, queenRearingRules)
import Todo.UlikRules exposing (isStrictlyAfter, ulikRules)
import Types.Core exposing (..)
import Types.Hive exposing (..)
import Types.Language exposing (..)
import Types.Note exposing (..)
import Types.Ulik exposing (..)
import Types.QueenRearing as QR
import Types.Todo exposing (..)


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


groupItemsByApiary : Bool -> List Apiary -> List TodoItem -> List TodoGroup
groupItemsByApiary english apiaries items =
    let
        keyAndLabel item =
            case item.target of
                TodoBatch _ ->
                    ( "queen-rearing", if english then "Queen rearing" else "Wychów matek" )

                TodoHive target ->
                    apiaryGroup english apiaries target.apiaryId

                TodoUlik target ->
                    apiaryGroup english apiaries target.apiaryId

                TodoApiary target ->
                    apiaryGroup english apiaries target.apiaryId

        grouped =
            List.foldl
                (\item dict ->
                    let
                        ( key, label ) = keyAndLabel item
                        ( existingLabel, existingItems ) = Dict.get key dict |> Maybe.withDefault ( label, [] )
                    in
                    Dict.insert key ( existingLabel, item :: existingItems ) dict
                )
                Dict.empty
                items
    in
    Dict.values grouped
        |> List.map (\( label, groupedItems ) -> { sectionTitle = label, items = List.reverse groupedItems })


apiaryGroup : Bool -> List Apiary -> String -> ( String, String )
apiaryGroup english apiaries apiaryId =
    let
        name =
            List.filter (\apiary -> apiary.id == apiaryId) apiaries
                |> List.head
                |> Maybe.map .name
                |> Maybe.withDefault (if english then "Other apiaries" else "Pozostałe pasieczyska")
    in
    ( "apiary-" ++ apiaryId, name )


type alias TimeCategorySection =
    { category : Maybe TodoTimeCategory
    , groups : List TodoGroup
    }


groupItemsByTimeCategory : Bool -> String -> List TodoItem -> List TimeCategorySection
groupItemsByTimeCategory english currentDate items =
    let
        classified =
            List.map (\item -> ( item, classifyTimeCategory currentDate item )) items

        todays =
            List.map Tuple.first (List.filter (\( _, category ) -> category == Just Today) classified)

        tomorrows =
            List.map Tuple.first (List.filter (\( _, category ) -> category == Just Tomorrow) classified)

        overdues =
            List.map Tuple.first (List.filter (\( _, category ) -> category == Just Overdue) classified)

        noDueDates =
            List.map Tuple.first (List.filter (\( _, category ) -> category == Just NoDueDate) classified)

        defereds =
            List.map Tuple.first (List.filter (\( _, category ) -> category == Nothing) classified)

        groupsFor list =
            groupItemsBySeverity english list

        build category list =
            if List.isEmpty list then
                Nothing

            else
                Just { category = category, groups = groupsFor list }
    in
    List.filterMap identity
        [ build (Just Today) todays
        , build (Just Tomorrow) tomorrows
        , build (Just Overdue) overdues
        , build (Just NoDueDate) noDueDates
        , build Nothing defereds
        ]


severityGroupTitle : Bool -> TodoSeverity -> String
severityGroupTitle english severity =
    case severity of
        Critical ->
            if english then
                "Critical"

            else
                "Krytyczne"

        Warning ->
            if english then
                "Warnings"

            else
                "Ostrzeżenia"

        Info ->
            if english then
                "Info"

            else
                "Informacje"



-- Hive Rules
