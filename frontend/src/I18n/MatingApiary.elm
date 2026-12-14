module I18n.MatingApiary exposing (MatingApiaryTranslations, english, localizeMatingApiary, polish, translationValues)

import Types.Language exposing (Language(..))


type alias MatingApiaryTranslations =
    { localize : String -> String
    , isEnglish : Bool
    , filterState : String
    , allStates : String
    , addMatingHive : String
    , back : String
    , delete : String
    , edit : String
    , moveMatingHive : String
    }


polish : MatingApiaryTranslations
polish =
    { localize = localizeMatingApiary PL, isEnglish = False, filterState = "Filtruj stan:", allStates = "Wszystkie stany", addMatingHive = "+ Dodaj Ulik Weselny", back = "", delete = "", edit = "", moveMatingHive = "" }


english : MatingApiaryTranslations
english =
    { localize = localizeMatingApiary EN, isEnglish = True, filterState = "Filter by state:", allStates = "All states", addMatingHive = "+ Add Mating Hive", back = "", delete = "", edit = "", moveMatingHive = "" }


localizeMatingApiary : Language -> String -> String
localizeMatingApiary language value =
    case language of
        PL ->
            value

        EN ->
            case value of
                "Do spodziewanego wygryzienia: matka powinna się wygryźć." -> "Until expected emergence: the queen should emerge."
                "Od wygryzienia do terminu unasiennienia: młoda matka dojrzewa i powinna odbyć loty godowe." -> "From emergence to expected mating: the young queen matures and should take mating flights."
                "Po spodziewanym terminie unasiennienia: matka powinna być już unasienniona." -> "After the expected mating date: the queen should be mated."
                "Po 30 dniach od wygryzienia: matka zbyt długo się nie unasienniła; sprawdź jej stan." -> "More than 30 days after emergence: the queen has not mated for too long; check her status."
                "Niebieska kreska pokazuje dzisiejszą datę." -> "The blue line marks today's date."
                "Wyjaśnienie kolorów osi czasu cyklu matki" -> "Queen cycle timeline color guide"
                "Tylko wymagające akcji" -> "Action required only"
                "Brak ulików wymagających akcji." -> "No mating hives requiring action."
                "Brak ulików o wybranym stanie." -> "No mating hives with selected state."
                "Brak ulików w tym trutowisku." -> "No mating hives in this mating apiary."
                "Bez opalitka" -> "No tag"
                "Brak matki" -> "No queen"
                "Wyjaśnij kolory osi czasu" -> "Explain timeline colors"
                _ ->
                    value


translationValues : MatingApiaryTranslations -> List String
translationValues t =
    [t.filterState, t.allStates, t.addMatingHive]
