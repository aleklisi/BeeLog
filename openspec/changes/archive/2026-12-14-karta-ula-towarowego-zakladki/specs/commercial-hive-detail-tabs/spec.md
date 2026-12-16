# commercial-hive-detail-tabs Specification

## Purpose
Zakładki Karty ula towarowego zastępują zwijane sekcje jednym paskiem wzorowanym na podwidokach hodowli matek: domyślny „Stan ula i notatki”, osobna „Matka”, warunkowe zakładki funkcji z odfiltrowanymi notatkami, placeholder poławiania pyłku oraz „Ustawienia” z przełącznikami funkcji na górze.

## ADDED Requirements

### Requirement: Pasek zakładek Karty ula towarowego
Karta ula towarowego SHALL renderować pasek przycisków zakładek w kolejności: „Stan ula i notatki”, „Matka”, „Ramka pracy”*, „Monitorowanie warrozy”*, „Ocena”*, „Poławianie pyłku”*, „Ustawienia” (*tylko gdy dostępne). Pod paskiem SHALL być renderowana wyłącznie treść aktywnej zakładki.

#### Scenario: Domyślna zakładka po otwarciu karty
- **WHEN** użytkownik otworzy Kartę ula towarowego
- **THEN** aktywna jest zakładka „Stan ula i notatki”
- **AND** pasek pokazuje ją jako wybraną

#### Scenario: Przełączenie pokazuje tylko wybraną treść
- **WHEN** użytkownik kliknie zakładkę „Matka”
- **THEN** widoczna jest treść zakładki „Matka”
- **AND** treść pozostałych zakładek nie jest renderowana

#### Scenario: Kolejność zakładek warunkowych
- **GIVEN** ul ma włączoną ramkę pracy, monitorowanie warrozy, ocenę i poławiacz pyłku inny niż „brak”
- **WHEN** użytkownik wyświetli pasek zakładek
- **THEN** kolejność to: Stan ula i notatki, Matka, Ramka pracy, Monitorowanie warrozy, Ocena, Poławianie pyłku, Ustawienia

#### Scenario: Brak zakładek w uliku weselnym
- **WHEN** użytkownik otworzy szczegóły ulika weselnego
- **THEN** widok nie pokazuje paska zakładek Karty ula towarowego
- **AND** ulik zachowuje dotychczasowe zwijane sekcje

### Requirement: Warunkowa dostępność zakładek funkcji
Zakładka „Ramka pracy” SHALL być widoczna tylko przy `usesWorkFrame` ula; „Monitorowanie warrozy” tylko przy globalnie włączonym monitorowaniu i `varroaMonitoringEnabled` ula; „Ocena” tylko przy globalnie włączonej ocenie i `breedingEvaluationEnabled` ula; „Poławianie pyłku” tylko przy `pollenTrap /= "brak"`.

#### Scenario: Zakładka ramki pracy tylko przy włączonej funkcji
- **WHEN** ul ma odznaczone „Używa ramki pracy”
- **THEN** pasek nie zawiera zakładki „Ramka pracy”
- **WHEN** użytkownik zaznaczy „Używa ramki pracy” w Ustawieniach
- **THEN** zakładka „Ramka pracy” pojawia się na pasku

#### Scenario: Zakładka warrozy wymaga flagi globalnej i per ul
- **GIVEN** globalne monitorowanie warrozy jest wyłączone
- **WHEN** użytkownik otworzy kartę ula z zapisaną flagą `varroaMonitoringEnabled`
- **THEN** pasek nie zawiera zakładki „Monitorowanie warrozy”

#### Scenario: Zakładka oceny wymaga flagi globalnej i per ul
- **GIVEN** globalna ocena hodowlana jest włączona, a ul nie ma zaznaczonego „Ul w ocenie”
- **WHEN** użytkownik otworzy kartę tego ula
- **THEN** pasek nie zawiera zakładki „Ocena”

#### Scenario: Zakładka poławiacza tylko przy ustawionym typie
- **WHEN** ul ma `pollenTrap = "brak"`
- **THEN** pasek nie zawiera zakładki „Poławianie pyłku”
- **WHEN** użytkownik wybierze w Ustawieniach poławiacz „powałkowy”
- **THEN** zakładka „Poławianie pyłku” pojawia się na pasku

