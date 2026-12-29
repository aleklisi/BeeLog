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
                "Karta ula: " -> "Hive card: "
                "Ramka: " -> "Frame: "
                " | Maks. pojemność: " -> " | Max capacity: "
                "Ramka nadstawki: " -> "Super frame: "
                " | Liczba ramek: " -> " | Frame count: "
                " | Liczba nadstawek: " -> " | Super count: "
                "Zapisz pełny stan ula jako notatkę" -> "Save the full hive state as a note"
                "Dane Techniczne" -> "Technical data"
                "Technical data" -> "Technical data"
                "Matka Pszczela" -> "Queen"
                "Linia matki pszczelnej:" -> "Queen breed line:"
                "Brak linii" -> "No line"
                "Typ Ramki:" -> "Frame type:"
                "Liczba ramek:" -> "Frame count:"
                "Liczba ramek w nadstawce:" -> "Frames in super:"
                "Czy jest nadstawka" -> "Has a super"
                "Poławiacz pyłku:" -> "Pollen trap:"
                "Nie / Czarny opalitek" -> "❗ No queen"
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
                "Pyłek" -> "Pollen"
                "Pobrano pyłek" -> "Pollen collected"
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
                "Dodaj pogodę" -> "Add weather"
                "Pogoda" -> "Weather"
                "Pobieranie pogody..." -> "Fetching weather..."
                "Pogoda (opcjonalnie)" -> "Weather (optional)"
                "Dodaj adres pasieki w profilu publicznym, aby pobrać pogodę." -> "Add the apiary address in your public profile to fetch weather."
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
                "Pomiar przed zabiegiem" -> "Measurement before treatment"
                "Pomiar po zabiegu" -> "Measurement after treatment"
                "Brak pomiaru przed zabiegiem." -> "No measurement before treatment."
                "Brak pomiaru po zabiegu." -> "No measurement after treatment."
                "Pomiar przed zabiegiem: " -> "Before treatment: "
                "Pomiar po zabiegu: " -> "After treatment: "
                "Skuteczność: " -> "Efficacy: "
                "Brak pary pomiarów tej samej metody przed i po zabiegu." -> "No pair of measurements with the same method before and after the treatment."
                "Nie można wyliczyć redukcji, ponieważ pomiar przed zabiegiem wynosi 0." -> "Reduction cannot be calculated because the before-treatment measurement is 0."
                "Stan ula i notatki" -> "Hive status and notes"
                "Ramka pracy" -> "Work frame"
                "Monitorowanie warrozy" -> "Varroa monitoring"
                "Zwalczanie Warrozy" -> "Varroa Treatment"
                "Zabieg" -> "Treatment"
                "Rodzaj zabiegu:" -> "Treatment type:"
                "Data zabiegu:" -> "Treatment date:"
                "Data od:" -> "Start date:"
                "Data do:" -> "End date:"
                "Ilość użytego środka" -> "Amount used"
                "Zapisz zabieg" -> "Save treatment"
                "Historia zabiegów" -> "Treatment history"
                "Brak zapisanych zabiegów leczenia warrozy." -> "No saved varroa treatments."
                "Odnotuj wyjęcie pasków" -> "Mark strips removed"
                "Wyjęte: " -> "Removed: "
                "Ocena" -> "Evaluation"
                "Poławianie pyłku" -> "Pollen trap"
                "Ustawienia" -> "Settings"
                "Poławianie pyłku będzie dostępne wkrótce." -> "Pollen trapping will be available soon."
                "Data pobrania pyłku" -> "Pollen collection date"
                "Szacowana ilość pyłku (g)" -> "Estimated pollen amount (g)"
                "np. 250" -> "e.g. 250"
                "Zapisz pobranie" -> "Save collection"
                "Historia pobrań pyłku" -> "Pollen collection history"
                "Brak zapisanych pobrań pyłku." -> "No saved pollen collections."
                "Zapisuj pobrania pyłku. Każde pobranie pojawia się na liście poniżej, na wykresie pasieki oraz resetuje alert opróżnienia poławiacza." -> "Record pollen collections. Every collection appears in the list below, on the apiary chart, and resets the pollen trap emptying alert."
                "Podaj datę pobrania pyłku." -> "Enter the pollen collection date."
                "Podaj prawidłową datę (RRRR-MM-DD)." -> "Enter a valid date (YYYY-MM-DD)."
                "Data pobrania nie może być w przyszłości." -> "The collection date cannot be in the future."
                "Podaj ilość pobranego pyłku w gramach." -> "Enter the collected pollen amount in grams."
                "Podaj prawidłową ilość pyłku w gramach." -> "Enter a valid pollen amount in grams."
                "Ilość pyłku nie może być ujemna." -> "The pollen amount cannot be negative."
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
