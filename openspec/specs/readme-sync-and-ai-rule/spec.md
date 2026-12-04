# readme-sync-and-ai-rule Specification

## Purpose

Defines how BeeLog documents current behavior and how AI agents keep its README accurate during repository work.

## Requirements

### Requirement: README zgodny z obecnym stanem kodu
Plik `README.md` w repozytorium **BeeLog** SHALL opisywać wyłącznie stan faktycznie obecny w kodzie i konfiguracji: dostępne funkcje, stos technologiczny, wymagania wstępne, komendy uruchomieniowe i testowe, zmienne środowiskowe oraz sposób wdrożenia. README SHALL NOT opisywać nieistniejących komend, usuniętych funkcji ani funkcji planowanych jako dostępnych.

#### Scenario: Weryfikacja komend względem repozytorium
- **WHEN** autor lub agent AI sprawdza komendy opisane w `README.md`
- **THEN** każda komenda istnieje w `Makefile` albo w `package.json`
- **AND** README nie zawiera komend usuniętych lub przemianowanych

#### Scenario: Weryfikacja funkcji względem kodu
- **WHEN** README opisuje funkcję aplikacji
- **THEN** funkcja istnieje w kodzie i jest zgodna z aktualnym `openspec/specs/`
- **AND** README nie przedstawia funkcji planowanej jako dostępnej

#### Scenario: Usunięcie lub zmiana funkcji
- **WHEN** funkcja zostaje usunięta albo zmienia nazwę lub zakres
- **THEN** `README.md` jest aktualizowany w tym samym zadaniu
- **AND** nie pozostają w nim odniesienia do starego zachowania

---

### Requirement: Wymagana struktura i kolejność sekcji README
`README.md` SHALL zawierać następujące sekcje w podanej kolejności: tytuł i jednozdaniowy opis, „Przegląd”, „Stos technologiczny”, „Szybki start”, „Konfiguracja środowiska”, „Skrypty i testy”, „Wdrożenie”, „Funkcje”, „Dokumentacja” oraz „Licencja”. Sekcje mogą mieć dodatkowe podsekcje, ale nie mogą być pominięte.

#### Scenario: Czytanie README po raz pierwszy
- **WHEN** nowa osoba otwiera `README.md`
- **THEN** w ciągu pierwszych sekcji rozumie, czym jest BeeLog, z czego jest zbudowany i jak uruchomić go lokalnie
- **AND** znajduje sekcję z testami, wdrożeniem, funkcjami, dokumentacją i licencją

#### Scenario: Brak wymaganej sekcji
- **WHEN** w `README.md` brakuje jednej z wymaganych sekcji
- **THEN** zmiana nie jest uznawana za ukończoną
- **AND** brakująca sekcja jest dodawana przed zakończeniem zadania

#### Scenario: Kolejność sekcji
- **WHEN** README jest przebudowywane
- **THEN** sekcje występują w kolejności określonej w wymaganiu
- **AND** „Szybki start” znajduje się przed szczegółową konfiguracją i wdrożeniem

---

### Requirement: Zwięzłość README i delegowanie szczegółów do docs/
`README.md` SHALL pozostawać zwięzłym przeglądem i punktem wejścia. Opis funkcji SHALL ograniczać się do krótkiego podsumowania z linkiem do odpowiedniego dokumentu w `docs/features/`; szczegóły architektury, modelu danych, developmentu i funkcji SHALL znajdować się w `docs/`, a nie w README.

#### Scenario: Opis funkcji w README
- **WHEN** README opisuje dostępną funkcję
- **THEN** podaje jej cel w 1–2 zdaniach lub na krótkiej liście
- **AND** linkuje do właściwego dokumentu w `docs/features/`

#### Scenario: Pokusa rozwinięcia szczegółów
- **WHEN** autor chce opisać w README szczegółowy przepływ, pola formularza lub wszystkie stany funkcji
- **THEN** przenosi te szczegóły do `docs/features/` i pozostawia w README link
- **AND** README nie zamienia się w podręcznik

#### Scenario: Brak katalogu docs/
- **WHEN** `docs/` jeszcze nie istnieje w momencie implementacji tej zmiany
- **THEN** README linkuje do `docs/README.md` tylko wtedy, gdy plik istnieje
- **AND** w przeciwnym razie sekcja „Dokumentacja” wskazuje planowany katalog bez tworzenia martwego linku

---

### Requirement: Rozdział odpowiedzialności README, CHANGELOG, docs i OpenSpec
`README.md` SHALL opisywać obecny stan projektu, `CHANGELOG.md` SHALL przechowywać historię zmian, `docs/` SHALL zawierać szczegółową dokumentację obecnego zachowania, a `openspec/specs/` SHALL pozostawać źródłem prawdy dla wymagań. README SHALL NOT duplikować wpisów changeloga ani kopiować wymagań ze specyfikacji.

#### Scenario: Czytelnik szuka historii zmian
- **WHEN** czytelnik chce sprawdzić, co zmieniło się w projekcie
- **THEN** README odsyła do `CHANGELOG.md`
- **AND** README nie zawiera własnej listy „co nowego” ani wpisów z datami

