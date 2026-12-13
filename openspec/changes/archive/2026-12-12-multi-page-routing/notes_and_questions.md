# Grill-me: multi-page-routing — notes_and_questions

Data sesji: 2026-12-12. Zakres: zmiana proposition/spec już istniała; brakowało design.md i tasks.md (apply blocked). Sesja domknęła decyzje potrzebne do designu i fazy 1; nie są to zmiany editorial-edits.

## Fakty ustalone samodzielnie (AI-resolvable, z kodem)

- E2E otwiera wyłącznie `/` i trasy publiczne (`e2e/*.spec.js`, grep `goto(`); dev-entry `/frontend/index.html` występuje tylko w `playwright.config.js` (healthcheck webServera) → alias w parserze zamiast zmiany configu.
- Wszystkie identyfikatory BeeLog (pasieki, ule, uliki, serie, zasoby) są Firestore `String` (`frontend/src/Types/Core.elm`); nie istnieje żaden identyfikator int → wymaganie „typed int segment” z tutoriala nie ma zastosowania; korekta speca na segmenty `string`.
- `index.js` generuje linki hash (`#hive/`, `#ulik/`, `#apiary/`, `#breeding-frame/`) i ustawia `location.hash` w runtime (NFC, clipboard); E2E robi to samo w locie → `hashChanged` port zostaje, init czyta `url.fragment`.
- Fallback istnieje i jest kompletny: `vite.config.mjs` (middleware HTML → `/frontend/index.html`), `firebase.json` (rewrite `**` → `/index.html`) → decyzja 6 designu: zero zmian configu.
- `Nav.Key` jest nieprzezroczyste i nie da się go sfabrykować w `elm-test`; 3 pliki testowe wołają `Main.init` → pole `key : Maybe Nav.Key` w Model (Just w produkcji, Nothing w testach).
- `refactor-main-module-split` fazy 0–3 są w kodzie zaimplementowane (`Ports.elm`, `Navigation.elm`, `Views/*`, `Analytics.elm`, `ModelSync.elm` istnieją; `Main.elm` spadł z ~7001 do ~4680 linii), ale jej tasks nie są odhaczone; `refactor-model-by-views` niezaimplementowana (płaski Model, 167 pól).

## Pytanie 1 — Zakres unii Page i modeli per strona (decyzyjne, zamknięte)

**Pytanie:** spec wymaga `Page/<Name>.elm` z własnym init/update/view i unię `Page` niosącą model strony; płaski Model i globalne Msg przeczą temu, a `refactor-model-by-views` przyjął plastry bez podmodeli TEA. Jak realizować zmianę?

- A. Faza 1: Browser.application + Route + URL w lejku NavigateTo, Page deleguje view do istniejących Views/*, płaski Model zostaje, per-page modele po refactor-model-by-views. *(wybrana przez użytkownika)*
- B. Pełny split TEA Page/* teraz (odrzucona: wielosesyjna migracja ~4000 linii updateModel, zastępuje decyzje refactor-model-by-views, wysokie ryzyko regresji E2E).
- C. Tylko trasy publiczne (odrzucona: niespełnione „URL source of truth” i odświeżanie podstron zalogowanych).

**Rekomendacja: A** — jedyna wariant osiągalny w jednej sesji z zielonymi `make elm_test`/`make e2e_test`; prawdziwe per-page modele wymagają najpierw decyzji `refactor-model-by-views` (plastry bez TEA), co czyni pełny split sprzecznym między zmianami.

**Skutki decyzji A:** spec url-routing poprawiony (wymóg Page = delegacja view przez unię Page do Views/*, update zostaje globalnym routerem w Main; segmenty typed `string` zamiast `int`); wymaganie „Only the current page state is used” zastąpione „wyświetlany jest wyłącznie moduł strony docelowej przy współdzielonym Modelu”; design.md Decisions 1–6; brak blokujących pytań otwartych (pozostałe: patrz Open Questions w design.md — nieblokujące dla fazy 1).

## Pozostałe obszary checklisty grill-me

- Zachowanie produktu/UX: przeglądnięte — back przyciski i menu bez zmian; zewnętrzne linki tracą `target=_blank` (ryzyko w design.md).
- Model danych/Firestore: bez zmian; reguły bez zmian (potwierdzone kodem).
- Uprawnienia/bezpieczeństwo: trasy panelowe za auth jak dziś (LoggedOut → loginView); brak nowych endpointów.
- Przypadki brzegowe: nieznany URL → 404 (nowa strona Views/NotFound.elm); bezpośrednie otwarcie trasy panelowej przy wylogowaniu → login (istniejące zachowanie view).
- Offline/PWA/mobilne/dark: bez zmian (404 używa istniejących klas i ciemnego motywu przez style shella).
- Wydajność/koszt: bez zmian odczytów (applyNavigation woła te same porty; pushUrl nie powoduje przeładowań).
- Testy/akceptacja: RouteTest + rozszerzony NavigationTest + E2E tras publicznych (w tym goBack/goForward) jako bramki fazy.
