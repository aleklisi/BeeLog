# Spec: Optymalizacja schematu bazy danych oraz testy wydajnościowe

## ADDED Requirements

### Requirement: Faza pomiaru bazowego przed optymalizacją
Zmiana SHALL być realizowana w dwóch fazach: najpierw pomiar bazowy obecnego zachowania, następnie optymalizacja. Pomiar SHALL obejmować co najmniej: First Contentful Paint, czas renderowania listy pasieczysk i uli, czas przełączania widoków, opóźnienie zapisu oraz liczbę odczytów i zapisów Firestore. Wyniki baseline SHALL być zapisane w repozytorium (np. w katalogu zmiany lub `docs/`) wraz z opisem środowiska i wersji danych.

#### Scenario: Zapis pomiaru bazowego
- **WHEN** uruchamiany jest pomiar na danych z generatora przed wprowadzeniem optymalizacji
- **THEN** powstaje raport z metrykami FCP, renderowania list, przełączania widoków, zapisu oraz liczbą odczytów/zapisów
- **AND** raport zawiera informację o wersji aplikacji, seedzie danych i środowisku emulatora

#### Scenario: Porównanie po optymalizacji
- **WHEN** optymalizacje zostaną wdrożone
- **THEN** pomiar jest powtarzany na tym samym seedzie i profilu
- **AND** wyniki są porównane z baseline w tym samym raporcie lub raporcie uzupełniającym

---

### Requirement: Rozdział danych podsumowania i szczegółów
Dokumenty pasieczysk, uli i ulików SHALL przechowywać wyłącznie pola potrzebne do renderowania listy oraz podsumowania, a historię i notatki SHALL ładować na żądanie. Aplikacja SHALL NOT pobierać całej historii ani wszystkich notatek przy wejściu w widok listy.

#### Scenario: Pola podsumowania pasieczyska
- **WHEN** użytkownik otwiera listę pasieczysk
- **THEN** dokument pasieczyska zawiera pola `name`, `apiaryType`, `adminId`, `order`, `hiveCount`, `ulikCount` i `updatedAt`
- **AND** liczniki `hiveCount` i `ulikCount` są dostępne bez dodatkowych zapytań

#### Scenario: Pola listy uli i ulików
- **WHEN** użytkownik otwiera listę uli lub ulików w pasieczysku
- **THEN** dokumenty zawierają nazwę, typ, stan, kolejność i podstawowe parametry potrzebne do renderowania listy
- **AND** aplikacja nie pobiera pełnej historii ani wszystkich notatek

#### Scenario: Ładowanie szczegółów po wyborze elementu
- **WHEN** użytkownik otwiera szczegóły ula lub ulika
- **THEN** aplikacja pobiera szczegóły i historię wyłącznie dla wybranego elementu lub w ograniczonym zakresie

---

### Requirement: Denormalizacja pól dostępu na dokumentach dzieci
Dokumenty uli, ulików i innych danych powiązanych z pasieczyskiem SHALL przechowywać `apiaryId` oraz `adminId`/`ownerUid`, aby reguły Firestore mogły sprawdzić dostęp bez `get()` po dokumencie pasieczyska. Reguły SHALL używać `get()` wyłącznie jako fallback.

#### Scenario: Pola dostępu na dokumencie dziecka
- **WHEN** użytkownik tworzy ul, ulik lub notatkę w pasieczysku
- **THEN** dokument otrzymuje `apiaryId` oraz `adminId`/`ownerUid` zgodne z pasieczyskiem
- **AND** wartości są walidowane przy zapisie

#### Scenario: Odrzucenie niespójnych pól dostępu
- **WHEN** klient próbuje zapisać ul z `apiaryId` lub `adminId` niezgodnym z pasieczyskiem
- **THEN** reguły Firestore odrzucają operację

#### Scenario: Brak `get()` w typowej ścieżce odczytu
- **WHEN** użytkownik odczytuje listę uli swojego pasieczyska
- **THEN** reguły weryfikują dostęp na podstawie pól dokumentu ula
- **AND** nie wykonują `get()` po dokumencie pasieczyska dla każdego elementu listy

---

### Requirement: Indeksy złożone i collection group
Projekt SHALL zawierać w `firestore.indexes.json` indeksy wymagane przez zapytania aplikacji. Indeksy SHALL być wersjonowane i SHALL obejmować zapytania listowe uli, ulików i pasieczysk. Zapytania SHALL korzystać z indeksów i SHALL NOT wymagać pełnego skanowania kolekcji.

#### Scenario: Indeks dla listy uli pasieczyska
- **WHEN** aplikacja pobiera ule posortowane po `order` w ramach `apiaryId`
- **THEN** zapytanie korzysta z indeksu `apiaryId + order`
- **AND** nie powoduje błędu braku indeksu ani pełnego skanowania

#### Scenario: Indeks dla listy pasieczysk
- **WHEN** aplikacja pobiera pasieczyska użytkownika posortowane po `order`
- **THEN** zapytanie korzysta z indeksu `adminId + order`

