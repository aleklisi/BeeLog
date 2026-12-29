# Spec Delta: Grupowe akcje w pasiece towarowej

## Purpose

Umożliwić wykonanie jednej czynności na wybranych ulach pasieki towarowej, zapisując osobną notatkę w każdym ulu i wspierając wspólne oraz indywidualne wartości czynności.

## ADDED Requirements

### Requirement: Wybór uli i akcji grupowej

Widok pasieki towarowej SHALL udostępniać grupowe akcje wyłącznie dla uli należących do tej pasieki. Lista SHALL domyślnie zaznaczać wszystkie aktywne ule i pozostawiać nieaktywne odznaczone. Użytkownik SHALL móc zmienić zaznaczenie każdego ula, a interfejs SHALL pokazywać liczbę wybranych uli. Bez wybranego ula zapis SHALL być niedostępny. Każde wykonanie SHALL dotyczyć jednego typu akcji i tworzyć osobną notatkę w każdym wybranym ulu.

#### Scenario: Aktywne ule są domyślnie zaznaczone

- **WHEN** użytkownik otwiera grupowe akcje w pasiece zawierającej aktywne i nieaktywne ule
- **THEN** aktywne ule są zaznaczone, a nieaktywne nie są zaznaczone
- **AND** licznik pokazuje liczbę zaznaczonych uli

#### Scenario: Użytkownik ogranicza zakres grupowej akcji

- **WHEN** użytkownik odznacza jeden z domyślnie zaznaczonych uli
- **THEN** licznik wybranych uli zmniejsza się o jeden
- **AND** po zatwierdzeniu notatki są zapisywane tylko w pozostałych wybranych ulach

#### Scenario: Pusta selekcja

- **WHEN** użytkownik odznaczy wszystkie ule
- **THEN** system blokuje rozpoczęcie zapisu i pokazuje komunikat wymagający wyboru co najmniej jednego ula

### Requirement: Grupowe karmienie

Formularz karmienia SHALL przyjmować wspólną datę, typ pokarmu, dodatnią ilość oraz jednostkę `l` albo `kg`, stosowane jednakowo do każdego wybranego ula. Po zatwierdzeniu system SHALL zapisać osobną notatkę karmienia w każdym wybranym ulu, zgodną z markerem `[BeeLog karmienie v1]` i tagiem `karmienie`. Niepoprawna ilość SHALL blokować całą partię przed rozpoczęciem zapisów.

#### Scenario: Ta sama porcja dla wybranych uli

- **WHEN** użytkownik wybiera trzy ule i zapisuje karmienie `5 l` syropu 3:2
- **THEN** w każdym z trzech uli powstaje osobna notatka z tą samą datą, typem, ilością i jednostką
- **AND** każda notatka używa markera `[BeeLog karmienie v1]` i tagu `karmienie`

#### Scenario: Niepoprawna porcja nie rozpoczyna partii

- **WHEN** ilość karmienia jest równa zero lub ujemna
- **THEN** formularz pokazuje błąd walidacji i zachowuje wprowadzone dane
- **AND** nie powstaje żadna notatka z tej próby

### Requirement: Grupowy Zsypaniec

Akcja Zsypaniec SHALL zapisywać osobną notatkę typu Zsypaniec w każdym wybranym ulu. SHALL NOT wymagać wskazania ula źródłowego ani docelowego.

#### Scenario: Zsypaniec zapisany per ul

- **WHEN** użytkownik zatwierdza Zsypaniec dla dwóch wybranych uli
- **THEN** w każdym ulu powstaje dokładnie jedna nowa notatka akcji z typem Zsypaniec
- **AND** notatki zawierają wspólną datę i autora bieżącego użytkownika

### Requirement: Grupowe pobranie pyłku z ilością per ul

Formularz pobrania pyłku SHALL przyjmować wspólną datę oraz dodatnią ilość w gramach osobno dla każdego wybranego ula. Przed rozpoczęciem zapisów każda ilość SHALL przejść walidację. System SHALL utworzyć osobną notatkę w każdym ulu z markerem `[BeeLog pylek v1]`, polem `pollenCollection == true` i tagiem `pylek`.

#### Scenario: Różne ilości pyłku dla uli

- **WHEN** użytkownik zapisuje pobranie pyłku `120 g` dla ula A i `85 g` dla ula B
- **THEN** notatka ula A zawiera `120 g`, a notatka ula B zawiera `85 g`
- **AND** obie notatki zawierają wspólną datę, marker `[BeeLog pylek v1]`, flagę `pollenCollection == true` i tag `pylek`

#### Scenario: Brak ilości w jednym ulu blokuje partię

- **WHEN** ilość dla dowolnego wybranego ula jest pusta, zerowa lub ujemna
- **THEN** formularz wskazuje pole tego ula
- **AND** nie rozpoczyna zapisu notatek dla żadnego ula

### Requirement: Grupowy zabieg leczenia

Formularz leczenia SHALL przyjmować jeden wspólny rodzaj zabiegu i wszystkie właściwe dla niego wspólne parametry, w tym datę lub zakres dat oraz ilość środka, gdy jest wymagana przez wybrany rodzaj. System SHALL zapisać osobną notatkę w każdym wybranym ulu z markerem `[BeeLog leczenie v1]`, polem `varroaTreatment == true` i tagiem `leczenie`. Walidacja SHALL zakończyć się przed rozpoczęciem dowolnego zapisu.

