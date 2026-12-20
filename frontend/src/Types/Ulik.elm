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


type alias Chamber =
    { id : String
    , label : String
    , state : String
    , queen : UlikQueen
    , expectedHatchDate : String
    , expectedMatingDate : String
    , history : List UlikHistoryEntry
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
    , chambers : List Chamber
    , chambersCount : Int
    }


defaultChamber : Int -> Chamber
defaultChamber index =
    let
        label =
            case index of
                0 -> "Komora A"
                1 -> "Komora B"
                2 -> "Komora C"
                3 -> "Komora D"
                _ -> "Komora " ++ String.fromChar (Char.fromCode (65 + index))
    in
    { id = "chamber-" ++ String.fromInt index
    , label = label
    , state = "bezmatek"
    , queen = { breedLine = "", hasOpalit = False, color = "", number = "" }
    , expectedHatchDate = ""
    , expectedMatingDate = ""
    , history = []
    }


defaultChambers : Int -> List Chamber
defaultChambers count =
    List.map (\i -> defaultChamber i) (List.range 0 (count - 1))
