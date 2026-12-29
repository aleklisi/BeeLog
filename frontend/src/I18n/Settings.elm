module I18n.Settings exposing (SettingsTranslations, english, localizeSettings, polish, translationValues)

import Types.Language exposing (Language(..))


type alias SettingsTranslations =
    { localize : String -> String
    , isEnglish : Bool
    , general : String
    , language : String
    , polish : String
    , english : String
    , darkMode : String
    , lightMode : String
    , account : String
    , appearance : String
    , signedInEmail : String
    , sectionCommercial : String
    , sectionVarroaMonitoring : String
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
    , defaultUlikChambers : String
    , defaultUlikChambersHelp : String
    , enableQueenRearing : String
    , queenRearingDefaults : String
    , graftCount : String
    , starterDuration : String
    , isolationDay : String
    , emergenceDay : String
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
    , enableVarroaMonitoring : String
    , varroaMonitoringHelp : String
    , varroaMonitoringDisabledHelp : String
    , varroaThresholdsTitle : String
    , varroaThresholdsHelp : String
    , varroaThresholdMonth : String
    , varroaThresholdSafe : String
    , varroaThresholdAlarm : String
    , varroaThresholdOsyp : String
    , varroaThresholdPowder : String
    , varroaThresholdSave : String
    , varroaThresholdReset : String
    , varroaThresholdSaved : String
    , varroaThresholdInvalid : String
    , varroaThresholdEnableMonitoringHelp : String
    , back : String
    , settings : String
    , add : String
    , save : String
    , remove : String
    , queenRearing : String
    , tabPublicProfile : String
    , tabGeneral : String
    , tabCommercialApiaries : String
    , tabVarroaMonitoring : String
    , tabMatingApiaries : String
    , tabQueenRearing : String
    }