#### Scenario: Fallback po wyłączeniu aktywnej funkcji
- **GIVEN** użytkownik jest w zakładce „Ramka pracy”
- **WHEN** odznaczy „Używa ramki pracy” w Ustawieniach
- **THEN** zakładka „Ramka pracy” znika z paska
- **AND** aktywna staje się zakładka „Stan ula i notatki”

### Requirement: Zakładka domyślna „Stan ula i notatki”
Domyślna zakładka SHALL zawierać dotychczasową treść roboczą ula: editor korpusów (ul korpusowy) albo konfigurację gniazda i nadstawek (leżak, kombinowany), sekcję „Szybka notatka” oraz „Notatki” z formularzem nowej notatki, filtrem tagów i przyciskiem „Pokaż więcej”, w dotychczasowej kolejności.

#### Scenario: Ul korpusowy w zakładce domyślnej
- **WHEN** użytkownik otworzy kartę ula korpusowego
- **THEN** widzi edytor korpusów, nagłówek „Szybka notatka” i sekcję „Notatki”
- **AND** nie widzi formularza ramki pracy, panelu warrozy ani formularza oceny

#### Scenario: Ul leżak w zakładce domyślnej
- **WHEN** użytkownik otworzy kartę ula typu leżak
- **THEN** widzi konfigurację gniazda i nadstawek zamiast edytora korpusów
- **AND** sekcje „Szybka notatka” i „Notatki” pozostają bez zmian

#### Scenario: Kolejność treści notatek bez zmian
- **WHEN** użytkownik wyświetli zakładkę domyślną
- **THEN** układ to: treść ula, „Szybka notatka”, formularz notatki, pasek filtra tagów, karty notatek, „Pokaż więcej”, gdy są kolejne strony

### Requirement: Zakładka „Matka”
Zakładka „Matka” SHALL zawierać wyłącznie dane matki pszczelej otwartego ula — obecność opalitka, jego kolor i numer — edytowalne tymi samymi kontrolkami co dotychczas. Pola matki SHALL NOT występować w zakładce „Ustawienia”.

#### Scenario: Edycja danych matki w zakładce Matka
- **WHEN** użytkownik zmieni kolor lub numer opalitka w zakładce „Matka”
- **THEN** zostają zapisane te same pola ula co dotychczas (`queen.color`, `queen.number`)
- **AND** po ponownym otwarciu zakładki pokazują zapisane wartości

#### Scenario: Brak opalitka ukrywa kolor i numer
- **WHEN** w zakładce „Matka” wybrano „Nie / Czarny opalitek”
- **THEN** pola koloru i numeru opalitka nie są pokazywane

#### Scenario: Ustawienia nie zawierają pól matki
- **WHEN** użytkownik otworzy zakładkę „Ustawienia”
- **THEN** nie widzi pól obecności, koloru ani numeru opalitka

### Requirement: Zakładka „Ustawienia” z przełącznikami funkcji na górze
Zakładka „Ustawienia” SHALL zawierać pozostałe pola konfiguracyjne ula. Na jej samej górze, przed „Dane Techniczne”, SHALL znajdować się checkboxy funkcji w kolejności: „Używa ramki pracy”, „Monitorowanie warrozy” (tylko przy globalnym module), „Ul w ocenie” (tylko przy globalnej ocenie).

#### Scenario: Kolejność kontrolek w Ustawieniach
- **WHEN** użytkownik otworzy zakładkę „Ustawienia” ula z włączonymi globalnie warrozą i oceną
- **THEN** pierwsze kontrolki od góry to: „Używa ramki pracy”, „Monitorowanie warrozy”, „Ul w ocenie”
- **AND** dopiero pod nimi znajdują się nazwa, typ ula i parametry ramek

#### Scenario: Checkboxy funkcji zależne od modułów globalnych
- **GIVEN** globalne monitorowanie warrozy i ocena są wyłączone
- **WHEN** użytkownik otworzy zakładkę „Ustawienia”
- **THEN** widzi wyłącznie checkbox „Używa ramki pracy” z grupy funkcji

#### Scenario: Nadstawka leżaka zostaje przy parametrach
- **WHEN** użytkownik otworzy zakładkę „Ustawienia” ula typu leżak
- **THEN** checkbox „Czy jest nadstawka” znajduje się przy parametrach nadstawki w „Dane Techniczne”
- **AND** nie należy do grupy przełączników funkcji na górze

