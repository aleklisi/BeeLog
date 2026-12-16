module I18n.HiveActions exposing (HiveActionsTranslations, english, localizeHiveActions, polish, translationValues)

import Types.Language exposing (Language(..))


type alias HiveActionsTranslations =
    { localize : String -> String
    , isEnglish : Bool
    }


polish : HiveActionsTranslations
polish =
    { localize = localizeHiveActions PL, isEnglish = False }


english : HiveActionsTranslations
english =
    { localize = localizeHiveActions EN, isEnglish = True }


localizeHiveActions : Language -> String -> String
localizeHiveActions language value =
    case language of
        PL ->
            value

        EN ->
            case value of
                "Akcje" -> "Hive actions"
                "Szybka notatka" -> "Quick note"
                "Akcja ula" -> "Hive action"
                "Liczba ramek:" -> "Number of frames:"
                "np. 5" -> "e.g. 5"
                "Zapisz" -> "Save"
                "Anuluj" -> "Cancel"
                "Liczba ramek musi być liczbą całkowitą większą lub równą 1." -> "Number of frames must be a whole number of 1 or more."
                "Zapisano akcję ula jako notatkę." -> "Saved hive action as a note."
                "Pobrano pyłek" -> "Pollen collected"
                _ ->
                    value


translationValues : HiveActionsTranslations -> List String
translationValues _ =
    []
