# polawianie-pylku-ule-towarowe Specification

## Purpose
Wprowadza pełną obsługę poławiania pyłku w ulach towarowych: szybką akcję „Pobrano pyłek”, predefiniowany tag notatek `pylek`, formularz pobrania pyłku i listę historii w zakładce „Poławianie pyłku” karty ula, konfigurację interwałów opróżniania poławiacza dennicowego i powałkowego w ustawieniach pasieki towarowej, alert `(!)` o konieczności opróżnienia poławiacza oraz podwidok pasieki z wykresem zbiorów pyłku (g) w kolejnych datach.

## ADDED Requirements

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

### Requirement: Dostępność, języki i tryb ciemny
Wszystkie nowe etykiety, przyciski, alerty, formularze, nagłówki i osie wykresu SHALL być przetłumaczone na język polski i angielski, SHALL wspierać tryb jasny i ciemny (`dark:`) oraz nawigację z klawiatury z czytelnym fokusem i obszarem aktywacji co najmniej 44 px.

#### Scenario: Przełączanie języka i trybu ciemnego
- **WHEN** użytkownik przełączy język na angielski i włączy tryb ciemny
- **THEN** wszystkie nowe teksty zakładki, formularza, alertów i wykresu są po angielsku i pozostają czytelne w trybie ciemnym
