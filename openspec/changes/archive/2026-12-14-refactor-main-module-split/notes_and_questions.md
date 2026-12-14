# Notatki i pytania — refactor modułu Main

## Decyzje (potwierdzone poleceniem użytkownika)

1. **Zakres polecenia:** dodać OpenSpec „żeby zrobić refactor” — wydzielić z modułu `Main` osobne moduły na funkcje generujące tekst dla kolejnych widoków (funkcje `view`) oraz wydzielić podfunkcje dla funkcji modelu z `Main` (logika `updateModel`/helpery). Dodatkowo użytkownik poprosił o wskazanie innych opcji na więcej krótszych modułów — odpowiedzią jest tabela opcji w tym pliku i w `design.md`.
2. **Tylko refactor:** zmiana nie wprowadza nowych funkcji ani nie zmienia zachowania — to wynika wprost z polecenia („żeby zrobić refactor i wyciągnąć…”).

## Decyzje zaproponowane przez agenta (wymagają późniejszej weryfikacji)

Zastępcze wybory agenta, oznaczone zgodnie z procedurą grill-me; każda jest odwracalna w obrębie fazy i nie blokuje utworzenia zmiany, ale powinna zostać potwierdzona przed rozpoczęciem odpowiedniej fazy:

1. **Faza 0 z `port module Ports` przed handlerami** zamiast zostawienia portów w `Main` — wynika z zakazu cykli importów w Elm (patrz fakty). Alternatywa niespójna dla większości ramion wołających porty.
2. **Wzorzec handlerów `Maybe`** (`Nothing` spoza domeny) zamiast migracji do architektury Tea z pod-`Msg` i `Html.map` — mniejszy diff, brak zmiany konstruktorów `Msg`.
3. **Kolejność faz:** porty → widoki → helpery → handlery, najmniejsze domeny handlerów najpierw; każda faza zielona osobno.
4. **Bez shimów re-eksportujących w `Main`:** testy aktualizują importy do nowych modułów; `Main exposing` docelowo `(Flags, init, main, update)`.
5. **Budżety:** `Main.elm` < 1500 linii, nowe moduły ≤ ~700 linii; przekroczenie wymusza dalszy podział w tej samej fazie.
6. **Poza zakresem teraz (ZASTĄPIONE 2026-12-11):** pierwotnie podział `Types/Core.elm`, `QueenRearing/Domain.elm`, `Views/QueenRearing.elm`, `I18n.elm`, `Todo/Rules.elm`, `Views/HiveDetail.elm` i `frontend/src/index.js` odłożono do osobnych zmian. Na polecenie użytkownika „opisz wszystkie te sugerowane refactorinngi w tym specu też” wszystkie zostały opisane w tej zmianie jako fazy 5–11 (mapy w `design.md`, wymagania w `spec.md`, zadania w `tasks.md`); każda faza nadal wymaga osobnego zatwierdzenia przed startem, a archiwizacja bez faz 5–11 jest dopuszczalna.

## Fakty ustalone z kodu (AI-resolvable)

