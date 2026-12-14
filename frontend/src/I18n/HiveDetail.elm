module I18n.HiveDetail exposing (HiveDetailTranslations, english, localizeHiveDetail, polish, translationValues)

import Types.Language exposing (Language(..))


type alias HiveDetailTranslations =
    { localize : String -> String
    , isEnglish : Bool
    , hive : String
    , back : String
    }


polish : HiveDetailTranslations
polish =
    { localize = localizeHiveDetail PL, isEnglish = False, hive = "Ul", back = "" }


english : HiveDetailTranslations
english =
    { localize = localizeHiveDetail EN, isEnglish = True, hive = "Hive", back = "" }


localizeHiveDetail : Language -> String -> String
localizeHiveDetail language value =
    case language of
        PL ->
            value

        EN ->
            case value of
                "Nazwa Ula:" -> "Hive name:"
                "Karta Ula: " -> "Hive details: "
                "Ramka: " -> "Frame: "
                " | Maks. pojemność: " -> " | Max capacity: "
                "Ramka nadstawki: " -> "Super frame: "
                " | Liczba ramek: " -> " | Frame count: "
                " | Liczba nadstawek: " -> " | Super count: "
                "Zapisz pełny stan ula jako notatkę" -> "Save the full hive state as a note"
                "Dane Techniczne" -> "Technical data"
                "Technical data" -> "Technical data"
                "Matka Pszczela" -> "Queen"
                "Typ Ramki:" -> "Frame type:"
                "Liczba ramek:" -> "Frame count:"
                "Liczba ramek w nadstawce:" -> "Frames in super:"
                "Czy jest nadstawka" -> "Has a super"
                "Poławiacz pyłku:" -> "Pollen trap:"
                "Nie / Czarny opalitek" -> "No / black tag"
                "Edytor Korpusów" -> "Hive body editor"
                "Informacje o edytorze korpusów" -> "Hive body editor information"
                "Zarządzaj korpusami ula, obecnością matki w poszczególnych korpusach oraz kratami odgrodowymi." -> "Manage hive bodies, queen location, and queen excluders."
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
                "Używa ramki pracy" -> "Uses a work frame"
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
                "Ul w ocenie" -> "Hive under evaluation"
                "Przegląd do oceny" -> "Breeding evaluation review"
                "Dodatkowe uwagi" -> "Additional notes"
                "Zapisz przegląd" -> "Save review"
                "Pożytek" -> "Honey flow"
                "Masa (kg)" -> "Mass (kg)"
                "Dodaj pożytek" -> "Add honey flow"
                "Usuń pożytek" -> "Remove honey flow"
                "Łącznie:" -> "Total:"
                "Metoda oceny porażenia warrozą rodziny" -> "Varroa infestation assessment method"
                "Data pomiaru" -> "Measurement date"
                "Liczba pszczół" -> "Bee count"
                "np. 300 (85 ml) albo 400 (100 ml)" -> "e.g. 300 (85 ml) or 400 (100 ml)"
                "Data włożenia wkładki" -> "Insert tray date"
                "Data wyjęcia wkładki" -> "Removal date"
                "Wynik: " -> "Result: "
                "Zapisz pomiar" -> "Save measurement"
                "Pomiar zapisuje się jako notatka tego ula i pojawi się na wykresie warrozy na pasieczysku." -> "The measurement is saved as a note of this hive and will appear on the apiary varroa chart."
                " szt./dzień" -> " mites/day"
                "Skuteczność leczenia" -> "Treatment efficacy"
                "Zarejestruj pomiar przed zabiegiem, przeprowadź zabieg, a następnie zarejestruj pomiar po zabiegu. Aplikacja wyliczy procentową redukcję liczby roztoczy." -> "Register the measurement before treatment, perform the treatment, and then register the measurement after treatment. The app will calculate the percentage reduction in mites."
                "Pomiar przed zabiegiem" -> "Measurement before treatment"
                "Pomiar po zabiegu" -> "Measurement after treatment"
                "Zapisz pomiar przed zabiegiem" -> "Save measurement before treatment"
                "Zapisz pomiar po zabiegu" -> "Save measurement after treatment"
                "Najpierw zarejestruj pomiar przed zabiegiem." -> "Register the measurement before treatment first."
                "Brak pomiaru przed zabiegiem." -> "No measurement before treatment."
                "Brak pomiaru po zabiegu." -> "No measurement after treatment."
                "Pomiar przed zabiegiem: " -> "Before treatment: "
                "Pomiar po zabiegu: " -> "After treatment: "
                "Skuteczność leczenia: " -> "Treatment efficacy: "
                "Nie można wyliczyć skuteczności, ponieważ pomiar przed zabiegiem wynosi 0." -> "Efficacy cannot be calculated because the before-treatment measurement is 0."
                "Zapisano pomiar przed zabiegiem." -> "Measurement before treatment saved."
                "Zapisano pomiar po zabiegu." -> "Measurement after treatment saved."
                "Stan ula i notatki" -> "Hive status and notes"
                "Ramka pracy" -> "Work frame"
                "Monitorowanie warrozy" -> "Varroa monitoring"
                "Ocena" -> "Evaluation"
                "Poławianie pyłku" -> "Pollen trap"
                "Ustawienia" -> "Settings"
                "Poławianie pyłku będzie dostępne wkrótce." -> "Pollen trapping will be available soon."
                "Wycięcia ramki pracy" -> "Work-frame cuts"
                "Pomiary warrozy" -> "Varroa measurements"
                "Przeglądy oceny" -> "Evaluation reviews"
                "Brak zapisanych wycięć ramki pracy." -> "No saved work-frame cuts."
                "Brak zapisanych pomiarów warrozy." -> "No saved varroa measurements."
                "Brak zapisanych przeglądów oceny." -> "No saved evaluation reviews."
                "Ładowanie listy notatek…" -> "Loading notes…"
                "Nie udało się wczytać listy notatek." -> "Could not load the notes list."
                "Ponów" -> "Retry"
                _ ->
                    value


translationValues : HiveDetailTranslations -> List String
translationValues t =
    [t.hive]