#### Scenario: Ten sam zabieg w całej grupie

- **WHEN** użytkownik zapisuje prawidłowy zabieg sublimacji kwasu szczawiowego dla trzech uli
- **THEN** w każdym ulu powstaje osobna notatka z identycznym rodzajem zabiegu, datą i ilością
- **AND** każda notatka zawiera marker `[BeeLog leczenie v1]`, `varroaTreatment == true` i tag `leczenie`

#### Scenario: Niepoprawny zakres dat

- **WHEN** użytkownik poda datę końcową wcześniejszą niż początkowa
- **THEN** formularz wskazuje błąd zakresu i nie tworzy notatek w żadnym ulu

### Requirement: Grupowy odkład bez matki z liczbą ramek per ul

Akcja odkładu bez matki SHALL przyjmować datę wspólną oraz dodatnią całkowitą liczbę ramek osobno dla każdego wybranego ula. System SHALL zapisać notatkę akcji ula dla każdego wybranego ula z odpowiednią indywidualną liczbą ramek.

#### Scenario: Różna liczba ramek w odkładach

- **WHEN** użytkownik zapisuje odkład bez matki z 3 ramkami dla ula A i 5 ramkami dla ula B
- **THEN** każdy ul otrzymuje osobną notatkę z właściwą dla niego liczbą ramek
- **AND** notatki zawierają marker `[BeeLog akcja ula]`, typ akcji, wspólną datę i autora

#### Scenario: Niepoprawna liczba ramek

- **WHEN** liczba ramek dla dowolnego wybranego ula nie jest liczbą całkowitą większą lub równą 1
- **THEN** formularz wskazuje pole ula z błędem i nie rozpoczyna żadnego zapisu

### Requirement: Grupowe ścinanie mateczników i miodobranie

Akcja ścinania mateczników SHALL zapisywać osobną notatkę akcji w każdym wybranym ulu. Miodobranie SHALL przyjmować dodatnią całkowitą liczbę ramek osobno dla każdego wybranego ula i zapisywać osobną notatkę z tą wartością. Obie akcje SHALL używać markera `[BeeLog akcja ula]`, wspólnej daty i autora bieżącego użytkownika.

#### Scenario: Grupowe ścinanie mateczników

- **WHEN** użytkownik zatwierdza ścinanie mateczników dla dwóch uli
- **THEN** każdy ul otrzymuje osobną notatkę z typem „Ścinanie mateczników”, wspólną datą i autorem

#### Scenario: Różne liczby ramek miodobrania

- **WHEN** użytkownik zapisuje miodobranie z 4 ramkami dla ula A i 7 ramkami dla ula B
- **THEN** każda notatka zawiera właściwą liczbę ramek dla swojego ula
- **AND** obie notatki zawierają marker `[BeeLog akcja ula]`, typ „Miodobranie”, wspólną datę i autora

### Requirement: Niezależne wyniki zapisów i ponawianie błędów

System SHALL zapisywać notatki niezależnie per ul i SHALL raportować wynik dla każdego wybranego ula. Błąd zapisu jednego ula SHALL NOT blokować ani wycofywać udanych zapisów pozostałych uli. Ponowienie SHALL obejmować wyłącznie ule, których zapis się nie powiódł, bez tworzenia duplikatów notatek już zapisanych.

#### Scenario: Częściowy błąd zapisu

- **WHEN** zapisy dla dwóch uli się powiodą, a zapis dla trzeciego zakończy się błędem
- **THEN** interfejs pokazuje dwa sukcesy i błąd trzeciego ula
- **AND** udane notatki pozostają zapisane
- **AND** użytkownik może ponowić zapis wyłącznie dla ula z błędem

#### Scenario: Ponowienie nie dubluje sukcesów

- **WHEN** użytkownik ponawia zapis po częściowym błędzie i zapis błędnego ula się powiedzie
- **THEN** powstaje jedna notatka w tym ulu
- **AND** w pozostałych ulach nie powstają dodatkowe notatki

### Requirement: Dostępność i lokalizacja grupowych akcji

Nowe etykiety, formularze, walidacje, wyniki i akcje ponowienia SHALL być dostępne po polsku i angielsku. Formularz SHALL być obsługiwany klawiaturą, pokazywać widoczny fokus, spełniać istniejące standardy komponentów oraz pozostawać czytelny w motywie ciemnym i na wąskim ekranie.

#### Scenario: Zmiana języka

- **WHEN** użytkownik zmienia język interfejsu w trakcie pracy z grupowymi akcjami
- **THEN** etykiety, komunikaty walidacji i podsumowanie wyników wyświetlają się w wybranym języku

#### Scenario: Obsługa klawiaturą i wąski ekran

- **WHEN** użytkownik obsługuje checklistę i formularz klawiaturą na wąskim ekranie
- **THEN** może zmienić wybór, uzupełnić wymagane pola i zatwierdzić akcję z widocznym fokusem
- **AND** lista oraz formularz pozostają dostępne do przewijania bez wychodzenia poza ekran