polish : SettingsTranslations
polish =
    { localize = localizeSettings PL, isEnglish = False, general = "Ogólne", language = "Język", polish = "Polski", english = "English", darkMode = "✨ Zmień na tryb ciemny", lightMode = "☀️ Zmień na tryb jasny", account = "Konto użytkownika", appearance = "Wygląd i motyw", signedInEmail = "Zalogowany adres e-mail:", sectionCommercial = "Pasieczyska towarowe", sectionVarroaMonitoring = "Monitorowanie warrozy", enableCommercial = "Włącz Pasieczyska Towarowe", commercialHelp = "Włącza lub wyłącza widoczność pasieczysk towarowych na głównej liście oraz w menu nawigacyjnym.", frameTypes = "Rodzaje ramek (Pasieka Towarowa)", frameTypesHelp = "Umożliwia konfigurację listy dostępnych rodzajów ramek (np. Dadant, Wielkopolski) dla uli towarowych.", newFrameType = "Nowy rodzaj ramki (np. Dadant)", sectionMating = "Trutowiska", enableMating = "Włącz Trutowiska", matingHelp = "Włącza lub wyłącza widoczność trutowisk oraz ulików weselnych w aplikacji.", ulikTypes = "Typy ulików weselnych", ulikTypesHelp = "Umożliwia konfigurację listy dostępnych typów ulików weselnych (np. Mini plus, Apidea).", newUlikType = "Nowy typ uliku (np. Apidea)", breedLines = "Rasy i linie matek pszczelich", breedLinesHelp = "Umożliwia konfigurację listy ras i linii matek pszczelich dostępnych przy obsłudze ulików weselnych.", newBreedLine = "Nowa rasa/linia (np. car. Galicja)", hatchingMatingDays = "Liczba dni od spodziewanego wygryzienia do spodziewanego unasiennienia", hatchingMatingHelp = "Określa liczbę dni (1-30) od wygryzienia matki do spodziewanej daty jej unasiennienia.", maxHistory = "Maksymalna liczba wydarzeń w historii ulika weselnego", maxHistoryHelp = "Ustala maksymalną liczbę wpisów historii przechowywanych dla pojedynczego ulika weselnego (10-60).", defaultUlikChambers = "Domyślna liczba komór uлика weselnego", defaultUlikChambersHelp = "Określa liczbę komór (1-4) tworzonych domyślnie w nowym uliku weselnym. Każda komora ma niezależny stan i matkę do unasiennienia.", enableQueenRearing = "Włącz hodowlę matek", queenRearingDefaults = "Wartości domyślne dla nowo rozpoczętych serii. Izolacja musi nastąpić po przeniesieniu do startera, a wygryzienie nie może poprzedzać izolacji.", graftCount = "Domyślna liczba larw do przełożenia", starterDuration = "Czas pracy startera (1–10 dni)", isolationDay = "Dzień izolacji", emergenceDay = "Przewidywany dzień wygryzienia", publicProfile = "Publiczny profil pszczelarza", publicProfileDescription = "Publiczne są tylko te pola. E-mail i ewidencja pasiek nie są wyświetlane.", publicAddressSlug = "Adres publiczny (slug)", displayName = "Nazwa wyświetlana", descriptionMarkdown = "Opis (Markdown, maks. 2000 znaków)", descriptionCharCount = "/2000", addressText = "Adres", phoneOptional = "Telefon (opcjonalny i publiczny)", choosePhoto = "Wybierz zdjęcie profilu (kompresowane do 400 KB)", removePhoto = "Usuń zdjęcie", photoPreview = "Podgląd zdjęcia profilu", publishProfile = "Opublikuj mój profil", previewPublicPage = "Podgląd strony publicznej", copyPublicLink = "Kopiuj link publiczny", confirmSlugChangeTitle = "Potwierdź zmianę adresu", confirmSlugChangeText = "Stary link i tag NFC przestaną działać. Kontynuować?", confirmSlugChangeButton = "Potwierdź zmianę adresu", cancelButton = "Anuluj", deleteProfile = "Usuń profil", slugHelper = "Slug to końcowa część publicznego adresu profilu, np. pasieka-lisiecka w https://<host>/pasieka-lisiecka. Dozwolone: małe litery, cyfry i myślniki, długość 3–40 znaków.", enableVarroaMonitoring = "Włącz monitorowanie warrozy", varroaMonitoringHelp = "Włącza podwidok monitorowania warrozy z wykresem i trendami dla pasieczysk towarowych.", varroaMonitoringDisabledHelp = "Najpierw włącz Pasieczyska Towarowe.", varroaThresholdsTitle = "Bezpieczne progi porażenia na kolejne miesiące", varroaThresholdsHelp = "Wartości są wspólne dla wszystkich pasieczysk i mają charakter orientacyjny. Na wykresie widoczne są progi metody używanej przez daną pasiekę.", varroaThresholdMonth = "Miesiąc", varroaThresholdSafe = "Poziom bezpieczny", varroaThresholdAlarm = "Poziom alarmowy", varroaThresholdOsyp = "Naturalny osyp (szt./dzień)", varroaThresholdPowder = "Test pudrowy (roztocze na 100 pszczół, %)", varroaThresholdSave = "Zapisz progi", varroaThresholdReset = "Przywróć domyślne", varroaThresholdSaved = "Zapisano progi.", varroaThresholdInvalid = "Nieprawidłowe wartości progów. Popraw pola oznaczone na czerwono i zapisz ponownie.", varroaThresholdEnableMonitoringHelp = "Włącz monitorowanie warrozy, aby edytować progi.", back = "", settings = "", add = "", save = "", remove = "", queenRearing = "", tabPublicProfile = "Profil publiczny", tabGeneral = "Ogólne", tabCommercialApiaries = "Pasieczyska towarowe", tabVarroaMonitoring = "Monitorowanie warrozy", tabMatingApiaries = "Trutowiska", tabQueenRearing = "Hodowla matek" }


