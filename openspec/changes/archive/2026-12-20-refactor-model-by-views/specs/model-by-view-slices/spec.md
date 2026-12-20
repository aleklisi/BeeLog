# Spec Delta: model-by-view-slices

## Purpose

Struktura `Model` aplikacji Elm jest kompozycją nazwanych plastrów: wspólnych `shell`, `data` i `config` oraz plastrów stanu efemerycznego per widok/obszar, przy zachowaniu zachowania aplikacji, konstruktorów `Msg`, kontraktu portów i danych 1:1.

## ADDED Requirements

### Requirement: Behavior-preserving regrouping
Regrupowanie pól `Model` SHALL NOT zmieniać zachowania aplikacji: tekstów UI, struktury HTML, `data-testid`, klas CSS, przepływów użytkownika, konstruktorów `Msg`, nazw i payloadów portów ani danych w Firestore. Dopuszczalna jest wyłącznie zmiana wewnętrznego kształtu rekordu `Model` i ścieżek dostępu do jego pól w Elm.

#### Scenario: Existing unit tests pass with unchanged assertions
- **WHEN** po dowolnej fazie uruchamiane jest `make elm_test`
- **THEN** wszystkie istniejące testy przechodzą bez zmiany asercji; zmienione są co najwyżej literały `Model` i ścieżki dostępu w kodzie oraz testach

#### Scenario: Existing E2E tests pass unchanged
- **WHEN** po dowolnej fazie uruchamiane jest `make e2e_test`
- **THEN** wszystkie scenariusze Playwright przechodzą bez zmiany selektorów, tekstów i kolejności kroków

### Requirement: Model is a composition of named slices
Po zakończeniu migracji główny rekord `Model` SHALL zawierać wyłącznie named slices.

#### Scenario: Model exposes the planned slices
- **WHEN** przegląda się definicję `Model` po migracji
- **THEN** zawiera `shell`, `data`, `config`, `apiaryList`, `hiveList`, `hiveDetail`, `ulikList`, `ulikDetail`, `todo`, `queenRearing`, `performance`, `publicProfile`, `settings`, `commercialHive` i `matingApiary`

### Requirement: Every Model field has exactly one owner slice
Każde pole bieżącego `Model` SHALL należeć do dokładnie jednego plastra zgodnie z mapą w `design.md`.

#### Scenario: Every current Model field has exactly one slice
- **WHEN** porównuje się mapę pól w `design.md` z listą pól `Model` przed migracją
- **THEN** każde pole występuje w mapie dokładnie raz, a typy plastrów w `Types/Core.elm` odtwarzają tę listę
- **AND** żadne pole płaskie nie pozostaje na głównym poziomie `Model`

#### Scenario: No flat field remains after migration
- **WHEN** po zakończeniu ostatniej fazy wyszukuje się w `frontend/src` odwołania do dawnych płaskich ścieżek typu `model.performanceTab`
- **THEN** nie ma żadnych trafień poza ewentualnymi komentarzami historycznymi, a kompilacja Elm przechodzi

### Requirement: Shared canonical data stays in one slice
Kanoniczne dane współdzielone przez kilka widoków (`apiaries`, `hives`, `uliki`, `notes`, `notesByHive`, `queenRearingData` z flagą załadowania oraz flagi paginacji) SHALL mieszkać wyłącznie w plastrach `data` i SHALL NOT być duplikowane w plastrach poszczególnych widoków.

#### Scenario: Edit in detail is visible on list without refresh
- **WHEN** użytkownik edytuje ul w karcie szczegółów i wraca do listy uli lub pasiek
- **THEN** lista pokazuje zaktualizowane dane z tego samego kanonicznego cache `data`, a `syncApiaryContents` działa jak przed migracją

#### Scenario: Todo projection refreshes from shared data
- **WHEN** zmienią się ule, uliki, notatki lub dane hodowli matek
- **THEN** `refreshTodo` przelicza projekcję To-Do z plastrów `data` i `shell` (zegar) tak jak przed migracją

### Requirement: Global and config slices are the cross-view exception
Stan globalny aplikacji (`shell`: uwierzytelnienie, bieżący widok, nawigacja i historia, motyw, język, komunikaty, zegar, deep-linki, zgoda/prywatność, menu, NFC, wspólny drag kolejności) oraz wartości konfiguracji (`config`: listy typów i linii, przełączniki sekcji, czasy hodowli, dane dostępowe Trello) SHALL móc być odczytywane przez każdy widok. Pozostałe pola odczytywać i zapisywać może przede wszystkim plaster właściciela danego widoku/obszaru.

