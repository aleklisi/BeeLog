module I18n exposing (Translations, allTranslationValues, translationsFor)

import Types.Core exposing (Language(..))
import String

type alias Translations =
    { localize : String -> String
    , isEnglish : Bool
    , back : String
    , settings : String
    , general : String
    , language : String
    , polish : String
    , english : String
    , darkMode : String
    , lightMode : String
    , account : String
    , appearance : String
    , signedInEmail : String
    , commercialApiaries : String
    , matingApiaries : String
    , matingApiariesHeading : String
    , commercialApiariesHeading : String
    , apiaries : String
    , addApiary : String
    , noApiaries : String
    , noCommercialApiaries : String
    , noMatingApiaries : String
    , hives : String
    , noHives : String
    , matingHives : String
    , addHive : String
    , hive : String
    , queen : String
    , noQueen : String
    , loginTitle : String
    , loginDescription : String
    , loginButton : String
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
    , filterState : String
    , allStates : String
    , addMatingHive : String
    , frameType : String
    , moveUp : String
    , moveDown : String
    , sectionCommercial : String
    , enableCommercial : String
    , commercialHelp : String
    , frameTypes : String
    , frameTypesHelp : String
    , newFrameType : String
    , sectionMating : String
    , enableMating : String
    , matingHelp : String
    , ulikTypes : String
    , ulikTypesHelp : String
    , newUlikType : String
    , breedLines : String
    , breedLinesHelp : String
    , newBreedLine : String
    , hatchingMatingDays : String
    , hatchingMatingHelp : String
    , maxHistory : String
    , maxHistoryHelp : String
    , queenRearing : String
    , enableQueenRearing : String
    , queenRearingDefaults : String
    , graftCount : String
    , starterDuration : String
    , isolationDay : String
    , emergenceDay : String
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
    , moveMatingHive : String
    , publicProfile : String
    , publicProfileDescription : String
    , publicAddressSlug : String
    , displayName : String
    , descriptionMarkdown : String
    , descriptionCharCount : String
    , addressText : String
    , phoneOptional : String
    , choosePhoto : String
    , removePhoto : String
    , photoPreview : String
    , publishProfile : String
    , previewPublicPage : String
    , copyPublicLink : String
    , confirmSlugChangeTitle : String
    , confirmSlugChangeText : String
    , confirmSlugChangeButton : String
    , cancelButton : String
    , deleteProfile : String
    , slugHelper : String
    , profileNotFound : String
    , directoryTitle : String
    , directoryEmpty : String
    , directoryLoading : String
    , directoryError : String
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

    , varroaMonitoring : String
    , enableVarroaMonitoring : String
    , varroaMonitoringHelp : String
    , varroaMonitoringDisabledHelp : String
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
    }

