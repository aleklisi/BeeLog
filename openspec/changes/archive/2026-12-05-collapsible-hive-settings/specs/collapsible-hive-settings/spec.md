# Spec Delta

## MODIFIED Requirements

### Requirement: Niezależne zwijane sekcje w widoku ula i ulika
Widok szczegółów ula towarowego (`HiveDetailView`) oraz ulika weselnego (`UlikDetailView`) SHALL udostępniać dokładnie jeden zwijany nagłówek „Ustawienia”. Wszystkie pola konfiguracyjne widoku SHALL być zawarte w jego treści.

#### Scenario: Jeden nagłówek ustawień
- **WHEN** użytkownik otworzy szczegóły ula lub ulika
- **THEN** widzi jeden zwinięty nagłówek „Ustawienia”
- **AND** w widoku nie ma osobnych nagłówków dla danych, matki, NFC ani ustawień zaawansowanych

#### Scenario: Rozwinięcie wszystkich ustawień
- **WHEN** użytkownik aktywuje nagłówek „Ustawienia”
- **THEN** widzi wszystkie ustawienia dostępne w danym widoku
- **AND** ponowna aktywacja ukrywa wszystkie te ustawienia

#### Scenario: Praca operacyjna pozostaje widoczna
- **WHEN** ustawienia są zwinięte
- **THEN** edytor korpusów, notatki oraz bieżący stan i akcje ulika pozostają poza zwijaną treścią
- **AND** historia stanów ulika pozostaje poza zwijaną treścią

### Requirement: Podział pól na sekcje
Wszystkie pola konfiguracyjne ula i ulika SHALL należeć do jednej sekcji „Ustawienia”, bez osobnych nagłówków grup.

#### Scenario: Pola konfiguracyjne ula
- **WHEN** użytkownik rozwinie ustawienia ula
- **THEN** widzi nazwę, typ, parametry ramek, dane matki, NFC i ustawienia zaawansowane dostępne dla tego ula

#### Scenario: Pola konfiguracyjne ulika
- **WHEN** użytkownik rozwinie ustawienia ulika
- **THEN** widzi nazwę, typ, terminy, dane matki i NFC dostępne dla tego ulika

### Requirement: Zachowanie danych i brak niezamierzonego zapisu
Zwijanie i rozwijanie wspólnej sekcji ustawień SHALL NOT modyfikować danych ula, SHALL NOT czyścić wartości pól i SHALL NOT wywoływać zapisu do Firestore.

#### Scenario: Wartość zachowana po zwinięciu
- **WHEN** użytkownik zmieni pole ustawień, zwinie sekcję i ponownie ją rozwinie
- **THEN** pole pokazuje aktualną wartość modelu

#### Scenario: Przełączenie bez zapisu
- **WHEN** użytkownik zwinie lub rozwinie ustawienia
- **THEN** aplikacja nie zapisuje danych do Firestore ani nie pokazuje komunikatu o zapisie

### Requirement: Stan sesyjny bez trwałej persystencji
Stan rozwinięcia jedynej sekcji ustawień SHALL być sesyjny i SHALL NOT być zapisywany w Firestore ani `localStorage`.

#### Scenario: Brak trwałego zapisu
- **WHEN** użytkownik zmieni stan rozwinięcia ustawień
- **THEN** aplikacja nie zapisuje tego stanu w danych użytkownika ani w pamięci trwałej przeglądarki

#### Scenario: Reset na innym szczególe
- **WHEN** użytkownik przejdzie do szczegółów innego ula lub ulika
- **THEN** sekcja „Ustawienia” jest zwinięta

### Requirement: Testy przełączania i zachowania danych
Testy SHALL potwierdzać jeden przełącznik w każdym widoku, wspólne pokazywanie ustawień oraz zachowanie wartości i brak zapisu.

#### Scenario: Jeden przełącznik i komplet ustawień
- **WHEN** uruchomione są testy widoków ula i ulika
- **THEN** testy potwierdzają jeden nagłówek ustawień i dostępność wszystkich pól po jego rozwinięciu
- **AND** potwierdzają, że zwinięcie nie zapisuje ani nie czyści danych
