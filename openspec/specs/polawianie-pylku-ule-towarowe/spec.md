# polawianie-pylku-ule-towarowe Specification

## Purpose
Wprowadza pełną obsługę poławiania pyłku w ulach towarowych: szybką akcję „Pobrano pyłek”, predefiniowany tag notatek `pylek`, formularz pobrania pyłku i listę historii w zakładce „Poławianie pyłku” karty ula, konfigurację interwałów opróżniania poławiacza dennicowego i powałkowego w ustawieniach pasieki towarowej, alert `(!)` o konieczności opróżnienia poławiacza oraz podwidok pasieki z wykresem zbiorów pyłku (g) w kolejnych datach.

## Requirements

### Requirement: Szybka akcja „Pobrano pyłek”
Sekcja „Szybka notatka” w karcie ula towarowego SHALL zawierać przycisk akcji **„Pobrano pyłek”** (EN: **„Pollen collected”**), widoczny wyłącznie wtedy, gdy ul ma ustawiony poławiacz pyłku inny niż „brak” (`pollenTrap /= "brak"`). Kliknięcie przycisku SHALL natychmiast tworzyć notatkę pobrania pyłku z dzisiejszą datą (`currentDate`) i domyślną ilością `100 g`, bez otwierania popupu.

#### Scenario: Przycisk widoczny tylko przy założonym poławiaczu
- **WHEN** użytkownik otworzy kartę ula towarowego z `pollenTrap = "brak"`
- **THEN** w sekcji „Szybka notatka” nie ma przycisku „Pobrano pyłek”
- **WHEN** użytkownik ustawi poławiacz „dennicowy” lub „powałkowy”
- **THEN** przycisk „Pobrano pyłek” staje się widoczny w sekcji „Szybka notatka”

#### Scenario: Zapis szybkiej akcji pobrania pyłku
- **WHEN** użytkownik kliknie przycisk „Pobrano pyłek” w sekcji „Szybka notatka”
- **THEN** nie otwiera się popup
- **AND** w `hives/{hiveId}/notes` powstaje jedna notatka ze znacznikiem `[BeeLog pylek v1]`, dzisiejszą datą, ilością `100 g`, polem pomocniczym `pollenCollection == true` oraz tagiem `pylek`

### Requirement: Tag notatek na poławianie pyłku
System SHALL udostępniać 7. predefiniowany tag notatek o kluczu `pylek`, etykietach **PL: „Pyłek” / EN: „Pollen”** i kolorze **fioletowym** (czytelnym w motywie jasnym i ciemnym), zwiększając maksymalną liczbę tagów na notatce do 7. Tag SHALL być dostępny w selektorze tagów na karcie notatki oraz w filtrze listy notatek.

#### Scenario: Dodanie i filtrowanie taga pyłkowego
- **WHEN** użytkownik doda tag „Pyłek” do notatki i wybierze go w filtrze tagów
- **THEN** notatka wyświetla fioletowy chip „Pyłek”
- **AND** lista notatek pokazuje wyłącznie pasujące notatki

#### Scenario: Tłumaczenie taga na angielski
- **WHEN** użytkownik zmieni język interfejsu na angielski
- **THEN** etykieta taga `pylek` zmienia się na „Pollen”

### Requirement: Formularz w zakładce „Poławianie pyłku” i historia pobrań
Gdy `pollenTrap /= "brak"`, zakładka „Poławianie pyłku” SHALL zastępować placeholder formularzem (data pobrania `YYYY-MM-DD` nie późniejsza niż dziś oraz szacowana ilość w gramach `>= 0` z separatorem `.` lub `,`) i odfiltrowaną listą notatek poławiania pyłku (`pollenCollection == true` lub `[BeeLog pylek v1]`) ze stanami ładowania, błędu i pustym.

#### Scenario: Zapis pobrania pyłku z formularza
- **WHEN** użytkownik otworzy zakładkę „Poławianie pyłku”, poda poprawną datę pobrania i szacowaną ilość w gramach (np. `250`), a następnie zapisze formularz
- **THEN** powstaje notatka ze znacznikiem `[BeeLog pylek v1]`, podaną datą, ilością `250 g`, polem `pollenCollection == true` oraz tagiem `pylek`
- **AND** nowa notatka pojawia się od razu na liście w zakładce „Poławianie pyłku” oraz w głównej liście „Notatki”

#### Scenario: Walidacja daty z przyszłości i ujemnej ilości
- **WHEN** użytkownik poda datę późniejszą niż dzisiejsza albo ujemną lub nieliczbową ilość pyłku i spróbuje zapisać formularz
- **THEN** formularz wyświetla komunikat błędu przy odpowiednim polu
- **AND** żadna notatka nie zostaje utworzona

