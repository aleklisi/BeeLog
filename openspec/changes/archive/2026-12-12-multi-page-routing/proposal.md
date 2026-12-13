# Proposal: URL-based routing (Browser.application + Url.Parser) i rozbicie na moduły podstron

## Why

`frontend/src/Main.elm` jest zbudowany z `Browser.element` i odświeża widoki przez in-memory `viewState` z własną historią nawigacji (`Navigation.elm`). Elm runtime nie kontroluje URL: kliknięcia w linki wewnętrzne nie zmieniają adresu, przyciski Wstecz/Dalej oraz odświeżenie na podstronach (client-side routes) nie działają bez fallbacku serwera `index.html` dla ścieżek, a `initialHash`/`initialPath` są przekazywane przez flagi z `frontend/src/index.js`. Konwersja na `Browser.application` z `Url.Parser` (wg tutorialu Elm) czyni adres URL źródłem prawdy o widoku i pozwala rozbijać aplikację na moduły (Route, router Main, moduły Page/*).

## What Changes

- **BREAKING (wewnętrzne, Elm):** `main` przechodzi z `Browser.element` na `Browser.application`; `Model` zdobywa `Nav.Key`; `init` otrzymuje `Url.Url`; `update` obsługuje `LinkClicked` (`Browser.Internal` → `Nav.pushUrl`, `Browser.External` → `Nav.load`) oraz `UrlChanged`; `view` zwraca `Browser.Document`.
- Nowy moduł `frontend/src/Route.elm`: typ `Route`, `routeParser` (Url.Parser: `top`, `s`, `(</>)`, `int`) oraz `fromUrl`; adres nieznany → `NotFound` (404).
- Rozbicie na moduły: `Main.elm` jest routerem i definiuje unię `Page` (`HomePage Home.Model | ... | NotFoundPage`); `update` i `view` delegują do modułów `Page/<Name>.elm`.
- `elm/url` w `frontend/elm.json` jako zależność direct; usunięte `initialHash`/`initialPath` z `Flags` (URL pochodzi z runtime).
- Dev: fallback `index.html` dla ścieżek client-side (istniejący middleware w Vite; `elm-live --pushstate` jako alternatywa); prod: rewrite `**` → `/index.html` w Firebase Hosting (już obecny, weryfikowany).
- Semantyka nawigacji przechodzi z historii wewnętrznej (`viewHistory`, cap 20) na wpisy URL w przeglądarce (głównie `main-navigation`).

## Capabilities

### New Capabilities
- `url-routing`: adres URL w aplikacji Elm jest źródłem prawdy o widoku: `Browser.application` + `Url.Parser`, 404 dla nieznanych adresów, linki wewnętrzne bez przeładowania strony, rozbicie na moduły `Page/*` z unią `Page` w `Main`.

### Modified Capabilities
- `main-navigation`: semantyka nawigacji przechodzi z historii wewnętrznej (cap 20) na wpisy URL w przeglądarce; back/forward operują na wpisach URL.

## Decisions

1. **Konwersja na `Browser.application` jako warunek startu** — bez niej nie ma `Nav.Key`, `onUrlChange` ani `UrlChanged`, a bez `Url.Parser` nie ma adresów do wyodrębnienia.
2. **Parse z `Url.Parser` w nowym module `Route.elm`** — izoluje logikę parsowania URL od routera; wzorzec z tutorialu.
3. **Unia `Page` w `Main.elm`** — router definiuje `type Page = ...` i deleguje `update`/`view` do modułów `Page/<Name>.elm`; każda podstrona ma własne init/update/view.
4. **Zmiana semantyki nawigacji (głównie `main-navigation`)** — zastąpienie historii wewnętrznej wpisami URL; szczegóły w delta `main-navigation`.
5. **Zachowane hash-based deep linki** (`#hive/…`, `#ulik/…`, `#apiary/…`) — istniejące zachowanie; dopasowanie ich do ścieżek URL jest out of scope.
6. **Wszystkie fazy zielone (`make elm_test`, `make e2e_test`)** — każda faza samodzielnie merge'owalna.
7. **Faza 1 wg decyzji A użytkownika z grill-me 2026-12-12 (patrz `notes_and_questions.md`):** unia `Page` w `Main` deleguje fazę 1 tylko *view* do istniejących modułów `Views/*`; prawdziwe per-stronowe modele TEA (`Page/<Name>.elm` z własnym init/update) są odroczone do czasu po `refactor-model-by-views` (którego decyzja 1 odrzuca podmodele TEA). Segmenty ścieżek są typowane jako `string` (wszystkie identyfikatory BeeLog są Firestore `String`; przykład `int` z tutoriala nie ma zastosowania). Szczegóły: `design.md`.

## Impact

- Zmieniane: `frontend/elm.json` (dodanie `elm/url` do direct), `frontend/src/Main.elm` (przejście na `Browser.application`, `Model` z `Nav.Key`, `init` z `Url.Url`, `update` obsługujący `LinkClicked`/`UrlChanged`, `view` jako `Browser.Document`), `frontend/src/index.js` (usunięcie `initialHash`/`initialPath` z flag; URL pochodzi z runtime), `frontend/src/Navigation.elm` (semantyka nawigacji wg delta `main-navigation`).
- Nowe: `frontend/src/Route.elm`, moduły `frontend/src/Page/<Name>.elm`.
- Weryfikacja: `make elm_test`, `make e2e_test`, `make test_openspec`; `firebase.json` (rewrite już obecny, bez zmian); `vite.config.mjs` (fallback już istniejący, bez zmian w pierwszej wersji).
- Bez zmian: Firestore, reguły, porty, kontrakt JS, teksty UI.