english : SettingsTranslations
english =
    { localize = localizeSettings EN, isEnglish = True, general = "General", language = "Language", polish = "Polski", english = "English", darkMode = "✨ Switch to dark mode", lightMode = "☀️ Switch to light mode", account = "User account", appearance = "Appearance and theme", signedInEmail = "Signed-in email:", sectionCommercial = "Commercial Apiaries", sectionVarroaMonitoring = "Varroa monitoring", enableCommercial = "Enable commercial apiaries", commercialHelp = "Show or hide commercial apiaries on the main list and navigation menu.", frameTypes = "Frame types (Commercial apiary)", frameTypesHelp = "Configure available frame types (for example, Dadant or Wielkopolski) for commercial hives.", newFrameType = "New frame type (for example, Dadant)", sectionMating = "Mating Apiaries", enableMating = "Enable mating apiaries", matingHelp = "Show or hide mating apiaries and mating hives in the app.", ulikTypes = "Mating hive types", ulikTypesHelp = "Configure available mating hive types (for example, Mini plus or Apidea).", newUlikType = "New mating hive type (for example, Apidea)", breedLines = "Queen breeds and lines", breedLinesHelp = "Configure queen breeds and lines available when managing mating hives.", newBreedLine = "New breed/line (for example, car. Galicja)", hatchingMatingDays = "Days from expected emergence to expected mating", hatchingMatingHelp = "Number of days (1–30) from queen emergence to the expected mating date.", maxHistory = "Maximum mating hive history events", maxHistoryHelp = "Maximum history entries stored for one mating hive (10–60).", defaultUlikChambers = "Default number of mating hive chambers", defaultUlikChambersHelp = "Sets the number of chambers (1–4) created by default in a new mating hive. Each chamber has its own status and queen for mating.", enableQueenRearing = "Enable queen rearing", queenRearingDefaults = "Defaults for new batches. Isolating must follow transfer to the starter, and emergence cannot happen before isolation.", graftCount = "Default graft count", starterDuration = "Starter duration (1–10 days)", isolationDay = "Isolation day", emergenceDay = "Expected emergence day", publicProfile = "Public beekeeper profile", publicProfileDescription = "Only these fields are public. Your email and apiary records are never shown.", publicAddressSlug = "Public address (slug)", displayName = "Display name", descriptionMarkdown = "Description (Markdown, up to 2,000 characters)", descriptionCharCount = "/2000", addressText = "Address", phoneOptional = "Phone (optional and public)", choosePhoto = "Choose profile photo (compressed to 400 KB)", removePhoto = "Remove photo", photoPreview = "Profile photo preview", publishProfile = "Publish my profile", previewPublicPage = "Preview public page", copyPublicLink = "Copy public link", confirmSlugChangeTitle = "Confirm address change", confirmSlugChangeText = "The old public link and NFC tag will stop working. Continue?", confirmSlugChangeButton = "Confirm address change", cancelButton = "Cancel", deleteProfile = "Delete profile", slugHelper = "The slug is the last part of your public profile URL, e.g. pasieka-lisiecka in https://<host>/pasieka-lisiecka. Allowed: lowercase letters, numbers, and hyphens, 3–40 characters.", enableVarroaMonitoring = "Enable varroa monitoring", varroaMonitoringHelp = "Enables the varroa monitoring subview with chart and trends for commercial apiaries.", varroaMonitoringDisabledHelp = "First enable commercial apiaries.", varroaThresholdsTitle = "Safe infestation thresholds for the coming months", varroaThresholdsHelp = "Values are shared by all apiaries and are indicative only. The chart shows the thresholds for the method used by the apiary.", varroaThresholdMonth = "Month", varroaThresholdSafe = "Safe level", varroaThresholdAlarm = "Alarm level", varroaThresholdOsyp = "Natural mite drop (mites/day)", varroaThresholdPowder = "Powder test (mites per 100 bees, %)", varroaThresholdSave = "Save thresholds", varroaThresholdReset = "Restore defaults", varroaThresholdSaved = "Thresholds saved.", varroaThresholdInvalid = "Invalid threshold values. Correct the fields marked in red and save again.", varroaThresholdEnableMonitoringHelp = "Enable varroa monitoring to edit thresholds.", back = "", settings = "", add = "", save = "", remove = "", queenRearing = "", tabPublicProfile = "Public Profile", tabGeneral = "General", tabCommercialApiaries = "Commercial Apiaries", tabVarroaMonitoring = "Varroa Monitoring", tabMatingApiaries = "Mating Apiaries", tabQueenRearing = "Queen Rearing" }


