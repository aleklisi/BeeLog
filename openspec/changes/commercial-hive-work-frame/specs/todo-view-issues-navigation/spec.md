# Spec Delta: Alert ramki pracy w To-Do

## ADDED Requirements

### Requirement: Zaległe wycięcie sekcji ramki pracy
Widok To-Do SHALL generować pozycję o wadze krytyczny dla ula towarowego używającego ramki pracy, gdy od ostatniego wycięcia sekcji (lub od włączenia ramki pracy przed pierwszym wycięciem) minęło ponad 7 dni.

#### Scenario: Alert po ponad tygodniu od wycięcia
- **WHEN** ul używa ramki pracy, ostatnią sekcję wycięto 8 lub więcej dni temu
- **THEN** powstaje pozycja o wadze krytyczny (czerwony badge) z tytułem informującym o zaległej sekcji ramki pracy dla tego ula
- **AND** opis wskazuje kolejną sekcję do wycięcia
- **AND** termin pozycji jest równy data ostatniego wycięcia + 7 dni
- **AND** celem pozycji jest ten ul, a etykieta akcji otwiera kartę ula

#### Scenario: Brak alertu w siódmym dniu
- **WHEN** od ostatniego wycięcia sekcji minęło dokładnie 7 dni
- **THEN** pozycja ramki pracy nie powstaje

#### Scenario: Alert liczony od włączenia przed pierwszym wycięciem
- **WHEN** ul używa ramki pracy, nie wycięto jeszcze żadnej sekcji, a od włączenia ramki pracy minęło ponad 7 dni
- **THEN** powstaje pozycja o wadze krytyczny z terminem równym data włączenia + 7 dni
- **AND** opis wskazuje sekcję 1 jako kolejną do wycięcia

#### Scenario: Brak alertu wkrótce po włączeniu
- **WHEN** ramkę pracy włączono nie więcej niż 7 dni temu i nie ma jeszcze żadnego wycięcia
- **THEN** pozycja ramki pracy nie powstaje

#### Scenario: Brak alertu bez daty odniesienia
- **WHEN** ul ma włączoną ramkę pracy, ale nie ma zapisanej ani daty ostatniego wycięcia, ani daty włączenia
- **THEN** pozycja ramki pracy nie powstaje

#### Scenario: Brak alertu po wyłączeniu ramki pracy
- **WHEN** użytkownik odznaczy „Używa ramki pracy” dla ula
- **THEN** pozycja ramki pracy nie powstaje, nawet jeśli ostatnie wycięcie było ponad 7 dni temu

#### Scenario: Alert znika po wycięciu sekcji
- **WHEN** użytkownik wytnie sekcję ramki pracy dla ula objętego alertem
- **THEN** po powrocie do widoku To-Do pozycja ramki pracy dla tego ula nie jest już wyświetlana
- **AND** kolejny alert powstaje dopiero po ponad 7 dniach od tego wycięcia
