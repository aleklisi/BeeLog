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
                        [ ( "Biały opalitek", "⚪ Biały opalitek" ), ( "yellow", "🟡 Żółty" ), ( "red", "🔴 Czerwony" ), ( "green", "🟢 Zielony" ), ( "blue", "🔵 Niebieski" ), ( "Polityka prywatności", "Privacy policy" ), ( "Brak matki w ulu", "No queen in the hive" ), ( "Sprawdź, czy matka się wygryzła", "Check whether the queen has emerged" ), ( "Minął oczekiwany termin unasiennienia matki", "The expected queen mating date has passed" ), ( "Minął deadline 30 dni od wygryzienia – matka nadal nieunasienniona", "The 30-day deadline after emergence has passed; the queen is still unmated" ), ( "Matka: ", "Queen: " ), ( "Biały", "⚪ White" ), ( "Żółty", "🟡 Yellow" ), ( "Czerwony", "🔴 Red" ), ( "Zielony", "🟢 Green" ), ( "Niebieski", "🔵 Blue" ), ( "Stan: ", "Status: " ), ( "Teraz: ", "Now: " ), ( "Wygryz.: ", "Emergence: " ), ( "Unasien.: ", "Mating: " ), ( "+30 dni: ", "+30 days: " ), ( " ramek", " frames" ), ( "Korpus #", "Body #" ), ( "Brak opalitka", "No tag" ), ( "Opalit ", "Tag " ), ( "Dane Techniczne:", "Technical data:" ), ( "Typ ula", "Hive type" ), ( "Typ ula:", "Hive type:" ), ( "Ul korpusowy", "Stacked hive" ), ( "Ul leżak", "Horizontal hive" ), ( "Szukaj po numerze serii lub ula…", "Search series or hive number…" ), ( "Szukaj serii po numerze lub ulu matki", "Search series by number or breeder queen hive" ), ( "Szukaj serii", "Search series" ), ( "Filtruj według statusu", "Filter by status" ), ( "Resetuj filtry", "Reset filters" ), ( "Wyczyść filtry", "Clear filters" ), ( "Brak serii spełniających kryteria.", "No batches match the search criteria." ), ( "Brak serii.", "No batches yet." ), ( "Wszystkie", "All" ), ( "Ul kombinowany", "Combined hive" ), ( "Typ ramki gniazdowej:", "Brood frame type:" ), ( "Typ ramki nadstawkowej (nadstawki):", "Super frame type:" ), ( "Maksymalna liczba ramek w gnieździe:", "Maximum brood frames:" ), ( "Maksymalna liczba ramek w nadstawce:", "Maximum super frames:" ), ( "Liczba ramek gniazdowych:", "Number of brood frames:" ), ( "Brak", "None" ), ( "Powałkowy", "Top-mounted" ), ( "Dennicowy", "Bottom-mounted" ), ( "Link do NFC:", "NFC link:" ), ( "Brak linku", "No link" ), ( "📋 Kopiuj link do NFC", "📋 Copy NFC link" ), ( "Obecność Opalitka:", "Opalite tag:" ), ( "Tak (Opalitka)", "Yes (tagged)" ), ( "Kolor Opalitka:", "Tag color:" ), ( "Numer Opalitka:", "Tag number:" ), ( "Chwyć korpus i przeciągnij go na inny, aby zmienić kolejność.", "Drag a hive body to reorder it." ), ( "Monitorowanie warrozy", "Varroa monitoring" ), ( "Naturalny osyp (szt./dzień)", "Natural mite drop (mites/day)" ), ( "Test pudrowy (roztocze na 100 pszczół)", "Powder test (mites per 100 bees)" ), ( "Wspólna dla wszystkich uli tej pasieki. Pomiary zapisane poprzednią metodą nie znikają — możesz je podejrzeć, wybierając metodę w selektorze podglądu na wykresie.", "Shared by all hives in this apiary. Measurements recorded with the previous method do not disappear — you can view them by selecting the method in the chart preview selector." ), ( "Liczba roztoczy", "Mite count" ), ( "Odśwież", "Refresh" ), ( "Data", "Date" ), ( "Wynik", "Result" ), ( "Dzień pomiaru", "Measurement day" ), ( "Legenda", "Legend" ), ( "Pojedynczy pomiar warrozy (kolor = ul)", "Single varroa measurement (color = hive)" ), ( "Trend wykładniczy ula (linia przerywana w kolorze ula)", "Exponential trend for a hive (dashed line in the hive's color)" ), ( "Oczekiwane podwojenie populacji co 3 tygodnie", "Expected population doubling every 3 weeks" ), ( "Oczekiwane podwojenie populacji co 4 tygodnie", "Expected population doubling every 4 weeks" ), ( "Wyczyść", "Clear" ), ( "Data „od” nie może być późniejsza niż data „do”.", "The “from” date cannot be later than the “to” date." ), ( "Brak pomiarów warrozy w wybranym zakresie dat.", "No varroa measurements in the selected date range." ), ( "Wyczyść zakres dat, aby zobaczyć wszystkie pomiary.", "Clear the date range to see all measurements." ), ( "Wykres warrozy", "Varroa chart" ), ( "Brak pomiarów warrozy.", "No varroa measurements." ), ( "Dodaj pierwszy pomiar w karcie ula, w sekcji „Monitorowanie warrozy”.", "Add the first measurement in the hive card, in the “Varroa monitoring” section." ), ( "Ładowanie pomiarów warrozy…", "Loading varroa measurements…" ), ( "Dane wykresu warrozy", "Varroa chart data" ), ( "Ul", "Hive" ), ( "pomiarów", "measurements" ), ( "podwojenie co ", "doubling every " ), ( " tyg.", " wks." ), ( "trend nie rośnie – brak czasu podwojenia", "trend is not rising – no doubling time" ), ( "brak dopasowanego trendu", "no fitted trend" ), ( "za mało dodatnich pomiarów do trendu", "too few positive measurements for a trend" ), ( "Brak pomiarów do wyliczenia trendu.", "No measurements to calculate a trend." ), ( "Wybrano jeden ul – pasmo odniesienia 3–4 tygodnie widoczne. Oczekiwane podwojenie populacji to 3–4 tygodnie.", "One hive selected – the 3–4 week reference band is visible. The expected population doubling is 3–4 weeks." ), ( "Wszystkie serie widoczne. Oczekiwane podwojenie populacji to 3–4 tygodnie. Kliknij nazwę ula w legendzie, aby filtrować.", "All series visible. The expected population doubling is 3–4 weeks. Click a hive name in the legend to filter." ), ( "Ramka pracy", "Work frame" ), ( "Kolejna sekcja do wycięcia: ", "Next section to cut: " ), ( "Dane Uliku Weselnego", "Mating hive details" ), ( "Nazwa / Numer uliku:", "Mating hive name / number:" ), ( "🚚 Zmień pasieczysko", "🚚 Move apiary" ), ( "Spodziewany termin wygryzienia:", "Expected emergence date:" ), ( "Stan i Matka Pszczela", "Status and queen" ), ( "Tak", "Yes" ), ( "Nie", "No" ), ( "Rasa i linia matki:", "Queen breed and line:" ), ( "Oś czasu: brak daty wygryzienia", "Timeline: no emergence date" ), ( "Oś czasu cyklu matki:", "Queen cycle timeline:" ), ( "Do wygryzienia (jasno żółty)", "Until emergence (light yellow)" ), ( "Wygryzienie do unasiennienia (ciemno żółty)", "Emergence to mating (dark yellow)" ), ( "Okres po unasiennieniu", "After mating" ), ( "Po 30 dniach od wygryzienia (czerwony - deadline)", "More than 30 days after emergence (red - deadline)" ), ( "(B) Bezmatek", "(B) Queenless" ), ( "(M) Matecznik", "(M) Queen cell" ), ( "(N) Matka nieunasienniona", "(N) Unmated queen" ), ( "(PNU) Potencjalnie nieunasienniona", "(PNU) Potentially unmated" ), ( "(UNC) Matka unasienniona", "(UNC) Mated queen" ), ( "(PUNC) Potencjalnie unasieniona czerwiąca", "(PUNC) Potentially mated laying" ), ( "(P) Pusty ulik", "(P) Empty mating hive" ), ( "Nazwa pasieczyska", "Apiary name" ), ( "Identyfikator Pasiecznika (Właściciela)", "Apiary owner ID" ), ( "Anuluj", "Cancel" ), ( "Zapisz", "Save" ), ( "Edytuj", "Edit" ), ( "Usuń", "Delete" ), ( "← Powrót", "← Back" ), ( "BeeLog 🐝", "BeeLog 🐝" ), ( "✕", "✕" ), ( "!", "!" ), ( "i", "i" ), ( "📸 Zapisano zrzut ula jako notatkę!", "📸 Hive snapshot saved as a note!" ), ( "Błąd dekodowania pasieczysk", "Could not read apiaries" ), ( "Błąd dekodowania uli", "Could not read hives" ), ( "Błąd dekodowania ulików weselnych", "Could not read mating hives" ), ( "Błąd dekodowania notatek", "Could not read notes" ), ( "Zapotrzebowanie", "Demand" ), ( "Liczba matek:", "Number of queens:" ), ( "Linia matek:", "Queen line:" ), ( "Grupuj po trutowiskach", "Group by mating apiary" ), ( "Szukaj uliki / miejsce na poddanie mateczników / matki nieunasiennione", "Find mating hives / place for queen cells / unmated queens" ), ( "Szukaj matek unasiennionych czerwiących do zabrania", "Find mated laying queens to take" ), ( "Uwzględnij też PUNC", "Include PUNC" ), ( "Wyszukaj", "Search" ), ( "Liczba matek jest wymagana", "Number of queens is required" ), ( "Podaj liczbę większą od zera", "Enter a number greater than zero" ), ( "Wybierz tryb wyszukiwania", "Select a search mode" ), ( "Wynik zapotrzebowania", "Demand result" ), ( "Grupa", "Group" ), ( "Razem", "Total" ), ( "Brak pasujących ulików", "No matching mating hives" ), ( "Brak matki – gotowy na poddanie matecznika lub matki nieunasiennionej", "Queenless – ready for a queen cell or an unmated queen" ), ( "Matecznik poddany – oczekiwanie na wygryzienie matki", "Queen cell introduced – waiting for the queen to emerge" ), ( "Matka wygryziona – oczekiwanie na unasiennienie", "Queen emerged – waiting for mating" ), ( "Ulik pusty – gotowy na nową rodzinę", "Empty mating hive – ready for a new colony" ), ( "Dostępny do poddania", "Available for queen introduction" ), ( "Potencjalnie unasienniona czerwiąca (PUNC) – do weryfikacji", "Potentially mated laying (PUNC) – to verify" ), ( "Matka unasieniona i czerwiąca – gotowa do zabrania", "Mated laying queen – ready to take" ), ( "Data przeglądu", "Review date" ), ( "Ocena ogólna (1–10)", "Overall score (1–10)" ), ( "Rekomendacja", "Recommendation" ), ( "Zostawić matkę", "Keep the queen" ), ( "Obserwować", "Observe" ), ( "Wymienić matkę", "Replace the queen" ), ( "Eksportuj dane z oceny", "Export evaluation data" ), ( "Od", "From" ), ( "Do", "To" ), ( "Inne objawy", "Other symptoms" ), ( "Data przeglądu jest wymagana.", "Review date is required." ), ( "Podaj prawidłową datę (RRRR-MM-DD).", "Enter a valid date (YYYY-MM-DD)." ), ( "Data przeglądu nie może być w przyszłości.", "Review date cannot be in the future." ), ( "Podaj liczbę całkowitą nieujemną.", "Enter a non-negative integer." ), ( "Podaj wartość od 1 do 10.", "Enter a value from 1 to 10." ), ( "Podaj liczbę od 0 do 100.", "Enter a number from 0 to 100." ), ( "Podaj liczbę nieujemną.", "Enter a non-negative number." ), ( "Podaj wynik i metodę pomiaru Varroa.", "Enter both the result and the Varroa measurement method." ), ( "Podaj nazwę pożytku i masę w kg dla każdego wiersza.", "Enter a flow name and mass in kg for each row." ), ( "Wybierz „Brak” albo objawy chorób, nie oba.", "Choose “None” or disease symptoms, not both." ), ( "Podaj prawidłowe daty zakresu (RRRR-MM-DD).", "Enter valid range dates (YYYY-MM-DD)." ), ( "Data „Do” nie może być wcześniejsza niż „Od”.", "The “To” date cannot be earlier than “From”." ) ]
                in
                Expect.equal True (List.all identity (List.map (\( key, expected ) -> t.common.localize key == expected) corpus))
        , test "legacy PL literals stay unchanged via common slice" <|
            \_ ->
                let
                    t =
                        translationsFor PL

                    corpus : List ( String, String )
                    corpus =
                        [ ( "Biały opalitek", "⚪ Biały opalitek" ), ( "yellow", "🟡 Żółty" ), ( "red", "🔴 Czerwony" ), ( "green", "🟢 Zielony" ), ( "blue", "🔵 Niebieski" ), ( "Polityka prywatności", "Privacy policy" ), ( "Brak matki w ulu", "No queen in the hive" ), ( "Sprawdź, czy matka się wygryzła", "Check whether the queen has emerged" ), ( "Minął oczekiwany termin unasiennienia matki", "The expected queen mating date has passed" ), ( "Minął deadline 30 dni od wygryzienia – matka nadal nieunasienniona", "The 30-day deadline after emergence has passed; the queen is still unmated" ), ( "Matka: ", "Queen: " ), ( "Biały", "⚪ White" ), ( "Żółty", "🟡 Yellow" ), ( "Czerwony", "🔴 Red" ), ( "Zielony", "🟢 Green" ), ( "Niebieski", "🔵 Blue" ), ( "Stan: ", "Status: " ), ( "Teraz: ", "Now: " ), ( "Wygryz.: ", "Emergence: " ), ( "Unasien.: ", "Mating: " ), ( "+30 dni: ", "+30 days: " ), ( " ramek", " frames" ), ( "Korpus #", "Body #" ), ( "Brak opalitka", "No tag" ), ( "Opalit ", "Tag " ), ( "Dane Techniczne:", "Technical data:" ), ( "Typ ula", "Hive type" ), ( "Typ ula:", "Hive type:" ), ( "Ul korpusowy", "Stacked hive" ), ( "Ul leżak", "Horizontal hive" ), ( "Szukaj po numerze serii lub ula…", "Search series or hive number…" ), ( "Szukaj serii po numerze lub ulu matki", "Search series by number or breeder queen hive" ), ( "Szukaj serii", "Search series" ), ( "Filtruj według statusu", "Filter by status" ), ( "Resetuj filtry", "Reset filters" ), ( "Wyczyść filtry", "Clear filters" ), ( "Brak serii spełniających kryteria.", "No batches match the search criteria." ), ( "Brak serii.", "No batches yet." ), ( "Wszystkie", "All" ), ( "Ul kombinowany", "Combined hive" ), ( "Typ ramki gniazdowej:", "Brood frame type:" ), ( "Typ ramki nadstawkowej (nadstawki):", "Super frame type:" ), ( "Maksymalna liczba ramek w gnieździe:", "Maximum brood frames:" ), ( "Maksymalna liczba ramek w nadstawce:", "Maximum super frames:" ), ( "Liczba ramek gniazdowych:", "Number of brood frames:" ), ( "Brak", "None" ), ( "Powałkowy", "Top-mounted" ), ( "Dennicowy", "Bottom-mounted" ), ( "Link do NFC:", "NFC link:" ), ( "Brak linku", "No link" ), ( "📋 Kopiuj link do NFC", "📋 Copy NFC link" ), ( "Obecność Opalitka:", "Opalite tag:" ), ( "Tak (Opalitka)", "Yes (tagged)" ), ( "Kolor Opalitka:", "Tag color:" ), ( "Numer Opalitka:", "Tag number:" ), ( "Chwyć korpus i przeciągnij go na inny, aby zmienić kolejność.", "Drag a hive body to reorder it." ), ( "Monitorowanie warrozy", "Varroa monitoring" ), ( "Naturalny osyp (szt./dzień)", "Natural mite drop (mites/day)" ), ( "Test pudrowy (roztocze na 100 pszczół)", "Powder test (mites per 100 bees)" ), ( "Wspólna dla wszystkich uli tej pasieki. Pomiary zapisane poprzednią metodą nie znikają — możesz je podejrzeć, wybierając metodę w selektorze podglądu na wykresie.", "Shared by all hives in this apiary. Measurements recorded with the previous method do not disappear — you can view them by selecting the method in the chart preview selector." ), ( "Liczba roztoczy", "Mite count" ), ( "Odśwież", "Refresh" ), ( "Data", "Date" ), ( "Wynik", "Result" ), ( "Dzień pomiaru", "Measurement day" ), ( "Legenda", "Legend" ), ( "Pojedynczy pomiar warrozy (kolor = ul)", "Single varroa measurement (color = hive)" ), ( "Trend wykładniczy ula (linia przerywana w kolorze ula)", "Exponential trend for a hive (dashed line in the hive's color)" ), ( "Oczekiwane podwojenie populacji co 3 tygodnie", "Expected population doubling every 3 weeks" ), ( "Oczekiwane podwojenie populacji co 4 tygodnie", "Expected population doubling every 4 weeks" ), ( "Wyczyść", "Clear" ), ( "Data „od” nie może być późniejsza niż data „do”.", "The “from” date cannot be later than the “to” date." ), ( "Brak pomiarów warrozy w wybranym zakresie dat.", "No varroa measurements in the selected date range." ), ( "Wyczyść zakres dat, aby zobaczyć wszystkie pomiary.", "Clear the date range to see all measurements." ), ( "Wykres warrozy", "Varroa chart" ), ( "Brak pomiarów warrozy.", "No varroa measurements." ), ( "Dodaj pierwszy pomiar w karcie ula, w sekcji „Monitorowanie warrozy”.", "Add the first measurement in the hive card, in the “Varroa monitoring” section." ), ( "Ładowanie pomiarów warrozy…", "Loading varroa measurements…" ), ( "Dane wykresu warrozy", "Varroa chart data" ), ( "Ul", "Hive" ), ( "pomiarów", "measurements" ), ( "podwojenie co ", "doubling every " ), ( " tyg.", " wks." ), ( "trend nie rośnie – brak czasu podwojenia", "trend is not rising – no doubling time" ), ( "brak dopasowanego trendu", "no fitted trend" ), ( "za mało dodatnich pomiarów do trendu", "too few positive measurements for a trend" ), ( "Brak pomiarów do wyliczenia trendu.", "No measurements to calculate a trend." ), ( "Wybrano jeden ul – pasmo odniesienia 3–4 tygodnie widoczne. Oczekiwane podwojenie populacji to 3–4 tygodnie.", "One hive selected – the 3–4 week reference band is visible. The expected population doubling is 3–4 weeks." ), ( "Wszystkie serie widoczne. Oczekiwane podwojenie populacji to 3–4 tygodnie. Kliknij nazwę ula w legendzie, aby filtrować.", "All series visible. The expected population doubling is 3–4 weeks. Click a hive name in the legend to filter." ), ( "Ramka pracy", "Work frame" ), ( "Kolejna sekcja do wycięcia: ", "Next section to cut: " ), ( "Dane Uliku Weselnego", "Mating hive details" ), ( "Nazwa / Numer uliku:", "Mating hive name / number:" ), ( "🚚 Zmień pasieczysko", "🚚 Move apiary" ), ( "Spodziewany termin wygryzienia:", "Expected emergence date:" ), ( "Stan i Matka Pszczela", "Status and queen" ), ( "Tak", "Yes" ), ( "Nie", "No" ), ( "Rasa i linia matki:", "Queen breed and line:" ), ( "Oś czasu: brak daty wygryzienia", "Timeline: no emergence date" ), ( "Oś czasu cyklu matki:", "Queen cycle timeline:" ), ( "Do wygryzienia (jasno żółty)", "Until emergence (light yellow)" ), ( "Wygryzienie do unasiennienia (ciemno żółty)", "Emergence to mating (dark yellow)" ), ( "Okres po unasiennieniu", "After mating" ), ( "Po 30 dniach od wygryzienia (czerwony - deadline)", "More than 30 days after emergence (red - deadline)" ), ( "(B) Bezmatek", "(B) Queenless" ), ( "(M) Matecznik", "(M) Queen cell" ), ( "(N) Matka nieunasienniona", "(N) Unmated queen" ), ( "(PNU) Potencjalnie nieunasienniona", "(PNU) Potentially unmated" ), ( "(UNC) Matka unasienniona", "(UNC) Mated queen" ), ( "(PUNC) Potencjalnie unasieniona czerwiąca", "(PUNC) Potentially mated laying" ), ( "(P) Pusty ulik", "(P) Empty mating hive" ), ( "Nazwa pasieczyska", "Apiary name" ), ( "Identyfikator Pasiecznika (Właściciela)", "Apiary owner ID" ), ( "Anuluj", "Cancel" ), ( "Zapisz", "Save" ), ( "Edytuj", "Edit" ), ( "Usuń", "Delete" ), ( "← Powrót", "← Back" ), ( "BeeLog 🐝", "BeeLog 🐝" ), ( "✕", "✕" ), ( "!", "!" ), ( "i", "i" ), ( "📸 Zapisano zrzut ula jako notatkę!", "📸 Hive snapshot saved as a note!" ), ( "Błąd dekodowania pasieczysk", "Could not read apiaries" ), ( "Błąd dekodowania uli", "Could not read hives" ), ( "Błąd dekodowania ulików weselnych", "Could not read mating hives" ), ( "Błąd dekodowania notatek", "Could not read notes" ), ( "Zapotrzebowanie", "Demand" ), ( "Liczba matek:", "Number of queens:" ), ( "Linia matek:", "Queen line:" ), ( "Grupuj po trutowiskach", "Group by mating apiary" ), ( "Szukaj uliki / miejsce na poddanie mateczników / matki nieunasiennione", "Find mating hives / place for queen cells / unmated queens" ), ( "Szukaj matek unasiennionych czerwiących do zabrania", "Find mated laying queens to take" ), ( "Uwzględnij też PUNC", "Include PUNC" ), ( "Wyszukaj", "Search" ), ( "Liczba matek jest wymagana", "Number of queens is required" ), ( "Podaj liczbę większą od zera", "Enter a number greater than zero" ), ( "Wybierz tryb wyszukiwania", "Select a search mode" ), ( "Wynik zapotrzebowania", "Demand result" ), ( "Grupa", "Group" ), ( "Razem", "Total" ), ( "Brak pasujących ulików", "No matching mating hives" ), ( "Brak matki – gotowy na poddanie matecznika lub matki nieunasiennionej", "Queenless – ready for a queen cell or an unmated queen" ), ( "Matecznik poddany – oczekiwanie na wygryzienie matki", "Queen cell introduced – waiting for the queen to emerge" ), ( "Matka wygryziona – oczekiwanie na unasiennienie", "Queen emerged – waiting for mating" ), ( "Ulik pusty – gotowy na nową rodzinę", "Empty mating hive – ready for a new colony" ), ( "Dostępny do poddania", "Available for queen introduction" ), ( "Potencjalnie unasienniona czerwiąca (PUNC) – do weryfikacji", "Potentially mated laying (PUNC) – to verify" ), ( "Matka unasieniona i czerwiąca – gotowa do zabrania", "Mated laying queen – ready to take" ), ( "Data przeglądu", "Review date" ), ( "Ocena ogólna (1–10)", "Overall score (1–10)" ), ( "Rekomendacja", "Recommendation" ), ( "Zostawić matkę", "Keep the queen" ), ( "Obserwować", "Observe" ), ( "Wymienić matkę", "Replace the queen" ), ( "Eksportuj dane z oceny", "Export evaluation data" ), ( "Od", "From" ), ( "Do", "To" ), ( "Inne objawy", "Other symptoms" ), ( "Data przeglądu jest wymagana.", "Review date is required." ), ( "Podaj prawidłową datę (RRRR-MM-DD).", "Enter a valid date (YYYY-MM-DD)." ), ( "Data przeglądu nie może być w przyszłości.", "Review date cannot be in the future." ), ( "Podaj liczbę całkowitą nieujemną.", "Enter a non-negative integer." ), ( "Podaj wartość od 1 do 10.", "Enter a value from 1 to 10." ), ( "Podaj liczbę od 0 do 100.", "Enter a number from 0 to 100." ), ( "Podaj liczbę nieujemną.", "Enter a non-negative number." ), ( "Podaj wynik i metodę pomiaru Varroa.", "Enter both the result and the Varroa measurement method." ), ( "Podaj nazwę pożytku i masę w kg dla każdego wiersza.", "Enter a flow name and mass in kg for each row." ), ( "Wybierz „Brak” albo objawy chorób, nie oba.", "Choose “None” or disease symptoms, not both." ), ( "Podaj prawidłowe daty zakresu (RRRR-MM-DD).", "Enter valid range dates (YYYY-MM-DD)." ), ( "Data „Do” nie może być wcześniejsza niż „Od”.", "The “To” date cannot be earlier than “From”." ) ]
                in
                Expect.equal True (List.all identity (List.map (\( key, _ ) -> t.common.localize key == key) corpus))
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
                        [ ( "Nazwa Ula:", "Hive name:" ), ( "Karta Ula: ", "Hive details: " ), ( "Ramka: ", "Frame: " ), ( " | Maks. pojemność: ", " | Max capacity: " ), ( "Ramka nadstawki: ", "Super frame: " ), ( " | Liczba ramek: ", " | Frame count: " ), ( " | Liczba nadstawek: ", " | Super count: " ), ( "Zapisz pełny stan ula jako notatkę", "Save the full hive state as a note" ), ( "Dane Techniczne", "Technical data" ), ( "Technical data", "Technical data" ), ( "Matka Pszczela", "Queen" ), ( "Typ Ramki:", "Frame type:" ), ( "Liczba ramek:", "Frame count:" ), ( "Liczba ramek w nadstawce:", "Frames in super:" ), ( "Czy jest nadstawka", "Has a super" ), ( "Poławiacz pyłku:", "Pollen trap:" ), ( "Nie / Czarny opalitek", "No / black tag" ), ( "Edytor Korpusów", "Hive body editor" ), ( "Informacje o edytorze korpusów", "Hive body editor information" ), ( "Zarządzaj korpusami ula, obecnością matki w poszczególnych korpusach oraz kratami odgrodowymi.", "Manage hive bodies, queen location, and queen excluders." ), ( "Przeciągnij korpus i upuść w górnej strefie, aby przenieść go nad inny, lub w dolnej strefie, aby umieścić go pod nim.", "Drop it in the upper zone to move it above another body, or in the lower zone to place it below." ), ( "Konfiguracja Gniazda i Nadstawek", "Brood nest and supers" ), ( "Gniazdo:", "Brood nest:" ), ( "Nadstawka:", "Super:" ), ( "Nadstawki:", "Supers:" ), ( "Brak nadstawki (zaznacz pole „Czy jest nadstawka” w Danych Technicznych powyżej, aby dodać).", "No super (select “Has a super” in the technical data above to add one)." ), ( "➕ Dodaj nadstawkę", "➕ Add a super" ), ( "➖ Zabierz nadstawkę", "➖ Remove a super" ), ( "Notatki", "Notes" ), ( "Warroza", "Varroa" ), ( "Karmienie", "Feeding" ), ( "Przegląd", "Inspection" ), ( "Leczenie", "Treatment" ), ( "Dodaj tag", "Add tag" ), ( "Usuń tag", "Remove tag" ), ( "Filtruj:", "Filter:" ), ( "Brak notatek z tym tagiem", "No notes with this tag" ), ( "Zamknij listę tagów", "Close tag list" ), ( "Wszystkie tagi dodane", "All tags added" ), ( "Do zrobienia", "To do" ), ( "Używa ramki pracy", "Uses a work frame" ), ( "Sekcja do wycięcia:", "Section to cut:" ), ( "Sekcja ", "Section " ), ( "Data wycięcia:", "Cut date:" ), ( "Wytnij sekcję ", "Cut section " ), ( "Ostatnie wycięcie: ", "Last cut: " ), ( " (sekcja ", " (section " ), ( "Wpisz notatkę lub użyj dyktowania głosowego...", "Enter a note or use voice dictation..." ), ( "🎤 Dyktuj", "🎤 Dictate" ), ( "Zapisz Notatkę", "Save note" ), ( "📸 Zrzut Ula", "📸 Hive snapshot" ), ( "🟧 Krata odgrodowa", "🟧 Queen excluder" ), ( "🟦 Szczelna folia nad korpusem", "🟦 Sealed film above the body" ), ( "Krata odgrodowa nad korpusem", "Queen excluder above the body" ), ( "Folia na korpusie", "Film on the body" ), ( "matka jest w tym korpusie", "the queen is in this body" ), ( "Matka", "Queen" ), ( "Otwarty wylotek w korpusie", "Open entrance in this body" ), ( "Otwiera wylotek w tym korpusie i pozwala prowadzić ul dwurodzinny.", "Opens this body's entrance and allows a two-queen colony." ), ( "Upuść tutaj, aby przenieść korpus nad ten korpus", "Drop here to move the body above this one" ), ( "Upuść tutaj, aby przenieść korpus pod ten korpus", "Drop here to move the body below this one" ), ( "Dodaj korpus nad", "Add body above" ), ( "Dodaj korpus pod", "Add body below" ), ( "W ulu musi pozostać co najmniej jeden korpus", "At least one hive body must remain" ), ( "Usuń ten korpus", "Remove this body" ), ( "Ul w ocenie", "Hive under evaluation" ), ( "Przegląd do oceny", "Breeding evaluation review" ), ( "Dodatkowe uwagi", "Additional notes" ), ( "Zapisz przegląd", "Save review" ), ( "Pożytek", "Honey flow" ), ( "Masa (kg)", "Mass (kg)" ), ( "Dodaj pożytek", "Add honey flow" ), ( "Usuń pożytek", "Remove honey flow" ), ( "Łącznie:", "Total:" ) ]
                in
                Expect.equal True (List.all identity (List.map (\( key, expected ) -> t.hiveDetail.localize key == expected) corpus))
        , test "legacy PL literals stay unchanged via hiveDetail slice" <|
            \_ ->
                let
                    t =
                        translationsFor PL

                    corpus : List ( String, String )
                    corpus =
                        [ ( "Nazwa Ula:", "Hive name:" ), ( "Karta Ula: ", "Hive details: " ), ( "Ramka: ", "Frame: " ), ( " | Maks. pojemność: ", " | Max capacity: " ), ( "Ramka nadstawki: ", "Super frame: " ), ( " | Liczba ramek: ", " | Frame count: " ), ( " | Liczba nadstawek: ", " | Super count: " ), ( "Zapisz pełny stan ula jako notatkę", "Save the full hive state as a note" ), ( "Dane Techniczne", "Technical data" ), ( "Technical data", "Technical data" ), ( "Matka Pszczela", "Queen" ), ( "Typ Ramki:", "Frame type:" ), ( "Liczba ramek:", "Frame count:" ), ( "Liczba ramek w nadstawce:", "Frames in super:" ), ( "Czy jest nadstawka", "Has a super" ), ( "Poławiacz pyłku:", "Pollen trap:" ), ( "Nie / Czarny opalitek", "No / black tag" ), ( "Edytor Korpusów", "Hive body editor" ), ( "Informacje o edytorze korpusów", "Hive body editor information" ), ( "Zarządzaj korpusami ula, obecnością matki w poszczególnych korpusach oraz kratami odgrodowymi.", "Manage hive bodies, queen location, and queen excluders." ), ( "Przeciągnij korpus i upuść w górnej strefie, aby przenieść go nad inny, lub w dolnej strefie, aby umieścić go pod nim.", "Drop it in the upper zone to move it above another body, or in the lower zone to place it below." ), ( "Konfiguracja Gniazda i Nadstawek", "Brood nest and supers" ), ( "Gniazdo:", "Brood nest:" ), ( "Nadstawka:", "Super:" ), ( "Nadstawki:", "Supers:" ), ( "Brak nadstawki (zaznacz pole „Czy jest nadstawka” w Danych Technicznych powyżej, aby dodać).", "No super (select “Has a super” in the technical data above to add one)." ), ( "➕ Dodaj nadstawkę", "➕ Add a super" ), ( "➖ Zabierz nadstawkę", "➖ Remove a super" ), ( "Notatki", "Notes" ), ( "Warroza", "Varroa" ), ( "Karmienie", "Feeding" ), ( "Przegląd", "Inspection" ), ( "Leczenie", "Treatment" ), ( "Dodaj tag", "Add tag" ), ( "Usuń tag", "Remove tag" ), ( "Filtruj:", "Filter:" ), ( "Brak notatek z tym tagiem", "No notes with this tag" ), ( "Zamknij listę tagów", "Close tag list" ), ( "Wszystkie tagi dodane", "All tags added" ), ( "Do zrobienia", "To do" ), ( "Używa ramki pracy", "Uses a work frame" ), ( "Sekcja do wycięcia:", "Section to cut:" ), ( "Sekcja ", "Section " ), ( "Data wycięcia:", "Cut date:" ), ( "Wytnij sekcję ", "Cut section " ), ( "Ostatnie wycięcie: ", "Last cut: " ), ( " (sekcja ", " (section " ), ( "Wpisz notatkę lub użyj dyktowania głosowego...", "Enter a note or use voice dictation..." ), ( "🎤 Dyktuj", "🎤 Dictate" ), ( "Zapisz Notatkę", "Save note" ), ( "📸 Zrzut Ula", "📸 Hive snapshot" ), ( "🟧 Krata odgrodowa", "🟧 Queen excluder" ), ( "🟦 Szczelna folia nad korpusem", "🟦 Sealed film above the body" ), ( "Krata odgrodowa nad korpusem", "Queen excluder above the body" ), ( "Folia na korpusie", "Film on the body" ), ( "matka jest w tym korpusie", "the queen is in this body" ), ( "Matka", "Queen" ), ( "Otwarty wylotek w korpusie", "Open entrance in this body" ), ( "Otwiera wylotek w tym korpusie i pozwala prowadzić ul dwurodzinny.", "Opens this body's entrance and allows a two-queen colony." ), ( "Upuść tutaj, aby przenieść korpus nad ten korpus", "Drop here to move the body above this one" ), ( "Upuść tutaj, aby przenieść korpus pod ten korpus", "Drop here to move the body below this one" ), ( "Dodaj korpus nad", "Add body above" ), ( "Dodaj korpus pod", "Add body below" ), ( "W ulu musi pozostać co najmniej jeden korpus", "At least one hive body must remain" ), ( "Usuń ten korpus", "Remove this body" ), ( "Ul w ocenie", "Hive under evaluation" ), ( "Przegląd do oceny", "Breeding evaluation review" ), ( "Dodatkowe uwagi", "Additional notes" ), ( "Zapisz przegląd", "Save review" ), ( "Pożytek", "Honey flow" ), ( "Masa (kg)", "Mass (kg)" ), ( "Dodaj pożytek", "Add honey flow" ), ( "Usuń pożytek", "Remove honey flow" ), ( "Łącznie:", "Total:" ) ]
                in
                Expect.equal True (List.all identity (List.map (\( key, _ ) -> t.hiveDetail.localize key == key) corpus))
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
                        [ ( "Ładowanie uliku...", "Loading mating hive..." ), ( "Ulik Weselny: ", "Mating hive: " ), ( "Aktualny stan: ", "Current status: " ), ( "Czy jest tam matka:", "Is there a queen:" ), ( "Spodziewany termin unasiennienia (+10 dni):", "Expected mating date (+10 days):" ), ( "Oczekiwanie na unasiennienie (przed terminem)", "Waiting for mating (before expected date)" ), ( "W terminie (10-21 dni od wygryzienia)", "On time (10–21 days after emergence)" ), ( "✓ W terminie", "✓ On time" ), ( "Przekroczono termin (>21 dni)", "Past due (>21 days)" ), ( "✗ Przekroczony", "✗ Overdue" ), ( "➕ Poddano matecznik (M)", "➕ Queen cell added (M)" ), ( "➕ Poddano matkę nieunasiennioną (N)", "➕ Unmated queen added (N)" ), ( "🧹 Opróżnij ulik (P)", "🧹 Empty mating hive (P)" ), ( "🦋 Matka się wygryzła (N)", "🦋 Queen emerged (N)" ), ( "🦋 Potwierdź wygryzienie (N)", "🦋 Confirm queen emerged (N)" ), ( "❌ Matecznik się nie wygryzł (B)", "❌ Queen did not emerge (B)" ), ( "👑 Matka się unasienniła (UNC)", "👑 Queen mated (UNC)" ), ( "👑 Potwierdź unasiennienie (UNC)", "👑 Confirm queen mated (UNC)" ), ( "🏷️ Zaopalitkuj", "🏷️ Mark queen with tag" ), ( "⚠️ Matka strutowiała / zniknęła (B)", "⚠️ Queen became a drone layer / disappeared (B)" ), ( "Matka unasienniona / czerwi (pełny sukces uliku weselnego)", "Queen mated and laying (mating hive success)" ), ( "zabieram matkę (B)", "Queen removed (B)" ), ( "➕ Przejdź do Bezmatek (B)", "➕ Set as queenless (B)" ), ( "Historia zmian uliku", "Mating hive history" ), ( "Brak wpisów w historii", "No history entries" ) ]
                in
                Expect.equal True (List.all identity (List.map (\( key, expected ) -> t.ulikDetail.localize key == expected) corpus))
        , test "legacy PL literals stay unchanged via ulikDetail slice" <|
            \_ ->
                let
                    t =
                        translationsFor PL

                    corpus : List ( String, String )
                    corpus =
                        [ ( "Ładowanie uliku...", "Loading mating hive..." ), ( "Ulik Weselny: ", "Mating hive: " ), ( "Aktualny stan: ", "Current status: " ), ( "Czy jest tam matka:", "Is there a queen:" ), ( "Spodziewany termin unasiennienia (+10 dni):", "Expected mating date (+10 days):" ), ( "Oczekiwanie na unasiennienie (przed terminem)", "Waiting for mating (before expected date)" ), ( "W terminie (10-21 dni od wygryzienia)", "On time (10–21 days after emergence)" ), ( "✓ W terminie", "✓ On time" ), ( "Przekroczono termin (>21 dni)", "Past due (>21 days)" ), ( "✗ Przekroczony", "✗ Overdue" ), ( "➕ Poddano matecznik (M)", "➕ Queen cell added (M)" ), ( "➕ Poddano matkę nieunasiennioną (N)", "➕ Unmated queen added (N)" ), ( "🧹 Opróżnij ulik (P)", "🧹 Empty mating hive (P)" ), ( "🦋 Matka się wygryzła (N)", "🦋 Queen emerged (N)" ), ( "🦋 Potwierdź wygryzienie (N)", "🦋 Confirm queen emerged (N)" ), ( "❌ Matecznik się nie wygryzł (B)", "❌ Queen did not emerge (B)" ), ( "👑 Matka się unasienniła (UNC)", "👑 Queen mated (UNC)" ), ( "👑 Potwierdź unasiennienie (UNC)", "👑 Confirm queen mated (UNC)" ), ( "🏷️ Zaopalitkuj", "🏷️ Mark queen with tag" ), ( "⚠️ Matka strutowiała / zniknęła (B)", "⚠️ Queen became a drone layer / disappeared (B)" ), ( "Matka unasienniona / czerwi (pełny sukces uliku weselnego)", "Queen mated and laying (mating hive success)" ), ( "zabieram matkę (B)", "Queen removed (B)" ), ( "➕ Przejdź do Bezmatek (B)", "➕ Set as queenless (B)" ), ( "Historia zmian uliku", "Mating hive history" ), ( "Brak wpisów w historii", "No history entries" ) ]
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
                        [ ( "Prywatność i zgody", "Privacy & Consent" ), ( "Niezbędna pamięć przeglądarki", "Essential browser storage" ), ( "Zawsze aktywna: logowanie Firebase, ustawienia interfejsu i zapis tej decyzji.", "Always active: Firebase sign-in, interface preferences and this choice." ), ( "Zawsze aktywne", "Always active" ), ( "Opcjonalna diagnostyka i analityka", "Optional diagnostics and analytics" ), ( "Opcja jest domyślnie wyłączona. Zmiana zostaje zapisana w tej przeglądarce.", "Off by default. Your choice is saved in this browser." ), ( "Włącza podwidok monitorowania warrozy z wykresem i trendami dla pasieczysk towarowych. Metodę oceny porażenia warrozą (naturalny osyp albo test pudrowy) wybiera się dla każdej pasieki w sekcji „Monitorowanie warrozy” w karcie ula albo w oknie jej edycji (przycisk ✏️ na liście pasieczysk).", "Enables the varroa monitoring subview with chart and trends for commercial apiaries. The varroa infestation assessment method (natural mite drop or powder test) is chosen for each apiary in the “Varroa monitoring” section of a hive card or in its edit window (the ✏️ button on the apiary list)." ), ( "Włącz ule w ocenie hodowlanej", "Enable breeding evaluation for hives" ), ( "Włącza formularz oceny hodowlanej dla wybranych uli towarowych.", "Enables the breeding evaluation form for selected commercial hives." ), ( "Najpierw włącz Pasieczyska Towarowe.", "Enable Commercial Apiaries first." ) ]
                in
                Expect.equal True (List.all identity (List.map (\( key, expected ) -> t.settings.localize key == expected) corpus))
        , test "legacy PL literals stay unchanged via settings slice" <|
            \_ ->
                let
                    t =
                        translationsFor PL

                    corpus : List ( String, String )
                    corpus =
                        [ ( "Prywatność i zgody", "Privacy & Consent" ), ( "Niezbędna pamięć przeglądarki", "Essential browser storage" ), ( "Zawsze aktywna: logowanie Firebase, ustawienia interfejsu i zapis tej decyzji.", "Always active: Firebase sign-in, interface preferences and this choice." ), ( "Zawsze aktywne", "Always active" ), ( "Opcjonalna diagnostyka i analityka", "Optional diagnostics and analytics" ), ( "Opcja jest domyślnie wyłączona. Zmiana zostaje zapisana w tej przeglądarce.", "Off by default. Your choice is saved in this browser." ), ( "Włącza podwidok monitorowania warrozy z wykresem i trendami dla pasieczysk towarowych. Metodę oceny porażenia warrozą (naturalny osyp albo test pudrowy) wybiera się dla każdej pasieki w sekcji „Monitorowanie warrozy” w karcie ula albo w oknie jej edycji (przycisk ✏️ na liście pasieczysk).", "Enables the varroa monitoring subview with chart and trends for commercial apiaries. The varroa infestation assessment method (natural mite drop or powder test) is chosen for each apiary in the “Varroa monitoring” section of a hive card or in its edit window (the ✏️ button on the apiary list)." ), ( "Włącz ule w ocenie hodowlanej", "Enable breeding evaluation for hives" ), ( "Włącza formularz oceny hodowlanej dla wybranych uli towarowych.", "Enables the breeding evaluation form for selected commercial hives." ), ( "Najpierw włącz Pasieczyska Towarowe.", "Enable Commercial Apiaries first." ) ]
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
                        [ ( "Skuteczność leczenia", "Treatment efficacy" ), ( "Pomiar przed zabiegiem", "Measurement before treatment" ), ( "Pomiar po zabiegu", "Measurement after treatment" ), ( "Zapisz pomiar przed zabiegiem", "Save measurement before treatment" ), ( "Zapisz pomiar po zabiegu", "Save measurement after treatment" ), ( "Najpierw zarejestruj pomiar przed zabiegiem.", "Register the measurement before treatment first." ), ( "Brak pomiaru przed zabiegiem.", "No measurement before treatment." ), ( "Brak pomiaru po zabiegu.", "No measurement after treatment." ), ( "Pomiar przed zabiegiem: ", "Before treatment: " ), ( "Pomiar po zabiegu: ", "After treatment: " ), ( "Skuteczność leczenia: ", "Treatment efficacy: " ), ( "Nie można wyliczyć skuteczności, ponieważ pomiar przed zabiegiem wynosi 0.", "Efficacy cannot be calculated because the before-treatment measurement is 0." ), ( "Zapisano pomiar przed zabiegiem.", "Measurement before treatment saved." ), ( "Zapisano pomiar po zabiegu.", "Measurement after treatment saved." ), ( "Metoda oceny porażenia warrozą rodziny", "Varroa infestation assessment method" ), ( "Data pomiaru", "Measurement date" ), ( "Liczba pszczół", "Bee count" ), ( "Data włożenia wkładki", "Insert tray date" ), ( "Data wyjęcia wkładki", "Removal date" ), ( "Zapisz pomiar", "Save measurement" ), ( " szt./dzień", " mites/day" ) ]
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
