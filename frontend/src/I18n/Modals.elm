module I18n.Modals exposing (ModalsTranslations, english, localizeModals, polish, translationValues)

import Types.Language exposing (Language(..))


type alias ModalsTranslations =
    { localize : String -> String
    , isEnglish : Bool
    }


polish : ModalsTranslations
polish =
    { localize = localizeModals PL, isEnglish = False }


english : ModalsTranslations
english =
    { localize = localizeModals EN, isEnglish = True }


localizeModals : Language -> String -> String
localizeModals language value =
    case language of
        PL ->
            value

        EN ->
            case value of
                "Czy na pewno chcesz usunąć pasieczysko \"" -> "Are you sure you want to delete apiary \""
                "\" wraz ze wszystkimi ulami i notatkami?" -> "\" and all its hives and notes?"
                "Czy na pewno chcesz usunąć ul \"" -> "Are you sure you want to delete hive \""
                "Czy na pewno chcesz usunąć ulik \"" -> "Are you sure you want to delete mating hive \""
                "Przenieś ulik: " -> "Move mating hive: "
                "Typ ramki:" -> "Frame type:"
                "Początkowa liczba ramek w gnieździe:" -> "Initial brood frame count:"
                "Początkowa liczba ramek w nadstawce:" -> "Initial super frame count:"
                "Początkowa liczba nadstawek:" -> "Initial number of supers:"
                "Czy posiada nadstawkę?" -> "Has a super?"
                "Metoda pomiaru warrozy" -> "Varroa measurement method"
                "Nowe Pasieczysko" -> "New apiary"
                "Nazwa pasieczyska:" -> "Apiary name:"
                "Typ pasieczyska:" -> "Apiary type:"
                "Pasieczysko towarowe" -> "Commercial apiary"
                "Trutowisko (uliki weselne)" -> "Mating apiary (mating hives)"
                "Edytuj Nazwę Pasieczyska" -> "Edit apiary name"
                "Włącz poławianie pyłku" -> "Enable pollen trapping"
                "Co ile dni opróżniać poławiacz dennicowy" -> "How often to empty the bottom-mounted pollen trap (days)"
                "Co ile dni opróżniać poławiacz powałkowy" -> "How often to empty the top-mounted pollen trap (days)"
                "Interwał opróżniania poławiacza musi być liczbą całkowitą większą lub równą 1." -> "The pollen trap emptying interval must be a whole number of 1 or more."
                "Poławiacz pyłku dla całej pasieki" -> "Pollen trap for the whole apiary"
                "Wybierz…" -> "Select…"
                "Powałkowy" -> "Top trap"
                "Dennicowy" -> "Bottom trap"
                "Brak (wyłącz na całej pasiece)" -> "None (disable for the whole apiary)"
                "Zastosuj do wszystkich uli" -> "Apply to all hives"
                "Zastosuj poławiacz do wszystkich uli" -> "Apply the pollen trap to all hives"
                "Pasieka:" -> "Apiary:"
                "Poławiacz:" -> "Pollen trap:"
                "Liczba uli:" -> "Hive count:"
                "Ule z już ustawionym tym samym poławiaczem zachowają daty; notatki pobrań pozostaną bez zmian." -> "Hives already set to this trap keep their dates; collection notes stay unchanged."
                "Poławiacz zostanie usunięty ze wszystkich uli i poławianie w pasiece zostanie wyłączone." -> "The pollen trap will be removed from all hives and pollen trapping will be disabled for the apiary."
                "Wyłącz poławiacz" -> "Disable pollen trap"
                "Zastosuj" -> "Apply"
                "Pasieka nie ma jeszcze uli." -> "This apiary has no hives yet."
                "Usuń Pasieczysko" -> "Delete apiary"
                "Nowy Ul" -> "New hive"
                "Nazwa / Numer ula:" -> "Hive name / number:"
                "np. Ul #04" -> "e.g. Hive #04"
                "Linia matki pszczelnej:" -> "Queen breed line:"
                "Wybierz linię…" -> "Select a line…"
                "Własna linia" -> "Custom line"
                "Wpisz własną linię:" -> "Enter custom line:"
                "np. Lokalna linia A" -> "e.g. Local line A"
                "Linia matki jest wymagana" -> "Queen line is required"
                "Nazwa ula jest wymagana" -> "Hive name is required"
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
                "Potwierdź usunięcie" -> "Confirm deletion"
                "Czy na pewno chcesz usunąć dostęp dla adresu " -> "Are you sure you want to remove access for address "
                " z pasieczyska \"" -> " from apiary \""
                "\"? Zmienią to uprawnienia dla tego adresu." -> "\"? This will change permissions for this address."
                "Opuść pasieczysko" -> "Leave apiary"
                "Czy na pewno chcesz opuścić pasieczysko " -> "Are you sure you want to leave apiary "
                "\"? Stracisz do niego dostęp." -> "\"? You will lose access to it."
                "Potwierdź opuszczenie" -> "Confirm leaving"
                "Adres e-mail" -> "Email address"
                "Dodaj" -> "Add"
                "Dostęp rozpocznie się przy następnym logowaniu zaproszonej osoby. Zaproszenie nie wysyła wiadomości e-mail." -> "Access starts at the invitee's next login. The invitation does not send an email."
                "Niepoprawny adres e-mail." -> "Invalid email address."
                "Adres musi być na liście dozwolonych (allowlista) w konsoli Firebase." -> "Address must be on the allowed list in Firebase console."
                "Właściciel" -> "Owner"
                "Eksportuj" -> "Export"
                "Eksportowanie…" -> "Exporting…"
                _ ->
                    value


translationValues : ModalsTranslations -> List String
translationValues _ =
    []
