# Design: Podział testów E2E na kawałki per widok powiązane ze scenariuszami OpenSpec

## Context

Stan obecny (pomiary z repo, 2026-12-11):

| Plik E2E | Linie | Testy* | Główny problem |
|----------|-------|--------|----------------|
| `e2e/queen-rearing.spec.js` | 1737 | 16 | monolit: lista serii, szczegóły, zasoby, kalendarz, dostępność, zestawienia, CSV, Trello |
| `e2e/mating-apiaries.spec.js` | 842 | 13 | monolit: lista ulików, karta ulika, alerty, przenoszenie, NFC pasieczyska/ula |
| `e2e/apiary-lists.spec.js` | 537 | 12 | mieszane: listy pasieczysk, przełączniki modułów, kolejność, NFC/deep link |
| `e2e/note-tagging.spec.js` | 358 | 7 | spójny tematycznie (sekcja notatek karty ula) — wzór do przeniesienia bez dzielenia |
| `e2e/commercial-apiaries.spec.js` | 327 | 4 | lista uli + karta ula (korpusy, typy, dyktowanie) w jednym pliku |
| `e2e/login-and-settings.spec.js` | 284 | 8 | login + nawigacja główna + ustawienia w jednym pliku |
| `e2e/privacy-and-consent.spec.js` | 236 | 14 | spójny przekrojowo (baner, polityka, zgody) — zostaje przekrojowy |
| `e2e/public-profiles.spec.js` | 178 | 6 | profil publiczny + katalog + mapa + ustawienia profilu |
| `e2e/performance.spec.js` | 193 | 6 | zasadniczo jeden widok (plus 1 test powrotu z Ustawień) |
| `e2e/cross-view-data-sync.spec.js` | 169 | 5 | przekrojowy z definicji — zostaje |
| `e2e/component-standards.spec.js` | 156 | 4 | przekrojowy (standardy UI) — zostaje |
| `e2e/firebase-usage-analytics.spec.js` | 155 | 2 | przekrojowy — zostaje |
| `e2e/trutowsk-zapotrzebowanie.spec.js` | 235 | 1 | jeden widok (lista trutowisk, sekcja zapotrzebowania) |
| `e2e/todo.spec.js` | 221 | 2 | jeden widok, ale tylko 2 testy przy 57 scenariuszach specyfikacji |
| `e2e/commercial-hive-work-frame.spec.js` | 139 | 2 | spójny (karta ula) — przeniesienie |
| `e2e/form-validation.spec.js` | 89 | 2 | **nazwa kłamie**: zawiera tylko usuwanie konta |
| `e2e/responsive-layout.spec.js` | 86 | 1 | jeden mega-test odwiedzający 4 widoki |
| `e2e/branding.spec.js` | 14 | 1 | ikona strony — przekrojowy |

\* liczba przybliżona (`test('` w pliku); suma ok. 106 testów.

Struktura aplikacji, do której testy mają się odnosić:

- `frontend/src/Types/Core.elm` — `ViewState` (18 konstruktorów) i `QueenRearingSubView` (5 podwidoków: lista, kalendarz, zestawienia, eksport, dostępność).
- `frontend/src/Views/*.elm` — moduły widoków 1:1 (`ApiaryList`, `HiveDetail`, `Landing`, `PasieczyskoTowarowe`, `Performance`, `QueenAvailability`, `QueenRearing`, `QueenRearingResources`, `Settings`, `Todo`, `Trutowisko`, `UlikDetail`).
- `openspec/specs/` — ok. 50 specyfikacji, 828 scenariuszy; specyfikacje widokowe (`ui-ux-*`, 14 plików) dryfują względem plików E2E, bo nie ma mapy test → scenariusz.
- `playwright.config.js` — `testDir: './e2e'`, `workers: 1`, serwer dev na porcie per worktree; `Makefile` — `make e2e_test PLAYWRIGHT_ARGS=...` już obsługuje selekcję ścieżką pliku.
- Duplikacja setupu: identyczny blok `beforeEach` (stub GSI + zgoda) w 11 plikach; seedy `__E2E_STATE__` przepisywane inline w testach (np. pełne `userSettings` w `cross-view-data-sync.spec.js` i `performance.spec.js`); parser CSV napisany tylko w `queen-rearing.spec.js`.

## Goals / Non-Goals

**Goals:**

