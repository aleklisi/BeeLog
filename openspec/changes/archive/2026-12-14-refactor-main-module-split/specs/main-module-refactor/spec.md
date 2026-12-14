# Spec Delta: main-module-refactor

## Purpose

Podział `frontend/src/Main.elm` na małe moduły (widoki, handlery update, porty, helpery) przy zachowaniu zachowania aplikacji, kontraktu portów i danych 1:1. Obejmuje też — jako osobno zatwierdzane fazy — podział `QueenRearing/Domain.elm`, `Views/QueenRearing.elm`, `Views/HiveDetail.elm`, `Todo/Rules.elm`, `I18n.elm`, `frontend/src/index.js` i `Types/Core.elm` według map funkcji→moduł w `design.md`. Faza podziału `I18n.elm` została 2026-12-13 zastąpiona osobną zmianą `split-i18n-by-view` i nie jest realizowana w tej zmianie.

## ADDED Requirements

### Requirement: Behavior-preserving extraction
Refaktor SHALL NOT zmieniać zachowania aplikacji: tekstów UI, struktury HTML, atrybutów `data-testid`, klas CSS, przepływów użytkownika, konstruktorów `Msg`, pól `Model` ani kontraktu portów z `frontend/src/index.js`. Jedyna dopuszczalna zmiana w kodzie spoza `frontend/src/Main.elm` i nowych modułów to importy w `frontend/tests/*.elm`.

#### Scenario: Existing unit tests pass unchanged expectations
- **WHEN** po dowolnej fazie uruchamiane jest `make elm_test`
- **THEN** wszystkie istniejące testy przechodzą bez zmiany asercji, a zmienione są wyłącznie ścieżki importów helperów

#### Scenario: Existing E2E tests pass unchanged expectations
- **WHEN** po dowolnej fazie uruchamiane jest `make e2e_test`
- **THEN** wszystkie istniejące scenariusze Playwright przechodzą bez zmiany selektorów, tekstów i kolejności kroków
- **AND** `frontend/src/index.js` nie wymagał zmian w fazach 0–3

#### Scenario: Port contract preserved
- **WHEN** definicje portów są przenoszone do modułu `Ports`
- **THEN** nazwy portów, kierunki (komenda/subskrypcja) i typy payloadów są identyczne jak w `Main.elm` przed przeniesieniem
- **AND** pełny build produkcyjny (`make build`) przechodzi, co dowodzi kontraktu Elm↔JS

### Requirement: View functions extracted to Views modules
Każda funkcja generująca HTML, która przed refaktorem mieszkała w `Main.elm`, SHALL mieszkać w dedykowanym module `frontend/src/Views/<Widok>.elm` o dotychczasowej sygnaturze, a `view` w `Main` SHALL pozostać wyłącznie cienkim dyspozytorem po `authState`/`viewState` składającym nagłówek, powiadomienia, widok bieżący, baner zgody i modale w dotychczasowej kolejności.

#### Scenario: Header and notifications come from their own modules
- **WHEN** użytkownik jest zalogowany i przechodzi między sekcjami
- **THEN** nagłówek renderuje `Views.Header.headerView`, a powiadomienia `Views.Notifications.notificationsView`
- **AND** treść, klasy i interakcje są identyczne jak przed wycinkiem

#### Scenario: Public views come from their own modules
- **WHEN** użytkownik wylogowany otwiera stronę publiczną, katalog publiczny albo politykę prywatności
- **THEN** widok renderują odpowiednio `Views.PublicProfile`, `Views.PublicDirectory`/`Views.PublicHeader` oraz `Views.PrivacyPolicy`
- **AND** trasa i ładowanie danych przez porty działają jak przed wycinkiem

#### Scenario: Modals come from their own module
- **WHEN** użytkownik otwiera dowolny modal (nowa/edytuj/usuń pasieka, ul, ulik, zmiana nazwy, przeniesienie ulika, modal ulika weselnego)
- **THEN** modal renderuje moduł `Views.Modals` z dotychczasowymi polami, przyciskami i `data-testid`
- **AND** akcje modali wysyłają te same komunikaty `Msg` co przed wycinkiem

### Requirement: Update handlers extracted by domain
Logika `updateModel` SHALL być podzielona na moduły `frontend/src/Update/<domena>.elm` z handlerami `update<Domena> : Msg -> Model -> Maybe (Model, Cmd Msg)` zwracającymi `Nothing` poza domeną; `Main.updateModel` SHALL być routerem z fallbackiem `(model, Cmd.none)`. Każdy konstruktor `Msg` SHALL należeć do dokładnie jednej domeny (mapa w `design.md`, w tym `BreedingEvaluation`, `Varroa`, `QueenRearingFilters`). Handlery SHALL NOT importować `Main` ani innych `Update/*`.

