module I18n.UlikDetail exposing (UlikDetailTranslations, english, localizeUlikDetail, polish, translationValues)

import Types.Language exposing (Language(..))


type alias UlikDetailTranslations =
    { localize : String -> String
    , isEnglish : Bool
    , matingHives : String
    , back : String
    , moveMatingHive : String
    , ulikMainTab : String
    , ulikSettingsTab : String
    }


polish : UlikDetailTranslations
polish =
    { localize = localizeUlikDetail PL, isEnglish = False, matingHives = "Uliki weselne", back = "", moveMatingHive = "", ulikMainTab = "Widok główny", ulikSettingsTab = "Ustawienia" }


english : UlikDetailTranslations
english =
    { localize = localizeUlikDetail EN, isEnglish = True, matingHives = "Mating hives", back = "", moveMatingHive = "", ulikMainTab = "Main view", ulikSettingsTab = "Settings" }


localizeUlikDetail : Language -> String -> String
localizeUlikDetail language value =
    case language of
        PL ->
            value

        EN ->
            case value of
                "Ładowanie uliku..." -> "Loading mating hive..."
                "Karta ula: " -> "Hive card: "
                "Aktualny stan: " -> "Current status: "
                "Czy jest tam matka:" -> "Is there a queen:"
                "Spodziewany termin unasiennienia (+10 dni):" -> "Expected mating date (+10 days):"
                "Oczekiwanie na unasiennienie (przed terminem)" -> "Waiting for mating (before expected date)"
                "W terminie (10-21 dni od wygryzienia)" -> "On time (10–21 days after emergence)"
                "✓ W terminie" -> "✓ On time"
                "Przekroczono termin (>21 dni)" -> "Past due (>21 days)"
                "✗ Przekroczony" -> "✗ Overdue"
                "Widok główny" -> "Main view"
                "Ustawienia" -> "Settings"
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
                "Historia zmian uliku" -> "Mating hive history"
                "Brak wpisów w historii" -> "No history entries"
                "Komora A" -> "Chamber A"
                "Komora B" -> "Chamber B"
                "Komora C" -> "Chamber C"
                "Komora D" -> "Chamber D"
                "Komora: " -> "Chamber: "
                _ ->
                    value


translationValues : UlikDetailTranslations -> List String
translationValues t =
    [ t.matingHives, t.ulikMainTab, t.ulikSettingsTab ]
