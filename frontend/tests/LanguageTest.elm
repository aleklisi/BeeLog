module LanguageTest exposing (suite)

import Expect
import I18n exposing (..)
import Json.Decode as Decode
import Test exposing (..)
import Types.Core exposing (..)
import Types.Language exposing (..)
import Types.Decoders exposing (decodeUserSettings)

suite : Test
suite =
    describe "language selection"
        [ test "both translation tables are complete" <|
            \_ ->
                Expect.all
                    [ \_ -> Expect.equal True (List.all (\value -> String.trim value /= "") (allTranslationValues (translationsFor PL)))
                    , \_ -> Expect.equal True (List.all (\value -> String.trim value /= "") (allTranslationValues (translationsFor EN)))
                    ] ()
        , test "language decoder maps supported values and falls back to Polish" <|
            \_ ->
                let
                    decode json = Decode.decodeString decodeUserSettings ("{\"frameTypes\":[],\"language\":" ++ json ++ "}")
                    language result = Result.map .language result
                in
                Expect.equal
                    [ Ok PL, Ok EN, Ok PL, Ok PL ]
                    [ language (decode "\"pl\""), language (decode "\"en\""), language (decode "\"de\""), language (Decode.decodeString decodeUserSettings "{\"frameTypes\":[]}") ]
        , test "legacy EN branches resolve via common slice" <|
            \_ ->
                let
                    t =
                        translationsFor EN

                    corpus : List ( String, String )
                    corpus =
                        [ ( "Biały opalitek", "⚪ Biały opalitek" ), ( "yellow", "🟡 Żółty" ), ( "red", "🔴 Czerwony" ), ( "green", "🟢 Zielony" ), ( "blue", "🔵 Niebieski" ), ( "Polityka prywatności", "Privacy policy" ), ( "Brak matki w ulu", "No queen in the hive" ), ( "Matka: ", "Queen: " ), ( "Biały", "⚪ White" ), ( "Żółty", "🟡 Yellow" ), ( "Czerwony", "🔴 Red" ), ( "Zielony", "🟢 Green" ), ( "Niebieski", "🔵 Blue" ), ( "Czarny", "⚫ Black" ), ( "Nie / Czarny opalitek", "❗ No queen" ), ( "Brak opalitka", "No tag" ), ( "Opalit ", "Tag " ) ]
                in
                Expect.equal True (List.all identity (List.map (\( key, expected ) -> t.common.localize key == expected) corpus))
        , test "kolory opalitków z emotkami i brak matki w języku polskim (common slice)" <|
            \_ ->
                let
                    t =
                        translationsFor PL

                    corpus : List ( String, String )
                    corpus =
                        [ ( "Biały opalitek", "⚪ Biały opalitek" ), ( "yellow", "yellow" ), ( "red", "red" ), ( "green", "green" ), ( "blue", "blue" ), ( "Polityka prywatności", "Polityka prywatności" ), ( "Brak matki w ulu", "Brak matki w ulu" ), ( "Matka: ", "Matka: " ), ( "Biały", "⚪ Biały" ), ( "Żółty", "🟡 Żółty" ), ( "Czerwony", "🔴 Czerwony" ), ( "Zielony", "🟢 Zielony" ), ( "Niebieski", "🔵 Niebieski" ), ( "Czarny", "⚫ Czarny" ), ( "Nie / Czarny opalitek", "❗Brak matki" ), ( "Brak opalitka", "Brak opalitka" ), ( "Opalit ", "Opalit " ) ]
                in
                Expect.equal True (List.all identity (List.map (\( key, expected ) -> t.common.localize key == expected) corpus))
        , test "legacy EN branches resolve via apiaryList slice" <|
            \_ ->
                let
                    t =
                        translationsFor EN

                    corpus : List ( String, String )
                    corpus =
                        [ ( "white", "⚪ Biały" ), ( "Uliki wymagające akcji: ", "Hives requiring action: " ), ( "Trutowisko: ", "Mating apiary: " ) ]
                in
                Expect.equal True (List.all identity (List.map (\( key, expected ) -> t.apiaryList.localize key == expected) corpus))
        , test "legacy PL literals stay unchanged via apiaryList slice" <|
            \_ ->
                let
                    t =
                        translationsFor PL

                    corpus : List ( String, String )
                    corpus =
                        [ ( "white", "⚪ Biały" ), ( "Uliki wymagające akcji: ", "Hives requiring action: " ), ( "Trutowisko: ", "Mating apiary: " ) ]
                in
                Expect.equal True (List.all identity (List.map (\( key, _ ) -> t.apiaryList.localize key == key) corpus))
        , test "legacy EN branches resolve via hiveDetail slice" <|
            \_ ->
                let
                    t =
                        translationsFor EN

                    corpus : List ( String, String )
                    corpus =
                        [ ( "Nazwa Ula:", "Hive name:" ), ( "Karta ula: ", "Hive card: " ), ( "Ramka: ", "Frame: " ), ( " | Maks. pojemność: ", " | Max capacity: " ), ( "Ramka nadstawki: ", "Super frame: " ), ( " | Liczba ramek: ", " | Frame count: " ), ( " | Liczba nadstawek: ", " | Super count: " ), ( "Zapisz pełny stan ula jako notatkę", "Save the full hive state as a note" ), ( "Dane Techniczne", "Technical data" ), ( "Technical data", "Technical data" ), ( "Matka Pszczela", "Queen" ), ( "Typ Ramki:", "Frame type:" ), ( "Liczba ramek:", "Frame count:" ), ( "Liczba ramek w nadstawce:", "Frames in super:" ), ( "Czy jest nadstawka", "Has a super" ), ( "Poławiacz pyłku:", "Pollen trap:" ), ( "Nie / Czarny opalitek", "❗ No queen" ), ( "Edytor Korpusów", "Hive body editor" ), ( "Informacje o edytorze korpusów", "Hive body editor information" ), ( "Zarządzaj korpusami ula, obecnością matki w poszczególnych korpusach oraz kratami odgrodowymi.", "Manage hive bodies, queen location, and queen excluders." ), ( "Przeciągnij korpus i upuść w górnej strefie, aby przenieść go nad inny, lub w dolnej strefie, aby umieścić go pod nim.", "Drop it in the upper zone to move it above another body, or in the lower zone to place it below." ), ( "Konfiguracja Gniazda i Nadstawek", "Brood nest and supers" ), ( "Gniazdo:", "Brood nest:" ), ( "Nadstawka:", "Super:" ), ( "Nadstawki:", "Supers:" ), ( "Brak nadstawki (zaznacz pole „Czy jest nadstawka” w Danych Technicznych powyżej, aby dodać).", "No super (select “Has a super” in the technical data above to add one)." ), ( "➕ Dodaj nadstawkę", "➕ Add a super" ), ( "➖ Zabierz nadstawkę", "➖ Remove a super" ), ( "Notatki", "Notes" ), ( "Warroza", "Varroa" ), ( "Karmienie", "Feeding" ), ( "Przegląd", "Inspection" ), ( "Leczenie", "Treatment" ), ( "Dodaj tag", "Add tag" ), ( "Usuń tag", "Remove tag" ), ( "Filtruj:", "Filter:" ), ( "Brak notatek z tym tagiem", "No notes with this tag" ), ( "Zamknij listę tagów", "Close tag list" ), ( "Wszystkie tagi dodane", "All tags added" ), ( "Do zrobienia", "To do" ), ( "Używa ramki pracy", "Uses a work frame" ), ( "Sekcja do wycięcia:", "Section to cut:" ), ( "Sekcja ", "Section " ), ( "Data wycięcia:", "Cut date:" ), ( "Wytnij sekcję ", "Cut section " ), ( "Ostatnie wycięcie: ", "Last cut: " ), ( " (sekcja ", " (section " ), ( "Wpisz notatkę lub użyj dyktowania głosowego...", "Enter a note or use voice dictation..." ), ( "🎤 Dyktuj", "🎤 Dictate" ), ( "Zapisz Notatkę", "Save note" ), ( "📸 Zrzut Ula", "📸 Hive snapshot" ), ( "🟧 Krata odgrodowa", "🟧 Queen excluder" ), ( "🟦 Szczelna folia nad korpusem", "🟦 Sealed film above the body" ), ( "Krata odgrodowa nad korpusem", "Queen excluder above the body" ), ( "Folia na korpusie", "Film on the body" ), ( "matka jest w tym korpusie", "the queen is in this body" ), ( "Matka", "Queen" ), ( "Otwarty wylotek w korpusie", "Open entrance in this body" ), ( "Otwiera wylotek w tym korpusie i pozwala prowadzić ul dwurodzinny.", "Opens this body's entrance and allows a two-queen colony." ), ( "Upuść tutaj, aby przenieść korpus nad ten korpus", "Drop here to move the body above this one" ), ( "Upuść tutaj, aby przenieść korpus pod ten korpus", "Drop here to move the body below this one" ), ( "Dodaj korpus nad", "Add body above" ), ( "Dodaj korpus pod", "Add body below" ), ( "W ulu musi pozostać co najmniej jeden korpus", "At least one hive body must remain" ), ( "Usuń ten korpus", "Remove this body" ), ( "Ul w ocenie", "Hive under evaluation" ), ( "Przegląd do oceny", "Breeding evaluation review" ), ( "Dodatkowe uwagi", "Additional notes" ), ( "Zapisz przegląd", "Save review" ), ( "Pożytek", "Honey flow" ), ( "Masa (kg)", "Mass (kg)" ), ( "Dodaj pożytek", "Add honey flow" ), ( "Usuń pożytek", "Remove honey flow" ), ( "Łącznie:", "Total:" ) ]
                in
                Expect.equal True (List.all identity (List.map (\( key, expected ) -> t.hiveDetail.localize key == expected) corpus))
        , test "legacy PL literals stay unchanged via hiveDetail slice" <|
            \_ ->
                let
                    t =
                        translationsFor PL

                    corpus : List ( String, String )
                    corpus =
                        [( "Nazwa Ula:", "Nazwa Ula:" ), ( "Karta ula: ", "Karta ula: " ), ( "Ramka: ", "Ramka: " ), ( " | Maks. pojemność: ", " | Maks. pojemność: " ), ( "Ramka nadstawki: ", "Ramka nadstawki: " ), ( " | Liczba ramek: ", " | Liczba ramek: " ), ( " | Liczba nadstawek: ", " | Liczba nadstawek: " ), ( "Zapisz pełny stan ula jako notatkę", "Zapisz pełny stan ula jako notatkę" ), ( "Dane Techniczne", "Dane Techniczne" ), ( "Technical data", "Technical data" ), ( "Matka Pszczela", "Matka Pszczela" ), ( "Typ Ramki:", "Typ Ramki:" ), ( "Liczba ramek:", "Liczba ramek:" ), ( "Liczba ramek w nadstawce:", "Liczba ramek w nadstawce:" ), ( "Czy jest nadstawka", "Czy jest nadstawka" ), ( "Poławiacz pyłku:", "Poławiacz pyłku:" ), ( "Nie / Czarny opalitek", "❗Brak matki" ), ( "Edytor Korpusów", "Edytor Korpusów" ), ( "Informacje o edytorze korpusów", "Informacje o edytorze korpusów" ), ( "Zarządzaj korpusami ula, obecnością matki w poszczególnych korpusach oraz kratami odgrodowymi.", "Zarządzaj korpusami ula, obecnością matki w poszczególnych korpusach oraz kratami odgrodowymi." ), ( "Przeciągnij korpus i upuść w górnej strefie, aby przenieść go nad inny, lub w dolnej strefie, aby umieścić go pod nim.", "Przeciągnij korpus i upuść w górnej strefie, aby przenieść go nad inny, lub w dolnej strefie, aby umieścić go pod nim." ), ( "Konfiguracja Gniazda i Nadstawek", "Konfiguracja Gniazda i Nadstawek" ), ( "Gniazdo:", "Gniazdo:" ), ( "Nadstawka:", "Nadstawka:" ), ( "Nadstawki:", "Nadstawki:" ), ( "Brak nadstawki (zaznacz pole „Czy jest nadstawka” w Danych Technicznych powyżej, aby dodać).", "Brak nadstawki (zaznacz pole „Czy jest nadstawka” w Danych Technicznych powyżej, aby dodać)." ), ( "➕ Dodaj nadstawkę", "➕ Dodaj nadstawkę" ), ( "➖ Zabierz nadstawkę", "➖ Zabierz nadstawkę" ), ( "Notatki", "Notatki" ), ( "Warroza", "Warroza" ), ( "Karmienie", "Karmienie" ), ( "Przegląd", "Przegląd" ), ( "Leczenie", "Leczenie" ), ( "Dodaj tag", "Dodaj tag" ), ( "Usuń tag", "Usuń tag" ), ( "Filtruj:", "Filtruj:" ), ( "Brak notatek z tym tagiem", "Brak notatek z tym tagiem" ), ( "Zamknij listę tagów", "Zamknij listę tagów" ), ( "Wszystkie tagi dodane", "Wszystkie tagi dodane" ), ( "Do zrobienia", "Do zrobienia" ), ( "Używa ramki pracy", "Używa ramki pracy" ), ( "Sekcja do wycięcia:", "Sekcja do wycięcia:" ), ( "Sekcja ", "Sekcja " ), ( "Data wycięcia:", "Data wycięcia:" ), ( "Wytnij sekcję ", "Wytnij sekcję " ), ( "Ostatnie wycięcie: ", "Ostatnie wycięcie: " ), ( " (sekcja ", " (sekcja " ), ( "Wpisz notatkę lub użyj dyktowania głosowego...", "Wpisz notatkę lub użyj dyktowania głosowego..." ), ( "🎤 Dyktuj", "🎤 Dyktuj" ), ( "Zapisz Notatkę", "Zapisz Notatkę" ), ( "📸 Zrzut Ula", "📸 Zrzut Ula" ), ( "🟧 Krata odgrodowa", "🟧 Krata odgrodowa" ), ( "🟦 Szczelna folia nad korpusem", "🟦 Szczelna folia nad korpusem" ), ( "Krata odgrodowa nad korpusem", "Krata odgrodowa nad korpusem" ), ( "Folia na korpusie", "Folia na korpusie" ), ( "matka jest w tym korpusie", "matka jest w tym korpusie" ), ( "Matka", "Matka" ), ( "Otwarty wylotek w korpusie", "Otwarty wylotek w korpusie" ), ( "Otwiera wylotek w tym korpusie i pozwala prowadzić ul dwurodzinny.", "Otwiera wylotek w tym korpusie i pozwala prowadzić ul dwurodzinny." ), ( "Upuść tutaj, aby przenieść korpus nad ten korpus", "Upuść tutaj, aby przenieść korpus nad ten korpus" ), ( "Upuść tutaj, aby przenieść korpus pod ten korpus", "Upuść tutaj, aby przenieść korpus pod ten korpus" ), ( "Dodaj korpus nad", "Dodaj korpus nad" ), ( "Dodaj korpus pod", "Dodaj korpus pod" ), ( "W ulu musi pozostać co najmniej jeden korpus", "W ulu musi pozostać co najmniej jeden korpus" ), ( "Usuń ten korpus", "Usuń ten korpus" ), ( "Ul w ocenie", "Ul w ocenie" ), ( "Przegląd do oceny", "Przegląd do oceny" ), ( "Dodatkowe uwagi", "Dodatkowe uwagi" ), ( "Zapisz przegląd", "Zapisz przegląd" ), ( "Pożytek", "Pożytek" ), ( "Masa (kg)", "Masa (kg)" ), ( "Dodaj pożytek", "Dodaj pożytek" ), ( "Usuń pożytek", "Usuń pożytek" ), ( "Łącznie:", "Łącznie:" ) ]
                in
                Expect.equal True (List.all identity (List.map (\( key, expected ) -> t.hiveDetail.localize key == expected) corpus))
        , test "legacy EN branches resolve via modals slice" <|
            \_ ->
                let
                    t =
                        translationsFor EN

                    corpus : List ( String, String )
                    corpus =
                        [ ( "Czy na pewno chcesz usunąć pasieczysko \"", "Are you sure you want to delete apiary \"" ), ( "\" wraz ze wszystkimi ulami i notatkami?", "\" and all its hives and notes?" ), ( "Czy na pewno chcesz usunąć ul \"", "Are you sure you want to delete hive \"" ), ( "Czy na pewno chcesz usunąć ulik \"", "Are you sure you want to delete mating hive \"" ), ( "Przenieś ulik: ", "Move mating hive: " ), ( "Typ ramki:", "Frame type:" ), ( "Początkowa liczba ramek w gnieździe:", "Initial brood frame count:" ), ( "Początkowa liczba ramek w nadstawce:", "Initial super frame count:" ), ( "Początkowa liczba nadstawek:", "Initial number of supers:" ), ( "Czy posiada nadstawkę?", "Has a super?" ), ( "Metoda pomiaru warrozy", "Varroa measurement method" ), ( "Nowe Pasieczysko", "New apiary" ), ( "Nazwa pasieczyska:", "Apiary name:" ), ( "Typ pasieczyska:", "Apiary type:" ), ( "Pasieczysko towarowe", "Commercial apiary" ), ( "Trutowisko (uliki weselne)", "Mating apiary (mating hives)" ), ( "Edytuj Nazwę Pasieczyska", "Edit apiary name" ), ( "Usuń Pasieczysko", "Delete apiary" ), ( "Nowy Ul", "New hive" ), ( "Nazwa / Numer ula:", "Hive name / number:" ), ( "np. Ul #04", "e.g. Hive #04" ), ( "Usuń ul", "Delete hive" ), ( "Zmień nazwę ula", "Rename hive" ), ( "Nowy Ulik Weselny", "New mating hive" ), ( "np. Ulik #01", "e.g. Mating hive #01" ), ( "Usuń ulik weselny", "Delete mating hive" ), ( "Zmień nazwę uliku", "Rename mating hive" ), ( "Wybierz docelowe trutowisko:", "Choose destination mating apiary:" ), ( "Brak innych trutowisk do wyboru.", "No other mating apiaries available." ), ( "Przenieś", "Move" ), ( "Czy opalitkowana?", "Is the queen marked?" ), ( "np. 42", "e.g. 42" ), ( "Potwierdź usunięcie", "Confirm deletion" ), ( "Eksportuj", "Export" ), ( "Eksportowanie…", "Exporting…" ) ]
                in
                Expect.equal True (List.all identity (List.map (\( key, expected ) -> t.modals.localize key == expected) corpus))
        , test "legacy PL literals stay unchanged via modals slice" <|
            \_ ->
                let
                    t =
                        translationsFor PL

                    corpus : List ( String, String )
                    corpus =
                        [ ( "Czy na pewno chcesz usunąć pasieczysko \"", "Are you sure you want to delete apiary \"" ), ( "\" wraz ze wszystkimi ulami i notatkami?", "\" and all its hives and notes?" ), ( "Czy na pewno chcesz usunąć ul \"", "Are you sure you want to delete hive \"" ), ( "Czy na pewno chcesz usunąć ulik \"", "Are you sure you want to delete mating hive \"" ), ( "Przenieś ulik: ", "Move mating hive: " ), ( "Typ ramki:", "Frame type:" ), ( "Początkowa liczba ramek w gnieździe:", "Initial brood frame count:" ), ( "Początkowa liczba ramek w nadstawce:", "Initial super frame count:" ), ( "Początkowa liczba nadstawek:", "Initial number of supers:" ), ( "Czy posiada nadstawkę?", "Has a super?" ), ( "Metoda pomiaru warrozy", "Varroa measurement method" ), ( "Nowe Pasieczysko", "New apiary" ), ( "Nazwa pasieczyska:", "Apiary name:" ), ( "Typ pasieczyska:", "Apiary type:" ), ( "Pasieczysko towarowe", "Commercial apiary" ), ( "Trutowisko (uliki weselne)", "Mating apiary (mating hives)" ), ( "Edytuj Nazwę Pasieczyska", "Edit apiary name" ), ( "Usuń Pasieczysko", "Delete apiary" ), ( "Nowy Ul", "New hive" ), ( "Nazwa / Numer ula:", "Hive name / number:" ), ( "np. Ul #04", "e.g. Hive #04" ), ( "Usuń ul", "Delete hive" ), ( "Zmień nazwę ula", "Rename hive" ), ( "Nowy Ulik Weselny", "New mating hive" ), ( "np. Ulik #01", "e.g. Mating hive #01" ), ( "Usuń ulik weselny", "Delete mating hive" ), ( "Zmień nazwę uliku", "Rename mating hive" ), ( "Wybierz docelowe trutowisko:", "Choose destination mating apiary:" ), ( "Brak innych trutowisk do wyboru.", "No other mating apiaries available." ), ( "Przenieś", "Move" ), ( "Czy opalitkowana?", "Is the queen marked?" ), ( "np. 42", "e.g. 42" ), ( "Potwierdź usunięcie", "Confirm deletion" ), ( "Eksportuj", "Export" ), ( "Eksportowanie…", "Exporting…" ) ]
                in
                Expect.equal True (List.all identity (List.map (\( key, _ ) -> t.modals.localize key == key) corpus))
        , test "legacy EN branches resolve via ulikDetail slice" <|
            \_ ->
                let
                    t =
                        translationsFor EN

                    corpus : List ( String, String )
                    corpus =
                        [ ( "Ładowanie uliku...", "Loading mating hive..." ), ( "Karta ula: ", "Hive card: " ), ( "Aktualny stan: ", "Current status: " ), ( "Czy jest tam matka:", "Is there a queen:" ), ( "Spodziewany termin unasiennienia (+10 dni):", "Expected mating date (+10 days):" ), ( "Oczekiwanie na unasiennienie (przed terminem)", "Waiting for mating (before expected date)" ), ( "W terminie (10-21 dni od wygryzienia)", "On time (10–21 days after emergence)" ), ( "✓ W terminie", "✓ On time" ), ( "Przekroczono termin (>21 dni)", "Past due (>21 days)" ), ( "✗ Przekroczony", "✗ Overdue" ), ( "➕ Poddano matecznik (M)", "➕ Queen cell added (M)" ), ( "➕ Poddano matkę nieunasiennioną (N)", "➕ Unmated queen added (N)" ), ( "🧹 Opróżnij ulik (P)", "🧹 Empty mating hive (P)" ), ( "🦋 Matka się wygryzła (N)", "🦋 Queen emerged (N)" ), ( "🦋 Potwierdź wygryzienie (N)", "🦋 Confirm queen emerged (N)" ), ( "❌ Matecznik się nie wygryzł (B)", "❌ Queen did not emerge (B)" ), ( "👑 Matka się unasienniła (UNC)", "👑 Queen mated (UNC)" ), ( "👑 Potwierdź unasiennienie (UNC)", "👑 Confirm queen mated (UNC)" ), ( "🏷️ Zaopalitkuj", "🏷️ Mark queen with tag" ), ( "⚠️ Matka strutowiała / zniknęła (B)", "⚠️ Queen became a drone layer / disappeared (B)" ), ( "Matka unasienniona / czerwi (pełny sukces uliku weselnego)", "Queen mated and laying (mating hive success)" ), ( "zabieram matkę (B)", "Queen removed (B)" ), ( "➕ Przejdź do Bezmatek (B)", "➕ Set as queenless (B)" ), ( "Historia zmian uliku", "Mating hive history" ), ( "Brak wpisów w historii", "No history entries" ) ]
                in
                Expect.equal True (List.all identity (List.map (\( key, expected ) -> t.ulikDetail.localize key == expected) corpus))
        , test "legacy PL literals stay unchanged via ulikDetail slice" <|
            \_ ->
                let
                    t =
                        translationsFor PL

                    corpus : List ( String, String )
                    corpus =
                        [ ( "Ładowanie uliku...", "Loading mating hive..." ), ( "Karta ula: ", "Hive card: " ), ( "Aktualny stan: ", "Current status: " ), ( "Czy jest tam matka:", "Is there a queen:" ), ( "Spodziewany termin unasiennienia (+10 dni):", "Expected mating date (+10 days):" ), ( "Oczekiwanie na unasiennienie (przed terminem)", "Waiting for mating (before expected date)" ), ( "W terminie (10-21 dni od wygryzienia)", "On time (10–21 days after emergence)" ), ( "✓ W terminie", "✓ On time" ), ( "Przekroczono termin (>21 dni)", "Past due (>21 days)" ), ( "✗ Przekroczony", "✗ Overdue" ), ( "➕ Poddano matecznik (M)", "➕ Queen cell added (M)" ), ( "➕ Poddano matkę nieunasiennioną (N)", "➕ Unmated queen added (N)" ), ( "🧹 Opróżnij ulik (P)", "🧹 Empty mating hive (P)" ), ( "🦋 Matka się wygryzła (N)", "🦋 Queen emerged (N)" ), ( "🦋 Potwierdź wygryzienie (N)", "🦋 Confirm queen emerged (N)" ), ( "❌ Matecznik się nie wygryzł (B)", "❌ Queen did not emerge (B)" ), ( "👑 Matka się unasienniła (UNC)", "👑 Queen mated (UNC)" ), ( "👑 Potwierdź unasiennienie (UNC)", "👑 Confirm queen mated (UNC)" ), ( "🏷️ Zaopalitkuj", "🏷️ Mark queen with tag" ), ( "⚠️ Matka strutowiała / zniknęła (B)", "⚠️ Queen became a drone layer / disappeared (B)" ), ( "Matka unasienniona / czerwi (pełny sukces uliku weselnego)", "Queen mated and laying (mating hive success)" ), ( "zabieram matkę (B)", "Queen removed (B)" ), ( "➕ Przejdź do Bezmatek (B)", "➕ Set as queenless (B)" ), ( "Historia zmian uliku", "Mating hive history" ), ( "Brak wpisów w historii", "No history entries" ) ]
                in
                Expect.equal True (List.all identity (List.map (\( key, _ ) -> t.ulikDetail.localize key == key) corpus))
        , test "legacy EN branches resolve via matingApiary slice" <|
            \_ ->
                let
                    t =
                        translationsFor EN

                    corpus : List ( String, String )
                    corpus =
                        [ ( "Do spodziewanego wygryzienia: matka powinna się wygryźć.", "Until expected emergence: the queen should emerge." ), ( "Od wygryzienia do terminu unasiennienia: młoda matka dojrzewa i powinna odbyć loty godowe.", "From emergence to expected mating: the young queen matures and should take mating flights." ), ( "Po spodziewanym terminie unasiennienia: matka powinna być już unasienniona.", "After the expected mating date: the queen should be mated." ), ( "Po 30 dniach od wygryzienia: matka zbyt długo się nie unasienniła; sprawdź jej stan.", "More than 30 days after emergence: the queen has not mated for too long; check her status." ), ( "Niebieska kreska pokazuje dzisiejszą datę.", "The blue line marks today's date." ), ( "Wyjaśnienie kolorów osi czasu cyklu matki", "Queen cycle timeline color guide" ), ( "Tylko wymagające akcji", "Action required only" ), ( "Brak ulików wymagających akcji.", "No mating hives requiring action." ), ( "Brak ulików o wybranym stanie.", "No mating hives with selected state." ), ( "Brak ulików w tym trutowisku.", "No mating hives in this mating apiary." ), ( "Bez opalitka", "No tag" ), ( "Brak matki", "No queen" ), ( "Wyjaśnij kolory osi czasu", "Explain timeline colors" ) ]
                in
                Expect.equal True (List.all identity (List.map (\( key, expected ) -> t.matingApiary.localize key == expected) corpus))
        , test "legacy PL literals stay unchanged via matingApiary slice" <|
            \_ ->
                let
                    t =
                        translationsFor PL

                    corpus : List ( String, String )
                    corpus =
                        [ ( "Do spodziewanego wygryzienia: matka powinna się wygryźć.", "Until expected emergence: the queen should emerge." ), ( "Od wygryzienia do terminu unasiennienia: młoda matka dojrzewa i powinna odbyć loty godowe.", "From emergence to expected mating: the young queen matures and should take mating flights." ), ( "Po spodziewanym terminie unasiennienia: matka powinna być już unasienniona.", "After the expected mating date: the queen should be mated." ), ( "Po 30 dniach od wygryzienia: matka zbyt długo się nie unasienniła; sprawdź jej stan.", "More than 30 days after emergence: the queen has not mated for too long; check her status." ), ( "Niebieska kreska pokazuje dzisiejszą datę.", "The blue line marks today's date." ), ( "Wyjaśnienie kolorów osi czasu cyklu matki", "Queen cycle timeline color guide" ), ( "Tylko wymagające akcji", "Action required only" ), ( "Brak ulików wymagających akcji.", "No mating hives requiring action." ), ( "Brak ulików o wybranym stanie.", "No mating hives with selected state." ), ( "Brak ulików w tym trutowisku.", "No mating hives in this mating apiary." ), ( "Bez opalitka", "No tag" ), ( "Brak matki", "No queen" ), ( "Wyjaśnij kolory osi czasu", "Explain timeline colors" ) ]
                in
                Expect.equal True (List.all identity (List.map (\( key, _ ) -> t.matingApiary.localize key == key) corpus))
        , test "legacy EN branches resolve via commercialHives slice" <|
            \_ ->
                let
                    t =
                        translationsFor EN

                    corpus : List ( String, String )
                    corpus =
                        [ ( "Pasieka: ", "Apiary: " ), ( "Opalitek ", "Tag " ), ( "Metoda oceny porażenia warrozą rodziny", "Varroa infestation assessment method" ), ( "Data włożenia wkładki", "Insert tray date" ), ( "Data wyjęcia wkładki", "Removal date" ), ( "Data pomiaru", "Measurement date" ), ( "Liczba pszczół", "Bee count" ), ( "np. 300 (85 ml) albo 400 (100 ml)", "e.g. 300 (85 ml) or 400 (100 ml)" ), ( "Zapisz pomiar", "Save measurement" ), ( "Wynik: ", "Result: " ), ( "Pomiar zapisuje się jako notatka tego ula i pojawi się na wykresie warrozy na pasieczysku.", "The measurement is saved as a note of this hive and will appear on the apiary varroa chart." ), ( "szt./dzień", "mites/day" ), ( "Wykres zbiera pomiary warrozy ze wszystkich uli tej pasieki. Nowy pomiar dodasz w karcie ula, w sekcji „Monitorowanie warrozy”.", "The chart collects varroa measurements from all hives in this apiary. Add a new measurement in the hive card, in the “Varroa monitoring” section." ), ( "Pominięto ", "Skipped " ), ( " pomiarów o nieprawidłowym formacie.", " measurements in an invalid format." ), ( "Zadanie do zrobienia", "To-do task" ) ]
                in
                Expect.equal True (List.all identity (List.map (\( key, expected ) -> t.commercialHives.localize key == expected) corpus))
        , test "legacy PL literals stay unchanged via commercialHives slice" <|
            \_ ->
                let
                    t =
                        translationsFor PL

                    corpus : List ( String, String )
                    corpus =
                        [ ( "Pasieka: ", "Apiary: " ), ( "Opalitek ", "Tag " ), ( "Metoda oceny porażenia warrozą rodziny", "Varroa infestation assessment method" ), ( "Data włożenia wkładki", "Insert tray date" ), ( "Data wyjęcia wkładki", "Removal date" ), ( "Data pomiaru", "Measurement date" ), ( "Liczba pszczół", "Bee count" ), ( "np. 300 (85 ml) albo 400 (100 ml)", "e.g. 300 (85 ml) or 400 (100 ml)" ), ( "Zapisz pomiar", "Save measurement" ), ( "Wynik: ", "Result: " ), ( "Pomiar zapisuje się jako notatka tego ula i pojawi się na wykresie warrozy na pasieczysku.", "The measurement is saved as a note of this hive and will appear on the apiary varroa chart." ), ( "szt./dzień", "mites/day" ), ( "Wykres zbiera pomiary warrozy ze wszystkich uli tej pasieki. Nowy pomiar dodasz w karcie ula, w sekcji „Monitorowanie warrozy”.", "The chart collects varroa measurements from all hives in this apiary. Add a new measurement in the hive card, in the “Varroa monitoring” section." ), ( "Pominięto ", "Skipped " ), ( " pomiarów o nieprawidłowym formacie.", " measurements in an invalid format." ), ( "Zadanie do zrobienia", "To-do task" ) ]
                in
                Expect.equal True (List.all identity (List.map (\( key, _ ) -> t.commercialHives.localize key == key) corpus))
        , test "legacy EN branches resolve via settings slice" <|
            \_ ->
                let
                    t =
                        translationsFor EN

                    corpus : List ( String, String )
                    corpus =
                        [ ( "Prywatność i zgody", "Privacy & Consent" ), ( "Niezbędna pamięć przeglądarki", "Essential browser storage" ), ( "Zawsze aktywna: logowanie Firebase, ustawienia interfejsu i zapis tej decyzji.", "Always active: Firebase sign-in, interface preferences and this choice." ), ( "Zawsze aktywne", "Always active" ), ( "Opcjonalna diagnostyka i analityka", "Optional diagnostics and analytics" ), ( "Opcja jest domyślnie wyłączona. Zmiana zostaje zapisana w tej przeglądarce.", "Off by default. Your choice is saved in this browser." ), ( "Włącza podwidok monitorowania warrozy z wykresem i trendami dla pasieczysk towarowych. Metodę oceny porażenia warrozą (naturalny osyp albo test pudrowy) wybiera się dla każdej pasieki w sekcji „Monitorowanie warrozy” w karcie ula albo w zakładce „Ustawienia” widoku pasieki towarowej.", "Enables the varroa monitoring subview with chart and trends for commercial apiaries. The varroa infestation assessment method (natural mite drop or powder test) is chosen for each apiary in the “Varroa monitoring” section of a hive card or in the “Settings” tab of the commercial apiary view." ), ( "Włącz ule w ocenie hodowlanej", "Enable breeding evaluation for hives" ), ( "Włącza formularz oceny hodowlanej dla wybranych uli towarowych.", "Enables the breeding evaluation form for selected commercial hives." ), ( "Najpierw włącz Pasieczyska Towarowe.", "Enable Commercial Apiaries first." ) ]
                in
                Expect.equal True (List.all identity (List.map (\( key, expected ) -> t.settings.localize key == expected) corpus))
        , test "legacy PL literals stay unchanged via settings slice" <|
            \_ ->
                let
                    t =
                        translationsFor PL

                    corpus : List ( String, String )
                    corpus =
                        [ ( "Prywatność i zgody", "Privacy & Consent" ), ( "Niezbędna pamięć przeglądarki", "Essential browser storage" ), ( "Zawsze aktywna: logowanie Firebase, ustawienia interfejsu i zapis tej decyzji.", "Always active: Firebase sign-in, interface preferences and this choice." ), ( "Zawsze aktywne", "Always active" ), ( "Opcjonalna diagnostyka i analityka", "Optional diagnostics and analytics" ), ( "Opcja jest domyślnie wyłączona. Zmiana zostaje zapisana w tej przeglądarce.", "Off by default. Your choice is saved in this browser." ), ( "Włącza podwidok monitorowania warrozy z wykresem i trendami dla pasieczysk towarowych. Metodę oceny porażenia warrozą (naturalny osyp albo test pudrowy) wybiera się dla każdej pasieki w sekcji „Monitorowanie warrozy” w karcie ula albo w zakładce „Ustawienia” widoku pasieki towarowej.", "Enables the varroa monitoring subview with chart and trends for commercial apiaries. The varroa infestation assessment method (natural mite drop or powder test) is chosen for each apiary in the “Varroa monitoring” section of a hive card or in the “Settings” tab of the commercial apiary view." ), ( "Włącz ule w ocenie hodowlanej", "Enable breeding evaluation for hives" ), ( "Włącza formularz oceny hodowlanej dla wybranych uli towarowych.", "Enables the breeding evaluation form for selected commercial hives." ), ( "Najpierw włącz Pasieczyska Towarowe.", "Enable Commercial Apiaries first." ) ]
                in
                Expect.equal True (List.all identity (List.map (\( key, _ ) -> t.settings.localize key == key) corpus))
        , test "legacy error messages resolve via common slice in PL and stay unchanged in EN" <|
            \_ ->
                let
                    tpl =
                        translationsFor PL

                    ten =
                        translationsFor EN

                    corpus : List ( String, String )
                    corpus =
                        [ ( "Enter a valid graft date.", "Wprowadź prawidłową datę przekładania larw." ), ( "Invalid confirmation phrase.", "Wpisana fraza jest nieprawidłowa." ), ( "No authenticated user.", "Nie znaleziono zalogowanego użytkownika." ), ( "This colony is reserved by an active batch.", "Ten ulik jest zarezerwowany przez aktywną serię." ), ( "A breeder queen referenced by a batch cannot be deleted. Retire it instead.", "Nie można usunąć matki reprodukcyjnej powiązanej z serią. Zamiast tego ją wycofaj." ), ( "Select an active breeder queen.", "Wybierz aktywną matkę reprodukcyjną." ), ( "Batch or starter is unavailable.", "Seria lub starter jest niedostępny." ), ( "Only a planned batch can be started.", "Można rozpocząć tylko zaplanowaną serię." ), ( "The selected starter is already reserved.", "Wybrany starter jest już zarezerwowany." ), ( "Batch not found.", "Nie znaleziono serii." ), ( "Accepted cell count must be between 1 and the graft count.", "Liczba przyjętych mateczników musi wynosić od 1 do liczby przełożonych larw." ), ( "The selected finisher is already reserved.", "Wybrany finisher jest już zarezerwowany." ), ( "Only a zero-acceptance starter batch can complete this way.", "W ten sposób można zakończyć tylko serię, w której starter nie przyjął żadnego matecznika." ), ( "Enter an incubator bar number for an accepted batch.", "Podaj numer listwy inkubacyjnej dla serii z przyjętymi matecznikami." ), ( "Emergence count is outside the accepted count.", "Liczba wygryzionych matek wykracza poza liczbę przyjętych mateczników." ), ( "Unsupported batch transition.", "Ta zmiana etapu serii nie jest obsługiwana." ), ( "Batch resource reservation is inconsistent.", "Rezerwacja zasobu serii jest niespójna." ), ( "Isolation must follow starter transfer and emergence must not precede isolation.", "Izolacja musi nastąpić po przeniesieniu do startera, a wygryzienie nie może jej poprzedzać." ), ( "Choose a breeder queen and enter a positive whole graft count.", "Wybierz matkę reprodukcyjną i podaj dodatnią, całkowitą liczbę larw do przełożenia." ), ( "The queen-rearing schedule defaults are invalid.", "Domyślne wartości harmonogramu hodowli matek są nieprawidłowe." ), ( "Enter a whole-number count for this transition.", "Podaj całkowitą liczbę dla tego etapu." ), ( "Invalid document reference. Document references must have an even number of segments, but starterColonies has 1.", "Nieprawidłowe odwołanie do dokumentu. Ścieżka dokumentu musi zawierać parzystą liczbę segmentów." ), ( "Missing or insufficient permissions.", "Brak uprawnień do wykonania tej operacji." ), ( "The operation could not be completed because the network is unavailable.", "Nie można wykonać operacji, ponieważ sieć jest niedostępna." ) ]
                in
                Expect.all
                    [ \_ -> Expect.equal True (List.all identity (List.map (\( en, pl ) -> tpl.common.localize en == pl) corpus))
                    , \_ -> Expect.equal True (List.all identity (List.map (\( en, _ ) -> ten.common.localize en == en) corpus))
                    ]
                    ()
        , test "varroa threshold messages resolve via settings slice" <|
            \_ ->
                let
                    tpl =
                        translationsFor PL

                    ten =
                        translationsFor EN

                    corpus : List ( String, String )
                    corpus =
                        [ ( "Zapisano progi.", "Thresholds saved." ), ( "Nieprawidłowe wartości progów. Popraw pola oznaczone na czerwono i zapisz ponownie.", "Invalid threshold values. Correct the fields marked in red and save again." ), ( "Marzec", "March" ), ( "Kwiecień", "April" ), ( "Maj", "May" ), ( "Czerwiec", "June" ), ( "Lipiec", "July" ), ( "Sierpień", "August" ), ( "Wrzesień", "September" ), ( "Październik", "October" ), ( "Listopad", "November" ) ]
                in
                Expect.all
                    [ \_ -> Expect.equal True (List.all identity (List.map (\( pl, en ) -> tpl.settings.localize pl == pl && ten.settings.localize pl == en) corpus))
                    , \_ -> Expect.equal "Safe infestation thresholds for the coming months" ten.settings.varroaThresholdsTitle
                    , \_ -> Expect.equal "Zapisz progi" tpl.settings.varroaThresholdSave
                    , \_ -> Expect.equal "Save thresholds" ten.settings.varroaThresholdSave
                    ]
                    ()
        , test "treatment efficacy strings resolve via hiveDetail slice" <|
            \_ ->
                let
                    tpl =
                        translationsFor PL

                    ten =
                        translationsFor EN

                    corpus : List ( String, String )
                    corpus =
                        [ ( "Skuteczność: ", "Efficacy: " ), ( "Brak pary pomiarów tej samej metody przed i po zabiegu.", "No pair of measurements with the same method before and after the treatment." ), ( "Nie można wyliczyć redukcji, ponieważ pomiar przed zabiegiem wynosi 0.", "Reduction cannot be calculated because the before-treatment measurement is 0." ), ( "Pomiar przed zabiegiem: ", "Before treatment: " ), ( "Pomiar po zabiegu: ", "After treatment: " ), ( "Brak pomiaru przed zabiegiem.", "No measurement before treatment." ), ( "Brak pomiaru po zabiegu.", "No measurement after treatment." ), ( "Metoda oceny porażenia warrozą rodziny", "Varroa infestation assessment method" ), ( "Data pomiaru", "Measurement date" ), ( "Liczba pszczół", "Bee count" ), ( "Data włożenia wkładki", "Insert tray date" ), ( "Data wyjęcia wkładki", "Removal date" ), ( "Zapisz pomiar", "Save measurement" ), ( " szt./dzień", " mites/day" ) ]
                in
                Expect.equal True (List.all identity (List.map (\( pl, en ) -> tpl.hiveDetail.localize pl == pl && ten.hiveDetail.localize pl == en) corpus))
        , test "varroa threshold legend strings resolve via common slice" <|
            \_ ->
                let
                    tpl =
                        translationsFor PL

                    ten =
                        translationsFor EN

                    corpus : List ( String, String )
                    corpus =
                        [ ( "Bezpieczny próg porażenia", "Safe infestation threshold" ), ( "Próg alarmowy", "Alarm threshold" ), ( "Strefa bezpieczna", "Safe zone" ), ( "Strefa ostrzegawcza", "Warning zone" ), ( "Strefa ryzyka", "Risk zone" ), ( "Zielone i czerwone linie oraz strefy pokazują bezpieczny i alarmowy próg porażenia z Ustawień (wspólne dla wszystkich pasieczysk), interpolowane między miesiącami.", "The green and red lines and zones show the safe and alarm infestation thresholds from Settings (shared by all apiaries), interpolated between months." ) ]
                in
                Expect.equal True (List.all identity (List.map (\( pl, en ) -> tpl.common.localize pl == pl && ten.common.localize pl == en) corpus))
        , test "commercial hive detail tab labels, special note states, and quick note resolve in PL and EN" <|
            \_ ->
                let
                    tpl =
                        translationsFor PL

                    ten =
                        translationsFor EN

                    hiveDetailCorpus : List ( String, String )
                    hiveDetailCorpus =
                        [ ( "Stan ula i notatki", "Hive status and notes" )
                        , ( "Matka", "Queen" )
                        , ( "Ramka pracy", "Work frame" )
                        , ( "Monitorowanie warrozy", "Varroa monitoring" )
                        , ( "Ocena", "Evaluation" )
                        , ( "Poławianie pyłku", "Pollen trap" )
                        , ( "Ustawienia", "Settings" )
                        , ( "Poławianie pyłku będzie dostępne wkrótce.", "Pollen trapping will be available soon." )
                        , ( "Brak zapisanych wycięć ramki pracy.", "No saved work-frame cuts." )
                        , ( "Brak zapisanych pomiarów warrozy.", "No saved varroa measurements." )
                        , ( "Brak zapisanych przeglądów oceny.", "No saved evaluation reviews." )
                        , ( "Ładowanie listy notatek…", "Loading notes…" )
                        , ( "Nie udało się wczytać listy notatek.", "Could not load the notes list." )
                        , ( "Ponów", "Retry" )
                        ]
                in
                Expect.all
                    [ \_ -> Expect.equal True (List.all identity (List.map (\( pl, en ) -> tpl.hiveDetail.localize pl == pl && ten.hiveDetail.localize pl == en) hiveDetailCorpus))
                    , \_ -> Expect.equal "Szybka notatka" (tpl.hiveActions.localize "Szybka notatka")
                    , \_ -> Expect.equal "Quick note" (ten.hiveActions.localize "Szybka notatka")
                    ]
                    ()
        ]
