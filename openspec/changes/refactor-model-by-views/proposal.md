# Proposal: Refactor modelu Elm — poukładanie pól Model według widoków

## Why

`frontend/src/Types/Core.elm` definiuje jeden płaski rekord `Model` (linie 285–453), liczący **167 pól**, w którym obok kanonicznych danych współdzielonych (`apiaries`, `hives`, `uliki`, `notes`, `queenRearingData`) leżą: globalny chrome aplikacji (`authState`, `viewState`, `darkMode`, `language`, komunikaty), konfiguracja użytkownika lustrzana z `UserSettings`, oraz efemeryczny stan poszczególnych widoków i modali pogrupowany dziś jedynie prefiksami nazw (`performance*`, `queenRearing*`, `publicProfile*`, `zapotrzebowanie*`, `workFrame*`, `newHive*` itd.). Każdy widok w `frontend/src/Views/*.elm` przyjmuje cały `Model` (`Translations -> Model -> Html Msg`), a ~258 miejsc `{ model | … }` w `Main.elm` aktualizuje pola bez względu na właściciela pola — kosztowna zmiana w jednym widoku wymaga przeszukania całego rekordu, a granica odpowiedzialności „który widok owns to pole” istnieje tylko w nazwach pól.

Po wydzieleniu modułów widoków i handlerów (zmiana `refactor-main-module-split`, fazy 0–3) naturalnym kolejnym krokiem jest ta sama organizacja po stronie **danych**: `Model` staje się kompozycją nazwanych plastrów — wspólnego `data` i `config`, globalnego `shell` oraz plastrów per widok/obszar (lista pasiek, lista uli towarowych, karta ula, lista ulików, karta ulika, To-Do, hodowla matek, Performance, profil publiczny, ustawienia). Zmiana jest wyłącznie porządkowa: bez zmiany zachowania, konstruktorów `Msg`, kontraktu portów, schematu Firestore ani tekstów UI.

## What Changes

- **BREAKING (wewnętrzne, tylko Elm):** kształt rekordu `Model` zmienia się z płaskiego na zagnieżdżony. Dostęp przez płaskie `model.performanceTab` zastępują ścieżki `model.performance.tab`, `{ model | apiaries = … }` zastępuje `{ model | data = { model.data | apiaries = … } }` itd. Żaden konsument zewnętrzny (JS, Firestore, `data-testid`) nie widzi tej zmiany.
- `Model` dzieli się na 13 nazwanych plastrów (definicje typów w `Types/Core.elm`, docelowo per plik w fazie 11 splitu): `shell`, `data`, `config` oraz per widok/obszar: `apiaryList`, `hiveList`, `hiveDetail`, `ulikList`, `ulikDetail`, `todo`, `queenRearing`, `performance`, `publicProfile`, `settings`. Każde z 167 pól trafia do **dokładnie jednego** plastra (pełna mapa pól → plaster w `design.md`).
- **Wspólny plaster `data`** trzyma jeden kanoniczny cache współdzielony przez widoki (`apiaries`, `hives`, `uliki`, `notes`, `notesByHive`, `queenRearingData` wraz z flagą załadowania, flagi paginacji) — bez duplikowania danych per widok, tak aby zachować semantykę `cross-view-data-sync` i `syncApiaryContents`.
- **Plaster `config`** trzyma wartości konfiguracji lustrzane z `UserSettings` (`frameTypes`, `breedLines`, `enable*`, czasy hodowli, dane Trello), które widoki ustawień edytują, a pozostałe widoki tylko odczytują.
- **Plaster `shell`** trzyma stan globalny: `authState`, `viewState`, nawigację i historię, `darkMode`, `language`, komunikaty, zegar (`currentDate`, `currentEpoch`), deep-linki, zgodę/prywatność, menu, NFC oraz wspólne stany drag & drop i rozwijania sekcji detali.
- **Stan efemeryczny per widok** (filtry, formularze nowych/edytowanych/usuwanych encji, otwarte modale, edycja notatek, panel ramki pracy, podwidoki hodowli, zapotrzebowanie matek, usuwanie konta) trafia do plastra widoku/obszaru, który go używa — w tym flagi modali trzymane dziś w `Main`, których właścicielem jest widok wywołujący, a nie globalne `modalsView`.
- `Msg`, sygnatury widoków (`Translations -> Model -> Html Msg`) i handlerów `update` pozostają bez zmian; zmieniają się wyłącznie ścieżki dostępu do pól i konstrukcja literału `Model` w `init` oraz literały `Model` w testach.
- Realizacja **po fazach 0–3** `refactor-main-module-split` (decyzja użytkownika), małymi fazami per plaster/widok, każda z zielonym `make elm_test` i `make e2e_test`. W trakcie migracji dopuszczalny jest stan pośredni (część pól nadal płaska), ale faza jest domknięta dopiero, gdy jej plaster jest w pełni zagnieżdżony i nie ma już odwołań do starych ścieżek.
- Po zakończeniu migracji pola `Model` na poziomie głównym istnieją **wyłącznie jako plastry**; strażnik w postaci skryptu/grep weryfikuje brak odwołań do dawnych płaskich pól i brak odwołań widoku do plastra innego widoku poza wyjątkami `shell`/`data`/`config` (udokumentowanymi w `design.md`).

## Capabilities

