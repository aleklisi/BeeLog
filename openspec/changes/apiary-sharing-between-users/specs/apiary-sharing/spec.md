# Spec: Udostępnianie pasieczysk między użytkownikami

## ADDED Requirements

### Requirement: Model współpracowników pasieczyska
Aplikacja SHALL przechowywać współpracowników w podkolekcji Cloud Firestore `pasieczyska/{apiaryId}/collaborators/{normalizedEmail}`. Identyfikatorem dokumentu SHALL być znormalizowany adres e-mail. Pasieczysko SHALL mieć co najwyżej 10 współpracowników, a właściciel SHALL NOT być wpisywany jako współpracownik.
#### Scenario: Struktura dokumentu współpracownika
- **WHEN** właściciel dodaje współpracownika
- **THEN** dokument zawiera pola `email`, `role`, `addedAt` i `addedBy`
- **AND** `email` jest równe identyfikatorowi dokumentu

#### Scenario: Dodanie współpracownika
- **WHEN** właściciel dodaje adres `Jan.Kowalski@Example.com `
- **THEN** powstaje dokument `pasieczyska/{apiaryId}/collaborators/jan.kowalski@example.com`
- **AND** pola `email`, `role`, `addedAt` i `addedBy` są uzupełnione, a `email` jest znormalizowany

#### Scenario: Limit współpracowników
- **WHEN** pasieczysko ma już 10 współpracowników, a właściciel próbuje dodać kolejnego
- **THEN** aplikacja odrzuca operację i informuje o limicie 10 osób

#### Scenario: Właściciel nie jest współpracownikiem
- **WHEN** właściciel próbuje dodać własny adres e-mail jako współpracownika
- **THEN** aplikacja odrzuca operację i informuje, że nie można udostępnić pasieczyska samemu sobie

---

### Requirement: Role i macierz uprawnień
System SHALL rozróżniać role właściciela (`adminId`), edytora (`editor`) i podglądającego (`viewer`). Właściciel SHALL mieć pełny dostęp, edytor SHALL mieć prawo odczytu i zapisu danych pasieczyska bez prawa usunięcia pasieczyska i zarządzania współpracownikami, a podglądający SHALL mieć wyłącznie prawo odczytu. Domyślna rola nowego współpracownika SHALL wynosić `editor`.
#### Scenario: Edytor modyfikuje dane pasieczyska
- **WHEN** użytkownik z rolą `editor` zapisuje notatkę lub aktualizuje ul w udostępnionym pasieczysku
- **THEN** operacja jest dozwolona
- **AND** zmiana jest widoczna dla właściciela i innych osób z dostępem

#### Scenario: Edytor próbuje usunąć pasieczysko
- **WHEN** użytkownik z rolą `editor` próbuje usunąć pasieczysko
- **THEN** aplikacja i reguły Firestore odmawiają operacji

#### Scenario: Podglądający próbuje zapisać dane
- **WHEN** użytkownik z rolą `viewer` próbuje dodać notatkę lub zmienić ul
- **THEN** aplikacja nie udostępnia akcji zapisu, a reguły Firestore odmawiają operacji

#### Scenario: Domyślna rola edytora
- **WHEN** właściciel dodaje współpracownika bez wyboru roli
- **THEN** dokument otrzymuje rolę `editor`

---

### Requirement: Egzekwowanie dostępu w regułach Firestore
Reguły bezpieczeństwa Cloud Firestore SHALL egzekwować dostęp do pasieczyska i powiązanych danych na podstawie `request.auth.uid` oraz znormalizowanego `request.auth.token.email`. Reguły SHALL definiować helpery `isCollaborator(apiaryId)` i `canEditApiary(apiaryId)`. Gdy `request.auth.token.email` jest `null`, reguły SHALL odmawiać dostępu współpracownika.
#### Scenario: Właściciel ma pełny dostęp
- **WHEN** właściciel odczytuje lub zapisuje pasieczysko oraz jego ule
- **THEN** reguły zezwalają na operację na podstawie `adminId == request.auth.uid`