- Każdy widok ma swój plik (pliki) E2E, uruchamialny niezależnie przez `make e2e_test PLAYWRIGHT_ARGS=...`.
- Każdy test da się powiązać ze scenariuszem OpenSpec: adnotacja w teście + macierz `e2e/README.md` klasyfikująca każde wymaganie `openspec/specs/`.
- Monolity podzielone bez zmiany asercji; setup i fabryki w jednym miejscu (`e2e/helpers/`).
- Katalog dodatkowych scenariuszy (sekcja 5) dopisany batchami per widok po przeniesieniu jego testów.
- Zasada „zmiana widoku = test w pliku widoku” zapisana jako wymaganie i wpisywana do `tasks.md` zmian funkcjonalnych.

**Non-Goals:**

- Zmiana zachowania aplikacji, kodu Elm/JS, selektorów, tekstów UI, danych Firestore i reguł.
- Testy wizualne/screenshoty, nowi runnerzy, `workers > 1` i projekty Playwright per widok na start (decyzja 6 z proposals).
- Pokrycie każdego z 828 scenariuszy OpenSpec testem E2E — większość wymagań słusznie należy do testów Elm (czyste reguły: `Todo/Rules`, harmonogram hodowli, liczniki dostępności) albo `make rules_test` (reguły Firestore, do których tryb `__E2E__` w ogóle nie sięga). Celem jest jawna klasyfikacja, nie 1:1.
- Implementacja scenariuszy P2 przed implementacją zmian, które je odblokowują.

## Decisions

### 1. Jednostka podziału: widok (`ViewState` / podwidok QR)

Plik = jeden główny widok. Kroki dojścia (np. utworzenie pasieczyska, żeby otworzyć listę uli) zostają w pliku widoku docelowego; asercje o obcym widoku dopuszczalne tylko jako efekty przekrojowe udokumentowane adnotacją (np. alert To-Do po wycięciu ramki pracy w teście karty ula — główny widok to `HiveDetailView`). Podwidoki hodowli matek dostają osobne pliki, bo mają osobne wymagania specyfikacji (`queen-rearing-methods`, `queen-rearing-csv-export`, `queen-line-daily-availability` itd.) i osobne ekrany.

Odrzucone alternatywy:

- **Plik per specyfikacja OpenSpec** (np. jeden `mating-apiaries.spec.js` dla speca `mating-apiaries`): specyfikacje przecinają widoki (alert na karcie pasieczyska, przejścia na karcie ulika, zapotrzebowanie na liście) — wraca monolit pod inną nazwą.
- **Plik per funkcja** (notatki, NFC, kolejność jako osobne pliki globalne): funkcje są osadzone w widokach; deweloper zmieniający kartę ula musiałby znać rozproszone pliki.
- **Zostawić płasko i tylko dopisywać scenariusze**: nie usuwa bólu monolitów ani braku selekcji per widok.

### 2. Docelowy układ katalogów

