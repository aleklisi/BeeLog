# Spec Delta: Mapa pasiek geokodowanych z adresu

## Purpose
Umożliwia odwiedzającym katalog „Nasze pasieki” zobaczenie na mapie przybliżonych lokalizacji profili, wyznaczonych z publicznego pola adresowego bez przechowywania współrzędnych w profilu.

## ADDED Requirements

### Requirement: Mapa pasiek nad listą katalogu
Katalog „Nasze pasieki” SHALL wyświetlać mapę Leaflet/OpenStreetMap nad listą profili, z markerem dla każdego profilu, którego `addressText` został pomyślnie geokodowany. Profil bez adresu lub bez wyniku geokodowania SHALL NOT mieć markera, ale SHALL pozostać na liście. Mapa SHALL być widoczna również bez żadnego markera, wraz z komunikatem stanu.

#### Scenario: Markery dla profili z adresem
- **WHEN** odwiedzający otwiera `/nasze-pasieki` i co najmniej jeden opublikowany profil ma niepusty `addressText`, który został geokodowany
- **THEN** mapa wyświetla marker w wyznaczonych współrzędnych dla tego profilu
- **AND** mapa jest umieszczona nad listą profili

#### Scenario: Profile bez adresu pozostają na liście
- **WHEN** opublikowany profil ma pusty `addressText`
- **THEN** profil nie ma markera na mapie
- **AND** jego karta nadal jest widoczna na liście katalogu

#### Scenario: Nieudane geokodowanie nie usuwa profilu
- **WHEN** geokodowanie adresu profilu zwraca brak wyniku lub błąd
- **THEN** profil nie ma markera na mapie
- **AND** jego karta nadal jest widoczna na liście katalogu

#### Scenario: Pusta mapa z komunikatem
- **WHEN** żaden profil w katalogu nie ma możliwego do geokodowania adresu
- **THEN** mapa pozostaje widoczna nad listą
- **AND** wyświetla komunikat, że nie ma pasiek z lokalizacją do pokazania

#### Scenario: Szczegóły markera
- **WHEN** odwiedzający wybiera marker na mapie
- **THEN** wyświetla się dymek z nazwą profilu, jego adresem i linkiem do `/{slug}`

#### Scenario: Limit katalogu nadal obowiązuje
- **WHEN** liczba opublikowanych profili przekracza 100
- **THEN** mapa zawiera markery wyłącznie dla profili pobranych w ramach limitu 100 pozycji

---

### Requirement: Sekwencyjne geokodowanie adresów po stronie klienta
Aplikacja SHALL geokodować unikalne, niepuste adresy przez publiczny endpoint Nominatim/OpenStreetMap po stronie przeglądarki, bez klucza API i bez zapytań z serwera. Zapytania SHALL być wykonywane sekwencyjnie z odstępem co najmniej 1 sekundy między rozpoczęciem kolejnych żądań, a wyniki SHALL pojawiać się na mapie stopniowo.

#### Scenario: Kolejka zapytań
- **WHEN** katalog zawiera wiele niezanegowanych adresów
- **THEN** aplikacja wysyła co najwyżej jedno zapytanie do Nominatim w danej sekundzie
- **AND** nie wysyła zapytań równoległych

#### Scenario: Progresywne markery
- **WHEN** geokodowanie pierwszego adresu kończy się sukcesem przed przetworzeniem kolejnych
- **THEN** marker tego profilu pojawia się na mapie bez czekania na zakończenie całej kolejki

#### Scenario: Wspólny cache dla powtarzających się adresów
- **WHEN** kilka profili ma ten sam znormalizowany adres
- **THEN** aplikacja wykonuje najwyżej jedno zapytanie sieciowe dla tego adresu
- **AND** wszystkie pasujące profile otrzymują marker z tego samego wyniku

#### Scenario: Tylko niepuste adresy
- **WHEN** profil ma pusty lub zawierający wyłącznie białe znaki `addressText`
- **THEN** aplikacja nie wysyła zapytania geokodowania dla tego profilu

#### Scenario: Zmiana widoku przerywa nieaktualną kolejkę
- **WHEN** odwiedzający opuszcza katalog w trakcie geokodowania
- **THEN** wyniki nieaktualnej kolejki nie są dopisywane do nowego widoku katalogu
- **AND** późniejsze wejście do katalogu uruchamia geokodowanie od nowa

#### Scenario: Błąd Nominatim
- **WHEN** Nominatim zwraca błąd HTTP, niepoprawny JSON lub przekracza limit czasu
- **THEN** adres jest traktowany jako niegeokodowany
- **AND** aplikacja kontynuuje przetwarzanie kolejnych adresów bez przeładowania strony

---