- `frontend/src/Main.elm` ma 7001 linii: `init` (linie 72–318), sekcja portów (559–901, ok. 91 deklaracji), helpery modelu (319–558), helpery analityki/nawigacji (902–1326), `updateModel` (1382–5161, ok. 3780 linii, ok. 231 ramion `case Msg`), `subscriptions` (5162–5350), widoki w Main (5351–6431, w tym `modalsView` 408 linii), końcowe helpery korpus/ordering/snapshot (6432–7001). Źródło: `wc -l` i przegląd definicji kolumna-0 w `Main.elm`.
- Istniejący, działający wzorzec wydzielonych widoków: `frontend/src/Views/ApiaryList.elm` (`apiariesView`), `HiveDetail.elm`, `PasieczyskoTowarowe.elm`, `Trutowisko.elm`, `UlikDetail.elm`, `Landing.elm`, `Settings.elm`, `Todo.elm`, `Performance.elm`, `QueenRearing.elm`, `QueenRearingResources.elm`, `QueenAvailability.elm` — sygnatury `Translations -> Model -> Html Msg` (miejscami z `User`/rekordem informacji). Źródło: `frontend/src/Views/*.elm`.
- Widoki pozostałe w `Main` to wyłącznie funkcje warstwy prezentacji (`headerView`, `notificationsView`, `loginView`, `privacyPolicyView`, `consentBannerView`, `publicHeaderView`, `publicProfileView`, `publicDirectoryView`, `modalsView`) — nie wołają portów bezpośrednio, więc fazę 1 można robić przed albo po przeniesieniu portów; kolejność porty→widoki przyjęto dla prostszego jednego „przeniesienia korzenia”.
- Ramiona `updateModel` wołają porty zdefiniowane w tym samym pliku (np. zapisy pól uli/ulików/notatek, Trello, queen rearing). W Elm porty wolno deklarować tylko w modułach portów, a cykle importów są niedozwolone — dlatego wydzielenie handlerów wymaga wcześniejszego wydzielenia `port module Ports`. Źródło: sekcja `-- PORTS (OUT/IN)` w `Main.elm` (linie 559–901) i wywołania `js*` w ramionach `updateModel`.
- `Msg` (ok. 231 konstruktorów) i `Model` mieszkają w `frontend/src/Types/Core.elm` (696 linii), importowanym przez 35 plików `src`/`tests`. Źródło: `frontend/src/Types/Core.elm`, `grep -rln "Types.Core"`.
- Testy importujące helpery z `Main`: `frontend/tests/OrderTest.elm` (`moveById`, `normalizeOrder`, `replaceVisibleItems`), `ApiaryTest.elm` (funkcje korpusów, `init`, `update`), `NavigationTest.elm`, `NoteTagsTest.elm`, `PrivacyConsentTest.elm`, `WorkFrameTest.elm` (`Flags, init, update`). Źródło: nagłówki testów.
- Rozmiary pozostałych kandydatów: `frontend/src/QueenRearing/Domain.elm` 2523 linie, `Views/QueenRearing.elm` 1647, `frontend/src/index.js` 3459, `Todo/Rules.elm` 725, `I18n.elm` 551, `Types/Helpers.elm` 327, `Types/Decoders.elm` 253. Źródło: `wc -l frontend/src/**/*.elm frontend/src/index.js`.
- Wiele aktywnych zmian OpenSpec edytuje `Main.elm` (m.in. ustawienia warrozy, akcje uli, ocena hodowlana) — patrz `SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md`; wydzielenie handlerów/widoków zmniejsza konflikty merge w kolejnych zmianach, ale sama zmiana refactoru koliduje z nimi w trakcie trwania.

## Inne opcje na więcej krótszych modułów (odpowiedź na pytanie użytkownika) — obecnie fazy 5–11 tej zmiany

Poza dwoma kierunkami z polecenia (widoki z `Main`, podfunkcje modelu z `Main`) analiza kodu wskazuje — w kolejności wartości:

1. **`QueenRearing/Domain.elm` (2523 linie)** — największy dług po `Main`: podział na `Domain/Scheduling.elm`, `Domain/Batches.elm`, `Domain/Resources.elm`, `Domain/Analytics.elm` wg grup funkcji. Rekomendacja: **osobna następna zmiana** po tej (nie mieszać dwóch dużych refactorów naraz).
2. **`frontend/src/Views/QueenRearing.elm` (1647 linii)** — podwidoki do osobnych plików (`Views/QueenRearing/Batches.elm`, `Calendar.elm`, `Analytics.elm`, formularze), analogicznie do już wydzielonych `QueenAvailability` i `QueenRearingResources`. Osobna zmiana; rozważ przy okazji nowych funkcji hodowli.
3. **`frontend/src/index.js` (3459 linii)** — handlerów portów per domena (auth, pasieki, ule/uliki, notatki, queen rearing, Trello, mapa/geokodowanie) + osobny moduł stanu E2E (`window.__E2E__`). Osobna zmiana JS wymagająca pełnego E2E; w tej zmianie celowo nietknięty, by kontrakt portów dowodził fazę 0.
4. **`frontend/src/Types/Core.elm` (696 linii)** — typy domenowe per plik z aliasami re-eksportującymi w `Core` (np. `type alias Apiary = …`). Możliwe, ale `Model`/`Msg` są hubem dla 35 plików — churn duży, zysk mały. **Odradzane teraz**; rozważyć dopiero przy naturalnej okazji.
5. **`frontend/src/I18n.elm` (551 linii)** — `I18n/Polish.elm` i `I18n/English.elm` zwracające rekord `Translations`. Mechaniczne, ale dotyka każdego tekstu PL/EN naraz; robić tylko razem z testem `LanguageTest` i pełnym E2E obu języków.
6. **`frontend/src/Todo/Rules.elm` (725 linii)** — reguły per encja (ule towarowe, uliki, hodowla matek, ramka pracy). Opcjonalne; moduł jest tematycznie spójny.
7. **`frontend/src/Views/HiveDetail.elm` (689 linii)** — sekcja notatek (`Views/HiveNotes.elm`: `noteItemView`, `noteTagPickerView`) oraz elementy korpusów (`Views/KorpusItem.elm`). Opcjonalne przy kolejnych funkcjach karty ula.
8. **Dekodery payloadów w `subscriptions`** (inline w `Main`, m.in. Trello) — do `Types/Decoders.elm`; ujęte jako opcjonalna faza 4 tej zmiany.

