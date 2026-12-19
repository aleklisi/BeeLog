# Zakładki widoku głównego i ustawień w karcie ulika weselnego — specyfikacja

## Purpose

Karta ulika weselnego (`UlikDetailView`) SHALL używać paska zakładek z dwiema zakładkami: domyślnym „Widok głównym" i zakładką „Ustawienia", analogicznie do karty ula towarowego (`commercial-hive-detail-tabs`). Zakładka „Ustawienia" zastępuje dotychczasową zwijaną sekcję ustawień w `collapsible-hive-settings`. Przełączanie zakładek jest stanem sesyjnym, nie wywołuje zapisu i renderuje wyłącznie treść aktywnej zakładki.

## ADDED Requirements

### Requirement: Pasek zakładek karty ulika weselnego
Karta ulika weselnego SHALL renderować pasek przycisków zakładek w kolejności: „Widok główny", „Ustawienia". Pod paskiem SHALL być renderowana wyłącznie treść aktywnej zakładki.

#### Scenario: Domyślna zakładka po otwarciu karty
- **WHEN** użytkownik otworzy kartę ulika weselnego
- **THEN** aktywna jest zakładka „Widok główny"
- **AND** pasek pokazuje ją jako wybraną

#### Scenario: Przełączenie pokazuje tylko wybraną treść
- **WHEN** użytkownik kliknie zakładkę „Ustawienia"
- **THEN** widoczna jest treść zakładki „Ustawienia"
- **AND** treść zakładki „Widok główny" nie jest renderowana

#### Scenario: Powrót do widoku głównego
- **WHEN** użytkownik jest w zakładce „Ustawienia" i klika zakładkę „Widok główny"
- **THEN** widoczna jest treść widoku głównego (oś czasu, stan, akcje, podsumowanie, historia)
- **AND** treść zakładki „Ustawienia" nie jest renderowana

### Requirement: Zakładka „Widok główny"
Zakładka „Widok główny" SHALL zawierać dotychczasową zawartość operacyjną ulika: oś czasu cyklu matki, aktualny stan z przyciskami zmian stanu, podsumowanie dat wygryzienia/unasiennienia i opalitka oraz historię zmian ułika.

#### Scenario: Widok główny po otwarciu karty
- **WHEN** użytkownik otworzy kartę ulika weselnego
- **THEN** widzi oś czasu cyklu matki, aktualny stan, przyciski zmian stanu, podsumowanie terminów i opalitka oraz historię zmian

### Requirement: Zakładka „Ustawienia"
Zakładka „Ustawienia" SHALL zawierać wszystkie dotychczasowe pola konfiguracyjne ulika: nazwę i typ ułika, daty wygryzienia i unasiennienia, datę podłożenia matki, dane matki (rasa/linia, opalitek, kolor, numer) oraz link NFC. Pola konfiguracyjne SHALL NOT występować w zakładce „Widok główny".

#### Scenario: Pola konfiguracyjne w zakładce Ustawienia
- **WHEN** użytkownik otworzy zakładkę „Ustawienia"
- **THEN** widzi nazwę, typ, daty, dane matki i opalitek oraz link NFC
- **AND** nie widzi tych samych pól w zakładce „Widok główny"

### Requirement: Sesyjny stan zakładki z resetem
Wybrana zakładka SHALL być wyłącznie stanem sesyjnym w `Model`. Przełączenie zakładki SHALL NOT zapisywać niczego w Firestore ani `localStorage` ani pokazywać komunikatu o zapisie. Otwarcie karty ułika (także ponownie tego samego ułika) SHALL resetować aktywną zakładkę do „Widok głównego".

#### Scenario: Przełączenie bez zapisu
- **WHEN** użytkownik przełączy zakładkę „Widok główny" na „Ustawienia"
- **THEN** aplikacja nie zapisuje tego wyboru w Firestore ani `localStorage` ani nie pokazuje komunikatu o zapisie