### Requirement: Konfiguracja interwałów opróżniania poławiacza w pasiece towarowej
Edycja pasieki towarowej (`apiaryType /= "trutowisko"`) SHALL zawierać dwa pola konfiguracyjne:
- co ile dni opróżniać poławiacz dennicowy (liczba całkowita `>= 1`, domyślnie `2`),
- co ile dni opróżniać poławiacz powałkowy (liczba całkowita `>= 1`, domyślnie `7`).
Brakujące pola w istniejących dokumentach pasieczysk SHALL dekodować się do wartości domyślnych bez migracji danych. Pasieki weselne (`trutowisko`) SHALL NOT pokazywać tych pól.

#### Scenario: Domyślne wartości interwałów opróżniania
- **WHEN** użytkownik otworzy ustawienia pasieki towarowej bez zapisanych interwałów poławiacza
- **THEN** dla poławiacza dennicowego wyświetlana jest wartość `2`, a dla powałkowego `7`

#### Scenario: Zapis zmienionych interwałów i walidacja
- **WHEN** użytkownik zmieni interwał poławiacza dennicowego na `3` i zapisze ustawienia pasieki
- **THEN** nowa wartość `3` jest zapisywana i używana do wyliczania alertów dla uli tej pasieki
- **WHEN** użytkownik wpisze wartość mniejszą niż `1`
- **THEN** formularz blokuje zapis i wyświetla błąd walidacji

### Requirement: Alert `(!)` o konieczności opróżnienia poławiacza
Ustawienie poławiacza (`/= "brak"`) SHALL zapisywać na ulu `pollenTrapSince` (`YYYY-MM-DD`). Gdy ul ma założony poławiacz i od ostatniego pobrania pyłku (lub od `pollenTrapSince` przy braku pobrań; dla starszych uli bez obu dat — od pierwszego pobrania lub ponownego wyboru typu) minęło `>= X` dni (dennicowy) lub `>= Y` dni (powałkowy), karta ula w pasiece towarowej oraz widok „Do zrobienia” SHALL wyświetlać alert `(!)` o konieczności opróżnienia poławiacza.

#### Scenario: Alert po przekroczeniu interwału dla poławiacza dennicowego
- **GIVEN** pasieka ma interwał `2` dni dla poławiacza dennicowego, a ul ma założony poławiacz dennicowy i ostatnie pobranie 2 dni temu
- **WHEN** użytkownik otworzy listę uli pasieki towarowej lub widok „Do zrobienia”
- **THEN** przy tym ulu widoczny jest alert `(!)` o konieczności opróżnienia poławiacza

#### Scenario: Pobranie pyłku z szybkiej akcji lub formularza kasuje alert
- **GIVEN** ul ma aktywny alert opróżnienia poławiacza
- **WHEN** użytkownik kliknie szybką akcję „Pobrano pyłek” albo zapisze formularz w zakładce „Poławianie pyłku” z dzisiejszą datą
- **THEN** alert `(!)` znika dla tego ula

#### Scenario: Poławiacz powałkowy używa interwału Y
- **GIVEN** pasieka ma interwał `7` dni dla poławiacza powałkowego, a ul ma poławiacz powałkowy i ostatnie pobranie 5 dni temu
- **WHEN** użytkownik otworzy listę uli pasieki
- **THEN** alert opróżnienia poławiacza nie jest wyświetlany

### Requirement: Podwidok „Poławianie pyłku” z wykresem zbiorów w pasiece towarowej
Widok pasieki towarowej SHALL zawsze udostępniać zakładkę „Poławianie pyłku” obok „Monitorowanie warrozy” (ukrytą w trutowiskach). Podwidok SHALL wyświetlać wykres ilości pobranego pyłku (`g`) w kolejnych datach, pola zakresu dat Od/Do z przyciskiem „Wyczyść”, przycisk „Cały sezon” ustawiający zakres `YYYY-03-01` – `YYYY-09-30` oraz selektor `<select>` („Wszystkie ule” albo konkretny ul).

#### Scenario: Cały sezon ustawia zakres 1 marca – 30 września
- **WHEN** użytkownik w podwidoku „Poławianie pyłku” kliknie przycisk „Cały sezon”
- **THEN** filtr dat ustawia się od `YYYY-03-01` do `YYYY-09-30` bieżącego roku
- **AND** wykres filtruje punkty do tego zakresu

