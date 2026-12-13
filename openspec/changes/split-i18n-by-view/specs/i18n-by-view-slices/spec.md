# Spec Delta: i18n-by-view-slices

## Purpose

Struktura tłumaczeń aplikacji Elm jest kompozycją modułów-plastrów per widok (oraz wspólnych `Common`/`Errors`) spinanych fasadą-kompozytorem, przy zachowaniu tekstów PL/EN i wyników lokalizacji identycznych z dawnym monolitem `I18n.elm`.

## ADDED Requirements

### Requirement: Behavior-preserving split
Podział `I18n.elm` na moduły per widok SHALL NOT zmieniać zachowania aplikacji: każdy tekst PL i EN, wynik `localize` dla każdego literalu, struktura HTML, `data-testid`, klasy CSS, przepływy użytkownika, porty i dane w Firestore pozostają identyczne. Dopuszczalna jest wyłącznie zmiana wewnętrznego kształtu rekordu `Translations` i sygnatur widoków w Elm.

#### Scenario: Existing unit tests pass with unchanged assertions
- **WHEN** po dowolnej fazie uruchamiane jest `make elm_test`
- **THEN** wszystkie istniejące testy przechodzą bez zmiany asercji dotyczących tekstów i wyników lokalizacji

#### Scenario: Existing E2E tests pass unchanged in both languages
- **WHEN** po dowolnej fazie uruchamiane jest `make e2e_test`
- **THEN** wszystkie scenariusze Playwright przechodzą bez zmiany selektorów i oczekiwanych tekstów PL i EN

### Requirement: Translations is a composition of named per-view slices
Po zakończeniu migracji `Translations` SHALL być kompozycją nazwanych plastrów: `common`, błędów oraz per istotny widok (`apiaryList`, `hiveDetail`, `modals`, `ulikDetail`, `matingApiary`, `commercialHives`, `settings`). Żaden moduł per język SHALL NOT pozostać właścicielem całego rekordu. Każde dawne pole i każda dawna gałąź `localizeText` SHALL mieć dokładnie jednego właściciela.

#### Scenario: Every legacy field and localization branch has exactly one owner
- **WHEN** przegląda się mapę pól `design.md` względem kompletnej listy 146 pól sprzed migracji oraz inwentarz literali `localizeText`
- **THEN** każde pole i każdy literal występuje w mapie dokładnie raz, a żaden nie został pominięty ani zdublowany

#### Scenario: No monolithic translation module remains
- **WHEN** po zakończeniu ostatniej fazy przegląda się katalog `frontend/src/I18n*`
- **THEN** `I18n.elm` jest wyłącznie cienką fasadą-kompozytorem, a cała treść tłumaczeń mieszka w modułach `I18n/<View>.elm`, `I18n/Common.elm` i `I18n/Errors.elm`

### Requirement: Views depend only on their own slice
Każdy moduł widoku SHALL przyjmować wyłącznie plaster tłumaczeń swojego widoku (albo plaster `common` dla widoków bez własnego plastra) zamiast całego rekordu `Translations`. Wywołania `t.localize`, `t.isEnglish` i `t.<pole>` wewnątrz widoku SHALL zachować dotychczasową formę i znaczenie.

#### Scenario: Hive detail view receives only its slice
- **WHEN** przegląda się sygnaturę widoku szczegółów ula po migracji
- **THEN** przyjmuje wyłącznie `HiveDetailTranslations`, a `Main` przekazuje mu plaster `hiveDetail` z `translationsFor model.language`

#### Scenario: Small views use the common slice
- **WHEN** przegląda się sygnatury widoków header, logowania, powiadomień, To-Do i publicznych po migracji
- **THEN** żaden z nich nie wymaga własnego plastra ani nie importuje typów plastrów innych widoków

### Requirement: Facade composes translations and localization fallback
Fasada `I18n` SHALL nadal eksponować `translationsFor` i `allTranslationValues` o dotychczasowych sygnaturach. Główne `localize` SHALL próbować kolejno lokalizatora plastra, `Common`, a potem `Errors` i zwracać wejście bez zmian, gdy żaden nie ma gałęzi dla danego napisu.

#### Scenario: Shared literal resolves through fallback order
- **WHEN** widok renderuje wspólny napis istniejący wyłącznie w `Common`
- **THEN** lokalizacja zwraca tłumaczenie z `Common`, mimo że napis nie należy do lokalizatora widoku

#### Scenario: Unknown literal is returned unchanged
- **WHEN** `localize` otrzymuje napis spoza dzisiejszego zbioru literali
- **THEN** wynik jest równy wejściu, tak jak w dawnym `localizeText`

#### Scenario: Translation completeness still verifiable through facade
- **WHEN** test wywołuje `allTranslationValues (translationsFor PL)` oraz odpowiednik dla EN
- **THEN** obie listy zawierają wszystkie wartości typowane ze wszystkich plastrów i żadna nie jest pusta ani samo-białym napisem

### Requirement: Shared and error strings have designated owners
Teksty współdzielone przez widoki oraz teksty błędów SHALL mieć jawnego właściciela poza plastami widoków: wspólne akcje i shell w `Common`, a komunikaty błędów walidacji, prefiksy błędów dekodowania i kody Firebase w `Errors`. Żaden plaster widoku SHALL NOT duplikować gałęzi błędu należącej do `Errors`.

#### Scenario: Error message localizes identically to before
- **WHEN** użytkownik w języku PL zobaczy komunikat błędu wygenerowany po angielsku przez warstwę walidacji hodowli matek
- **THEN** tekst jest identyczny z dawnym wynikiem `translatePolishError` dla tego komunikatu

#### Scenario: Firebase error code localizes identically to before
- **WHEN** logowanie zakończy się błędem o kodzie `auth/*` obsługiwanym dziś przez `translatePolishErrorPrefix`
- **THEN** wyświetlony tekst PL jest identyczny z dotychczasowym tłumaczeniem tego kodu
