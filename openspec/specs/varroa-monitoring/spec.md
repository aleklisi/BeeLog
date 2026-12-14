# varroa-monitoring Specification

## Purpose
Zbiera pomiary warrozy z notatek uli towarowych i pokazuje je w pasiece jako wykres serii per ul z wykładniczymi trendami oraz filtrującą legendą. Obsługuje dwie metody pomiaru: naturalny osyp i test pudrowy.

## Requirements

### Requirement: Per-hive monitoring opt-in
Każdy ul towarowy SHALL mieć flagę `varroaMonitoringEnabled`, domyślnie `false`. Checkbox „Monitorowanie warrozy” SHALL być widoczny w sekcji „Ustawienia” szczegółów ula tylko przy włączonym globalnym monitorowaniu i SHALL zapisywać zmianę natychmiast. Flaga decyduje o sekcji pomiaru w karcie ula; wyłączenie flagi SHALL NOT usuwać notatek pomiarowych ani ukrywać dotychczasowych pomiarów na wykresie pasieki.

#### Scenario: Default off for a new and existing hive
- **WHEN** użytkownik otworzy ustawienia ula towarowego, który nie ma zapisanej flagi
- **THEN** checkbox „Monitorowanie warrozy” jest odznaczony
- **AND** sekcja pomiaru „Monitorowanie warrozy” nie jest widoczna w karcie tego ula

#### Scenario: Enable monitoring for one hive
- **GIVEN** globalne monitorowanie warrozy jest włączone
- **WHEN** użytkownik zaznaczy „Monitorowanie warrozy” w ustawieniach ula
- **THEN** flaga ula zostaje zapisana jako włączona
- **AND** w karcie ula pojawia się zwijana sekcja „Monitorowanie warrozy” z formularzem nowego pomiaru dla tego ula

#### Scenario: Disable monitoring without deleting notes
- **GIVEN** ul ma włączone monitorowanie i zapisane notatki pomiarowe
- **WHEN** użytkownik odznaczy „Monitorowanie warrozy”
- **THEN** sekcja pomiaru znika z karty ula
- **AND** jego notatki pozostają w widoku notatek ula
- **AND** jego dotychczasowe pomiary nadal są rysowane na wykresie pasieki

#### Scenario: Global setting hides the checkbox
- **GIVEN** globalne monitorowanie warrozy jest wyłączone
- **WHEN** użytkownik otworzy ustawienia ula towarowego
- **THEN** checkbox „Monitorowanie warrozy” nie jest widoczny

### Requirement: One measurement method per commercial apiary
Pasieka towarowa SHALL przechowywać metodę pomiaru warrozy wspólną dla wszystkich jej uli. Dozwolone metody to `osyp` („Naturalny osyp”, jednostka „szt./dzień”) oraz `na100pszczol` („Test pudrowy”, jednostka „%”). Domyślna metoda SHALL być `osyp`. Metoda SHALL być edytowalna w oknie edycji pasieki oraz w sekcji „Monitorowanie warrozy” karty ula, przy czym wybór w karcie ula SHALL zapisywać tę samą metodę pasieki natychmiast.

#### Scenario: Default method
- **WHEN** użytkownik otworzy edycję pasieki towarowej bez zapisanej metody
- **THEN** wybrana jest metoda „Naturalny osyp”
- **AND** wykres używa jednostki „szt./dzień”

#### Scenario: Change the apiary method
- **GIVEN** pasieka ma zapisane pomiary metody `osyp`
- **WHEN** użytkownik zmieni metodę na `na100pszczol`
- **THEN** nowe pomiary są zapisywane z metodą `na100pszczol`
- **AND** wcześniejsze pomiary `osyp` nadal są widoczne na wykresie (nie znikają po dodaniu pomiarów nowej metody)
- **AND** gdy pasieka ma pomiary obu metod, domyślny widok wykresu pokazuje obie metody naraz, a wykres z pomiarami wyłącznie poprzedniej metody pokazuje tę metodę

#### Scenario: Method is unavailable for mating apiaries
- **WHEN** użytkownik edytuje pasiekę weselną
- **THEN** nie widzi ustawienia metody pomiaru warrozy

#### Scenario: Change the method in the hive (family) card
- **GIVEN** pasieka używa metody `osyp`, a użytkownik otworzył sekcję „Monitorowanie warrozy” w karcie ula z włączonym monitorowaniem
- **WHEN** użytkownik wybiera w selektorze „Metoda oceny porażenia warrozą rodziny” opcję „Test pudrowy”
- **THEN** zapisana metoda pasieki zmienia się na `na100pszczol` bez potrzeby otwierania edycji pasieki
- **AND** formularz pomiaru tego ula od razu pokazuje pola testu pudrowego
- **AND** przy selektorze widnieje informacja, że metoda jest wspólna dla wszystkich uli pasieki

### Requirement: Naturalny osyp measurement form
Dla metody `osyp` sekcja „Monitorowanie warrozy” w karcie ula SHALL zawierać datę włożenia wkładki, datę wyjęcia wkładki i liczbę roztoczy na wkładce. Data wyjęcia SHALL NOT być wcześniejsza niż data włożenia, a okres pomiaru SHALL obejmować co najmniej jeden dzień. Aplikacja SHALL obliczać osyp dzienny jako `liczba roztoczy / liczba dni` i SHALL używać daty wyjęcia wkładki jako daty punktu na wykresie.

