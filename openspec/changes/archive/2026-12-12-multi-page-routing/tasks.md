# Tasks: multi-page-routing (faza 1 — Browser.application + Route + URL w lejku nawigacji)

## 1. Artefakty OpenSpec i grill-me

- [x] 1.1 Utworzyć design.md, delta spec main-navigation, korektę wymagań Page/int w spec url-routing oraz notes_and_questions.md z decyzją użytkownika (wariant A); zweryfikować `openspec validate multi-page-routing --strict`
- [x] 1.2 Zaktualizować SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md (wpis multi-page-routing, zależności od refactor-model-by-views); zweryfikować grep-em wpisów kolejki

## 2. Route.elm (Url.Parser) i testy

- [x] 2.1 Dodać `frontend/src/Route.elm`: typ `Route`, `routeParser` (Url.Parser: top/s/</>/string), `fromUrl` z walidacją sluga i aliasami dev-entry, `toPath`, mapowania `routeForViewState`/`viewStateForRoute`/`sameViewTarget`; zweryfikować kompilacją przez `make elm_test`
- [x] 2.2 Dodać `frontend/tests/RouteTest.elm` (trasy publiczne i panelowe, segmenty string, nieznane URL → NotFound, round-trip toPath/fromUrl); zweryfikować `make elm_test`

## 3. Browser.application, Page union i strona 404

- [x] 3.1 Przenieść `elm/url` do direct w `frontend/elm.json`; dodać do `Model` pola `key : Maybe Nav.Key` i `url : Url.Url` oraz do `Msg` konstruktory `LinkClicked`/`UrlChanged` (Types/Core.elm); zweryfikować `make elm_test`
- [x] 3.2 Przepiąć `Main`: `Browser.application` (init z Url+Key, `onUrlRequest`/`onUrlChange`), `init` testowy bez klucza, usunięcie flag `initialHash`/`initialPath` (parsowanie `url.fragment`), `view` jako `Browser.Document` z unią `Page` delegującą do `Views/*`, nowa `Views/NotFound.elm`; zweryfikować `make elm_test` po aktualizacji sygnatur init w testach
- [x] 3.3 Usunąć `PathChanged`/`NavigatePublicPath`-port/`pathChanged`-port, `PublicRoutes.elm` i maszynerię public-path w `index.js` (popstate, delegowany click, `jsNavigatePublicPath`), flagi w `Elm.Main.init`; zweryfikować E2E tras publicznych (`make e2e_test PLAYWRIGHT_ARGS="e2e/public-profiles.spec.js"`)

## 4. Nawigacja URL w lejku applyNavigation

- [x] 4.1 W `Navigation.applyNavigation` doklejać `Nav.pushUrl`/`Nav.replaceUrl` wg trybu historii (guard: ścieżka już aktualna, brak klucza); `NavigatePublicPath` i wylogowanie przez Elm `pushUrl`; zweryfikować `make elm_test`
- [x] 4.2 Obsłużyć `LinkClicked` (Internal → pushUrl, External → Nav.load) i `UrlChanged` (echo no-op, browser Back zdejmuje głowę `viewHistory`, Forward/direct recorduje, NotFound renderuje 404) w `Main.updateModel`; zweryfikować `make elm_test`
- [x] 4.3 Rozszerzyć `NavigationTest.elm` o scenariusze UrlChanged (echo/Back/Forward/NotFound) przy zachowaniu dotychczasowych asercji historii; zweryfikować `make elm_test`

## 5. Weryfikacja integracyjna

- [x] 5.1 Zweryfikować fallback client-side routes bez zmian configu: bezpośrednie otwarcie i odświeżenie trasy publicznej oraz browser Back/Forward w E2E; uruchomić `make e2e_test`
- [x] 5.2 Uruchomić pełny zestaw `make all_test` (elm_test + e2e_test + test_openspec) i poprawić regresje

## 6. Dokumentacja domknięcia

- [x] 6.1 Zaktualizować README.md, jeśli wymaga tego zmiana powierzchni URL (sekcja/deep-linki), oraz dopisać wpis w CHANGELOG.md; zweryfikować przegląd README względem nowego zachowania routingowego

## Workflow follow-up

- Po zielonym `make all_test` wypchnąć gałąź, otworzyć PR do `main` i przetestować na dev (`make deploy-dev`); prod wyłącznie przez merge do `main` (deploy-prod.yml).
- Po akceptacji dev zarchiwizować zmianę (`openspec archive multi-page-routing`) — osobno zatwierdzany krok po review.
