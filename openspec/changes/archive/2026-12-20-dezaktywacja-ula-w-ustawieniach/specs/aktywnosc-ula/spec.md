# Spec Delta — aktywnosc-ula

## Purpose

Stan aktywności ula towarowego (`isActive`) pozwala tymczasowo wyłączyć ul z aktywnej obsługi bez usuwania go z systemu. Zdezaktywowany ul nie generuje pozycji w todo, jest szarzony na liście uli, ale można do niego wejść i ponownie go aktywować w ustawieniach pasieczyska.

## ADDED Requirements

### Requirement: Pole isActive w modelu Hive

Model `Hive` SHALL zawierać pole `isActive : Bool` oznaczające, czy ul jest aktywny. Brak pola w istniejącym dokumencie Firestore SHALL oznaczać `true` (aktywny). Nowe ule SHALL być tworzone z `isActive = true`.

#### Scenario: Nowe ule są aktywne domyślnie
- **WHEN** użytkownik tworzy nowy ul towarowy
- **THEN** pole `isActive` ma wartość `true`
- **AND** ul jest widoczny jako aktywny na liście uli

#### Scenario: Istniejące ule bez pola isActive są aktywne
- **GIVEN** dokument ula w Firestore nie zawiera pola `isActive`
- **WHEN** aplikacja wczytuje ul
- **THEN** ul traktowany jest jako aktywny (`isActive = true`)

### Requirement: Przełącznik aktywności w ustawieniach pasieczyska

W zakładce „Ustawienia” widoku pasieki towarowej SHALL znajdować się na końcu lista uli tej pasieki, przy każdym z nich przełącznik (tick/checkbox) „Aktywny” pozwalający zdezaktywować lub aktywować dany ul. Zmiana SHALL być zapisywana w Firestore natychmiast po kliknięciu.

#### Scenario: Przełącznik widoczny dla każdego ula
- **WHEN** użytkownik otwiera zakładkę „Ustawienia” w pasiece towarowej
- **THEN** na końcu ustawień widoczna jest lista uli pasieki z przełącznikiem „Aktywny” przy każdym z nich
- **AND** przełącznik jest włączony dla aktywnych uli i wyłączony dla nieaktywnych

#### Scenario: Zdezaktywowanie ula przez przełącznik
- **WHEN** użytkownik wyłącza przełącznik „Aktywny” przy danym ulu w ustawieniach pasieczyska
- **THEN** pole `isActive` ula zostaje ustawione na `false` i zapisane w Firestore
- **AND** po odświeżeniu strony ul pozostaje nieaktywny

#### Scenario: Ponowne aktywowanie ula
- **WHEN** użytkownik włącza ponownie przełącznik „Aktywny” przy nieaktywnym ulu
- **THEN** pole `isActive` wraca do `true` i ul jest ponownie aktywny

### Requirement: Brak todo dla nieaktywnych uli

Zdezaktywowany ul SHALL NOT generować żadnych pozycji w widoku todo (To-Do). Reguły todo dla uli (`Todo.HiveRules`) SHALL pomijać ule z `isActive = false`.

#### Scenario: Brak pozycji todo dla nieaktywnego ula
- **WHEN** ul ma `isActive = false`
- **THEN** żadna reguła todo (brak matki, przeterminowana inspekcja, ramka pracy, poławiacz pyłku, paski na warrozę, notatka z tagiem todo) nie tworzy pozycji dla tego ula
- **AND** ul nie pojawia się na liście zadań do zrobienia

#### Scenario: Powrót pozycji todo po aktywacji
- **WHEN** nieaktywny ul ma spełnione warunki tworzące pozycję todo (np. brak matki) i zostaje ponownie aktywowany
- **THEN** po następnym przeliczeniu todo pozycja dla tego ula pojawia się na liście

### Requirement: Wygląd nieaktywnego ula na liście

Karta nieaktywnego ula na liście uli w widoku pasieki SHALL być poszarzona (visual dimming), aby użytkownik mógł odróżnić ją od aktywnych. Ul SHALL nadal być klikalny — wejście do karty ula SHALL być możliwe.

#### Scenario: Karta nieaktywnego ula jest poszara
- **WHEN** ul ma `isActive = false`
- **THEN** jego karta na liście uli ma zmniejszoną opacity (poszara) i wizualny 구분 od aktywnych uli
- **AND** karta pozostaje klikalna i nawiguje do szczegółów ula

#### Scenario: Wejście do nieaktywnego ula
- **WHEN** użytkownik klika na kartę nieaktywnego ula na liście
- **THEN** otwiera się karta ula (HiveDetailView) z wszystkimi zakładkami, w tym „Ustawienia”
- **AND** w zakładce „Ustawienia” można ponownie włączyć przełącznik „Aktywny”

### Requirement: Zachowanie danych przy deaktywacji

Zdezaktywowanie ula SHALL NOT usuwać jego danych — notatek, korpusów, matek, historii pomiarów warrozy, zbiorów miodu. Dane SHALL pozostać dostępne w karcie ula po ponownej aktywacji.

#### Scenario: Dane ula zachowane po deaktywacji
- **WHEN** ul zostaje zdezaktywowany a następnie ponownie aktywowany
- **THEN** wszystkie notatki, korpusy, dane matki i historia pozostają nienaruszone
- **AND** nie jest wymagana żadna migracja ani ponowne wprowadzanie danych

### Requirement: Brak nowych kolekcji ani reguł Firestore

Zmiana SHALL NOT wymagać nowych kolekcji, pól indeksowanych ani zmian w `firestore.rules`. Pole `isActive` SHALL być zapisywane przez istniejące ścieżki aktualizacji ula (`jsUpdateHive` / `UpdateHiveField`).

#### Scenario: Zapis przez istniejące porty
- **WHEN** użytkownik zmienia przełącznik aktywności ula
- **THEN** zmiana jest wysyłana przez istniejący port `jsUpdateHive` z polem `isActive`
- **AND** nie tworzone są nowe kolekcje ani dokumenty w Firestore
