# Spec: Udostępnianie pasieczysk między użytkownikami

## ADDED Requirements

### Requirement: Model członkostwa w dokumencie pasieczyska
Aplikacja SHALL przechowywać współpracowników w dokumencie Cloud Firestore `pasieczyska/{apiaryId}` w polach `memberEmails` (lista znormalizowanych adresów e-mail) i `memberRoles` (mapa adres → rola). Właściciel SHALL pozostawać w polu `adminId` i SHALL NOT być wpisywany do `memberEmails`. Pasieczysko SHALL mieć co najwyżej 10 współpracowników. Brak pól `memberEmails`/`memberRoles` SHALL być traktowany jak brak współpracowników.
#### Scenario: Struktura członkostwa
- **WHEN** właściciel dodaje współpracownika
- **THEN** adres zostaje dopisany do `memberEmails`
- **AND** w `memberRoles` powstaje klucz równy temu adresowi z wartością `editor` lub `viewer`
- **AND** zbiór kluczy `memberRoles` jest równy zawartości `memberEmails`

#### Scenario: Dodanie współpracownika
- **WHEN** właściciel dodaje adres `Jan.Kowalski@Example.com `
- **THEN** do `memberEmails` trafia `jan.kowalski@example.com`
- **AND** `memberRoles["jan.kowalski@example.com"]` zawiera wybraną rolę

#### Scenario: Limit współpracowników
- **WHEN** pasieczysko ma już 10 wpisów w `memberEmails`, a właściciel próbuje dodać kolejny
- **THEN** aplikacja odrzuca operację, a reguły Firestore odmawiają zapisu
- **AND** interfejs informuje o limicie 10 osób

#### Scenario: Właściciel nie jest współpracownikiem
- **WHEN** właściciel próbuje dodać własny adres e-mail jako współpracownika
- **THEN** aplikacja odrzuca operację i informuje, że nie można udostępnić pasieczyska samemu sobie

#### Scenario: Pasieczysko bez współpracowników
- **WHEN** dokument pasieczyska nie zawiera pól `memberEmails` i `memberRoles`
- **THEN** aplikacja i reguły traktują pasieczysko jak nieudostępnione
- **AND** dostęp właściciela pozostaje bez zmian

---

### Requirement: Udostępnienie daje edycję wszystkich uli i ulików pasieczyska
Udostępnienie pasieczyska SHALL dawać współpracownikowi z rolą `editor` prawo odczytu i zapisu wszystkich uli i ulików, których pole `apiaryId` wskazuje to pasieczysko, oraz ich podkolekcji (notatki, historia). Dane SHALL NOT być kopiowane — właściciel i współpracownicy SHALL pracować na tych samych dokumentach.
#### Scenario: Edytor tworzy i zmienia ul towarowy
- **WHEN** edytor tworzy lub aktualizuje ul, którego `apiaryId` wskazuje udostępnione pasieczysko
- **THEN** operacja jest dozwolona
- **AND** zmiana jest widoczna dla właściciela i innych osób z dostępem

#### Scenario: Edytor zmienia ulik weselny
- **WHEN** edytor aktualizuje ulik weselny (trutowisko), którego `apiaryId` wskazuje udostępnione pasieczysko
- **THEN** operacja jest dozwolona, w tym zmiana stanu i historii ulika

#### Scenario: Edytor dodaje notatkę
- **WHEN** edytor dodaje lub usuwa notatkę w ulu należącym do udostępnionego pasieczyska
- **THEN** operacja jest dozwolona
- **AND** autorem notatki pozostaje konto edytora

#### Scenario: Edytor przenosi ul między pasieczyskami
- **WHEN** edytor przenosi ul z udostępnionego pasieczyska do innego pasieczyska, do którego ma prawo edycji
- **THEN** operacja jest dozwolona
- **AND** przeniesienie do pasieczyska bez prawa edycji jest odrzucane

