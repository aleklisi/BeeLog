# queen-line-daily-availability Specification

## Purpose
Podwidok modułu hodowli matek prezentujący szacowaną dzienną dostępność matek nieunasiennionych `(N)` oraz unasiennionych `(UNC)` w podziale na linie hodowlane, z zakresem dat (domyślnie 30 dni, maks. 120 dni), filtrem wielu linii, rozwijanymi szczegółami serii oraz opcjonalnym eksportem CSV.

## Requirements

### Requirement: Widok dostępności matek i domyślny zakres dat
Moduł hodowli matek SHALL udostępniać podwidok `QueenAvailabilityView` otwierany z nagłówka widoku Hodowli matek. Widok SHALL domyślnie prezentować dzień bieżący i kolejne 29 dni według lokalnej daty aplikacji.

#### Scenario: Otwarcie widoku dostępności
- **WHEN** użytkownik wybierze akcję „Dostępność matek” w widoku Hodowli matek
- **THEN** aplikacja otwiera `QueenAvailabilityView` z zakresem od dnia bieżącego do dnia bieżącego powiększonego o 29 dni
- **AND** tabela pokazuje wyłącznie dni z tego zakresu, które nie są wcześniejsze niż dzień bieżący

#### Scenario: Powrót do listy serii
- **WHEN** użytkownik wybierze powrót w widoku dostępności matek
- **THEN** aplikacja wraca do listy serii hodowlanych, zachowując dotychczasowe filtry listy serii

### Requirement: Zmiana i walidacja zakresu dat
Widok SHALL pozwalać na zmianę początku i końca zakresu oraz SHALL ograniczać zakres do maksymalnie 120 dni łącznie. Daty SHALL być lokalnymi stringami `YYYY-MM-DD`.

#### Scenario: Zmiana zakresu w dozwolonych granicach
- **WHEN** użytkownik ustawi początek i koniec zakresu mieszczące się w limicie 120 dni
- **THEN** tabela przelicza się dla nowego zakresu bez przeładowania strony
- **AND** wiersze są sortowane rosnąco po dacie

#### Scenario: Przekroczenie limitu 120 dni
- **WHEN** użytkownik spróbuje ustawić zakres dłuższy niż 120 dni
- **THEN** aplikacja ogranicza koniec zakresu do 120. dnia albo pokazuje walidację uniemożliwiającą zapis zbyt długiego zakresu
- **AND** nie powstaje zakres częściowo zastosowany

#### Scenario: Koniec zakresu przed początkiem
- **WHEN** użytkownik ustawi koniec zakresu wcześniejszy niż początek
- **THEN** aplikacja normalizuje koniec do początku i prezentuje jednoznaczny stan bez błędu działania

#### Scenario: Zakres w całości przeszły
- **WHEN** użytkownik ustawi zakres, którego wszystkie dni są wcześniejsze niż dzień bieżący
- **THEN** widok pokazuje pusty stan informujący o braku przyszłych terminów w wybranym zakresie

### Requirement: Wyliczanie liczby matek nieunasiennionych (N)
Dla każdej uwzględnionej serii aplikacja SHALL wyliczać datę `(N)` jako oczekiwaną datę wygryzienia. Podstawą SHALL być zapisane `emergenceAt`, a w razie jego braku `graftedAt` powiększone o `emergenceDay` serii.

#### Scenario: Seria z zapisaną datą wygryzienia
- **WHEN** seria ma niepuste `emergenceAt` i nie jest zakończona
- **THEN** jej liczba matek `(N)` jest prezentowana w wierszu daty równej `emergenceAt`

#### Scenario: Seria bez zapisanej daty wygryzienia
- **WHEN** seria ma puste `emergenceAt`, ale poprawne `graftedAt` i `emergenceDay`
- **THEN** aplikacja wylicza datę `(N)` przez dodanie `emergenceDay` dni kalendarzowych do `graftedAt`
- **AND** wynik jest lokalnym stringiem `YYYY-MM-DD` bez przeliczeń UTC

#### Scenario: Seria bez możliwej do wyliczenia daty
- **WHEN** seria nie ma ani `emergenceAt`, ani poprawnego `graftedAt`
- **THEN** seria nie jest pokazywana w tabeli i nie powoduje błędu widoku

### Requirement: Wyliczanie liczby matek unasiennionych (UNC)
Dla każdej uwzględnionej serii aplikacja SHALL wyliczać datę `(UNC)` jako datę `(N)` powiększoną o `hatchingToMatingDays` z ustawień użytkownika. Jeżeli brak jest daty `(N)`, ale istnieje `isolationAt`, aplikacja SHALL użyć `isolationAt` powiększonego o `hatchingToMatingDays`.

#### Scenario: Seria z datą wygryzienia i ustawieniem liczby dni do unasiennienia
- **WHEN** seria ma datę `(N)` i użytkownik ma ustawione `hatchingToMatingDays` na 10 dni
- **THEN** liczba matek `(UNC)` jest prezentowana w wierszu daty `(N)` powiększonej o 10 dni kalendarzowych