Wniosek agenta po doprecyzowaniu użytkownika: wszystkie punkty 1–7 są opisane w tej zmianie jako fazy 5–11 (z mapami funkcji→moduł), realizowane etapami i osobno zatwierdzane — bez doklejania ich do diffu faz 0–3. Punkt 8 (dekodery) pozostaje opcjonalną fazą 4. Faza 11 (`Types/Core.elm`) jest celowo ostatnia i bramkowana osobną zgodą.

## Rozstrzygnięte pytania (Grill me)

1. **Czy zmiana ma zmieniać zachowanie?** Nie — polecenie mówi wprost o refactorze i wyciąganiu funkcji. Wszystkie wymagania zapisano jako zachowujące zachowanie.
2. **Skąd wziąć pewność, że żadne ramię `Msg` nie zginie?** Router `Maybe` + jawny fallback w `Main`, mapa domen w `design.md`, kompilator (niewyczerpane `case` w handlerach) i istniejące testy E2E każdej domeny — zapisane jako wymagania i zadania 3.9.
3. **Czy porty można wyciągnąć bez zmian w JS?** Tak, pod warunkiem zachowania nazw i typów payloadów; weryfikacja wymaga pełnego buildu (`make build`), nie tylko `elm-test` — zapisane w fazie 0 i ryzykach.

- `QueenRearing/Domain.elm` (2523 linie) importuje 9 plików w `frontend/src` i 4 pliki testowe jako `import QueenRearing.Domain as Domain` (`QueenRearingTest`, `QueenRearingCsvTest`, `PerformanceTest`, `TodoTest`); funkcja `calculateLineAvailability` ma ~236 linii (2224–2460) i nie wolno jej ciąć w połowie. Źródło: `grep -rln "QueenRearing.Domain"`, outline pliku.
- Helpery dat w `QueenRearing/Domain.elm` (`parseDate`, `daysToDate`) mają te same nazwy co w `Types/Helpers.elm` (linie 132–195), ale zwracają `DateParts` zamiast krotki `(Int,Int,Int)` — scalenie wymagałoby zmiany sygnatur, dlatego faza 5 ich nie scala. Źródło: `Types/Helpers.elm`, `QueenRearing/Domain.elm`.
- `Views/QueenRearing.elm`: jedyna funkcja widoku `queenRearingView` (17–1580) z let-związaniami `calendarSection` (680) i `analyticsSection` (932) oraz `case` podwidoków (1271); pomocnicze `batchTimeline`/`dateOrdinal`/`remainingText` na końcu pliku (1581–1647). Źródło: outline pliku.
- `frontend/src/index.js` (3459 linii): 68 rejestracji `app.ports.*.subscribe`, 56 odwołań do `window.__E2E__`, `Elm.Main.init` w linii 414, entry Vite z `frontend/index.html:12`; sekcje bez separatorów dla handlerów CRUD — grupowanie per domena wynika z kolejności subskrypcji portów. Źródło: `grep` po pliku, `frontend/index.html`.
- `I18n.elm`: alias `Translations` (6–134), `translationsFor` (135–143) z jednolinijkowymi rekordami PL/EN, funkcje błędów (144–551); testy `LanguageTest`/`TrutowiskoTest`/`PrivacyConsentTest` importują `I18n` — fasada zachowuje to API. Źródło: outline pliku i nagłówki testów.
- `Todo/Rules.elm` (725 linii): agregator 19–204, `hiveRules` 205–414, `ulikRules` 415–540, reguły queen/batch 541–725; `Views/HiveDetail.elm` (689): szkielet 15–278, notatki 279–452, ramka pracy 453–567, korpus 568–689. Źródło: outline plików.

## Otwarte pytania

Brak pytań blokujących **utworzenie** tej zmiany. Poniżej kwestie decyzyjne wymagające potwierdzenia przed fazami (właściciel: użytkownik):