#### Scenario: Queen rearing messages handled by its domain module
- **WHEN** nadawany jest komunikat hodowli matek (np. `StartRearingBatch`, `TransitionRearingBatch`)
- **THEN** obsługuje go wyłącznie `Update.QueenRearing`, a pozostałe handlery zwracają `Nothing`
- **AND** wynikowy `Model` i komendy portów są identyczne jak przed wycinkiem

#### Scenario: Notes and work frame messages handled by its domain module
- **WHEN** nadawany jest komunikat notatek lub ramki pracy (np. `SubmitSaveNote`, `CutWorkFrameSection`)
- **THEN** obsługuje go wyłącznie `Update.Notes`
- **AND** zapis przez port i aktualizacja stanu ula działają jak przed wycinkiem

#### Scenario: Unhandled message falls back safely
- **WHEN** router nie rozpozna komunikatu w żadnej domenie
- **THEN** zwraca niezmieniony `Model` i `Cmd.none`
- **AND** wrapper `update` w `Main` nadal dodaje polecenia analityki sekcji i właściwości użytkownika

#### Scenario: Card navigation delegates within navigation helper
- **WHEN** nadawany jest `NavigateCard state` i kliknięcie karty nie jest stłumione (`suppressCardClick`)
- **THEN** `Update.System` nawiguje przez `Navigation.navigateToView`, w tym reset stanu przy `HiveListView`, bez importowania `Main` ani `Update.Apiary`
- **AND** komendy analityczne dokładane przez wrapper `update` dla zmiany sekcji pozostają jak przed wycinkiem

### Requirement: Pure and model helper functions extracted
Czyste helpery i podfunkcje modelu SHALL mieszkać w małych modułach domenowych (`Navigation`, `Analytics`, `ModelSync`, `Hive.Korpus`, `Hive/Snapshot`, `Ordering`), a nie w `Main.elm`. Helpery eksponowane wcześniej przez `Main` nie wymagają shimów re-eksportujących.

#### Scenario: Ordering tests import from the new module
- **WHEN** uruchamiany jest `OrderTest`
- **THEN** importuje on `moveById`, `normalizeOrder` i `replaceVisibleItems` z `Ordering`
- **AND** asercje dotyczące kolejności przeciągania i zapisu pozostają bez zmian

#### Scenario: Korpus tests import from the new module
- **WHEN** uruchamiany jest `ApiaryTest`
- **THEN** importuje on operacje korpusów z `Hive.Korpus`
- **AND** scenariusze dodawania, usuwania i przełączania korpusów przechodzą bez zmiany asercji

#### Scenario: Navigation history logic lives in Navigation module
- **WHEN** użytkownik nawiguje między widokami i wraca przyciskiem wstecz
- **THEN** historią steruje `Navigation` (`recordHistory`, `applyNavigation`)
- **AND** zachowanie cofania i odświeżania To-Do po powrocie jest identyczne jak przed wycinkiem

### Requirement: Module size budget
Po zakończeniu faz 0–3 `frontend/src/Main.elm` SHALL mieć mniej niż 1500 linii, żaden nowo utworzony moduł SHALL NOT przekraczać 700 linii bez jawnej decyzji o dalszym podziale, a `Main` SHALL pozostać wyłącznie korzeniem kompozycji (`main`, `init`, wrapper `update`, router `updateModel`, `subscriptions`, dyspozytor `view`).

#### Scenario: Main is a composition root only
- **WHEN** po refaktorze przegląda się `frontend/src/Main.elm`
- **THEN** nie zawiera on definicji widoków, ramion logiki domenowej ani czystych helperów poza korzeniem kompozycji
- **AND** `wc -l frontend/src/Main.elm` wskazuje mniej niż 1500 linii

#### Scenario: Oversized new module is split further
- **WHEN** nowo utworzony moduł (np. `Views.Modals` albo `Update.QueenRearing`) przekracza 700 linii
- **THEN** jest dzielony na mniejsze moduły domenowe przed uznaniem fazy za ukończoną

### Requirement: Queen rearing domain split into layered modules
`frontend/src/QueenRearing/Domain.elm` SHALL zostać podzielony na moduły `QueenRearing/{Dates,Schedule,Occupancy,Batches,Analytics,Trello,Availability}.elm` o warstwowej zależności bez cykli, a plik `Domain.elm` SHALL zostać usunięty. Sygnatury funkcji i asercje testów SHALL pozostać bez zmian; helpery dat SHALL NOT być scalane z `Types/Helpers.elm`.

