module Types.Note exposing (..)


type alias Note =
    { id : String
    , text : String
    , authorId : String
    , authorEmail : String
    , timestamp : String
    , timestampEpoch : Int
    , timestampDate : String
    , tags : List String
    , stripsRemoved : Bool
    , stripsRemovedDate : String
    }