#### Scenario: Wspólne dane bez duplikacji
- **WHEN** właściciel i edytor pracują na udostępnionym pasieczysku
- **THEN** istnieje jeden zestaw dokumentów uli, ulików i notatek
- **AND** aplikacja nie tworzy kopii danych dla współpracownika

---

### Requirement: Role i macierz uprawnień
System SHALL rozróżniać role właściciela (`adminId`), edytora (`editor`) i podglądającego (`viewer`). Właściciel SHALL mieć pełny dostęp. Edytor SHALL mieć prawo odczytu i zapisu pasieczyska oraz wszystkich powiązanych uli, ulików i podkolekcji, bez usuwania pasieczyska i zarządzania dostępem. Podglądający SHALL mieć wyłącznie prawo odczytu. Domyślna rola nowego współpracownika SHALL wynosić `editor`.
#### Scenario: Edytor modyfikuje dane pasieczyska
- **WHEN** użytkownik z rolą `editor` zmienia nazwę pasieczyska lub zapisuje ul, ulik albo notatkę w udostępnionym pasieczysku
- **THEN** operacja jest dozwolona

#### Scenario: Edytor próbuje usunąć pasieczysko
- **WHEN** użytkownik z rolą `editor` próbuje usunąć pasieczysko
- **THEN** aplikacja nie udostępnia akcji, a reguły Firestore odmawiają operacji

#### Scenario: Edytor próbuje zmienić typ lub własność
- **WHEN** edytor próbuje zmienić `apiaryType` albo `adminId`
- **THEN** reguły Firestore odmawiają operacji

#### Scenario: Edytor próbuje zarządzać współpracownikami
- **WHEN** edytor próbuje dodać, zmienić lub usunąć współpracownika
- **THEN** aplikacja nie udostępnia sekcji zarządzania, a reguły odmawiają zapisu pól członkostwa

#### Scenario: Edytor nie zmienia kolejności listy właściciela
- **WHEN** edytor próbuje zapisać nową kolejność pasieczysk
- **THEN** aplikacja wysyła aktualizację tylko dla pasieczysk, których użytkownik jest właścicielem
- **AND** reguły odmawiają edycji pola `order` w udostępnionym pasieczysku

#### Scenario: Podglądający próbuje zapisać dane
- **WHEN** użytkownik z rolą `viewer` próbuje dodać notatkę, zmienić ul albo nazwę pasieczyska
- **THEN** aplikacja nie udostępnia akcji zapisu, a reguły Firestore odmawiają operacji
- **AND** odczyt pasieczyska, uli i notatek pozostaje dozwolony

#### Scenario: Domyślna rola edytora
- **WHEN** właściciel dodaje współpracownika bez wyboru roli
- **THEN** `memberRoles` otrzymuje wartość `editor`
- **AND** zaproszona osoba może edytować wszystkie ule i uliki udostępnionego pasieczyska

---

### Requirement: Reguły Firestore oparte na dokumencie pasieczyska
Reguły Firestore SHALL egzekwować dostęp przez helpery oparte na `request.auth.uid`, `request.auth.token.email` i polach dokumentu pasieczyska (`adminId`, `memberEmails`, `memberRoles`). Operacje na dokumencie pasieczyska SHALL korzystać z `resource.data` bez `get()`, a operacje na ulach i podkolekcjach SHALL wykonywać co najwyżej jeden `get()` pasieczyska. Brak adresu e-mail w tokenie SHALL odmawiać dostępu współpracownika. `adminId` SHALL być niezmienny.
#### Scenario: Właściciel ma pełny dostęp
- **WHEN** właściciel odczytuje lub zapisuje pasieczysko oraz jego ule i uliki
- **THEN** reguły zezwalają na operację na podstawie `adminId == request.auth.uid`

#### Scenario: Edytor zapisuje dane powiązane
- **WHEN** edytor zapisuje ul, ulik lub notatkę w udostępnionym pasieczysku
- **THEN** reguły zezwalają na zapis, ponieważ `canEditApiary(apiaryId)` zwraca prawdę