#### Scenario: Edytor zapisuje dane powiązane
- **WHEN** edytor zapisuje ul lub notatkę w udostępnionym pasieczysku
- **THEN** reguły zezwalają na zapis, ponieważ `canEditApiary(apiaryId)` zwraca prawdę

#### Scenario: Podglądający tylko czyta
- **WHEN** podglądający próbuje zapisać lub usunąć dane pasieczyska
- **THEN** reguły odmawiają operacji, a odczyt pozostaje dozwolony

#### Scenario: Osoba postronna
- **WHEN** zalogowany użytkownik bez dokumentu współpracy próbuje odczytać pasieczysko
- **THEN** reguły odmawiają dostępu

#### Scenario: Brak adresu e-mail w tokenie
- **WHEN** token uwierzytelnienia nie zawiera adresu e-mail, a użytkownik nie jest właścicielem
- **THEN** reguły odmawiają dostępu i nie powodują błędu porównania z `null`

---

### Requirement: Odkrywanie udostępnionych pasieczysk
Aplikacja SHALL umożliwiać zalogowanemu użytkownikowi odnalezienie pasieczysk udostępnionych jego adresowi e-mail poprzez zapytanie collection group po kolekcji `collaborators`. Projekt SHALL zawierać wymagany indeks collection group w `firestore.indexes.json`. Lista pasieczysk użytkownika SHALL łączyć pasieczyska własne i udostępnione bez duplikatów oraz SHALL oznaczać rolę.
#### Scenario: Użytkownik widzi udostępnione pasieczysko
- **WHEN** zalogowany użytkownik, którego adres e-mail ma dokument współpracy, otwiera listę pasieczysk
- **THEN** widzi udostępnione pasieczysko obok własnych
- **AND** widzi swoją rolę (`editor` lub `viewer`)

#### Scenario: Brak duplikatów
- **WHEN** użytkownik jest właścicielem pasieczyska i jednocześnie istnieje dokument współpracy z jego adresem
- **THEN** pasieczysko pojawia się na liście tylko raz, jako własne

#### Scenario: Zapytanie bez pełnego skanowania
- **WHEN** aplikacja pobiera udostępnione pasieczyska
- **THEN** korzysta z zapytania collection group z filtrem `email`
- **AND** nie pobiera wszystkich dokumentów `collaborators` ani wszystkich pasieczysk

#### Scenario: Zaproszenie bez logowania
- **WHEN** właściciel doda adres osoby, która nigdy nie logowała się do BeeLog
- **THEN** dokument współpracy istnieje, ale osoba nie widzi pasieczyska do momentu zalogowania się tym adresem

---

### Requirement: Interfejs sekcji Udostępnij
Ustawienia pasieczyska SHALL zawierać sekcję **Udostępnij**, widoczną wyłącznie dla właściciela, umożliwiającą dodawanie, zmianę roli i usuwanie współpracowników. Współpracownik SHALL widzieć wyłącznie własną rolę i zakres dostępu, bez listy współpracowników.
#### Scenario: Widok właściciela
- **WHEN** właściciel otwiera ustawienia pasieczyska
- **THEN** widzi listę współpracowników z adresem e-mail i rolą oraz formularz dodawania z wyborem roli
- **AND** może zmienić rolę lub usunąć współpracownika

#### Scenario: Widok współpracownika
- **WHEN** współpracownik otwiera ustawienia udostępnionego pasieczyska
- **THEN** widzi wyłącznie informację o własnej roli i zakresie dostępu
- **AND** nie widzi listy współpracowników ani formularza

#### Scenario: Walidacja i komunikaty
- **WHEN** właściciel dodaje lub zmienia współpracownika
- **THEN** błędy walidacji są pokazywane inline
- **AND** interfejs informuje, że dostęp zostanie przyznany przy następnym logowaniu zaproszonej osoby

#### Scenario: Właściciel widzi listę współpracowników
- **WHEN** właściciel otwiera ustawienia pasieczyska i przechodzi do sekcji **Udostępnij**
- **THEN** widzi wszystkich współpracowników wraz z rolami oraz formularz dodawania

