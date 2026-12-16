# collapsible-hive-settings

## MODIFIED Requirements

### Requirement: Niezależne zwijane sekcje w widoku ula i ulika
Widok szczegółów ulika weselnego (`UlikDetailView`) SHALL udostępniać dokładnie jeden zwijany nagłówek **„Ustawienia”** obejmujący wszystkie pola konfiguracyjne ulika. Widok szczegółów ula towarowego (`HiveDetailView`) SHALL NOT używać zwijanych sekcji; jego treść SHALL być podzielona na zakładki określone w specyfikacji `commercial-hive-detail-tabs`.

#### Scenario: Jeden nagłówek ustawień
- **WHEN** użytkownik otworzy szczegóły ulika weselnego
- **THEN** widzi jeden zwinięty nagłówek „Ustawienia”
- **AND** w widoku nie ma osobnych nagłówków dla danych, matki, NFC ani ustawień zaawansowanych

#### Scenario: Rozwinięcie wszystkich ustawień
- **WHEN** użytkownik aktywuje nagłówek „Ustawienia” w widoku ulika weselnego
- **THEN** widzi wszystkie ustawienia dostępne w tym widoku
- **AND** ponowna aktywacja ukrywa wszystkie te ustawienia

#### Scenario: Praca operacyjna pozostaje widoczna
- **WHEN** ustawienia ulika są zwinięte
- **THEN** bieżący stan i akcje ulika pozostają poza zwijaną treścią
- **AND** historia stanów ulika pozostaje poza zwijaną treścią

#### Scenario: Ul towarowy ma zakładki zamiast zwijanych sekcji
- **WHEN** użytkownik otworzy szczegóły ula towarowego
- **THEN** widzi pasek zakładek z aktywną zakładką „Stan ula i notatki”
- **AND** nie widzi zwijanych nagłówków „Ustawienia”, „Przegląd do oceny”, „Ramka pracy” ani „Monitorowanie warrozy”

#### Scenario: Drugi nagłówek tylko przy włączonej ocenie
- **WHEN** użytkownik otworzy szczegóły ula towarowego z zaznaczoną flagą „Ul w ocenie” przy włączonej globalnej ocenie
- **THEN** na pasku zakładek widzi zakładkę „Ocena”
- **AND** nie widzi drugiego zwijanego nagłówka „Przegląd do oceny”

#### Scenario: Ocena poza zwijaną treścią ustawień
- **WHEN** użytkownik otworzy zakładkę „Ustawienia” ula z włączoną oceną
- **THEN** formularz oceny nie jest częścią tej zakładki
- **AND** formularz oceny jest osiągalny wyłącznie w zakładce „Ocena”

#### Scenario: Brak oceny w uliku weselnym
- **WHEN** użytkownik otworzy szczegóły ulika weselnego
- **THEN** widok nie zawiera nagłówka ani formularza „Przegląd do oceny”
- **AND** widok nadal ma dokładnie jeden nagłówek „Ustawienia”

### Requirement: Podział pól na sekcje
Wszystkie pola konfiguracyjne ulika weselnego SHALL należeć do jednej zwijanej sekcji „Ustawienia”, bez osobnych nagłówków grup. Pola konfiguracyjne ula towarowego SHALL należeć do zakładek „Matka” i „Ustawienia” określonych w `commercial-hive-detail-tabs`.

#### Scenario: Pola konfiguracyjne ulika
- **WHEN** użytkownik rozwinie ustawienia ulika
- **THEN** widzi nazwę, typ, terminy, dane matki i NFC dostępne dla tego ulika

#### Scenario: Pola konfiguracyjne ula
- **WHEN** użytkownik otworzy kartę ula towarowego
- **THEN** dane matki znajdują się w zakładce „Matka”
- **AND** pozostałe pola konfiguracyjne, w tym przełączniki funkcji na górze, znajdują się w zakładce „Ustawienia”

### Requirement: Spójność wizualna z sekcjami Ustawień
Nagłówki zwijanej sekcji ulika weselnego SHALL używać jasnozielonej stylistyki znanej z panelu Ustawień, z czytelnym tekstem, chevronem i spójnymi odstępami w trybie jasnym i ciemnym (`dark:`). Pasek zakładek ula towarowego SHALL używać stylistyki przełącznika podwidoków hodowli matek określonej w `commercial-hive-detail-tabs`.

#### Scenario: Wygląd nagłówka sekcji
- **WHEN** użytkownik wyświetla nagłówek sekcji ulika
- **THEN** ma on jasnozieloną powierzchnię, czytelny tekst, chevron oraz spójne odstępy z sekcjami Ustawień

#### Scenario: Widok w trybie ciemnym
- **WHEN** użytkownik korzysta z trybu ciemnego w widoku ulika
- **THEN** nagłówek, chevron i rozwinięta treść mają czytelny kontrast i widoczny stan fokusu

#### Scenario: Spójność między ulem a ulikiem
- **WHEN** użytkownik porówna widok ula towarowego z widokiem ulika
- **THEN** ulik ma zwijany nagłówek z chevronem, a ul towarowy ma przyciski zakładek bez chevronów

### Requirement: Stan sesyjny bez trwałej persystencji
Stan rozwinięcia jedynej sekcji ustawień ulika weselnego SHALL być sesyjny i SHALL NOT być zapisywany w Firestore ani `localStorage`. Stan zakładki ula towarowego SHALL być sesyjny na zasadach określonych w `commercial-hive-detail-tabs`.

#### Scenario: Brak trwałego zapisu
- **WHEN** użytkownik zmieni stan rozwinięcia ustawień ulika
- **THEN** aplikacja nie zapisuje tego stanu w danych użytkownika ani w pamięci trwałej przeglądarki

#### Scenario: Reset na innym szczególe
- **WHEN** użytkownik przejdzie do szczegółów innego ulika weselnego
- **THEN** sekcja „Ustawienia” jest zwinięta

### Requirement: Testy przełączania i zachowania danych
Testy SHALL potwierdzać jeden przełącznik zwijanych ustawień w widoku ulika oraz pasek zakładek w widoku ula towarowego, a także zachowanie wartości pól i brak zapisu przy samym przełączaniu.

#### Scenario: Jeden przełącznik i komplet ustawień
- **WHEN** uruchomione są testy widoków ula i ulika
- **THEN** testy potwierdzają jeden nagłówek ustawień i dostępność wszystkich pól ulika po jego rozwinięciu
- **AND** potwierdzają zakładki ula towarowego oraz że samo przełączenie nie zapisuje ani nie czyści danych