#### Scenario: Fallback na datę izolacji
- **WHEN** seria nie ma daty `(N)`, ale ma poprawne `isolationAt`
- **THEN** aplikacja wylicza datę `(UNC)` jako `isolationAt` powiększone o `hatchingToMatingDays`

#### Scenario: Zmiana ustawienia dni do unasiennienia
- **WHEN** użytkownik zmieni `hatchingToMatingDays` w ustawieniach i ponownie otworzy widok dostępności
- **THEN** daty `(UNC)` są przeliczone na podstawie nowej wartości
- **AND** zapisane daty serii (`emergenceAt`, `isolationAt`) nie są modyfikowane

### Requirement: Liczniki matek i pomijanie serii zakończonych
Liczba matek przypisana do serii SHALL być pierwszą dostępną wartością w kolejności: `graftCount`, `acceptedCount`, `emergedCount`. Aplikacja SHALL pomijać serie o statusie `ZAKONCZONA` i SHALL prezentować liczby jako planowane/oczekiwane, bez śledzenia śmiertelności.

#### Scenario: Priorytet licznika graftCount
- **WHEN** seria ma `graftCount` większy od zera oraz zapisane `acceptedCount` i `emergedCount`
- **THEN** do dostępności używana jest wartość `graftCount`

#### Scenario: Fallback na acceptedCount
- **WHEN** seria ma `graftCount` równy zero lub brak, ale ma zapisane `acceptedCount`
- **THEN** do dostępności używana jest wartość `acceptedCount`

#### Scenario: Fallback na emergedCount
- **WHEN** seria nie ma użytecznego `graftCount` ani `acceptedCount`, ale ma zapisane `emergedCount`
- **THEN** do dostępności używana jest wartość `emergedCount`

#### Scenario: Pominięcie serii zakończonej
- **WHEN** seria ma status `ZAKONCZONA`
- **THEN** nie jest uwzględniana w żadnym wierszu dostępności

#### Scenario: Prezentacja wartości planowanej
- **WHEN** użytkownik widzi liczbę matek w tabeli
- **THEN** interfejs oznacza ją jako planowaną/oczekiwaną, a nie jako potwierdzoną liczbę żywych matek

### Requirement: Grupowanie, tabela i szczegóły serii
Widok SHALL grupować dostępność po dniu i prezentować kolumny: data, linia, liczba `(N)`, liczba `(UNC)` oraz suma. Wiersz dnia SHALL być rozwijany, a szczegóły SHALL pokazywać serie składające się na liczby.

#### Scenario: Widok tabeli dla dnia z wieloma liniami
- **WHEN** w danym dniu występują serie z więcej niż jedną linią
- **THEN** tabela pokazuje osobny wiersz dla każdej linii w tym dniu
- **AND** suma wiersza jest równa `(N) + (UNC)` dla tej linii i dnia

#### Scenario: Rozwinięcie szczegółów dnia
- **WHEN** użytkownik rozwinie wiersz dnia
- **THEN** widzi listę serii tworzących liczby, z numerem serii, statusem, numerem ula reproduktorki oraz użytym terminem i licznikiem

#### Scenario: Ponowne zwinięcie szczegółów
- **WHEN** użytkownik zwinie rozwinięty wiersz dnia
- **THEN** szczegóły są ukryte, a wartości liczbowe pozostają bez zmian

#### Scenario: Sortowanie w obrębie dnia
- **WHEN** w jednym dniu występuje kilka linii
- **THEN** wiersze są uporządkowane rosnąco po etykiecie linii

### Requirement: Filtr linii hodowlanych
Widok SHALL udostępniać wielokrotny wybór linii hodowlanych. Brak zaznaczonych linii SHALL oznaczać wszystkie linie. Filtr SHALL działać łącznie z zakresem dat i nie może modyfikować danych serii.

#### Scenario: Domyślnie wszystkie linie
- **WHEN** użytkownik otworzy widok dostępności po raz pierwszy
- **THEN** filtr linii jest pusty i tabela pokazuje wszystkie linie z wybranego zakresu

#### Scenario: Wybór wielu linii
- **WHEN** użytkownik zaznaczy dwie lub więcej linii
- **THEN** tabela pokazuje wyłącznie wiersze należące do zaznaczonych linii

#### Scenario: Odznaczenie wszystkich linii
- **WHEN** użytkownik odznaczy wszystkie wcześniej wybrane linie
- **THEN** tabela ponownie pokazuje wszystkie linie

#### Scenario: Brak wyników dla filtra
- **WHEN** wybrane linie nie mają serii w zakresie dat
- **THEN** widok pokazuje pusty stan z informacją o braku dostępności dla wybranych linii
- **AND** udostępnia akcję wyczyszczenia filtra

