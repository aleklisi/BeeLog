# Allowed-emails-login-restriction Specification

## Purpose
Ogranicza logowanie autoryzowanych użytkowników do adresów e-mail z allowlisty w Cloud Firestore (`allowedEmails`) i konfiguracji `config/accessControl` (`enabled`, `admin`), nie zmieniając dostępu do widoków publicznych.

## Requirements

### Requirement: Przechowywanie allowlisty w Cloud Firestore
Aplikacja **BeeLog** SHALL przechowywać listę dozwolonych adresów e-mail w kolekcji Cloud Firestore `allowedEmails`. Identyfikatorem dokumentu SHALL być znormalizowany adres e-mail (małe litery, bez otaczających spacji). Istnienie dokumentu SHALL oznaczać, że dany adres jest dozwolony. Stan włączenia allowlisty SHALL być przechowywany w dokumencie `config/accessControl` w polu `enabled` typu boolean.

#### Scenario: Struktura danych allowlisty
- **WHEN** administrator dodaje osobę do allowlisty
- **THEN** w kolekcji `allowedEmails` powstaje dokument, którego identyfikator jest znormalizowanym adresem e-mail tej osoby
- **AND** samo istnienie dokumentu wystarcza do dopuszczenia adresu, bez dodatkowych pól

---

### Requirement: Adres kontaktowy administratora
Adres kontaktowy administratora SHALL być przechowywany w dokumencie `config/accessControl` w polu `admin` typu string.

#### Scenario: Odczyt adresu kontaktowego
- **WHEN** aplikacja wyświetla ekran „Brak dostępu”
- **THEN** adres kontaktowy pochodzi z pola `admin` dokumentu `config/accessControl`

---

### Requirement: Weryfikacja dostępu zalogowanego użytkownika
Aplikacja SHALL dopuszczać zalogowanego użytkownika do chronionych widoków i danych tylko wtedy, gdy dokument `config/accessControl` istnieje i zawiera poprawne pole `enabled`, a allowlista jest wyłączona (`enabled == false`) albo znormalizowany adres e-mail użytkownika ma dokument w kolekcji `allowedEmails`.

#### Scenario: Allowlista wyłączona
- **WHEN** allowlista jest wyłączona (`enabled == false`)
- **THEN** każdy poprawnie zalogowany użytkownik uzyskuje dostęp do chronionych widoków i danych

#### Scenario: Logowanie użytkownika z dozwolonym adresem e-mail
- **WHEN** allowlista jest włączona (`enabled == true`) i użytkownik loguje się kontem, którego znormalizowany adres e-mail ma dokument w `allowedEmails`
- **THEN** aplikacja przyznaje dostęp do chronionych widoków i danych użytkownika

#### Scenario: Próba logowania użytkownika spoza listy dozwolonych adresów
- **WHEN** allowlista jest włączona i użytkownik loguje się kontem, którego adresu e-mail nie ma w `allowedEmails`
- **THEN** aplikacja nie ładuje chronionych danych i wyświetla ekran „Brak dostępu” w trybie jasnym i ciemnym (`dark:`)
- **AND** ekran pokazuje adres e-mail, którym podjęto próbę logowania, oraz przycisk wylogowania
- **AND** ekran wyświetla komunikat „Nie masz dostępu do aplikacji, z prośbą o dostęp napisz do {admin}”, gdzie `{admin}` pochodzi z pola `admin` dokumentu `config/accessControl`; gdy pole jest puste lub go brakuje, wyświetlana jest wersja ogólna z prośbą o kontakt z administratorem

#### Scenario: Allowlista włączona, ale pusta
- **WHEN** allowlista jest włączona (`enabled == true`), a kolekcja `allowedEmails` jest pusta lub nie zawiera dokumentu użytkownika
- **THEN** aplikacja blokuje dostęp wszystkim użytkownikom (fail-closed)

---

### Requirement: Obsługa braku lub niepoprawnej konfiguracji allowlisty
Brak dokumentu `config/accessControl`, błąd odczytu lub niepoprawne pole `enabled` SHALL być traktowane jako jawny błąd konfiguracji, a nie jako allowlista wyłączona lub pusta. Reguły SHALL wtedy odmawiać dostępu do chronionych danych.

#### Scenario: Ekran błędu konfiguracji
- **WHEN** konfiguracja allowlisty jest niedostępna lub niepoprawna
- **THEN** aplikacja wyświetla odrębny ekran błędu konfiguracji, inny niż ekran „Brak dostępu”
- **AND** ekran zawiera informację o konieczności kontaktu z administratorem oraz przycisk wylogowania

#### Scenario: Brak dokumentu konfiguracji
- **WHEN** dokument `config/accessControl` nie istnieje
- **THEN** reguły bezpieczeństwa Firestore odmawiają dostępu do chronionych danych
- **AND** aplikacja pokazuje ekran błędu konfiguracji zamiast ekranu „Brak dostępu” lub danych użytkownika

