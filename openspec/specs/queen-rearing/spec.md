# Queen Rearing Specification

## Purpose

Defines the currently implemented queen-rearing module: its settings, resources, batch workflow, schedule display, and next-action urgency.

The separate OpenSpec changes for calendar, filtering, outcome analytics, action alerts, and Google Calendar export describe proposed or in-progress work and are not part of this implemented baseline.

## Requirements

### Requirement: Configure queen-rearing defaults
Users SHALL be able to configure the default graft count and day offsets for the queen-rearing schedule. The application SHALL reject values outside the stated ranges and SHALL use the defaults for newly started batches.

#### Scenario: Provide default queen-rearing settings
- **WHEN** the queen-rearing settings have not been configured
- **THEN** the default graft count is 24, starter duration is 1 day, isolation is day 10, and expected emergence is day 12

#### Scenario: Validate schedule settings
- **WHEN** a user saves schedule settings
- **THEN** graft count must be a positive integer, starter duration must be 1 through 10 days, isolation must be later than the starter transfer, and emergence must be on or after isolation

### Requirement: Manage queen-rearing resources
Users SHALL be able to create, edit, and view breeder queens, starter colonies, and finisher colonies. Breeder queens SHALL record breed and line, marking color and code, and hive number. Starter and finisher colonies SHALL record hive number, availability (`PUSTY` or `ZAJETY`), and a completed-series counter defaulting to zero. A resource assigned to an active batch SHALL NOT be deleted, and inactive breeder queens SHALL NOT be offered for new batches.

#### Scenario: View and manage resources
- **WHEN** a user opens queen-rearing resources
- **THEN** the user can view breeder queens, starters, and finishers with their identifying details and availability

#### Scenario: Prevent deleting an assigned colony
- **GIVEN** a starter or finisher is assigned to an active batch
- **WHEN** a user attempts to delete that colony
- **THEN** the deletion is rejected and the active batch remains unchanged

#### Scenario: Deactivate a breeder queen referenced by a batch
- **GIVEN** a breeder queen is referenced by a batch
- **WHEN** a user wants to retire that breeder queen
- **THEN** the queen can be marked inactive, cannot be deleted, and is unavailable for new batches

### Requirement: Create and start a rearing batch
A user SHALL be able to create a uniquely numbered planned batch and start it with a breeder queen, a free starter, a positive graft count, a graft date and time, and the user's IANA time zone. The batch SHALL retain the schedule durations used when it starts. Its number SHALL be assigned atomically, be unique to that user and calendar year, and never be reused after deletion.

#### Scenario: Create a planned batch
- **WHEN** a user creates a rearing batch
- **THEN** it receives the next unused number in `YYYY/NN` format for that user and calendar year and has status `ZAPLANOWANA`

#### Scenario: Start a batch and calculate its schedule
- **GIVEN** the user has configured 1 starter day, 10 days to isolation, and 12 days to emergence
- **WHEN** the user starts a batch on 2026-05-10
- **THEN** the batch enters `W_STARTERZE`, reserves the selected free starter, and calculates dates of 2026-05-11, 2026-05-20, and 2026-05-22

#### Scenario: Preserve the batch schedule after settings change
- **GIVEN** a batch has started with saved schedule durations
- **WHEN** the user changes the default durations in settings
- **THEN** the existing batch dates remain unchanged and newly started batches use the new defaults
- **AND** adding schedule days preserves the local start time in the batch's saved time zone

### Requirement: Reserve and release colonies exclusively
Starter lub finisher przypisany do serii SHALL być niedostępny w jej okresie użycia wyliczanym z kalendarza serii. Aplikacja SHALL odrzucać nakładające się okresy dla tego samego startera lub finishera, z wyjątkiem rozpoczęcia nowego okresu w dniu zakończenia poprzedniego. Walidacja i zapis serii SHALL być atomowe także przy równoczesnych operacjach. Zasób SHALL być zwalniany po zakończeniu etapu, a licznik serii SHALL wzrastać wyłącznie po normalnym zakończeniu etapu.

