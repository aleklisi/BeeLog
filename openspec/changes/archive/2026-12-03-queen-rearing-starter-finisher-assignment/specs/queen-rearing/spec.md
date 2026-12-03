# Spec Delta: Niezależne przypisywanie startera i finishera z obsługą konfliktów i danymi pod Trello

## ADDED Requirements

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