### Requirement: Cache geokodowania w przeglądarce
Aplikacja SHALL przechowywać wyniki geokodowania w `localStorage` pod wersjonowanym kluczem. Pomyślne współrzędne SHALL być ważne 30 dni, a brak wyniku lub błąd SHALL być ważne 1 dzień. Po upływie terminu adres SHALL być geokodowany ponownie. Uszkodzone, niedostępne lub pełne `localStorage` SHALL NOT blokować mapy ani listy profili.

#### Scenario: Cache trafienia
- **WHEN** adres ma w cache ważne współrzędne
- **THEN** aplikacja nie wysyła zapytania do Nominatim
- **AND** marker pojawia się natychmiast po otwarciu katalogu

#### Scenario: Cache negatywny
- **WHEN** adres został wcześniej nieudanie geokodowany w ciągu ostatniego dnia
- **THEN** aplikacja nie ponawia zapytania
- **AND** profil pozostaje bez markera

#### Scenario: Wygasły wpis
- **WHEN** wpis cache jest starszy niż 30 dni dla sukcesu lub 1 dzień dla braku wyniku
- **THEN** aplikacja ponawia geokodowanie tego adresu

#### Scenario: Uszkodzony cache
- **WHEN** zawartość klucza cache nie jest poprawnym JSON-em
- **THEN** aplikacja czyści lub ignoruje uszkodzone dane
- **AND** geokoduje adresy od nowa

#### Scenario: Brak dostępu do localStorage
- **WHEN** przeglądarka blokuje zapis do `localStorage` albo przekroczono limit miejsca
- **THEN** aplikacja nadal geokoduje adresy bez zapisu cache
- **AND** katalog i mapa działają bez błędu

---

### Requirement: Informacja o przetwarzaniu adresów i dostępność mapy
Mapa SHALL wyświetlać atrybucję „© OpenStreetMap contributors” oraz krótką informację, że adresy są geokodowane przez OpenStreetMap/Nominatim i zapisywane w pamięci przeglądarki. Wszystkie teksty mapy SHALL być w wybranym języku (PL/EN), a kontener mapy SHALL mieć dostępną nazwę, obsługiwać nawigację klawiaturą i tryb ciemny.

#### Scenario: Atrybucja i informacja o geokodowaniu
- **WHEN** mapa jest widoczna w katalogu
- **THEN** wyświetla atrybucję OpenStreetMap z linkiem do `https://www.openstreetmap.org/copyright`
- **AND** wyświetla informację o geokodowaniu adresów przez Nominatim i cache w przeglądarce

#### Scenario: Język polski
- **WHEN** wybrany język to polski
- **THEN** tytuł mapy, komunikaty stanu i informacja o geokodowaniu są w języku polskim

#### Scenario: Język angielski
- **WHEN** wybrany język to angielski
- **THEN** tytuł mapy, komunikaty stanu i informacja o geokodowaniu są w języku angielskim

#### Scenario: Dostępność klawiaturowa
- **WHEN** użytkownik nawiguje klawiaturą po katalogu
- **THEN** kontener mapy ma niepustą dostępną nazwę
- **AND** markery i kontrolki mapy dają się osiągnąć lub obsłużyć zgodnie z możliwościami Leaflet

#### Scenario: Tryb ciemny i mobile
- **WHEN** katalog jest otwarty na wąskim ekranie lub w trybie ciemnym
- **THEN** mapa mieści się w szerokości widoku i ma czytelne obramowanie oraz tło
- **AND** informacja o geokodowaniu pozostaje czytelna

---

### Requirement: Testy mapy i geokodowania
Zmiana SHALL zawierać testy jednostkowe funkcji pomocniczych mapy (kwalifikacja adresów, scalanie lokalizacji, teksty stanu) oraz test E2E katalogu z markerami, pominięciem profili bez możliwego adresu i brakiem rzeczywistych zapytań sieciowych w trybie testowym.

#### Scenario: Testy jednostkowe
- **WHEN** uruchamiane są testy Elm
- **THEN** testy pokrywają filtrowanie profili z adresem, deduplikację lokalizacji i komunikaty stanu mapy

#### Scenario: Test E2E z markerami
- **WHEN** test E2E otwiera katalog z profilami mającymi adresy
- **THEN** markery pojawiają się deterministycznie bez rzeczywistych zapytań do Nominatim ani kafli mapy
- **AND** liczba markerów odpowiada profilom z adresem

#### Scenario: Test E2E bez adresów
- **WHEN** test E2E otwiera katalog, w którym żaden profil nie ma adresu
- **THEN** mapa jest widoczna
- **AND** wyświetla komunikat o braku lokalizacji
- **AND** lista profili pozostaje widoczna
