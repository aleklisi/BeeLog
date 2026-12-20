# Proposal

## Why

Pszczelarze potrzebują możliwości tymczasowego zdezaktywowania ula towarowego (np. po zimowisku, przy przeniesieniu ula, gdy ul jest nieużywany) bez usuwania go z systemu i utraty jego historii. Obecnie jedyną opcją jest usunięcie ula, co kasuje jego notatki i dane. Zdezaktywowany ul powinien pozostać widoczny na liście (poszarzony), można do niego wejść, ale nie generuje powiadomień w todo ani nie wymaga obsługi pszczół i miodu w magazynie.

## What Changes

- Dodać pole `isActive : Bool` do modelu `Hive` w `Types/Core.elm` (domyślnie `true` dla nowych i istniejących uli)
- Dodać przełącznik (tick/checkbox) aktywności ula na końcu ustawień pasieczyska (zakładka „Ustawienia” w widoku pasieki towarowej), pozwalający zdezaktywować i ponownie aktywować każdy ul z osobna
- Przy zdezaktywowanym ulu: nie generować pozycji todo dla tego ula (pomiń w `Todo.HiveRules`), szarać kartę ula na liście uli w widoku pasieki
- Zezwolić na wejście do karty zdezaktywowanego ula i ponowne aktywowanie go przez ten sam przełącznik w ustawieniach
- Zapisać pole `isActive` w Firestore przez istniejące porty `jsUpdateHive` / `UpdateHiveField` (brak nowych kolekcji ani reguł bezpieczeństwa)
- Dodać tłumaczenia PL/EN dla etykiety przełącznika i komunikatów
- Nie usuwać danych ula (notatki, korpusy, historia) przy deaktywacji; przywracają się przy ponownej aktywacji

## Capabilities

### New Capabilities

- `aktywnosc-ula`: Stan aktywności ula towarowego (`isActive`) z przełącznikiem w ustawieniach pasieczyska; zdezaktywowany ul nie generuje pozycji todo, jest szarzony na liście, ale pozostaje dostępny do wejścia i ponownej aktywacji.

### Modified Capabilities

- `hives`: Model `Hive` zyskuje pole `isActive : Bool` (domyślnie `true`); brak zmian w istniejących wymaganiach, tylko rozszerzenie modelu o nowe pole

## Impact

- `frontend/src/Types/Core.elm`: pole `isActive` w aliasie `Hive`
- `frontend/src/js/hives.mjs`: obsługa pola `isActive` przy tworzeniu (`jsCreateHive`) i aktualizacji (`jsUpdateHive`) ula; E2E state
- `frontend/src/Todo/HiveRules.elm`: pomijanie nieaktywnych uli przy generowaniu todo
- `frontend/src/Views/PasieczyskoTowarowe.elm`: szare tło/karta dla nieaktywnych uli w `hiveCardView`; lista uli z przełącznikami w `apiarySettingsView` (zakładka Ustawienia)
- `frontend/src/Views/HiveDetail.elm`: możliwość wejścia do karty nieaktywnego ula i zmiany `isActive` przez `UpdateHiveField`
- `frontend/src/I18n/CommercialHives.elm`: nowe klucze tłumaczeń PL/EN
- Brak nowych kolekcji Firestore, indeksów ani zmian w `firestore.rules`
- Brak migracji danych — brak pola `isActive` oznacza `true`
