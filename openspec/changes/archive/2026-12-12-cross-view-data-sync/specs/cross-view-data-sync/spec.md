# Spec Delta: Spójność danych między widokami

## Purpose
Gwarantuje, że dane pasiek są spójne we wszystkich widokach BeeLog i aktualizują się bez przeładowania strony po każdej zmianie oraz po aktualizacji z Firestore.

## ADDED Requirements

### Requirement: Natychmiastowa propagacja mutacji między widokami
Po zaakceptowaniu zmiany danych pasiek aplikacja SHALL natychmiast zaktualizować wszystkie wycinki modelu i widoki korzystające z tych danych, bez przeładowania strony i bez ręcznego odświeżania.

#### Scenario: Powrót z ulika do trutowiska pokazuje nowy stan
- **GIVEN** użytkownik otworzył ulik weselny z listy trutowiska i zmienił jego stan
- **WHEN** użytkownik wróci do listy trutowiska
- **THEN** lista pokazuje nowy stan ulika natychmiast
- **AND** strona nie została przeładowana
- **AND** użytkownik nie musi odświeżać widoku ani czekać na ponowne wejście

#### Scenario: Powrót z ula towarowego do pasieczyska pokazuje nowe dane
- **GIVEN** użytkownik edytował nazwę lub konfigurację ula towarowego
- **WHEN** użytkownik wróci do listy uli w pasieczysku
- **THEN** karta ula pokazuje zapisane wartości
- **AND** widok nie pokazuje wcześniejszej kopii danych

#### Scenario: Nowa notatka jest widoczna w powiązanych widokach
- **GIVEN** użytkownik dodał notatkę do ula
- **WHEN** notatka zostanie zaakceptowana lokalnie
- **THEN** karta ula pokazuje ją na liście notatek
- **AND** liczniki i alerty zależne od notatek są przeliczone bez przeładowania strony

#### Scenario: Usunięcie i przeniesienie aktualizują oba widoki
- **WHEN** użytkownik usunie ul lub przeniesie ulik do innego pasieczyska
- **THEN** lista źródłowa i lista docelowa pokazują aktualny skład natychmiast
- **AND** liczniki obu pasieczysk są zaktualizowane

### Requirement: Aktualizacja widoków pochodnych
Aplikacja SHALL przeliczać dane pochodne po każdej zmianie danych pasiek: podsumowania kart pasieczysk, liczniki stanów, oznaczenia wymagające uwagi, listę To-Do oraz metryki widoku Performance.

#### Scenario: Karta pasieczyska aktualizuje liczniki stanów
- **GIVEN** trutowisko ma uliki w różnych stanach
- **WHEN** użytkownik zmieni stan jednego ulika
- **THEN** karta trutowiska pokazuje nowe liczniki stanów bez odświeżania
- **AND** suma ulików pozostaje spójna z listą ulików

#### Scenario: Oznaczenie wymagające uwagi reaguje na zmianę stanu
- **WHEN** zmiana stanu ulika powoduje lub usuwa warunek wymagający uwagi
- **THEN** oznaczenie na liście ulików i na karcie pasieczyska zmienia się natychmiast

#### Scenario: To-Do odzwierciedla zmianę danych bez przeładowania
- **GIVEN** użytkownik ma otwartą listę To-Do lub licznik w menu
- **WHEN** zmiana danych tworzy lub usuwa pozycję To-Do
- **THEN** lista i licznik aktualizują się bez odświeżania strony

#### Scenario: Performance przelicza metryki po zmianie danych
- **GIVEN** użytkownik ma otwarty widok Performance
- **WHEN** zmienią się dane pasiek wpływające na metryki okresu
- **THEN** metryki i tabele pokazują nowe wartości bez ponownego otwierania widoku
- **AND** widok nie wykonuje nowych odczytów Firestore z powodu samego przeliczenia

### Requirement: Wejście w widok nie pokazuje nieaktualnego cache
Przy wejściu w widok aplikacja SHALL korzystać z bieżącego modelu i świeżych danych; jeżeli dane nie są jeszcze potwierdzone przez aktywny listener, widok SHALL pokazać stan ładowania zamiast nieaktualnych wartości jako aktualnych.

#### Scenario: Wejście w listę po zmianie w szczegółach
- **GIVEN** użytkownik zmienił dane w karcie szczegółów
- **WHEN** otworzy listę nadrzędną lub widok pochodny
- **THEN** widok renderuje bieżący stan z modelu od pierwszego renderu

#### Scenario: Brak potwierdzonych danych nie jest pokazywany jako aktualny
- **GIVEN** widok wymaga danych, których nie ma jeszcze w potwierdzonym stanie
- **WHEN** użytkownik otworzy ten widok
- **THEN** widok pokazuje stan ładowania lub pusty stan z komunikatem
- **AND** nie prezentuje nieaktualnych wartości jako bieżących

#### Scenario: Deep link do szczegółów używa aktualnego rekordu
- **WHEN** użytkownik otworzy ul lub ulik przez link NFC lub deep link po zmianie jego danych
- **THEN** karta szczegółów pokazuje aktualne dane rekordu bez odświeżania strony

### Requirement: Reakcja na zmiany z Firestore w otwartym widoku
Otwarty widok SHALL aktualizować się na podstawie snapshotów Firestore, w tym zmian wykonanych w innej karcie lub przez innego uprawnionego użytkownika, bez przeładowania strony.