#### Scenario: Reject overlapping use of a starter
- **GIVEN** starter `S-1` jest używany przez serię w określonym przedziale
- **WHEN** użytkownik proponuje inną serię dla `S-1` z nakładającym się okresem
- **THEN** aplikacja odrzuca przypisanie i nie zapisuje konfliktującej serii

#### Scenario: Reject a colony already reserved by another batch
- **GIVEN** another active batch has reserved starter `S-1`
- **WHEN** a user attempts to start a batch using `S-1`
- **THEN** the action is rejected and no batch or colony state is partially updated

#### Scenario: Allow reuse starting on the previous end date
- **GIVEN** seria używająca startera `S-1` kończy korzystanie z niego w określonym dniu
- **WHEN** nowy proponowany okres użycia `S-1` zaczyna się dokładnie w tym dniu
- **THEN** przypisanie jest dozwolone

#### Scenario: Apply calendar conflict rule to finishers
- **GIVEN** finisher `F-1` jest używany przez serię w określonym przedziale
- **WHEN** użytkownik proponuje inną serię dla `F-1` z nakładającym się okresem, który nie zaczyna się w dniu zakończenia poprzedniej serii
- **THEN** aplikacja odrzuca przypisanie i nie zapisuje konfliktującej serii

#### Scenario: Update availability after changing a batch
- **GIVEN** seria rezerwuje starter lub finisher w swoim kalendarzu
- **WHEN** użytkownik zmienia daty serii, przypisany zasób albo usuwa serię
- **THEN** kalendarz odzwierciedla nowe terminy i dostępność zasobu

#### Scenario: Move an accepted batch to a finisher
- **GIVEN** a batch is in `W_STARTERZE` and has at least one accepted cell
- **WHEN** the user selects a free finisher
- **THEN** the batch enters `W_FINISHERZE`, the starter is released and its series counter increases by one, and the finisher is reserved

#### Scenario: Release resources when deleting an active batch
- **GIVEN** a batch in `W_STARTERZE` or `W_FINISHERZE` is deleted
- **WHEN** the deletion completes
- **THEN** its assigned colony is released and its completed-series counter remains unchanged

#### Scenario: Reject concurrent conflicting reservations
- **GIVEN** dwie operacje próbują przypisać ten sam starter lub finisher do nakładających się okresów
- **WHEN** operacje zapisują serie równocześnie
- **THEN** najwyżej jedna operacja zostaje zapisana, a druga otrzymuje informację o braku dostępności

#### Scenario: Starter released and counter incremented on combine completion
- **WHEN** source series in `W_STARTERZE` or `W_FINISHERZE` completes via combine
- **THEN** its starter colony becomes available and `completedSeries` increments by 1

#### Scenario: Finisher released on combine completion
- **WHEN** source series in `W_FINISHERZE` completes via combine
- **THEN** its finisher colony becomes available immediately

### Requirement: Progress and complete a rearing batch
Users SHALL progress batches through `ZAPLANOWANA`, `W_STARTERZE`, `W_FINISHERZE`, `W_CIEPLARCE`, and `ZAKONCZONA` in order, with a direct completion path from finisher to completed. Additionally, a series in `W_STARTERZE` SHALL transition directly to `ZAKONCZONA` via a combine (komasowanie) operation with another same-day series in `W_STARTERZE` or `W_FINISHERZE`. Counts SHALL be whole numbers within the batch's recorded counts.

#### Scenario: Reject invalid count values
- **GIVEN** a batch has 24 grafted larvae
- **WHEN** the user enters a negative count, a fractional count, or more accepted cells than grafted larvae
- **THEN** the transition is rejected and the batch and colony states remain unchanged

#### Scenario: End a batch with no accepted cells
- **GIVEN** a batch is in `W_STARTERZE`
- **WHEN** the user records zero accepted cells and ends the batch
- **THEN** the batch enters `ZAKONCZONA`, the starter is released and its counter increases by one, and no finisher is assigned