#### Scenario: Save a natural drop measurement
- **GIVEN** pasieka używa metody `osyp`
- **WHEN** użytkownik poda datę włożenia wkładki, późniejszą datę wyjęcia i liczbę roztoczy, a następnie zapisze pomiar
- **THEN** powstaje notatka pomiarowa z surowymi danymi i obliczonym osypem dziennym
- **AND** punkt na wykresie pojawia się w dacie wyjęcia wkładki

#### Scenario: Daily drop calculation
- **WHEN** użytkownik zapisze 60 roztoczy z okresu 5 dni
- **THEN** osyp dzienny wynosi `12`
- **AND** notatka zawiera daty włożenia i wyjęcia wkładki oraz liczbę roztoczy

#### Scenario: Removal date before insertion date
- **WHEN** data wyjęcia wkładki jest wcześniejsza niż data włożenia
- **THEN** formularz pokazuje błąd przy dacie wyjęcia
- **AND** żadna notatka nie zostaje utworzona

#### Scenario: Zero-day period
- **WHEN** data wyjęcia jest taka sama jak data włożenia
- **THEN** formularz pokazuje błąd o minimalnym okresie jednego dnia
- **AND** żadna notatka nie zostaje utworzona

### Requirement: Test pudrowy measurement form
Dla metody `na100pszczol` sekcja „Monitorowanie warrozy” w karcie ula SHALL zawierać datę, liczbę pszczół oraz liczbę roztoczy. Liczba pszczół SHALL być wybierana z dwóch wartości: 300 sztuk (85 ml) albo 400 sztuk (100 ml). Aplikacja SHALL obliczać wynik jako `ceiling(liczba roztoczy * 100 / liczba pszczół)` i SHALL rysować ten wynik na wykresie.

#### Scenario: Save a powdered-sugar measurement
- **GIVEN** pasieka używa metody `na100pszczol`
- **WHEN** użytkownik poda datę, wybierze liczbę pszczół i liczbę roztoczy, a następnie zapisze pomiar
- **THEN** powstaje notatka pomiarowa z surowymi danymi i obliczonym wynikiem
- **AND** punkt na wykresie pojawia się w podanej dacie

#### Scenario: Result rounded up for 300 bees
- **WHEN** użytkownik zapisze 5 roztoczy dla 300 pszczół
- **THEN** wynik wynosi `ceiling(5 * 100 / 300) = 2`
- **AND** notatka zawiera liczbę pszczół, liczbę roztoczy i wynik `2`

#### Scenario: Result rounded up for 400 bees
- **WHEN** użytkownik zapisze 7 roztoczy dla 400 pszczół
- **THEN** wynik wynosi `ceiling(7 * 100 / 400) = 2`
- **AND** notatka zawiera liczbę pszczół, liczbę roztoczy i wynik `2`

#### Scenario: Invalid bee count
- **WHEN** użytkownik nie wybierze liczby pszczół
- **THEN** formularz pokazuje błąd przy liczbie pszczół
- **AND** żadna notatka nie zostaje utworzona

### Requirement: Measurement notes are the only data source
Pomiar warrozy SHALL być zapisywany wyłącznie jako notatka w istniejącej podkolekcji `hives/{hiveId}/notes`. Akcja „Dodaj pomiar warrozy” SHALL tworzyć notatkę o stałym formacie z markerem `[BeeLog warroza v1]`, metodą, surowymi danymi metody i obliczonym `[WYNIK]`. Notatka SHALL być widoczna i edytowalna w zwykłej liście notatek ula. Aplikacja SHALL NOT tworzyć nowej kolekcji ani dokumentu pomiaru.

#### Scenario: Save a measurement from the hive card
- **GIVEN** pasieka ma włączone monitorowanie, a ul w jej karcie ma włączoną flagę monitorowania
- **WHEN** użytkownik otworzy sekcję „Monitorowanie warrozy” w karcie tego ula, wypełni pola wymagane przez metodę i zapisze pomiar
- **THEN** sekcja nie zawiera wyboru ula, ponieważ pomiar zawsze dotyczy otwartego ula
- **THEN** powstaje jedna notatka w notatkach tego ula
- **AND** jej tekst zawiera marker, metodę, surowe dane i obliczony wynik
- **AND** notatka jest widoczna w szczegółach tego ula

#### Scenario: Measurement appears in the chart
- **GIVEN** ul ma zapisaną notatkę pomiarową z datą i wynikiem
- **WHEN** użytkownik otworzy podwidok „Monitorowanie warrozy”
- **THEN** wykres zawiera punkt dla tej daty i wyniku
- **AND** punkt ma kolor przypisany do tego ula

#### Scenario: Edit or delete a measurement note
- **GIVEN** istnieje notatka pomiarowa
- **WHEN** użytkownik zmieni jej wynik lub usunie notatkę
- **THEN** po następnym otwarciu podwidoku wykres odzwierciedla zmieniony wynik albo nie zawiera już tego punktu

#### Scenario: Manually written marker is not collected
- **GIVEN** użytkownik wpisze znacznik pomiaru ręcznie w zwykłej notatce
- **WHEN** otworzy podwidok monitorowania
- **THEN** taka notatka nie jest uwzględniona, ponieważ nie powstała przez akcję „Dodaj pomiar warrozy”