```
e2e/
  helpers/
    session.js       # __E2E__, stub GSI, zgoda cookies, reset stanu, signIn(page, {uid,email})
    factories.js     # apiary({type,...}), hive(...), ulik(...), note(...), queenRearingState(...), userSettings(...)
    csv.js           # parseSemicolonCsv (z queen-rearing.spec.js)
    navigation.js    # menu główne, powrót, włączenie modułu w Ustawieniach, przejście do widoku
  views/
    public/
      landing.spec.js       # PublicLandingView (trasy /, /login, zakładki landingu)
      directory.spec.js     # PublicDirectoryView + mapa katalogu (apiary-map-from-address)
      profile.spec.js       # PublicProfileView (slug, Markdown, niepublikowane)
    login/
      login.spec.js         # LoginView (widok początkowy, przycisk Google, logout — patrz P0)
    apiaries/
      apiary-list.spec.js   # ApiariesView / MatingApiariesView / CommercialApiariesView (typy, CRUD, alerty na kartach)
      apiary-ordering.spec.js  # kolejność pasieczysk (apiary-ordering)
      apiary-nfc.spec.js    # link NFC pasieczyska, deep link #apiary/{id} (apiary-nfc-link)
    commercial/
      hive-list.spec.js     # HiveListView (PasieczyskoTowarowe): CRUD uli, kolejność, paginacja
      hive-detail.spec.js   # HiveDetailView: ustawienia, typy uli, edytor korpusów, konfiguracja matki
      hive-notes.spec.js    # sekcja Notatek karty ula: CRUD + dyktowanie głosowe
      note-tagging.spec.js  # tagi notatek (przeniesienie 1:1)
      work-frame.spec.js    # ramka pracy (przeniesienie 1:1)
    mating/
      ulik-list.spec.js     # UlikListView (Trutowisko): CRUD, filtry stanów/akcji, alerty, kolejność przefiltrowanych
      ulik-detail.spec.js   # UlikDetailView: przejścia stanów, PNU/PUNC, opalitek, data wprowadzenia, przenoszenie z detali
      mating-demand.spec.js # sekcja Zapotrzebowanie na liście trutowisk (trutowsk-zapotrzebowanie)
    queen-rearing/
      batches.spec.js       # QRSubViewList: lista serii, tworzenie/start, filtry, sortowanie, alerty
      batch-detail.spec.js  # QueenRearingBatchView: postęp/ukończenie, przypisania starter/finisher, komasowanie, notatki serii
      resources.spec.js     # QueenRearingResourcesView + QueenResourceDetailView (+ ramki hodowlane NFC)
      calendar.spec.js      # QRSubViewCalendar + kalendarze dostępności starter/finisher
      analytics.spec.js     # QRSubViewAnalytics: zestawienia skuteczności serii
      availability.spec.js  # QRSubViewAvailability (QueenAvailability): dostępność linii matek
      export.spec.js        # QRSubViewExport: CSV serii i zasobów + eksport Trello
    settings/
      settings.spec.js      # SettingsView: przełączniki, język, motyw, zwijane sekcje, listy typów/ras, progi
      public-profile.spec.js# sekcja profilu publicznego w Ustawieniach
      account-deletion.spec.js # usuwanie konta (z form-validation.spec.js)
    todo/
      todo.spec.js          # TodoView (początkowo 1:1; P1: podział per źródło reguły — patrz sekcja 5)
    performance/
      performance.spec.js   # PerformanceView
  cross-cutting/
    main-navigation.spec.js # menu, historia wstecz, fallback po wyłączeniu bieżącego widoku, klawiatura
    cross-view-data-sync.spec.js
    consent.spec.js         # baner zgód + polityka prywatności (privacy-and-consent.spec.js)
    analytics.spec.js       # firebase-usage-analytics.spec.js
    component-standards.spec.js
    branding.spec.js
    responsive.spec.js      # do czasu rozbicia na smoke'y per widok (P1)
    form-validation.spec.js # NOWE: wspólne reguły modali; walidacja formularzy per encja żyje w plikach widoków
  README.md                 # mapa widok → pliki, konwencje, macierz pokrycia OpenSpec
```

Uwagi: `workers: 1` i `testDir: './e2e'` bez zmian — Playwright rekurencyjnie znajduje `*.spec.js` w podkatalogach, a pliki w `helpers/` (bez `.spec.`) nie są traktowane jako testy. Nazwy katalogów grupują widoki współdzielące moduł Elma albo domenę (lista pasieczysk współdzieli `Views.ApiaryList`; hodowla matek ma 7 plików, więc własny katalog jest konieczny).

### 3. Mapa przenoszenia istniejących plików (1:1, bez zmiany asercji)