#### Scenario: Niepoprawne pole enabled
- **WHEN** dokument `config/accessControl` istnieje, ale pole `enabled` nie jest wartością boolean
- **THEN** aplikacja traktuje konfigurację jako błędną i pokazuje ekran błędu konfiguracji

#### Scenario: Naprawa konfiguracji
- **WHEN** administrator uzupełni brakujący lub niepoprawny dokument `config/accessControl`
- **THEN** po ponownym zalogowaniu lub odświeżeniu stanu aplikacja stosuje allowlistę zgodnie z nową konfiguracją

---

### Requirement: Zarządzanie allowlistą wyłącznie poza aplikacją
Zarządzanie allowlistą SHALL odbywać się ręcznie w konsoli Firebase. Aplikacja SHALL NOT udostępniać panelu administracyjnego ani innego mechanizmu edycji listy, a klient SHALL NOT mieć prawa zapisu do kolekcji `allowedEmails` ani do dokumentu `config/accessControl`.

#### Scenario: Próba zapisu allowlisty przez klienta
- **WHEN** zalogowany klient próbuje dodać, zmienić lub usunąć dokument w `allowedEmails` albo `config/accessControl`
- **THEN** reguły bezpieczeństwa Firestore odrzucają operację

#### Scenario: Brak automatycznego dopisywania przy udostępnianiu
- **WHEN** użytkownik udostępnia pasieczysko innemu adresowi e-mail
- **THEN** adres ten NIE jest automatycznie dopisywany do allowlisty
- **AND** osoba spoza allowlisty musi zostać najpierw ręcznie dodana w konsoli Firebase

---

### Requirement: Egzekwowanie ograniczenia dostępu w regułach bezpieczeństwa bazy danych
Ograniczenie dostępu do chronionych danych w Cloud Firestore SHALL być egzekwowane po stronie reguł bezpieczeństwa (`firestore.rules`), niezależnie od warstwy interfejsu użytkownika. Allowlista SHALL być egzekwowana dla wszystkich kolekcji z danymi chronionymi, a nie tylko w warstwie Elm.

#### Scenario: Próba odczytu lub zapisu chronionych danych przez konto spoza allowlisty
- **WHEN** uwierzytelnione konto spoza listy dozwolonych adresów próbuje odczytać lub zapisać chronione dokumenty w Firestore
- **THEN** reguły bezpieczeństwa Firestore odrzucają operację

#### Scenario: Odczyt własnego statusu allowlisty przez klienta
- **WHEN** zalogowany użytkownik odczytuje dokument `allowedEmails` odpowiadający jego własnemu znormalizowanemu adresowi e-mail
- **THEN** reguły pozwalają mu odczytać wyłącznie ten jeden dokument
- **AND** klient nie może odczytać dokumentów allowlisty innych osób

---

### Requirement: Zachowanie dostępu do widoków publicznych bez logowania
Włączenie ograniczenia logowania do dozwolonych adresów e-mail SHALL NOT blokować publicznych stron i widoków niewymagających logowania (takich jak `/nazwa_pasieki` oraz publiczny katalog „Nasze pasieki”). Allowlista dotyczy wyłącznie części aplikacji wymagającej zalogowania.

#### Scenario: Odwiedzenie strony publicznej bez logowania
- **WHEN** niezalogowany odwiedzający otwiera widok publiczny niewymagający logowania
- **THEN** strona działa poprawnie bez wymuszania obecności na liście dozwolonych adresów e-mail

#### Scenario: Publiczne widoki niezależne od allowlisty
- **WHEN** allowlista jest włączona i zawiera ograniczoną liczbę adresów
- **THEN** publiczne widoki nadal działają dla osób spoza allowlisty, zgodnie z regułami tych widoków

---

### Requirement: Zakres egzekwowania
Allowlista SHALL być egzekwowana wyłącznie w warstwie Cloud Firestore oraz w interfejsie Elm. Zmiana SHALL NOT obejmować Cloud Storage, Cloud Functions ani analityki, ponieważ te usługi nie są obecnie używane przez aplikację.

#### Scenario: Brak wpływu na nieużywane usługi
- **WHEN** allowlista jest włączona
- **THEN** nie są wymagane zmiany w Cloud Storage, Cloud Functions ani w konfiguracji analityki

---

### Requirement: Spójność z udostępnianiem pasieczysk
Udostępnianie pasieczysk SHALL działać wyłącznie dla adresów e-mail znajdujących się na allowliście. Osoba spoza allowlisty SHALL NOT otrzymać dostępu do udostępnionego pasieczyska, dopóki nie zostanie ręcznie dopisana do listy w konsoli Firebase.

#### Scenario: Udostępnienie osobie spoza allowlisty
- **WHEN** użytkownik próbuje udostępnić pasieczysko adresowi, którego nie ma w `allowedEmails`
- **THEN** aplikacja informuje, że osoba musi najpierw znaleźć się na allowliście
- **AND** nie tworzy dostępu do pasieczyska dla tego adresu
