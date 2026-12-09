# Spec: Dokumentacja całego projektu i opis działania poszczególnych funkcji

## ADDED Requirements

### Requirement: Struktura katalogu docs/ i indeks dokumentacji
Repozytorium **BeeLog** SHALL zawierać katalog `docs/` z indeksem, dokumentami architektury, developmentu, modelu danych i wdrożenia oraz katalogiem `docs/features/` z dokumentacją funkcji. `docs/README.md` SHALL zawierać krótki opis projektu, listę wszystkich dokumentów z jednozdaniowym opisem oraz sekcję „Jak czytać tę dokumentację”.
#### Scenario: Odnalezienie dokumentu z indeksu
- **WHEN** czytelnik otwiera `docs/README.md`
- **THEN** widzi listę wszystkich dokumentów w `docs/` wraz z jednozdaniowym opisem i linkiem do każdego z nich
- **AND** każdy link w indeksie prowadzi do istniejącego pliku

#### Scenario: Dodanie nowego dokumentu
- **WHEN** do `docs/` zostaje dodany nowy plik `.md`
- **THEN** zostaje również dopisany do indeksu `docs/README.md`
- **AND** `make docs_check` nie zgłasza braku linku ani nieistniejącego celu

#### Scenario: Link do katalogu
- **WHEN** dokument linkuje do katalogu, np. `[Funkcje](features/)`
- **THEN** katalog zawiera plik `README.md` albo `index.md`
- **AND** `make docs_check` uznaje taki link za poprawny tylko wtedy, gdy plik indeksu istnieje

---

### Requirement: Dokumentacja architektury i przepływu danych
`docs/architecture.md` SHALL opisywać architekturę BeeLog: podział na warstwy (Elm MVU, porty w `frontend/src/index.js`, moduł Firebase w `src/firebase.js`, Cloud Firestore, Firebase Auth, Hosting, analityka, PWA), strukturę katalogów `frontend/src`, `src`, `e2e`, `scripts`, `openspec` oraz przepływ zdarzeń między Elm, JavaScript i Firebase. Dokument SHALL zawierać co najmniej dwa diagramy Mermaid: diagram warstw architektury oraz diagram przepływu danych użytkownika.

#### Scenario: Zrozumienie przepływu danych
- **WHEN** czytelnik przegląda `docs/architecture.md`
- **THEN** rozumie, gdzie w repozytorium znajduje się logika widoku, logika domenowa, warstwa portów i integracja z Firestore
- **AND** diagram Mermaid przedstawia przepływ od akcji użytkownika przez Elm i porty do Firestore oraz z powrotem do widoku

#### Scenario: Renderowanie diagramów na GitHubie
- **WHEN** dokument jest wyświetlany na GitHubie
- **THEN** diagramy Mermaid renderują się bez dodatkowych narzędzi
- **AND** diagramy nie zawierają znaków ani składni psujących renderowanie

#### Scenario: Zmiana struktury katalogów
- **WHEN** w repozytorium zmienia się struktura katalogów istotna dla architektury
- **THEN** `docs/architecture.md` jest aktualizowany w tym samym zadaniu
- **AND** diagramy oraz opisy ścieżek pozostają zgodne z rzeczywistością

---

### Requirement: Przewodnik developerski i konfiguracja środowiska
`docs/development.md` SHALL opisywać wymagania wstępne, uruchomienie lokalne, konfigurację środowiska, tryb testowy E2E oraz wszystkie dostępne cele `make`. Dokument SHALL być zgodny z `Makefile`, `package.json`, `vite.config.mjs` i `src/firebase.js`.
#### Scenario: Pierwsze uruchomienie projektu
- **WHEN** nowy deweloper lub agent AI czyta `docs/development.md`
- **THEN** potrafi zainstalować zależności, uruchomić aplikację lokalnie i otworzyć ją pod `http://localhost:3000`
- **AND** wie, jak uruchomić emulatory Firebase oraz gdzie skonfigurować zmienne `VITE_FIREBASE_*`

#### Scenario: Uruchomienie testów
- **WHEN** czytelnik szuka sposobu uruchomienia testów
- **THEN** dokument wskazuje wyłącznie komendy `make` zgodne z regułą repozytorium
- **AND** opisuje różnicę między testami Elm, E2E, reguł Firestore i walidacją OpenSpec

