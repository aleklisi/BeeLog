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
    , settings : String
    , karmienie : String
    , zbior : String
    , zbiorEvents : String
    , zbiorCumulative : String
    , zbiorInfoText : String
    , zbiorNoData : String
    , zbiorMode : String
    , zbiorHive : String
    , zbiorWholeSeason : String
    , zbiorClearRange : String
    , hiveActivity : String
    , hiveInactiveInfo : String
    }


polish : CommercialHivesTranslations
polish =
    { localize = localizeCommercialHives PL, isEnglish = False, hives = "Ule towarowe", noHives = "Brak uli", addHive = "+ Dodaj Nowy Ul", karmienie = "Karmienie i zimowla", varroaMonitoring = "Monitorowanie warrozy", varroaChart = "Wykres warrozy", varroaHives = "Ule", varroaSelectHive = "Wybierz ulę:", varroaAllHives = "Wszystkie ule", varroaRefresh = "Odśwież", varroaNewMeasurement = "Nowy pomiar warrozy", varroaInsertionDate = "Data włożenia wkładki", varroaRemovalDate = "Data usunięcia pasków", varroaMiteCount = "Liczba roztoczy", varroaBeeCount = "Liczba pszczół", varroaNotes = "Notatka", varroaSaveMeasurement = "Zapisz pomiar", varroaNoMeasurements = "Brak pomiarów warrozy.", varroaAddFirst = "Dodaj pierwszy pomiar w panelu po prawej.", varroaLoading = "Ładowanie pomiarów warrozy…", varroaSelectAll = "Wszystkie", back = "", delete = "", frameType = "", settings = "Ustawienia", zbior = "Zbiór", zbiorEvents = "Wydarzenia", zbiorCumulative = "Skumulowane", zbiorInfoText = "Wykres zbiera zbiory miodu z akcji „Miodobranie” we wszystkich ulach tej pasieki. Nowy zbiór dodasz w karcie ula, w sekcji „Szybka notatka”.", zbiorNoData = "Brak danych o zbiorach", zbiorMode = "Tryb wykresu", zbiorHive = "Ul"    , zbiorWholeSeason = "Cały sezon", zbiorClearRange = "Wyczyść"    , hiveActivity = "Aktywność uli", hiveInactiveInfo = "Nieaktywne ule nie generują zadań w todo i są poszarzone na liście." }


english : CommercialHivesTranslations
english =
    { localize = localizeCommercialHives EN, isEnglish = True, hives = "Commercial hives", noHives = "No hives", addHive = "+ Add New Hive", karmienie = "Feeding & wintering", varroaMonitoring = "Varroa monitoring", varroaChart = "Varroa chart", varroaHives = "Hives", varroaSelectHive = "Select hive:", varroaAllHives = "All hives", varroaRefresh = "Refresh", varroaNewMeasurement = "New varroa measurement", varroaInsertionDate = "Strip insertion date", varroaRemovalDate = "Strip removal date", varroaMiteCount = "Mite count", varroaBeeCount = "Bee count", varroaNotes = "Notes", varroaSaveMeasurement = "Save measurement", varroaNoMeasurements = "No varroa measurements.", varroaAddFirst = "Add the first measurement in the panel on the right.", varroaLoading = "Loading varroa measurements…", varroaSelectAll = "All", back = "", delete = "", frameType = "", settings = "Settings", zbior = "Harvest", zbiorEvents = "Events", zbiorCumulative = "Cumulative", zbiorInfoText = "The chart collects honey harvests from the \"Honey harvest\" action in all hives of this apiary. Add a new harvest in the hive card, in the \"Quick note\" section.", zbiorNoData = "No harvest data", zbiorMode = "Chart mode", zbiorHive = "Hive"    , zbiorWholeSeason = "Whole season", zbiorClearRange = "Clear"    , hiveActivity = "Hive activity", hiveInactiveInfo = "Inactive hives do not generate to-do tasks and are dimmed on the list." }


