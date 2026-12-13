# todo-view-issues-navigation Specification

## Purpose
Automatycznie generowana lista działań i problemów (`TodoView`) dla uli towarowych, ulików weselnych i serii hodowlanych wraz z licznikiem pilnych zadań w menu głównym oraz nawigacją do docelowych widoków i powrotem do To-Do.

## Requirements

### Requirement: Automatycznie generowana lista To-Do
Aplikacja SHALL udostępniać widok `TodoView` z listą pozycji wyliczanych automatycznie na podstawie istniejących danych uli towarowych, ulików weselnych i serii hodowlanych. W wersji 1 użytkownik SHALL NOT dodawać, edytować, odhaczać ani odraczać pozycji ręcznie.

#### Scenario: Otwarcie widoku To-Do
- **WHEN** zalogowany użytkownik wybierze „To-Do” w menu głównym
- **THEN** aplikacja otwiera `TodoView` i wylicza pozycje z aktualnie wczytanych danych
- **AND** każda pozycja ma tytuł, opis, wagę, termin (jeżeli istnieje) i etykietę akcji

#### Scenario: Pozycja znika po rozwiązaniu problemu
- **WHEN** użytkownik usunie przyczynę problemu (np. przypisze matkę do korpusu) i wróci do `TodoView`
- **THEN** odpowiadająca pozycja nie jest już wyświetlana
- **AND** nie jest przechowywana jako ręcznie zamknięte zadanie

#### Scenario: Brak ręcznego dodawania
- **WHEN** użytkownik przegląda `TodoView`
- **THEN** nie widzi akcji dodawania, edycji, odhaczania ani odraczania pozycji

### Requirement: Model pozycji i stabilny identyfikator
Każda pozycja SHALL mieć stabilny `id` pochodny od źródła problemu, wagę (`krytyczny`, `ostrzeżenie` albo `informacja`), tytuł, opis, cel nawigacji, opcjonalny termin `YYYY-MM-DD` oraz etykietę akcji.

#### Scenario: Stabilny identyfikator pozycji
- **WHEN** ta sama sytuacja problemowa jest wykrywana ponownie po ponownym wejściu do widoku
- **THEN** pozycja ma ten sam `id` co poprzednio
- **AND** `id` nie zależy od tłumaczenia, kolejności listy ani aktualnego języka

#### Scenario: Cel nawigacji pozycji
- **WHEN** pozycja dotyczy ula, ulika, serii albo pasieczyska
- **THEN** jej cel wskazuje odpowiednio `TodoHive`, `TodoUlik`, `TodoBatch` albo `TodoApiary`
- **AND** zawiera identyfikatory potrzebne do otwarcia właściwego widoku

#### Scenario: Termin pozycji
- **WHEN** reguła potrafi wyliczyć termin działania
- **THEN** termin jest lokalnym stringiem `YYYY-MM-DD`
- **AND** pozycje bez terminu mają puste `dueDate` i są sortowane za pozycjami z terminem w obrębie tej samej wagi

### Requirement: Reguły dla uli towarowych
Widok SHALL wykrywać problemy w ulach towarowych: brak matki w żadnym korpusie, zaległą inspekcję ponad 30 dni oraz brak wymaganego typu ramki.

#### Scenario: Ul bez matki w żadnym korpusie
- **WHEN** ul ma niepustą listę korpusów i żaden korpus nie ma `hasQueen`
- **THEN** powstaje pozycja o wadze `krytyczny` z tytułem informującym o braku matki
- **AND** jej celem jest ten ul

#### Scenario: Zaległa inspekcja ponad 30 dni
- **WHEN** najnowszy znacznik notatki ula jest starszy niż 30 dni
- **THEN** powstaje pozycja o wadze `ostrzeżenie` z terminem `lastNoteAt + 30 dni`
- **AND** opis wskazuje, że minęło ponad 30 dni od ostatniej inspekcji

