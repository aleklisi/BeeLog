# varroa-monitoring

## MODIFIED Requirements

### Requirement: Per-hive monitoring opt-in
Każdy ul towarowy SHALL mieć flagę `varroaMonitoringEnabled`, domyślnie `false`. Checkbox „Monitorowanie warrozy” SHALL być widoczny w zakładce „Ustawienia” szczegółów ula — w grupie przełączników funkcji na górze — tylko przy włączonym globalnym monitorowaniu i SHALL zapisywać zmianę natychmiast. Flaga decyduje o zakładce pomiaru w karcie ula; wyłączenie flagi SHALL NOT usuwać notatek pomiarowych ani ukrywać dotychczasowych pomiarów na wykresie pasieki.

#### Scenario: Default off for a new and existing hive
- **WHEN** użytkownik otworzy ustawienia ula towarowego, który nie ma zapisanej flagi
- **THEN** checkbox „Monitorowanie warrozy” jest odznaczony
- **AND** zakładka „Monitorowanie warrozy” nie jest widoczna na pasku karty tego ula

#### Scenario: Enable monitoring for one hive
- **GIVEN** globalne monitorowanie warrozy jest włączone
- **WHEN** użytkownik zaznaczy „Monitorowanie warrozy” w ustawieniach ula
- **THEN** flaga ula zostaje zapisana jako włączona
- **AND** w karcie ula pojawia się zakładka „Monitorowanie warrozy” z formularzem nowego pomiaru dla tego ula

#### Scenario: Disable monitoring without deleting notes
- **GIVEN** ul ma włączone monitorowanie i zapisane notatki pomiarowe
- **WHEN** użytkownik odznaczy „Monitorowanie warrozy”
- **THEN** zakładka pomiaru znika z karty ula
- **AND** jego notatki pozostają w widoku notatek ula
- **AND** jego dotychczasowe pomiary nadal są rysowane na wykresie pasieki

#### Scenario: Global setting hides the checkbox
- **GIVEN** globalne monitorowanie warrozy jest wyłączone
- **WHEN** użytkownik otworzy zakładkę „Ustawienia” ula towarowego
- **THEN** checkbox „Monitorowanie warrozy” nie jest widoczny

### Requirement: One measurement method per commercial apiary
Pasieka towarowa SHALL przechowywać metodę pomiaru warrozy wspólną dla wszystkich jej uli. Dozwolone metody to `osyp` („Naturalny osyp”, jednostka „szt./dzień”) oraz `na100pszczol` („Test pudrowy”, jednostka „%”). Domyślna metoda SHALL być `osyp`. Metoda SHALL być edytowalna w oknie edycji pasieki oraz w zakładce „Monitorowanie warrozy” karty ula, przy czym wybór w karcie ula SHALL zapisywać tę samą metodę pasieki natychmiast.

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
- **GIVEN** pasieka używa metody `osyp`, a użytkownik otworzył zakładkę „Monitorowanie warrozy” w karcie ula z włączonym monitorowaniem
- **WHEN** użytkownik wybiera w selektorze „Metoda oceny porażenia warrozą rodziny” opcję „Test pudrowy”
- **THEN** zapisana metoda pasieki zmienia się na `na100pszczol` bez potrzeby otwierania edycji pasieki
- **AND** formularz pomiaru tego ula od razu pokazuje pola testu pudrowego
- **AND** przy selektorze widnieje informacja, że metoda jest wspólna dla wszystkich uli pasieki

### Requirement: Measurement notes are the only data source
Pomiar warrozy SHALL być zapisywany wyłącznie jako notatka w istniejącej podkolekcji `hives/{hiveId}/notes`. Akcja „Dodaj pomiar warrozy” SHALL tworzyć notatkę o stałym formacie z markerem `[BeeLog warroza v1]`, metodą, surowymi danymi metody i obliczonym `[WYNIK]`. Notatka SHALL być widoczna i edytowalna w zwykłej liście notatek ula. Aplikacja SHALL NOT tworzyć nowej kolekcji ani dokumentu pomiaru.

#### Scenario: Save a measurement from the hive card
- **GIVEN** pasieka ma włączone monitorowanie, a ul w jej karcie ma włączoną flagę monitorowania
- **WHEN** użytkownik wybierze zakładkę „Monitorowanie warrozy” w karcie tego ula, wypełni pola wymagane przez metodę i zapisze pomiar
- **THEN** zakładka nie zawiera wyboru ula, ponieważ pomiar zawsze dotyczy otwartego ula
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
- **AND** widok informuje, że nowy pomiar dodaje się w karcie ula, w zakładce „Monitorowanie warrozy”

#### Scenario: Fall back when the condition stops being met
- **GIVEN** użytkownik jest w podwidoku „Monitorowanie warrozy”
- **WHEN** wyłączy globalne ustawienie monitorowania
- **THEN** widok wraca do podwidoku „Ule”
- **AND** zakładka monitorowania znika

#### Scenario: Mating apiary has no varroa subview
- **WHEN** użytkownik otworzy widok pasieki weselnej
- **THEN** nie widzi przełącznika „Monitorowanie warrozy”