#### Scenario: Rozbieżność komendy z Makefile
- **WHEN** komenda lub cel `make` zmienia się w `Makefile` albo `package.json`
- **THEN** `docs/development.md` jest aktualizowany w tym samym zadaniu
- **AND** dokument nie opisuje komend, które nie istnieją

---

### Requirement: Dokumentacja modelu danych i bezpieczeństwa
`docs/data-model.md` SHALL opisywać kolekcje Cloud Firestore oraz ich przeznaczenie, najważniejsze pola, klucz właściciela, relacje i odesłanie do `firestore.rules`. Dokument SHALL NOT kopiować pełnej treści reguł bezpieczeństwa — SHALL wskazywać `firestore.rules` jako źródło prawdy i opisywać model uprawnień.
#### Scenario: Sprawdzenie kolekcji i właściciela danych
- **WHEN** czytelnik szuka informacji o danej kolekcji Firestore
- **THEN** znajduje jej przeznaczenie, kluczowe pola, pole właściciela i powiązania z innymi kolekcjami
- **AND** wie, że egzekwowanie dostępu odbywa się w `firestore.rules`

#### Scenario: Zmiana modelu danych
- **WHEN** zmiana dodaje, usuwa lub przemianowuje kolekcję albo pole wykorzystywane w dokumentacji
- **THEN** `docs/data-model.md` jest aktualizowany w tym samym zadaniu
- **AND** dokument pozostaje spójny z regułami Firestore i kodem zapisującym dane

#### Scenario: Link do reguł bezpieczeństwa
- **WHEN** dokument opisuje uprawnienia
- **THEN** zawiera link do `firestore.rules` w repozytorium
- **AND** nie przedstawia uprawnień sprzecznych z rzeczywistymi regułami

---

### Requirement: Dokumentacja funkcji z ustaloną strukturą
Każdy plik w `docs/features/` SHALL opisywać jedną funkcję lub spójny moduł i SHALL zawierać sekcje: „Cel”, „Kto i kiedy używa”, „Przepływ użytkownika”, „Kluczowe stany i dane”, „Tryb ciemny i mobile”, „Ograniczenia i przypadki brzegowe” oraz „Powiązane specyfikacje OpenSpec”. Zakres SHALL obejmować co najmniej: pasieki i ule towarowe, trutowiska i uliki weselne, hodowlę matek, NFC i linki, ustawienia i konto, analitykę oraz funkcje planowane.

#### Scenario: Sprawdzenie działania wybranej funkcji
- **WHEN** użytkownik, współtwórca lub agent AI szuka informacji o działaniu konkretnej funkcji
- **THEN** dokument funkcji opisuje cel, użytkownika, przepływ, kluczowe stany i dane oraz ograniczenia
- **AND** wskazuje powiązane wymagania w `openspec/specs/`

#### Scenario: Funkcja z wieloma stanami
- **WHEN** dokument opisuje funkcję ze stanami, np. ulik weselny `(B)`, `(M)`, `(N)`, `(UNC)` albo etapy serii hodowlanej
- **THEN** wymienia wszystkie obsługiwane stany i dopuszczalne przejścia między nimi
- **AND** opisuje, co użytkownik widzi i może zrobić w każdym stanie

#### Scenario: Tryb ciemny i urządzenia mobilne
- **WHEN** dokument opisuje interfejs funkcji
- **THEN** zawiera notatki o działaniu w trybie ciemnym `dark:` i na ekranie telefonu
- **AND** wskazuje znane ograniczenia, np. wymóg Web NFC na Androidzie lub zachowanie drag-and-drop na dotyku

---

### Requirement: Rozdzielenie funkcji planowanych od dostępnych
`docs/features/planned-features.md` SHALL opisywać wyłącznie funkcje jeszcze niezaimplementowane, oznaczone jako planowane, z linkiem do odpowiedniej zmiany OpenSpec. Pozostałe dokumenty funkcji SHALL opisywać wyłącznie zachowanie dostępne w kodzie. Dokumentacja SHALL NOT przedstawiać funkcji planowanych jako dostępnych.

#### Scenario: Opis funkcji planowanej
- **WHEN** czytelnik otwiera `docs/features/planned-features.md`
- **THEN** każda pozycja jest wyraźnie oznaczona jako planowana i zawiera link do zmiany OpenSpec
- **AND** nie sugeruje, że funkcja jest już dostępna w aplikacji