#### Scenario: Schedule tests import from new modules
- **WHEN** uruchamiane są `QueenRearingTest` i `TodoTest` po fazie 5
- **THEN** importują one funkcje harmonogramu z `QueenRearing.Schedule`, eksportu Trello z `QueenRearing.Trello` i dostępności linii z `QueenRearing.Availability`
- **AND** asercje dotyczące `calculateSchedule`, `buildTrelloBatchExport`, `buildTrelloCardPayload` i `calculateLineAvailability` przechodzą bez zmian

#### Scenario: No cyclic imports in queen rearing modules
- **WHEN** kompilowane są moduły `QueenRearing/*` po fazie 5
- **THEN** żaden moduł niższej warstwy nie importuje modułu warstwy wyższej
- **AND** `QueenRearing/Csv.elm`, `Todo/Rules.elm` i widoki queen kompilują się przeciw nowym modułom bez zmian w logice

### Requirement: Queen rearing views split by subview
`frontend/src/Views/QueenRearing.elm` SHALL pozostać cienkim dyspozytorem (przełącznik podwidoków `qr-view-*` + `case` po `queenRearingSubView`), a sekcje SHALL mieszkać w `Views/QueenRearing/{BatchList,BatchTimeline,Calendar,Analytics,Export}.elm` przy niezmienionej sygnaturze `queenRearingView` i niezmienionych `data-testid`. Podwidok dostępności matek nadal SHALL renderować istniejący `Views.QueenAvailability`.

#### Scenario: Subview switcher unchanged
- **WHEN** użytkownik przełącza zakładki Lista serii / Kalendarz prac / Zestawienia / Dostępność matek / Eksport
- **THEN** każdą zakładkę renderuje jej moduł z `Views/QueenRearing/*` (dostępność jak dotychczas z `Views/QueenAvailability`)
- **AND** aktywna zakładka, przyciski `qr-view-*` i treści są identyczne jak przed podziałem

#### Scenario: Batch timeline helpers from own module
- **WHEN** renderowana jest oś czasu serii w szczegółach batcha
- **THEN** pochodzą z niej `batchTimeline`, `dateOrdinal` i `remainingText` z `Views.QueenRearing.BatchTimeline`
- **AND** daty etapów i tekst pozostałego czasu są identyczne jak przed podziałem

### Requirement: Hive detail sections extracted
`frontend/src/Views/HiveDetail.elm` SHALL pozostać szkieletem karty ula, a sekcja notatek SHALL mieszkać w `Views/HiveNotes.elm`, panel ramki pracy w `Views/WorkFramePanel.elm`, a element korpusu w `Views/KorpusItem.elm`, przy niezmienionych sygnaturach tych funkcji.

#### Scenario: Notes section unchanged
- **WHEN** użytkownik otwiera kartę ula towarowego z notatkami
- **THEN** picker tagów, pasek filtrów tagów i karty notatek renderuje `Views.HiveNotes`
- **AND** dodawanie/usuwanie tagów oraz filtrowanie działają jak przed podziałem

#### Scenario: Work frame and korpus items unchanged
- **WHEN** użytkownik rozwija panel ramki pracy albo listę korpusów ula
- **THEN** panel renderuje `Views.WorkFramePanel`, a elementy listy `Views.KorpusItem`
- **AND** akcje wycięcia sekcji i operacje na korpusach wysyłają te same komunikaty co przed podziałem

### Requirement: Todo rules split by entity
`frontend/src/Todo/Rules.elm` SHALL pozostać agregatorem (`TodoInput`, `TodoResult`, scalanie, deduplikacja, sortowanie i grupowanie wyników), a reguły per encja SHALL mieszkać w `Todo/HiveRules.elm`, `Todo/UlikRules.elm` i `Todo/QueenRearingRules.elm`. Moduły reguł SHALL NOT importować agregatora.

#### Scenario: Todo aggregation unchanged
- **WHEN** użytkownik otwiera widok To-Do z krytycznymi, ważnymi i informacyjnymi pozycjami
- **THEN** agregator łączy wyniki reguł uli, ulików i hodowli matek, usuwa duplikaty i grupuje według severity
- **AND** liczniki, sortowanie i tytuły grup są identyczne jak przed podziałem

#### Scenario: Todo tests import rule modules
- **WHEN** uruchamiany jest `TodoTest` po fazie 8
- **THEN** importuje on agregator z `Todo.Rules` i reguły z modułów per encja
- **AND** wszystkie asercje dotyczące reguł przechodzą bez zmian

