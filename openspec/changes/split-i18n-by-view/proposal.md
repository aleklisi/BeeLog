# Proposal: Podział modułu I18n na moduły per widok

## Why

`frontend/src/I18n.elm` (608 linii) jest jednym monolitem: płaski rekord `Translations` o **145 polach typowanych** plus `localizeText` z **~298 gałęziami EN** (PL→EN po literalnych polskich napisach) i tłumaczeniem błędów. Ten jeden rekord trafia do każdego widoku (`Translations -> Model -> Html Msg`), więc dodanie tekstu w jednym widoku edytuje wspólny plik, a przejrzenie „czyje to tłumaczenie” wymaga skanu całego repo. Jedyny istniejący plan podziału — faza 9 zmiany `refactor-main-module-split` (`I18n/{Translations,Polish,English,Errors}.elm`) — dzieli plik per język, co nadal zostawia dwa monolityczne rekordy PL/EN i nie daje widokom własności ich tekstów.

## What Changes

- **Typ `Translations` staje się kompozycją nazwanych plastrów** (jak plastry `Model` w `refactor-model-by-views`): wspólny plaster `common` (shell, wspólne akcje, małe widoki) oraz plastry per widok dla widoków o istotnym własnym zasobie tekstów: `apiaryList`, `hiveDetail`, `modals`, `ulikDetail`, `matingApiary` (trutowisko + zapotrzebowanie), `commercialHives` (lista uli towarowych + podwidok warrozy), `settings` (wraz z profilem publicznym edytowanym w ustawieniach).
- **Każdy plaster to własny moduł** `frontend/src/I18n/<View>.elm` eksportujący typ `<View>Translations`, jego wartości PL/EN oraz `localize<View>` z własną częścią gałęzi dawnego `localizeText`. Moduł per widok importuje wyłącznie `Types.Core.Language` — bez cykli i bez importowania fasady.
- **Współdzielone i błędowe teksty dostają własne moduły:** `I18n/Common.elm` (shell/nawigacja/login/powiadomienia/małe widoki publiczne + wspólne literaly) i `I18n/Errors.elm` (przeniesione 1:1 `translatePolishError*`/`translateErrorPrefix`, kody Firebase i prefiksy błędów dekodowania).
- **Fasada `I18n.elm` zostaje** jako kompozytor: `translationsFor : Language -> Translations` składa plastry, spina `localize`/`isEnglish` na poziomie głównym (łańcuch fallbacków plaster → Common → Errors) i zachowuje `allTranslationValues`. Widoki przyjmują **tylko swój plaster** (np. `hiveDetailView : HiveDetailTranslations -> Model -> Html Msg`); wywołania `t.localize "..."` i `t.<pole>` wewnątrz widoków pozostają bez zmian, `Main` przekazuje `t.hiveDetail` itd.
- **Zero zmiany zachowania:** identyczne teksty PL/EN, identyczne wyniki `localize` dla każdego literalu (w tym identyczne-tłumaczenie i nieznane literaly zwracane bez zmian), bez zmian w Firestore, portach, `Msg`, strukturze HTML ani `data-testid`.
- **Migracja fazami per plaster** (Common+Errors i fasada najpierw, potem HiveDetail, Modals, UlikDetail, Trutowisko, Settings, ApiaryList, CommercialHives), każda z bramkami `make elm_test` + `make e2e_test`; w trakcie fazy niedokończone plastry zostają jeszcze w dawnym płaskim kształcie za fasadą.
- **Faza 9 `refactor-main-module-split` zostaje zastąpiona** tą zmianą (podział per widok zamiast per język) — zadanie 0.1 koordynacyjnie aktualizuje tamtą zmianę przed startem implementacji; faza 9 nie była rozpoczęta.

## Capabilities

### New Capabilities
- `i18n-by-view-slices`: struktura tłumaczeń jako kompozycja modułów-plastrów per widok (`I18n/<View>.elm`, `Common`, `Errors`, fasada-kompozytor) przy zachowaniu tekstów PL/EN i wyników lokalizacji 1:1, z własnością każdego pola i każdej gałęzi `localize` przypisaną do dokładnie jednego właściciela.

### Modified Capabilities
- Brak. Wymaganie „I18n Translation Module” w `settings-and-user` (kompletne tłumaczenia PL/EN dla każdego widocznego ciągu) pozostaje bez zmian — zmienia się wyłącznie internalna organizacja modułu, zachowanie jest identyczne.

## Decisions

