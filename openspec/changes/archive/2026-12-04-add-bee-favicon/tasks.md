# Tasks

## 1. Ikona pszczoły w dokumencie HTML

- [x] 1.1 Dodać w `<head>` pliku `frontend/index.html` element `<link rel="icon" type="image/svg+xml">` z osadzonym SVG data URI zawierającym emoji 🐝; zweryfikować, że plik źródłowy zawiera deklarację ikony z emoji pszczoły.
- [x] 1.2 Zbudować aplikację przez `make build` i sprawdzić, że `dist/index.html` nadal zawiera deklarację ikony pszczoły (`link[rel~="icon"]` z `data:image/svg+xml`).

## 2. Test E2E ikony strony

- [x] 2.1 Dodać test Playwright w `e2e/branding.spec.js`, który otwiera `/` i weryfikuje istnienie `link[rel~="icon"]`, jego `type="image/svg+xml"` oraz emoji 🐝 w zdekodowanym `href`.
- [x] 2.2 Uruchomić `make e2e_test PLAYWRIGHT_ARGS="e2e/branding.spec.js"` i potwierdzić, że test przechodzi.

## 3. Weryfikacja i dokumentacja zmiany

- [x] 3.1 Uruchomić `make test_openspec` i potwierdzić, że walidacja OpenSpec przechodzi bez błędów.
- [x] 3.2 Uruchomić `make all_test` i potwierdzić, że pełny zestaw testów (Elm, E2E, OpenSpec) przechodzi.
- [x] 3.3 Dopisać wpis do `CHANGELOG.md` opisujący dodanie ikony pszczoły i zweryfikować poprawność formatu wpisu.

## Workflow follow-up

- Zarchiwizować zmianę po spełnieniu wymagań przeglądu projektu.
- Zweryfikować wynik po archiwizacji.