| Obecny plik | Docelowe pliki | Uwagi |
|-------------|----------------|-------|
| `apiary-lists.spec.js` | `apiaries/apiary-list.spec.js` (CRUD pasieczyska, widoki typowe, tworzenie z widoku typowego, alert uwagi trutowiska z `mating-apiaries` 7.2), `apiaries/apiary-ordering.spec.js` (kolejność 3 pasieczysk), `apiaries/apiary-nfc.spec.js` (link NFC + deep link), `cross-cutting/main-navigation.spec.js` (wyłączenie modułu i fallback, trwałość przełączników) | test przeciągania obejmujący 3 listy dzielimy na 3 scenariusze per lista (wyjątek 1:1 zatwierdzany w fazie) |
| `mating-apiaries.spec.js` | `mating/ulik-list.spec.js` (tworzenie ulików, alerty listy, filtry 7.1/7.3/9, przenoszenie z listy 12), `mating/ulik-detail.spec.js` (14, 11 wybór rasy, przenoszenie z detali 13/16, automatyczne przejścia 17, data wprowadzenia 18), część NFC testu 15 → `apiaries/apiary-nfc.spec.js`, część ula → `commercial/hive-detail.spec.js` | test 15 jest dziś hybrydą pasieczysko+ul; dzielimy go na dwa scenariusze NFC |
| `queen-rearing.spec.js` | `batches` (sortowanie/urgency, alert czerwony, filtry x2), `batch-detail` (ukończenie bezpośrednie i zero przyjętych, niezależne przypisania starter/finisher, komasowanie), `resources` (edycja zasobów i ramki hodowlane NFC), `calendar` (kalendarz prac, kalendarze dostępności), `analytics` (skuteczność serii), `availability` (dostępność linii), `export` (CSV x2, puste datasetty, Trello) | największy diff; robić jako ostatnią fazę podziału, po helperach |
| `commercial-apiaries.spec.js` | `commercial/hive-list.spec.js` (test 6: CRUD + kolejność uli), `commercial/hive-detail.spec.js` (17 korpusy, 6.5 typy leżak/kombinowany), `commercial/hive-notes.spec.js` (dyktowanie głosowe) | dyktowanie jest dziś w jednym pliku z listą — wydzielamy sekcję notatek |
| `login-and-settings.spec.js` | `login/login.spec.js` (test 1), `cross-cutting/main-navigation.spec.js` (klawiatura nawigacji, etykiety menu PL/EN), `settings/settings.spec.js` (kolory/fokus akcji, trwałość języka i ciemnego motywu, zwijane sekcje) | — |
| `form-validation.spec.js` | `settings/account-deletion.spec.js` | nazwa zwolniona dla prawdziwych testów walidacji (sekcja 5) |
| `public-profiles.spec.js` | `public/profile.spec.js` (trasa profilu), `public/directory.spec.js` (katalog, historia przeglądarki, mapa x3), `settings/public-profile.spec.js` (publikacja/zmiana nazwy/usunięcie z Ustawień) | — |
| `privacy-and-consent.spec.js` | `cross-cutting/consent.spec.js` | przełącznik analityki w Ustawieniach zostaje scenariuszem przekrojowym z adnotacją na `settings-and-user` |
| `performance.spec.js` | `views/performance/performance.spec.js` | test „back from Settings and Performance” dostaje adnotację `main-navigation`; docelowo może trafić do `cross-cutting/main-navigation` — decyzja przy przenoszeniu, jeden test Jedenpliku |
| `responsive-layout.spec.js` | `cross-cutting/responsive.spec.js` (na start, 1:1) | rozbicie na smoke per widok w P1 (sekcja 5, NEW-14) |
| `todo.spec.js`, `note-tagging.spec.js`, `commercial-hive-work-frame.spec.js`, `cross-view-data-sync.spec.js`, `component-standards.spec.js`, `firebase-usage-analytics.spec.js`, `branding.spec.js`, `trutowsk-zapotrzebowanie.spec.js` | przeniesienie 1:1 do katalogów z sekcji 2 (`trutowsk-*` → `mating/mating-demand.spec.js`) | pliki już spójne tematycznie |

### 4. Helpery, konwencje i śledzalność

**Helpery** (`e2e/helpers/`):

- `session.js`: `installE2ESession(page)` (init script `__E2E__`, stub GSI z przyciskiem PL/EN, język PL, goto `/`, odrzucenie zgód do niezbędnych), `signIn(page, { uid, email })`, `resetE2EState(page)` (usuwa `__E2E_STATE__`, przeładowuje). Jedyny plik znający tekst „Tylko niezbędne”.
- `factories.js`: `apiary({ id, name, type, order, ... })`, `hive({...})`, `ulik({...})`, `note({...})`, `userSettings({...})`, `queenRearingState({...})` — komplet pól wymaganych przez dekodery Elma; wartości domyślne jak w dzisiejszych seedach (np. `hatchingToMatingDays: 12`, `maxUlikHistoryLimit: 40`). Testy budują stan startowy fabryką zamiast przepisywać JSON-y; testy budujące stan przez UI (CRUD) zostają UI-owe.
- `csv.js`: `parseSemicolonCsv` przeniesiony z `queen-rearing.spec.js`.
- `navigation.js`: otwarcie menu, klik widoku po nazwie PL/EN, włączenie modułu w Ustawieniach (sekcja + toggle), powrót. Ogranicza kruchość kroków dojścia powtarzanych w każdym pliku.

