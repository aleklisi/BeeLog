module I18n.Common exposing (CommonTranslations, english, localizeCommon, polish, translationValues)

import String
import Types.Language exposing (Language(..))


type alias CommonTranslations =
    { localize : String -> String
    , isEnglish : Bool
    , back : String
    , settings : String
    , commercialApiaries : String
    , matingApiaries : String
    , queen : String
    , noQueen : String
    , loginTitle : String
    , loginDescription : String
    , loginButton : String
    , accessDeniedTitle : String
    , accessDeniedMessage : String -> String
    , accessConfigErrorTitle : String
    , accessConfigErrorMessage : String
    , loggedInAs : String
    , logout : String
    , mainNavigation : String
    , menu : String
    , toDo : String
    , add : String
    , save : String
    , cancel : String
    , delete : String
    , edit : String
    , enabled : String
    , remove : String
    , frameType : String
    , moveUp : String
    , moveDown : String
    , queenRearing : String
    , moveMatingHive : String
    , profileNotFound : String
    , directoryTitle : String
    , directoryEmpty : String
    , directoryLoading : String
    , directoryError : String
    , offlineBanner : String
    , pendingWritesStatus : String
    , swUpdateBanner : String
    , swUpdateRefresh : String
    , dismiss : String
    }


polish : CommonTranslations
polish =
    { localize = localizeCommon PL, isEnglish = False, back = "← Powrót", settings = "⚙️ Ustawienia", commercialApiaries = "Pasieczyska towarowe", matingApiaries = "Trutowiska", queen = "Matka", noQueen = "Brak matki", loginTitle = "Witaj w BeeLog", loginDescription = "Zarządzaj pasieką, ulami i notatkami głosowymi w terenie.", loginButton = "Zaloguj przez Google", accessDeniedTitle = "Brak dostępu", accessDeniedMessage = \adminEmail -> if String.trim adminEmail == "" then "Nie masz dostępu do aplikacji, z prośbą o dostęp napisz do administratora" else "Nie masz dostępu do aplikacji, z prośbą o dostęp napisz do " ++ String.trim adminEmail, accessConfigErrorTitle = "Błąd konfiguracji dostępu", accessConfigErrorMessage = "Konfiguracja kontroli dostępu jest niedostępna lub niepoprawna. Skontaktuj się z administratorem aplikacji.", loggedInAs = "Zalogowane konto:", logout = "Wyloguj się", mainNavigation = "Nawigacja główna", menu = "Menu główne", toDo = "Zadania do zrobienia", add = "Dodaj", save = "Zapisz", cancel = "Anuluj", delete = "Usuń", edit = "Edytuj", enabled = "Włączony", remove = "Usuń", frameType = "Typ ramki:", moveUp = "Przesuń w górę", moveDown = "Przesuń w dół", queenRearing = "Hodowla matek", moveMatingHive = "Przenieś ulik na inne trutowisko", profileNotFound = "Nie znaleziono profilu", directoryTitle = "Nasze pasieki", directoryEmpty = "Brak opublikowanych profili. Wróć później.", directoryLoading = "Ładowanie katalogu…", directoryError = "Nie udało się pobrać katalogu. Spróbuj ponownie.", offlineBanner = "Tryb offline — zmiany zsynchronizują się po powrocie sieci.", pendingWritesStatus = "Oczekujące zapisy do synchronizacji…", swUpdateBanner = "Dostępna nowa wersja aplikacji.", swUpdateRefresh = "Odśwież", dismiss = "Zamknij" }


