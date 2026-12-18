module Types.Todo exposing
    ( TodoItem
    , TodoSeverity(..)
    , TodoTarget(..)
    , TodoGroup
    , TodoTimeCategory(..)
    , todoItemId
    , severityOrder
    , severityLabel
    , severityColor
    , todoTimeCategoryLabel
    , classifyTimeCategory
    )


import Types.Helpers exposing (dateToDays, parseDate)


type TodoSeverity
    = Critical
    | Warning
    | Info


type TodoTimeCategory
    = Today
    | Tomorrow
    | Overdue
    | NoDueDate


todoTimeCategoryLabel : Bool -> TodoTimeCategory -> String
todoTimeCategoryLabel english category =
    case category of
        Today ->
            if english then "Today" else "Dziś"

        Tomorrow ->
            if english then "Tomorrow" else "Jutro"

        Overdue ->
            if english then "Overdue" else "Zaległe"

        NoDueDate ->
            if english then "No due date" else "Bez terminu"


classifyTimeCategory : String -> TodoItem -> Maybe TodoTimeCategory
classifyTimeCategory currentDate item =
    case item.dueDate of
        Nothing ->
            Just NoDueDate

        Just due ->
            case ( parseDate (String.left 10 currentDate), parseDate (String.left 10 due) ) of
                ( Just ( cy, cm, cd ), Just ( dy, dm, dd ) ) ->
                    let
                        todayDays =
                            dateToDays cy cm cd

                        dueDays =
                            dateToDays dy dm dd
                    in
                    if dueDays == todayDays then
                        Just Today

                    else if dueDays == todayDays + 1 then
                        Just Tomorrow

                    else if dueDays < todayDays then
                        Just Overdue

                    else
                        Nothing

                _ ->
                    Nothing


type TodoTarget
    = TodoHive { apiaryId : String, hiveId : String, hiveName : String }
    | TodoUlik { apiaryId : String, ulikId : String, ulikName : String }
    | TodoBatch { batchId : String, batchNumber : String }
    | TodoApiary { apiaryId : String, apiaryName : String, apiaryType : String }


type alias TodoItem =
    { id : String
    , severity : TodoSeverity
    , title : String
    , description : String
    , target : TodoTarget
    , dueDate : Maybe String
    , actionLabel : String
    }


type alias TodoGroup =
    { sectionTitle : String
    , items : List TodoItem
    }


todoItemId : String -> String -> String -> String
todoItemId kind sourceId suffix =
    kind ++ ":" ++ sourceId ++ ":" ++ suffix


severityOrder : TodoSeverity -> Int
severityOrder severity =
    case severity of
        Critical ->
            0

        Warning ->
            1

        Info ->
            2


severityLabel : Bool -> TodoSeverity -> String
severityLabel english severity =
    case severity of
        Critical ->
            if english then "Critical" else "Krytyczny"

        Warning ->
            if english then "Warning" else "Ostrzeżenie"

        Info ->
            if english then "Info" else "Informacja"


severityColor : TodoSeverity -> String
severityColor severity =
    case severity of
        Critical ->
            "#e74c3c"

        Warning ->
            "#f1c40f"

        Info ->
            "#3498db"