**Konwencje nazewnictwa:**

- Plik: kebab-case od nazwy widoku/podwidoku (`batch-detail.spec.js`, `ulik-detail.spec.js`), katalog od grupy.
- Blok: `test.describe('<ViewState|QRSubView>: <krótki opis po polsku>', ...)` — np. `QueenRearingView (lista serii): filtry`. Nazwa widoku w tytule grup ułatwia filtrowanie po `-g` w Playwright (przez `PLAYWRIGHT_ARGS`).
- Tytuły testów istniejących: bez zmiany przy przenoszeniu (wyjątki z sekcji 3). Nowe testy: tytuł PL opisujący scenariusz użytkownika (jak tytuły scenariuszy OpenSpec), bez numeracji „14.” (numeracja z `comprehensive-test-scenarios` dziś myli porządek).
- Adnotacja śledzalności przy bloku `describe` albo teście: `test('...', { annotation: [{ type: 'openspec', description: 'openspec/specs/mating-apiaries/spec.md — Automatic entry into Potentially Unmated (PNU)' }] }, ...)`. Jeden test może nieść kilka adnotacji (specyfikacja główna + `ui-ux-*`).

**Macierz** (`e2e/README.md`): tabela `Wymaganie OpenSpec (specyfikacja — nazwa) | Poziom | Plik testu` dla każdej specyfikacji w `openspec/specs/`; wiersze bez pokrycia E2E wskazują plik Elm (`frontend/tests/...`) albo `rules_test` albo „ręczne: uzasadnienie”. Przy każdej zmianie testów macierz jest aktualizowana w tym samym kroku. Opcjonalna faza 8 domyka to skryptem `scripts/check-e2e-traceability.mjs` (każdy plik w `views/` ma ≥1 adnotację `openspec`; każda ścieżka pliku w macierzy istnieje), uruchamianym przez nowy cel Make — tylko jeśli koszt jest niski; macierz ręczna jest poziomem minimalnym.

### 5. Dodatkowe scenariusze — propozycje (katalog do dopisania po podziale)

Priorytety: **P0** — luki względem specyfikacji już obowiązujących, do dopisania przy podziale danego widoku; **P1** — pogłębienie i ujednolicenie (per-widok smoke); **P2** — bramkowane implementacją aktywnych zmian funkcjonalnych. „Źródło” wskazuje specyfikację, z której scenariusz wynika (istniejącą albo aktywną zmianę).

#### P0 — braki względem obowiązujących specyfikacji

