# Hive Name Emoji Colors

## Purpose
Umożliwia użytkownikom wklejanie lub wpisywanie wybranych kolorowych emotikon kółeczek (🔴🟠🟡🟢🔵🟣) w nazwach uli towarowych i weselnych, aby ułatwić wizualne odróżnianie uli na listach i w widokach szczegółowych.

## Requirements

### Requirement: Emotikony kolorowe w nazwie uli

System SHALL pozwalać na wpisywanie i wklejanie emotikon 🔴🟠🟡🟢🔵🟣 w polu nazwy uli (`name`) dla uli towarowych i weselnych. Emotikony mogą występować na początku, w środku lub na końcu nazwy, a także wielokrotnie.

#### Scenario: Wklejenie emotikony na początku nazwy ula towarowego
- **GIVEN** użytkownik tworzy nowy ul towarowy
- **WHEN** w polu nazwy wklei "🔴 Mój ul" i zapisze
- **THEN** ul zostanie zapisany z nazwą "🔴 Mój ul" i wyświetla się tak na liście pasieki i w szczegółach ula

#### Scenario: Wklejenie emotikony w środku nazwy ula weselnego
- **GIVEN** użytkownik edytuje ul weselny
- **WHEN** zmieni nazwę na "Ul 🟢 weselny nr 1" i zapisze
- **THEN** nazwa ula weselnego zostanie zaktualizowana i wyświetla się z emotikoną

#### Scenario: Wiele emotikon w nazwie
- **GIVEN** użytkownik tworzy ul towarowy
- **WHEN** wpisze nazwę "🔴🟡🟢 Ul testowy" i zapisze
- **THEN** ul zostanie zapisany z trzema emotikonami na początku nazwy

### Requirement: Zachowanie emotikon w zrzucie stanu ula

Zrzut stanu ula (`Hive.Snapshot`) SHALL zawierać nazwę uli z emotikonami (np. "🔴 Ul nr 5").

#### Scenario: Zrzut stanu zawiera emotikony w nazwie
- **GIVEN** ul towarowy ma nazwę "🔵 Ul zielony" i matkę z opalitkiem
- **WHEN** użytkownik wykonuje zrzut stanu ula jako notatkę
- **THEN** tekst zrzutu zawiera nazwę "🔵 Ul zielony"

### Requirement: Brak zmian modelu i danych

Zmiana SHALL NOT wymagać nowych pól modelu, nowych kolekcji, dokumentów ani indeksów w Firestore, nie SHALL modyfikować `firestore.rules` i nie SHALL wymagać migracji istniejących dokumentów.

#### Scenario: Brak nowych pól i kolekcji
- **WHEN** użytkownik tworzy ul towarowy z emotikonami w nazwie
- **THEN** zapis odbywa się przez istniejące ścieżki (`jsCreateHive`, `jsUpdateHive`/`UpdateHiveField`) i nie tworzone są nowe kolekcje, dokumenty, indeksy ani pola modelu
