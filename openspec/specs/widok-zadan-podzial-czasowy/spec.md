# widok-zadan-podzial-czasowy Specification

## Purpose
Widok zadań do zrobienia (`Todo`) dzieli niezrobione zadania na kategorie czasowe Dziś / Jutro / Zaległe oraz „Bez terminu” na podstawie daty terminu, z licznikami i wyróżnieniem zadań zaległych, bez zmian w modelu danych i regułach Firestore.

## Requirements

### Requirement: Trzy kategorie czasowe zadań
Widok zadań do zrobienia (`Todo`) SHALL dzielić wszystkie niezrobione zadania na trzy kategorie czasowe na podstawie daty terminu:
1. **Dziś** — zadania z terminem na bieżący dzień w lokalnej strefie czasowej użytkownika.
2. **Jutro** — zadania z terminem na kolejny dzień kalendarzowy.
3. **Zaległe** — zadania z terminem minionym (wcześniejszym niż dziś), które nie zostały oznaczone jako wykonane.

#### Scenario: Zadanie na dziś trafia do kategorii Dziś
- **GIVEN** dziś jest 2026-12-17 w lokalnej strefie czasowej użytkownika
- **WHEN** zadanie ma datę terminu 2026-12-17 i nie jest wykonane
- **THEN** zadanie pojawia się w sekcji „Dziś”
- **AND** nie pojawia się w sekcjach „Jutro” ani „Zaległe”

#### Scenario: Zadanie na jutro trafia do kategorii Jutro
- **GIVEN** dziś jest 2026-12-17
- **WHEN** zadanie ma datę terminu 2026-12-18 i nie jest wykonane
- **THEN** zadanie pojawia się w sekcji „Jutro”
- **AND** nie pojawia się w sekcjach „Dziś” ani „Zaległe”

#### Scenario: Zadanie z minionym terminem jest zaległe
- **GIVEN** dziś jest 2026-12-17
- **WHEN** zadanie ma datę terminu 2026-12-16 lub wcześniej i nie jest wykonane
- **THEN** zadanie pojawia się w sekcji „Zaległe”
- **AND** nie pojawia się w sekcjach „Dziś” ani „Jutro”

### Requirement: Wykonane zadania nie należą do żadnej kategorii
Zadanie oznaczone jako wykonane SHALL nie być wyświetlane w żadnej z kategorii czasowych (Dziś, Jutro, Zaległe), nawet jeśli jego termin minął.

#### Scenario: Wykonane zadanie z minionym terminem
- **GIVEN** dziś jest 2026-12-17, zadanie ma termin 2026-12-16 i jest oznaczone jako wykonane
- **WHEN** użytkownik otwiera widok zadań
- **THEN** zadanie nie pojawia się w sekcji „Zaległe” ani w żadnej innej kategorii czasowej

### Requirement: Zadania bez terminu w osobnej sekcji
Zadanie bez ustawionej daty terminu SHALL trafiać do osobnej sekcji „Bez terminu” i nie być traktowane jako zaległe.

#### Scenario: Zadanie bez terminu nie jest zaległe
- **GIVEN** dziś jest 2026-12-17, zadanie nie ma ustawionej daty terminu
- **WHEN** użytkownik otwiera widok zadań
- **THEN** zadanie pojawia się w sekcji „Bez terminu”
- **AND** nie pojawia się w sekcji „Zaległe”

### Requirement: Nagłówki kategorii z licznikami
Każda kategoria czasowa SHALL mieć nagłówek z nazwą kategorii (Dziś / Jutro / Zaległe / Bez terminu) i licznikiem zadań w tej kategorii.

#### Scenario: Licznik kategorii zgadza się z liczbą zadań
- **GIVEN** dziś jest 2026-12-17, istnieją 2 zadania z terminem dziś, 1 z terminem jutro i 3 zaległe
- **WHEN** użytkownik otwiera widok zadań
- **THEN** nagłówek „Dziś” pokazuje licznik 2
- **AND** nagłówek „Jutro” pokazuje licznik 1
- **AND** nagłówek „Zaległe” pokazuje licznik 3

### Requirement: Wizualne wyróżnienie zadań zaległych
Zadanie w sekcji „Zaległe” SHALL być wizualnie odróżnione (czerwony wykrzyknik i czerwień w etykiecie/konturku), odróżnialne w trybie jasnym i ciemnym (`dark:`).

#### Scenario: Zadanie zaległe ma czerwony wykrzyknik
- **GIVEN** zadanie jest w sekcji „Zaległe”
- **WHEN** użytkownik otwiera widok zadań w trybie jasnym i ciemnym
- **THEN** karta zadania zaległego pokazuje czerwony wykrzyknik i czerwoną etykietę
- **AND** wyróżnienie jest widoczne zarówno w trybie `light:`, jak i `dark:`

### Requirement: Nawigacja z zadania w dowolnej kategorii
Karta zadania w dowolnej kategorii czasowej SHALL po aktywacji (Enter, Spacja lub dotknięcie) nawigować do obiektu docelowego (ul, ulik, partia lub pasieka).

#### Scenario: Kliknięcie w zadanie zaległe nawiguje do obiektu
- **GIVEN** zadanie zaległe dotyczy ula o identyfikatorze `hive-1`
- **WHEN** użytkownik aktywuje kartę zadania zaległego (Enter lub dotknięcie)
- **THEN** aplikacja otwiera kartę ula `hive-1`

### Requirement: Brak zmian w modelu danych i regułach Firestore
Zmiana SHALL dotyczyć wyłącznie prezentacji i grupowania zadań w widoku `Todo`; SHALL NOT dodawać nowych pól, kolekcji w Firestore ani zmieniać `firestore.rules`.

#### Scenario: Brak nowych zależności danych
- **WHEN** podział czasowy jest włączony
- **THEN** nie są wymagane nowe kolekcje w Firestore ani zmiany w `firestore.rules`
- **AND** zadania korzystają wyłącznie z istniejących dat terminów