#### Scenario: Współpracownik nie widzi sekcji zarządzania
- **WHEN** edytor lub podglądający otwiera ustawienia udostępnionego pasieczyska
- **THEN** nie widzi listy współpracowników ani formularza dodawania
- **AND** widzi wyłącznie swoją rolę i informację o zakresie dostępu

#### Scenario: Zmiana roli
- **WHEN** właściciel zmienia rolę współpracownika z `editor` na `viewer`
- **THEN** dokument współpracy zostaje zaktualizowany, a nowe uprawnienia obowiązują przy kolejnej operacji

#### Scenario: Usunięcie współpracownika
- **WHEN** właściciel usuwa współpracownika i potwierdza operację
- **THEN** dokument współpracy zostaje usunięty, a osoba natychmiast traci dostęp

#### Scenario: Próba usunięcia siebie przez właściciela
- **WHEN** właściciel próbuje usunąć własne konto z listy współpracowników
- **THEN** aplikacja nie udostępnia takiej akcji, a reguły odmawiają operacji

---

### Requirement: Walidacja zaproszenia
Aplikacja SHALL normalizować adres e-mail przez usunięcie otaczających spacji i zamianę na małe litery. Adres SHALL być poprawnym adresem e-mail. Aplikacja SHALL odrzucać zaproszenie własnego adresu właściciela, duplikat istniejącego współpracownika oraz dodanie powyżej limitu 10 współpracowników. Błędy SHALL być prezentowane inline w języku interfejsu.

#### Scenario: Normalizacja adresu
- **WHEN** właściciel wpisuje `  Anna.Nowak@Example.PL  `
- **THEN** aplikacja zapisuje identyfikator `anna.nowak@example.pl`

#### Scenario: Niepoprawny adres e-mail
- **WHEN** właściciel wpisuje wartość bez poprawnego formatu adresu e-mail
- **THEN** aplikacja blokuje dodanie i wyświetla komunikat o niepoprawnym adresie

#### Scenario: Duplikat
- **WHEN** właściciel próbuje dodać adres, który już jest współpracownikiem (także w innej wielkości liter)
- **THEN** aplikacja informuje o duplikacie i nie tworzy drugiego dokumentu

#### Scenario: Przekroczenie limitu
- **WHEN** na liście jest już 10 współpracowników
- **THEN** formularz dodawania jest zablokowany lub zwraca błąd limitu

---

### Requirement: Integracja z allowlistą logowania
Jeżeli allowlista logowania jest włączona (`config/accessControl.enabled == true`), zaproszenie SHALL być dozwolone wyłącznie dla adresu posiadającego dokument w `allowedEmails`. Sprawdzenie SHALL być egzekwowane w regułach Firestore, a interfejs SHALL pokazywać czytelny komunikat, gdy adres nie jest dozwolony. Zaproszenie SHALL NOT automatycznie dopisywać adresu do allowlisty.

#### Scenario: Zaproszenie osoby z allowlisty
- **WHEN** allowlista jest włączona, a zapraszany adres istnieje w `allowedEmails`
- **THEN** reguły zezwalają na utworzenie dokumentu współpracy

#### Scenario: Zaproszenie osoby spoza allowlisty
- **WHEN** allowlista jest włączona, a zapraszanego adresu nie ma w `allowedEmails`
- **THEN** reguły odmawiają utworzenia dokumentu współpracy
- **AND** interfejs informuje, że osoba musi zostać najpierw dodana do allowlisty w konsoli Firebase

#### Scenario: Brak automatycznego dopisywania
- **WHEN** właściciel zaprasza osobę spoza allowlisty
- **THEN** aplikacja nie tworzy dokumentu w `allowedEmails`
- **AND** nie zmienia konfiguracji `config/accessControl`

---

### Requirement: Brak wysyłki e-maili i moment przyznania dostępu
Zmiana SHALL NOT wysyłać e-maili ani powiadomień push. Dostęp SHALL być przyznawany na podstawie adresu e-mail z tokenu przy następnym logowaniu zaproszonej osoby. Interfejs SHALL informować, że zaproszenie nie wysyła wiadomości e-mail.

#### Scenario: Zaproszenie bez wysyłki e-maila
- **WHEN** właściciel dodaje współpracownika
- **THEN** żadna wiadomość e-mail nie jest wysyłana
- **AND** dokument współpracy pozostaje oczekujący do następnego logowania zaproszonej osoby