#### Scenario: Move a batch into an incubator
- **GIVEN** a batch is in `W_FINISHERZE` and has accepted cells
- **WHEN** the user enters an incubator bar number and moves the batch to the incubator
- **THEN** the batch enters `W_CIEPLARCE` and the finisher is released with its counter increased by one

#### Scenario: Complete a batch after emergence
- **GIVEN** a batch is in `W_CIEPLARCE`
- **WHEN** the user records an emerged queen count from zero through the accepted cell count
- **THEN** the batch enters `ZAKONCZONA` and retains the emergence count and incubator bar number

#### Scenario: Complete a batch directly from a finisher
- **GIVEN** a batch is in `W_FINISHERZE`
- **WHEN** the user records an emerged queen count and completes the batch without an incubator
- **THEN** the batch enters `ZAKONCZONA`, the finisher is released with its counter increased by one, and the incubator bar number remains empty

#### Scenario: Source series completes via combine from starter
- **WHEN** user performs combine on a series in `W_STARTERZE` with a same-day target series in `W_STARTERZE` or `W_FINISHERZE`
- **THEN** source series status changes to `ZAKONCZONA` and its resources are released

#### Scenario: Source series completes via combine from finisher
- **WHEN** user performs combine on a series in `W_FINISHERZE` with a same-day target series in `W_STARTERZE` or `W_FINISHERZE`
- **THEN** source series status changes to `ZAKONCZONA` and its resources are released

### Requirement: Show batch schedule and next-action urgency
The batch list and details SHALL show each batch's stage dates and a timeline. Active batches SHALL identify the next action date and show whether it is overdue, due within 24 hours, or later. The list SHALL sort batches by series number in descending order.

#### Scenario: Show the next action and urgency
- **GIVEN** batches are in starter, finisher, and incubator states
- **WHEN** the user views the batch list
- **THEN** their next actions are based on transfer-to-finisher, isolation, and emergence dates respectively, with overdue alerts red, deadlines within 24 hours yellow, and later deadlines green

#### Scenario: Sort batches by series number
- **GIVEN** batches have different series numbers and statuses
- **WHEN** the user views the batch list
- **THEN** batches appear in descending series-number order regardless of status or deadline

#### Scenario: Format time remaining
- **WHEN** an active batch has a next-action deadline
- **THEN** remaining time below 24 hours is shown in hours, otherwise remaining days are rounded up, and a deadline exactly now is marked urgent

### Requirement: Inspect and edit batch details
Selecting a batch SHALL open a detail view showing its breeder, starter, finisher, incubator bar when present, counts, status, and schedule dates. The view SHALL offer only actions valid for the current status, allow editing saved details subject to the same validation rules, and allow deletion with the required release of active resources.

#### Scenario: Review batch details
- **WHEN** a user opens a batch
- **THEN** all resource assignments, counts, dates, and valid next actions are visible

#### Scenario: Notes field visible and editable in detail view
- **WHEN** user opens detail view of any series
- **THEN** notes field is displayed and editable

### Requirement: Kalendarz terminów serii hodowlanych
Widok Hodowli matek SHALL udostępniać podwidok kalendarza prezentujący terminy etapów serii zaplanowanych i aktywnych, wyliczone z ich zapisanych harmonogramów. Widok tygodnia kalendarza SHALL wyświetlać kolejne dni w układzie pionowym (jeden pod drugim) zamiast poziomego, a kolejne zadania/wydarzenia dla danego dnia SHALL być wyświetlane jako lista jedno wydarzenie pod drugim. Wydarzenie SHALL wskazywać numer serii i etap oraz prowadzić do szczegółów tej serii.

#### Scenario: Przegląd terminów tygodnia
- **GIVEN** serie mają terminy przekładania, transferu, izolacji lub wygryzienia w wybranym tygodniu
- **WHEN** użytkownik otwiera tydzień w kalendarzu
- **THEN** kolejne dni są wyświetlane pionowo (jeden pod drugim), a przypadające w danym dniu terminy są listą jedno wydarzenie pod drugim, wskazując numer serii i nazwę etapu

