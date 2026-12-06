module Types.Todo exposing
    ( TodoItem
    , TodoSeverity(..)
    , TodoTarget(..)
    , TodoGroup
    , todoItemId
    , severityOrder
    , severityLabel
    , severityColor
    )


type TodoSeverity
    = Critical
    | Warning
    | Info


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