#### Scenario: Podglądający tylko czyta
- **WHEN** podglądający próbuje zapisać lub usunąć dane pasieczyska
- **THEN** reguły odmawiają operacji, a odczyt pozostaje dozwolony

#### Scenario: Osoba postronna
- **WHEN** zalogowany użytkownik, którego adresu nie ma w `memberEmails`, próbuje odczytać pasieczysko lub jego ule
- **THEN** reguły odmawiają dostępu

#### Scenario: Brak adresu e-mail w tokenie
- **WHEN** token uwierzytelnienia nie zawiera adresu e-mail, a użytkownik nie jest właścicielem
- **THEN** reguły odmawiają dostępu i nie powodują błędu porównania z `null`

#### Scenario: Edytor nie może podmienić pól właściciela
- **WHEN** edytor aktualizuje dokument pasieczyska i próbuje zmienić `adminId`, `memberEmails` lub `memberRoles`
- **THEN** reguły odmawiają operacji

#### Scenario: Edytor aktualizuje tylko dozwolone pola
- **WHEN** edytor zmienia nazwę lub liczniki podsumowania pasieczyska
- **THEN** reguły zezwalają na aktualizację ograniczoną do dozwolonych pól
- **AND** pozostałe pola dokumentu pozostają niezmienione

---

### Requirement: Odkrywanie udostępnionych pasieczysk bez dodatkowego indeksu
Aplikacja SHALL odkrywać udostępnione pasieczyska zapytaniem `where('memberEmails', 'array-contains', email)` na kolekcji `pasieczyska`, bez `orderBy` i bez nowego indeksu. Sortowanie po `order` SHALL odbywać się po scaleniu w kliencie. Lista pasieczysk użytkownika SHALL łączyć pasieczyska własne i udostępnione bez duplikatów oraz SHALL oznaczać rolę.
#### Scenario: Użytkownik widzi udostępnione pasieczysko
- **WHEN** zalogowany użytkownik, którego adres e-mail występuje w `memberEmails`, otwiera listę pasieczysk
- **THEN** widzi udostępnione pasieczysko obok własnych
- **AND** widzi swoją rolę (`editor` lub `viewer`)

#### Scenario: Brak duplikatów
- **WHEN** użytkownik jest właścicielem pasieczyska i jednocześnie jego adres występuje w `memberEmails` innego pasieczyska
- **THEN** każde pasieczysko pojawia się na liście tylko raz
- **AND** własne pasieczysko ma rolę `owner`

#### Scenario: Zapytanie bez pełnego skanowania
- **WHEN** aplikacja pobiera udostępnione pasieczyska
- **THEN** korzysta z zapytania `array-contains` po `memberEmails`
- **AND** nie pobiera wszystkich dokumentów `pasieczyska`

#### Scenario: Brak nowego indeksu
- **WHEN** zmiana jest wdrażana
- **THEN** `firestore.indexes.json` nie zawiera nowego indeksu dla współpracowników
- **AND** zapytanie o udostępnienia działa na automatycznym indeksie pola tablicowego

#### Scenario: Zaproszenie bez logowania
- **WHEN** właściciel doda adres osoby, która nigdy nie logowała się do BeeLog
- **THEN** adres istnieje w `memberEmails`, ale osoba nie widzi pasieczyska do momentu zalogowania się tym adresem

---

### Requirement: Niski narzut wydajnościowy udostępniania
Udostępnianie SHALL NOT dodawać odczytów dokumentów pasieczysk ani uli ponad zapytania istniejące przed zmianą. Aplikacja SHALL NOT pobierać uli ani ulików udostępnionego pasieczyska, gdy liczniki podsumowania są aktualne, i SHALL renderować listę współpracowników bez dodatkowych odczytów. Zapisy liczników SHALL używać operacji atomowych, aby równoległa edycja nie gubiła zmian.
#### Scenario: Użytkownik bez udostępnień
- **WHEN** zalogowany użytkownik nie ma żadnych udostępnień
- **THEN** zapytanie o udostępnienia zwraca pusty wynik i nie pobiera dokumentów pasieczysk
- **AND** operacje na jego ulach i notatkach wykonują tyle samo sprawdzeń w regułach co przed zmianą