english : CommonTranslations
english =
    { localize = localizeCommon EN, isEnglish = True, back = "← Back", settings = "⚙️ Settings", commercialApiaries = "Commercial Apiaries", matingApiaries = "Mating Apiaries", queen = "Queen", noQueen = "No queen", loginTitle = "Welcome to BeeLog", loginDescription = "Manage your apiary, hives and voice notes in the field.", loginButton = "Sign in with Google", accessDeniedTitle = "Access denied", accessDeniedMessage = \adminEmail -> if String.trim adminEmail == "" then "You do not have access to the application. To request access, contact the administrator." else "You do not have access to the application. To request access, write to " ++ String.trim adminEmail, accessConfigErrorTitle = "Access configuration error", accessConfigErrorMessage = "The access-control configuration is missing or invalid. Contact the application administrator.", loggedInAs = "Signed in account:", logout = "Log out", mainNavigation = "Main navigation", menu = "Main menu", toDo = "To-Do", add = "Add", save = "Save", cancel = "Cancel", delete = "Delete", edit = "Edit", enabled = "Enabled", remove = "Remove", frameType = "Frame type:", moveUp = "Move up", moveDown = "Move down", queenRearing = "Queen rearing", moveMatingHive = "Move mating hive to another apiary", profileNotFound = "Profile not found", directoryTitle = "Our apiaries", directoryEmpty = "No published profiles yet. Come back later.", directoryLoading = "Loading directory…", directoryError = "Could not load directory. Please try again.", offlineBanner = "Offline mode — changes will sync when you reconnect.", pendingWritesStatus = "Changes pending sync…", swUpdateBanner = "A new version of BeeLog is available.", swUpdateRefresh = "Refresh", dismiss = "Close" }


