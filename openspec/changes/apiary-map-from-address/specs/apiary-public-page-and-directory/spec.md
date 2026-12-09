# Spec Delta: Publiczny profil pszczelarza (`/{slug}`) oraz katalog „Nasze pasieki”

## MODIFIED Requirements

### Requirement: Katalog „Nasze pasieki” — lista profili
Aplikacja SHALL udostępniać publiczny katalog pod `/nasze-pasieki` bez logowania. Katalog SHALL pobierać wyłącznie profile z `published == true`, SHALL sortować je po `updatedAt` malejąco i SHALL ograniczać zapytanie do maksymalnie 100 profili. Każda pozycja SHALL prezentować nazwę, zdjęcie (jeśli istnieje), opis w skrócie, adres tekstowy oraz link do `/{slug}`. Katalog SHALL wyświetlać stan pusty, gdy nie ma opublikowanych profili. Katalog SHALL wyświetlać nad listą mapę pasiek opisaną w specyfikacji `apiary-map-from-address`.

#### Scenario: Lista opublikowanych profili
- **WHEN** odwiedzający otwiera `/nasze-pasieki` i istnieją opublikowane profile
- **THEN** widzi listę profili posortowaną od najnowszej aktualizacji
- **AND** każda pozycja linkuje do właściwego `/{slug}`

#### Scenario: Pominięcie profili nieopublikowanych
- **WHEN** w bazie istnieją profile z `published == false`
- **THEN** nie pojawiają się one na liście katalogu ani w wyniku zapytania

#### Scenario: Limit i brak pełnego skanowania
- **WHEN** liczba opublikowanych profili przekracza 100
- **THEN** katalog pobiera maksymalnie 100 profili i nie wykonuje pełnego skanowania kolekcji
- **AND** interfejs informuje, że wyświetlana jest pierwsza setka profili, a zwiększenie limitu wymaga zmiany konfiguracji

#### Scenario: Pusty katalog
- **WHEN** nie ma żadnego opublikowanego profilu
- **THEN** katalog wyświetla przyjazny stan pusty z informacją, że można tu wrócić później

#### Scenario: Mapa nad listą profili
- **WHEN** katalog wyświetla opublikowane profile
- **THEN** nad listą widoczna jest mapa pasiek z markerami dla geokodowanych adresów
- **AND** profile bez możliwej lokalizacji pozostają na liście bez markera