### Requirement: Placeholder zakładki „Poławianie pyłku”
Gdy zakładka „Poławianie pyłku” jest dostępna, SHALL pokazywać wyłącznie przetłumaczony placeholder informujący, że funkcjonalność jest w przygotowaniu. Zakładka SHALL NOT zawierać formularza, listy notatek ani wywoływać zapisu; wybór typu poławiacza pozostaje w Ustawieniach.

#### Scenario: Placeholder bez kontrolek funkcjonalnych
- **WHEN** użytkownik otworzy zakładkę „Poławianie pyłku” ula z poławiaczem powałkowym
- **THEN** widzi komunikat, że poławianie pyłku będzie dostępne wkrótce
- **AND** nie widzi formularza ani przycisku zapisu

#### Scenario: Placeholder w obu językach
- **WHEN** użytkownik zmieni język interfejsu na angielski i otworzy zakładkę poławiacza
- **THEN** placeholder jest wyświetlony po angielsku

### Requirement: Odfiltrowane listy notatek w zakładkach specjalnych
Każda zakładka „Ramka pracy”, „Monitorowanie warrozy” i „Ocena” SHALL pod panelem swojej funkcji pokazywać wyłącznie notatki własnego typu: pobrane po polu pomocniczym równym `true` oraz legacy bez tego pola rozpoznane po dotychczasowym markerze lub tagu spośród załadowanych notatek.

#### Scenario: Lista ramki pracy tylko z wycięciami
- **GIVEN** ul ma notatki: wycięcie sekcji 1, zwykłą notatkę i notatkę z tagiem „Ramka pracy”
- **WHEN** użytkownik otworzy zakładkę „Ramka pracy”
- **THEN** lista pokazuje wyłącznie notatki wycięć ramki pracy
- **AND** zwykła notatka nie jest na liście

#### Scenario: Lista warrozy tylko z pomiarami
- **GIVEN** ul ma notatki: pomiar warrozy, pomiar skuteczności leczenia i zwykłą notatkę o warrozie
- **WHEN** użytkownik otworzy zakładkę „Monitorowanie warrozy”
- **THEN** lista pokazuje wyłącznie notatki pomiarowe `[BeeLog warroza v1]`
- **AND** zwykła notatka opisowa nie jest na liście

#### Scenario: Lista oceny tylko z przeglądami, także legacy
- **GIVEN** ul ma starszy przegląd oceny bez pola pomocniczego oraz zwykłą notatkę
- **WHEN** użytkownik otworzy zakładkę „Ocena”
- **THEN** lista pokazuje starszy przegląd rozpoznany po markerze `[BeeLog ocena hodowlana v1]`
- **AND** zwykła notatka nie jest na liście

#### Scenario: Brak duplikatów między pobraniem a załadowanymi
- **GIVEN** notatka pomiaru ma pole pomocnicze i jest jednocześnie wczytana na głównej liście
- **WHEN** użytkownik otworzy zakładkę „Monitorowanie warrozy”
- **THEN** notatka występuje na liście specjalnej dokładnie raz

#### Scenario: Notatki specjalne zostają w głównej liście
- **WHEN** użytkownik otworzy zakładkę „Stan ula i notatki” po zapisaniu pomiaru warrozy
- **THEN** notatka pomiaru jest widoczna także w głównej liście „Notatki”

### Requirement: Pola pomocnicze notatek specjalnych
Zapis nowej notatki wycięcia ramki pracy SHALL ustawiać `workFrameCut == true`, zapis przeglądu oceny SHALL ustawiać `breedingEvaluation == true`, a zapis pomiaru warrozy SHALL nadal ustawiać `varroaMeasurement == true` — w Firestore i w trybie E2E. Pola pomocnicze SHALL NOT zmieniać tekstu notatki, jej markera ani tagów.

#### Scenario: Nowe wycięcie ma pole pomocnicze
- **WHEN** użytkownik wytnie sekcję ramki pracy przez panel w zakładce „Ramka pracy”
- **THEN** utworzona notatka ma `workFrameCut == true`
- **AND** jej tekst i tag „Ramka pracy” są zgodne z dotychczasowym formatem

