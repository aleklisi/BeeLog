# Spec Delta: Ustawienia — progi porażenia warrozą

## ADDED Requirements

### Requirement: Varroa threshold editor in settings
Sekcja „Monitorowanie warrozy” w Ustawieniach SHALL zawierać pod przełącznikiem blok „Bezpieczne progi porażenia na kolejne miesiące” z dwiema niezależnie zwijanymi tabelami — po jednej na metodę. Każda tabela SHALL mieć kolumny „Miesiąc”, „Poziom bezpieczny”, „Poziom alarmowy” i dziewięć wierszy marzec–listopad. Pola SHALL być nieaktywne przy wyłączonym monitorowaniu, z wyjaśnieniem przyczyny.

#### Scenario: Open the thresholds editor
- **GIVEN** globalne monitorowanie warrozy jest włączone
- **WHEN** użytkownik rozwinie sekcję „Monitorowanie warrozy” w Ustawieniach
- **THEN** pod przełącznikiem widzi blok „Bezpieczne progi porażenia na kolejne miesiące”
- **AND** blok zawiera dwie zwinięte tabele: „Naturalny osyp (szt./dzień)” i „Test pudrowy (roztocze na 100 pszczół, %)”
- **AND** blok informuje, że wartości są wspólne dla wszystkich pasieczysk i orientacyjne
- **AND** blok jest domyślnie zwinięty razem z całą sekcją

#### Scenario: Expand one method table
- **GIVEN** blok progów jest widoczny, a obie tabele są zwinięte
- **WHEN** użytkownik rozwinie tabelę „Naturalny osyp”
- **THEN** tabela pokazuje dziewięć wierszy (marzec–listopad) i trzy kolumny: „Miesiąc”, „Poziom bezpieczny”, „Poziom alarmowy”
- **AND** tabela „Test pudrowy” pozostaje zwinięta
- **AND** po zwinięciu i ponownym rozwinięciu sekcji stan tabel wraca do domyślnego (zwinięte)

#### Scenario: Monitoring disabled
- **GIVEN** globalne monitorowanie warrozy jest wyłączone
- **WHEN** użytkownik rozwinie sekcję „Monitorowanie warrozy”
- **THEN** pola progów są nieaktywne
- **AND** widok wyjaśnia, że progi można edytować po włączeniu monitorowania warrozy
- **AND** zapisane wartości pozostają bez zmian

#### Scenario: Commercial module disabled
- **GIVEN** moduł pasieczysk towarowych jest wyłączony
- **WHEN** użytkownik otworzy Ustawienia
- **THEN** blok progów pozostaje nieaktywny wraz z przełącznikiem monitorowania
- **AND** widok wyjaśnia zależność od modułu pasieczysk towarowych

### Requirement: Threshold editing with draft and validation
Pola progów SHALL edytować lokalny szkic i SHALL NOT zapisywać zmian natychmiast. „Zapisz progi” SHALL walidować wszystkie 36 wartości i zapisywać je jednym zapisem; „Przywróć domyślne” SHALL wypełniać tylko szkic. Walidacja SHALL wymagać liczby nieujemnej, akceptować przecinek, ograniczać test pudrowy do 0–100%, osyp do 0–1000 i wymagać bezpieczny ≤ alarmowy. Niepoprawny szkic SHALL NOT zostać zapisany.

#### Scenario: Save valid thresholds
- **GIVEN** użytkownik zmienił próg bezpieczeństwa dla czerwca (osyp) z `2` na `2,5` i próg alarmowy pozostawił `3`
- **WHEN** użytkownik kliknie „Zapisz progi”
- **THEN** wszystkie 36 wartości zostają zapisane jednym zapisem w `users/{uid}.varroaThresholds`
- **AND** widok pokazuje potwierdzenie zapisu
- **AND** po ponownym zalogowaniu lub odświeżeniu strony tabele pokazują zapisane wartości

#### Scenario: Reject safe threshold above alarm threshold
- **GIVEN** próg bezpieczeństwa dla lipca (test pudrowy) wynosi `3`, a alarmowy `2`
- **WHEN** użytkownik kliknie „Zapisz progi”
- **THEN** aplikacja pokazuje błąd przy tym wierszu i nie zapisuje żadnej wartości
- **AND** zapisane wcześniej progi pozostają bez zmian

#### Scenario: Reject empty or non-numeric value
- **WHEN** użytkownik wyczyści pole progu albo wpisze tekst
- **THEN** aplikacja pokazuje błąd przy polu
- **AND** nie zapisuje szkicu

#### Scenario: Reject out-of-range value
- **WHEN** użytkownik wpisze `120` w polu testu pudrowego albo wartość ujemną
- **THEN** aplikacja pokazuje błąd walidacji
- **AND** nie zapisuje szkicu

#### Scenario: Decimal comma
- **WHEN** użytkownik wpisze `0,5` jako próg
- **THEN** szkic przyjmuje wartość `0.5`
- **AND** po zapisie i odświeżeniu pole pokazuje `0,5` w polskiej lokalizacji

#### Scenario: Restore defaults without saving
- **GIVEN** użytkownik ma zapisane własne progi
- **WHEN** użytkownik kliknie „Przywróć domyślne”
- **THEN** szkic wypełnia się wartościami domyślnymi
- **AND** zapisane progi pozostają bez zmian do momentu kliknięcia „Zapisz progi”

#### Scenario: Unsaved draft is discarded on reload
- **GIVEN** użytkownik zmienił pola, ale nie kliknął „Zapisz progi”
- **WHEN** użytkownik odświeży stronę
- **THEN** tabele pokazują ostatnio zapisane wartości
- **AND** niezapisany szkic nie jest przywracany

### Requirement: Threshold editor accessibility and localization
Tabele progów SHALL być dostępne z klawiatury, SHALL mieć opisowe etykiety pól (`aria-label` zawierający miesiąc, metodę i poziom), SHALL być czytelne w trybie jasnym i ciemnym oraz SHALL działać na szerokości 375 px bez poziomego przewijania strony. Wszystkie etykiety, przyciski, komunikaty i błędy SHALL być przetłumaczone na polski i angielski.

#### Scenario: Keyboard and screen reader access
- **WHEN** użytkownik porusza się po bloku progów klawiaturą lub czytnikiem ekranu
- **THEN** każde pole ma etykietę identyfikującą metodę, miesiąc i poziom
- **AND** przyciski mają widoczny fokus i czytelne nazwy

#### Scenario: Mobile width
- **GIVEN** szerokość ekranu wynosi 375 px
- **WHEN** użytkownik otworzy blok progów
- **THEN** tabele mieszczą się w szerokości ekranu bez poziomego przewijania strony
- **AND** wartości są nadal edytowalne

#### Scenario: English interface
- **GIVEN** aktywny jest język angielski
- **WHEN** użytkownik otworzy blok progów
- **THEN** nazwy metod, miesięcy, poziomów, przycisków i komunikaty są po angielsku