#### Scenario: Zachowanie istniejących indeksów
- **WHEN** wdrażana jest konfiguracja indeksów
- **THEN** indeksy `publicProfiles(published, updatedAt)` i `rearingBatches(userId, breederQueenId)` pozostają w `firestore.indexes.json`
- **AND** żadne istniejące zapytanie nie traci swojego indeksu

#### Scenario: Indeksy spoza zakresu
- **WHEN** specyfikacja udostępniania pasieczysk wprowadzi kolekcję współpracowników
- **THEN** indeks collection group `email` jest dodawany w tamtej zmianie
- **AND** niniejsza zmiana nie deklaruje indeksów dla nieistniejących zapytań

---

### Requirement: Zakres podzielony na specyfikacje Q1–Q10
Zmiana SHALL realizować zapytania i operacje Q1–Q10 w osobnych specyfikacjach `q1-apiary-list-query` … `q10-queen-rearing-legacy-migration`. Inwentarz w `design.md` SHALL pozostać źródłem prawdy dla lokalizacji i stanu kodu. Zapytania jednostkowe i już ograniczone SHALL pozostać bez zmian.

#### Scenario: Zapytania poza zakresem pozostają bez zmian
- **WHEN** aplikacja odczytuje profil publiczny, katalog profili lub dokument po identyfikatorze deep linku
- **THEN** te zapytania pozostają ograniczone i nie są przebudowywane w tej zmianie
- **AND** ich koszt jest raportowany jako pojedyncze odczyty, nie pełne skanowanie

---

### Requirement: Transakcyjne liczniki i przeliczanie
Liczniki `hiveCount` i `ulikCount` na dokumencie pasieczyska SHALL być aktualizowane transakcyjnie przy tworzeniu i usuwaniu elementów. Aplikacja SHALL udostępniać mechanizm przeliczenia liczników (recompute) naprawiający rozbieżności. Testy SHALL weryfikować zgodność liczników ze stanem faktycznym.

#### Scenario: Zwiększenie licznika przy dodaniu ula
- **WHEN** użytkownik dodaje ul do pasieczyska
- **THEN** w tej samej transakcji powstaje dokument ula i zostaje zwiększony `hiveCount`
- **AND** licznik jest widoczny na liście bez pobierania uli

#### Scenario: Zmniejszenie licznika przy usunięciu
- **WHEN** użytkownik usuwa ul
- **THEN** dokument ula zostaje usunięty, a `hiveCount` zmniejszony w transakcji

#### Scenario: Naprawa rozbieżności
- **WHEN** licznik nie zgadza się ze stanem faktycznym (np. po imporcie lub błędzie)
- **THEN** mechanizm recompute przelicza liczbę elementów i zapisuje poprawną wartość

---

### Requirement: Kompatybilność dekoderów i skrypt migracyjny
Dekodery Elm SHALL pozostawać wstecznie kompatybilne: brakujące pola nowego schematu SHALL otrzymywać bezpieczne wartości domyślne, a stare dokumenty SHALL nadal się renderować. Jeżeli zmiana schematu wymaga migracji danych, projekt SHALL zawierać skrypt migracyjny z trybem `--dry-run`. Skrypt SHALL NOT być uruchamiany na danych produkcyjnych w ramach tej zmiany.

#### Scenario: Odczyt starego dokumentu
- **WHEN** aplikacja odczytuje dokument bez nowych pól (np. bez `hiveCount`)
- **THEN** dekoder używa wartości domyślnej i widok renderuje się poprawnie

#### Scenario: Migracja w trybie dry-run
- **WHEN** uruchamiany jest skrypt migracyjny z `--dry-run`
- **THEN** skrypt raportuje planowane zmiany bez modyfikowania danych

#### Scenario: Brak migracji produkcji
- **WHEN** zmiana jest wdrażana
- **THEN** żadne dane produkcyjne nie są modyfikowane automatycznie
- **AND** ewentualna migracja wymaga osobnej decyzji i procedury

---

### Requirement: Deterministyczny generator danych testowych
Projekt SHALL zawierać generator danych w `scripts/load-test/`, który tworzy dane na podstawie stałego seeda i jest idempotentny (ponowne uruchomienie nie duplikuje danych). Generator SHALL działać wyłącznie na emulatorze Firebase i SHALL odmówić pracy, jeśli wykryje projekt produkcyjny.

#### Scenario: Powtarzalność danych
- **WHEN** generator zostanie uruchomiony dwukrotnie z tym samym seedem
- **THEN** powstaje ten sam zestaw danych (te same identyfikatory i wartości)
- **AND** drugie uruchomienie nie tworzy duplikatów

#### Scenario: Ochrona przed produkcją
- **WHEN** generator zostanie uruchomiony ze wskazaniem projektu produkcyjnego
- **THEN** kończy się błędem i nie zapisuje żadnych danych

#### Scenario: Czyszczenie danych
- **WHEN** użytkownik chce powtórzyć test od zera
- **THEN** generator udostępnia bezpieczne czyszczenie wyłącznie danych testowych na emulatorze