1. **Potwierdzić decyzje zastępcze nr 1–6 powyżej?** W szczególności wzorzec `Maybe` dla handlerów i kolejność faz porty→widoki→helpery→handlery. Wpływ: architektura fazy 3; zmiana decyzji przed fazą 3 kosztuje tylko przepisanie `design.md`. **Blokuje start fazy 3**, nie faz 0–2.
2. **Czy robić od razu podział `QueenRearing/Domain.elm` i `Views/QueenRearing.elm` w tej zmianie?** **Rozstrzygnięte co do opisu:** użytkownik polecił opisać wszystkie sugerowane refactorinngi w tym specu, więc są to fazy 5–6 (i analogicznie 7–11) z zadaniami i bramkami. Otwarte pozostaje wyłącznie to, czy i kiedy realizować każdą fazę — rekomendacja: etapami po fazach 0–3, każdą osobno zatwierdzaną (rozmiar diffu kolejnych ~4000+ linii przeniesień). Nie blokuje utworzenia ani faz 0–3.
3. **Czy `modalsView` dzielić od razu na modale per encję?** Rekomendacja: jeden `Views/Modals.elm`, podział tylko po przekroczeniu 700 linii (zadanie 1.4/4.2). Nie blokuje.
4. **Czy dekodery z `subscriptions` do `Types/Decoders.elm` (faza 4)?** Rekomendacja: tak, jeśli recenzja nie puchnie. Nie blokuje faz 0–3.
5. **Termin realizacji względem aktywnych zmian edytujących `Main.elm`?** Refaktor najbezpieczniej robić na własnej gałęzi i merge'ować poza seriami funkcjonalnymi; kolejka specyfikacji wymaga aktualizacji w tej samej pracy. Właściciel: użytkownik. Nie blokuje zapisania specyfikacji.

## Pominięte obszary checklisty i uzasadnienie

- **Zachowanie produktu i przepływ użytkownika:** celowo bez zmian; zgodność wymuszają niezmienione testy E2E (wymaganie + bramki faz).
- **Model danych oraz Cloud Firestore, uprawnienia i bezpieczeństwo:** brak zmian schematu, reguł i indeksów; `make rules_test` niewymagany, dopóki faza nie dotknie `firestore.rules` (wtedy obowiązkowy).
- **Offline/PWA i urządzenia mobilne:** refactor nie dotyka service workera, cache ani layoutu; istniejące E2E responsywne pokrywają regresję.
- **Tryb ciemny (`dark:`):** klasy i kolory przenoszone 1:1; pokryte istniejącymi E2E w obu motywach.
- **Wydajność oraz koszt odczytów/zapisów:** liczba i payloady wywołań portów bez zmian; jedyna różnica to organizacja kodu w Elm (brak wpływu na zapytania Firestore).
- **Przypadki brzegowe i stany błędów:** zachowane przez niezmienione ramiona i testy; jedyny nowy przypadek (nieznany `Msg` w routerze) ma jawny scenariusz fallbacku w `spec.md`.
- **Testy i kryteria akceptacji:** ujęte w `tasks.md` (bramki per faza) i scenariuszach `spec.md`.

## Definition of done (Grill me)

- Każde wymaganie ma co najmniej jeden scenariusz `#### Scenario:` z WHEN/THEN/AND — tak (13 wymagań, 30 scenariuszy; po rozszerzeniu o fazy 5–11).
- Brak sprzeczności z istniejącymi specyfikacjami — tak: zmiana nie modyfikuje żadnego zachowania opisanego w `openspec/specs/*`; nowy capability opisuje wyłącznie organizację kodu.
- Wszystkie pytania rozstrzygnięte albo jawnie oznaczone jako nieblokujące z właścicielem i wpływem — tak: pytania 1–5 powyżej; pytanie 1 blokuje wyłącznie start fazy 3.
- Każdy pominięty obszar checklisty ma uzasadnienie — tak (sekcja powyżej).
- `make test_openspec` przechodzi w trybie strict — do zweryfikowania po utworzeniu artefaktów.
- `#TO_REVIEW` jest zdjęty ze `spec.md` dopiero po spełnieniu powyższych warunków — świadomie go nie dodano, bo wymagania są testowalne i kompletne; decyzje zastępcze wymagające potwierdzenia zapisano jawnie powyżej zamiast blokować specyfikację.

## Aktualizacja implementacyjna — Grill me (2026-12-13, faza 3)

Ponowny przegląd przy domknięciu fazy 3 (istotna zmiana artefaktów: nowe domeny, zastąpienie fazy 9, delegacje). Obszary checklisty oceniono ponownie: zachowanie produktu bez zmian (testy poniżej), model/Firestore i uprawnienia bez zmian, offline/PWA/tryb ciemny bez zmian, wydajność bez zmian merytorycznych (router pomija co najwyżej 15 tanich dyspozycji `case`), przypadki brzegowe = cztery delegacje przez wrapper opisane niżej, kryteria akceptacji = bramki fazy 3 w `tasks.md`.

