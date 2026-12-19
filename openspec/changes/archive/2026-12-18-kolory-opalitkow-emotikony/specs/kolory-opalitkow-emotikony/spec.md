# Kolory opalitków z emotkami, kolor czarny i "❗Brak matki" — specyfikacja

## Purpose

Wyświetlanie nazw kolorów opalitka matki z emotką odpowiadającą kolorowi (np. "🟢 Zielony" zamiast "Zielony") we wszystkich widokach, dodanie opcji koloru czarnego ("⚫ Czarny") oraz zmiana etykiety braku opalitka z "Nie / Czarny opalitek" na "❗Brak matki".

## ADDED Requirements

### Requirement: Emotki przy kolorach opalitków we wszystkich widokach

System SHALL wyświetlać każdą nazwę koloru opalitka z odpowiadającą jej emotką: Biały → "⚪ Biały", Żółty → "🟡 Żółty", Czerwony → "🔴 Czerwony", Zielony → "🟢 Zielony", Niebieski → "🔵 Niebieski", Czarny → "⚫ Czarny". Dotyczy widoków: karta uła towarowego, detale uła, detale uлика weselnego, podsumowanie operacyjne uлика, modale oraz zasoby hodowlane, w obu językach (PL i EN).

#### Scenario: Kolor z emotką w selektorze i karcie uła towarowego (PL)
- **GIVEN** język aplikacji to polski, ul towarowy ma matkę z opalitkiem koloru zielonego i numerem "7"
- **WHEN** użytkownik otwiera kartę uła w pasieczysku towarowym lub selektor koloru opalitka w detaliach uła
- **THEN** kolor wyświetlany jest jako "🟢 Zielony"

#### Scenario: Kolor z emotką w języku angielskim (EN)
- **GIVEN** język aplikacji to angielski, zapisany kolor opalitka to "Zielony"
- **WHEN** aplikacja lokalizuje nazwę koloru
- **THEN** wyświetlany jest napis "🟢 Green"

### Requirement: Nowy kolor czarny opalitka

System SHALL oferować opcję "Czarny" ("⚫ Czarny" / "⚫ Black") w selektorach koloru opalitka (ul towarowy, ulik weselny, modale, zasoby hodowlane) oraz zapisywać i odczytywać wartość "Czarny" w polu `queen.color` bez zmian w modelu danych.

#### Scenario: Wybór koloru czarnego
- **GIVEN** użytkownik edytuje matkę uła z opalitkiem
- **WHEN** w selektorze "Kolor Opalitka:" wybierze "Czarny" i zapisze
- **THEN** selektor pokazuje "⚫ Czarny", a `queen.color = "Czarny"`

### Requirement: Etykieta "❗Brak matki" zamiast "Nie / Czarny opalitek"

System SHALL oznaczać brak opalitka matki (`hasOpalit = False`) etykietą "❗Brak matki" (PL) / "❗ No queen" (EN) zamiast "Nie / Czarny opalitek" / "No / black tag".

#### Scenario: Brak opalitka pokazuje nową etykietę
- **GIVEN** matka uła nie ma opalitka (`hasOpalit = False`)
- **WHEN** użytkownik otwiera selektor "Obecność Opalitka:"
- **THEN** opcja braku opalitka pokazuje "❗Brak matki" (PL) lub "❗ No queen" (EN)

### Requirement: Zasoby hodowlane

System SHALL uwzględniać emotki kolorów oraz kolor czarny w formularzu i listach zasobów hodowlanych (`markingColor`).

#### Scenario: Zasób z czarnym opalitkiem
- **GIVEN** zasób hodowlany ma `markingColor = "black"`
- **WHEN** zasób wyświetlany jest na liście lub w detalle
- **THEN** kolor pokazany jako "⚫ Czarny"

### Requirement: Zrzut stanu ula

Zrzut stanu ula (`Hive.Snapshot`) SHALL zawierać emotkę przy kolorze opalitka matki (np. "Tak (Kolor: 🟢 Zielony, Nr: 7)").

#### Scenario: Zrzut stanu zawiera emotkę koloru
- **GIVEN** matka uła ma opalitkę koloru zielonego i numer "7"
- **WHEN** użytkownik wykonuje zrzut stanu ula jako notatkę
- **THEN** tekst zrzutu zawiera "Tak (Kolor: 🟢 Zielony, Nr: 7)"

### Requirement: Brak zmian modelu i danych

Zmiana SHALL NOT wymagać nowych pól modelu, nowych kolekcji, dokumentów ani indeksów w Firestore, nie SHALL modyfikować `firestore.rules` i nie SHALL wymagać migracji istniejących dokumentów.

#### Scenario: Brak nowych kolekcji i pól modelu
- **WHEN** użytkownik tworzy ulę towarową i zmienia kolor opalitka matki
- **THEN** zapis odbywa się przez istniejące ścieżki (`jsCreateHive`, `jsUpdateHive`/`UpdateHiveField`) i nie tworzone są nowe kolekcje, dokumenty, indeksy ani pola modelu

### Requirement: Testy i i18n

Wszystkie nowe napisy SHALL być przetłumaczone na PL i EN; testy Elm (`LanguageTest`) i E2E SHALL odzwierciedlać nowe napisy z emotkami.

#### Scenario: Testy i18n
- **WHEN** uruchomiono `make elm_test`
- **THEN** testy `LanguageTest` przechodzą z nowymi mapami kolorów i etykietą "❗Brak matki"