---

### Requirement: Profile obciążeniowe
Generator SHALL obsługiwać co najmniej dwa dokładnie zdefiniowane profile: (a) **profil hodowlany** — 10 użytkowników, po 200 ulików Mini Plus na użytkownika (2 000 ulików) oraz po 3 serie hodowli matek na użytkownika (30 serii), (b) **profil towarowy** — 30 użytkowników, po 100 uli towarowych na użytkownika (3 000 uli). Dane SHALL zawierać realistyczne notatki, historię i pola podsumowania.

#### Scenario: Uruchomienie profilu hodowlanego
- **WHEN** uruchamiany jest test z profilem hodowlanym
- **THEN** w emulatorze powstaje 10 użytkowników, 2 000 ulików Mini Plus i 30 serii hodowli matek
- **AND** każdy użytkownik ma 200 ulików i 3 serie

#### Scenario: Uruchomienie profilu towarowego
- **WHEN** uruchamiany jest test z profilem towarowym
- **THEN** w emulatorze powstaje 30 użytkowników i 3 000 uli towarowych
- **AND** każdy użytkownik ma 100 uli

#### Scenario: Realistyczne dane
- **WHEN** generator tworzy dane
- **THEN** dokumenty zawierają pola podsumowania, notatki i historię zgodne z modelem aplikacji

---

### Requirement: Metryki i progi wydajnościowe
Test wydajnościowy SHALL mierzyć First Contentful Paint, czas renderowania listy, czas przełączania widoków, opóźnienie zapisu oraz liczbę odczytów i zapisów Firestore. Progi SHALL wynosić: FCP < 2,5 s, render listy < 2 s, narzut odczytów poza dokumentami strony < 10 na wejście w listę oraz brak pełnego skanowania kolekcji. Przekroczenie progu SHALL być traktowane jako błąd testu lub wymagać udokumentowanego wyjątku.

#### Scenario: Pomiar metryk
- **WHEN** uruchamiany jest scenariusz wydajnościowy
- **THEN** raport zawiera FCP, czas renderowania listy, czas przełączania widoków, opóźnienie zapisu oraz liczbę odczytów/zapisów
- **AND** raport rozdziela odczyty dokumentów strony od narzutu (agregacje, `get()` w regułach, liczniki)
- **AND** dokumenty strony są oczekiwanym kosztem i nie wliczają się do progu narzutu

#### Scenario: Przekroczenie progu narzutu
- **WHEN** jedno wejście w listę generuje 10 lub więcej odczytów narzutu poza dokumentami strony
- **THEN** test kończy się błędem lub wymaga jawnego, udokumentowanego wyjątku

#### Scenario: Wykrycie pełnego skanowania
- **WHEN** zapytanie pobiera całą kolekcję zamiast ograniczonego zakresu
- **THEN** test lub przegląd zapytań oznacza to jako naruszenie progu

---

### Requirement: Cel `make load_test` i dokumentacja
Projekt SHALL udostępniać cel `make load_test`, który uruchamia emulator, zasiewa dane wybranego profilu i wykonuje scenariusze pomiarowe. Dokumentacja SHALL opisywać profile, seed, metryki, progi, sposób interpretacji wyników oraz różnice między emulatorem a produkcją.

#### Scenario: Uruchomienie testu jedną komendą
- **WHEN** developer uruchamia `make load_test`
- **THEN** emulator startuje, dane zostają zasiane, a scenariusze pomiarowe wykonane
- **AND** wynik zawiera raport metryk i informację o przekroczeniach progów

#### Scenario: Dokumentacja testów
- **WHEN** developer chce zrozumieć wyniki
- **THEN** dokumentacja wyjaśnia profile, seed, metryki, progi i ograniczenia emulatora

#### Scenario: Brak wpływu na zwykłe testy
- **WHEN** uruchamiane są `make elm_test`, `make e2e_test` lub `make rules_test`
- **THEN** testy wydajnościowe nie uruchamiają się automatycznie i nie spowalniają zestawu

---

### Requirement: Testy i weryfikacja zmiany
Zmiana SHALL być weryfikowana testami jednostkowymi dekoderów i logiki liczników, testami reguł dla zdenormalizowanych pól dostępu oraz testami E2E na danych z generatora. Testy SHALL być uruchamiane przez cele `make`.

#### Scenario: Testy dekoderów
- **WHEN** uruchamiane są testy jednostkowe
- **THEN** pokrywają stare i nowe kształty dokumentów oraz wartości domyślne

#### Scenario: Testy reguł dla pól dostępu
- **WHEN** uruchamiane są testy reguł
- **THEN** weryfikują dostęp na podstawie `apiaryId` i `adminId`/`ownerUid` oraz odrzucenie niespójnych wartości

#### Scenario: Test E2E na danych z generatora
- **WHEN** uruchamiany jest test E2E z zasianymi danymi
- **THEN** obejmuje renderowanie listy, paginację, otwarcie szczegółów i zapis zmiany