### Requirement: Measurement form validation
Sekcja „Monitorowanie warrozy” w karcie ula SHALL wymagać, aby otwarty ul miał włączone monitorowanie, oraz liczb nieujemnych. Pola dat SHALL akceptować wyłącznie poprawne daty `YYYY-MM-DD`, a data wyjęcia wkładki SHALL NOT być późniejsza niż dzisiejsza. Liczby SHALL akceptować separator dziesiętny kropkę i przecinek. Błędy SHALL być pokazane przy polach, a niepoprawny formularz SHALL NOT tworzyć notatki.

#### Scenario: Missing or invalid date
- **WHEN** użytkownik wyśle pomiar bez wymaganej daty albo z datą niepoprawną
- **THEN** formularz pokazuje błąd przy dacie
- **AND** żadna notatka nie zostaje utworzona

#### Scenario: Future date
- **WHEN** użytkownik poda datę późniejszą niż dzisiejsza
- **THEN** formularz pokazuje błąd przy dacie
- **AND** żadna notatka nie zostaje utworzona

#### Scenario: Negative or non-numeric value
- **WHEN** użytkownik wpisze ujemną lub nieliczbową liczbę roztoczy
- **THEN** formularz pokazuje błąd przy wartości
- **AND** żadna notatka nie zostaje utworzona

#### Scenario: Decimal value with a comma
- **WHEN** użytkownik wpisze `3,5` jako liczbę roztoczy
- **THEN** pomiar zostaje zapisany jako `3.5`
- **AND** wykres pokazuje wartość `3,5` w polskiej lokalizacji

#### Scenario: Successful save resets the form
- **WHEN** pomiar zostanie zapisany poprawnie
- **THEN** formularz wraca do wartości domyślnych, a użytkownik widzi potwierdzenie
- **AND** wykres zostaje odświeżony

### Requirement: Conditional varroa subview in a commercial apiary
Widok uli pasieki towarowej SHALL udostępniać przełącznik podwidoków „Ule” i „Monitorowanie warrozy”, gdy globalne monitorowanie jest włączone. Podwidok monitorowania SHALL zawierać wyłącznie wykres agregowany ze wszystkich uli pasieki i SHALL NOT zawierać formularza nowego pomiaru. W przeciwnym razie podwidok monitorowania SHALL być ukryty. Pasieki weselne SHALL NOT pokazywać tego przełącznika.

#### Scenario: Show the subview for an eligible apiary
- **GIVEN** globalne monitorowanie jest włączone
- **WHEN** użytkownik otworzy widok pasieki towarowej
- **THEN** widzi przełącznik „Ule” i „Monitorowanie warrozy”
- **AND** domyślnie aktywny jest podwidok „Ule”

#### Scenario: Subview has no measurement form
- **GIVEN** użytkownik jest w podwidoku „Monitorowanie warrozy”
- **WHEN** przegląda widok
- **THEN** nie widzi formularza nowego pomiaru ani przycisku zapisu pomiaru
- **AND** widok informuje, że nowy pomiar dodaje się w karcie ula, w sekcji „Monitorowanie warrozy”

#### Scenario: Fall back when the condition stops being met
- **GIVEN** użytkownik jest w podwidoku „Monitorowanie warrozy”
- **WHEN** wyłączy globalne ustawienie monitorowania
- **THEN** widok wraca do podwidoku „Ule”
- **AND** zakładka monitorowania znika

#### Scenario: Mating apiary has no varroa subview
- **WHEN** użytkownik otworzy widok pasieki weselnej
- **THEN** nie widzi przełącznika „Monitorowanie warrozy”

### Requirement: Multi-hive chart with dates and results
Podwidok „Monitorowanie warrozy” SHALL rysować wykres z osią X dnia pomiaru i osią Y liczby roztoczy z jednostką metody z selektora podglądu (w widoku obu metod obie jednostki), zbierający dane ze wszystkich jej uli niezależnie od flagi ula. Każdy ul z pomiarami SHALL mieć stały kolor, punkty i osobną linię trendu dla każdej metody, a wykres SHALL pokazywać wszystkie serie do wyboru jednego ula w legendzie.

#### Scenario: Multiple hives have measurements
- **GIVEN** dwa ule w pasiece mają pomiary w bieżącej metodzie
- **WHEN** użytkownik otworzy podwidok monitorowania
- **THEN** oba zbiory punktów są widoczne na jednym wykresie
- **AND** każdy ul ma inny kolor i osobną linię trendu
- **AND** oś X jest podpisana „Dzień pomiaru” i pokazuje daty pomiarów, a oś Y jest podpisana „Liczba roztoczy” z jednostką metody i pokazuje wyniki

#### Scenario: Hive without measurements
- **GIVEN** ul nie ma pomiarów w bieżącej metodzie
- **WHEN** użytkownik otworzy podwidok monitorowania
- **THEN** wykres nie rysuje punktów ani trendu dla tego ula
- **AND** legenda pokazuje jego nazwę jako nieaktywną

#### Scenario: Measurements from a hive with monitoring currently off
- **GIVEN** ul ma zapisane pomiary, ale jego flaga monitorowania jest obecnie wyłączona
- **WHEN** użytkownik otworzy podwidok monitorowania
- **THEN** wykres nadal zawiera punkty tego ula

#### Scenario: No measurements at all
- **GIVEN** żaden ul nie ma pomiarów w bieżącej metodzie
- **WHEN** użytkownik otworzy podwidok monitorowania
- **THEN** widzi stan pusty z instrukcją dodania pierwszego pomiaru w karcie ula
- **AND** nie widzi pustego układu osi