| ID | Scenariusz | Plik docelowy | Źródło |
|----|------------|---------------|--------|
| NEW-01 | Walidacja pustej/nieprawidłowej nazwy pasieczyska, ula i ulika: błąd, modal otwarty, dane formularza zachowane, nic nie zapisane | `apiaries/apiary-list`, `commercial/hive-list`, `mating/ulik-list` (+ wspólne reguły w `cross-cutting/form-validation`) | zadania `comprehensive-test-scenarios`; dziś `form-validation.spec.js` tej funkcji nie testuje wcale |
| NEW-02 | Walidacja hodowli: wylęgnięte > przyjętych, wartości ujemne, zerowe larwy przy starcie serii → błąd i brak zapisu | `queen-rearing/batches`, `batch-detail` | `queen-rearing` (walidacja liczby przyjętych/wylęgniętych); `comprehensive-test-scenarios` |
| NEW-03 | Wylogowanie: powrót do logowania/landingu, menu i widoki chronione niewidoczne, dane niedostępne do ponownego zalogowania, po zalogowaniu powrót do listy pasieczysk | `login/login` + `cross-cutting/main-navigation` | `comprehensive-test-scenarios` (zad. logout); dziś tylko incydentalny klik w `apiary-lists` |
| NEW-04 | Zimne wejście i nieznane trasy publiczne: `/` → zakładki landingu → `/login`; nieznany slug profilu i nieznana ścieżka → fallback landingu, nie biały ekran | `public/landing`, `public/profile`, `public/directory` | `public-landing-page`, `apiary-public-page-and-directory`; zadanie z `comprehensive-test-scenarios` |
| NEW-05 | Zimne wejście deep-linków: link NFC ula/ulika i ramki hodowlanej otwarty przed zalogowaniem czeka na sesję i trafia we właściwe szczegóły; obcy/nieistniejący identyfikator → bezpieczny fallback | `commercial/hive-detail`, `mating/ulik-detail`, `queen-rearing/resources`, `apiaries/apiary-nfc` (częściowo istnieje dla pasieczyska) | `apiary-nfc-link`, `nfc-and-data`, `queen-rearing` (inteligentny routing NFC ramki) |
| NEW-06 | Stan prawdziwie pusty per widok odróżniony od pustego wyniku filtra/wyszukiwania: konto bez pasieczysk, pasieczysko bez uli/ulików, brak serii przy zachowanych zasobach, pusty katalog publicznych profili | po jednym scenariuszu w plikach list: `apiary-list`, `hive-list`, `ulik-list`, `batches`, `directory` | `apiary-views`, `hives`, `mating-apiaries`, `queen-rearing` (pusty stan vs pusty wynik wyszukiwania — dziś tylko hodowla), `todo-view-issues-navigation` (brak danych vs brak zadań) |
| NEW-07 | Propagacja ustawień harmonogramu: zmiana progu dni wylęg→unasiennienie w Ustawieniach przelicza daty PNU/PUNC na karcie ulika i pozycje To-Do | `settings/settings` (ustawienie) + `mating/ulik-detail` (efekt) + `cross-cutting` (powrót do To-Do) | `mating-apiaries` (progi), `settings-and-user`; zadanie z `comprehensive-test-scenarios` (schedule thresholds) — dziś progi występują tylko jako seed |
| NEW-08 | Metoda hodowli matek: wybór metody w Ustawieniach zmienia wymaganą walidację zasobów i dostępny opis metody (ikona info) | `settings/settings` + `queen-rearing/resources` | `queen-rearing-methods` (5 scenariuszy, dziś brak dedykowanego E2E) |
| NEW-09 | Listy ustawień propagują do formularzy konsumentów: dodanie typu ramy/ulika i linii matki w Ustawieniach od razu pojawia się w dropdownach tworzenia ula/ulika; usunięcie używanego wpisu nie wywraca formularza | `settings/settings` + `commercial/hive-detail` + `mating/ulik-detail` (część: wybór rasy już jest w teście 11) | `settings-and-user` |
| NEW-10 | Odświeżenie strony na szczegółach widoku zachowuje kontekst (albo dokumentowany fallback): karta ula, karta ulika, szczegóły serii po `reload` w trybie E2E | `commercial/hive-detail`, `mating/ulik-detail`, `queen-rearing/batch-detail` | `main-navigation`, `cross-view-data-sync` (wejście w widok nie pokazuje nieaktualnego cache) |

#### P1 — pogłębienie i ujednolicenie per widok