#### Scenario: Nowy przegląd oceny ma pole pomocnicze
- **WHEN** użytkownik zapisze przegląd z formularza w zakładce „Ocena”
- **THEN** utworzona notatka ma `breedingEvaluation == true`
- **AND** jej format `[BeeLog ocena hodowlana v1]` jest zgodny z istniejącym eksportem CSV

#### Scenario: Pomiar warrozy zachowuje istniejące pole
- **WHEN** użytkownik zapisze pomiar warrozy z panelu w zakładce „Monitorowanie warrozy”
- **THEN** utworzona notatka ma `varroaMeasurement == true`
- **AND** punkt nadal pojawia się na wykresie warrozy pasieczyska

### Requirement: Stany list specjalnych
Lista specjalna SHALL pokazywać stan ładowania podczas pobierania, czytelny błąd z akcją ponowienia po niepowodzeniu oraz przetłumaczony stan pusty bez notatek danego typu. Błąd lub pusty stan listy SHALL NOT blokować panelu funkcji ani pozostałych zakładek.

#### Scenario: Stan pusty przed pierwszym zapisem
- **GIVEN** ul ma włączoną ramkę pracy, ale nie zapisano żadnego wycięcia
- **WHEN** użytkownik otworzy zakładkę „Ramka pracy”
- **THEN** panel wycięcia jest widoczny
- **AND** pod nim widnieje informacja o braku zapisanych wycięć

#### Scenario: Błąd pobrania z ponowieniem
- **WHEN** pobranie listy notatek oceny zakończy się błędem
- **THEN** zakładka „Ocena” pokazuje komunikat błędu i przycisk ponowienia
- **AND** formularz przeglądu nadal jest osiągalny po ponownym otwarciu zakładki

#### Scenario: Nowy zapis odświeża listę bez ponownego otwarcia ula
- **GIVEN** użytkownik jest w zakładce „Monitorowanie warrozy” z pustą listą
- **WHEN** zapisze pomiar warrozy z panelu tej zakładki
- **THEN** nowa notatka pomiarowa pojawia się na liście specjalnej bez opuszczania karty ula

### Requirement: Sesyjny stan zakładki z resetem
Wybrana zakładka SHALL być wyłącznie stanem sesyjnym w `Model`. Przełączenie zakładki SHALL NOT zapisywać niczego w Firestore ani pamięci trwałej przeglądarki, a otwarcie karty (także ponownie tego samego ula) SHALL resetować ją do „Stan ula i notatki”.

#### Scenario: Przełączenie bez zapisu
- **WHEN** użytkownik przełączy zakładkę „Matka” na „Ustawienia”
- **THEN** aplikacja nie zapisuje tego wyboru w Firestore ani `localStorage`

#### Scenario: Reset przy ponownym otwarciu karty
- **GIVEN** użytkownik zostawił kartę ula z aktywną zakładką „Matka”
- **WHEN** wróci do listy uli i otworzy ten sam ul ponownie
- **THEN** aktywna jest zakładka „Stan ula i notatki”

### Requirement: Dostępność, języki i responsywność zakładek
Przyciski zakładek SHALL być dostępne z klawiatury, SHALL mieć widoczny fokus, `aria-selected` zgodny z aktywną zakładką oraz obszar aktywacji co najmniej 44 px wysokości; pasek SHALL zawijać się na wąskim ekranie bez poziomego przepełnienia. Etykiety zakładek SHALL być przetłumaczone na PL i EN, a pasek i treść SHALL zachowywać czytelność w trybie ciemnym.

#### Scenario: Obsługa klawiatury i aria-selected
- **WHEN** użytkownik porusza się klawiaturą po pasku zakładek
- **THEN** aktywna zakładka ma `aria-selected="true"`, pozostałe mają `aria-selected="false"`
- **AND** Enter lub Space aktywują skupioną zakładkę przy widocznym fokusie

#### Scenario: Wąski ekran i tryb ciemny
- **WHEN** użytkownik otworzy kartę ula na ekranie 375px w trybie ciemnym
- **THEN** przyciski zakładek zawijają się w kilka wierszy bez wyjścia poza ekran
- **AND** aktywna i nieaktywne zakładki mają czytelny kontrast

#### Scenario: Angielskie etykiety zakładek
- **WHEN** język interfejsu jest angielski
- **THEN** zakładki mają etykiety angielskie, w tym „Hive status and notes”, „Queen” i „Settings”, przy zachowanych identyfikatorach pól danych