localizeCommercialHives : Language -> String -> String
localizeCommercialHives language value =
    case language of
        PL ->
            value

        EN ->
            case value of
                "Pasieka: " ->
                    "Apiary: "

                "Opalitek " ->
                    "Tag "

                "Linia: " ->
                    "Line: "

                "Metoda oceny porażenia warrozą rodziny" ->
                    "Varroa infestation assessment method"

                "Data włożenia wkładki" ->
                    "Insert tray date"

                "Data wyjęcia wkładki" ->
                    "Removal date"

                "Data pomiaru" ->
                    "Measurement date"

                "Liczba pszczół" ->
                    "Bee count"

                "np. 300 (85 ml) albo 400 (100 ml)" ->
                    "e.g. 300 (85 ml) or 400 (100 ml)"

                "Zapisz pomiar" ->
                    "Save measurement"

                "Wynik: " ->
                    "Result: "

                "Pomiar zapisuje się jako notatka tego ula i pojawi się na wykresie warrozy na pasieczysku." ->
                    "The measurement is saved as a note of this hive and will appear on the apiary varroa chart."

                "szt./dzień" ->
                    "mites/day"

                "Wykres zbiera pomiary warrozy ze wszystkich uli tej pasieki. Nowy pomiar dodasz w karcie ula, w sekcji „Monitorowanie warrozy”." ->
                    "The chart collects varroa measurements from all hives in this apiary. Add a new measurement in the hive card, in the “Varroa monitoring” section."

                "Wszystkie serie widoczne. Oczekiwane podwojenie populacji to 3–4 tygodnie. Kliknij nazwę ula w legendzie, aby filtrować." ->
                    "All series visible. The expected population doubling is 3–4 weeks. Click a hive name in the legend to filter."

                "Zielone i czerwone linie oraz strefy pokazują bezpieczny i alarmowy próg porażenia z Ustawień (wspólne dla wszystkich pasieczysk), interpolowane między miesiącami." ->
                    "The green and red lines and zones show the safe and alarm infestation thresholds from Settings (shared by all apiaries), interpolated between months."

                "Zabieg leczenia warrozy (jednodniowy)" ->
                    "Varroa treatment (one-day)"

                "Zabieg leczenia warrozy (okres od–do)" ->
                    "Varroa treatment (date range)"

                "Pominięto " ->
                    "Skipped "

                " pomiarów o nieprawidłowym formacie." ->
                    " measurements in an invalid format."

                "Zadanie do zrobienia" ->
                    "To-do task"

                "Poławianie pyłku" ->
                    "Pollen collection"

                "Opróżnij poławiacz pyłku" ->
                    "Empty the pollen trap"

                "Wyjmij paski na warrozę" ->
                    "Remove varroa strips"

                "Ładowanie zbiorów pyłku…" ->
                    "Loading pollen collections…"

                "Ponów" ->
                    "Retry"

                "Wybierz ul" ->
                    "Select hive"

                "Wszystkie ule" ->
                    "All hives"

                "Cały sezon" ->
                    "Whole season"

                "Ilość pyłku (g)" ->
                    "Pollen amount (g)"

                "Data „od” nie może być późniejsza niż data „do”." ->
                    "The “from” date cannot be later than the “to” date."

                "Brak pobrań pyłku w wybranym zakresie dat." ->
                    "No pollen collections in the selected date range."

                "Wyczyść zakres dat, aby zobaczyć wszystkie pobrania." ->
                    "Clear the date range to see all collections."

                "Brak pobrań pyłku." ->
                    "No pollen collections."

                "Dodaj pobranie pyłku w zakładce „Poławianie pyłku” karty ula." ->
                    "Add a pollen collection in the “Pollen collection” tab of the hive card."

                "Wykres pobrań pyłku (g) w kolejnych datach." ->
                    "Pollen collection chart (g) over consecutive dates."

                "Punkty: " ->
                    "Points: "

                "Wykres zbiera pobrania pyłku ze wszystkich uli tej pasieki. Nowe pobranie zapiszesz w karcie ula, w zakładce „Poławianie pyłku”, albo szybką akcją „Pobrano pyłek”." ->
                    "The chart collects pollen collections from all hives in this apiary. Add a new collection in the hive card, in the “Pollen collection” tab, or with the “Pollen collected” quick action."

                "Ule" ->
                    "Hives"

                "Akcje grupowe" ->
                    "Group actions"

                "Wybierz ule i zapisz osobną notatkę w każdym ulu." ->
                    "Select hives and save a separate note in each hive."

                "wybranych uli" ->
                    "selected hives"

                "Brak uli w tej pasiece." ->
                    "There are no hives in this apiary."

                "Wybierz co najmniej jeden ul." ->
                    "Select at least one hive."

                "Typ akcji" ->
                    "Action type"

                "Data" ->
                    "Date"

                "Typ pokarmu" ->
                    "Feed type"

                "Ilość" ->
                    "Amount"

                "Rodzaj zabiegu" ->
                    "Treatment type"

                "Ilość środka" ->
                    "Treatment amount"

                "Ilość (g)" ->
                    "Amount (g)"

                "Liczba ramek" ->
                    "Frame count"

                "Wybierz co najmniej jeden ul i podaj prawidłowe wartości dla wszystkich wybranych uli." ->
                    "Select at least one hive and enter valid values for every selected hive."

                "Zapisywanie…" ->
                    "Saving…"

                "Zapisz akcję" ->
                    "Save action"

                "Wyniki zapisów" ->
                    "Save results"

                "zapisano" ->
                    "saved"

                "błąd" ->
                    "failed"

                "oczekuje" ->
                    "pending"

                "Ponów błędne zapisy" ->
                    "Retry failed saves"

                "Ustawienia pasieczyska" ->
                    "Apiary settings"

                "Funkcja w przygotowaniu" ->
                    "Feature coming soon"

                "Ta funkcja jest w przygotowaniu i nie ma jeszcze danych ani formularza." ->
                    "This feature is being prepared and has no data or form yet."

                "Brak danych pasieczyska." ->
                    "No apiary data."

                "Nazwa pasieczyska:" ->
                    "Apiary name:"

                "Metoda pomiaru warrozy" ->
                    "Varroa measurement method"

                "Włącz poławianie pyłku" ->
                    "Enable pollen trapping"

                "Co ile dni opróżniać poławiacz dennicowy" ->
                    "How often to empty the bottom-mounted pollen trap (days)"

                "Co ile dni opróżniać poławiacz powałkowy" ->
                    "How often to empty the top-mounted pollen trap (days)"

                "Interwał opróżniania poławiacza musi być liczbą całkowitą większą lub równą 1." ->
                    "The pollen trap emptying interval must be a whole number of 1 or more."

                "Poławiacz pyłku dla całej pasieki" ->
                    "Pollen trap for the whole apiary"

                "Wybierz…" ->
                    "Select…"

                "Brak (wyłącz na całej pasiece)" ->
                    "None (disable for the whole apiary)"

                "Zastosuj do wszystkich uli" ->
                    "Apply to all hives"

                "Pasieka nie ma jeszcze uli." ->
                    "This apiary has no hives yet."

                "Link NFC pasieczyska" ->
                    "Apiary NFC link"

                "Ta przeglądarka nie obsługuje Web NFC. Link możesz skopiować ręcznie." ->
                    "This browser does not support Web NFC. You can copy the link manually."

                "Ładowanie statystyk zbiorów…" ->
                    "Loading harvest statistics…"

                "Tryb wykresu" ->
                    "Chart mode"

                "Wydarzenia" ->
                    "Events"

                "Skumulowane" ->
                    "Cumulative"

                "Ul" ->
                    "Hive"

                "Ul " ->
                    "Hive "

                "Od" ->
                    "From"

                "Do" ->
                    "To"

                "Data od" ->
                    "From date"

                "Data do" ->
                    "To date"

                "Data \"od\" nie może być późniejsza niż data \"do\"." ->
                    "The \"from\" date cannot be later than the \"to\" date."

                "Wyczyść" ->
                    "Clear"

                "Aktywność uli" ->
                    "Hive activity"

                "Nieaktywne ule nie generują zadań w todo i są poszarzone na liście." ->
                    "Inactive hives do not generate to-do tasks and are dimmed on the list."

                "Odśwież" ->
                    "Refresh"

                "Brak danych o zbiorach" ->
                    "No harvest data"

                "Wykres zbiera zbiory miodu z akcji „Miodobranie” we wszystkich ulach tej pasieki. Nowy zbiór dodasz w karcie ula, w sekcji „Szybka notatka”." ->
                    "The chart collects honey harvests from the \"Honey harvest\" action in all hives of this apiary. Add a new harvest in the hive card, in the \"Quick note\" section."

                "punktów" ->
                    "points"

                "Wykres zbiorów miodu, tryb " ->
                    "Honey harvest chart, mode "

                "Adres e-mail" ->
                    "Email address"

                "Dodaj" ->
                    "Add"

                _ ->
                    value


translationValues : CommercialHivesTranslations -> List String
translationValues t =
    [t.hives, t.noHives, t.addHive, t.karmienie, t.varroaMonitoring, t.varroaChart, t.varroaHives, t.varroaSelectHive, t.varroaAllHives, t.varroaRefresh, t.varroaNewMeasurement, t.varroaInsertionDate, t.varroaRemovalDate, t.varroaMiteCount, t.varroaBeeCount, t.varroaNotes, t.varroaSaveMeasurement, t.varroaNoMeasurements, t.varroaAddFirst, t.varroaLoading, t.varroaSelectAll, t.settings, t.zbior, t.zbiorEvents, t.zbiorCumulative, t.zbiorInfoText, t.zbiorNoData, t.zbiorMode, t.zbiorHive, t.zbiorWholeSeason, t.zbiorClearRange, t.hiveActivity, t.hiveInactiveInfo]

