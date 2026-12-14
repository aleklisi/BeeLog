# Tasks: Podział I18n na moduły per widok

## 0. Koordynacja z `refactor-main-module-split`

- [x] 0.1 Oznaczyć fazę 9 („I18n.elm → I18n/* per język”) zmiany `refactor-main-module-split` jako zastąpioną przez `split-i18n-by-view` (adnotacja w jej `proposal.md`/`design.md`/`tasks.md`/`specs/main-module-refactor/spec.md` oraz wpis w kolejce `SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md`); nie realizować fazy 9. Zweryfikować `make test_openspec`.
- [x] 0.2 Inwentaryzacja wyjściowa: wygenerować ze stanu sprzed migracji (i zapisać w change jako załącznik roboczy) (a) pełną listę pól aliasu `Translations`, (b) wszystkie literale-gałęzie `localizeText` z przypisanym właścicielem wg map D4/D5 w `design.md`, (c) listę wywołań `t.localize` per plik widoku. Zweryfikować skryptowo: każde pole i każdy literal dokładnie raz; suma gałęzi = dzisiejszy zbiór.

## 1. Fundament: Errors + Common + fasada z łańcuchem fallbacków

- [x] 1.1 Utworzyć `frontend/src/I18n/Errors.elm` z `translatePolishError`, `translatePolishErrorPrefix`, `translateErrorPrefix` i `localizeErrors` przeniesionymi verbatim z `I18n.elm` (import wyłącznie `Types.Core`).
- [x] 1.2 Utworzyć `frontend/src/I18n/Common.elm`: typ `CommonTranslations` z polami wg D4 (wiersz `common`), wartości PL/EN verbatim i `localizeCommon` z gałęziami wg D5 (wiersz `Common`); widoki małe/shell (`Header`, `Login`, `Notifications`, `Todo`, `Landing`, `ConsentBanner`, `PrivacyPolicy`, `PublicHeader`, `PublicDirectory`, `PublicProfile`, `QueenRearing`, `QueenAvailability`, `QueenRearingResources`, `Performance`, `NotFound`) przełączają sygnaturę na `CommonTranslations`.
- [x] 1.3 Przepiąć fasadę `I18n.elm`: `Translations` = `{ common, <pola płaskie pozostałych widoków na czas przejścia> }` z dotychczasowym API dla jeszcze-niemigrowanych widoków; główne `localize` i `localize` plastra `common` owijane łańcuchem plaster → `Common` → `Errors` (D1). Zweryfikować `make elm_test` (`LanguageTest`, `TrutowiskoTest`) i `make e2e_test`.

## 2. Plaster `hiveDetail`

- [x] 2.1 Utworzyć `frontend/src/I18n/HiveDetail.elm` (`HiveDetailTranslations`: `localize`, `isEnglish`, `hive` + gałęzie literali z `Views/HiveDetail.elm` wg D5), usunąć te pola/gałęzie z fasady, dodać plaster `hiveDetail` do `Translations` i owinąć jego `localize` łańcuchem z D1.
- [x] 2.2 Przełączyć `Views/HiveDetail.elm` na `HiveDetailTranslations` i przekazywanie `t.hiveDetail` w dyspozytorze `Main.elm` (treść wywołań `t.localize`/`t.<pole>` bez zmian). Zweryfikować `make elm_test` + `make e2e_test` (PL i EN).

## 3. Plaster `modals`

- [x] 3.1 Utworzyć `frontend/src/I18n/Modals.elm` (`ModalsTranslations`: samo `localize`/`isEnglish` + gałęzie literali z `Views/Modals.elm` wg D5, w tym dynamiczny `message` modala eksportu oceny), dodać plaster `modals` do `Translations`.
- [x] 3.2 Przełączyć `Views/Modals.elm` na `ModalsTranslations` i przekazywanie w `Main.elm`. Zweryfikować `make elm_test` + `make e2e_test`.

## 4. Plaster `ulikDetail`

- [x] 4.1 Utworzyć `frontend/src/I18n/UlikDetail.elm` (`ulikDetail`: pole `matingHives` + gałęzie literali z `Views/UlikDetail.elm` i etykiet stanów renderowanych tamże wg D5), usunąć z fasady.
- [x] 4.2 Przełączyć `Views/UlikDetail.elm` na `UlikDetailTranslations` i przekazywanie w `Main.elm`. Zweryfikować `make elm_test` + `make e2e_test`.

## 5. Plaster `matingApiary`

- [x] 5.1 Utworzyć `frontend/src/I18n/MatingApiary.elm` (pola wg D4 wiersz `matingApiary` + literale z `Views/Trutowisko.elm`, w tym błędy i powody zapotrzebowania ustawiane w `Main.elm`, a renderowane w tym widoku), usunąć z fasady.
- [x] 5.2 Przełączyć `Views/Trutowisko.elm` na `MatingApiaryTranslations` i przekazywanie w `Main.elm`; handlery zapotrzebowania w `Main.elm` korzystają z `t.matingApiary.localize` dla swoich komunikatów. Zweryfikować `make elm_test` (`TrutowiskoTest`) + `make e2e_test`.

## 6. Plaster `settings`

- [x] 6.1 Utworzyć `frontend/src/I18n/Settings.elm` (pola wg D4 wiersz `settings`, w tym sekcja profilu publicznego i przełączniki warrozy, + literale z `Views/Settings.elm`), usunąć z fasady.
- [x] 6.2 Przełączyć `Views/Settings.elm` na `SettingsTranslations` i przekazywanie w `Main.elm`. Zweryfikować `make elm_test` + `make e2e_test`.

## 7. Plaster `apiaryList`

- [x] 7.1 Utworzyć `frontend/src/I18n/ApiaryList.elm` (pola wg D4 wiersz `apiaryList`, w tym etykiety stanów, + 3 literale z `Views/ApiaryList.elm`), usunąć z fasady.
- [x] 7.2 Przełączyć `Views/ApiaryList.elm` na `ApiaryListTranslations` i przekazywanie w `Main.elm`. Zweryfikować `make elm_test` + `make e2e_test`.

## 8. Plaster `commercialHives`

- [x] 8.1 Utworzyć `frontend/src/I18n/CommercialHives.elm` (pola wg D4 wiersz `commercialHives`, w tym wszystkie `varroa*`, + literale z `Views/PasieczyskoTowarowe.elm` dla listy uli i podwidoku warrozy), usunąć z fasady.
- [x] 8.2 Przełączyć `Views/PasieczyskoTowarowe.elm` na `CommercialHivesTranslations` i przekazywanie w `Main.elm`. Zweryfikować `make elm_test` + `make e2e_test`.

## Uwagi z realizacji (2026-12-13)

- Implementacja atomowa wszystkich plastrów (wg inwentarza z fazy 0 zapisanej skryptowo: 146 pól aliasu — D4 pokrywa 100%; 348 gałęzi `localizeText` z właścicielem wg użycia per plik widoku) zamiast etapowego przechodzenia z fasadą tymczasową (zadanie 1.3 pominięte jako etap — stan końcowy fasady jak w 9.1).
- Pule wspólne (`back`, `delete`, `edit`, `add`, `save`, `remove`, `settings`, `frameType`, `moveMatingHive`, `queenRearing`, `commercialApiaries`, `matingApiaries`) są osadzone w typach plastrów używających ich w widokach; fasada wstrzykuje wartości z `Common` po kompozycji (właściciel semantyczny nadal `Common`, mapa D4 bez zmian; `allTranslationValues` liczy pola `common` raz).
- Odchylenia map D4/D5 wynikające z podziału widoków w `refactor-main-module-split`: pola zapotrzebowania (15) należą do `apiaryList` (sekcja renderowana przez `ApiaryListView`), literały panelu warrozy (`Views/VarroaPanel.elm`, sekcja `HiveDetail`) do `hiveDetail`, a wykresu warrozy (`Views/PasieczyskoTowarowe.elm`) do `commercialHives`; helpery `attentionSummaryText` i `statusBadge` przyjmują `(String -> String)` zamiast typu plastra (używane z dwóch widoków).
- Import wyłącznie `Types.Language` (moduł z fazy 11 refactoru) zamiast `Types.Core`; `I18n.elm` 122 linie (<200).
- Weryfikacja: `make elm_test` 335/335 (w tym nowe testy równoważności korpusu 348 gałęzi + 24 par błędów w `LanguageTest`), pełne E2E 121/121 w momencie wdrożenia.

## 9. Domknięcie

- [x] 9.1 Sprowadzić fasadę `I18n.elm` do kompozytora <200 linii (`Translations`, `translationsFor`, łańcuch fallbacków, `allTranslationValues` składane z plastrów); usunąć wszelkie resztki płaskiego rekordu i stare gałęzie; powtórzyć weryfikację inwentarza z zadania 0.2 względem stanu końcowego (suma zbiorów identyczna, zero duplikatów).
- [x] 9.2 Rozszerzyć `frontend/tests/LanguageTest.elm` o test równoważności: dla korpusu literali z inwentarza (pełny dzisiejszy zbiór gałęzi `localizeText` + klucze błędów) wynik `localize` PL i EN przez fasadę jest identyczny ze stanem sprzed migracji; kompletność `allTranslationValues` nadal obejmuje wszystkie plastry (PL i EN bez pustych wartości).
- [x] 9.3 Zweryfikować pełną bramkę: `make all_test` zielone; upewnić się, że `firestore.rules`, porty, `index.js`, HTML i `data-testid` bez zmian (diff przeglądowy). **Wykonano 2026-12-13:** Elm 335/335, E2E 140/140, OpenSpec 70/70; podział i18n nie dotknął reguł/portów/bootstrapu poza mechaniką importów wskazaną w uwagach realizacji.