### Fakty ustalone z kodu (AI-resolvable)

- Stan na starcie etapu: `frontend/src/Main.elm` 5748 linii; fazy 0–2 odzwierciedlone w kodzie, faza 3 nie (pełne `updateModel` w `Main`, moduły `Update/*` niepodłączone); kolejka błędnie oznaczała fazy 0–3 jako gotowe. Źródło: `wc -l frontend/src/Main.elm`, brak użyć `Update.*` poza importami w `Main.elm`.
- Wcześniej przygotowane stuby `Update/*` różniły się od ówczesnego `Main.updateModel` (uproszczone ciała, brakujące ramiona i pominięte efekty, np. `ExportPerformanceCsv`, `SpeechRecognitionEnded`, ręczne resetowanie formularzy queen); ich próbne podłączenie dawało 24 porażki testów Elm. Po wycofaniu `make elm_test` przechodził 317/317. Źródło: raport użytkownika z poprzedniej sesji + porównanie stubów z `Main.updateModel`.
- Po przepisaniu ramion 1:1 (266 konstruktorów `Msg`, każdy dokładnie w jednym module `Update/*` — zweryfikowane skryptowo) i podłączeniu routera: `make elm_test` 317/317, `Main.elm` 951 linii, żaden moduł `Update/*` nie przekracza 700 linii. Źródło: `make elm_test`, `wc -l frontend/src/Update/*.elm`.
- Cztery delegacje przez wrapper w dawnym `updateModel`: `NavigatePublicPath → UrlChanged` (linia 760), `NavigateCard → NavigateTo` (3057), `KorpusDropReceived → DropKorpusOn/After` (4027), `SpeechRecognitionEnded → SubmitSaveNote` (4529) — stan na `HEAD` przed zmianą. Źródło: `git show HEAD:frontend/src/Main.elm`.
- Faza 9 (I18n per język) została zastąpiona osobną zmianą `split-i18n-by-view` (kolejka specyfikacji, wpis `split-i18n-by-view`).

### Decyzje rozstrzygnięte w tej aktualizacji

1. **Ramiona verbatim zamiast stubów:** handlery `Update/*` przepisano 1:1 z ówczesnego `Main.updateModel` i dopiero owinięto w `Just (...)`; sformatowano wyłącznie nowe moduły (`elm-format`), bez formatowania całego `Main.elm`.
2. **Nowe/stare podziały domen:** dodano `Update.BreedingEvaluation` i `Update.Varroa` (funkcje powstałe po specyfikacji) oraz — zgodnie z zadaniem 3.8 — `Update.QueenRearingFilters` i `QueenRearing/Forms`, bo pełny handler queen przekraczał budżet 700 linii.
3. **Delegacje bez cykli:** powtarzalne delegacje rozwiązano rekurencją własnego handlera (`Public`, `Notes`, `Korpus`); `NavigateCard` używa `Navigation.navigateToView` i dokłada komendy analityczne wrappera dla wewnętrznego wywołania, więc zewnętrzny `Main.update` dokłada swoją komendę sekcji jak przed refaktorem. Żaden handler nie importuje `Main` ani innego `Update/*`.
4. **Helpery:** `pushPathCmd → Navigation`, `applyHiveFrameTypeDelta → ModelSync` (obok `applyUlikStateDelta`), helpery formularzy queen → `QueenRearing/Forms`.
5. **Faza 9:** oznaczona jako zastąpiona przez `split-i18n-by-view` w `proposal.md`, `design.md`, `tasks.md`, specyfikacji delta i kolejce; zadania 9.1–9.2 pozostają niedokończone z tego powodu.

### Otwarte pytania (nieblokujące domknięcia fazy 3)

1. Czy realizować fazy 4–8 i 10–11 (każda osobno zatwierdzana) czy archiwizować zmianę po fazach 0–3? Właściciel: użytkownik. Wpływ: wyłącznie zakres tej zmiany po domknięciu fazy 3; nie blokuje uznania fazy 3 za ukończoną.
2. Czy przed archiwizacją uruchomić pełne `make all_test` (E2E + OpenSpec) zamiast samej bramki fazy 3 `make elm_test`? Rekomendacja: tak przed `openspec archive` (zadanie 12.1 nadal otwarte).