### New Capabilities
- `model-by-view-slices`: struktura `Model` Elm jako kompozycja nazwanych plastrów `shell`/`data`/`config` oraz plastrów per widok/obszar, przy zachowaniu zachowania aplikacji, `Msg`, kontraktu portów i danych 1:1; z mapą własności każdego pola, fazami migracji per plaster i bramkami testowymi.

### Modified Capabilities
- Brak w specyfikacjach głównych (`openspec/specs/*`) — żadne wymaganie funkcjonalne się nie zmienia. Uwaga koordynacyjna: aktywna zmiana `refactor-main-module-split` w swoim wymaganiu „Behavior-preserving extraction” zakazuje zmian pól `Model`; ten zakaz przestaje obowiązywać dla prac po jej fazach 0–3, co należy zapisać jako aktualizację tamtej zmiany przed startem pierwszej fazy niniejszej zmiany (zadanie 0.1 w `tasks.md`).

## Decisions

1. **Plastry zagnieżdżone, bez podmodeli TEA (potwierdzone przez użytkownika w sesji grill-me, 2026-12-11):** `Model` pozostaje jednym rekordem kompozycji, widoki nadal przyjmują cały `Model`, `Msg` bez zmian. Odrzucono migrację do pod-`Msg` + `Html.map` per widok jako zmianę znacznie wykraczającą poza refactor — sprzeczną też z decyzją 4 zmiany `refactor-main-module-split`.
2. **Wspólny plaster `data` zamiast kopii per widok (potwierdzone przez użytkownika):** kanoniczny cache pasiek/uli/ulików/notatek/hodowli zostaje jeden; widoki czytają `model.data.*`. Chroni semantykę `cross-view-data-sync` (edycja w detalu widoczna na liście bez odświeżenia, `syncApiaryContents`, `refreshTodo`).
3. **Realizacja po fazach 0–3 `refactor-main-module-split` (potwierdzone przez użytkownika):** najpierw porty → widoki → helpery → handlery, potem plastry modelu. Dzięki temu ścieżki dostępu zmieniają się w już wydzielonych, małych modułach `Views/*` i `Update/*`, a nie w 7130-liniowym `Main.elm`.
4. **Zero zmiany zachowania (wymuszone zakresem „refactor”):** bez zmian konstruktorów `Msg`, tekstów UI, `data-testid`, klas Tailwind, payloadów portów, kolekcji/pól Firestore i reguł. Jedyna zmiana zauważalna z zewnątrz Elm to brak.
5. **Własność pola = widok, który je głównie czyta/pisze; wyjątki jawne:** pola konfiguracji (`config`) i zegara (w `shell`) są czytane przekrojowo i są udokumentowanymi wyjątkami od zasady „widok czyta tylko swój plaster + `data`”. Pola wspólne dla obu widoków detali (`expandedHiveSections`) lądują w `shell` jako współdzielony stan UI detali.
6. **Nazwy pól wewnątrz plastrów mogą stracić prefiks widoku** (np. `performanceTab` → `performance.tab`), ale nie jest to wymaganie kontraktowe — specyfikacja wymaga ścieżki zagnieżdżenia i jednoznacznej własności, a nazwy wybiera faza tak, by poniższe odwoływania nazewnicze w kodzie były spójne. (`design.md` podaje docelowe nazwy.)
7. **Typy plastrów mieszkają na początku w `Types/Core.elm`** obok `Model` (bez nowych cykli importów); ich ewentualne przeniesienie do plików per domena należy do fazy 11 splitu `Types/Core`, osobno zatwierdzanej — niniejsza zmiana jej nie wykonuje.
8. **Bez zmian w Firestore i regułach:** `make rules_test` niewymagany (chyba że faza przypadkiem dotknie reguł — wtedy obowiązkowy).

## Impact

- Zmieniane: `frontend/src/Types/Core.elm` (definicje `Model` i typów plastrów), `frontend/src/Main.elm` (`init` — literał `Model`, `update`/`updateModel` lub po splicie `Update/*` — ścieżki dostępu, `syncApiaryContents`, `refreshTodo`, `evaluateModelUliki`), wszystkie `frontend/src/Views/*.elm` (ścieżki dostępu do własnych pól), `frontend/src/Performance.elm`, `frontend/src/Todo/Rules.elm` (tylko jeśli czyta pola przez `Model`), moduły `Update/*` po splicie, oraz literały `Model` w `frontend/tests/*.elm` (m.in. `WorkFrameTest.elm`). Po fazach 0–3 splitu `Views/Modals.elm` czyta plastry właścicieli modali.
- Bez zmian: `frontend/src/index.js`, nazwy i payloady portów, `firestore.rules`, `firestore.indexes.json`, Cloud Functions, `README.md` (refactor wewnętrzny; struktura pól `Model` nie jest dokumentowana w README — zweryfikowano przy tworzeniu zmiany).
- Wymagane testy per faza: `make elm_test`, `make e2e_test` (+ `make test_openspec` dla artefaktów). Przed archiwizacją pełne `make all_test`.
- Ryzyko główne: przeoczone odwołanie do pola przy zmianie ścieżki (minimalizowane kompilacją Elm — brak pola to błąd typu — oraz strażnikiem grep) oraz konflikty merge z równoległymi zmianami funkcjonalnymi edytującymi `Main.elm`/`Views/*` — dlatego fazy są małe i zmiana startuje dopiero po splicie modułów.