#### Scenario: Chart note in info tooltip
- **WHEN** użytkownik otworzy podwidok monitorowania
- **THEN** pod wykresem nie ma stałego akapitu z uwagą o zbieraniu pomiarów
- **AND** ikona „i” pokazuje w dymku tekst, że wykres zbiera pomiary ze wszystkich uli pasieki, a nowy pomiar dodaje się w karcie ula

#### Scenario: Loading and error states
- **WHEN** aplikacja pobiera notatki pomiarowe
- **THEN** widok pokazuje stan ładowania
- **WHEN** pobieranie się nie powiedzie
- **THEN** widok pokazuje czytelny błąd i akcję ponowienia

### Requirement: Chart date range filter
Wykres SHALL udostępniać nad wykresem pola „Od” i „Do”; puste pole SHALL nie ograniczać zakresu z tej strony, a zakres SHALL obejmować wyłącznie pomiary z zakresu, granice włącznie. Oś X SHALL zaczynać się od „Od” i kończyć na „Do”; przy pustym polu od najwcześniejszego, przy pustym „Do” do najpóźniejszego pomiaru z zakresu. Zakres SHALL resetować się przy zmianie pasieki, przejściu do „Ule” i wyłączeniu monitorowania; „Wyczyść” SHALL przywracać pełny zakres.

#### Scenario: Filter by measurement day range
- **GIVEN** ul ma pomiary z dni 1 maja i 15 maja
- **WHEN** użytkownik ustawi „Od” na 10 maja
- **THEN** wykres pokazuje wyłącznie pomiar z 15 maja
- **AND** trend i czas podwojenia są wyliczane tylko z punktów w zakresie

#### Scenario: Inclusive bounds and open-ended range
- **WHEN** użytkownik ustawi tylko „Do” albo tylko „Od”
- **THEN** pomiary na granicy zakresu są uwzględnione, a strona bez daty nie ogranicza wykresu

#### Scenario: From after to
- **WHEN** data „Od” jest późniejsza niż data „Do”
- **THEN** widok pokazuje błąd przy polach zakresu
- **AND** żaden punkt nie jest rysowany

#### Scenario: No measurements in range
- **GIVEN** wszystkie pomiary pasieki są poza wybranym zakresem
- **WHEN** użytkownik otworzy podwidok monitorowania z ustawionym zakresem
- **THEN** widok pokazuje stan pusty informujący o braku pomiarów w wybranym zakresie dat, zamiast pustego układu osi

#### Scenario: Clear and reset the range
- **WHEN** użytkownik kliknie „Wyczyść” albo przejdzie do podwidoku „Ule” i wróci do monitorowania
- **THEN** pola „Od” i „Do” są puste, a wykres pokazuje wszystkie pomiary

#### Scenario: Axis spans Od to Do
- **GIVEN** ul ma pomiary z 10 maja i 20 maja
- **WHEN** użytkownik ustawi „Od” na 1 maja i „Do” na 31 maja
- **THEN** oś X zaczyna się 1 maja i kończy 31 maja
- **AND** punkty nadal dotyczą wyłącznie pomiarów z zakresu Od–Do

### Requirement: Exponential trend and doubling time
Dla każdego ula z co najmniej dwoma dodatnimi wynikami aplikacja SHALL wyznaczać trend wykładniczy przez regresję liniową `ln(wynik)` względem liczby dni, a następnie SHALL rysować dopasowaną krzywą i podawać wyliczony czas podwojenia w tygodniach. Wyniki zerowe SHALL pozostawać widoczne jako punkty, ale SHALL NOT być używane w logarytmicznym dopasowaniu. Przy mniej niż dwóch dodatnich punktach aplikacja SHALL NOT rysować dopasowanej linii trendu.

#### Scenario: Trend from measurements
- **GIVEN** ul ma co najmniej dwa dodatnie pomiary w różnych datach
- **WHEN** wykres jest rysowany
- **THEN** ul ma wykładniczą linię trendu dopasowaną do jego punktów
- **AND** etykieta trendu podaje czas podwojenia w tygodniach

#### Scenario: Zero values remain visible
- **GIVEN** ul ma pomiar równy zero oraz co najmniej dwa pomiary dodatnie
- **WHEN** wykres jest rysowany
- **THEN** punkt zerowy jest widoczny na wykresie
- **AND** nie wpływa na dopasowanie logarytmiczne

#### Scenario: Too few positive measurements
- **GIVEN** ul ma tylko jeden dodatni pomiar
- **WHEN** wykres jest rysowany
- **THEN** punkt jest widoczny, ale nie ma dopasowanej linii trendu

### Requirement: Three-to-four-week reference band
Po wybraniu jednego ula w legendzie wykres SHALL pokazywać pasmo odniesienia między krzywą podwajania co 3 tygodnie i krzywą podwajania co 4 tygodnie, zakotwiczone w pierwszym dodatnim pomiarze tego ula. W widoku wszystkich uli pasmo SHALL być ukryte, a opis wykresu SHALL informować o oczekiwanym podwojeniu co 3–4 tygodnie.

#### Scenario: Reference band for a selected hive
- **GIVEN** wybrany ul ma co najmniej jeden dodatni pomiar
- **WHEN** wykres pokazuje tylko ten ul
- **THEN** widoczne jest pasmo między podwojeniem co 21 dni i co 28 dni
- **AND** pasmo zaczyna się w pierwszym dodatnim pomiarze ula