#### Scenario: Wdrożenie funkcji planowanej
- **WHEN** planowana funkcja zostaje zaimplementowana
- **THEN** jej opis jest przenoszony z `planned-features.md` do właściwego dokumentu funkcji
- **AND** pozostaje oznaczony jako dostępny dopiero po potwierdzeniu działania w kodzie

---

### Requirement: Rozdział źródeł prawdy i linkowanie do OpenSpec
`docs/` SHALL opisywać obecne zachowanie systemu, `openspec/specs/` SHALL pozostawać źródłem prawdy dla wymagań, `README.md` SHALL pełnić rolę zwięzłego przeglądu, a `CHANGELOG.md` SHALL przechowywać historię zmian. Dokumenty w `docs/` SHALL linkować do właściwych plików `openspec/specs/<domena>/spec.md` zamiast kopiować treść wymagań.

#### Scenario: Czytelnik szuka wymagań
- **WHEN** czytelnik potrzebuje formalnych wymagań lub scenariuszy akceptacyjnych
- **THEN** dokumentacja kieruje go do odpowiedniej specyfikacji w `openspec/specs/`
- **AND** nie przedstawia skopiowanych wymagań jako własnego źródła prawdy

#### Scenario: Rozbieżność między docs a OpenSpec
- **WHEN** opis w `docs/` jest sprzeczny z aktualną specyfikacją OpenSpec
- **THEN** rozstrzygające są wymagania w `openspec/specs/`
- **AND** dokumentacja jest poprawiana, aby opisywać rzeczywiste, aktualne zachowanie

#### Scenario: Historia zmian
- **WHEN** czytelnik szuka historii zmian projektu
- **THEN** dokumentacja odsyła do `CHANGELOG.md`
- **AND** `docs/` nie duplikuje wpisów changeloga

---

### Requirement: Spójność językowa, terminologiczna i formatowanie linków
Dokumentacja w `docs/` SHALL być napisana po polsku, spójnie terminologicznie z `README.md`, z zachowaniem oryginalnego brzmienia nazw technicznych, komend, pól i identyfikatorów. Nazwy plików SHALL być w `kebab-case`, po angielsku, bez znaków diakrytycznych. Linki wewnętrzne SHALL być względne, bez znaków diakrytycznych w ścieżkach, i SHALL prowadzić do istniejących plików.

#### Scenario: Czytanie dokumentacji funkcji
- **WHEN** czytelnik czyta dowolny dokument w `docs/`
- **THEN** treść jest po polsku i używa terminologii spójnej z `README.md`
- **AND** nazwy techniczne, komendy i identyfikatory są zapisane w oryginalnym brzmieniu

#### Scenario: Dodanie linku wewnętrznego
- **WHEN** autor dodaje link do innego dokumentu w `docs/`
- **THEN** używa ścieżki względnej bez znaków diakrytycznych
- **AND** `make docs_check` potwierdza, że cel linku istnieje

#### Scenario: Link zewnętrzny
- **WHEN** dokument zawiera link do zasobu zewnętrznego, np. `https://firebase.google.com/...`
- **THEN** link pozostaje pełnym adresem `http(s)`
- **AND** `make docs_check` go nie weryfikuje i nie zgłasza błędu

---

### Requirement: Walidacja linków wewnętrznych przez make docs_check
Repozytorium SHALL zawierać skrypt `scripts/check-docs-links.mjs` oraz cel `make docs_check`. Skrypt SHALL korzystać wyłącznie z modułów wbudowanych Node, skanować pliki `.md` w `docs/` oraz `README.md`, sprawdzać linki względne i ścieżki plików, ignorować linki zewnętrzne, kotwice i bloki kodu, a przy błędach SHALL wypisać plik, linię i cel oraz zakończyć kodem `1`.
#### Scenario: Wszystkie linki poprawne
- **WHEN** uruchamiane jest `make docs_check`, a wszystkie linki wewnętrzne prowadzą do istniejących plików
- **THEN** skrypt kończy się kodem `0`
- **AND** wypisuje podsumowanie liczby sprawdzonych plików i linków

#### Scenario: Nieistniejący cel linku
- **WHEN** dokument zawiera link względny do pliku, który nie istnieje
- **THEN** `make docs_check` kończy się kodem `1`
- **AND** wypisuje plik źródłowy, numer linii oraz nieistniejący cel linku

