module Pollen.Bulk exposing (applyTrap, apiaryEnabledAfterApply, normalizeTrap)

import Types.Hive exposing (Hive)


normalizeTrap : String -> String
normalizeTrap trap =
    case trap of
        "powałkowy" ->
            "powałkowy"

        "dennicowy" ->
            "dennicowy"

        _ ->
            "brak"


applyTrap : String -> String -> List Hive -> List Hive
applyTrap currentDate trap hives =
    List.map
        (\h ->
            case trap of
                "brak" ->
                    { h
                        | pollenTrap = "brak"
                        , pollenTrapSince = ""
                        , lastPollenCollectionDate = ""
                    }

                _ ->
                    if h.pollenTrap == trap then
                        h

                    else
                        { h
                            | pollenTrap = trap
                            , pollenTrapSince = currentDate
                            , lastPollenCollectionDate = ""
                        }
        )
        hives


apiaryEnabledAfterApply : String -> Bool
apiaryEnabledAfterApply trap =
    trap /= "" && trap /= "brak"