| ID | Scenariusz | Plik docelowy | Źródło |
|----|------------|---------------|--------|
| NEW-11 | Escape zamyka modal tworzenia/edycji/potwierdzenia usunięcia w każdym głównym widoku, fokus wraca na element wywołujący, dane niezapisane odrzucone jak przy „Anuluj” | smoke per widok: `apiary-list`, `hive-list`, `ulik-list`, `resources`, `settings` (modal us. konta) | `ui-component-standards`, `ui-ux-*`; dziś zero testów Escape w całym E2E |
| NEW-12 | Operacje destrukcyjne per widok: anulowanie usunięcia zachowuje encję i liczniki, potwierdzenie usuwa i odświeża listy/matryce bez przeładowania (pasieczysko z ulami, ul poza pierwszą stroną, ulik, seria zwalniająca zasoby) | pliki list/szczegółów każdego widoku | `apiary-views`, `hives`, `mating-apiaries`, `queen-rearing`; częściowo istnieje (seria, ul poza stroną) |
| NEW-13 | Paginacja „Pokaż więcej” per lista z aktywnym filtrem: uliki po filtrze stanu, notatki ula po filtrze tagu (jest), ule (jest) — dopisać uliki + zachowanie liczników/alertów po dograniu | `mating/ulik-list`, `commercial/hive-notes` | `ui-ux-commercial-hive-list`, `ui-ux-mating-apiary-list`, `cross-view-data-sync` |
| NEW-14 | Responsywność per widok zamiast mega-testu: 375px i 1280px, brak poziomego overflow, cele dotykowe ≥44px, modale mieszczą się w ekranie — po jednym smoke'u w plikach: To-Do, Performance, QueenAvailability, kalendarz hodowli, karta ula (edytor korpusów), karta ulika (oś czasu), Ustawienia (modal us. konta), katalog publiczny z mapą | pliki widoków (wspólny helper `assertNoHorizontalOverflow` z dzisiejszego `responsive-layout`) | 14 specyfikacji `ui-ux-*`; `ui-responsive-layout` („weryfikacja mobilna i desktopowa dla kolejnych widoków”) |
| NEW-15 | Smoke językowy i motywu per widok: przełączenie PL→EN w trakcie widoku przemalowuje napisy interfejsu widoku (nie dane użytkownika), tryb ciemny zachowuje kontrast akcji głównych/destrukcyjnych | po jednym scenariuszu w: `ulik-detail`, `hive-detail`, `settings`, `public/landing`, `queen-rearing/availability`, `todo` (rozszerzenie) | `settings-and-user` (tłumaczenia wszystkich widoków), `ui-theme-colors`, `public-landing-page` |
| NEW-16 | To-Do per źródło reguły: osobny scenariusz dla reguł uli towarowych, ulików weselnych i serii hodowlanych — pozycja, severity, sortowanie wg terminu, nawigacja do szczegółów i powrót; stan „brak danych” ≠ „brak zadań”; limit widoczny na liście | `views/todo/` (docelowo `todo-hives.spec.js`, `todo-uliki.spec.js`, `todo-queen.spec.js` albo bloki `describe` w jednym pliku) | `todo-view-issues-navigation` (57 scenariuszy — dziś 2 testy E2E, reszta w Elm `TodoTest`) |
| NEW-17 | Podwidoki hodowli matek zachowują kontekst: zmiana zakładki nie gubi filtrów listy serii; kalendarz prac przechodzi tydzień w obie strony przez granicę miesiąca; dostępność matek odrzuca zakres odwrócony (od > do) i obsługuje zakres jednondniowy | `queen-rearing/batches`, `calendar`, `availability` | `queen-rearing`, `queen-line-daily-availability` (walidacja zakresu dat) |
| NEW-18 | Publiczne: złośliwy Markdown w profilu (skrypty/linki `javascript:`) jest sanityzowany; mapa katalogu przy drugiej wizycie używa cache geokodowania (brak nowych wywołań sieci), po zmianie adresu przelicza marker | `public/profile`, `public/directory` | `apiary-public-page-and-directory` (sanityzacja), `apiary-map-from-address` (cache) |
| NEW-19 | Performance: granice okresu (od = do, okres z przyszłości/pusty zakres), rozdzielność zakładek metryk trutowisk i serii hodowlanych, serie bez ukończonych batchy nie wywracają widoku | `performance/performance` | `apiary-and-series-performance` (54 scenariusze; dziś 6 testów) |
| NEW-20 | Kontynuacja po błędzie zapisu w trybie E2E: symulowane odrzucenie zapisu notatki/ula pokazuje błąd i przywraca ostatni potwierdzony stan — **wymaga najpierw decyzji o mechanizmie symulacji błędu w harnessie E2E** (pytanie 6 w notatkach); bez niej scenariusz pozostaje Elm-level | `commercial/hive-notes`, `cross-view-data-sync` | `cross-view-data-sync` (wycofanie błędu) |

#### P2 — bramkowane aktywnymi zmianami funkcjonalnymi (dopisywane przy ich implementacji, w plikach niżej)

