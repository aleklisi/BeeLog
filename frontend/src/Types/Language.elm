module Types.Language exposing (..)


type Language
    = PL
    | EN


languageFromString : String -> Language
languageFromString value =
    if String.toLower value == "en" then
        EN

    else
        PL


languageToString : Language -> String
languageToString language =
    case language of
        PL ->
            "pl"

        EN ->
            "en"
