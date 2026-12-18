# Spec: Wdrożenie per klient (single-tenant) oraz aliasy środowisk

## ADDED Requirements

### Requirement: Domyślny model multi-tenant i opcjonalny single-tenant
BeeLog SHALL domyślnie działać jako jedno współdzielone wdrożenie multi-tenant obsługujące wielu użytkowników w jednym projekcie Firebase. Wdrożenie single-tenant per klient SHALL być opcją uzupełniającą, uruchamianą tylko na podstawie uzasadnienia: pełna izolacja danych, dedykowane środowisko, osobne rozliczanie lub wymagania organizacyjne klienta. Single-tenant SHALL NOT być domyślnym trybem wdrożenia.

#### Scenario: Domyślne wdrożenie współdzielone
- **WHEN** uruchamiane jest standardowe wdrożenie BeeLog
- **THEN** aplikacja korzysta z jednego współdzielonego projektu Firebase
- **AND** wszyscy użytkownicy pracują na tej samej instancji aplikacji

#### Scenario: Decyzja o wdrożeniu dedykowanym
- **WHEN** klient wymaga pełnej izolacji danych lub osobnego projektu
- **THEN** dopuszczalne jest uruchomienie osobnego wdrożenia single-tenant
- **AND** decyzja uwzględnia narzut na aktualizacje, utrzymanie, limity i koszty projektu

#### Scenario: Brak automatycznego single-tenant
- **WHEN** nowy użytkownik lub klient rejestruje się w aplikacji
- **THEN** system nie tworzy automatycznie osobnego projektu Firebase ani wdrożenia single-tenant

---

### Requirement: Konfiguracja środowiska przez zmienne Vite
Frontend SHALL pobierać konfigurację Firebase ze zmiennych środowiskowych Vite `VITE_FIREBASE_*`, a repozytorium SHALL zawierać `.env.example` z placeholderami i SHALL NOT commitować rzeczywistych plików `.env`/`.env.*`.

#### Scenario: Lista wymaganych zmiennych
- **WHEN** developer konfiguruje środowisko
- **THEN** dostępne są zmienne `VITE_FIREBASE_API_KEY`, `VITE_FIREBASE_AUTH_DOMAIN`, `VITE_FIREBASE_PROJECT_ID`, `VITE_FIREBASE_STORAGE_BUCKET`, `VITE_FIREBASE_MESSAGING_SENDER_ID` i `VITE_FIREBASE_APP_ID`
- **AND** opcjonalnie `VITE_FIREBASE_MEASUREMENT_ID`

#### Scenario: Wdrożenie domyślne z fallbackami
- **WHEN** budowana jest aplikacja bez pliku env dla wdrożenia domyślnego
- **THEN** używane są dotychczasowe fallbacki projektu `beelog-4ec14`
- **AND** aplikacja działa jak przed zmianą

#### Scenario: Build klienta bez wymaganej konfiguracji
- **WHEN** uruchamiany jest build `MODE=client-<name>` bez wymaganych zmiennych `VITE_FIREBASE_*`
- **THEN** build kończy się błędem z czytelnym komunikatem wskazującym brakujące zmienne
- **AND** nie powstaje build połączony z domyślnym projektem

#### Scenario: Brak sekretów w repozytorium
- **WHEN** developer dodaje konfigurację lokalną
- **THEN** pliki `.env` i `.env.*` z rzeczywistymi wartościami pozostają poza repozytorium
- **AND** `.gitignore` zawiera regułę `!.env.example`, a commitowany jest wyłącznie `.env.example` z placeholderami

---

### Requirement: Aliasy projektów Firebase
Repozytorium SHALL definiować alias `default` w `.firebaserc`. Inne aliasy SHALL wskazywać wyłącznie istniejące projekty Firebase. Wdrożenie SHALL wskazywać skonfigurowany alias przez Firebase CLI lub równoważny parametr celu Make.

#### Scenario: Lista aliasów
- **WHEN** developer sprawdza konfigurację Firebase
- **THEN** widzi `default` oraz aliasy tylko dla środowisk/klientów, których projekty istnieją

#### Scenario: Wdrożenie na skonfigurowany alias
- **WHEN** developer uruchamia wdrożenie z `TARGET=prod`
- **THEN** Firebase używa projektu przypisanego do aliasu `prod`
- **AND** nie modyfikuje projektu `default`

#### Scenario: Alias dla nieutworzonego projektu
- **WHEN** środowisko `dev`, `prod` lub klient nie ma jeszcze utworzonego projektu Firebase
- **THEN** repozytorium nie dodaje do `.firebaserc` aliasu z fikcyjnym project ID
- **AND** dokumentacja opisuje wymagane mapowanie jako placeholder

#### Scenario: Przykład w dokumentacji
- **WHEN** developer czyta dokumentację wdrożeniową
- **THEN** widzi kompletny przykład `client-example`
- **AND** przykład nie zawiera prawdziwych identyfikatorów ani danych klienta

#### Scenario: Przykładowy alias
- **WHEN** dokumentacja opisuje alias `client-example`
- **THEN** wyraźnie oznacza go jako fikcyjny placeholder
- **AND** `.firebaserc` nie przypisuje mu nieistniejącego project ID

