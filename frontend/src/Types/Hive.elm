module Types.Hive exposing (..)


type alias Queen =
    { hasOpalit : Bool
    , color : String
    , number : String
    , breedLine : String
    }


type alias Korpus =
    { id : String
    , hasQueen : Bool
    , hasExcluderAbove : Bool
    , hasFoilAbove : Bool
    , hasOpenEntrance : Bool
    }


type alias Hive =
    { id : String
    , apiaryId : String
    , name : String
    , hiveType : String
    , frameType : String
    , broodFrameType : String
    , broodFrameCount : Int
    , maxBroodFrames : Int
    , hasSuper : Bool
    , superFrameType : String
    , superCount : Int
    , superFrameCount : Int
    , maxSuperFrames : Int
    , nfcLink : String
    , queen : Queen
    , pollenTrap : String
    , pollenTrapSince : String
    , lastPollenCollectionDate : String
    , order : Int
    , korpusy : List Korpus
    , usesWorkFrame : Bool
    , workFrameEnabledAt : String
    , lastWorkFrameSection : Int
    , lastWorkFrameCutDate : String
    , breedingEvaluationEnabled : Bool
    , varroaMonitoringEnabled : Bool
    , isActive : Bool
    }