translationsFor : Language -> Translations
translationsFor language =
    case language of
        PL ->
            { localize = localizeText PL, isEnglish = False, back = "← Powrót", settings = "⚙️ Ustawienia", general = "Ogólne", language = "Język", polish = "Polski", english = "English", darkMode = "✨ Zmień na tryb ciemny", lightMode = "☀️ Zmień na tryb jasny", account = "Konto użytkownika", appearance = "Wygląd i motyw", signedInEmail = "Zalogowany adres e-mail:", commercialApiaries = "Pasieczyska towarowe", matingApiaries = "Trutowiska", matingApiariesHeading = "Trutowiska", commercialApiariesHeading = "Pasieczyska towarowe", apiaries = "Twoje Pasieczyska", addApiary = "+ Dodaj Pasieczysko", noApiaries = "Brak pasieczysk.", noCommercialApiaries = "Brak pasieczysk towarowych. Utwórz pierwsze pasieczysko towarowe.", noMatingApiaries = "Brak trutowisk. Utwórz pierwsze trutowisko.", hives = "Ule towarowe", noHives = "Brak uli", matingHives = "Uliki weselne", addHive = "+ Dodaj Nowy Ul", hive = "Ul", queen = "Matka", noQueen = "Brak matki", loginTitle = "Witaj w BeeLog", loginDescription = "Zarządzaj pasieką, ulami i notatkami głosowymi w terenie.", loginButton = "Zaloguj przez Google", logout = "Wyloguj się", mainNavigation = "Nawigacja główna", menu = "Menu główne", toDo = "Zadania do zrobienia", add = "Dodaj", save = "Zapisz", cancel = "Anuluj", delete = "Usuń", edit = "Edytuj", enabled = "Włączony", remove = "Usuń", filterState = "Filtruj stan:", allStates = "Wszystkie stany", addMatingHive = "+ Dodaj Ulik Weselny", frameType = "Typ ramki:", moveUp = "Przesuń w górę", moveDown = "Przesuń w dół", sectionCommercial = "Pasieczyska towarowe", enableCommercial = "Włącz Pasieczyska Towarowe", commercialHelp = "Włącza lub wyłącza widoczność pasieczysk towarowych na głównej liście oraz w menu nawigacyjnym.", frameTypes = "Rodzaje ramek (Pasieka Towarowa)", frameTypesHelp = "Umożliwia konfigurację listy dostępnych rodzajów ramek (np. Dadant, Wielkopolski) dla uli towarowych.", newFrameType = "Nowy rodzaj ramki (np. Dadant)", sectionMating = "Trutowiska", enableMating = "Włącz Trutowiska", matingHelp = "Włącza lub wyłącza widoczność trutowisk oraz ulików weselnych w aplikacji.", ulikTypes = "Typy ulików weselnych", newUlikType = "Nowy typ uliku (np. Apidea)", ulikTypesHelp = "Umożliwia konfigurację listy dostępnych typów ulików weselnych (np. Mini plus, Apidea).", breedLines = "Rasy i linie matek pszczelich", breedLinesHelp = "Umożliwia konfigurację listy ras i linii matek pszczelich dostępnych przy obsłudze ulików weselnych.", newBreedLine = "Nowa rasa/linia (np. car. Galicja)", hatchingMatingDays = "Liczba dni od spodziewanego wygryzienia do spodziewanego unasiennienia", hatchingMatingHelp = "Określa liczbę dni (1-30) od wygryzienia matki do spodziewanej daty jej unasiennienia.", maxHistory = "Maksymalna liczba wydarzeń w historii ulika weselnego", maxHistoryHelp = "Ustala maksymalną liczbę wpisów historii przechowywanych dla pojedynczego ulika weselnego (10-60).", queenRearing = "Hodowla matek", enableQueenRearing = "Włącz hodowlę matek", queenRearingDefaults = "Wartości domyślne dla nowo rozpoczętych serii. Izolacja musi nastąpić po przeniesieniu do startera, a wygryzienie nie może poprzedzać izolacji.", graftCount = "Domyślna liczba larw do przełożenia", starterDuration = "Czas pracy startera (1–10 dni)", isolationDay = "Dzień izolacji", emergenceDay = "Przewidywany dzień wygryzienia", matingHivesTotal = "Uliki weselne (Razem: ", stateQueenless = "Bezmatek", stateCell = "Matecznik", stateEmptyMatingHive = "Pusty ulik", stateUnmated = "Matka nieunasienniona", stateMated = "Matka unasienniona", statePotentiallyUnmated = "Potencjalnie nieunasienniona", statePotentiallyMatedLaying = "Potencjalnie unasieniona czerwiąca", commercialHivesTotal = "Ule towarowe (Razem: ", noHivesShort = "Brak uli", moveMatingHive = "Przenieś ulik na inne trutowisko", publicProfile = "Publiczny profil pszczelarza", publicProfileDescription = "Publiczne są tylko te pola. E-mail i ewidencja pasiek nie są wyświetlane.", publicAddressSlug = "Adres publiczny (slug)", displayName = "Nazwa wyświetlana", descriptionMarkdown = "Opis (Markdown, maks. 2000 znaków)", descriptionCharCount = "/2000", addressText = "Adres", phoneOptional = "Telefon (opcjonalny i publiczny)", choosePhoto = "Wybierz zdjęcie profilu (kompresowane do 400 KB)", removePhoto = "Usuń zdjęcie", photoPreview = "Podgląd zdjęcia profilu", publishProfile = "Opublikuj mój profil", previewPublicPage = "Podgląd strony publicznej", copyPublicLink = "Kopiuj link publiczny", confirmSlugChangeTitle = "Potwierdź zmianę adresu", confirmSlugChangeText = "Stary link i tag NFC przestaną działać. Kontynuować?", confirmSlugChangeButton = "Potwierdź zmianę adresu", cancelButton = "Anuluj", deleteProfile = "Usuń profil", slugHelper = "Slug to końcowa część publicznego adresu profilu, np. pasieka-lisiecka w https://<host>/pasieka-lisiecka. Dozwolone: małe litery, cyfry i myślniki, długość 3–40 znaków.", profileNotFound = "Nie znaleziono profilu", directoryTitle = "Nasze pasieki", directoryEmpty = "Brak opublikowanych profili. Wróć później.", directoryLoading = "Ładowanie katalogu…", directoryError = "Nie udało się pobrać katalogu. Spróbuj ponownie.", zapotrzebowanie = "Zapotrzebowanie", liczbaMatek = "Liczba matek:", rasaLiniaMatki = "Rasa i linia matki", grupaPoTrutowiskach = "Grupuj po trutowiskach", szukajUlikiMateczniki = "Szukaj uliki / miejsce na poddanie mateczników / matki nieunasiennione", szukajMatkiCzerwi = "Szukaj matek unasiennionych czerwiących do zabrania", uwzglednijPunc = "Uwzględnij też PUNC", btnWyszukaj = "Wyszukaj", bladLiczbaMatekWymagana = "Liczba matek jest wymagana", bladLiczbaMatekDodatnia = "Podaj liczbę większą od zera", bladTrybWyszukiwaniaWymagany = "Wybierz tryb wyszukiwania", wynikZapotrzebowania = "Wynik zapotrzebowania", wynikGrupa = "Grupa", wynikRazem = "Razem", wynikBrakDopasowan = "Brak pasujących ulików", varroaMonitoring = "Monitorowanie warrozy", enableVarroaMonitoring = "Włącz monitorowanie warrozy", varroaMonitoringHelp = "Włącza podwidok monitorowania warrozy z wykresem i trendami dla pasieczysk towarowych.", varroaMonitoringDisabledHelp = "Najpierw włącz Pasieczyska Towarowe.", varroaChart = "Wykres warrozy", varroaHives = "Ule", varroaSelectHive = "Wybierz ulę:", varroaAllHives = "Wszystkie ule", varroaRefresh = "Odśwież", varroaNewMeasurement = "Nowy pomiar warrozy", varroaInsertionDate = "Data włożenia wkładki", varroaRemovalDate = "Data usunięcia pasków", varroaMiteCount = "Liczba roztoczy", varroaBeeCount = "Liczba pszczół", varroaNotes = "Notatka", varroaSaveMeasurement = "Zapisz pomiar", varroaNoMeasurements = "Brak pomiarów warrozy.", varroaAddFirst = "Dodaj pierwszy pomiar w panelu po prawej.", varroaLoading = "Ładowanie pomiarów warrozy…", varroaSelectAll = "Wszystkie" }

        EN ->
            { localize = localizeText EN, isEnglish = True, back = "← Back", settings = "⚙️ Settings", general = "General", language = "Language", polish = "Polski", english = "English", darkMode = "✨ Switch to dark mode", lightMode = "☀️ Switch to light mode", account = "User account", appearance = "Appearance and theme", signedInEmail = "Signed-in email:", commercialApiaries = "Commercial Apiaries", matingApiaries = "Mating Apiaries", matingApiariesHeading = "Mating Apiaries", commercialApiariesHeading = "Commercial Apiaries", apiaries = "Your Apiaries", addApiary = "+ Add Apiary", noApiaries = "No apiaries yet.", noCommercialApiaries = "No commercial apiaries yet. Create a commercial apiary to get started.", noMatingApiaries = "No mating apiaries yet. Create a mating apiary to get started.", hives = "Commercial hives", noHives = "No hives", matingHives = "Mating hives", addHive = "+ Add New Hive", hive = "Hive", queen = "Queen", noQueen = "No queen", loginTitle = "Welcome to BeeLog", loginDescription = "Manage your apiary, hives and voice notes in the field.", loginButton = "Sign in with Google", logout = "Log out", mainNavigation = "Main navigation", menu = "Main menu", toDo = "To-Do", add = "Add", save = "Save", cancel = "Cancel", delete = "Delete", edit = "Edit", enabled = "Enabled", remove = "Remove", filterState = "Filter by state:", allStates = "All states", addMatingHive = "+ Add Mating Hive", frameType = "Frame type:", moveUp = "Move up", moveDown = "Move down", sectionCommercial = "Commercial Apiaries", enableCommercial = "Enable commercial apiaries", commercialHelp = "Show or hide commercial apiaries on the main list and navigation menu.", frameTypes = "Frame types (Commercial apiary)", frameTypesHelp = "Configure available frame types (for example, Dadant or Wielkopolski) for commercial hives.", newFrameType = "New frame type (for example, Dadant)", sectionMating = "Mating Apiaries", enableMating = "Enable mating apiaries", matingHelp = "Show or hide mating apiaries and mating hives in the app.", ulikTypes = "Mating hive types", ulikTypesHelp = "Configure available mating hive types (for example, Mini plus or Apidea).", newUlikType = "New mating hive type (for example, Apidea)", breedLines = "Queen breeds and lines", breedLinesHelp = "Configure queen breeds and lines available when managing mating hives.", newBreedLine = "New breed/line (for example, car. Galicja)", hatchingMatingDays = "Days from expected emergence to expected mating", hatchingMatingHelp = "Number of days (1–30) from queen emergence to the expected mating date.", maxHistory = "Maximum mating hive history events", maxHistoryHelp = "Maximum history entries stored for one mating hive (10–60).", queenRearing = "Queen rearing", enableQueenRearing = "Enable queen rearing", queenRearingDefaults = "Defaults for new batches. Isolating must follow transfer to the starter, and emergence cannot happen before isolation.", graftCount = "Default graft count", starterDuration = "Starter duration (1–10 days)", isolationDay = "Isolation day", emergenceDay = "Expected emergence day", matingHivesTotal = "Mating hives (total: ", stateQueenless = "Queenless", stateCell = "Queen cell", stateEmptyMatingHive = "Empty mating hive", stateUnmated = "Unmated queen", stateMated = "Mated queen", statePotentiallyUnmated = "Potentially unmated", statePotentiallyMatedLaying = "Potentially mated laying", commercialHivesTotal = "Commercial hives (total: ", noHivesShort = "No hives", moveMatingHive = "Move mating hive to another apiary", publicProfile = "Public beekeeper profile", publicProfileDescription = "Only these fields are public. Your email and apiary records are never shown.", publicAddressSlug = "Public address (slug)", displayName = "Display name", descriptionMarkdown = "Description (Markdown, up to 2,000 characters)", descriptionCharCount = "/2000", addressText = "Address", phoneOptional = "Phone (optional and public)", choosePhoto = "Choose profile photo (compressed to 400 KB)", removePhoto = "Remove photo", photoPreview = "Profile photo preview", publishProfile = "Publish my profile", previewPublicPage = "Preview public page", copyPublicLink = "Copy public link", confirmSlugChangeTitle = "Confirm address change", confirmSlugChangeText = "The old public link and NFC tag will stop working. Continue?", confirmSlugChangeButton = "Confirm address change", cancelButton = "Cancel", deleteProfile = "Delete profile", slugHelper = "The slug is the last part of your public profile URL, e.g. pasieka-lisiecka in https://<host>/pasieka-lisiecka. Allowed: lowercase letters, numbers, and hyphens, 3–40 characters.", profileNotFound = "Profile not found", directoryTitle = "Our apiaries", directoryEmpty = "No published profiles yet. Come back later.", directoryLoading = "Loading directory…", directoryError = "Could not load directory. Please try again.", zapotrzebowanie = "Demand", liczbaMatek = "Number of queens:", rasaLiniaMatki = "Queen breed and line", grupaPoTrutowiskach = "Group by mating apiary", szukajUlikiMateczniki = "Find mating hives / place for queen cells / unmated queens", szukajMatkiCzerwi = "Find mated laying queens to take", uwzglednijPunc = "Include PUNC", btnWyszukaj = "Search", bladLiczbaMatekWymagana = "Number of queens is required", bladLiczbaMatekDodatnia = "Enter a number greater than zero", bladTrybWyszukiwaniaWymagany = "Select a search mode", wynikZapotrzebowania = "Demand result", wynikGrupa = "Group", wynikRazem = "Total", wynikBrakDopasowan = "No matching mating hives", varroaMonitoring = "Varroa monitoring", enableVarroaMonitoring = "Enable varroa monitoring", varroaMonitoringHelp = "Enables the varroa monitoring subview with chart and trends for commercial apiaries.", varroaMonitoringDisabledHelp = "First enable commercial apiaries.", varroaChart = "Varroa chart", varroaHives = "Hives", varroaSelectHive = "Select hive:", varroaAllHives = "All hives", varroaRefresh = "Refresh", varroaNewMeasurement = "New varroa measurement", varroaInsertionDate = "Strip insertion date", varroaRemovalDate = "Strip removal date", varroaMiteCount = "Mite count", varroaBeeCount = "Bee count", varroaNotes = "Notes", varroaSaveMeasurement = "Save measurement", varroaNoMeasurements = "No varroa measurements.", varroaAddFirst = "Add the first measurement in the panel on the right.", varroaLoading = "Loading varroa measurements…", varroaSelectAll = "All" }