#### Scenario: Przejście do serii
- **WHEN** użytkownik wybiera wydarzenie kalendarza
- **THEN** aplikacja otwiera szczegóły przypisanej serii

#### Scenario: Bieżące i zaległe terminy
- **GIVEN** wydarzenia przypadają dziś lub ich termin minął
- **WHEN** kalendarz jest wyświetlany
- **THEN** wydarzenia bieżące i zaległe są wizualnie odróżnione od przyszłych

#### Scenario: Nawigacja po tygodniach
- **WHEN** użytkownik przechodzi do poprzedniego lub następnego tygodnia
- **THEN** kalendarz pokazuje terminy wybranego zakresu, a powrót do bieżącego tygodnia jest dostępny

#### Scenario: Brak terminów
- **GIVEN** w wybranym zakresie nie ma terminów serii
- **WHEN** użytkownik ogląda kalendarz
- **THEN** widzi czytelny komunikat o braku zaplanowanych prac

### Requirement: Alert serii wymagających działania
Lista serii SHALL pokazywać czerwony wykrzyknik obok numeru aktywnej serii, której następne działanie ma termin dziś lub wcześniej. Alert SHALL wskazywać działanie i jego termin w podpowiedzi oraz etykiecie dostępności.

#### Scenario: Działanie przypada dziś
- **GIVEN** aktywna seria ma następne działanie zaplanowane na bieżący dzień
- **WHEN** użytkownik przegląda listę serii
- **THEN** obok numeru serii widzi czerwony wykrzyknik z opisem działania i terminu

#### Scenario: Działanie jest po terminie
- **GIVEN** aktywna seria ma następne działanie zaplanowane przed bieżącym dniem
- **WHEN** użytkownik przegląda listę serii
- **THEN** obok numeru serii widzi czerwony wykrzyknik z opisem zaległego działania i terminu

#### Scenario: Działanie przypada w przyszłości
- **GIVEN** aktywna seria ma następne działanie zaplanowane po bieżącym dniu
- **WHEN** użytkownik przegląda listę serii
- **THEN** przy serii nie ma czerwonego wykrzyknika

#### Scenario: Seria bez aktywnego działania
- **GIVEN** seria jest zaplanowana i nie ma rozpoczętego harmonogramu albo jest ukończona
- **WHEN** użytkownik przegląda listę serii
- **THEN** przy serii nie ma czerwonego wykrzyknika

#### Scenario: Powód alertu dostępny bez myszy
- **GIVEN** seria ma czerwony wykrzyknik
- **WHEN** użytkownik przechodzi do niego klawiaturą lub korzysta z czytnika ekranu
- **THEN** otrzymuje tę samą informację o działaniu i terminie co w podpowiedzi

### Requirement: Wyszukiwanie serii hodowlanych
Lista serii SHALL umożliwiać wyszukiwanie po numerze serii oraz numerze ula przypisanej matki reproduktorki. Wyszukiwanie SHALL ignorować wielkość liter i aktualizować widoczne wyniki bez modyfikowania danych.

#### Scenario: Znalezienie serii po numerze
- **GIVEN** użytkownik ma serie o różnych numerach
- **WHEN** wpisze fragment numeru serii
- **THEN** widoczne są serie, których numer zawiera wpisany tekst

#### Scenario: Znalezienie serii po ulu reproduktorki
- **GIVEN** seria ma przypisaną matkę reproduktorkę z numerem ula
- **WHEN** użytkownik wpisze ten numer ula
- **THEN** seria jest widoczna w wynikach

### Requirement: Filtrowanie listy według statusu
Lista serii SHALL oferować filtr z każdą wartością statusu dostępną w cyklu życia serii oraz domyślną opcją obejmującą wszystkie statusy. Filtr statusu i wyszukiwanie SHALL działać jednocześnie, a wyniki SHALL zachowywać istniejące sortowanie pilności.

#### Scenario: Połączenie filtra i wyszukiwania
- **GIVEN** wybrany status i wpisany tekst wyszukiwania
- **WHEN** lista jest wyświetlana
- **THEN** widoczne są wyłącznie serie o wybranym statusie pasujące do wyszukiwania, w kolejności pilności