| ID | Scenariusz | Plik docelowy | Blokuje na |
|----|------------|---------------|------------|
| NEW-21 | Akcje ula towarowego: wykonanie każdej z 5 akcji zapisuje notatkę z popupem ramek, widoczną na karcie ula i w To-Do wg reguły | `commercial/hive-detail` (nowy blok Akcje) | `akcje-ule-towarowe` |
| NEW-22 | Warroza: pomiar w karcie ula zapisuje notatkę pomiarową, wykres pasieczyska agreguje trendy, skuteczność leczenia porównuje pomiary przed/po | `commercial/hive-detail` + nowy `commercial/varroa.spec.js` albo podwidok pasieczyska | wybór `varroa-monitoring-chart` vs `monitorowanie-warrozy-ule-towarowe`, potem `skutecznosc-leczenia-warrozy` |
| NEW-23 | Ocena hodowlana ula: formularz 23 pytań zapisuje ocenę jako notatkę, sekcja „Przegląd do oceny” respektuje flagę ustawień, eksport CSV oceny | `commercial/hive-detail` | `commercial-hive-breeding-evaluation` |
| NEW-24 | Udostępnianie pasiek: zaproszony współużytkownik (rola viewer/editor) widzi pasieczysko, viewer nie może zapisywać, właściciel cofa dostęp — drugi `uid` w seedzie E2E | `apiaries/apiary-list` + `commercial/hive-list` + `mating/ulik-list` (rola per widok) | `apiary-sharing-between-users`; reguły nadal `rules_test` |
| NEW-25 | Ograniczenie logowania do allowlisty: użytkownik spoza listy dostaje odmowę i brak sesji, użytkownik z listy loguje się normalnie | `login/login` | `allowed-emails-login-restriction` |
| NEW-26 | Tag TODO na notatce ula: oznaczenie notatki i wpis na liście To-Do z nawigacją do notatki i oznaczeniem wykrzyknikiem | `commercial/hive-notes` + `todo/` | `hive-note-todo-tag` |

### 6. Kolejność faz (zgodna z `tasks.md`)

0. **Helpery + pilotaż**: wydzielić `e2e/helpers/*`, przełączyć jeden mały plik (`todo.spec.js`) i jeden duży (`mating-apiaries.spec.js`) jako dowód; zmierzyć liczbę testów przed/po.
1. **Macierz pokrycia**: `e2e/README.md` z klasyfikacją wymagań wszystkich specyfikacji i mapą widok → plik (bez przenoszenia testów) — punkt odniesienia dla kolejnych faz.
2. **Widoki małe i publiczne**: login, public, settings (z wydzieleniem account-deletion i public-profile), performance, todo.
3. **Pasieczyska i towarowe**: apiaries (+NFC, ordering), commercial (lista, szczegóły, notatki, tagi, ramka pracy).
4. **Trutowiska**: mating (lista, szczegóły, zapotrzebowanie).
5. **Hodowla matek**: queen-rearing (7 plików) — na końcu podziału, po helperach i przy największym doświadczeniu z faz pilotażowych.
6. **Przekrojowe**: main-navigation (zebranie scenariuszy nawigacji z plików widoków), consent, analytics, component-standards, branding, responsive (przeniesienie 1:1).
7. **Dodatkowe scenariusze**: P0 przy okazji każdej fazy widoku (np. NEW-01/06/10 razem z plikiem), P1 po podziale; P2 odnotowane jako zadania w zmianach funkcjonalnych, nie tutaj.

Każda faza: `make e2e_test` zielony (pełna suita), liczba testów ≥ baseline, macierz zaktualizowana, stare pliki usunięte dopiero gdy ich scenariusze są w nowych plikach (bez dublowania).

## Risks / Trade-offs

- [Przeniesienie zmienia krok i maskuje regresję] → zasada 1:1, porównanie liczby testów i tytułów przed/po per plik, pełne `make e2e_test` po każdej fazie.
- [Wspólny stan `__E2E_STATE__` i serwer dev utrudniają równoległość] → bez zmiany `workers: 1`; unikalne `uid` per plik jak dziś; projekty Playwright dopiero po dowodzie izolacji.
- [Macierz pokrycia dryfuje od rzeczywistości] → macierz aktualizowana w tej samej zmianie co testy (wymaganie specyfikacji); opcjonalny skrypt kontrolny w fazie 8.
- [Za duży katalog nowych scenariuszy spowalnia podział] → P0/P1/P2 i reguła „nowe scenariusze dopiero po przeniesieniu widoku”; archiwizacja zmiany jest możliwa po fazach 0–6 z P1/P2 jako świadomie odłożonymi (zadania jawnie oznaczone).
- [Konflikt z `refactor-main-module-split`] → zmiana nie dotyka kodu aplikacji; wyłączność na plikach widoków tylko po stronie testów; nie prowadzić obu równolegle na tych samych branchach widoków.

## Otwarte decyzje projektowe (szczegóły w `notes_and_questions.md`)

Położenie katalogów, mechanizm adnotacji, cel Make per widok, mechanizm symulacji błędów zapisu (NEW-20) i zakres pierwszej partii implementacji wymagają potwierdzenia właściciela przed fazami, których dotyczą; żadna nie blokuje utworzenia tej zmiany.