---

### Requirement: Pliki środowiskowe i branding bez forków kodu
Projekt SHALL używać plików `.env.development`, `.env.production` i `.env.client-<name>`, a różnice między wdrożeniami SHALL wynikać wyłącznie z konfiguracji, bez forkowania kodu. Pliki z rzeczywistymi wartościami SHALL NOT być commitowane.

#### Scenario: Wybór pliku env
- **WHEN** uruchamiany jest build w trybie `development`, `production` lub `client-<name>`
- **THEN** Vite wczytuje odpowiedni plik `.env.*`
- **AND** zmienne trafiają do builda bez zmian w kodzie źródłowym

#### Scenario: Przykład konfiguracji klienta
- **WHEN** developer czyta repozytorium
- **THEN** dla fikcyjnego `client-example` dostępny jest `.env.client-example.example` z placeholderami
- **AND** rzeczywiste pliki `.env.client-<name>` pozostają poza repozytorium

#### Scenario: Branding wdrożenia
- **WHEN** wdrożenie ma ustawione `VITE_APP_NAME` i `VITE_DEPLOYMENT_NAME`
- **THEN** interfejs prezentuje skonfigurowaną nazwę aplikacji
- **AND** nazwa wdrożenia jest dostępna w konfiguracji aplikacji oraz w informacjach diagnostycznych builda

#### Scenario: Brak forka kodu
- **WHEN** powstaje nowe wdrożenie klienckie
- **THEN** nie tworzy się osobna gałąź ani kopia kodu aplikacji
- **AND** wszystkie różnice są opisane w plikach env i aliasach

---

### Requirement: Parametryzowane cele budowania i wdrażania
Projekt SHALL udostępniać cel `make build MODE=<tryb>` oraz `make deploy TARGET=<alias>`. `make build MODE=...` SHALL budować aplikację z właściwym plikiem env. `make deploy TARGET=...` SHALL uruchomić testy, zbudować aplikację dla wskazanego aliasu i wdrożyć ją do właściwego projektu Firebase. Wywołanie bez parametrów SHALL zachowywać dotychczasowe zachowanie wdrożenia domyślnego.

#### Scenario: Build dla trybu klienckiego
- **WHEN** developer uruchamia `make build MODE=client-example`
- **THEN** build korzysta z `.env.client-example`
- **AND** wynik zawiera konfigurację Firebase wskazanego klienta

#### Scenario: Deploy na wskazany alias
- **WHEN** developer uruchamia `make deploy TARGET=client-example`
- **THEN** wykonywane są testy i build, a następnie deploy do projektu wskazanego przez alias

#### Scenario: Jawne awaryjne pominięcie testów
- **WHEN** operator uruchamia `make deploy TARGET=<alias> SKIP_TESTS=1`
- **THEN** testy są pomijane wyłącznie na jawne żądanie operatora
- **AND** domyślne `make deploy TARGET=<alias>` nadal uruchamia wymagany zestaw testów przed buildem i wdrożeniem
- **AND** wdrożenie nie trafia do projektu `default`

#### Scenario: Zachowanie domyślne
- **WHEN** developer uruchamia `make build` lub `make deploy` bez parametrów
- **THEN** używane jest dotychczasowe wdrożenie domyślne
- **AND** nie trzeba zmieniać istniejących poleceń CI

---

### Requirement: Hosting, domeny i kanały preview
Każde wdrożenie klienckie SHALL móc korzystać z własnej domeny niestandardowej podłączonej w Firebase Hosting. Obecny rewrite `** -> /index.html` SHALL pozostać, aby obsługiwać routing oparty na ścieżce. Kanały preview (`firebase hosting:channel:deploy`) SHALL być opcjonalne i SHALL służyć do testów przed wdrożeniem produkcyjnym.

#### Scenario: Domena klienta
- **WHEN** klient ma własną domenę
- **THEN** domena jest podłączona do jego projektu Firebase Hosting
- **AND** aplikacja działa pod tą domeną bez zmian w kodzie

#### Scenario: Routing path-based
- **WHEN** odwiedzający otwiera `/nasze-pasieki` lub `/{slug}` na domenie klienta
- **THEN** Firebase Hosting zwraca `index.html`, a aplikacja obsługuje ścieżkę

#### Scenario: Test na kanale preview
- **WHEN** developer chce przetestować wdrożenie przed produkcją
- **THEN** może opcjonalnie utworzyć kanał preview i sprawdzić aplikację pod tymczasowym adresem

---

### Requirement: Izolacja danych, allowlisty i reguł per projekt
Wdrożenie single-tenant SHALL korzystać z osobnego projektu Firebase, co SHALL zapewniać odrębną bazę Firestore, konfigurację Auth, allowlistę i reguły bezpieczeństwa. Projekt SHALL NOT wykonywać zapytań ani współdzielić danych między projektami. Reguły `firestore.rules` i indeksy SHALL być wdrażane dla każdego projektu osobno.