#### Scenario: Linki pomijane
- **WHEN** dokument zawiera link zewnętrzny, `mailto:`, `tel:`, czystą kotwicę `#sekcja` albo przykład linku w bloku kodu
- **THEN** skrypt pomija taki link bez zgłaszania błędu
- **AND** nie próbuje pobierać zasobów sieciowych

#### Scenario: Uruchomienie z katalogu głównego repozytorium
- **WHEN** `make docs_check` jest uruchamiane z katalogu głównego repozytorium
- **THEN** skrypt poprawnie rozwiązuje ścieżki względem plików źródłowych
- **AND** wynik jest deterministyczny i niezależny od kolejności odczytu katalogów

---

### Requirement: Zakres walidacji docs_check i relacja do test_all
Cel `make docs_check` SHALL być dostępny i udokumentowany w `docs/development.md`, ale SHALL NOT być początkowo częścią `test_all` ani `all_test`. Włączenie go do pełnego zestawu testów SHALL wymagać osobnej, świadomej decyzji i aktualizacji dokumentacji.

#### Scenario: Uruchomienie pełnego zestawu testów
- **WHEN** uruchamiane jest `make test_all` lub `make all_test`
- **THEN** wykonywane są testy Elm, E2E i walidacja OpenSpec zgodnie z `Makefile`
- **AND** `docs_check` nie jest uruchamiane automatycznie w ramach tego zestawu

#### Scenario: Świadome uruchomienie walidacji dokumentacji
- **WHEN** autor zmienia dokumentację
- **THEN** uruchamia `make docs_check` ręcznie
- **AND** `docs/development.md` opisuje ten cel oraz jego obecny brak w `test_all`

#### Scenario: Późniejsze włączenie do test_all
- **WHEN** zespół zdecyduje o dodaniu `docs_check` do `test_all`
- **THEN** zmiana jest wykonywana jako osobna decyzja
- **AND** `docs/development.md` oraz odpowiednia specyfikacja są aktualizowane

---

### Requirement: Zasada utrzymania aktualności dokumentacji
Po każdej zmianie zachowania aplikacji, konfiguracji, struktury katalogów, komend lub modelu danych SHALL zostać zaktualizowany odpowiedni dokument w `docs/` w ramach tego samego zadania. Jeżeli zmiana nie wpływa na dokumentację, autor SHALL jawnie potwierdzić, że aktualizacja nie jest potrzebna. Zasada SHALL być spójna z regułą aktualizacji `README.md` opisaną w specyfikacji `readme-sync-and-ai-rule`.

#### Scenario: Zmiana zachowania funkcji
- **WHEN** zadanie zmienia zachowanie istniejącej funkcji
- **THEN** właściwy dokument w `docs/features/` jest aktualizowany w tym samym zadaniu
- **AND** `make docs_check` przechodzi po zmianie

#### Scenario: Zmiana bez wpływu na dokumentację
- **WHEN** zadanie ogranicza się do refaktoryzacji niewidocznej dla użytkownika i nie zmienia konfiguracji, struktury ani komend
- **THEN** autor weryfikuje `docs/` i jawnie potwierdza, że aktualizacja nie jest potrzebna
- **AND** nie wprowadza zbędnych zmian w dokumentacji

#### Scenario: Zmiana konfiguracji lub komendy
- **WHEN** zmienia się zmienna środowiskowa, cel `make`, port lub krok wdrożenia
- **THEN** `docs/development.md` lub `docs/deployment.md` jest aktualizowany w tym samym zadaniu
- **AND** dokumentacja nie opisuje starej konfiguracji

---

### Requirement: Obowiązkowa aktualizacja dokumentacji przez agenta AI
Każde zadanie agenta AI w repozytorium **BeeLog** SHALL kończyć się weryfikacją `docs/`. Zmiana zachowania, konfiguracji, struktury katalogów, komend lub modelu danych SHALL wymagać aktualizacji właściwego dokumentu w `docs/` w tym samym zadaniu. Brak wpływu na `docs/` SHALL wymagać jawnego potwierdzenia weryfikacji w podsumowaniu zadania. `AGENTS.md` SHALL zawierać tę regułę dla agentów AI.

#### Scenario: Agent implementuje nową funkcję
- **WHEN** agent AI implementuje nową funkcję opisaną w zmianie OpenSpec
- **THEN** dodaje albo aktualizuje właściwy dokument w `docs/features/`
- **AND** dopisuje nowy dokument do indeksu `docs/README.md`, jeśli go utworzył
- **AND** przenosi opis z `docs/features/planned-features.md`, jeśli funkcja była tam oznaczona jako planowana
- **AND** uruchamia `make docs_check`