#### Scenario: Ul bez notatek
- **WHEN** ul nie ma żadnej notatki ani innego znacznika ostatniej inspekcji
- **THEN** reguła zaległej inspekcji nie tworzy pozycji
- **AND** pozostałe reguły dla tego ula nadal działają

#### Scenario: Brak typu ramki w ulu korpusowym
- **WHEN** ul korpusowy ma pusty `frameType`
- **THEN** powstaje pozycja o wadze `ostrzeżenie` informująca o braku typu ramki

#### Scenario: Brak typu ramki w ulu leżakowym
- **WHEN** ul leżakowy ma pusty `broodFrameType`
- **THEN** powstaje pozycja o wadze `ostrzeżenie` informująca o braku typu ramki gniazdowej

#### Scenario: Brak typu ramki nadstawkowej w ulu kombinowanym
- **WHEN** ul kombinowany ma `hasSuper` równe prawda i pusty `superFrameType`
- **THEN** powstaje pozycja o wadze `ostrzeżenie` informująca o braku typu ramki nadstawkowej

#### Scenario: Ul kompletny nie generuje pozycji
- **WHEN** ul ma matkę w korpusie, aktualną inspekcję i wymagane typy ramek
- **THEN** nie powstaje żadna pozycja dla tego ula

### Requirement: Pozycje z tagu TODO notatek uli towarowych
Widok SHALL tworzyć pozycję o wadze `informacja` dla każdej notatki ula towarowego oznaczonej tagiem `todo` („Do zrobienia”), korzystając z notatek już dostępnych w `model.notesByHive`.

#### Scenario: Notatka z tagiem TODO
- **WHEN** notatka ula towarowego ma tag `todo` (także alias „Do zrobienia”/„To do”)
- **THEN** powstaje pozycja o wadze `informacja` z tytułem „Do zrobienia: <nazwa ula>” i opisem zawierającym treść notatki
- **AND** identyfikator pozycji jest stabilny i unikalny per notatka (`hive:<id ula>:todo-note-<id notatki>`)
- **AND** celem pozycji jest ten ul, a etykieta akcji otwiera kartę ula

#### Scenario: Usunięcie tagu TODO
- **WHEN** użytkownik usunie tag `todo` z ostatniej tak oznaczonej notatki ula
- **THEN** pozycja znika z listy To-Do po powrocie do widoku

#### Scenario: Notatki niezaładowane
- **WHEN** notatki ula nie są jeszcze w `model.notesByHive`
- **THEN** widok nie tworzy pozycji TODO dla tego ula (zachowanie spójne z pozostałymi regułami opartymi o cache notatek)

### Requirement: Reguły dla ulików weselnych
Widok SHALL wykrywać problemy ulików weselnych: bezmatek bez matecznika ponad 3 dni, przekroczony termin wygryzienia, przekroczony termin unasiennienia, przekroczony deadline 30 dni oraz gotowość matki unasiennionej do przeniesienia. Reguły SHALL korzystać z istniejącej logiki `ulikAttentionReasons` i nie mogą zmieniać jej progów.

#### Scenario: Bezmatek bez matecznika ponad 3 dni
- **WHEN** ulik jest w stanie `bezmatek`, a od ostatniego wpisu historii ze stanem `bezmatek` minęło więcej niż 3 dni
- **THEN** powstaje pozycja o wadze `krytyczny` z opisem bezmatka trwającego ponad 3 dni
- **AND** terminem jest dzień ostatniego wpisu historii powiększony o 3 dni

#### Scenario: Bezmatek bez historii
- **WHEN** ulik jest w stanie `bezmatek`, ale nie ma historii pozwalającej ustalić początku stanu
- **THEN** reguła 3 dni nie tworzy pozycji
- **AND** nie powstaje duplikat pozycji „brak matki”

#### Scenario: Matecznik po terminie wygryzienia
- **WHEN** ulik jest w stanie `z_matecznikiem` i `expectedHatchDate` przypada dzisiaj lub wcześniej
- **THEN** powstaje pozycja o wadze `ostrzeżenie` z terminem `expectedHatchDate`
- **AND** opis zachęca do sprawdzenia, czy matka się wygryzła

