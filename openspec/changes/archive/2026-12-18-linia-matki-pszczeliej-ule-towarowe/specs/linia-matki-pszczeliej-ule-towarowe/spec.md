# Linia matki pszczeliej w ulach towarowych — specyfikacja

## Purpose

Umożliwia przypisanie do uła towarowego linii matki pszczelnej: wybór z listy ras/linii skonfigurowanych w Ustawieniach (`breedLines`) lub wpisanie własnej wartości, oraz wyświetlanie wybranej linii na karcie uła w pasieczysku towarowym.

## ADDED Requirements

### Requirement: Źródło linii matki z ustawień

System SHALL udostępniać w modalu tworzenia uła towarowego selektor linii matki pszczelnej, którego opcje pochodzą z istniejącego ustawienia `breedLines` (Rasy i linie matek pszczelich w Ustawieniach → Trutowiska). Selektor SHALL zawierać opcję „Własna linia”, po wybraniu której pojawia się pole tekstowe do wpisania dowolnej wartości.

#### Scenario: Opcje linii z ustawień w selektorze
- **GIVEN** w Ustawieniach skonfigurowano linie matek: „Carnianska”, „Buckfast”
- **WHEN** użytkownik otwiera modal tworzenia nowego uła towarowego
- **THEN** selektor linii matki zawiera opcje „Carnianska” i „Buckfast” oraz opcję „Własna linia”

### Requirement: Własna linia matki

Użytkownik SHALL móc wpisać własną linię matki pszczelnej, gdy wybierze opcję „Własna linia”. Wpisana wartość SHALL być zapisywana jako linia matki uła.

#### Scenario: Zapis własnej linii matki
- **WHEN** użytkownik wybierze „Własna linia”, wpisze „Lokalna linia A” i utworzy ulę towarową
- **THEN** nowy ul ma zapisane `queen.breedLine = "Lokalna linia A"` i karta uła wyświetla „Linia: Lokalna linia A”

### Requirement: Walidacja własnej linii

Gdy użytkownik wybierze opcję „Własna linia”, pole tekstowe SHALL być wymagane; pusta wartość po trimie SHALL blokować zapis z komunikatem błędu.

#### Scenario: Pusta własna linia blokuje zapis
- **WHEN** użytkownik wybierze „Własna linia”, pozostawi pole puste i spróbuje utworzyć ulę
- **THEN** formularz wyświetla komunikat błędu przy polu linii matki
- **AND** żaden nowy ul nie zostaje utworzony

### Requirement: Wyświetlanie linii matki na karcie uła towarowego

Karta uła towarowego w pasieczysku SHALL wyświetlać linię matki pszczelnej obok istniejącej informacji o opalitku, gdy pole `queen.breedLine` nie jest puste.

#### Scenario: Wyświetlanie linii na karcie uła
- **GIVEN** ul towarowy ma `queen.breedLine = "Carnianska"`
- **WHEN** użytkownik otwiera kartę uła w pasieczysku towarowym
- **THEN** na karcie widoczna jest informacja o linii matki, np. „Linia: Carnianska”

#### Scenario: Brak linii — nic nie wyświetla
- **GIVEN** ul towarowy ma pustą lub brak pola `queen.breedLine`
- **WHEN** użytkownik otwiera kartę uła
- **THEN** sekcja linii matki nie jest wyświetlana na karcie

### Requirement: Edycja linii matki na istniejącym ulu

Użytkownik SHALL móc zmienić linię matki na już istniejącym ulu towarowym przez istniejący mechanizm edycji pól uła (`UpdateHiveField`, pole `queen.breedLine`).

#### Scenario: Zmiana linii na istniejącym ulu
- **GIVEN** ul towarowy ma `queen.breedLine = "Carnianska"`
- **WHEN** użytkownik edytuje ulę i zmienia linię na „Buckfast”, a następnie zapisuje
- **THEN** ul ma `queen.breedLine = "Buckfast"`

### Requirement: Dekodowanie brakującego pola w istniejących ulach

Brak pola `queen.breedLine` w istniejących dokumentach uli towarowych SHALL dekodować się do napisu pustego bez migracji danych i bez błędu.

#### Scenario: Stary ul bez pola linii matki
- **GIVEN** istniejący dokument uła towarowego nie zawiera pola `queen.breedLine`
- **WHEN** aplikacja wczytuje ulę
- **THEN** ul dekoduje się poprawnie z `queen.breedLine = ""` i karta nie wyświetla linii matki

### Requirement: Brak nowych kolekcji i reguł

Zmiana SHALL NOT wymagać nowych kolekcji, dokumentów, indeksów ani modyfikacji `firestore.rules`; zapis odbywa się przez istniejące ścieżki `jsCreateHive` i `jsUpdateHive`/`UpdateHiveField`.

#### Scenario: Brak nowych ścieżek zapisu
- **WHEN** użytkownik tworzy ulę towarową z linią matki lub zmienia linię na istniejącym ulu
- **THEN** zapis odbywa się przez istniejące ścieżki (`jsCreateHive` / `jsUpdateHive`/`UpdateHiveField`)
- **AND** nie tworzone są nowe kolekcje, dokumenty ani indeksy w Firestore, a `firestore.rules` pozostaje bez zmian

### Requirement: Dostępność, języki i tryb ciemny

Wszystkie nowe etykiety, selektory, pola, komunikaty błędów i walidacji SHALL być przetłumaczone na język polski i angielski, SHALL wspierać tryb jasny i ciemny oraz nawigację z klawiatury z czytelnym fokusem i obszarem aktywacji co najmniej 44 px.

#### Scenario: Przełączanie języka
- **WHEN** użytkownik zmieni język na angielski
- **THEN** etykiety selektora linii matki, opcja własna i komunikaty walidacji są po angielsku

### Requirement: Testy akceptacyjne

Wszystkie kluczowe przepływy SHALL być pokryte testami Elm i E2E zgodnie z `tasks.md`.

#### Scenario: Tworzenie uła z linią z listy
- **WHEN** użytkownik tworzy ulę towarową i wybiera linię z listy `breedLines`
- **THEN** linia jest zapisana w `queen.breedLine` i wyświetlana na karcie uła

#### Scenario: Tworzenie uła z własną linią
- **WHEN** użytkownik wybiera „Własna linia”, wpisuje wartość i tworzy ulę
- **THEN** własna linia jest zapisana i wyświetlana na karcie uła

#### Scenario: Pusta własna linia blokuje zapis
- **WHEN** użytkownik wybiera „Własna linia”, pozostawia pole puste i próbuje zapisać
- **THEN** formularz wyświetla błąd walidacji i ul nie jest tworzony

#### Scenario: Wyświetlanie linii na karcie uła
- **GIVEN** ul ma `queen.breedLine` ustawione
- **WHEN** użytkownik otwiera kartę uła w pasieczysku towarowym
- **THEN** linia matki jest wyświetlana obok opalitka
- **GIVEN** ul ma pusty `queen.breedLine`
- **WHEN** użytkownik otwiera kartę uła
- **THEN** sekcja linii matki nie jest wyświetlana

#### Scenario: Zmiana linii na istniejącym ulu
- **WHEN** użytkownik edytuje istniejącą ulę towarową i zmienia `queen.breedLine`
- **THEN** nowa linia jest zapisywana po zatwierdzeniu

#### Scenario: Stary ul bez pola linii matki
- **GIVEN** istniejący dokument uła nie zawiera `queen.breedLine`
- **WHEN** aplikacja wczytuje ulę
- **THEN** dekodowanie kończy się sukcesem z `queen.breedLine = ""`