#### Scenario: Agent zmienia konfigurację, komendę lub model danych
- **WHEN** zadanie agenta AI zmienia zmienną środowiskową, cel `make`, port, krok wdrożenia, kolekcję lub pole Firestore
- **THEN** agent aktualizuje odpowiednio `docs/development.md`, `docs/deployment.md` albo `docs/data-model.md`
- **AND** dokumentacja nie opisuje starej konfiguracji ani usuniętych pól

#### Scenario: Zmiana bez wpływu na dokumentację
- **WHEN** zadanie agenta AI ogranicza się do refaktoryzacji wewnętrznej, poprawki testów lub stylu bez wpływu na zachowanie, konfigurację, strukturę, komendy i model danych
- **THEN** agent weryfikuje `docs/` i pozostawia je bez zbędnych zmian
- **AND** w podsumowaniu zadania jawnie potwierdza, że dokumentacja została sprawdzona i nie wymaga aktualizacji

#### Scenario: Agent pomija aktualizację dokumentacji
- **WHEN** zadanie zmieniające zachowanie, konfigurację, strukturę, komendę albo model danych kończy się bez zmian w `docs/` i bez jawnego potwierdzenia braku wpływu
- **THEN** zadanie nie jest uznawane za ukończone
- **AND** brakująca aktualizacja dokumentacji jest uzupełniana przed ukończeniem zadania

#### Scenario: Reguła w AGENTS.md
- **WHEN** agent AI rozpoczyna pracę w repozytorium
- **THEN** `AGENTS.md` zawiera sekcję o utrzymaniu dokumentacji z obowiązkiem aktualizacji `docs/` w tym samym zadaniu
- **AND** reguła wskazuje `make docs_check` jako weryfikację linków wewnętrznych

---

### Requirement: Zakres zmiany ograniczony do dokumentacji i walidacji linków
Zmiana SHALL obejmować wyłącznie pliki w `docs/`, skrypt `scripts/check-docs-links.mjs`, cel `docs_check` w `Makefile`, minimalny link do dokumentacji w `README.md` oraz sekcję o utrzymaniu dokumentacji w `AGENTS.md`. Zmiana SHALL NOT modyfikować kodu Elm i JavaScript, reguł `firestore.rules`, konfiguracji Firebase/Vite ani testów aplikacji.

#### Scenario: Weryfikacja zakresu zmiany
- **WHEN** autor sprawdza diff przed zakończeniem zadania
- **THEN** diff zawiera wyłącznie pliki dokumentacji, skrypt walidacji linków, wpis w `Makefile`, link w `README.md` i regułę w `AGENTS.md`
- **AND** nie zawiera zmian w kodzie aplikacji ani w regułach bezpieczeństwa

#### Scenario: Uruchomienie testów zmiany
- **WHEN** zmiana jest gotowa
- **THEN** uruchamiane są `make test_openspec` oraz `make docs_check`
- **AND** `make elm_test` i `make e2e_test` nie są wymagane, ponieważ kod aplikacji nie został zmieniony

---

### Requirement: Kryteria akceptacji dokumentacji
Dokumentacja SHALL być uznana za gotową, gdy: istnieją wszystkie pliki wymienione w strukturze `docs/`, indeks linkuje do każdego z nich, każdy dokument funkcji ma wymagane sekcje, diagramy Mermaid są obecne w `architecture.md`, `make docs_check` przechodzi, `make test_openspec` przechodzi, `AGENTS.md` zawiera regułę aktualizacji dokumentacji przez agenta AI, a `README.md` zawiera działający link do `docs/README.md`.

#### Scenario: Odbiór zmiany dokumentacyjnej
- **WHEN** autor lub recenzent weryfikuje ukończenie zmiany
- **THEN** wszystkie pliki i sekcje wymagane w specyfikacji istnieją
- **AND** `AGENTS.md` zawiera wykonywalną regułę aktualizacji `docs/` przez agenta AI
- **AND** `make docs_check` oraz `make test_openspec` kończą się powodzeniem

#### Scenario: Brakujący dokument funkcji
- **WHEN** któryś z wymaganych plików w `docs/features/` nie istnieje
- **THEN** zmiana nie jest uznawana za ukończoną
- **AND** brakujący plik jest wskazany w podsumowaniu lub zadaniu do wykonania