#### Scenario: No band without a positive measurement
- **GIVEN** wybrany ul ma tylko pomiary zerowe
- **WHEN** wykres pokazuje tylko ten ul
- **THEN** pasmo odniesienia nie jest rysowane
- **AND** widoczna jest informacja o braku dodatniego pomiaru

#### Scenario: Band hidden for all hives
- **WHEN** wykres pokazuje wszystkie ule
- **THEN** pasmo odniesienia nie jest rysowane
- **AND** opis wykresu nadal zawiera informację o podwojeniu co 3–4 tygodnie

### Requirement: Legend selects a single hive
Legenda pod wykresem SHALL zawierać nazwę każdego ula z próbką jego linii w jego kolorze, bez wartości liczbowych, oraz legendę linii z próbkami i podpisami: pomiar, trend i — przy widocznym paśmie — podwojenie co 3 i co 4 tygodnie. Kliknięcie nazwy SHALL filtrować wykres do tego ula, a ponowne kliknięcie lub „Wszystkie” SHALL przywracać serie; wybór SHALL resetować się przy wejściu do innej pasieki.

#### Scenario: Select one hive
- **GIVEN** wykres pokazuje wiele uli
- **WHEN** użytkownik kliknie nazwę jednego ula w legendzie
- **THEN** wykres pokazuje wyłącznie punkty i trend tego ula
- **AND** wybrany wpis legendy jest wizualnie wyróżniony
- **AND** pasmo 3–4 tygodni jest widoczne

#### Scenario: Clear the selection
- **GIVEN** jeden ul jest wybrany
- **WHEN** użytkownik ponownie kliknie jego nazwę albo wybierze „Wszystkie”
- **THEN** wykres ponownie pokazuje wszystkie serie
- **AND** pasmo odniesienia znika

#### Scenario: Selection resets for another apiary
- **GIVEN** użytkownik wybrał ul w jednej pasiece
- **WHEN** przejdzie do podwidoku monitorowania innej pasieki
- **THEN** żaden ul nie jest wybrany
- **AND** wykres pokazuje wszystkie serie nowej pasieki

#### Scenario: Inactive legend entry
- **GIVEN** ul nie ma pomiarów w bieżącej metodzie
- **WHEN** użytkownik spróbuje kliknąć jego nazwę w legendzie
- **THEN** wybór nie zmienia wykresu

#### Scenario: Line legend explains chart lines
- **GIVEN** wykres pokazuje pomiary i trendy uli
- **WHEN** użytkownik otworzy podwidok monitorowania
- **THEN** legenda pokazuje próbkę linii z punktem i podpis „Pojedynczy pomiar warrozy (kolor = ul)”
- **AND** próbkę linii przerywanej z podpisem o trendzie wykładniczym ula w kolorze ula
- **AND** nad wykresem nie ma pola wyboru ula ani przycisku „Odśwież”

#### Scenario: Reference lines explained only with the band
- **GIVEN** użytkownik wybrał jeden ul z dodatnim pomiarem
- **WHEN** pasmo odniesienia jest widoczne
- **THEN** legenda pokazuje zieloną przerywaną próbkę podwojenia co 3 tygodnie i bursztynową próbkę podwojenia co 4 tygodnie
- **WHEN** użytkownik wybierze „Wszystkie” i pasmo znika
- **THEN** wpisy pasma znikają z legendy linii

### Requirement: Skipped measurements are reported
Pomiary zapisane metodą inną niż wybrana w selektorze podglądu metody SHALL NOT być rysowane w widoku jednej metody. Podwidok SHALL pokazywać liczbę pominiętych pomiarów. W domyślnym widoku automatycznym oraz w widoku obu metod pomiary obu metod SHALL być rysowane, w tym starsze pomiary zapisane poprzednią metodą, i SHALL NOT zwiększać licznika pominiętych. Aplikacja SHALL NOT konwertować jednostek automatycznie.

#### Scenario: Old method after a change
- **GIVEN** pasieka ma pięć pomiarów `osyp`, została przełączona na `na100pszczol`, a użytkownik ręcznie wybrał w selektorze podglądu metodę `na100pszczol`
- **WHEN** użytkownik otworzy podwidok monitorowania
- **THEN** wykres nie zawiera punktów `osyp`
- **AND** widok informuje o pięciu pominiętych pomiarach

#### Scenario: Both methods in the default view
- **GIVEN** pasieka ma pomiary zapisane obiema metodami, a użytkownik nie wybrał ręcznie metody w selektorze podglądu
- **WHEN** użytkownik otworzy podwidok monitorowania
- **THEN** wykres zawiera punkty obu metod naraz, w tym starsze pomiary zapisane poprzednią metodą
- **AND** widok nie informuje o pomiarach pominiętych z powodu metody

#### Scenario: Restore the previous method
- **GIVEN** pasieka ma pominięte pomiary `osyp` w widoku jednej metody `na100pszczol`
- **WHEN** użytkownik wybierze w selektorze metodę `osyp` albo widok obu metod
- **THEN** te pomiary ponownie pojawiają się na wykresie
- **AND** liczba pominiętych pomiarów spada do zera

### Requirement: Accessible and localized monitoring view
Podwidok monitorowania SHALL być dostępny z klawiatury, SHALL mieć czytelny opis dla czytników ekranu oraz SHALL działać w trybie jasnym i ciemnym. Przełącznik podwidoków, panel pomiaru, legenda, komunikaty i etykiety osi SHALL być przetłumaczone na polski i angielski.