#### Scenario: Filtrowanie wykresu per ul i wszystkie ule
- **GIVEN** dwa ule w pasiece mają zapisane pobrania pyłku
- **WHEN** użytkownik wybierze w selektorze jeden z uli
- **THEN** wykres pokazuje wyłącznie serię wybranego ula
- **WHEN** użytkownik wybierze „Wszystkie ule”
- **THEN** wykres pokazuje serie wszystkich uli z danymi

### Requirement: Sekcja zbiorczego poławiacza w ustawieniach pasieki towarowej
Modal edycji pasieki towarowej (`apiaryType /= "trutowisko"`) SHALL zawierać selektor **„Poławiacz pyłku dla całej pasieki”** (`data-testid="apiary-bulk-pollen-trap-select"`) i przycisk **„Zastosuj do wszystkich uli”** (`data-testid="apiary-bulk-pollen-trap-apply"`). Sekcja SHALL NOT występować w modalu tworzenia pasieki ani w trutowisku. Przycisk SHALL być nieaktywny przy pustym wyborze lub `hiveCount = 0`.

#### Scenario: Otwarcie ustawień pasieki towarowej
- **WHEN** użytkownik otworzy modal edycji pasieki towarowej z co najmniej jednym ulem
- **THEN** widoczna jest sekcja „Poławiacz pyłku dla całej pasieki” z pustym wyborem „Wybierz…”
- **AND** przycisk „Zastosuj do wszystkich uli” jest nieaktywny do czasu wybrania typu

#### Scenario: Wybór typu aktywuje przycisk
- **WHEN** użytkownik wybierze „Dennicowy” albo „Powałkowy” w selektorze zbiorczym
- **THEN** przycisk „Zastosuj do wszystkich uli” staje się aktywny

#### Scenario: Pusta pasieka blokuje operację
- **WHEN** użytkownik otworzy ustawienia pasieki towarowej bez uli (`hiveCount = 0`)
- **THEN** przycisk „Zastosuj do wszystkich uli” jest nieaktywny
- **AND** wyświetlany jest komunikat, że pasieka nie ma jeszcze uli

#### Scenario: Brak sekcji zbiorczej przy tworzeniu pasieki i w trutowisku
- **WHEN** użytkownik tworzy nową pasiekę albo otwiera ustawienia pasieki typu `trutowisko`
- **THEN** selektor zbiorczego poławiacza i przycisk „Zastosuj do wszystkich uli” nie są wyświetlane

### Requirement: Potwierdzenie zbiorczego zastosowania z liczbą uli
Kliknięcie „Zastosuj do wszystkich uli” SHALL otwierać dialog potwierdzenia (`role="dialog"`, `data-testid="apiary-bulk-pollen-trap-confirm-dialog"`) z nazwą pasieki, wybranym poławiaczem i liczbą uli z `hiveCount`. Dialog SHALL mieć przycisk „Anuluj” i przycisk potwierdzający („Zastosuj”, a dla „Brak” — „Wyłącz poławiacz”). Anulowanie i Escape SHALL NOT zapisywać zmian i SHALL przywracać fokus do przycisku otwierającego.

#### Scenario: Dialog pokazuje typ i liczbę uli
- **GIVEN** pasieka towarowa ma 12 uli, a użytkownik wybrał poławiacz „Dennicowy”
- **WHEN** użytkownik kliknie „Zastosuj do wszystkich uli”
- **THEN** dialog potwierdzenia pokazuje nazwę pasieki, poławiacz „Dennicowy” i liczbę `12` uli
- **AND** nie następuje jeszcze żaden zapis

#### Scenario: Anulowanie nie zmienia danych
- **WHEN** użytkownik otworzy dialog potwierdzenia i kliknie „Anuluj” albo naciśnie Escape
- **THEN** dialog zamyka się bez zapisu
- **AND** poławiacze uli i `pollenTrappingEnabled` pasieki pozostają bez zmian

#### Scenario: Etykieta wyłączenia dla opcji „Brak”
- **WHEN** użytkownik wybierze „Brak (wyłącz na całej pasiece)” i otworzy dialog potwierdzenia
- **THEN** przycisk potwierdzający ma etykietę „Wyłącz poławiacz”
- **AND** treść dialogu informuje, że poławiacz zostanie usunięty ze wszystkich uli pasieki