1. **Kształt API: plastry zagnieżdżone + fasada-kompozytor (potwierdzone przez użytkownika 2026-12-12, pytanie decyzyjne grill-me):** widok przyjmuje wyłącznie swój plaster typów; odrzucono płaski rekord składany pole-po-polu w fasadzie (widoki nadal zależą od całości, kompozytor listuje 145 pól) oraz wariant „tylko fizycznego podziału pliku przy 100% dawnym API” (brak węższych zależności widoków).
2. **Tożsamość zachowania ponad wszystko:** każdy literali PL, każda wartość EN i każdy wynik `localize` (w tym gałęzie o identycznym tłumaczeniu EN=PL i zwrot wejścia dla nieznanych napisów) identyczne jak przed podziałem; weryfikowane rozszerzonym `LanguageTest` i E2E w PL i EN.
3. **Plaster tylko dla widoków o istotnym zasobie:** próg ≥5 używanych pól typowanych lub ≥15 literali `localize` w pliku widoku (stan na 2026-12-12) — dotyczy 7 widoków; pozostałe widoki (`Header`, `Login`, `Notifications`, `Todo`, `QueenRearing*`, `Performance`, publiczne, `Landing`, `ConsentBanner`, `PrivacyPolicy`) współdzielą plaster `common`. Kryterium i listę plastrów dopuszcza do korekty inwentaryzacja z zadania 1, bez zmiany specyfikacji.
4. **Własność przez użycie, semantyka dla pól nieużywanych:** pole typowane trafia do plastra widoku, który go używa (`t.<pole>`); pole używane przez ≥2 widoki lub shell trafia do `common`; 41 pól dziś nieużywanych typowanie (m.in. wszystkie `varroa*`, `blad*`/`wynik*` zapotrzebowania, `directory*`) trafia do plastra widoku będącego jego semantycznym właścicielem — bo nadal obejmuje je `allTranslationValues` i test kompletności.
5. **Każdy plaster ma `localize` i `isEnglish`:** sygnatura widoku zmienia nazwę typu, ale treść (`t.localize`, `t.isEnglish`, `t.<pole>`) nie — mechaniczna migracja per widok, kompilator pilnuje kompletności.
6. **Fallback łańcuchowy w fasadzie:** `localize` plastra = własny lokalizator widoku, potem `Common`, potem `Errors`; pierwsza gałąź zmieniająca napis wygrywa, brak trafienia zwraca wejście (dzisiejsza semantyka `_ ->`). Dzięki temu string współdzielony renderowany w widoku działa bez duplikowania gałęzi w każdym plastrze.
7. **Faza 9 `refactor-main-module-split` zastąpiona, nie realizowana:** podział per język i per widok wzajemnie się wykluczają jako organizacja tego samego pliku; kolejka specyfikacji i tamta zmiana zostają zaktualizowane zadaniem 0.1. Po ukończeniu tej zmiany faza 9 nie wymaga osobnego zamykania — archiwizacja tamtej zmiany odnotowuje zastąpienie.
8. **Bez zmian w Firestore/portach/HTML:** brak nowych kolekcji, pól, reguł, indeksów, `data-testid`, klas CSS; `make rules_test` niewymagany, dopóki faza nie dotknie `firestore.rules` (nie powinna).

## Impact

- Nowe pliki: `frontend/src/I18n/{Common,Errors,ApiaryList,HiveDetail,Modals,UlikDetail,MatingApiary,CommercialHives,Settings}.elm`.
- Zmieniane: `frontend/src/I18n.elm` (fasada-kompozytor, docelowo <200 linii), sygnatury pierwszych parametrów w modułach `frontend/src/Views/*.elm` (typ plastra zamiast `Translations`), przekazywanie plastrów w dyspozytorze widoków `Main.elm`, importy w testach Elm używających `translationsFor`/`allTranslationValues` (API fasady bez zmian — większość testów bez zmian).
- Bez zmian: `firestore.rules`, `firestore.indexes.json`, Cloud Functions, porty i `index.js`, struktura HTML/`data-testid`, `README.md` (wewnętrzny podział modułów Elm, niewidoczny dla użytkownika — zweryfikowano przy tworzeniu zmiany).
- Wymagane testy per faza: `make elm_test`, `make e2e_test`; przed archiwizacją pełne `make all_test` (w tym `make test_openspec` dla artefaktów).
- Ryzyka główne: utrata lub podwójne przypisanie gałęzi `localizeText` przy przenoszeniu (minimalizowane inwentaryzacją literal→właściciel z weryfikacją skryptową w zadaniu 1 i testem kompletności), zmiana kolejności fallbacków dla literali występujących w kilku widokach (minimalizowane testem równoważności `localize` na pełnym dzisiejszym zbiorze literali), konflikty merge z każdą równoległą zmianą edytującą `I18n.elm` lub sygnatury widoków.