localizeText : Language -> String -> String
localizeText language value =
    case language of
        PL ->
            translatePolishError value

        EN ->
            case value of
                "Biały opalitek" -> "⚪ Biały opalitek"
                "white" -> "⚪ Biały"
                "yellow" -> "🟡 Żółty"
                "red" -> "🔴 Czerwony"
                "green" -> "🟢 Zielony"
                "blue" -> "🔵 Niebieski"
                "Prywatność i zgody" -> "Privacy & Consent"
                "Niezbędna pamięć przeglądarki" -> "Essential browser storage"
                "Zawsze aktywna: logowanie Firebase, ustawienia interfejsu i zapis tej decyzji." -> "Always active: Firebase sign-in, interface preferences and this choice."
                "Zawsze aktywne" -> "Always active"
                "Opcjonalna diagnostyka i analityka" -> "Optional diagnostics and analytics"
                "Opcja jest domyślnie wyłączona. Zmiana zostaje zapisana w tej przeglądarce." -> "Off by default. Your choice is saved in this browser."
                "Polityka prywatności" -> "Privacy policy"
                "Nazwa Ula:" -> "Hive name:"
                "Do spodziewanego wygryzienia: matka powinna się wygryźć." -> "Until expected emergence: the queen should emerge."
                "Od wygryzienia do terminu unasiennienia: młoda matka dojrzewa i powinna odbyć loty godowe." -> "From emergence to expected mating: the young queen matures and should take mating flights."
                "Po spodziewanym terminie unasiennienia: matka powinna być już unasienniona." -> "After the expected mating date: the queen should be mated."
                "Po 30 dniach od wygryzienia: matka zbyt długo się nie unasienniła; sprawdź jej stan." -> "More than 30 days after emergence: the queen has not mated for too long; check her status."
                "Niebieska kreska pokazuje dzisiejszą datę." -> "The blue line marks today's date."
                "Wyjaśnienie kolorów osi czasu cyklu matki" -> "Queen cycle timeline color guide"
                "Brak matki w ulu" -> "No queen in the hive"
                "Sprawdź, czy matka się wygryzła" -> "Check whether the queen has emerged"
                "Minął oczekiwany termin unasiennienia matki" -> "The expected queen mating date has passed"
                "Minął deadline 30 dni od wygryzienia – matka nadal nieunasienniona" -> "The 30-day deadline after emergence has passed; the queen is still unmated"
                "Uliki wymagające akcji: " -> "Hives requiring action: "
                "Tylko wymagające akcji" -> "Action required only"
                "Brak ulików wymagających akcji." -> "No mating hives requiring action."
                "Brak ulików o wybranym stanie." -> "No mating hives with selected state."
                "Brak ulików w tym trutowisku." -> "No mating hives in this mating apiary."
                "Ładowanie uliku..." -> "Loading mating hive..."
                "Pasieka: " -> "Apiary: "
                "Trutowisko: " -> "Mating apiary: "
                "Karta Ula: " -> "Hive details: "
                "Ulik Weselny: " -> "Mating hive: "
                "Matka: " -> "Queen: "
                "Biały" -> "⚪ White"
                "Żółty" -> "🟡 Yellow"
                "Czerwony" -> "🔴 Red"
                "Zielony" -> "🟢 Green"
                "Niebieski" -> "🔵 Blue"
                "Stan: " -> "Status: "
                "Aktualny stan: " -> "Current status: "
                "Teraz: " -> "Now: "
                "Wygryz.: " -> "Emergence: "
                "Unasien.: " -> "Mating: "
                "+30 dni: " -> "+30 days: "
                "Ramka: " -> "Frame: "
                " | Maks. pojemność: " -> " | Max capacity: "
                " ramek" -> " frames"
                "Ramka nadstawki: " -> "Super frame: "
                " | Liczba ramek: " -> " | Frame count: "
                " | Liczba nadstawek: " -> " | Super count: "
                "Korpus #" -> "Body #"
                "Zapisz pełny stan ula jako notatkę" -> "Save the full hive state as a note"
                "Czy na pewno chcesz usunąć pasieczysko \"" -> "Are you sure you want to delete apiary \""
                "\" wraz ze wszystkimi ulami i notatkami?" -> "\" and all its hives and notes?"
                "Czy na pewno chcesz usunąć ul \"" -> "Are you sure you want to delete hive \""
                "Czy na pewno chcesz usunąć ulik \"" -> "Are you sure you want to delete mating hive \""
                "Przenieś ulik: " -> "Move mating hive: "
                "Opalitek " -> "Tag "
                "Brak opalitka" -> "No tag"
                "Bez opalitka" -> "No tag"
                "Brak matki" -> "No queen"
                "Opalit " -> "Tag "
                "Dane Techniczne" -> "Technical data"
                "Dane Techniczne:" -> "Technical data:"
                "Technical data" -> "Technical data"
                "Typ ula" -> "Hive type"
                "Matka Pszczela" -> "Queen"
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
                "Typ Ramki:" -> "Frame type:"
                "Typ ramki:" -> "Frame type:"
                "Typ ramki gniazdowej:" -> "Brood frame type:"
                "Typ ramki nadstawkowej (nadstawki):" -> "Super frame type:"
                "Maksymalna liczba ramek w gnieździe:" -> "Maximum brood frames:"
                "Maksymalna liczba ramek w nadstawce:" -> "Maximum super frames:"
                "Liczba ramek gniazdowych:" -> "Number of brood frames:"
                "Liczba ramek:" -> "Frame count:"
                "Liczba ramek w nadstawce:" -> "Frames in super:"
                "Początkowa liczba ramek w gnieździe:" -> "Initial brood frame count:"
                "Początkowa liczba ramek w nadstawce:" -> "Initial super frame count:"
                "Początkowa liczba nadstawek:" -> "Initial number of supers:"
                "Czy jest nadstawka" -> "Has a super"
                "Czy posiada nadstawkę?" -> "Has a super?"
                "Czy jest tam matka:" -> "Is there a queen:"
                "Poławiacz pyłku:" -> "Pollen trap:"
                "Brak" -> "None"
                "Powałkowy" -> "Top-mounted"
                "Dennicowy" -> "Bottom-mounted"
                "Link do NFC:" -> "NFC link:"
                "Brak linku" -> "No link"
                "📋 Kopiuj link do NFC" -> "📋 Copy NFC link"
                "Obecność Opalitka:" -> "Opalite tag:"
                "Tak (Opalitka)" -> "Yes (tagged)"
                "Nie / Czarny opalitek" -> "No / black tag"
                "Kolor Opalitka:" -> "Tag color:"
                "Numer Opalitka:" -> "Tag number:"
                "Edytor Korpusów" -> "Hive body editor"
                "Informacje o edytorze korpusów" -> "Hive body editor information"
                "Zarządzaj korpusami ula, obecnością matki w poszczególnych korpusach oraz kratami odgrodowymi." -> "Manage hive bodies, queen location, and queen excluders."
                "Chwyć korpus i przeciągnij go na inny, aby zmienić kolejność." -> "Drag a hive body to reorder it."
                "Przeciągnij korpus i upuść w górnej strefie, aby przenieść go nad inny, lub w dolnej strefie, aby umieścić go pod nim." -> "Drop it in the upper zone to move it above another body, or in the lower zone to place it below."
                "Konfiguracja Gniazda i Nadstawek" -> "Brood nest and supers"
                "Gniazdo:" -> "Brood nest:"
                "Nadstawka:" -> "Super:"
                "Nadstawki:" -> "Supers:"
                "Brak nadstawki (zaznacz pole „Czy jest nadstawka” w Danych Technicznych powyżej, aby dodać)." -> "No super (select “Has a super” in the technical data above to add one)."
                "➕ Dodaj nadstawkę" -> "➕ Add a super"
                "➖ Zabierz nadstawkę" -> "➖ Remove a super"
                "Notatki" -> "Notes"
                "Warroza" -> "Varroa"
                "Monitorowanie warrozy" -> "Varroa monitoring"
                "Metoda oceny porażenia warrozą rodziny" -> "Varroa infestation assessment method"
                "Metoda pomiaru warrozy" -> "Varroa measurement method"
                "Naturalny osyp (szt./dzień)" -> "Natural mite drop (mites/day)"
                "Test pudrowy (roztocze na 100 pszczół)" -> "Powder test (mites per 100 bees)"
                "Wspólna dla wszystkich uli tej pasieki. Zmiana metody ukryje na wykresie pomiary zapisane poprzednią metodą (wrócą po jej przywróceniu)." -> "Shared by all hives in this apiary. Changing the method hides measurements recorded with the previous method on the chart (they return when it is restored)."
                "Włącza podwidok monitorowania warrozy z wykresem i trendami dla pasieczysk towarowych. Metodę oceny porażenia warrozą (naturalny osyp albo test pudrowy) wybiera się dla każdej pasieki w sekcji „Monitorowanie warrozy” w karcie ula albo w oknie jej edycji (przycisk ✏️ na liście pasieczysk)." -> "Enables the varroa monitoring subview with chart and trends for commercial apiaries. The varroa infestation assessment method (natural mite drop or powder test) is chosen for each apiary in the “Varroa monitoring” section of a hive card or in its edit window (the ✏️ button on the apiary list)."
                "Data włożenia wkładki" -> "Insert tray date"
                "Data wyjęcia wkładki" -> "Removal date"
                "Data pomiaru" -> "Measurement date"
                "Liczba roztoczy" -> "Mite count"
                "Liczba pszczół" -> "Bee count"
                "np. 300 (85 ml) albo 400 (100 ml)" -> "e.g. 300 (85 ml) or 400 (100 ml)"
                "Zapisz pomiar" -> "Save measurement"
                "Wynik: " -> "Result: "
                "Pomiar zapisuje się jako notatka tego ula i pojawi się na wykresie warrozy na pasieczysku." -> "The measurement is saved as a note of this hive and will appear on the apiary varroa chart."
                "Wybierz ul:" -> "Select hive:"
                "Wszystkie ule" -> "All hives"
                "Odśwież" -> "Refresh"
                "Data" -> "Date"
                "Wynik" -> "Result"
                "Dzień pomiaru" -> "Measurement day"
                "Przerywana linia oznacza trend wykładniczy dla danego ula." -> "The dashed line shows the exponential trend for a hive."
                "Wyczyść" -> "Clear"
                "Data „od” nie może być późniejsza niż data „do”." -> "The “from” date cannot be later than the “to” date."
                "Brak pomiarów warrozy w wybranym zakresie dat." -> "No varroa measurements in the selected date range."
                "Wyczyść zakres dat, aby zobaczyć wszystkie pomiary." -> "Clear the date range to see all measurements."
                "szt./dzień" -> "mites/day"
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
                "Wykres zbiera pomiary warrozy ze wszystkich uli tej pasieki. Nowy pomiar dodasz w karcie ula, w sekcji „Monitorowanie warrozy”." -> "The chart collects varroa measurements from all hives in this apiary. Add a new measurement in the hive card, in the “Varroa monitoring” section."
                "Pominięto " -> "Skipped "
                " pomiarów zapisanych inną metodą lub o nieprawidłowym formacie." -> " measurements recorded with another method or in an invalid format."
                "Karmienie" -> "Feeding"
                "Przegląd" -> "Inspection"
                "Leczenie" -> "Treatment"
                "Dodaj tag" -> "Add tag"
                "Usuń tag" -> "Remove tag"
                "Filtruj:" -> "Filter:"
                "Brak notatek z tym tagiem" -> "No notes with this tag"
                "Zamknij listę tagów" -> "Close tag list"
                "Wszystkie tagi dodane" -> "All tags added"
                "Do zrobienia" -> "To do"
                "Zadanie do zrobienia" -> "To-do task"
                "Używa ramki pracy" -> "Uses a work frame"
                "Ramka pracy" -> "Work frame"
                "Kolejna sekcja do wycięcia: " -> "Next section to cut: "
                "Sekcja do wycięcia:" -> "Section to cut:"
                "Sekcja " -> "Section "
                "Data wycięcia:" -> "Cut date:"
                "Wytnij sekcję " -> "Cut section "
                "Ostatnie wycięcie: " -> "Last cut: "
                " (sekcja " -> " (section "
                "Wpisz notatkę lub użyj dyktowania głosowego..." -> "Enter a note or use voice dictation..."
                "🎤 Dyktuj" -> "🎤 Dictate"
                "Zapisz Notatkę" -> "Save note"
                "📸 Zrzut Ula" -> "📸 Hive snapshot"
                "🟧 Krata odgrodowa" -> "🟧 Queen excluder"
                "🟦 Szczelna folia nad korpusem" -> "🟦 Sealed film above the body"
                "Krata odgrodowa nad korpusem" -> "Queen excluder above the body"
                "Folia na korpusie" -> "Film on the body"
                "matka jest w tym korpusie" -> "the queen is in this body"
                "Matka" -> "Queen"
                "Otwarty wylotek w korpusie" -> "Open entrance in this body"
                "Otwiera wylotek w tym korpusie i pozwala prowadzić ul dwurodzinny." -> "Opens this body's entrance and allows a two-queen colony."
                "Upuść tutaj, aby przenieść korpus nad ten korpus" -> "Drop here to move the body above this one"
                "Upuść tutaj, aby przenieść korpus pod ten korpus" -> "Drop here to move the body below this one"
                "Dodaj korpus nad" -> "Add body above"
                "Dodaj korpus pod" -> "Add body below"
                "W ulu musi pozostać co najmniej jeden korpus" -> "At least one hive body must remain"
                "Usuń ten korpus" -> "Remove this body"
                "Dane Uliku Weselnego" -> "Mating hive details"
                "Nazwa / Numer uliku:" -> "Mating hive name / number:"
                "🚚 Zmień pasieczysko" -> "🚚 Move apiary"
                "Spodziewany termin wygryzienia:" -> "Expected emergence date:"
                "Spodziewany termin unasiennienia (+10 dni):" -> "Expected mating date (+10 days):"
                "Oczekiwanie na unasiennienie (przed terminem)" -> "Waiting for mating (before expected date)"
                "W terminie (10-21 dni od wygryzienia)" -> "On time (10–21 days after emergence)"
                "✓ W terminie" -> "✓ On time"
                "Przekroczono termin (>21 dni)" -> "Past due (>21 days)"
                "✗ Przekroczony" -> "✗ Overdue"
                "Stan i Matka Pszczela" -> "Status and queen"
                "➕ Poddano matecznik (M)" -> "➕ Queen cell added (M)"
                "➕ Poddano matkę nieunasiennioną (N)" -> "➕ Unmated queen added (N)"
                "🧹 Opróżnij ulik (P)" -> "🧹 Empty mating hive (P)"
                "🦋 Matka się wygryzła (N)" -> "🦋 Queen emerged (N)"
                "🦋 Potwierdź wygryzienie (N)" -> "🦋 Confirm queen emerged (N)"
                "❌ Matecznik się nie wygryzł (B)" -> "❌ Queen did not emerge (B)"
                "👑 Matka się unasienniła (UNC)" -> "👑 Queen mated (UNC)"
                "👑 Potwierdź unasiennienie (UNC)" -> "👑 Confirm queen mated (UNC)"
                "🏷️ Zaopalitkuj" -> "🏷️ Mark queen with tag"
                "⚠️ Matka strutowiała / zniknęła (B)" -> "⚠️ Queen became a drone layer / disappeared (B)"
                "Matka unasienniona / czerwi (pełny sukces uliku weselnego)" -> "Queen mated and laying (mating hive success)"
                "zabieram matkę (B)" -> "Queen removed (B)"
                "➕ Przejdź do Bezmatek (B)" -> "➕ Set as queenless (B)"
                "Tak" -> "Yes"
                "Nie" -> "No"
                "Rasa i linia matki:" -> "Queen breed and line:"
                "Historia zmian uliku" -> "Mating hive history"
                "Brak wpisów w historii" -> "No history entries"
                "Oś czasu: brak daty wygryzienia" -> "Timeline: no emergence date"
                "Oś czasu cyklu matki:" -> "Queen cycle timeline:"
                "Do wygryzienia (jasno żółty)" -> "Until emergence (light yellow)"
                "Wygryzienie do unasiennienia (ciemno żółty)" -> "Emergence to mating (dark yellow)"
                "Okres po unasiennieniu" -> "After mating"
                "Po 30 dniach od wygryzienia (czerwony - deadline)" -> "More than 30 days after emergence (red - deadline)"
                "Wyjaśnij kolory osi czasu" -> "Explain timeline colors"
                "(B) Bezmatek" -> "(B) Queenless"
                "(M) Matecznik" -> "(M) Queen cell"
                "(N) Matka nieunasienniona" -> "(N) Unmated queen"
                "(PNU) Potencjalnie nieunasienniona" -> "(PNU) Potentially unmated"
                "(UNC) Matka unasienniona" -> "(UNC) Mated queen"
                "(PUNC) Potencjalnie unasieniona czerwiąca" -> "(PUNC) Potentially mated laying"
                "(P) Pusty ulik" -> "(P) Empty mating hive"
                "Nowe Pasieczysko" -> "New apiary"
                "Nazwa pasieczyska:" -> "Apiary name:"
                "Nazwa pasieczyska" -> "Apiary name"
                "Typ pasieczyska:" -> "Apiary type:"
                "Pasieczysko towarowe" -> "Commercial apiary"
                "Trutowisko (uliki weselne)" -> "Mating apiary (mating hives)"
                "Edytuj Nazwę Pasieczyska" -> "Edit apiary name"
                "Usuń Pasieczysko" -> "Delete apiary"
                "Nowy Ul" -> "New hive"
                "Nazwa / Numer ula:" -> "Hive name / number:"
                "np. Ul #04" -> "e.g. Hive #04"
                "Usuń ul" -> "Delete hive"
                "Zmień nazwę ula" -> "Rename hive"
                "Nowy Ulik Weselny" -> "New mating hive"
                "np. Ulik #01" -> "e.g. Mating hive #01"
                "Usuń ulik weselny" -> "Delete mating hive"
                "Zmień nazwę uliku" -> "Rename mating hive"
                "Wybierz docelowe trutowisko:" -> "Choose destination mating apiary:"
                "Brak innych trutowisk do wyboru." -> "No other mating apiaries available."
                "Przenieś" -> "Move"
                "Czy opalitkowana?" -> "Is the queen marked?"
                "np. 42" -> "e.g. 42"
                "Identyfikator Pasiecznika (Właściciela)" -> "Apiary owner ID"
                "Anuluj" -> "Cancel"
                "Zapisz" -> "Save"
                "Potwierdź usunięcie" -> "Confirm deletion"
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
                "Włącz ule w ocenie hodowlanej" -> "Enable breeding evaluation for hives"
                "Włącza formularz oceny hodowlanej dla wybranych uli towarowych." -> "Enables the breeding evaluation form for selected commercial hives."
                "Najpierw włącz Pasieczyska Towarowe." -> "Enable Commercial Apiaries first."
                "Ul w ocenie" -> "Hive under evaluation"
                "Przegląd do oceny" -> "Breeding evaluation review"
                "Data przeglądu" -> "Review date"
                "Ocena ogólna (1–10)" -> "Overall score (1–10)"
                "Rekomendacja" -> "Recommendation"
                "Zostawić matkę" -> "Keep the queen"
                "Obserwować" -> "Observe"
                "Wymienić matkę" -> "Replace the queen"
                "Dodatkowe uwagi" -> "Additional notes"
                "Zapisz przegląd" -> "Save review"
                "Eksportuj dane z oceny" -> "Export evaluation data"
                "Eksportuj" -> "Export"
                "Eksportowanie…" -> "Exporting…"
                "Od" -> "From"
                "Do" -> "To"
                "Pożytek" -> "Honey flow"
                "Masa (kg)" -> "Mass (kg)"
                "Dodaj pożytek" -> "Add honey flow"
                "Usuń pożytek" -> "Remove honey flow"
                "Łącznie:" -> "Total:"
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
                _ -> translateErrorPrefix value