#### Scenario: Matka nieunasienniona po terminie unasiennienia
- **WHEN** ulik jest w stanie `matka_wygryziona` i `expectedMatingDate` przypada dzisiaj lub wcześniej
- **THEN** powstaje pozycja o wadze `ostrzeżenie` z terminem `expectedMatingDate`
- **AND** opis wskazuje, że minął oczekiwany termin unasiennienia

#### Scenario: Przekroczony deadline 30 dni od wygryzienia
- **WHEN** ulik jest w stanie `z_matecznikiem` lub `matka_wygryziona` i od `expectedHatchDate` minęło więcej niż 30 dni
- **THEN** powstaje pozycja o wadze `krytyczny` z terminem `expectedHatchDate + 30 dni`
- **AND** opis wskazuje, że matka nadal jest nieunasienniona po deadline

#### Scenario: Matka unasienniona gotowa do przeniesienia
- **WHEN** ulik jest w stanie `matka_czerwi` (UNC) i `expectedMatingDate` przypada dzisiaj lub wcześniej
- **THEN** powstaje pozycja o wadze `informacja` z terminem `expectedMatingDate`
- **AND** etykieta akcji sugeruje przejście do ulika i przeniesienie matki

#### Scenario: Ulik bez problemów nie generuje pozycji
- **WHEN** ulik ma stan i terminy, które nie spełniają żadnej reguły
- **THEN** nie powstaje żadna pozycja dla tego ulika

### Requirement: Reguły dla serii hodowlanych
Widok SHALL wykrywać zaległe lub pilne następne działania serii, przekroczony `deadlineEpoch` oraz aktywne serie z brakującymi zasobami.

#### Scenario: Zaległe następne działanie serii
- **WHEN** aktywna seria ma następne działanie z terminem wcześniejszym niż dzień bieżący
- **THEN** powstaje pozycja o wadze `krytyczny` z opisem działania i terminem
- **AND** termin pochodzi z `QueenRearing.Domain.nextAction`

#### Scenario: Działanie serii w ciągu 24 godzin
- **WHEN** aktywna seria ma następne działanie w ciągu najbliższych 24 godzin
- **THEN** powstaje pozycja o wadze `ostrzeżenie` z opisem działania i terminem

#### Scenario: Przekroczony deadlineEpoch
- **WHEN** `deadlineEpoch` serii jest wcześniejszy niż bieżący epoch, a reguła następnego działania nie utworzyła już pozycji dla tej serii
- **THEN** powstaje pozycja o wadze `krytyczny` z terminem odpowiadającym deadline'owi

#### Scenario: Seria w starterze bez wymaganych zasobów
- **WHEN** seria ma status `W_STARTERZE` i brakuje jej startera, reproduktorki albo ramki hodowlanej
- **THEN** powstaje pozycja o wadze `ostrzeżenie` informująca o niekompletnych zasobach

#### Scenario: Seria w finisherze bez wymaganych zasobów
- **WHEN** seria ma status `W_FINISHERZE` i brakuje jej finishera, reproduktorki albo ramki hodowlanej
- **THEN** powstaje pozycja o wadze `ostrzeżenie` informująca o niekompletnych zasobach

#### Scenario: Seria w cieplarce bez wymaganych zasobów
- **WHEN** seria ma status `W_CIEPLARCE` i brakuje jej listwy cieplarki, reproduktorki albo ramki hodowlanej
- **THEN** powstaje pozycja o wadze `ostrzeżenie` informująca o niekompletnych zasobach

#### Scenario: Seria zaplanowana bez kompletu zasobów
- **WHEN** seria ma status `ZAPLANOWANA` i brakuje jej części zasobów
- **THEN** reguła niekompletnych zasobów nie tworzy pozycji, ponieważ plan może być jeszcze uzupełniany