#### Scenario: Reset przy ponownym otwarciu karty
- **GIVEN** użytkownik zostawił kartę ułika z aktywną zakładką „Ustawienia"
- **WHEN** wróci do listy ulików i otworzy ten sam ulik ponownie
- **THEN** aktywna jest zakładka „Widok główny"

### Requirement: Brak zwijanej sekcji ustawień dla ułika weselnego
Widok szczegółów ulika weselnego SHALL NOT renderować dotychczasowej zwijanej sekcji „Ustawienia" (`collapsible-hive-settings`); jej pola SHALL należeć wyłącznie do zakładki „Ustawienia".

#### Scenario: Brak zwijanej sekcji
- **WHEN** użytkownik otworzy kartę ulika weselnego
- **THEN** widok nie zawiera zwijanego nagłówka „Ustawienia" z chevronem
- **AND** wszystkie pola konfiguracyjne są dostępne wyłącznie w zakładce „Ustawienia"

### Requirement: Brak nowych kolekcji i reguł
Zmiana SHALL NOT wymagać nowych pól modelu, nowych kolekcji, dokumentów, indeksów ani modyfikacji `firestore.rules`; zapis odbywa się przez istniejące ścieżki (`UpdateUlikField` lub równoważne).

#### Scenario: Brak nowych ścieżek zapisu
- **WHEN** użytkownik zmienia pole konfiguracyjne w zakładce „Ustawienia"
- **THEN** zapis odbywa się przez istniejące ścieżki
- **AND** nie tworzone są nowe kolekcje, dokumenty ani indeksy w Firestore, a `firestore.rules` pozostaje bez zmian

### Requirement: Dostępność, języki, responsywność i tryb ciemny
Przyciski zakładek SHALL być dostępne z klawiatury, SHALL mieć widoczny fokus, `aria-selected` zgodny z aktywną zakładką oraz obszar aktywacji co najmniej 44 px wysokości; pasek SHALL zawijać się na wąskim ekranie bez poziomego przepełnienia. Etykiety zakładek SHALL być przetłumaczone na PL i EN, a pasek i treść SHALL zachowywać czytelność w trybie ciemnym.

#### Scenario: Obsługa klawiatury i aria-selected
- **WHEN** użytkownik porusza się klawiaturą po pasku zakładek
- **THEN** aktywna zakładka ma `aria-selected="true"`, pozostała ma `aria-selected="false"`
- **AND** Enter lub Space aktywują skupioną zakładkę przy widocznym fokusie

#### Scenario: Wąski ekran i tryb ciemny
- **WHEN** użytkownik otworzy kartę ułika na ekranie 375px w trybie ciemnym
- **THEN** przyciski zakładek zawijają się bez wyjścia poza ekran
- **AND** aktywna i nieaktywne zakładki mają czytelny kontrast

#### Scenario: Angielskie etykiety zakładek
- **WHEN** język interfejsu jest angielski
- **THEN** zakładki mają etykiety „Main view" i „Settings"

### Requirement: Testy akceptacyjne
Wszystkie kluczowe przepływy SHALL być pokryte testami Elm i E2E zgodnie z `tasks.md`.

#### Scenario: Dwie zakładki widoczne
- **WHEN** użytkownik otworzy kartę ulika weselnego
- **THEN** pasek pokazuje zakładki „Widok główny" i „Ustawienia", a aktywna jest „Widok główny"

#### Scenario: Przełączanie zakładek bez zapisu
- **WHEN** użytkownik przełączy się na „Ustawienia" i z powrotem na „Widok główny"
- **THEN** aplikacja nie zapisuje wyboru zakładki ani nie czyści danych ułika

#### Scenario: Reset przy ponownym otwarciu
- **WHEN** użytkownik otworzy ponownie kartę tego samego ułika po przejściu na „Ustawienia"
- **THEN** aktywna jest zakładka „Widok główny"