#### Scenario: Keyboard and screen reader access
- **WHEN** użytkownik porusza się po podwidoku klawiaturą lub czytnikiem ekranu
- **THEN** przełącznik podwidoków ma `aria-selected` albo równoważny stan, legenda jest listą przycisków, a wykres ma tekstowy opis serii i wartości
- **AND** fokus jest widoczny w obu motywach

#### Scenario: English interface
- **GIVEN** aktywny jest język angielski
- **WHEN** użytkownik otworzy podwidok monitorowania
- **THEN** wszystkie nagłówki, etykiety, jednostki, legendy i komunikaty są po angielsku

#### Scenario: Dark mode
- **GIVEN** włączony jest tryb ciemny
- **WHEN** użytkownik otworzy podwidok monitorowania
- **THEN** osie, siatka, punkty, trendy, legenda i panel pomiaru mają czytelny kontrast

### Requirement: Monthly thresholds per measurement method
Ustawienia użytkownika SHALL przechowywać progi porażenia warrozy w `users/{uid}.varroaThresholds` jako cztery listy po dziewięć wartości (`osyp.safe`, `osyp.alarm`, `na100pszczol.safe`, `na100pszczol.alarm`) w kolejności marzec–listopad. Progi SHALL być globalne dla wszystkich pasieczysk i wyrażone w jednostce swojej metody. Brak pola albo nieprawidłowa wartość SHALL oznaczać wartość domyślną, a odczyt SHALL NOT wymagać migracji.

#### Scenario: Default thresholds for a new user
- **WHEN** użytkownik nie ma zapisanego pola `varroaThresholds`
- **THEN** aplikacja używa domyślnych progów z tabeli poniżej
- **AND** nie wykonuje zapisu do Firestore

| Miesiąc | Osyp bezpieczny | Osyp alarmowy | Test pudrowy bezpieczny | Test pudrowy alarmowy |
|---------|-----------------|---------------|-------------------------|-----------------------|
| Marzec  | 0,5 | 1 | 1 | 1 |
| Kwiecień| 0,5 | 1 | 1 | 1 |
| Maj     | 0,5 | 1 | 1 | 1 |
| Czerwiec| 2   | 3 | 2 | 3 |
| Lipiec  | 2   | 3 | 2 | 3 |
| Sierpień| 2   | 3 | 2 | 3 |
| Wrzesień| 0,5 | 1 | 1 | 2 |
| Październik | 0,5 | 1 | 1 | 2 |
| Listopad| 0,5 | 1 | 1 | 2 |

#### Scenario: Legacy or damaged threshold data
- **GIVEN** zapisane progi mają brakujący miesiąc, brakujący poziom, wartość ujemną albo tekst zamiast liczby
- **WHEN** aplikacja wczytuje ustawienia użytkownika
- **THEN** brakujące i nieprawidłowe wartości są zastępowane domyślnymi dla tego miesiąca i poziomu
- **AND** pozostałe, poprawne wartości są zachowane

#### Scenario: Thresholds are independent per method
- **GIVEN** użytkownik zmienił progi `osyp` i pozostawił progi `na100pszczol` bez zmian
- **WHEN** pasieka używa metody `na100pszczol`
- **THEN** wykres używa progów `na100pszczol` w jednostce `%`
- **AND** zmiany progów `osyp` nie zmieniają wartości progów `na100pszczol`

#### Scenario: Thresholds are not converted between methods
- **WHEN** użytkownik zmieni metodę pasieki z `osyp` na `na100pszczol`
- **THEN** aplikacja używa progów `na100pszczol` bez przeliczania wartości `osyp`
- **AND** nie modyfikuje zapisanych progów żadnej metody

### Requirement: Threshold curve and risk zones on the chart
Wykres SHALL rysować linie progu bezpieczeństwa i alarmowego oraz trzy strefy ryzyka (poniżej, między i powyżej progów) wyłącznie w widoku jednej metody, dla progów tej metody; w widoku obu metod SHALL NOT ich rysować. Linie SHALL być interpolowane liniowo między miesiącami i powtarzać się co roku.

#### Scenario: Threshold lines for the apiary method
- **GIVEN** pasieka używa metody `osyp`, ma zapisane progi `osyp` i w selektorze podglądu wybrano widok jednej metody `osyp` (albo pasieka ma wyłącznie pomiary `osyp`)
- **WHEN** użytkownik otworzy podwidok „Monitorowanie warrozy”
- **THEN** wykres pokazuje zieloną linię progu bezpieczeństwa i czerwoną linię progu alarmowego
- **AND** progi `na100pszczol` nie są rysowane

#### Scenario: No threshold lines in the both-methods view
- **GIVEN** pasieka ma pomiary zapisane obiema metodami i aktywny jest widok obu metod
- **WHEN** użytkownik otworzy podwidok „Monitorowanie warrozy”
- **THEN** wykres nie pokazuje linii ani stref progów żadnej metody
- **AND** legenda nie pokazuje wpisów progów ani stref

#### Scenario: Linear interpolation between month values
- **GIVEN** próg bezpieczeństwa dla czerwca wynosi `2`, a dla lipca `1`
- **WHEN** wykres rysuje próg w tym zakresie
- **THEN** 1 czerwca linia ma wartość `2`, a 1 lipca `1`
- **AND** w połowie czerwca linia ma wartość około `1,5` (odcinek łączy obie wartości)

#### Scenario: Value extended before March and after November
- **GIVEN** próg marcowy wynosi `1`, a listopadowy `0,5`
- **WHEN** wykres rysuje progi w styczniu, lutym i grudniu
- **THEN** od 1 stycznia do 1 marca linia ma stałą wartość `1`
- **AND** od 1 listopada do 31 grudnia linia ma stałą wartość `0,5`