### Requirement: Waga, sortowanie, limit i grupowanie
Lista SHALL być sortowana po wadze, terminie i tytule, ograniczona do 200 pozycji i pogrupowana po wadze. Duplikaty o tym samym `id` SHALL być scalane.

#### Scenario: Kolejność wag
- **WHEN** lista zawiera pozycje krytyczne, ostrzeżenia i informacje
- **THEN** najpierw wyświetlane są pozycje krytyczne, potem ostrzeżenia, a na końcu informacje

#### Scenario: Sortowanie w obrębie wagi
- **WHEN** w tej samej wadze występuje kilka pozycji
- **THEN** są sortowane rosnąco po terminie, a pozycje bez terminu trafiają na koniec
- **AND** pozycje z tym samym terminem są sortowane alfabetycznie po tytule bez uwzględniania wielkości liter

#### Scenario: Limit 200 pozycji
- **WHEN** wykryto więcej niż 200 pozycji
- **THEN** widok pokazuje pierwsze 200 pozycji po sortowaniu
- **AND** wyświetla informację „Pokazano 200 z N” z rzeczywistą liczbą wykrytych pozycji

#### Scenario: Deduplikacja pozycji
- **WHEN** dwie reguły wskażą ten sam problem z tym samym `id`
- **THEN** na liście występuje jedna pozycja, a nie duplikat

#### Scenario: Grupowanie po wadze
- **WHEN** lista zawiera więcej niż jedną wagę
- **THEN** pozycje są prezentowane w grupach z nagłówkiem i licznikiem każdej grupy

### Requirement: Pozycja menu i licznik pilnych zadań
Menu główne SHALL zawsze zawierać pozycję „To-Do” dla zalogowanego użytkownika, także gdy wszystkie moduły opcjonalne są wyłączone. Pozycja SHALL pokazywać badge z liczbą pozycji krytycznych i ostrzeżeń.

#### Scenario: To-Do widoczne bez modułów opcjonalnych
- **WHEN** wszystkie moduły opcjonalne są wyłączone, a użytkownik jest zalogowany
- **THEN** menu główne nadal pokazuje „To-Do” obok Ustawień i Wylogowania

#### Scenario: Badge z liczbą pilnych zadań
- **WHEN** lista zawiera 2 pozycje krytyczne i 3 ostrzeżenia
- **THEN** badge przy „To-Do” pokazuje 5
- **AND** pozycje informacyjne nie zwiększają liczby na badge'u

#### Scenario: Brak pilnych zadań
- **WHEN** lista nie zawiera pozycji krytycznych ani ostrzeżeń
- **THEN** badge jest ukryty, a pozycja „To-Do” pozostaje widoczna

#### Scenario: Duża liczba pilnych zadań
- **WHEN** liczba pozycji krytycznych i ostrzeżeń przekracza 99
- **THEN** badge pokazuje „99+”

#### Scenario: Dostępna etykieta badge'a
- **WHEN** badge jest widoczny
- **THEN** ma etykietę dostępności zawierającą liczbę pilnych zadań
- **AND** sama liczba jest również czytelna w widoku To-Do

### Requirement: Nawigacja z pozycji i powrót do To-Do
Kliknięcie pozycji SHALL otwierać właściwy widok szczegółów i SHALL zapamiętywać powrót do `TodoView`. Powrót SHALL wracać do listy, a znacznik powrotu SHALL być czyszczony po użyciu.

#### Scenario: Przejście do ula
- **WHEN** użytkownik kliknie pozycję z celem `TodoHive`
- **THEN** aplikacja otwiera `HiveDetailView` dla właściwego pasieczyska i ula

#### Scenario: Przejście do ulika
- **WHEN** użytkownik kliknie pozycję z celem `TodoUlik`
- **THEN** aplikacja otwiera `UlikDetailView` dla właściwego pasieczyska i ulika

#### Scenario: Przejście do serii hodowlanej
- **WHEN** użytkownik kliknie pozycję z celem `TodoBatch`
- **THEN** aplikacja otwiera `QueenRearingBatchView` dla właściwej serii