#### Scenario: Czytelnik szuka wymagań
- **WHEN** czytelnik potrzebuje formalnych wymagań lub scenariuszy akceptacyjnych
- **THEN** README kieruje do `openspec/specs/`
- **AND** nie przedstawia skopiowanych wymagań jako własnego źródła prawdy

#### Scenario: Sprzeczność README z docs lub OpenSpec
- **WHEN** README jest sprzeczny z `docs/` albo `openspec/specs/`
- **THEN** rozstrzygające jest aktualne zachowanie kodu i wymagania w `openspec/specs/`
- **AND** README jest poprawiany, aby opisywać rzeczywisty stan

---

### Requirement: Weryfikacja komend, konfiguracji i wdrożenia
README SHALL opisywać komendy, zmienne środowiskowe i kroki wdrożenia zgodnie z `Makefile`, `package.json`, `vite.config.mjs`, `src/firebase.js`, `firebase.json` oraz workflowami CI. Sekcja testów SHALL wskazywać wyłącznie komendy `make` zgodne z regułą repozytorium.

#### Scenario: Opis testów
- **WHEN** README opisuje uruchamianie testów
- **THEN** wskazuje cele `make`, takie jak `make elm_test`, `make e2e_test`, `make test_openspec` i `make all_test`
- **AND** nie instruuje bezpośredniego wywoływania `elm-test`, Playwrighta ani `openspec validate`

#### Scenario: Zmiana zmiennej środowiskowej
- **WHEN** dodana, usunięta lub zmieniona zostaje zmienna `VITE_FIREBASE_*` albo port deweloperski
- **THEN** sekcja „Konfiguracja środowiska” w README jest aktualizowana w tym samym zadaniu
- **AND** opis zgadza się z `src/firebase.js` i `vite.config.mjs`

#### Scenario: Zmiana kroku wdrożenia
- **WHEN** zmienia się build, hosting lub kolejność kroków wdrożenia
- **THEN** sekcja „Wdrożenie” jest aktualizowana w tym samym zadaniu
- **AND** opis zgadza się z `firebase.json` i `Makefile`

---

### Requirement: Oznaczanie funkcji planowanych
README SHALL zawierać wyraźnie oznaczoną podsekcję „Planowane funkcje” dla funkcji jeszcze niezaimplementowanych, z linkiem do odpowiedniej zmiany OpenSpec. Funkcje planowane SHALL NOT być prezentowane jako dostępne.

#### Scenario: Opis funkcji planowanej
- **WHEN** README wymienia funkcję, która nie została jeszcze wdrożona
- **THEN** znajduje się ona w podsekcji „Planowane funkcje” z oznaczeniem statusu
- **AND** zawiera link do właściwej zmiany OpenSpec

#### Scenario: Wdrożenie funkcji planowanej
- **WHEN** planowana funkcja zostaje zaimplementowana
- **THEN** jej opis jest przenoszony do sekcji dostępnych funkcji
- **AND** przestaje być oznaczona jako planowana

#### Scenario: Funkcja bez potwierdzenia w kodzie
- **WHEN** autor nie potrafi potwierdzić działania funkcji w kodzie
- **THEN** traktuje ją jako planowaną albo pomija w README
- **AND** nie opisuje jej jako dostępnej

---

### Requirement: Reguła obowiązkowej weryfikacji README w AGENTS.md
`AGENTS.md` SHALL zawierać regułę, że każde zadanie realizowane przez agenta AI kończy się weryfikacją `README.md`. Jeżeli zadanie zmienia funkcję, konfigurację, strukturę, komendę, zmienną środowiskową lub krok wdrożenia, agent SHALL zaktualizować README w tym samym zadaniu. Jeżeli zmiana nie wpływa na README, agent SHALL jawnie potwierdzić, że sprawdził README i aktualizacja nie jest potrzebna.

#### Scenario: Zadanie zmienia funkcję lub konfigurację
- **WHEN** agent AI wykonuje zadanie dodające lub zmieniające funkcję, opcję konfiguracji, komendę albo strukturę repozytorium
- **THEN** agent aktualizuje `README.md` w ramach tego samego zadania
- **AND** uruchamia wymagane testy przez `make`

#### Scenario: Zadanie nie wpływa na README
- **WHEN** agent AI wykonuje zmianę, która nie zmienia zachowania opisanego w README, funkcji, konfiguracji ani komend
- **THEN** agent weryfikuje `README.md` i pozostawia go bez zbędnych zmian
- **AND** w podsumowaniu zadania jawnie potwierdza, że README sprawdzono i aktualizacja nie była potrzebna

#### Scenario: Agent pomija weryfikację README
- **WHEN** zadanie zostało zakończone bez wzmianki o `README.md`
- **THEN** zadanie nie jest uznawane za zgodne z regułą repozytorium
- **AND** weryfikacja README jest uzupełniana przed uznaniem zadania za ukończone

---