#### Scenario: Lista współpracowników bez dodatkowych odczytów
- **WHEN** właściciel otwiera sekcję **Udostępnij**
- **THEN** adresy i role pochodzą z już wczytanego dokumentu pasieczyska
- **AND** aplikacja nie pobiera osobnych dokumentów współpracowników

#### Scenario: Udostępnione pasieczysko z licznikami
- **WHEN** aplikacja wczytuje listę pasieczysk zawierającą udostępnione pasieczysko z licznikami podsumowania
- **THEN** nie pobiera uli ani ulików tego pasieczyska
- **AND** korzysta z zapisanych liczników

#### Scenario: Równoległa edycja liczników
- **WHEN** dwóch edytorów jednocześnie tworzy lub usuwa ule w tym samym pasieczysku
- **THEN** liczniki podsumowania są aktualizowane atomowo i nie gubią zmian

---

### Requirement: Interfejs sekcji Udostępnij
Ustawienia pasieczyska SHALL zawierać sekcję **Udostępnij**, widoczną wyłącznie dla właściciela, umożliwiającą dodawanie, zmianę roli i usuwanie współpracowników. Współpracownik SHALL widzieć wyłącznie własną rolę i zakres dostępu, bez listy współpracowników, oraz akcję opuszczenia pasieczyska. Akcje właściciela (usunięcie pasieczyska, zmiana typu, kolejność listy) SHALL NOT być dostępne dla współpracowników.
#### Scenario: Widok właściciela
- **WHEN** właściciel otwiera ustawienia pasieczyska
- **THEN** widzi listę współpracowników z adresem e-mail i rolą oraz formularz dodawania z wyborem roli
- **AND** może zmienić rolę lub usunąć współpracownika

#### Scenario: Widok współpracownika
- **WHEN** współpracownik otwiera ustawienia udostępnionego pasieczyska
- **THEN** widzi wyłącznie informację o własnej roli i zakresie dostępu
- **AND** nie widzi listy współpracowników ani formularza
- **AND** nie widzi akcji usunięcia pasieczyska, zmiany typu ani zmiany kolejności

#### Scenario: Walidacja i komunikaty
- **WHEN** właściciel dodaje lub zmienia współpracownika
- **THEN** błędy walidacji są pokazywane inline
- **AND** interfejs informuje, że dostęp zostanie przyznany przy następnym logowaniu zaproszonej osoby
- **AND** interfejs informuje, że zaproszenie nie wysyła wiadomości e-mail

#### Scenario: Zmiana roli
- **WHEN** właściciel zmienia rolę współpracownika z `editor` na `viewer`
- **THEN** dokument pasieczyska zostaje zaktualizowany, a nowe uprawnienia obowiązują przy kolejnej operacji

#### Scenario: Usunięcie współpracownika
- **WHEN** właściciel usuwa współpracownika i potwierdza operację
- **THEN** adres zostaje usunięty z `memberEmails` i `memberRoles`, a osoba natychmiast traci dostęp

#### Scenario: Plakietka udostępnionego pasieczyska
- **WHEN** użytkownik przegląda listę pasieczysk
- **THEN** udostępnione pasieczyska są oznaczone rolą `editor` lub `viewer`
- **AND** pasieczyska własne są oznaczone rolą `owner`

---

