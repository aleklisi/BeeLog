module Types.Ulik exposing (..)


type UlikState
    = Bezmatek
    | ZMatecznikiem
    | MatkaWygryziona
    | MatkaCzerwi
    | PustyUlik
    | PotentiallyUnmated
    | PotentiallyMatedLaying


type alias UlikQueen =
    { breedLine : String
    , hasOpalit : Bool
    , color : String
    , number : String
    }


type alias UlikHistoryEntry =
    { timestamp : String
    , prevState : String
    , state : String
    , description : String
    , breedLine : String
    , expectedHatchDate : String
    , expectedMatingDate : String
    , hasOpalit : Bool
    , color : String
    , number : String
    }


type alias UlikWeselny =
    { id : String
    , apiaryId : String
    , name : String
    , hiveType : String
    , hasQueen : Bool
    , queen : UlikQueen
    , state : String
    , expectedHatchDate : String
    , expectedMatingDate : String
    , queenIntroducedAt : Maybe String
    , nfcLink : String
    , order : Int
    , history : List UlikHistoryEntry
    }