### Requirement: Pusty stan i ukrywanie dat przeszłych
Widok SHALL ukrywać daty wcześniejsze niż dzień bieżący i SHALL rozróżniać pusty stan wynikający z braku serii, filtra oraz zakresu przeszłego.

#### Scenario: Brak serii w zakresie
- **WHEN** w wybranym przyszłym zakresie nie ma żadnej uwzględnianej serii
- **THEN** widok pokazuje komunikat o braku zaplanowanych matek w tym zakresie

#### Scenario: Część zakresu jest przeszła
- **WHEN** zakres obejmuje dni przeszłe i przyszłe
- **THEN** tabela pokazuje wyłącznie dni od dnia bieżącego wzwyż

#### Scenario: Brak błędów przy pustych danych
- **WHEN** moduł hodowli matek nie ma żadnych serii ani reproduktorek
- **THEN** widok otwiera się poprawnie i pokazuje pusty stan bez błędów działania

### Requirement: Spójność czasu i strefy czasowej
Wyliczanie i porównywanie dat SHALL odbywać się na lokalnych stringach `YYYY-MM-DD` przy użyciu istniejących helperów kalendarzowych. Aplikacja SHALL NOT tworzyć dat przez konwersję do UTC, która mogłaby przesunąć dzień.

#### Scenario: Brak przesunięcia dnia przy zmianie strefy
- **WHEN** użytkownik w strefie czasowej innej niż UTC otworzy widok dostępności
- **THEN** data `(N)` i `(UNC)` odpowiada lokalnemu dniowi kalendarzowemu zapisanemu w serii
- **AND** dzień nie jest przesuwany o jeden wskutek konwersji UTC

#### Scenario: Poprawny format daty w tabeli
- **WHEN** tabela prezentuje datę
- **THEN** data ma format `YYYY-MM-DD` zgodny z pozostałymi widokami hodowli matek

### Requirement: Opcjonalny eksport CSV zestawienia
Widok SHALL umożliwiać opcjonalny eksport widocznego zestawienia do CSV przez współdzielony mechanizm CSV, jeżeli jest dostępny w aplikacji. Eksport SHALL obejmować wyłącznie przyszłe wiersze po zastosowaniu zakresu dat i filtra linii.

#### Scenario: Eksport widocznego zestawienia
- **WHEN** użytkownik wybierze eksport CSV, a w tabeli są widoczne wiersze
- **THEN** aplikacja pobiera plik CSV z nagłówkami w aktywnym języku i wierszami zgodnymi z bieżącym filtrem i zakresem

#### Scenario: Brak widocznych wierszy
- **WHEN** użytkownik wybierze eksport CSV, a tabela jest pusta
- **THEN** aplikacja nie tworzy pliku z samymi nagłówkami i informuje o braku danych do eksportu

### Requirement: Dostępność interfejsu, i18n i tryb ciemny
Widok dostępności SHALL być czytelny w trybie jasnym i ciemnym (`dark:`), w pełni przetłumaczony na aktywny język, obsługiwany klawiaturą i wygodny na ekranach dotykowych.

#### Scenario: Widok w trybie ciemnym
- **WHEN** użytkownik korzysta z trybu ciemnego
- **THEN** nagłówki, tabela, rozwinięcia i komunikaty pustego stanu mają czytelny kontrast i widoczne stany fokusu

#### Scenario: Widok w języku angielskim
- **WHEN** aktywnym językiem jest angielski
- **THEN** wszystkie etykiety, nagłówki kolumn, komunikaty i akcje widoku są wyświetlane po angielsku

#### Scenario: Obsługa klawiaturą
- **WHEN** użytkownik porusza się klawiaturą po filtrach i wierszach tabeli
- **THEN** fokus jest widoczny, a rozwinięcie wiersza można aktywować klawiszem Enter lub Space

#### Scenario: Układ mobilny
- **WHEN** widok jest otwarty na wąskim ekranie
- **THEN** tabela lub jej lista wierszy pozostaje czytelna, a kontrolki zakresu i filtra są dostępne dotykowo bez nakładania się

### Requirement: Testy wyliczeń i nawigacji
Zmiana SHALL być pokryta testami jednostkowymi wyliczeń oraz testem E2E nawigacji i filtra.

#### Scenario: Testy jednostkowe wyliczeń
- **WHEN** uruchomione są testy jednostkowe hodowli matek
- **THEN** pokrywają domyślny zakres 30 dni, limit 120 dni, wyliczanie `(N)` i `(UNC)`, fallback liczników, pomijanie serii zakończonych oraz filtrowanie po wielu liniach

#### Scenario: Test E2E filtra
- **WHEN** uruchomiony jest test E2E widoku dostępności
- **THEN** test otwiera widok z Hodowli matek, zmienia zakres, wybiera linie, rozwija szczegóły serii i wraca do listy serii
