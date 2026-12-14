module Types.User exposing (..)


type alias User =
    { uid : String
    , email : String
    }


type alias PublicProfile =
    { slug : String
    , displayName : String
    , descriptionMarkdown : String
    , photoDataUrl : String
    , addressText : String
    , phone : String
    , published : Bool
    }


type alias ApiaryMapLocation =
    { slug : String
    , displayName : String
    , addressText : String
    , lat : Float
    , lng : Float
    }


type alias ApiaryMapSnapshot =
    { locations : List ApiaryMapLocation
    , pending : Int
    , failed : Int
    }


type AuthState
    = LoggedOut
    | LoggedIn User