#### Scenario: Przejście do pasieczyska
- **WHEN** użytkownik kliknie pozycję z celem `TodoApiary`
- **THEN** aplikacja otwiera listę uli lub ulików odpowiedniego pasieczyska, zależnie od jego typu

#### Scenario: Powrót do To-Do
- **WHEN** użytkownik otworzył szczegóły z `TodoView` i wybierze powrót
- **THEN** aplikacja wraca do `TodoView` z zachowaną listą i filtrami
- **AND** znacznik powrotu jest czyszczony

#### Scenario: Powrót po wejściu inną ścieżką
- **WHEN** użytkownik otworzy szczegóły ula lub serii bezpośrednio z innego widoku
- **THEN** przycisk powrotu działa zgodnie z dotychczasową nawigacją i nie prowadzi do `TodoView`

### Requirement: Pusty stan i rozróżnienie braku danych
Widok SHALL rozróżniać brak problemów od braku wczytanych danych i SHALL nie wyświetlać błędów przy pustych kolekcjach.

#### Scenario: Brak problemów
- **WHEN** wszystkie kolekcje są wczytane i żadna reguła nie zwraca pozycji
- **THEN** widok pokazuje czytelny komunikat, że nie ma zadań do zrobienia

#### Scenario: Brak wczytanych danych
- **WHEN** wymagane kolekcje nie zostały jeszcze wczytane
- **THEN** widok pokazuje stan wczytywania lub komunikat o braku danych
- **AND** nie twierdzi, że użytkownik nie ma żadnych problemów

#### Scenario: Puste kolekcje
- **WHEN** użytkownik nie ma uli, ulików ani serii
- **THEN** widok otwiera się poprawnie i pokazuje pusty stan bez błędów działania

### Requirement: Wydajność wyliczania
Lista SHALL być wyliczana na żądanie, z użyciem indeksów `Dict` po identyfikatorach i bez zagnieżdżonych pełnych skanów list. Aplikacja SHALL wczytać brakujące kolekcje potrzebne do wyliczenia pozycji.

#### Scenario: Wyliczanie bez O(n²)
- **WHEN** użytkownik ma wiele uli, ulików i serii
- **THEN** wyliczenie listy łączy dane przez indeksy po `id`, a nie przez wielokrotne filtrowanie całych list dla każdego elementu

#### Scenario: Wczytanie brakujących kolekcji
- **WHEN** użytkownik otworzy `TodoView`, a `apiaries`, `hives`, `uliki` lub `queenRearingData` nie są wczytane
- **THEN** aplikacja uruchamia ich wczytanie i po odpowiedzi przelicza listę

#### Scenario: Brak taniego znacznika inspekcji
- **WHEN** nie można tanio wczytać najnowszego znacznika notatki ula
- **THEN** reguła zaległej inspekcji jest pomijana, a pozostałe reguły nadal generują pozycje

### Requirement: Spójność interfejsu, i18n i dostępność
Widok To-Do SHALL być czytelny w trybie jasnym i ciemnym (`dark:`), w pełni przetłumaczony, obsługiwany klawiaturą i wygodny na ekranach dotykowych. Waga pozycji SHALL być rozpoznawalna nie tylko po kolorze.

#### Scenario: Widok w trybie ciemnym
- **WHEN** użytkownik korzysta z trybu ciemnego
- **THEN** grupy, pozycje, badge i komunikaty pustego stanu mają czytelny kontrast oraz widoczne stany fokusu

#### Scenario: Widok w języku angielskim
- **WHEN** aktywnym językiem jest angielski
- **THEN** tytuły, opisy, etykiety wag, akcje i komunikaty widoku są wyświetlane po angielsku

#### Scenario: Rozpoznawalność wagi bez koloru
- **WHEN** użytkownik przegląda pozycję o dowolnej wadze
- **THEN** waga jest oznaczona etykietą lub ikoną oprócz koloru

#### Scenario: Obsługa klawiaturą
- **WHEN** użytkownik porusza się klawiaturą po liście To-Do
- **THEN** fokus jest widoczny, a pozycję można otworzyć klawiszem Enter lub Space