translatePolishError : String -> String
translatePolishError value =
    case value of
        "Enter a valid graft date." ->
            "Wprowadź prawidłową datę przekładania larw."

        "Invalid confirmation phrase." ->
            "Wpisana fraza jest nieprawidłowa."

        "No authenticated user." ->
            "Nie znaleziono zalogowanego użytkownika."

        "This colony is reserved by an active batch." ->
            "Ten ulik jest zarezerwowany przez aktywną serię."

        "A breeder queen referenced by a batch cannot be deleted. Retire it instead." ->
            "Nie można usunąć matki reprodukcyjnej powiązanej z serią. Zamiast tego ją wycofaj."

        "Select an active breeder queen." ->
            "Wybierz aktywną matkę reprodukcyjną."

        "Batch or starter is unavailable." ->
            "Seria lub starter jest niedostępny."

        "Only a planned batch can be started." ->
            "Można rozpocząć tylko zaplanowaną serię."

        "The selected starter is already reserved." ->
            "Wybrany starter jest już zarezerwowany."

        "Batch not found." ->
            "Nie znaleziono serii."

        "Accepted cell count must be between 1 and the graft count." ->
            "Liczba przyjętych mateczników musi wynosić od 1 do liczby przełożonych larw."

        "The selected finisher is already reserved." ->
            "Wybrany finisher jest już zarezerwowany."

        "Only a zero-acceptance starter batch can complete this way." ->
            "W ten sposób można zakończyć tylko serię, w której starter nie przyjął żadnego matecznika."

        "Enter an incubator bar number for an accepted batch." ->
            "Podaj numer listwy inkubacyjnej dla serii z przyjętymi matecznikami."

        "Emergence count is outside the accepted count." ->
            "Liczba wygryzionych matek wykracza poza liczbę przyjętych mateczników."

        "Unsupported batch transition." ->
            "Ta zmiana etapu serii nie jest obsługiwana."

        "Batch resource reservation is inconsistent." ->
            "Rezerwacja zasobu serii jest niespójna."

        "Isolation must follow starter transfer and emergence must not precede isolation." ->
            "Izolacja musi nastąpić po przeniesieniu do startera, a wygryzienie nie może jej poprzedzać."

        "Choose a breeder queen and enter a positive whole graft count." ->
            "Wybierz matkę reprodukcyjną i podaj dodatnią, całkowitą liczbę larw do przełożenia."

        "The queen-rearing schedule defaults are invalid." ->
            "Domyślne wartości harmonogramu hodowli matek są nieprawidłowe."

        "Enter a whole-number count for this transition." ->
            "Podaj całkowitą liczbę dla tego etapu."

        "Invalid document reference. Document references must have an even number of segments, but starterColonies has 1." ->
            "Nieprawidłowe odwołanie do dokumentu. Ścieżka dokumentu musi zawierać parzystą liczbę segmentów."

        "Missing or insufficient permissions." ->
            "Brak uprawnień do wykonania tej operacji."

        "The operation could not be completed because the network is unavailable." ->
            "Nie można wykonać operacji, ponieważ sieć jest niedostępna."

        _ ->
            translatePolishErrorPrefix value