#### Scenario: Risk zones colors
- **GIVEN** próg bezpieczeństwa wynosi `1`, a alarmowy `3`
- **WHEN** wykres rysuje strefy
- **THEN** obszar poniżej linii progu bezpieczeństwa ma jasnozielone, lekko zacieniowane tło
- **AND** obszar między linią progu bezpieczeństwa i alarmowego ma żółte tło
- **AND** obszar powyżej linii progu alarmowego ma czerwone tło

#### Scenario: Equal safe and alarm thresholds
- **GIVEN** próg bezpieczeństwa i alarmowy mają tę samą wartość dla danego miesiąca
- **WHEN** wykres rysuje progi
- **THEN** strefa żółta nie jest rysowana
- **AND** strefa czerwona zaczyna się od tej wartości

#### Scenario: Year boundary
- **GIVEN** zakres osi X przechodzi z grudnia jednego roku w styczeń następnego
- **WHEN** wykres rysuje progi
- **THEN** do 31 grudnia obowiązuje wartość listopadowa starego roku
- **AND** od 1 stycznia obowiązuje wartość marcowa nowego roku

#### Scenario: Thresholds repeat for each year in range
- **GIVEN** zakres osi X obejmuje dwa kolejne lata
- **WHEN** wykres rysuje progi
- **THEN** linie i strefy powtarzają się w obu latach z tymi samymi wartościami miesięcznymi

### Requirement: Thresholds scale with the chart axis
Oś Y wykresu SHALL obejmować zarówno najwyższy widoczny pomiar, jak i najwyższy widoczny próg alarmowy, aby linie progowe nie były przycinane poza obszarem rysowania. Progi SHALL NOT być traktowane jak pomiary: SHALL NOT wpływać na trendy, czas podwojenia, tabelę danych, licznik pominiętych pomiarów ani wpisy legendy uli.

#### Scenario: Threshold above all measurements
- **GIVEN** najwyższy pomiar w zakresie wynosi `1`, a najwyższy próg alarmowy `3`
- **WHEN** wykres jest rysowany
- **THEN** oś Y sięga co najmniej `3`
- **AND** linia progu alarmowego jest w całości widoczna

#### Scenario: Thresholds do not affect trends
- **GIVEN** ul ma dwa pomiary i widoczne progi
- **WHEN** aplikacja liczy trend i czas podwojenia
- **THEN** wynik zależy wyłącznie od pomiarów ula
- **AND** tabela danych i legenda uli nie zawierają wierszy progów
- **AND** licznik pominiętych pomiarów nie zmienia się

### Requirement: Threshold legend and description
Legenda wykresu SHALL wyjaśniać progi: SHALL zawierać próbki linii „Bezpieczny próg porażenia” i „Próg alarmowy” oraz próbki kolorów stref „Strefa bezpieczna”, „Strefa ostrzegawcza” i „Strefa ryzyka”. Opis wykresu SHALL informować, że progi pochodzą z Ustawień i są wspólne dla wszystkich pasieczysk. Wpisy SHALL być widoczne tylko, gdy wykres ma dane.

#### Scenario: Threshold entries in the legend
- **GIVEN** wykres rysuje progi dla metody pasieki
- **WHEN** użytkownik otworzy podwidok monitorowania
- **THEN** legenda linii zawiera zieloną próbkę „Bezpieczny próg porażenia” i czerwoną próbkę „Próg alarmowy”
- **AND** legenda zawiera jasnozieloną, żółtą i czerwoną próbkę stref z podpisami „Strefa bezpieczna”, „Strefa ostrzegawcza” i „Strefa ryzyka”
- **AND** opis wykresu mówi, że progi są wspólne dla wszystkich pasieczysk i zmieniane w Ustawieniach

#### Scenario: Threshold entries hidden in the empty state
- **GIVEN** żaden ul nie ma pomiarów w bieżącej metodzie
- **WHEN** użytkownik otworzy podwidok monitorowania
- **THEN** widzi stan pusty
- **AND** legenda oraz wpisy progów nie są wyświetlane

#### Scenario: Legend follows the apiary method
- **WHEN** pasieka używa metody `na100pszczol`
- **THEN** legenda opisuje progi w jednostce `%`
- **AND** po zmianie metody na `osyp` jednostka w opisie zmienia się na „szt./dzień”

### Requirement: Threshold visibility in light and dark mode
Linie progowe i strefy tła SHALL być czytelne w trybie jasnym i ciemnym, SHALL mieć `aria-hidden` (są dekoracją) albo równoważny opis w tekście wykresu, a ich etykiety SHALL być przetłumaczone na polski i angielski.

#### Scenario: Dark mode contrast
- **GIVEN** włączony jest tryb ciemny
- **WHEN** wykres rysuje progi i strefy
- **THEN** linie i strefy mają czytelny kontrast względem tła i siatki
- **AND** tekst legendy i opisu jest czytelny

#### Scenario: English interface
- **GIVEN** aktywny jest język angielski
- **WHEN** użytkownik otworzy wykres monitorowania
- **THEN** podpisy progów i opis wykresu są po angielsku