#### Scenario: Settings values readable by other views
- **WHEN** widok listy uli potrzebuje listy typów ramek albo widok hodowli potrzebuje czasów etapów
- **THEN** odczytuje je z `config`, a ich edycja w ustawieniach nadal zapisuje się przez dotychczasowe porty

#### Scenario: Clock available to date-sensitive views
- **WHEN** widok To-Do, Performance lub hodowli matek oblicza daty względem dziś
- **THEN** używa `shell.currentDate`/`shell.currentEpoch` o dotychczasowej semantyce

### Requirement: View modules access their own slice
Każdy moduł widoku SHALL odczytywać stan efemeryczny wyłącznie z własnego plastra (oraz plastrów `shell`, `data`, `config`); stwierdzenie to weryfikuje przegląd kodu i wyszukiwanie odwołań, a wyjątki muszą być nazwane w `design.md` (np. współdzielony stan rozwijania sekcji detali w `shell`).

#### Scenario: Performance view reads only its slice and shared slices
- **WHEN** przegląda się `Views/Performance.elm` po migracji plastra `performance`
- **THEN** odwołuje się on wyłącznie do `model.performance.*`, `model.data.*`, `model.config.*` i `model.shell.*`, a nie do pól innych widoków

#### Scenario: Queen rearing subviews share the queenRearing slice
- **WHEN** użytkownik przełącza podwidoki hodowli matek (lista, kalendarz, zestawienia, dostępność, eksport)
- **THEN** wszystkie podwidoki czytają wspólny plaster `queenRearing`, a `queenRearingData` nadal pochodzi z `data`

### Requirement: Modal and form state belongs to the invoking view
Pola formularzy tworzenia, edycji, zmiany nazwy, usuwania i przenoszenia encji oraz flagi otwarcia ich modali SHALL należeć do plastra widoku/obszaru, który daną operację inicjuje (np. formularz nowego ula do `hiveList`, pola modala ulika weselnego do `ulikDetail`, formularz profilu publicznego do `publicProfile`, usuwanie konta do `settings`), niezależnie od miejsca renderowania modala.

#### Scenario: Creating a hive uses the hiveList slice
- **WHEN** użytkownik otwiera modal nowej pasieczyska-ula z listy uli towarowych i wypełnia formularz
- **THEN** pola formularza odczytuje i zapisuje plaster `hiveList`, a zapis przez port działa jak przed migracją

#### Scenario: Note editing state stays in hiveDetail
- **WHEN** użytkownik edytuje notatkę, dyktuje ją głosowo, filtruje tagi albo pracuje w panelu ramki pracy
- **THEN** stan tych kontrolek mieszka w plastrach `hiveDetail`, a dane notatek nadal w `data`

### Requirement: Phased migration after the Main split
Migracja SHALL rozpocząć się dopiero po fazach 0–3 zmiany `refactor-main-module-split` i SHALL postępować fazami per plaster, z których każda kończy się zielonym `make elm_test` i `make e2e_test`. Ukończenie tamtych faz 0–3 SHALL zostać potwierdzone przed pierwszą fazą tej zmiany.

#### Scenario: Phase gate before next slice
- **WHEN** kończona jest dowolna faza (np. plaster `performance`)
- **THEN** `make elm_test` i `make e2e_test` przechodzą w całości, zanim rozpocznie się kolejna faza

#### Scenario: Archive requires full suite
- **WHEN** zmiana jest gotowa do archiwizacji
- **THEN** `make all_test` (w tym `make test_openspec`) przechodzi w trybie strict, a `CHANGELOG.md` zawiera wpis o refaktorze bez modyfikacji wcześniejszych wpisów

### Requirement: Current domain slices cover recently added state
Stan nowych obszarów funkcjonalnych SHALL mieć własnego właściciela: podwidoki warrozy, poławiania pyłku i zbiorów pasieki towarowej należą do `commercialHive`, a wybór podwidoku trutowiska do `matingApiary`. Stan formularza oceny hodowlanej i szybkich akcji ula należy do `hiveDetail`; ustawienia modułów i progi warrozy należą do `config`.

#### Scenario: Commercial apiary substates stay together
- **WHEN** użytkownik przełącza zakładki warrozy, pyłku lub zbiorów w pasiece towarowej
- **THEN** stan filtrów, wykresów, ładowania i błędów jest odczytywany z `model.commercialHive`
- **AND** współdzielone dane źródłowe nadal pochodzą z `model.data`, a przełączniki i progi z `model.config`

#### Scenario: Mating apiary view state has a local owner
- **WHEN** użytkownik przełącza podwidok ulików lub ustawień trutowiska
- **THEN** aktywny podwidok jest przechowywany w `model.matingApiary`
- **AND** stan listy ulików i zapotrzebowania pozostaje w `model.ulikList`