translatePolishErrorPrefix : String -> String
translatePolishErrorPrefix value =
    let
        translatePrefix english polish =
            if String.startsWith english value then
                polish ++ String.dropLeft (String.length english) value
            else
                ""

        translated =
            [ translatePrefix "Invalid document reference. Document references must have an even number of segments" "Nieprawidłowe odwołanie do dokumentu. Ścieżka dokumentu musi zawierać parzystą liczbę segmentów"
            , translatePrefix "Queen-rearing data could not be read: " "Nie udało się odczytać danych hodowli matek: "
            , translatePrefix "Cannot migrate " "Nie można przenieść danych "
            ]
                |> List.filter ((/=) "")

        firebaseError =
            [ ( "auth/invalid-credential", "Nieprawidłowy adres e-mail lub hasło." )
            , ( "auth/wrong-password", "Nieprawidłowy adres e-mail lub hasło." )
            , ( "auth/user-not-found", "Nie znaleziono konta dla tego adresu e-mail." )
            , ( "auth/user-disabled", "To konto zostało wyłączone." )
            , ( "auth/email-already-in-use", "Konto z tym adresem e-mail już istnieje." )
            , ( "auth/weak-password", "Hasło jest zbyt słabe." )
            , ( "auth/too-many-requests", "Zbyt wiele prób. Spróbuj ponownie później." )
            , ( "auth/network-request-failed", "Nie udało się połączyć z usługą. Sprawdź połączenie internetowe." )
            , ( "firestore/permission-denied", "Brak uprawnień do wykonania tej operacji." )
            , ( "firestore/unavailable", "Usługa jest chwilowo niedostępna. Spróbuj ponownie później." )
            ]
                |> List.filter (\( code, _ ) -> String.contains code value)
    in
    List.head translated
        |> Maybe.withDefault (List.head firebaseError |> Maybe.map Tuple.second |> Maybe.withDefault value)