### Requirement: Walidacja zaproszenia
Aplikacja SHALL normalizować adres e-mail przez usunięcie otaczających spacji i zamianę na małe litery. Adres SHALL być poprawnym adresem e-mail. Aplikacja SHALL odrzucać zaproszenie własnego adresu właściciela, duplikat istniejącego współpracownika, rolę spoza `editor`/`viewer` oraz dodanie powyżej limitu 10 współpracowników. Błędy SHALL być prezentowane inline w języku interfejsu.
#### Scenario: Normalizacja adresu
- **WHEN** właściciel wpisuje `  Anna.Nowak@Example.PL  `
- **THEN** do `memberEmails` trafia `anna.nowak@example.pl`

#### Scenario: Niepoprawny adres e-mail
- **WHEN** właściciel wpisuje wartość bez poprawnego formatu adresu e-mail
- **THEN** aplikacja blokuje dodanie i wyświetla komunikat o niepoprawnym adresie

#### Scenario: Duplikat
- **WHEN** właściciel próbuje dodać adres, który już jest w `memberEmails` (także w innej wielkości liter)
- **THEN** aplikacja informuje o duplikacie i nie tworzy drugiego wpisu

#### Scenario: Przekroczenie limitu
- **WHEN** w `memberEmails` jest już 10 adresów
- **THEN** formularz dodawania jest zablokowany lub zwraca błąd limitu
- **AND** reguły Firestore odmawiają zapisu jedenastego wpisu

---

### Requirement: Integracja z allowlistą logowania
Przy włączonej allowliście (`config/accessControl.enabled == true`) współpraca SHALL działać wyłącznie dla adresów z `allowedEmails`. Interfejs SHALL ostrzec o tym wymogu i SHALL odmówić zaproszenia adresu spoza listy, gdy potrafi go zweryfikować pojedynczym odczytem `allowedEmails/{email}`. Wiążącą kontrolą SHALL być brama logowania allowlisty. Zaproszenie SHALL NOT dopisywać adresu do allowlisty ani zmieniać `config/accessControl`.
#### Scenario: Zaproszenie osoby z allowlisty
- **WHEN** allowlista jest włączona, a zapraszany adres istnieje w `allowedEmails`
- **THEN** aplikacja pozwala utworzyć wpis współpracy

#### Scenario: Zaproszenie osoby spoza allowlisty
- **WHEN** allowlista jest włączona, a zapraszanego adresu nie ma w `allowedEmails`
- **THEN** osoba ta nie uzyskuje dostępu do danych, ponieważ brama logowania allowlisty jej nie wpuszcza
- **AND** interfejs pokazuje komunikat, że adres musi zostać najpierw dodany do listy w konsoli Firebase
- **AND** gdy interfejs może zweryfikować adres, odmawia utworzenia wpisu współpracy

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
- **AND** wpis w `memberEmails` pozostaje oczekujący do następnego logowania zaproszonej osoby

#### Scenario: Przyznanie dostępu przy logowaniu
- **WHEN** zaproszona osoba loguje się po raz pierwszy po dodaniu jej adresu
- **THEN** aplikacja pokazuje udostępnione pasieczysko na liście
- **AND** reguły Firestore zezwalają na dostęp zgodnie z rolą

---

### Requirement: Widoczność listy współpracowników
Interfejs SHALL pokazywać pełną listę współpracowników wyłącznie właścicielowi. Współpracownik SHALL widzieć wyłącznie własną rolę i zakres dostępu. Pola `memberEmails` i `memberRoles` pozostają częścią dokumentu pasieczyska, więc współpracownik może je technicznie odczytać przez SDK; jest to świadomy kompromis wydajnościowy i SHALL NOT być wykorzystywany do prezentacji listy w interfejsie.
#### Scenario: Współpracownik nie widzi listy w interfejsie
- **WHEN** edytor lub podglądający otwiera ustawienia udostępnionego pasieczyska
- **THEN** nie widzi adresów ani ról innych współpracowników
- **AND** widzi wyłącznie własną rolę i zakres dostępu

