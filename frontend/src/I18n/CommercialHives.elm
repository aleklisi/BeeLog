module I18n.CommercialHives exposing (CommercialHivesTranslations, english, localizeCommercialHives, polish, translationValues)

import Types.Language exposing (Language(..))


type alias CommercialHivesTranslations =
    { localize : String -> String
    , isEnglish : Bool
    , hives : String
    , noHives : String
    , addHive : String
    , varroaMonitoring : String
    , varroaChart : String
    , varroaHives : String
    , varroaSelectHive : String
    , varroaAllHives : String
    , varroaRefresh : String
    , varroaNewMeasurement : String
    , varroaInsertionDate : String
    , varroaRemovalDate : String
    , varroaMiteCount : String
    , varroaBeeCount : String
    , varroaNotes : String
    , varroaSaveMeasurement : String
    , varroaNoMeasurements : String
    , varroaAddFirst : String
    , varroaLoading : String
    , varroaSelectAll : String
    , back : String
    , delete : String
    , frameType : String
    }


polish : CommercialHivesTranslations
polish =
    { localize = localizeCommercialHives PL, isEnglish = False, hives = "Ule towarowe", noHives = "Brak uli", addHive = "+ Dodaj Nowy Ul", varroaMonitoring = "Monitorowanie warrozy", varroaChart = "Wykres warrozy", varroaHives = "Ule", varroaSelectHive = "Wybierz ulę:", varroaAllHives = "Wszystkie ule", varroaRefresh = "Odśwież", varroaNewMeasurement = "Nowy pomiar warrozy", varroaInsertionDate = "Data włożenia wkładki", varroaRemovalDate = "Data usunięcia pasków", varroaMiteCount = "Liczba roztoczy", varroaBeeCount = "Liczba pszczół", varroaNotes = "Notatka", varroaSaveMeasurement = "Zapisz pomiar", varroaNoMeasurements = "Brak pomiarów warrozy.", varroaAddFirst = "Dodaj pierwszy pomiar w panelu po prawej.", varroaLoading = "Ładowanie pomiarów warrozy…", varroaSelectAll = "Wszystkie", back = "", delete = "", frameType = "" }


english : CommercialHivesTranslations
english =
    { localize = localizeCommercialHives EN, isEnglish = True, hives = "Commercial hives", noHives = "No hives", addHive = "+ Add New Hive", varroaMonitoring = "Varroa monitoring", varroaChart = "Varroa chart", varroaHives = "Hives", varroaSelectHive = "Select hive:", varroaAllHives = "All hives", varroaRefresh = "Refresh", varroaNewMeasurement = "New varroa measurement", varroaInsertionDate = "Strip insertion date", varroaRemovalDate = "Strip removal date", varroaMiteCount = "Mite count", varroaBeeCount = "Bee count", varroaNotes = "Notes", varroaSaveMeasurement = "Save measurement", varroaNoMeasurements = "No varroa measurements.", varroaAddFirst = "Add the first measurement in the panel on the right.", varroaLoading = "Loading varroa measurements…", varroaSelectAll = "All", back = "", delete = "", frameType = "" }


localizeCommercialHives : Language -> String -> String
localizeCommercialHives language value =
    case language of
        PL ->
            value

        EN ->
            case value of
                "Pasieka: " -> "Apiary: "
                "Opalitek " -> "Tag "
                "Metoda oceny porażenia warrozą rodziny" -> "Varroa infestation assessment method"
                "Data włożenia wkładki" -> "Insert tray date"
                "Data wyjęcia wkładki" -> "Removal date"
                "Data pomiaru" -> "Measurement date"
                "Liczba pszczół" -> "Bee count"
                "np. 300 (85 ml) albo 400 (100 ml)" -> "e.g. 300 (85 ml) or 400 (100 ml)"
                "Zapisz pomiar" -> "Save measurement"
                "Wynik: " -> "Result: "
                "Pomiar zapisuje się jako notatka tego ula i pojawi się na wykresie warrozy na pasieczysku." -> "The measurement is saved as a note of this hive and will appear on the apiary varroa chart."
                "szt./dzień" -> "mites/day"
                "Wykres zbiera pomiary warrozy ze wszystkich uli tej pasieki. Nowy pomiar dodasz w karcie ula, w sekcji „Monitorowanie warrozy”." -> "The chart collects varroa measurements from all hives in this apiary. Add a new measurement in the hive card, in the “Varroa monitoring” section."
                "Wszystkie serie widoczne. Oczekiwane podwojenie populacji to 3–4 tygodnie. Kliknij nazwę ula w legendzie, aby filtrować." -> "All series visible. The expected population doubling is 3–4 weeks. Click a hive name in the legend to filter."
                "Zielone i czerwone linie oraz strefy pokazują bezpieczny i alarmowy próg porażenia z Ustawień (wspólne dla wszystkich pasieczysk), interpolowane między miesiącami." -> "The green and red lines and zones show the safe and alarm infestation thresholds from Settings (shared by all apiaries), interpolated between months."
                "Pominięto " -> "Skipped "
                " pomiarów o nieprawidłowym formacie." -> " measurements in an invalid format."
                "Zadanie do zrobienia" -> "To-do task"
                _ ->
                    value


translationValues : CommercialHivesTranslations -> List String
translationValues t =
    [t.hives, t.noHives, t.addHive, t.varroaMonitoring, t.varroaChart, t.varroaHives, t.varroaSelectHive, t.varroaAllHives, t.varroaRefresh, t.varroaNewMeasurement, t.varroaInsertionDate, t.varroaRemovalDate, t.varroaMiteCount, t.varroaBeeCount, t.varroaNotes, t.varroaSaveMeasurement, t.varroaNoMeasurements, t.varroaAddFirst, t.varroaLoading, t.varroaSelectAll]