### Requirement: Zastosowanie typu poławiacza do wszystkich uli pasieki
Po potwierdzeniu typu `powałkowy` albo `dennicowy` system SHALL ustawić `pollenTrap` na ten typ we wszystkich ulach pasieki (także poza wczytaną stroną paginacji). Ulom bez poławiacza lub z innym typem SHALL ustawić `pollenTrapSince` na bieżącą datę i wyczyścić `lastPollenCollectionDate`; ulom z tym samym typem SHALL zachować oba pola. Operacja SHALL ustawić `pollenTrappingEnabled = true`, nie ruszając notatek ani pozostałych pól uli.

#### Scenario: Zastosowanie poławiacza dennicowego do całej pasieki
- **GIVEN** pasieka ma trzy ule: jeden bez poławiacza, jeden z poławiaczem powałkowym i jeden z poławiaczem dennicowym
- **WHEN** użytkownik zastosuje poławiacz „Dennicowy” do wszystkich uli i potwierdzi
- **THEN** wszystkie trzy ule mają `pollenTrap = "dennicowy"`
- **AND** ul bez poławiacza i ul powałkowy mają `pollenTrapSince` ustawione na bieżącą datę oraz puste `lastPollenCollectionDate`
- **AND** ul dennicowy zachowuje dotychczasowe `pollenTrapSince` i `lastPollenCollectionDate`
- **AND** dokument pasieki ma `pollenTrappingEnabled = true`

#### Scenario: Ule spoza wczytanej strony paginacji też są aktualizowane
- **GIVEN** pasieka ma więcej uli, niż mieści się na aktualnie wczytanej stronie listy
- **WHEN** użytkownik zastosuje typ poławiacza do wszystkich uli i potwierdzi
- **THEN** zapis obejmuje wszystkie ule pasieki, również te jeszcze niewyświetlone
- **AND** po ponownym wczytaniu listy wszystkie ule mają wybrany typ poławiacza

#### Scenario: Notatki i historia pobrań pozostają bez zmian
- **GIVEN** ule pasieki mają zapisane notatki pobrań pyłku
- **WHEN** użytkownik zastosuje nowy typ poławiacza do wszystkich uli
- **THEN** notatki pobrań, ich tag `pylek` i historia zbiorów pozostają nienaruszone
- **AND** zmieniają się wyłącznie pola poławiacza wymienione w wymaganiu

### Requirement: Wyłączenie poławiacza na całej pasiece
Po potwierdzeniu opcji „Brak” system SHALL ustawić `pollenTrap = "brak"`, `pollenTrapSince = ""` i `lastPollenCollectionDate = ""` we wszystkich ulach pasieki oraz `pollenTrappingEnabled = false` na dokumencie pasieki. Notatki pobrań, tag `pylek`, interwały opróżniania i pozostałe dane SHALL pozostać bez zmian. Po wyłączeniu powierzchnie poławiania SHALL być ukryte zgodnie z `wlaczanie-polawiania-pylku-pasieki-towarowej`, a alerty `(!)` i wpisy To-Do poławiacza SHALL przestać być wyświetlane.

#### Scenario: Wyłączenie poławiacza we wszystkich ulach
- **GIVEN** pasieka ma włączone poławianie, a jej ule mają poławiacze dennicowe i powałkowe
- **WHEN** użytkownik wybierze „Brak”, potwierdzi „Wyłącz poławiacz” i operacja się powiedzie
- **THEN** wszystkie ule mają `pollenTrap = "brak"`, puste `pollenTrapSince` i puste `lastPollenCollectionDate`
- **AND** dokument pasieki ma `pollenTrappingEnabled = false`
- **AND** w widoku pasieki, karcie ula i „Do zrobienia” nie ma powierzchni ani alertów poławiacza

#### Scenario: Wyłączenie nie kasuje historii
- **GIVEN** pasieka ma zapisane notatki pobrań pyłku i interwały `3`/`5` dni
- **WHEN** użytkownik wyłączy poławiacz na całej pasiece
- **THEN** notatki pobrań, tag `pylek` i interwały `3`/`5` pozostają zapisane
- **AND** po ponownym włączeniu poławiania historia jest dostępna w zakładce „Poławianie pyłku” i na wykresie

### Requirement: Natychmiastowa spójność interfejsu po zbiorczym zastosowaniu
Po udanym zastosowaniu interfejs SHALL odzwierciedlić nowy stan bez przeładowania: checkbox „Włącz poławianie pyłku” w otwartym modalu SHALL przyjąć `true` dla typu i `false` dla „Brak”, karty uli SHALL pokazać nowy poławiacz, a alerty `(!)` i widok „Do zrobienia” SHALL się przeliczyć. Operacja SHALL dotyczyć wyłącznie uli wybranej pasieki; ponowne otwarcie modala SHALL pokazać stan zapisany w Firestore.