### Requirement: I18n split without API or text changes
**[Zastąpione 2026-12-13 przez `split-i18n-by-view`.]** Typ `Translations` SHALL zostać przeniesiony do `I18n/Translations.elm`, rekordy PL i EN odpowiednio do `I18n/Polish.elm` i `I18n/English.elm`, a lokalizacja komunikatów błędów do `I18n/Errors.elm`. `I18n.elm` SHALL pozostać fasadą eksponującą `Translations`, `translationsFor`, `localizeText` i `allTranslationValues` o identycznych sygnaturach i tekstach w obu językach. Przenoszone rekordy nie podlegają formatowaniu w tej fazie.

#### Scenario: Both languages render identical texts
- **WHEN** aplikacja działa po polsku i po angielsku po fazie 9
- **THEN** wszystkie napisy interfejsu, w tym błędy błędnie wpisanych polskich komunikatów lokalizowane przez `localizeText`, są identyczne jak przed podziałem
- **AND** `LanguageTest`, `TrutowiskoTest` i `PrivacyConsentTest` przechodzą bez zmiany asercji

#### Scenario: No import cycle in I18n modules
- **WHEN** kompilowane są moduły `I18n/*` po fazie 9
- **THEN** `I18n/Polish.elm` i `I18n/English.elm` zależą wyłącznie od `I18n/Translations.elm`
- **AND** żaden moduł `I18n/*` nie importuje fasady `I18n`

### Requirement: JavaScript port layer split by domain
`frontend/src/index.js` SHALL zostać podzielony na moduły `frontend/src/js/*.mjs` per domena, a `index.js` SHALL pozostać cienkim bootstrapem rejestrującym je przez przekazany kontekst. Nazwy portów, payloady, klucze `localStorage` i gałęzie `window.__E2E__` SHALL pozostać bez zmian, a stan E2E SHALL być jednym współdzielonym obiektem.

#### Scenario: Port handlers work after JS split
- **WHEN** po fazie 10 wykonywane są operacje zapisu i odczytu (pasieki, ule, uliki, notatki, ustawienia, queen rearing)
- **THEN** handlery odpowiednich modułów `js/*.mjs` odpowiadają na te same porty co przed podziałem
- **AND** pełne `make e2e_test` i build przechodzą po każdej wydzielonej domenie

#### Scenario: E2E state remains single and live
- **WHEN** test E2E ustawia `window.__E2E__` i aplikacja zapisuje dane przez porty
- **THEN** wszystkie moduły JS obserwują ten sam, żywy obiekt stanu E2E
- **AND** scenariusze E2E nie wymagają zmian w ustawianiu stanu

### Requirement: Types Core split behind re-exporting hub
Podział `frontend/src/Types/Core.elm` (faza 11, ostatnia i realizowana wyłącznie po osobnym zatwierdzeniu) SHALL przenieść typy domenowe do osobnych plików `frontend/src/Types/*.elm`, a `Types/Core.elm` SHALL pozostać hubem re-eksportującym dotychczasowe API — włącznie z `Model` i `Msg`, które w hubie zostają. Pliki importujące `Types.Core` SHALL NOT wymagać zmian importów z tego powodu.

#### Scenario: Existing importers unchanged
- **WHEN** po fazie 11 kompilowane są wszystkie moduły importujące `Types.Core`
- **THEN** kompilacja przechodzi bez edycji ich importów
- **AND** `make elm_test` i `make e2e_test` przechodzą bez zmiany asercji

#### Scenario: Phase 11 gated separately
- **WHEN** fazy 0–10 są ukończone, a faza 11 nie została osobno zatwierdzona
- **THEN** `Types/Core.elm` pozostaje w dotychczasowej formie jako jeden moduł
- **AND** zmiana może zostać zarchiwizowana bez fazy 11

### Requirement: Phased verification gates
Refaktor SHALL być realizowany fazami 0–11 (5–11 niezależne i osobno zatwierdzane), z których każda kończy się zielonym `make elm_test` i `make e2e_test`, a fazy 0 i 10 dodatkowo buildem. Faza SHALL NOT być uznana za ukończoną przy czerwonych testach. Zmianę SHALL dać się zarchiwizować po fazach 0–3 bez faz 5–11. Przed archiwizacją SHALL przejść `make all_test`.

#### Scenario: Phase gate before next phase
- **WHEN** kończona jest dowolna faza refactoru
- **THEN** `make elm_test` i `make e2e_test` przechodzą w całości
- **AND** dopiero wtedy zaczyna się kolejna faza

#### Scenario: Final validation before archive
- **WHEN** zmiana jest gotowa do archiwizacji
- **THEN** `make all_test` (w tym `make test_openspec`) przechodzi w trybie strict
- **AND** `CHANGELOG.md` zawiera wpis o refaktorze, a wcześniejsze wpisy są bez zmian