translateErrorPrefix : String -> String
translateErrorPrefix value =
    let
        translatePrefix polish english =
            if String.startsWith polish value then
                english ++ String.dropLeft (String.length polish) value
            else
                ""

        translated =
            [ translatePrefix "Błąd dekodowania pasieczysk: " "Could not read apiaries: "
            , translatePrefix "Błąd dekodowania uli: " "Could not read hives: "
            , translatePrefix "Błąd dekodowania ulików weselnych: " "Could not read mating hives: "
            , translatePrefix "Błąd dekodowania notatek: " "Could not read notes: "
            ]
                |> List.filter ((/=) "")
    in
    List.head translated |> Maybe.withDefault value

allTranslationValues : Translations -> List String
allTranslationValues t =
    [     t.back, t.settings, t.general, t.language, t.polish, t.english, t.darkMode, t.lightMode, t.account, t.appearance, t.signedInEmail, t.commercialApiaries, t.matingApiaries, t.matingApiariesHeading, t.commercialApiariesHeading, t.apiaries, t.addApiary, t.noApiaries, t.noCommercialApiaries, t.noMatingApiaries, t.hives, t.noHives, t.matingHives, t.addHive, t.hive, t.queen, t.noQueen, t.loginTitle, t.loginDescription, t.loginButton, t.logout, t.mainNavigation, t.menu, t.toDo, t.add, t.save, t.cancel, t.delete, t.edit, t.enabled, t.remove, t.filterState, t.allStates, t.addMatingHive, t.frameType, t.moveUp, t.moveDown, t.sectionCommercial, t.enableCommercial, t.commercialHelp, t.frameTypes, t.frameTypesHelp, t.newFrameType, t.sectionMating, t.enableMating, t.matingHelp, t.ulikTypes, t.ulikTypesHelp, t.newUlikType, t.breedLines, t.breedLinesHelp, t.newBreedLine, t.hatchingMatingDays, t.hatchingMatingHelp, t.maxHistory, t.maxHistoryHelp, t.queenRearing, t.enableQueenRearing, t.queenRearingDefaults, t.graftCount, t.starterDuration, t.isolationDay, t.emergenceDay, t.matingHivesTotal, t.stateQueenless, t.stateCell, t.stateEmptyMatingHive, t.stateUnmated, t.stateMated, t.commercialHivesTotal, t.noHivesShort, t.moveMatingHive, t.publicProfile, t.publicProfileDescription, t.publicAddressSlug, t.displayName, t.descriptionMarkdown, t.descriptionCharCount, t.addressText, t.phoneOptional, t.choosePhoto, t.removePhoto, t.photoPreview, t.publishProfile, t.previewPublicPage, t.copyPublicLink, t.confirmSlugChangeTitle, t.confirmSlugChangeText, t.confirmSlugChangeButton, t.cancelButton, t.deleteProfile, t.slugHelper, t.profileNotFound    , t.directoryTitle, t.directoryEmpty, t.directoryLoading, t.directoryError, t.zapotrzebowanie, t.liczbaMatek, t.rasaLiniaMatki, t.grupaPoTrutowiskach, t.szukajUlikiMateczniki, t.szukajMatkiCzerwi, t.uwzglednijPunc, t.btnWyszukaj, t.bladLiczbaMatekWymagana, t.bladLiczbaMatekDodatnia, t.bladTrybWyszukiwaniaWymagany, t.wynikZapotrzebowania, t.wynikGrupa, t.wynikRazem, t.wynikBrakDopasowan ]