#### Scenario: Modal i lista uli aktualizują się od razu
- **WHEN** użytkownik zastosuje poławiacz „Powałkowy” do wszystkich uli i potwierdzi
- **THEN** checkbox „Włącz poławianie pyłku” w otwartym modalu jest zaznaczony
- **AND** karty uli pokazują poławiacz powałkowy bez odświeżania strony
- **AND** widok „Do zrobienia” przelicza reguły poławiacza dla tej pasieki

#### Scenario: Późniejszy zapis modala nie cofa bramki
- **GIVEN** użytkownik zastosował typ poławiacza do wszystkich uli w otwartym modalu edycji
- **WHEN** użytkownik zamknie modal przyciskiem „Zapisz” bez zmiany checkboxa
- **THEN** dokument pasieki nadal ma `pollenTrappingEnabled = true`
- **AND** ustawienia poławiaczy uli pozostają zapisane

#### Scenario: Operacja nie dotyka innych pasiek
- **GIVEN** użytkownik ma dwie pasieki towarowe z ulami
- **WHEN** zastosuje poławiacz do wszystkich uli jednej pasieki
- **THEN** ule drugiej pasieki i jej `pollenTrappingEnabled` pozostają bez zmian

### Requirement: Obsługa błędu zapisu zbiorczego
Jeżeli zbiorczy zapis do Firestore nie powiedzie się, aplikacja SHALL wyświetlić komunikat błędu przez dotychczasowy kanał błędów operacji i SHALL NOT potwierdzać sukcesu. Po ponownym wczytaniu danych obowiązuje stan zapisany w Firestore; częściowy zapis SHALL być raportowany jako błąd, a użytkownik SHALL móc ponowić operację.

#### Scenario: Błąd zapisu pokazuje komunikat
- **GIVEN** zapis do Firestore kończy się błędem
- **WHEN** użytkownik potwierdzi zbiorcze zastosowanie poławiacza
- **THEN** wyświetlany jest komunikat błędu
- **AND** aplikacja nie informuje o sukcesie operacji
- **AND** użytkownik może ponowić operację po usunięciu przyczyny błędu

### Requirement: Dostępność, języki i tryb ciemny
Wszystkie nowe etykiety, opcje selektora, przyciski, komunikaty, dialogi, alerty, formularze, nagłówki i osie wykresu SHALL być przetłumaczone na język polski i angielski, SHALL wspierać tryb jasny i ciemny (`dark:`) oraz nawigację z klawiatury z czytelnym fokusem i obszarem aktywacji co najmniej 44 px.

#### Scenario: Przełączanie języka i trybu ciemny
- **WHEN** użytkownik przełączy język na angielski i włączy tryb ciemny
- **THEN** wszystkie nowe teksty zakładki, formularza, alertów i wykresu są po angielsku i pozostają czytelne w trybie ciemnym

#### Scenario: Przełączanie języka i trybu ciemny dla sekcji zbiorczego poławiacza
- **WHEN** użytkownik przełączy język na angielski i włączy tryb ciemny
- **THEN** etykiety selektora, przycisków i dialogu są angielskie i czytelne w trybie ciemnym

#### Scenario: Obsługa klawiatury i Escape
- **WHEN** użytkownik porusza się klawiaturą po sekcji zbiorczego poławiacza i dialogu potwierdzenia
- **THEN** wszystkie kontrolki są osiągalne, fokus jest widoczny, a Escape zamyka dialog bez zapisu i przywraca fokus do przycisku „Zastosuj do wszystkich uli”

### Requirement: Dostępność dialogu potwierdzenia i wąskich ekranów
Dialog potwierdzenia SHALL mieć `role="dialog"`, tytuł, początkowe skupienie, zamykanie Escape i powrót fokusu do przycisku otwierającego. Na wąskim ekranie sekcja zbiorczego poławiacza i dialog SHALL pozostawać w całości widoczne i przewijalne.

#### Scenario: Dialog ma poprawną strukturę i fokus
- **WHEN** użytkownik otworzy dialog potwierdzenia
- **THEN** dialog ma `role="dialog"`, tytuł i początkowe skupienie
- **AND** Escape zamyka dialog bez zapisu i przywraca fokus do przycisku „Zastosuj do wszystkich uli”

#### Scenario: Sekcja i dialog są przewijalne na wąskim ekranie
- **WHEN** użytkownik otworzy sekcję zbiorczego poławiacza lub dialog na wąskim ekranie
- **THEN** treść pozostaje w całości widoczna i przewijalna