### Requirement: Chart method preview selector
Wykres SHALL udostępniać selektor podglądu (pod legendą linii, nad selektorem uli) z opcjami „Naturalny osyp”, „Test pudrowy” i „Obie metody”, przełączający tylko podgląd, bez zmiany metody pasieki. Bez ręcznego wyboru działa widok automatyczny: obie metody, gdy są pomiary obu, inaczej jedyna obecna metoda, inaczej metoda pasieki. W widoku jednej metody druga zwiększa licznik pominiętych; w widoku obu punkty to kółka/kwadraty, trendy per ul i metoda, progi ukryte.

#### Scenario: Switch the preview method
- **GIVEN** pasieka używa metody `osyp`, a ul ma pomiary obu metod
- **WHEN** użytkownik kliknie opcję „Test pudrowy” w selektorze podglądu
- **THEN** wykres pokazuje wyłącznie pomiary testu pudrowego, oś Y w jednostce `%`, oraz progi `na100pszczol`
- **AND** pomiary `osyp` nie są rysowane, a licznik pominiętych pomiarów je uwzględnia

#### Scenario: Both methods by default
- **GIVEN** pasieka ma pomiary zapisane obiema metodami, w tym starsze pomiary `osyp`, i użytkownik nie wybrał ręcznie metody w selektorze
- **WHEN** użytkownik otworzy podwidok monitorowania
- **THEN** aktywna jest opcja „Obie metody”
- **AND** wykres rysuje pomiary obu metod naraz (kółka osyp i kwadraty testu pudrowego), bez linii ani stref progów
- **AND** dla ula z co najmniej dwoma dodatnimi pomiarami każdej metody rysowane są dwie osobne linie trendu, po jednej dla każdej metody

#### Scenario: Apiary method unchanged
- **WHEN** użytkownik przełączy podgląd metody na wykresie
- **THEN** zapisana metoda monitorowania pasieki pozostaje bez zmian
- **AND** formularz pomiaru w karcie ula nadal używa metody pasieki

#### Scenario: Preview resets on re-entry
- **GIVEN** użytkownik przełączył podgląd na drugą metodę
- **WHEN** wyjdzie z podwidoku monitorowania i wejdzie do niego ponownie
- **THEN** wraca widok automatyczny (obie metody przy pomiarach obu metod, inaczej jedyna obecna metoda albo metoda pasieki)
- **AND** zapisana metoda pasieki pozostaje bez zmian


## Grill me — przegląd 2026-12-14: widok obu metod na wykresie warrozy

- **Decyzja użytkownika (zgłoszenie błędu):** dodanie danych jedną metodą monitorowania nie powinno powodować pomijania drugiego rodzaju pomiarów; starsze pomiary mają nadal działać, a nie znikać po dodaniu nowszych danych drugą metodą. Interpretacja: dotyczy wykresu w podwidoku „Monitorowanie warrozy” (`Views/PasieczyskoTowarowe.elm`, `Varroa/Chart.elm`), gdzie dotąd rysowano wyłącznie jedną metodę (bieżącą pasieki albo ręcznie wybraną w selektorze), a pomiary drugiej metody trafiały do licznika pominiętych.
- **Zachowanie/UX:** selektor podglądu dostaje trzecią opcję „Obie metody”; bez ręcznego wyboru aktywny jest widok automatyczny (obie metody naraz, gdy pasieka ma dane obu rodzajów; inaczej jedyna obecna metoda; bez danych — metoda pasieki). Dzięki temu zmiana metody pasieki w karcie ula nie ukrywa starszych pomiarów. Ręczny wybór jednej metody zachowuje dotychczasowe zachowanie (tylko ta metoda, jej jednostka i progi, licznik pominiętych dla drugiej).
- **Jednostki i progi:** w widoku obu metod oś Y pokazuje obie jednostki („szt./dzień · %”), tabela danych podaje jednostkę per punkt, a linie i strefy progów nie są rysowane, bo progi obu metod mają różne jednostki (rekomendacja zastępcza agenta: nie mieszać progów; do weryfikacji przez użytkownika przy odbiorze). W widoku jednej metody progi wybranej metody działają jak dotąd.
- **Model danych/Firestore/uprawnienia:** bez zmian — pomiary nadal są notatkami `[BeeLog warroza v1]` z `[METODA]` (format niezmieniony), metoda jest nadal per pasieka dla formularzy dodawania; brak nowej kolekcji, indeksów i reguł. Skuteczność leczenia nadal liczona wyłącznie z par tej samej metody.
- **Przypadki brzegowe:** pasieka tylko z pomiarami poprzedniej metody pokazuje tę metodę zamiast pustego wykresu; pomiary bez metody (`""`) traktowane jak `osyp` jak dotąd; zakres dat nadal filtruje po staremu poza trybem metody.
- **Offline/PWA/mobile/dark:** brak zmian poza dodatkowym przyciskiem selektora i kształtami punktów (kółko = osyp, kwadrat = test pudrowy, z wpisami w legendzie); te same style jasny/ciemny.
- **Testy/akceptacja:** testy Elm (`VarroaTest`: wybór „wszystkie”, punkty i trendy obu metod bez progów w trybie obu metod) i E2E (`varroa.spec.js`: domyślny widok obu metod, ręczne przełączanie osyp/pudrowy/ obie, licznik pominiętych tylko w widoku jednej metody); `make elm_test`, `make e2e_test`, `make test_openspec`.
- **Otwarte pytania:** brak blokujących. Ryzyko: użytkownik może chcieć widzieć progi także w widoku obu metod — świadomie pominięte z powodu różnych jednostek; selektor pozwala wrócić do widoku jednej metody z progami.