#### Scenario: Właściciel widzi pełną listę
- **WHEN** właściciel otwiera sekcję **Udostępnij**
- **THEN** widzi wszystkie adresy i role współpracowników

---

### Requirement: Odbieranie dostępu, opuszczenie i usunięcie konta
Usunięcie adresu z `memberEmails` i `memberRoles` SHALL natychmiast odbierać dostęp do pasieczyska. Właściciel SHALL móc usunąć każdego współpracownika poza sobą. Współpracownik SHALL móc opuścić pasieczysko wyłącznie przez usunięcie własnego wpisu, bez możliwości zmiany innych wpisów lub pól. Przy usuwaniu konta aplikacja SHALL podjąć best-effort usunięcie własnego adresu z udostępnionych pasieczysk, a pasieczysko SHALL pozostać własnością właściciela.
#### Scenario: Natychmiastowe odebranie dostępu
- **WHEN** właściciel usuwa współpracownika
- **THEN** kolejna próba odczytu lub zapisu przez tę osobę jest odrzucana przez reguły
- **AND** pasieczysko znika z jej listy po odświeżeniu

#### Scenario: Opuszczenie pasieczyska
- **WHEN** współpracownik wybiera opuszczenie udostępnionego pasieczyska
- **THEN** jego adres zostaje usunięty z `memberEmails` i `memberRoles`, a pasieczysko pozostaje nienaruszone dla właściciela

#### Scenario: Próba usunięcia innego współpracownika
- **WHEN** współpracownik próbuje usunąć z `memberEmails` adres innej osoby
- **THEN** reguły Firestore odmawiają operacji

#### Scenario: Właściciel nie usuwa siebie
- **WHEN** właściciel próbuje usunąć własny adres z `memberEmails`
- **THEN** operacja jest niedostępna w UI i odrzucana przez reguły

#### Scenario: Usunięcie konta współpracownika
- **WHEN** współpracownik usuwa konto
- **THEN** aplikacja podejmuje próbę usunięcia jego adresu z udostępnionych mu pasieczysk
- **AND** pasieczysko i dane właściciela pozostają nietknięte

---

### Requirement: Testy i weryfikacja zmiany
Zmiana SHALL być weryfikowana testami reguł Firestore dla właściciela, edytora, podglądającego i osoby postronnej, testami zapisu członkostwa i opuszczenia pasieczyska, testami odkrywania przez `array-contains` oraz testem E2E przepływu zaproszenia, edycji ula i ulika przez zaproszoną osobę, zmiany roli i odebrania dostępu. Testy SHALL być uruchamiane przez cele `make`.
#### Scenario: Testy reguł dla ról
- **WHEN** uruchamiane są testy reguł
- **THEN** weryfikują odczyt i zapis dla właściciela, edytora i podglądającego oraz odmowę dla osoby postronnej
- **AND** weryfikują odmowę edycji pól właściciela i członkostwa przez edytora

#### Scenario: Test zapisu członkostwa
- **WHEN** uruchamiane są testy reguł
- **THEN** weryfikują dodanie, zmianę roli, usunięcie, limit 10, brak właściciela w `memberEmails` i spójność `memberEmails` z `memberRoles`

#### Scenario: Test opuszczenia pasieczyska
- **WHEN** uruchamiane są testy reguł
- **THEN** weryfikują, że współpracownik może usunąć wyłącznie własny wpis
- **AND** próba usunięcia wpisu innej osoby jest odrzucana

#### Scenario: Test konfiguracji indeksów
- **WHEN** uruchamiane są testy lub walidacja konfiguracji
- **THEN** potwierdzają, że nie dodano indeksu dla współpracowników

#### Scenario: Test E2E udostępniania
- **WHEN** uruchamiany jest test E2E
- **THEN** obejmuje dodanie współpracownika, edycję ula i ulika przez zaproszoną osobę, zmianę roli, widoczność pasieczyska u zaproszonej osoby i utratę dostępu po usunięciu