#### Scenario: Przyznanie dostępu przy logowaniu
- **WHEN** zaproszona osoba loguje się po raz pierwszy po dodaniu jej adresu
- **THEN** aplikacja pokazuje udostępnione pasieczysko na liście
- **AND** reguły Firestore zezwalają na dostęp zgodnie z rolą

---

### Requirement: Prywatność listy współpracowników
Pełną listę współpracowników SHALL móc odczytać wyłącznie właściciel pasieczyska. Współpracownik SHALL móc odczytać wyłącznie własny dokument współpracy, niezbędny do odkrycia pasieczyska i opuszczenia go. Współpracownicy SHALL NOT widzieć adresów e-mail innych współpracowników.

#### Scenario: Współpracownik nie widzi innych adresów
- **WHEN** edytor odczytuje dane pasieczyska
- **THEN** nie otrzymuje listy współpracowników ani adresów innych osób

#### Scenario: Odczyt własnego dokumentu współpracy
- **WHEN** współpracownik odczytuje `collaborators/{swójEmail}`
- **THEN** reguły zezwalają na odczyt tego jednego dokumentu
- **AND** odmawiają odczytu dokumentów innych współpracowników

#### Scenario: Próba odczytu cudzego dokumentu
- **WHEN** współpracownik próbuje odczytać dokument współpracy innego adresu
- **THEN** reguły odmawiają dostępu

---

### Requirement: Odebranie dostępu, opuszczenie i usunięcie konta
Usunięcie dokumentu współpracy SHALL natychmiast odbierać dostęp do pasieczyska. Właściciel SHALL móc usunąć każdego współpracownika poza sobą. Współpracownik SHALL móc usunąć wyłącznie własny dokument współpracy (opuścić pasieczysko). Przy usuwaniu konta aplikacja SHALL podjąć best-effort usunięcie dokumentów współpracy z adresem użytkownika, a udostępnione pasieczysko SHALL pozostać własnością właściciela.

#### Scenario: Natychmiastowe odebranie dostępu
- **WHEN** właściciel usuwa współpracownika
- **THEN** kolejna próba odczytu lub zapisu przez tę osobę jest odrzucana przez reguły
- **AND** pasieczysko znika z jej listy po odświeżeniu

#### Scenario: Opuszczenie pasieczyska
- **WHEN** współpracownik wybiera opuszczenie udostępnionego pasieczyska
- **THEN** jego dokument współpracy zostaje usunięty, a pasieczysko pozostaje nienaruszone dla właściciela

#### Scenario: Usunięcie konta współpracownika
- **WHEN** współpracownik usuwa konto
- **THEN** aplikacja podejmuje próbę usunięcia jego dokumentów współpracy
- **AND** pasieczysko i dane właściciela pozostają nietknięte

#### Scenario: Właściciel nie usuwa siebie
- **WHEN** właściciel próbuje usunąć własny dokument współpracy
- **THEN** operacja jest niedostępna w UI i odrzucana przez reguły

---

### Requirement: Testy i weryfikacja zmiany
Zmiana SHALL być weryfikowana testami reguł Firestore dla właściciela, edytora, podglądającego i osoby postronnej, testami odkrywania przez collection group oraz testem E2E przepływu zaproszenia, zmiany roli i odebrania dostępu. Testy SHALL być uruchamiane przez cele `make`.

#### Scenario: Testy reguł dla ról
- **WHEN** uruchamiane są testy reguł
- **THEN** weryfikują odczyt i zapis dla właściciela, edytora i podglądającego oraz odmowę dla osoby postronnej

#### Scenario: Test indeksu collection group
- **WHEN** uruchamiane są testy lub walidacja konfiguracji
- **THEN** indeks collection group dla `collaborators.email` jest obecny w `firestore.indexes.json`

#### Scenario: Test E2E udostępniania
- **WHEN** uruchamiany jest test E2E
- **THEN** obejmuje dodanie współpracownika, zmianę roli, widoczność pasieczyska u zaproszonej osoby i utratę dostępu po usunięciu