#### Scenario: Odrębne dane
- **WHEN** dwa wdrożenia klienckie działają w osobnych projektach
- **THEN** dane jednego klienta nie są dostępne w drugim projekcie
- **AND** zapytania nie przekraczają granicy projektu

#### Scenario: Allowlista per projekt
- **WHEN** allowlista jest włączona w projekcie klienta
- **THEN** dotyczy wyłącznie użytkowników tego projektu
- **AND** nie wpływa na wdrożenie domyślne ani innych klientów

#### Scenario: Wdrożenie reguł
- **WHEN** zmieniane są reguły bezpieczeństwa lub indeksy
- **THEN** są wdrażane do każdego projektu objętego zmianą
- **AND** wersje reguł są spójne między środowiskami

---

### Requirement: Utrzymanie, limity kosztów i backup
Dokumentacja SHALL zawierać checklistę utrzymania wdrożenia: `git pull`, uruchomienie testów, build z właściwym env, deploy i smoke test obejmujący logowanie, listę pasieczysk, widok publiczny oraz zapis danych. Dokumentacja SHALL opisywać limity i koszty projektów Firebase oraz procedurę backupu/eksportu Firestore.

#### Scenario: Rutynowa aktualizacja wdrożenia
- **WHEN** opiekun wdrożenia wykonuje aktualizację
- **THEN** przechodzi checklistę: pull, testy, build, deploy, smoke test
- **AND** potwierdza działanie logowania, listy pasieczysk, widoku publicznego i zapisu

#### Scenario: Monitorowanie kosztów
- **WHEN** wdrożenie działa produkcyjnie
- **THEN** opiekun monitoruje limity i koszty projektu Firebase
- **AND** zna progi alarmowe oraz sposób ich podniesienia lub optymalizacji

#### Scenario: Backup danych
- **WHEN** wymagany jest backup lub eksport
- **THEN** dokumentacja opisuje procedurę eksportu Firestore
- **AND** wskazuje miejsce przechowywania kopii oraz częstotliwość

---

### Requirement: Dokumentacja wdrożeniowa i przykład bez danych klientów
Repozytorium SHALL zawierać dokumentację wdrożeniową opisującą model multi-tenant vs single-tenant, konfigurację env, aliasy, cele Make, domeny, checklistę utrzymania i backup. Dokumentacja SHALL zawierać jeden przykład `client-example` i SHALL NOT zawierać realnych identyfikatorów projektów, kluczy ani danych klientów.

#### Scenario: Kompletność dokumentacji
- **WHEN** developer chce uruchomić nowe wdrożenie klienckie
- **THEN** dokumentacja prowadzi go krok po kroku przez konfigurację env, alias i deploy
- **AND** zawiera checklistę weryfikacji po wdrożeniu

#### Scenario: Brak danych klientów
- **WHEN** dokumentacja jest przeglądana przed commitem
- **THEN** nie zawiera realnych identyfikatorów projektów, sekretów ani danych klientów
- **AND** przykład `client-example` jest wyraźnie oznaczony jako fikcyjny

#### Scenario: Aktualizacja dokumentacji
- **WHEN** zmienia się konfiguracja wdrożenia lub cele Make
- **THEN** dokumentacja jest aktualizowana w tej samej zmianie
- **AND** przykłady pozostają spójne z rzeczywistymi celami

---

### Requirement: Zakres poza automatycznym provisionowaniem
Zmiana SHALL NOT obejmować automatycznego tworzenia projektów Firebase, automatycznego rozliczania klientów, panelu administracyjnego do zarządzania wdrożeniami ani migracji danych między projektami. Te elementy SHALL być realizowane ręcznie lub w osobnych zmianach.

#### Scenario: Brak automatycznego provisioningu
- **WHEN** powstaje nowe wdrożenie klienckie
- **THEN** projekt Firebase i alias są konfigurowane ręcznie zgodnie z dokumentacją
- **AND** aplikacja nie tworzy projektów automatycznie

#### Scenario: Brak automatycznego rozliczania
- **WHEN** klient jest rozliczany osobno
- **THEN** rozliczanie odbywa się poza aplikacją
- **AND** zmiana nie dodaje modułu płatności ani fakturowania

---

### Requirement: Testy i weryfikacja wdrożeń
Zmiana SHALL być weryfikowana przez `make test_openspec`, build dla każdego obsługiwanego trybu (`development`, `production`, `client-example`) oraz przegląd dokumentacji pod kątem kompletności i braku danych klientów. Testy SHALL być uruchamiane przez cele `make`.

#### Scenario: Walidacja specyfikacji
- **WHEN** uruchamiane jest `make test_openspec`
- **THEN** specyfikacja przechodzi walidację OpenSpec

#### Scenario: Build każdego trybu
- **WHEN** uruchamiany jest build dla `development`, `production` i `client-example` z fikcyjną konfiguracją testową
- **THEN** każdy build kończy się sukcesem z właściwą konfiguracją env

#### Scenario: Przegląd dokumentacji
- **WHEN** zmiana jest gotowa do wdrożenia
- **THEN** dokumentacja zawiera wszystkie wymagane sekcje
- **AND** nie zawiera realnych danych klientów ani sekretów