localizeCommon : Language -> String -> String
localizeCommon language value =
    case language of
        PL ->
            case value of
                "Biały opalitek" -> "⚪ Biały opalitek"
                "Biały" -> "⚪ Biały"
                "Żółty" -> "🟡 Żółty"
                "Czerwony" -> "🔴 Czerwony"
                "Zielony" -> "🟢 Zielony"
                "Niebieski" -> "🔵 Niebieski"
                "Czarny" -> "⚫ Czarny"
                "Nie / Czarny opalitek" -> "❗Brak matki"
                _ ->
                    value

        EN ->
            case value of
                "Biały opalitek" -> "⚪ Biały opalitek"
                "yellow" -> "🟡 Żółty"
                "red" -> "🔴 Czerwony"
                "green" -> "🟢 Zielony"
                "blue" -> "🔵 Niebieski"
                "Polityka prywatności" -> "Privacy policy"
                "Brak matki w ulu" -> "No queen in the hive"
                "Sprawdź, czy matka się wygryzła" -> "Check whether the queen has emerged"
                "Minął oczekiwany termin unasiennienia matki" -> "The expected queen mating date has passed"
                "Minął deadline 30 dni od wygryzienia – matka nadal nieunasienniona" -> "The 30-day deadline after emergence has passed; the queen is still unmated"
                "Matka: " -> "Queen: "
                "Biały" -> "⚪ White"
                "Żółty" -> "🟡 Yellow"
                "Czerwony" -> "🔴 Red"
                "Zielony" -> "🟢 Green"
                "Niebieski" -> "🔵 Blue"
                "Czarny" -> "⚫ Black"
                "Nie / Czarny opalitek" -> "❗ No queen"
                "Stan: " -> "Status: "
                "Teraz: " -> "Now: "
                "Wygryz.: " -> "Emergence: "
                "Unasien.: " -> "Mating: "
                "+30 dni: " -> "+30 days: "
                " ramek" -> " frames"
                "Korpus #" -> "Body #"
                "Brak opalitka" -> "No tag"
                "Opalit " -> "Tag "
                "Dane Techniczne:" -> "Technical data:"
                "Typ ula" -> "Hive type"
                "Typ ula:" -> "Hive type:"
                "Ul korpusowy" -> "Stacked hive"
                "Ul leżak" -> "Horizontal hive"
                "Szukaj po numerze serii lub ula…" -> "Search series or hive number…"
                "Szukaj serii po numerze lub ulu matki" -> "Search series by number or breeder queen hive"
                "Szukaj serii" -> "Search series"
                "Filtruj według statusu" -> "Filter by status"
                "Resetuj filtry" -> "Reset filters"
                "Wyczyść filtry" -> "Clear filters"
                "Brak serii spełniających kryteria." -> "No batches match the search criteria."
                "Brak serii." -> "No batches yet."
                "Wszystkie" -> "All"
                "Ul kombinowany" -> "Combined hive"
                "Typ ramki gniazdowej:" -> "Brood frame type:"
                "Typ ramki nadstawkowej (nadstawki):" -> "Super frame type:"
                "Maksymalna liczba ramek w gnieździe:" -> "Maximum brood frames:"
                "Maksymalna liczba ramek w nadstawce:" -> "Maximum super frames:"
                "Liczba ramek gniazdowych:" -> "Number of brood frames:"
                "Brak" -> "None"
                "Powałkowy" -> "Top-mounted"
                "Dennicowy" -> "Bottom-mounted"
                "Link do NFC:" -> "NFC link:"
                "Brak linku" -> "No link"
                "📋 Kopiuj link do NFC" -> "📋 Copy NFC link"
                "Obecność Opalitka:" -> "Opalite tag:"
                "Tak (Opalitka)" -> "Yes (tagged)"
                "Kolor Opalitka:" -> "Tag color:"
                "Numer Opalitka:" -> "Tag number:"
                "Chwyć korpus i przeciągnij go na inny, aby zmienić kolejność." -> "Drag a hive body to reorder it."
                "Monitorowanie warrozy" -> "Varroa monitoring"
                "Naturalny osyp (szt./dzień)" -> "Natural mite drop (mites/day)"
                "Test pudrowy (roztocze na 100 pszczół)" -> "Powder test (mites per 100 bees)"
                "Obie metody" -> "Both methods"
                "Pomiar – naturalny osyp (szt./dzień): kółko" -> "Measurement – natural mite drop (mites/day): circle"
                "Pomiar – test pudrowy (roztocze na 100 pszczół): kwadrat" -> "Measurement – powder test (mites per 100 bees): square"
                "Wspólna dla wszystkich uli tej pasieki. Pomiary zapisane poprzednią metodą nie znikają — możesz je podejrzeć, wybierając metodę w selektorze podglądu na wykresie." -> "Shared by all hives in this apiary. Measurements recorded with the previous method do not disappear — you can view them by selecting the method in the chart preview selector."
                "Liczba roztoczy" -> "Mite count"
                "Odśwież" -> "Refresh"
                "Data" -> "Date"
                "Wynik" -> "Result"
                "Dzień pomiaru" -> "Measurement day"
                "Legenda" -> "Legend"
                "Pojedynczy pomiar warrozy (kolor = ul)" -> "Single varroa measurement (color = hive)"
                "Trend wykładniczy ula (linia przerywana w kolorze ula)" -> "Exponential trend for a hive (dashed line in the hive's color)"
                "Oczekiwane podwojenie populacji co 3 tygodnie" -> "Expected population doubling every 3 weeks"
                "Oczekiwane podwojenie populacji co 4 tygodnie" -> "Expected population doubling every 4 weeks"
                "Wyczyść" -> "Clear"
                "Data „od” nie może być późniejsza niż data „do”." -> "The “from” date cannot be later than the “to” date."
                "Brak pomiarów warrozy w wybranym zakresie dat." -> "No varroa measurements in the selected date range."
                "Wyczyść zakres dat, aby zobaczyć wszystkie pomiary." -> "Clear the date range to see all measurements."
                "Wykres warrozy" -> "Varroa chart"
                "Brak pomiarów warrozy." -> "No varroa measurements."
                "Dodaj pierwszy pomiar w karcie ula, w sekcji „Monitorowanie warrozy”." -> "Add the first measurement in the hive card, in the “Varroa monitoring” section."
                "Ładowanie pomiarów warrozy…" -> "Loading varroa measurements…"
                "Dane wykresu warrozy" -> "Varroa chart data"
                "Ul" -> "Hive"
                "pomiarów" -> "measurements"
                "podwojenie co " -> "doubling every "
                " tyg." -> " wks."
                "trend nie rośnie – brak czasu podwojenia" -> "trend is not rising – no doubling time"
                "brak dopasowanego trendu" -> "no fitted trend"
                "za mało dodatnich pomiarów do trendu" -> "too few positive measurements for a trend"
                "Brak pomiarów do wyliczenia trendu." -> "No measurements to calculate a trend."
                "Wybrano jeden ul – pasmo odniesienia 3–4 tygodnie widoczne. Oczekiwane podwojenie populacji to 3–4 tygodnie." -> "One hive selected – the 3–4 week reference band is visible. The expected population doubling is 3–4 weeks."
                "Wszystkie serie widoczne. Oczekiwane podwojenie populacji to 3–4 tygodnie. Kliknij nazwę ula w legendzie, aby filtrować." -> "All series visible. The expected population doubling is 3–4 weeks. Click a hive name in the legend to filter."
                "Bezpieczny próg porażenia" -> "Safe infestation threshold"
                "Próg alarmowy" -> "Alarm threshold"
                "Strefa bezpieczna" -> "Safe zone"
                "Strefa ostrzegawcza" -> "Warning zone"
                "Strefa ryzyka" -> "Risk zone"
                "Zielone i czerwone linie oraz strefy pokazują bezpieczny i alarmowy próg porażenia z Ustawień (wspólne dla wszystkich pasieczysk), interpolowane między miesiącami." -> "The green and red lines and zones show the safe and alarm infestation thresholds from Settings (shared by all apiaries), interpolated between months."
                "Cały sezon" -> "Whole season"
                "Ramka pracy" -> "Work frame"
                "Kolejna sekcja do wycięcia: " -> "Next section to cut: "
                "Dane Uliku Weselnego" -> "Mating hive details"
                "Nazwa / Numer uliku:" -> "Mating hive name / number:"
                "🚚 Zmień pasieczysko" -> "🚚 Move apiary"
                "Spodziewany termin wygryzienia:" -> "Expected emergence date:"
                "Stan i Matka Pszczela" -> "Status and queen"
                "Tak" -> "Yes"
                "Nie" -> "No"
                "Rasa i linia matki:" -> "Queen breed and line:"
                "Oś czasu: brak daty wygryzienia" -> "Timeline: no emergence date"
                "Oś czasu cyklu matki:" -> "Queen cycle timeline:"
                "Do wygryzienia (jasno żółty)" -> "Until emergence (light yellow)"
                "Wygryzienie do unasiennienia (ciemno żółty)" -> "Emergence to mating (dark yellow)"
                "Okres po unasiennieniu" -> "After mating"
                "Po 30 dniach od wygryzienia (czerwony - deadline)" -> "More than 30 days after emergence (red - deadline)"
                "(B) Bezmatek" -> "(B) Queenless"
                "(M) Matecznik" -> "(M) Queen cell"
                "(N) Matka nieunasienniona" -> "(N) Unmated queen"
                "(PNU) Potencjalnie nieunasienniona" -> "(PNU) Potentially unmated"
                "(UNC) Matka unasienniona" -> "(UNC) Mated queen"
                "(PUNC) Potencjalnie unasieniona czerwiąca" -> "(PUNC) Potentially mated laying"
                "(P) Pusty ulik" -> "(P) Empty mating hive"
                "Nazwa pasieczyska" -> "Apiary name"
                "Identyfikator Pasiecznika (Właściciela)" -> "Apiary owner ID"
                "Anuluj" -> "Cancel"
                "Zapisz" -> "Save"
                "Edytuj" -> "Edit"
                "Usuń" -> "Delete"
                "← Powrót" -> "← Back"
                "BeeLog 🐝" -> "BeeLog 🐝"
                "✕" -> "✕"
                "!" -> "!"
                "i" -> "i"
                "📸 Zapisano zrzut ula jako notatkę!" -> "📸 Hive snapshot saved as a note!"
                "Błąd dekodowania pasieczysk" -> "Could not read apiaries"
                "Błąd dekodowania uli" -> "Could not read hives"
                "Błąd dekodowania ulików weselnych" -> "Could not read mating hives"
                "Błąd dekodowania notatek" -> "Could not read notes"
                "Zapotrzebowanie" -> "Demand"
                "Liczba matek:" -> "Number of queens:"
                "Linia matek:" -> "Queen line:"
                "Grupuj po trutowiskach" -> "Group by mating apiary"
                "Szukaj uliki / miejsce na poddanie mateczników / matki nieunasiennione" -> "Find mating hives / place for queen cells / unmated queens"
                "Szukaj matek unasiennionych czerwiących do zabrania" -> "Find mated laying queens to take"
                "Uwzględnij też PUNC" -> "Include PUNC"
                "Wyszukaj" -> "Search"
                "Liczba matek jest wymagana" -> "Number of queens is required"
                "Podaj liczbę większą od zera" -> "Enter a number greater than zero"
                "Wybierz tryb wyszukiwania" -> "Select a search mode"
                "Wynik zapotrzebowania" -> "Demand result"
                "Grupa" -> "Group"
                "Razem" -> "Total"
                "Brak pasujących ulików" -> "No matching mating hives"
                "Brak matki – gotowy na poddanie matecznika lub matki nieunasiennionej" -> "Queenless – ready for a queen cell or an unmated queen"
                "Matecznik poddany – oczekiwanie na wygryzienie matki" -> "Queen cell introduced – waiting for the queen to emerge"
                "Matka wygryziona – oczekiwanie na unasiennienie" -> "Queen emerged – waiting for mating"
                "Ulik pusty – gotowy na nową rodzinę" -> "Empty mating hive – ready for a new colony"
                "Dostępny do poddania" -> "Available for queen introduction"
                "Potencjalnie unasienniona czerwiąca (PUNC) – do weryfikacji" -> "Potentially mated laying (PUNC) – to verify"
                "Matka unasieniona i czerwiąca – gotowa do zabrania" -> "Mated laying queen – ready to take"
                "Data przeglądu" -> "Review date"
                "Ocena ogólna (1–10)" -> "Overall score (1–10)"
                "Rekomendacja" -> "Recommendation"
                "Zostawić matkę" -> "Keep the queen"
                "Obserwować" -> "Observe"
                "Wymienić matkę" -> "Replace the queen"
                "Eksportuj dane z oceny" -> "Export evaluation data"
                "Od" -> "From"
                "Do" -> "To"
                "Inne objawy" -> "Other symptoms"
                "Data przeglądu jest wymagana." -> "Review date is required."
                "Podaj prawidłową datę (RRRR-MM-DD)." -> "Enter a valid date (YYYY-MM-DD)."
                "Data przeglądu nie może być w przyszłości." -> "Review date cannot be in the future."
                "Podaj liczbę całkowitą nieujemną." -> "Enter a non-negative integer."
                "Podaj wartość od 1 do 10." -> "Enter a value from 1 to 10."
                "Podaj liczbę od 0 do 100." -> "Enter a number from 0 to 100."
                "Podaj liczbę nieujemną." -> "Enter a non-negative number."
                "Podaj wynik i metodę pomiaru Varroa." -> "Enter both the result and the Varroa measurement method."
                "Podaj nazwę pożytku i masę w kg dla każdego wiersza." -> "Enter a flow name and mass in kg for each row."
                "Wybierz „Brak” albo objawy chorób, nie oba." -> "Choose “None” or disease symptoms, not both."
                "Podaj prawidłowe daty zakresu (RRRR-MM-DD)." -> "Enter valid range dates (YYYY-MM-DD)."
                "Data „Do” nie może być wcześniejsza niż „Od”." -> "The “To” date cannot be earlier than “From”."
                _ ->
                    value


translationValues : CommonTranslations -> List String
translationValues t =
    [t.back, t.settings, t.commercialApiaries, t.matingApiaries, t.queen, t.noQueen, t.loginTitle, t.loginDescription, t.loginButton, t.accessDeniedTitle, t.accessDeniedMessage "admin@example.com", t.accessConfigErrorTitle, t.accessConfigErrorMessage, t.loggedInAs, t.logout, t.mainNavigation, t.menu, t.toDo, t.add, t.save, t.cancel, t.delete, t.edit, t.enabled, t.remove, t.frameType, t.moveUp, t.moveDown, t.queenRearing, t.moveMatingHive, t.profileNotFound, t.directoryTitle, t.directoryEmpty, t.directoryLoading, t.directoryError]
