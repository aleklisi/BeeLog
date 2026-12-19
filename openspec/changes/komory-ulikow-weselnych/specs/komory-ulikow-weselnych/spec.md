# Komory ulików weselnych — specyfikacja

## Purpose

Umożliwia prowadzenie wielu komór (1-4, oznaczone A, B, C, D) w jednym ulu weselnym, gdzie każda komora ma niezależny stan, matkę do unasiennienia i historię jak osobny ulik weselny, wyświetlane w widoku jednego ula jako zakładki. Liczba komór konfigurowana jest w Ustawieniach → Trutowiska.

## ADDED Requirements

### Requirement: Domyślna jedna komora „Komora A"

System SHALL traktować ulik weselny jako jedną komorę domyślnie, nazywaną „Komora A", bez wyświetlania paska zakładek komór.

#### Scenario: Jedna komora — brak zakładek
- **GIVEN** ulik weselny ma skonfigurowaną jedną komorę
- **WHEN** użytkownik otwiera widok detali ulika
- **THEN** widok pokazuje jedną komorę o nazwie „Komora A" bez paska zakładek

### Requirement: Konfigurowalna liczba komór w Ustawieniach → Trutowiska

System SHALL udostępniać w Ustawieniach → Trutowiska ustawienie liczby komór uлика weselnego (1, 2, 3 lub 4, domyślnie 1) jako nowy typ uliku.

#### Scenario: Ustawienie liczby komór
- **GIVEN** użytkownik jest w Ustawieniach → Trutowiska
- **WHEN** wybiera liczbę komór uлика weselnego np. 3
- **THEN** zapisywane jest ustawienie i nowe uliki weselne tego typu mają 3 komory (A, B, C)

### Requirement: Komory oznaczone A, B, C, D

System SHALL oznaczać komory kolejno literami A, B, C, D w zależności od skonfigurowanej liczby komór.

#### Scenario: Oznaczenia komór
- **GIVEN** ulik weselny ma 2 komory
- **WHEN** użytkownik otwiera zakładki komór
- **THEN** widoczne są zakładki „Komora A" i „Komora B"
- **GIVEN** ulik weselny ma 4 komory
- **WHEN** użytkownik otwiera zakładki komór
- **THEN** widoczne są zakładki „Komora A", „Komora B", „Komora C", „Komora D"

### Requirement: Niezależny stan każdej komory

System SHALL pozwalać na niezależny stan każdej komory (matka, stan ula, termin wygryzienia, unasiennienia, historia) jakby była osobnym ulikiem weselnym.

#### Scenario: Niezależne stany komór
- **GIVEN** ulik weselny ma 2 komory: A i B
- **WHEN** w komorze A ustawiono stan „Matka unasienniona", a w komorze B „Bezmatek"
- **THEN** komora A pokazuje „Matka unasienniona", a komora B „Bezmatek" niezależnie od siebie

### Requirement: Matka do unasiennienia w każdej komorze

Każda komora SHALL mieć własną matkę pszczelą do unasiennienia z polami: rasą/linią, opalitkiem, kolorem, numerem.

#### Scenario: Matka w komorze
- **GIVEN** komora A uлика weselnego
- **WHEN** użytkownik dodaje matkę do komory A
- **THEN** komora A wyświetla matkę z opalitkiem i numerem, a komora B (jeśli istnieje) może nie mieć matki

### Requirement: Widok jednego ula z zakładkami komór

System SHALL wyświetlać wszystkie komory jednego ula weselnego w jednym widoku jako zakładki, z przełączaniem między komorami bez opuszczania widoku ula.

#### Scenario: Przełączanie zakładek komór
- **GIVEN** ulik weselny ma 3 komory (A, B, C)
- **WHEN** użytkownik klika zakładkę „Komora B"
- **THEN** widok zmienia się na komorę B, zachowując kontekst jednego ula

### Requirement: Brak nowych kolekcji i reguł

Zmiana SHALL NOT wymagać nowych kolekcji, dokumentów, indeksów ani modyfikacji `firestore.rules`; zapis odbywa się przez istniejące ścieżki.

#### Scenario: Brak nowych ścieżek zapisu
- **WHEN** użytkownik tworzy ulik weselny z komorami lub zmienia stan komory
- **THEN** zapis odbywa się przez istniejące ścieżki (`jsCreateUlik` / `UpdateUlikField` lub równoważne)
- **AND** nie tworzone są nowe kolekcje, dokumenty ani indeksy w Firestore, a `firestore.rules` pozostaje bez zmian

### Requirement: Dostępność, języki i tryb ciemny

Wszystkie nowe etykiety, zakładki, pola, komunikaty błędów i walidacji SHALL być przetłumaczone na język polski i angielski, SHALL wspierać tryb jasny i ciemny oraz nawigację z klawiatury z czytelnym fokusem i obszarem aktywacji co najmniej 44 px.

#### Scenario: Przełączanie języka
- **WHEN** użytkownik zmieni język na angielski
- **THEN** etykiety zakładek komór („Komora A" / „Chamber A") i ustawienia liczby komór są po angielsku

### Requirement: Testy akceptacyjne

Wszystkie kluczowe przepływy SHALL być pokryte testami Elm i E2E zgodnie z `tasks.md`.

#### Scenario: Tworzenie ulika z jedną komorą
- **WHEN** użytkownik tworzy ulik weselny z jedną komorą (domyślnie)
- **THEN** widok pokazuje „Komora A" bez paska zakładek

#### Scenario: Tworzenie ulika z wieloma komorami
- **WHEN** użytkownik tworzy ulik weselny z 3 komorami
- **THEN** widok pokazuje zakładki „Komora A", „Komora B", „Komora C"

#### Scenario: Niezależne stany komór
- **WHEN** w komorze A ustawiono matkę, a w komorze B brak matki
- **THEN** każda komora wyświetla swój własny stan niezależnie

#### Scenario: Ustawienie liczby komór w Ustawieniach → Trutowiska
- **WHEN** użytkownik ustawia liczbę komór na 4 w Ustawieniach → Trutowiska
- **THEN** nowe uliki weselne mają 4 komory (A, B, C, D)
