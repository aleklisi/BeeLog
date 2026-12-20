module I18n.ApiaryList exposing (ApiaryListTranslations, english, localizeApiaryList, polish, translationValues)

import Types.Language exposing (Language(..))


type alias ApiaryListTranslations =
    { localize : String -> String
    , isEnglish : Bool
    , matingApiariesHeading : String
    , commercialApiariesHeading : String
    , apiaries : String
    , addApiary : String
    , noApiaries : String
    , noCommercialApiaries : String
    , noMatingApiaries : String
    , matingHivesTotal : String
    , stateQueenless : String
    , stateCell : String
    , stateEmptyMatingHive : String
    , stateUnmated : String
    , stateMated : String
    , statePotentiallyUnmated : String
    , statePotentiallyMatedLaying : String
    , commercialHivesTotal : String
    , noHivesShort : String
    , zapotrzebowanie : String
    , liczbaMatek : String
    , rasaLiniaMatki : String
    , grupaPoTrutowiskach : String
    , szukajUlikiMateczniki : String
    , szukajMatkiCzerwi : String
    , uwzglednijPunc : String
    , btnWyszukaj : String
    , bladLiczbaMatekWymagana : String
    , bladLiczbaMatekDodatnia : String
    , bladTrybWyszukiwaniaWymagany : String
    , wynikZapotrzebowania : String
    , wynikGrupa : String
    , wynikRazem : String
    , wynikBrakDopasowan : String
    , commercialApiaries : String
    , matingApiaries : String
    , delete : String
    , edit : String
    
    
    }


polish : ApiaryListTranslations
polish =
    { localize = localizeApiaryList PL, isEnglish = False, matingApiariesHeading = "Trutowiska", commercialApiariesHeading = "Pasieczyska towarowe", apiaries = "Twoje Pasieczyska", addApiary = "+ Dodaj Pasieczysko", noApiaries = "Brak pasieczysk.", noCommercialApiaries = "Brak pasieczysk towarowych. Utwórz pierwsze pasieczysko towarowe.", noMatingApiaries = "Brak trutowisk. Utwórz pierwsze trutowisko.", matingHivesTotal = "Uliki weselne (Razem: ", stateQueenless = "Bezmatek", stateCell = "Matecznik", stateEmptyMatingHive = "Pusty ulik", stateUnmated = "Matka nieunasienniona", stateMated = "Matka unasienniona", statePotentiallyUnmated = "Potencjalnie nieunasienniona", statePotentiallyMatedLaying = "Potencjalnie unasieniona czerwiąca", commercialHivesTotal = "Ule towarowe (Razem: ", noHivesShort = "Brak uli", zapotrzebowanie = "Zapotrzebowanie", liczbaMatek = "Liczba matek:", rasaLiniaMatki = "Rasa i linia matki", grupaPoTrutowiskach = "Grupuj po trutowiskach", szukajUlikiMateczniki = "Szukaj uliki / miejsce na poddanie mateczników / matki nieunasiennione", szukajMatkiCzerwi = "Szukaj matek unasiennionych czerwiących do zabrania", uwzglednijPunc = "Uwzględnij też PUNC", btnWyszukaj = "Wyszukaj", bladLiczbaMatekWymagana = "Liczba matek jest wymagana", bladLiczbaMatekDodatnia = "Podaj liczbę większą od zera", bladTrybWyszukiwaniaWymagany = "Wybierz tryb wyszukiwania", wynikZapotrzebowania = "Wynik zapotrzebowania", wynikGrupa = "Grupa", wynikRazem = "Razem", wynikBrakDopasowan = "Brak pasujących ulików"    , commercialApiaries = "", matingApiaries = "", delete = "", edit = ""  }


english : ApiaryListTranslations
english =
    { localize = localizeApiaryList EN, isEnglish = True, matingApiariesHeading = "Mating Apiaries", commercialApiariesHeading = "Commercial Apiaries", apiaries = "Your Apiaries", addApiary = "+ Add Apiary", noApiaries = "No apiaries yet.", noCommercialApiaries = "No commercial apiaries yet. Create a commercial apiary to get started.", noMatingApiaries = "No mating apiaries yet. Create a mating apiary to get started.", matingHivesTotal = "Mating hives (total: ", stateQueenless = "Queenless", stateCell = "Queen cell", stateEmptyMatingHive = "Empty mating hive", stateUnmated = "Unmated queen", stateMated = "Mated queen", statePotentiallyUnmated = "Potentially unmated", statePotentiallyMatedLaying = "Potentially mated laying", commercialHivesTotal = "Commercial hives (total: ", noHivesShort = "No hives", zapotrzebowanie = "Demand", liczbaMatek = "Number of queens:", rasaLiniaMatki = "Queen breed and line", grupaPoTrutowiskach = "Group by mating apiary", szukajUlikiMateczniki = "Find mating hives / place for queen cells / unmated queens", szukajMatkiCzerwi = "Find mated laying queens to take", uwzglednijPunc = "Include PUNC", btnWyszukaj = "Search", bladLiczbaMatekWymagana = "Number of queens is required", bladLiczbaMatekDodatnia = "Enter a number greater than zero", bladTrybWyszukiwaniaWymagany = "Select a search mode", wynikZapotrzebowania = "Demand result", wynikGrupa = "Group", wynikRazem = "Total", wynikBrakDopasowan = "No matching mating hives", commercialApiaries = "", matingApiaries = "", delete = "", edit = ""  }


localizeApiaryList : Language -> String -> String
localizeApiaryList language value =
    case language of
        PL ->
            value

        EN ->
            case value of
                "white" -> "⚪ Biały"
                "Uliki wymagające akcji: " -> "Hives requiring action: "
                "Trutowisko: " -> "Mating apiary: "
                _ ->
                    value


translationValues : ApiaryListTranslations -> List String
translationValues t =
    [t.matingApiariesHeading, t.commercialApiariesHeading, t.apiaries, t.addApiary, t.noApiaries, t.noCommercialApiaries, t.noMatingApiaries, t.matingHivesTotal, t.stateQueenless, t.stateCell, t.stateEmptyMatingHive, t.stateUnmated, t.stateMated, t.statePotentiallyUnmated, t.statePotentiallyMatedLaying, t.commercialHivesTotal, t.noHivesShort, t.zapotrzebowanie, t.liczbaMatek, t.rasaLiniaMatki, t.grupaPoTrutowiskach, t.szukajUlikiMateczniki, t.szukajMatkiCzerwi, t.uwzglednijPunc, t.btnWyszukaj, t.bladLiczbaMatekWymagana, t.bladLiczbaMatekDodatnia, t.bladTrybWyszukiwaniaWymagany, t.wynikZapotrzebowania, t.wynikGrupa, t.wynikRazem, t.wynikBrakDopasowan]