localizeSettings : Language -> String -> String
localizeSettings language value =
    case language of
        PL ->
            value

        EN ->
            case value of
                "Prywatność i zgody" -> "Privacy & Consent"
                "Niezbędna pamięć przeglądarki" -> "Essential browser storage"
                "Zawsze aktywna: logowanie Firebase, ustawienia interfejsu i zapis tej decyzji." -> "Always active: Firebase sign-in, interface preferences and this choice."
                "Zawsze aktywne" -> "Always active"
                "Opcjonalna diagnostyka i analityka" -> "Optional diagnostics and analytics"
                "Opcja jest domyślnie wyłączona. Zmiana zostaje zapisana w tej przeglądarce." -> "Off by default. Your choice is saved in this browser."
                "Włącza podwidok monitorowania warrozy z wykresem i trendami dla pasieczysk towarowych. Metodę oceny porażenia warrozą (naturalny osyp albo test pudrowy) wybiera się dla każdej pasieki w sekcji „Monitorowanie warrozy” w karcie ula albo w zakładce „Ustawienia” widoku pasieki towarowej." -> "Enables the varroa monitoring subview with chart and trends for commercial apiaries. The varroa infestation assessment method (natural mite drop or powder test) is chosen for each apiary in the “Varroa monitoring” section of a hive card or in the “Settings” tab of the commercial apiary view."
                "Włącz ule w ocenie hodowlanej" -> "Enable breeding evaluation for hives"
                "Włącza formularz oceny hodowlanej dla wybranych uli towarowych." -> "Enables the breeding evaluation form for selected commercial hives."
                "Włącz poławianie pyłku" -> "Enable pollen trapping"
                "Włącza poławianie pyłku dla uli towarowych: zakładkę „Poławianie pyłku” w karcie ula, szybką akcję „Pobrano pyłek”, podwidok pasieki z wykresem zbiorów oraz alerty o opróżnieniu poławiacza. Poławiacz wybiera się osobno dla każdego ula w zakładce „Ustawienia” karty ula, a interwały opróżniania ustawia się w zakładce „Ustawienia” widoku pasieki towarowej." -> "Enables pollen trapping for commercial hives: the “Pollen trapping” tab in a hive card, the “Pollen collected” quick action, the apiary subview with the collection chart, and trap-emptying alerts. The trap is chosen separately for each hive in the “Settings” tab of a hive card, and emptying intervals are set in the “Settings” tab of the commercial apiary view."
                "Włącz karmienie i zimowłę" -> "Enable feeding and wintering"
                "Włącza zakładkę „Karmienie i zimowlą” w karcie ula oraz widok pasieczny z agregacjami karmienia i zimowania oraz eksportem CSV. Zapisy trafiają do historii ula jako strukturalne notatki." -> "Enables the “Feeding and wintering” tab in a hive card and the apiary view with feeding and wintering aggregates and CSV export. Entries are saved to the hive history as structured notes."
                "Najpierw włącz Pasieczyska Towarowe." -> "Enable Commercial Apiaries first."
                "Zapisano progi." -> "Thresholds saved."
                "Nieprawidłowe wartości progów. Popraw pola oznaczone na czerwono i zapisz ponownie." -> "Invalid threshold values. Correct the fields marked in red and save again."
                "Marzec" -> "March"
                "Kwiecień" -> "April"
                "Maj" -> "May"
                "Czerwiec" -> "June"
                "Lipiec" -> "July"
                "Sierpień" -> "August"
                "Wrzesień" -> "September"
                "Październik" -> "October"
                "Listopad" -> "November"
                "Domyślna liczba komór uлика weselnego" -> "Default number of mating hive chambers"
                "Określa liczbę komór (1-4) tworzonych domyślnie w nowym uliku weselnym. Każda komora ma niezależny stan i matkę do unasiennienia." -> "Sets the number of chambers (1–4) created by default in a new mating hive. Each chamber has its own status and queen for mating."
                _ ->
                    value


translationValues : SettingsTranslations -> List String
translationValues t =
    [t.general, t.language, t.polish, t.english, t.darkMode, t.lightMode, t.account, t.appearance, t.signedInEmail, t.sectionCommercial, t.sectionVarroaMonitoring, t.enableCommercial, t.commercialHelp, t.frameTypes, t.frameTypesHelp, t.newFrameType, t.sectionMating, t.enableMating, t.matingHelp, t.ulikTypes, t.ulikTypesHelp, t.newUlikType, t.breedLines, t.breedLinesHelp, t.newBreedLine, t.hatchingMatingDays, t.hatchingMatingHelp, t.maxHistory, t.maxHistoryHelp, t.defaultUlikChambers, t.defaultUlikChambersHelp, t.enableQueenRearing, t.queenRearingDefaults, t.graftCount, t.starterDuration, t.isolationDay, t.emergenceDay, t.publicProfile, t.publicProfileDescription, t.publicAddressSlug, t.displayName, t.descriptionMarkdown, t.descriptionCharCount, t.addressText, t.phoneOptional, t.choosePhoto, t.removePhoto, t.photoPreview, t.publishProfile, t.previewPublicPage, t.copyPublicLink, t.confirmSlugChangeTitle, t.confirmSlugChangeText, t.confirmSlugChangeButton, t.cancelButton, t.deleteProfile, t.slugHelper, t.enableVarroaMonitoring, t.varroaMonitoringHelp, t.varroaMonitoringDisabledHelp, t.varroaThresholdsTitle, t.varroaThresholdsHelp, t.varroaThresholdMonth, t.varroaThresholdSafe, t.varroaThresholdAlarm, t.varroaThresholdOsyp, t.varroaThresholdPowder, t.varroaThresholdSave, t.varroaThresholdReset, t.varroaThresholdSaved, t.varroaThresholdInvalid    , t.varroaThresholdEnableMonitoringHelp, t.tabPublicProfile, t.tabGeneral, t.tabCommercialApiaries, t.tabVarroaMonitoring, t.tabMatingApiaries, t.tabQueenRearing]