#### Scenario: Brak wyników wyszukiwania
- **GIVEN** istnieją serie, ale żadna nie pasuje do kryteriów
- **WHEN** użytkownik wyświetla listę
- **THEN** aplikacja informuje o braku wyników i udostępnia reset filtrów

#### Scenario: Brak serii i brak wyników filtra
- **GIVEN** lista nie zawiera żadnych serii albo zawiera serie, lecz żadna nie pasuje do aktywnych kryteriów
- **WHEN** użytkownik wyświetla listę
- **THEN** aplikacja rozróżnia pustą listę serii od braku wyników filtrowania i dla braku wyników udostępnia reset filtrów

#### Scenario: Reset filtrów
- **WHEN** użytkownik wybierze reset
- **THEN** tekst wyszukiwania jest pusty, status obejmuje wszystkie serie i lista pokazuje wszystkie serie w kolejności pilności

### Requirement: Inspect starter and finisher calendars
Użytkownik SHALL móc otworzyć szczegóły startera lub finishera z listy zasobów i zobaczyć przedziały zajętości wraz z numerami serii, które używają zasobu. Użytkownik SHALL móc edytować nazwę startera lub finishera.

#### Scenario: Open resource details
- **WHEN** użytkownik kliknie starter lub finisher na liście zasobów
- **THEN** aplikacja pokaże jego nazwę, numer ula oraz kalendarz terminów przypisanych serii

#### Scenario: Rename a colony
- **WHEN** użytkownik zapisze nową nazwę startera lub finishera
- **THEN** nazwa zostanie zachowana po ponownym wczytaniu zasobu

### Requirement: Zakres i agregaty zestawień
Zestawienia SHALL obejmować ukończone serie według daty przełożenia larw (`graftedAt`) oraz wybranego zakresu dat i filtra matki reproduktorki. SHALL pokazywać liczbę serii i sumy dostępnych wartości larw przełożonych, mateczników przyjętych i matek wygryzionych.

#### Scenario: Podsumowanie ukończonych serii
- **GIVEN** ukończone serie zawierają zapisane liczby larw, przyjęć i wygryzień
- **WHEN** użytkownik otwiera zestawienia
- **THEN** widzi liczbę uwzględnionych serii oraz sumy dostępnych wartości

### Requirement: Wskaźniki skuteczności serii
Zestawienia SHALL pokazywać wskaźnik przyjęcia i wygryzień wraz z licznikiem i mianownikiem. Każdy wskaźnik SHALL bazować na dostępnych wartościach z tych samych serii, a brakujące wartości SHALL być pomijane, nie traktowane jako zero.

#### Scenario: Podsumowanie ukończonych serii
- **GIVEN** ukończone serie zawierają zapisane liczby larw, przyjęć i wygryzień
- **WHEN** użytkownik otwiera zestawienia
- **THEN** widzi liczbę serii, sumy tych wartości oraz oba wskaźniki z licznikami i mianownikami

#### Scenario: Filtrowanie zestawienia
- **GIVEN** użytkownik wybiera zakres dat i reproduktorkę
- **WHEN** zestawienie jest wyświetlane
- **THEN** agregaty obejmują wyłącznie ukończone serie spełniające oba filtry, a zakres dat obejmuje wskazane daty graniczne

#### Scenario: Data używana do filtrowania
- **GIVEN** ukończone serie mają różne daty przełożenia larw
- **WHEN** użytkownik ustawia zakres dat zestawienia
- **THEN** seria jest uwzględniana na podstawie tego, czy jej `graftedAt` mieści się w zakresie

#### Scenario: Obliczanie wskaźników
- **GIVEN** zestawienie zawiera serie z zapisanymi liczbami larw przełożonych, przyjętych mateczników i wygryzionych matek
- **WHEN** wskaźniki są wyświetlane
- **THEN** wskaźnik przyjęcia to suma przyjętych mateczników podzielona przez sumę larw przełożonych, a wskaźnik wygryzień to suma wygryzionych matek podzielona przez sumę przyjętych mateczników