### Requirement: Definicja zmian wymagających aktualizacji README
Aktualizacja `README.md` SHALL być wymagana, gdy zmiana dotyczy funkcji widocznej dla użytkownika, celu `make`/skryptu `npm`, zmiennej środowiskowej lub portu, kroku wdrożenia lub konfiguracji Firebase, struktury katalogów istotnej dla architektury, wymagań wstępnych albo licencji. Zmiany wewnętrzne bez wpływu na powyższe SHALL NOT wymagać aktualizacji treści, ale SHALL wymagać jawnego potwierdzenia weryfikacji.
#### Scenario: Zmiana README-worthy
- **WHEN** zmiana należy do którejkolwiek kategorii wymagającej aktualizacji README
- **THEN** README jest aktualizowany w tym samym zadaniu
- **AND** zmiana treści jest widoczna w diffie zadania

#### Scenario: Zmiana niewymagająca aktualizacji README
- **WHEN** zmiana jest refaktoryzacją wewnętrzną, poprawką testów jednostkowych lub zmianą stylu bez wpływu na zachowanie, konfigurację i komendy
- **THEN** README pozostaje bez zmian
- **AND** agent jawnie potwierdza, że zweryfikował README i nie wymaga on aktualizacji

#### Scenario: Wątpliwość co do kategorii zmiany
- **WHEN** autor nie jest pewien, czy zmiana wymaga aktualizacji README
- **THEN** traktuje zmianę jako wymagającą weryfikacji i sprawdza odpowiednie sekcje README
- **AND** w razie potrzeby dopisuje krótką, konkretną aktualizację zamiast pomijać temat

---

### Requirement: Brak sekretów i duplikacji historii w README
`README.md` SHALL NOT zawierać kluczy prywatnych, tokenów, haseł ani innych sekretów. Publiczna konfiguracja Firebase MAY być opisana jako zmienne środowiskowe, ale README SHALL NOT zawierać wartości wrażliwych. README SHALL NOT duplikować historii zmian z `CHANGELOG.md`.

#### Scenario: Opis konfiguracji Firebase
- **WHEN** README opisuje konfigurację Firebase
- **THEN** wymienia nazwy zmiennych `VITE_FIREBASE_*` i sposób ich ustawienia
- **AND** nie zawiera kluczy prywatnych, tokenów ani sekretów

#### Scenario: Historia zmian
- **WHEN** README jest aktualizowane po zakończeniu zadania
- **THEN** wpis historyczny trafia wyłącznie do `CHANGELOG.md`
- **AND** README pozostaje opisem stanu obecnego, bez listy dat i wersji

---

### Requirement: Zakres zmiany i walidacja
Zmiana SHALL obejmować wyłącznie `README.md`, `AGENTS.md` oraz pliki zmiany OpenSpec. Zmiana SHALL NOT modyfikować kodu Elm i JavaScript, reguł `firestore.rules`, konfiguracji Firebase/Vite ani testów aplikacji. Walidacja SHALL obejmować `make test_openspec`, a jeżeli w repozytorium istnieje `make docs_check`, również `make docs_check` dla linków wewnętrznych README.

#### Scenario: Weryfikacja zakresu zmiany
- **WHEN** autor sprawdza diff przed zakończeniem zadania
- **THEN** diff zawiera wyłącznie `README.md`, `AGENTS.md` i pliki zmiany OpenSpec
- **AND** nie zawiera zmian w kodzie aplikacji ani w regułach bezpieczeństwa

#### Scenario: Walidacja linków README
- **WHEN** README zawiera linki do `docs/` lub innych plików repozytorium, a `make docs_check` jest dostępne
- **THEN** `make docs_check` jest uruchamiane i kończy się powodzeniem
- **AND** żaden link wewnętrzny w README nie prowadzi do nieistniejącego pliku

#### Scenario: Brak celu docs_check
- **WHEN** `make docs_check` nie istnieje w momencie implementacji
- **THEN** autor ręcznie weryfikuje linki wewnętrzne w README
- **AND** nie dodaje do `Makefile` zmian wykraczających poza zakres tej zmiany

---

### Requirement: Kryteria akceptacji README i reguły AI
Zmiana SHALL być uznana za gotową, gdy `README.md` zawiera wszystkie wymagane sekcje w ustalonej kolejności, treść jest zgodna z kodem i konfiguracją, funkcje planowane są oddzielone od dostępnych, `AGENTS.md` zawiera regułę weryfikacji README, a `make test_openspec` przechodzi.

#### Scenario: Odbiór zmiany
- **WHEN** autor lub recenzent weryfikuje ukończenie zmiany
- **THEN** wszystkie wymagane sekcje README istnieją i są zgodne z repozytorium
- **AND** `AGENTS.md` zawiera wykonywalną regułę weryfikacji README
- **AND** `make test_openspec` kończy się powodzeniem

#### Scenario: Nieaktualna komenda lub funkcja
- **WHEN** w README pozostaje komenda lub funkcja, której nie ma w kodzie
- **THEN** zmiana nie jest uznawana za ukończoną
- **AND** nieaktualny fragment jest poprawiany lub usuwany przed zakończeniem zadania