#### Scenario: Zdalna zmiana aktualizuje otwartą listę
- **GIVEN** użytkownik ma otwartą listę ulików
- **WHEN** dokument ulika zmieni się poza tym widokiem
- **THEN** lista pokazuje nowe dane po otrzymaniu snapshotu
- **AND** nie jest wymagane ręczne odświeżenie

#### Scenario: Zdalna notatka pojawia się w karcie ula
- **GIVEN** użytkownik ma otwartą kartę ula
- **WHEN** inny uprawniony użytkownik doda notatkę do tego ula
- **THEN** nowa notatka pojawia się na liście notatek bez przeładowania strony

#### Scenario: Zmiana poza otwartym widokiem jest widoczna po wejściu
- **GIVEN** dane zmieniły się, gdy dany widok nie był otwarty
- **WHEN** użytkownik wejdzie w ten widok
- **THEN** widok pobiera lub otrzymuje aktualny stan i nie pozostaje przy starej kopii

### Requirement: Optymistyczna aktualizacja z wycofaniem błędu
Zmiana SHALL być widoczna natychmiast po akceptacji lokalnej; jeżeli zapis do Firestore się nie powiedzie, aplikacja SHALL pokazać błąd i przywrócić ostatni potwierdzony stan lub wymusić ponowną synchronizację.

#### Scenario: Błąd zapisu przywraca poprzedni stan
- **GIVEN** użytkownik zmienił pole ula
- **WHEN** zapis do Firestore zakończy się błędem
- **THEN** aplikacja pokazuje komunikat błędu
- **AND** pole wraca do ostatniego potwierdzonego stanu
- **AND** powiązane widoki również pokazują ten przywrócony stan

#### Scenario: Błąd zapisu nie zostawia sprzecznych liczników
- **GIVEN** zmiana wpłynęłaby na liczniki lub alerty
- **WHEN** zapis się nie powiedzie
- **THEN** liczniki i alerty wracają do stanu spójnego z przywróconymi danymi

#### Scenario: Ponowna próba po błędzie działa
- **WHEN** użytkownik ponowi zapis po błędzie
- **THEN** zmiana zostaje zapisana, a widoki pokazują nowy stan bez przeładowania strony

### Requirement: Brak przeładowania i zachowanie kontekstu widoku
Aktualizacje między widokami SHALL odbywać się bez przeładowania strony, bez utraty filtrów i bez przenoszenia fokusu poza element, z którego korzysta użytkownik.

#### Scenario: Nawigacja nie powoduje przeładowania dokumentu
- **WHEN** użytkownik przechodzi między listą, kartą szczegółów i widokiem pochodnym po zmianie danych
- **THEN** dokument strony nie jest przeładowywany
- **AND** aktywne filtry listy pozostają zachowane
- **AND** fokus klawiatury pozostaje w logicznym miejscu

#### Scenario: Aktywna paginacja zachowuje spójność
- **GIVEN** lista uli lub ulików ma wczytaną więcej niż jedną stronę
- **WHEN** zmianie ulegnie element z wczytanej strony
- **THEN** element aktualizuje się w miejscu, bez resetowania paginacji
- **AND** licznik „Pokaż więcej” pozostaje spójny z aktualnym stanem

### Requirement: Ograniczony koszt subskrypcji
Aplikacja SHALL utrzymywać najwyżej jeden listener dla tego samego zapytania i SHALL zwalniać listenery widoków, które nie są już aktywne, nie tworząc globalnych subskrypcji wszystkich danych.

#### Scenario: Brak duplikatów listenerów
- **WHEN** użytkownik wielokrotnie wejdzie w ten sam widok
- **THEN** dla danego zapytania działa jedna subskrypcja
- **AND** poprzednia subskrypcja została zwolniona

#### Scenario: Wyjście z widoku zwalnia jego listener
- **WHEN** użytkownik opuści widok listy
- **THEN** listener listy zostaje zwolniony
- **AND** dane potrzebne w innych widokach pozostają w modelu

#### Scenario: Brak globalnej subskrypcji nieotwartych danych
- **WHEN** użytkownik przebywa w jednym widoku
- **THEN** aplikacja nie utrzymuje listenerów wyłącznie dla nieotwartych widoków
- **AND** wejście w widok uruchamia właściwy listener

### Requirement: Parytet trybu testowego E2E
W trybie `window.__E2E__` każda mutacja SHALL aktualizować wszystkie powiązane wycinki stanu testowego i wysyłać porty potrzebne do odtworzenia propagacji między widokami.

#### Scenario: Zapis w trybie E2E aktualizuje pasieczysko i listę
- **GIVEN** test E2E zmienia stan ulika w widoku szczegółów
- **WHEN** zapis zostanie obsłużony przez tryb testowy
- **THEN** stan testowy pasieczyska i ulików zawiera nową wartość
- **AND** powrót do listy pokazuje nowy stan bez przeładowania

#### Scenario: Test nie przechodzi dzięki nieaktualnemu cache
- **GIVEN** test E2E weryfikuje powrót do widoku nadrzędnego
- **WHEN** widok pokazuje dane
- **THEN** dane pochodzą z aktualnego stanu modelu lub świeżego portu
- **AND** test nie opiera się na ponownym ładowaniu strony
