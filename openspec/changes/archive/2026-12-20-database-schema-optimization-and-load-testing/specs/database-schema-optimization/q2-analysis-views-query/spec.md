## ADDED Requirements

### Requirement: Widoki analityczne bez pełnego skanowania
Widoki Todo i Wydajność SHALL pobierać dzieci przez agregację albo ograniczoną stronę na widok i SHALL NOT uruchamiać nieograniczonego `fetchChildrenForApiary` dla wszystkich pasieczysk. Pomysły: zapytania `count`/`sum` albo liczniki z dokumentu pasieczyska; filtr Todo po pasieczyskach z okresu; pełny odczyt tylko w eksporcie; jawny wyjątek w raporcie.

#### Scenario: Ograniczony odczyt widoku analitycznego
- **WHEN** użytkownik otwiera widok Todo lub Wydajność
- **THEN** dzieci pasieczysk są pobierane przez agregację lub ograniczoną stronę
- **AND** zapytanie nie skanuje wszystkich dzieci wszystkich pasieczysk

#### Scenario: Udokumentowany wyjątek
- **WHEN** widok nadal wymaga pełnego odczytu
- **THEN** wyjątek jest opisany w raporcie wydajnościowym
- **AND** ma wskazany powód i docelowy plan zastąpienia