#### Scenario: Układ mobilny
- **WHEN** widok jest otwarty na wąskim ekranie
- **THEN** pozycje, badge i akcje pozostają czytelne i dostępne dotykowo bez nakładania się

### Requirement: Testy reguł, sortowania i nawigacji
Zmiana SHALL być pokryta testami jednostkowymi reguł oraz testem E2E nawigacji z listy To-Do.

#### Scenario: Testy jednostkowe reguł
- **WHEN** uruchomione są testy jednostkowe To-Do
- **THEN** fixtures pokrywają każdą regułę uli, ulików i serii, sortowanie, limit 200, deduplikację oraz licznik badge

#### Scenario: Test E2E nawigacji
- **WHEN** uruchomiony jest test E2E To-Do
- **THEN** test otwiera widok z menu, sprawdza badge, przechodzi do ula, ulika i serii oraz wraca do `TodoView`

#### Scenario: Reguły współdzielone pozostają bez zmian
- **WHEN** uruchomione są testy reguł ulików i serii
- **THEN** `ulikAttentionReasons` i `QueenRearing.Domain.nextAction` zachowują dotychczasowe zachowanie, a To-Do tylko z nich korzysta

### Requirement: Zaległe wycięcie sekcji ramki pracy
Widok To-Do SHALL generować pozycję o wadze krytyczny dla ula towarowego używającego ramki pracy, gdy od ostatniego wycięcia sekcji (lub od włączenia ramki pracy przed pierwszym wycięciem) minęło ponad 7 dni.

#### Scenario: Alert po ponad tygodniu od wycięcia
- **WHEN** ul używa ramki pracy, ostatnią sekcję wycięto 8 lub więcej dni temu
- **THEN** powstaje pozycja o wadze krytyczny (czerwony badge) z tytułem informującym o zaległej sekcji ramki pracy dla tego ula
- **AND** opis wskazuje kolejną sekcję do wycięcia
- **AND** termin pozycji jest równy data ostatniego wycięcia + 7 dni
- **AND** celem pozycji jest ten ul, a etykieta akcji otwiera kartę ula

#### Scenario: Brak alertu w siódmym dniu
- **WHEN** od ostatniego wycięcia sekcji minęło dokładnie 7 dni
- **THEN** pozycja ramki pracy nie powstaje

#### Scenario: Alert liczony od włączenia przed pierwszym wycięciem
- **WHEN** ul używa ramki pracy, nie wycięto jeszcze żadnej sekcji, a od włączenia ramki pracy minęło ponad 7 dni
- **THEN** powstaje pozycja o wadze krytyczny z terminem równym data włączenia + 7 dni
- **AND** opis wskazuje sekcję 1 jako kolejną do wycięcia

#### Scenario: Brak alertu wkrótce po włączeniu
- **WHEN** ramkę pracy włączono nie więcej niż 7 dni temu i nie ma jeszcze żadnego wycięcia
- **THEN** pozycja ramki pracy nie powstaje

#### Scenario: Brak alertu bez daty odniesienia
- **WHEN** ul ma włączoną ramkę pracy, ale nie ma zapisanej ani daty ostatniego wycięcia, ani daty włączenia
- **THEN** pozycja ramki pracy nie powstaje

#### Scenario: Brak alertu po wyłączeniu ramki pracy
- **WHEN** użytkownik odznaczy „Używa ramki pracy” dla ula
- **THEN** pozycja ramki pracy nie powstaje, nawet jeśli ostatnie wycięcie było ponad 7 dni temu

#### Scenario: Alert znika po wycięciu sekcji
- **WHEN** użytkownik wytnie sekcję ramki pracy dla ula objętego alertem
- **THEN** po powrocie do widoku To-Do pozycja ramki pracy dla tego ula nie jest już wyświetlana
- **AND** kolejny alert powstaje dopiero po ponad 7 dniach od tego wycięcia
