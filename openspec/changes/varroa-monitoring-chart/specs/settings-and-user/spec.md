# Spec Delta: settings-and-user

## ADDED Requirements

### Requirement: Varroa monitoring global toggle
Ustawienia SHALL zawierać przełącznik „Włącz monitorowanie warrozy” w sekcji „Pasieczyska towarowe”, domyślnie wyłączony. Wartość SHALL być zapisywana w `users/{uid}` i przywracana po zalogowaniu. Brak pola w starszych ustawieniach SHALL oznaczać `false`. Gdy moduł pasieczysk towarowych jest wyłączony, przełącznik SHALL być nieaktywny z wyjaśnieniem, a jego zapisana wartość SHALL NOT się zmieniać.

#### Scenario: Default off
- **GIVEN** użytkownik nie ma zapisanego ustawienia monitorowania warrozy
- **WHEN** otworzy Ustawienia
- **THEN** przełącznik „Włącz monitorowanie warrozy” jest wyłączony
- **AND** sekcja „Pasieczyska towarowe” nadal jest widoczna

#### Scenario: Persist the global toggle
- **WHEN** użytkownik włączy monitorowanie warrozy i zaloguje się ponownie
- **THEN** przełącznik pozostaje włączony
- **AND** inne ustawienia pasieczysk towarowych nie zmieniają się

#### Scenario: Commercial module disabled
- **GIVEN** moduł pasieczysk towarowych jest wyłączony
- **WHEN** użytkownik otworzy Ustawienia
- **THEN** przełącznik monitorowania warrozy jest nieaktywny
- **AND** widok wyjaśnia, że najpierw trzeba włączyć pasieczyska towarowe
- **AND** zapisana wartość przełącznika pozostaje bez zmian

#### Scenario: Legacy settings
- **GIVEN** ustawienia użytkownika nie zawierają pola monitorowania warrozy
- **WHEN** aplikacja je wczyta
- **THEN** monitorowanie jest wyłączone
- **AND** pozostałe ustawienia są zachowane bez zmian