#### Scenario: Brak danych do wskaźnika
- **GIVEN** mianownik wskaźnika jest zerowy lub nieznany
- **WHEN** zestawienie jest wyświetlane
- **THEN** wskaźnik pokazuje „brak danych”, a nie wartość zero procent

#### Scenario: Brak wartości w części serii
- **GIVEN** niektóre ukończone serie nie mają zapisanej wartości licznika lub mianownika wskaźnika
- **WHEN** zestawienie jest wyświetlane
- **THEN** brakujące wartości nie zwiększają sum ani nie są traktowane jako zera, a licznik i mianownik wskaźnika obejmują te same serie

#### Scenario: Otworzenie serii ze zestawienia
- **WHEN** użytkownik wybiera serię uwzględnioną w zestawieniu
- **THEN** aplikacja otwiera szczegóły tej serii

#### Scenario: Brak serii w filtrze
- **GIVEN** żadne ukończone serie nie spełniają filtrów
- **WHEN** użytkownik otwiera zestawienie
- **THEN** widzi jawny komunikat o braku danych dla wybranego zakresu

### Requirement: Niezależne przypisywanie startera i finishera bez zmiany stanu serii
Użytkownik SHALL móc przypisać, zmienić lub usunąć starter oraz finisher dla serii wychowu matek w dowolnym momencie, niezależnie od obecnego stanu (etapu) tej serii i bez wymuszania jego modyfikacji.

#### Scenario: Zmiana startera lub finishera bez modyfikacji stanu serii
- **GIVEN** seria wychowu matek znajduje się w określonym stanie (np. "W toku" lub "Zaplanowana")
- **WHEN** użytkownik przypisuje lub zmienia starter lub finisher dla tej serii
- **THEN** zasób zostaje pomyślnie zaktualizowany w danych serii
- **AND** stan serii pozostaje nienaruszony.

### Requirement: Ostrzeganie o konfliktach zajętości zasobów z wyjątkiem ciągłości w tym samym dniu
System SHALL wykrywać nakładanie się przedziałów czasowych użycia startera lub finishera między różnymi seriami hodowlanymi i ostrzegać o podwójnym zajęciu zasobu, z wyjątkiem sytuacji, gdy jedna seria kończy użycie zasobu dokładnie w tym dniu, w którym druga rozpoczyna jego użycie.

#### Scenario: Wykrycie konfliktu podwójnego zajęcia zasobu
- **GIVEN** starter X jest przypisany do Serii A w przedziale od 1 do 10 grudnia
- **WHEN** użytkownik próbuje przypisać ten sam starter X do Serii B w przedziale od 5 do 15 grudnia
- **THEN** system wyświetla ostrzeżenie o konflikcie zajętości zasobu w nakładających się terminach.

#### Scenario: Zezwolenie na ciągłe użycie zasobu w tym samym dniu (Handover)
- **GIVEN** starter X jest przypisany do Serii A z okresem użycie do 10 grudnia włącznie
- **WHEN** użytkownik przypisuje ten sam starter X do Serii B rozpoczynającej użycie od 10 grudnia
- **THEN** system zezwala na przypisanie bez zgłaszania konfliktu (poprzednia seria kończy, nowa zaczyna tego samego dniu).

### Requirement: Fundament danych pod eksport do Trello
System SHALL grupować dane o przypisanych starterach, finisherach, terminach oraz statusie konfliktów w ustrukturyzowanej formie stanowiącej podstawę do przyszłego eksportu i synchronizacji z ticketami w Trello.

#### Scenario: Przygotowanie danych do ticketu Trello
- **GIVEN** seria hodowlana ma poprawnie przypisany starter, finisher oraz harmonogram terminów
- **WHEN** dane zasobów są przygotowywane do integracji z Trello
- **THEN** zestaw danych zawiera identyfikatory i nazwy starterów/finisherów, przedziały czasowe oraz informacje o braku konfliktów lub statusie handover, gotowe do umieszczenia w opisie i etykietach karty Trello.

### Requirement: Zarządzanie zasobami ramki hodowlanej z kodem NFC
Users SHALL be able to create, edit, and view breeding frames (`ramki hodowlane`). Each breeding frame SHALL record a frame number (`numer`), the number of larvae to graft (`liczba larw do przełożenia`), and an NFC tag ID / link (`kod NFC`). A breeding frame assigned to an active rearing batch SHALL NOT be deleted.

#### Scenario: View and manage breeding frames
- **WHEN** a user opens breeding frame resources
- **THEN** the user can view breeding frames with their frame number, larvae count, and NFC link, and add or edit frames.

#### Scenario: Prevent deleting an assigned breeding frame
- **GIVEN** a breeding frame is assigned to an active rearing batch
- **WHEN** a user attempts to delete that frame
- **THEN** the deletion is rejected and the active batch remains unchanged.

### Requirement: Seria hodowlana wymaga przypisania ramki hodowlanej
A rearing batch SHALL require selecting a specific breeding frame (`ramka hodowlana`) with its NFC tag upon creation and update.

#### Scenario: Create a batch with a breeding frame
- **WHEN** a user creates or starts a rearing batch
- **THEN** they must select a breeding frame, linking the batch to that frame's NFC tag and larvae count.

### Requirement: Inteligentny routing NFC dla ramki hodowlanej
Scanning a breeding frame's NFC code SHALL navigate according to the frame's current batch participation: first to any active series, then to the nearest scheduled series, and finally to the series list if no active or scheduled series exists.

#### Scenario: Navigate to an active series via NFC
- **GIVEN** a breeding frame is currently participating in an active rearing batch (starter, finisher, or incubator)
- **WHEN** the user scans the frame's NFC tag or opens its NFC link
- **THEN** the application navigates directly to that active series detail view.

#### Scenario: Navigate to the nearest scheduled series via NFC
- **GIVEN** a breeding frame is not participating in any active batch, but has one or more scheduled batches (`ZAPLANOWANA`)
- **WHEN** the user scans the frame's NFC tag or opens its NFC link
- **THEN** the application navigates to the scheduled batch with the earliest graft date.

#### Scenario: Navigate to the series list when no active or scheduled batch exists
- **GIVEN** a breeding frame is not participating in any active or scheduled batch
- **WHEN** the user scans the frame's NFC tag or opens its NFC link
- **THEN** the application navigates to the general queen-rearing series list.

### Requirement: Eksport serii hodowlanej do darmowego Trello
Użytkownik SHALL móc połączyć darmowe konto Trello, wybrać tablicę oraz listę i wyeksportować serię hodowlaną jako kartę Trello przy użyciu wyłącznie darmowych mechanizmów platformy.

#### Scenario: Utworzenie darmowej karty Trello dla serii
- **GIVEN** użytkownik skonfigurował dostęp do Trello i wybrał listę docelową
- **WHEN** użytkownik eksportuje serię hodowlaną
- **THEN** w Trello powstaje karta z nazwą zawierającą numer serii i matkę reproduktorkę
- **AND** opis karty zawiera szczegółowe parametry szczepienia, uli i wskaźników w formie tekstowej
- **AND** karta ma ustawiony termin (Due Date) na dzień wygryzienia serii
- **AND** przypisane są standardowe etykiety (matka reproduktorka, starter, finisher, nr listwy w cieplarce)
- **AND** utworzona jest checklista z datowanymi kolejnymi krokami (np. transfer do finishera, cieplarka, wygryzienie).

#### Scenario: Aktualizacja karty po zmianie harmonogramu
- **GIVEN** seria została wyeksportowana, a jej harmonogram uległ zmianie
- **WHEN** użytkownik ponownie eksportuje serię
- **THEN** istniejąca karta Trello jest aktualizowana bez tworzenia duplikatów.

#### Scenario: Przenoszenie karty między listami przez API
- **GIVEN** karta Trello jest powiązana z serią
- **WHEN** użytkownik zmienia etap serii w BeeLog
- **THEN** karta w Trello zostaje przeniesiona na odpowiednią darmową listę docelową tablicy.
