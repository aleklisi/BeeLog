# Notatki i pytania — optymalizacja schematu bazy danych i testy wydajnościowe

## Decyzje (potwierdzone)

- **Dwie fazy:** (1) pomiar bazowy obecnego zachowania, (2) optymalizacja i porównanie z baseline.
- **Schemat pozostaje wielokorzeniowy:** `pasieczyska`, `hives` i kolekcje hodowli matek; nie przepisujemy aplikacji na model w pełni zagnieżdżony.
- **Podsumowanie vs szczegóły:** pasieczysko ma `name`, `apiaryType`, `adminId`, `order`, `hiveCount`, `ulikCount`, `updatedAt`; ule/uliki mają pola listy; historia i notatki ładowane na żądanie (podkolekcje lub ograniczony bufor ostatnich N).
- **Denormalizacja dostępu:** `apiaryId` + `adminId`/`ownerUid` na dokumentach dzieci; walidacja przy zapisie; reguły bez `get()` w typowych ścieżkach.
- **Paginacja/wirtualizacja:** listy >100 elementów przez `limit` + `startAfter` lub wirtualizację; strona 50–100; brak pobierania wszystkiego.
- **Listenery:** tylko widoczny widok; odsubskrybowanie przy zmianie widoku, wylogowaniu i usunięciu konta; brak duplikatów.
- **Indeksy:** `apiaryId + order`, `userId + status` (kolekcje hodowlane; równoważne `ownerUid + status`), collection group `email`; wszystko w `firestore.indexes.json`.
- **Liczniki:** `hiveCount`/`ulikCount` transakcyjnie + recompute.
- **Kompatybilność:** dekodery wstecznie kompatybilne; skrypt migracyjny z `--dry-run`, bez uruchamiania na produkcji.
- **Generator:** `scripts/load-test/`, stały seed, idempotentny, tylko emulator, odmowa dla projektu produkcyjnego.
- **Profile:** dokładnie 10 × (200 Mini Plus + 3 serie) oraz 30 × 100 uli towarowych.
- **Metryki/progi:** FCP, render listy, przełączanie widoków, zapis, odczyty/zapisy; FCP < 2,5 s, lista < 2 s, < 50 odczytów na listę, brak pełnego skanowania.
- **`make load_test`** + dokumentacja.
- **Brak migracji produkcji w tej zmianie.**
- **Zakres zapytań:** zoptymalizowane zostają wyłącznie zapytania Q1–Q10 z osobnych specyfikacji `q1-apiary-list-query` … `q10-queen-rearing-legacy-migration`; zapytania jednostkowe i już ograniczone pozostają bez zmian (weryfikacja kodu 2026-12-10).

## Rozstrzygnięte pytania

1. Historię ulików przechowujemy jako ograniczony bufor ostatnich 20–40 wpisów oraz pełną historię w podkolekcji; dokładną wielkość bufora wybieramy po baseline na podstawie rozmiaru dokumentu i wzorca odczytów.
2. Notatki pozostają w istniejącej podkolekcji; nie dublujemy ich w dokumencie ula.
3. `hiveCount`/`ulikCount` pozostają licznikami wewnętrznymi i nie dodają nowej prezentacji w UI.
4. Środowisko porównawcze to Chromium z 4× CPU slowdown i ograniczeniem 4G; dokładną konfigurację zapisujemy w raporcie.
5. Raportujemy odczyty i zapisy, nie koszt w dolarach, ponieważ koszt zależy od cennika i środowiska wdrożeniowego.
6. Kolekcje hodowli matek zachowują `userId`; nie dodajemy im `adminId` ani relacji do pasieczyska.
7. Pomiary tej zmiany działają wyłącznie na emulatorze; staging i próbki produkcyjne pozostają poza zakresem.
8. **Próg odczytów liczy narzut, nie stronę (2026-12-09).** Narzut poza dokumentami strony < 10 na wejście w listę; strona 50 dokumentów to oczekiwane 50 odczytów. Powód: próg „< 50 łącznie” jest nieosiągalny po usunięciu `get()` z reguł. Wpływ: wymaganie „Metryki i progi” i tabela scenariuszy.
9. **Pełna historia ulików nie jest zapisywana w podkolekcji (2026-12-09).** Zostaje bufor w dokumencie (`maxUlikHistoryLimit`, domyślnie 40); zapisy `hives/{id}/history` znikają. Powód: brak konsumenta w kodzie, 1 zapis na wpis. Wpływ: wymaganie „Ograniczony bufor historii” i `persistHistory`.
10. **Paginacja kursorem `startAfter` (2026-12-09).** Pierwsza strona = `onSnapshot` + `limit(pageSize)`, kolejne = `getDocs(startAfter(lastDoc))` z doklejeniem. Powód: rosnący `limit` ponownie pobiera prefiks. Wpływ: `subscribeChildList`, `subscribeNotes`, testy S3/S4.

11. **Zakres zapytań do optymalizacji jest zweryfikowany w kodzie (2026-12-10).** Inwentarz Q1–Q10 w `design.md` i osobne specyfikacje `q1-apiary-list-query` … `q10-queen-rearing-legacy-migration` są źródłem prawdy dla tej zmiany. Obejmuje listę pasieczysk, widoki analityczne, paginację uli/ulików i notatek, liczniki `hasMore`, zapisy kolejności, historię ulików, listenery hodowli matek i migrację legacy. Poza zakresem pozostają zapytania jednostkowe i już ograniczone (`getDoc` po ID, katalog profili publicznych z `limit(100)`), a także jednorazowe skanowanie przy usuwaniu konta. Powód: analiza `frontend/src/index.js` i `firestore.rules` z 2026-12-10; nie wymaga decyzji produktowej.

## Inwentarz zapytań Firestore (stan kodu na 2026-12-09)

Źródło: `frontend/src/index.js`, `firestore.rules`, `firestore.indexes.json`. Numery linii zweryfikowano 2026-12-10; mogą się przesuwać wraz z dalszą implementacją.

### Odczyt i listenery

| # | Port / funkcja | Kolekcja | Zapytanie | Typ | Uwagi |
|---|---|---|---|---|---|
| R1 | `jsLoadApiaries` (`index.js:2448`) | `pasieczyska` | `where(adminId == uid) + orderBy(order)` | `onSnapshot`, bez `limit` | Indeks złożony `adminId ASC, order ASC` wymagany, brak w `firestore.indexes.json` |
| R2 | `jsLoadApiariesDetails` (`index.js:2496`) | `pasieczyska` + `hives` | pełny `getDocs` pasieczysk, potem dzieci każdego pasieczyska | `getDocs`, bez `limit` | Wywoływane przez widoki Todo i Wydajność; pobiera wszystkie dzieci wszystkich pasieczysk |
| R3 | `fetchChildrenForApiary` (`index.js:2409`) | `hives` | `where(apiaryId == id)` | `getDocs`, bez sortowania i `limit` | Ścieżka migracyjna podsumowań, `recomputeApiaryCounters` i R2 |
| R4 | `subscribeChildList` — ule/uliki (`index.js:2596`) | `hives` | `where(apiaryId == id) + orderBy(order) + limit(50 × page)` | `onSnapshot` | Indeks `apiaryId ASC, order ASC` wymagany, brak w konfiguracji; każda kolejna strona ponownie pobiera cały prefiks |
| R5 | `sendChildListHasMore` (`index.js:2587`) | `hives` | `where(apiaryId == id)` — `getCountFromServer` | agregacja | 1 odczyt przy każdym emitcie listy (także po edycji jednego dokumentu) |
| R6 | `subscribeNotes` (`index.js:3226`) | `hives/{id}/notes` | `limit(50 × page)` — **bez `orderBy`** | `onSnapshot` | Brak deterministycznego sortowania → strony mogą dublować/pomijać notatki (narusza scenariusz „Stabilna kolejność paginacji”) |
| R7 | licznik notatek (`index.js:3282`) | `hives/{id}/notes` | `getCountFromServer` | agregacja | 1 odczyt przy każdym emitcie |
| R8 | `jsLoadUliki` / `jsLoadHives` deep link (`index.js:2645`, `2923`) | `hives` | `getDoc(hives/{id})` | `getDoc` | 1 odczyt na deep link |
| R9 | `reloadQueenRearing` (`index.js:1561`) | 6 kolekcji hodowlanych | `where(userId == uid)` | 6 × `onSnapshot`, bez `limit` | Listenery nie są w rejestrze `activeSubscriptions`, więc nie są zwalniane przy zmianie widoku |
| R10 | `migrateLegacyQueenCollection` (`index.js:1536`) | `users/{uid}/{name}` | pełny `getDocs` + `getDoc` na dokument | `getDocs` | Jednorazowa migracja przy pierwszym wejściu w hodowlę |
| R11 | `jsLoadPublicProfile` (`index.js:487`) | `publicProfiles` | `getDoc(slug)` | `getDoc` | 1 odczyt, publiczny |
| R12 | `jsLoadOwnerPublicProfile` (`index.js:502`) | `users` + `publicProfiles` | 2 × `getDoc` | `getDoc` | Opcjonalny zapis, gdy wskaźnik jest nieaktualny |
| R13 | `jsLoadPublicDirectory` (`index.js:532`) | `publicProfiles` | `where(published == true) + orderBy(updatedAt desc) + limit(100)` | `getDocs` | Indeks istnieje — wzorcowy przykład |
| R14 | `jsLoadUserSettings` (`index.js:1319`) | `users` | `getDoc` + ewentualny `setDoc` uzupełniający | `getDoc` | 1 odczyt na logowanie |
| R15 | usunięcie konta (`index.js:1290`) | wszystkie kolekcje | skany po `adminId`/`apiaryId`/`userId` + pełne podkolekcje | `getDocs` | Operacja jednorazowa, ale O(dokumenty) |
| R16 | `measureWriteLatency` (`index.js:309`) | `hives` | `where(adminId == uid) + limit(1)` + `updateDoc` | `getDocs` | Tylko tryb pomiarowy |

### Zapisy

| # | Funkcja | Operacja | Koszt dokumentowy |
|---|---|---|---|
| W1 | `createApiaryChild` | transakcja: `get` pasieczyska, `set` dziecka, `update` liczników | 2 zapisy |
| W2 | `updateApiaryChild` | transakcja: 1–2 `get`, `update` dziecka i liczników | 2 zapisy |
| W3 | `deleteApiaryChild` | transakcja: `get` dziecka i pasieczyska, `delete` + licznik | 2 zapisy |
| W4 | `persistHistory` (`index.js:300`) | `setDoc(hives/{id}/history/{key})` na każdy nowy wpis | 1 zapis/wpis; **podkolekcja nie jest nigdzie czytana** |
| W5 | `persistSummary` (`index.js:2421`) | `updateDoc(pasieczysko)` w ścieżce **odczytu** listy | 1 zapis na pasieczysko bez podsumowania |
| W6 | `jsSaveNote` | `addDoc` | 1 zapis |
| W7 | `jsSaveApiaryOrders` / `jsSaveUlikOrders` | pętla `updateDoc` po wszystkich elementach | N zapisów na jedno przeciągnięcie |
| W8 | `jsSaveHiveOrders` | pętla `updateDoc` | N zapisów |
| W9 | ustawienia użytkownika | `setDoc(..., {merge:true})` | 1 zapis |

### Wnioski z inwentarza (fakty do zweryfikowania w kodzie)

1. **Reguły podwajają koszt list.** `ownsApiary()` (`firestore.rules:5`) wykonuje `get()` po pasieczysku dla **każdego** dokumentu ula/ulika i notatki. Odczyt strony 50 dokumentów kosztuje 50 (dokumenty) + 50 (reguły) + 1 (agregacja) = **101 odczytów**. Denormalizacja `adminId` na dzieciach to największy pojedynczy zysk tej zmiany.
2. **Brak indeksów dla nowych zapytań.** `R1` i `R4` wymagają indeksów złożonych `adminId ASC, order ASC` i `apiaryId ASC, order ASC`; w `firestore.indexes.json` ich nie ma. Emulator indeksów nie wymusza, więc testy przejdą, a produkcja zwróci błąd — pozycje 2.4 i 2.5 muszą wejść razem z zapytaniami.
3. **Paginacja mnoży odczyty.** `limit(50 × page)` przy każdym „Pokaż więcej” tworzy nowe zapytanie i pobiera cały prefiks: 200 ulików = 50 + 100 + 150 + 200 = 500 odczytów dokumentów (plus reguły i agregacje). Kursor `startAfter` daje 4 × 50 = 200.
4. **Agregacja licznika przy każdym emitcie.** `hasMore` przez `getCountFromServer` odświeża się po każdej zmianie dokumentu na liście; liczniki `hiveCount`/`ulikCount` już istnieją i wystarczą do wyliczenia `hasMore` bez dodatkowego odczytu.
5. **Notatki bez sortowania.** `R6` ma `limit` bez `orderBy`, a UI sortuje dopiero w pamięci — to niespójne z wymaganiem deterministycznej paginacji i grozi duplikatami/pominięciami.
6. **Pełna historia jest zapisywana i nigdy nie czytana.** `history` w dokumencie jest ograniczone przez `maxUlikHistoryLimit` (domyślnie 40), a podkolekcja `history` (W4) nie ma żadnego konsumenta. Koszt: 1 zapis na wpis bez korzyści.
7. **Listenery hodowli matek poza rejestrem.** 6 subskrypcji z `R9` żyje od logowania do wylogowania i nie jest zwalniane przez `jsSetActiveView`, co narusza wymaganie „listenery tylko dla widocznego widoku”.
8. **Zapis w ścieżce odczytu.** `persistSummary` (W5) wykonuje `updateDoc` podczas renderowania listy pasieczysk dla dokumentów bez podsumowania. To potrzebne tylko w migracji — powinno zniknąć z odczytu i zostać w skrypcie migracyjnym.
9. **Indeksy w produkcji mogą pochodzić z konsoli.** Skoro aplikacja działa z `R1`, indeks `adminId+order` prawdopodobnie istnieje w projekcie, ale nie w repozytorium. `firebase deploy --only firestore:indexes` może go usunąć — istotne ryzyko wdrożenia.
10. **Zakresy profili a budżet.** Profil towarowy to 100 uli na użytkownika, więc jedna strona 50 + kursor pokrywa listę dwoma stronami; profil hodowlany (200 ulików) jest właściwym testem paginacji.

### Zakres Q1–Q10 a stan kodu (2026-12-10)

Wymaganie „Zakres podzielony na specyfikacje Q1–Q10” w `spec.md` mapuje się na inwentarz w `design.md` następująco. Infrastruktura WIP (rejestr `activeSubscriptions`, liczniki w `frontend/src/firestore/apiaryCounters.mjs`, `listPageSize`, tryb `legacyLoadTestMode`) istnieje, ale żadne z poniższych zapytań nie jest jeszcze przełączone na docelowy wariant.

| Q | Inwentarz | Stan kodu | Test docelowy |
|---|---|---|---|
| Q1 | R1 + W5 | `onSnapshot` bez `limit`; gałąź `fetchChildrenForApiary` + `persistSummary` nadal w odczycie | S1, S2 |
| Q2 | R2 + R3 | pełny `getDocs` dzieci dla Todo/Wydajności i recompute | S7 |
| Q3 | R4 | `limit(pageSize × page)` zamiast kursora | S3 |
| Q4 | R5 | `getCountFromServer` przy każdym emitcie | S2, S6 |
| Q5 | R6 | `limit` bez `orderBy` i bez kursora | S4 |
| Q6 | R7 | `getCountFromServer` przy każdym emitcie | S4 |
| Q7 | W7 + W8 | pętla `updateDoc` po całej liście | S5 |
| Q8 | W4 | `persistHistory` nadal zapisuje podkolekcję `history` | test braku zapisów historii |
| Q9 | R9 | 6 listenerów poza `activeSubscriptions`; brak zwalniania przy zmianie widoku | S8, S9, S10 |
| Q10 | R10 | pełna migracja legacy w `reloadQueenRearing` | test skryptu `--dry-run` |

Zapytania poza zakresem: R11–R14 (profile publiczne, ustawienia użytkownika), R8 (deep link `getDoc`), R15 (usuwanie konta — operacja jednorazowa) i R16 (tryb pomiarowy). Nie wymagają zmian w tej zmianie.

## Plan testów obciążeniowych

### Profile i dane

- **P1 hodowlany:** 10 użytkowników × (1 trutowisko, 200 ulików Mini Plus, 3 serie hodowli matek) = 2 000 ulików, 30 serii. Notatki: 0–5 na ulik, historia: 0–40 wpisów w dokumencie.
- **P2 towarowy:** 30 użytkowników × (1 pasieczysko towarowe, 100 uli) = 3 000 uli. Notatki: 20–120 na ul.
- **Seed:** `BEELOG_LOAD_SEED=20260101`, identyfikatory deterministyczne (`u-01/apiary-01/ulik-001`), zapis przez `writeBatch` (400 dokumentów/partia). Konta zakładać przez import do emulatora Auth z ustalonym `localId`, aby `adminId` było powtarzalne; w razie braku endpointu — `createUserWithEmailAndPassword` i identyfikatory dokumentów bez `uid`.
- **Idempotencja:** każdy dokument `setDoc`/`PUT` pod stałym ID; `--reset` usuwa wyłącznie prefiksy testowe (`u-*`, `load-*`).
- **Ochrona:** skrypt kończy się błędem, gdy brak `FIRESTORE_EMULATOR_HOST` lub `projectId` nie zaczyna się od `demo-`.

### Scenariusze pomiarowe

| ID | Scenariusz | Metryki | Budżet docelowy (po optymalizacji) |
|---|---|---|---|
| S1 | Logowanie + lista pasieczysk | FCP, czas listy, odczyty/zapisy | 1 odczyt/pasieczysko, 0 zapisów |
| S2 | Wejście w pasieczysko (pierwsza strona 50) | czas renderu, odczyty | 50 odczytów, 0 agregacji |
| S3 | Cztery strony po 50 (200 ulików) | odczyty narastająco | 50 na stronę |
| S4 | Otwarcie ula ze 120 notatkami + 3 strony | odczyty, brak duplikatów ID między stronami | 50 na stronę, sortowanie `timestamp desc` |
| S5 | Przeciągnięcie elementu na liście 200 pozycji | zapisy | 1–2 zapisy (tylko zmienione pozycje) |
| S6 | Dodanie/edycja/usunięcie ula | opóźnienie zapisu, spójność `hiveCount` | 2 zapisy, licznik zgodny |
| S7 | Wejście w Todo i Wydajność | odczyty | udokumentowany wyjątek albo agregacje |
| S8 | Wejście w hodowlę matek (3 serie, 6 listenerów) | odczyty, liczba aktywnych subskrypcji | 0 dodatkowych przy powtórnym wejściu |
| S9 | 20 przejść między widokami | `activeSubscriptions.size` | ≤ liczba kluczy aktywnego widoku, brak wzrostu |
| S10 | Wylogowanie i ponowne logowanie | liczba listenerów po wylogowaniu | 0 |

Każdy scenariusz uruchamiany dwukrotnie: `BEELOG_LOAD_TEST_LEGACY=1` (zachowanie historyczne: bez `limit`, z pełnym pobieraniem dzieci) i po optymalizacji, na tym samym seedzie.

### Stanowisko pomiarowe (do zapisania w raporcie)

- Chromium headless 1280×800, `Emulation.setCPUThrottlingRate = 4`, profil sieci 4G (1,6 Mb/s down, 750 kb/s up, 150 ms RTT).
- **Ograniczenie:** emulator Firestore działa na localhost, więc throttling nie opóźnia ruchu do bazy. Wyniki są porównawcze w tym samym środowisku, nie absolutne.
- FCP z `performance.getEntriesByName('first-contentful-paint')`; czas listy z `beginListLoad`/`finishListLoad` (już instrumentowane); odczyty z `window.__beelogLoadTestMetrics`; liczby walidowane asercjami profili (2 000 ulików / 30 serii / 3 000 uli).
- **Korekta reguł:** instrumentacja JS nie widzi `get()` z reguł. W raporcie liczyć `odczyty = trackReads + get() z reguł` i opisać metodę; po denormalizacji korekta = 0.

### Uruchomienie

```
make load_test PROFILE=mating|commercial LEGACY=0|1 SEED=20260101
```

Cel uruchamia `firebase emulators:exec --project demo-beelog --only auth,firestore` z `VITE_USE_EMULATOR=true`, seed, potem Playwright na osobnym configu (`playwright.loadtest.config.js`), zapisuje `measurements/load-{profil}-{baseline|optimized}.json` + tabelę Markdown. Nie należy do `all_test`.

### Progi i ich rozliczanie

- FCP < 2,5 s, render listy < 2 s — bez zmian.
- Próg odczytów dotyczy **narzutu poza dokumentami strony** i wynosi < 10 na wejście w listę (decyzja 8). Strona 50 dokumentów to oczekiwane 50 odczytów; narzut to agregacje `hasMore`, `get()` w regułach i odczyty liczników. Raport pokazuje obie liczby osobno.
- Brak pełnego skanowania: asercja, że żaden odczyt listy nie przekracza `pageSize` dokumentów i że `R2`/`R3` nie są wywoływane przy wejściu w listę.

## Plan optymalizacji zapytań

Kolejność według stosunku zysku do ryzyka; każdy punkt ma test weryfikujący.

1. **O1 — reguły bez `get()` na listach.** Na `hives` czytać `resource.data.adminId == request.auth.uid`, a `get()` po pasieczysku zostawić tylko przy tworzeniu (walidacja `apiaryId`/`adminId`). To redukuje koszt strony z 101 do 51 odczytów i skraca czas reguł. Wymaga backfillu `adminId` na istniejących dokumentach i testów `make rules_test` dla dokumentów bez pola (fallback `get()` tylko dla starych). Oczekiwany zysk: **~50% odczytów listy**.
2. **O2 — kursor zamiast rosnącego `limit`.** Pierwsza strona przez `onSnapshot` + `limit(50)`; kolejne przez `getDocs(startAfter(lastDoc))` z doklejeniem do modelu. Oczekiwany zysk: 200 ulików z 500 do 200 odczytów, brak kwadratowego wzrostu. Test S3 i asercja braku duplikatów ani pominięć między stronami.
3. **O3 — `hasMore` z liczników.** Zastąpić `getCountFromServer` (R5, R7) porównaniem `ładowane < hiveCount/ulikCount` z podsumowania pasieczyska; notatki — `snapshot.size == limit`. Oszczędność: 1 odczyt i 1 RTT na każdy emit listy.
4. **O4 — deterministyczne notatki.** `orderBy('timestamp', 'desc')` + `limit(50)`; indeks jednopolowy tworzy Firestore automatycznie. To naprawia wymaganie stabilnej paginacji (R6).
5. **O5 — lista pasieczysk bez dzieci.** `persistSummary` przenieść do skryptu migracyjnego; w `jsLoadApiaries` usunąć gałąź `R3` (zostawić sam odczyt podsumowań). Dodać `limit` (np. 100) na liście pasieczysk.
6. **O6 — indeksy w repozytorium.** Dodać `hives(apiaryId ASC, order ASC)`, `pasieczyska(adminId ASC, order ASC)` i ewentualnie `hives(adminId ASC, order ASC)` dla pomiaru zapisu; zostawić istniejące. Przed wdrożeniem potwierdzić indeksy w konsoli, żeby `deploy --only firestore:indexes` ich nie usunął.
7. **O7 — listenery hodowli w rejestrze.** Wpiąć 6 subskrypcji `R9` w `activeSubscriptions` z kluczami `queen:<kolekcja>` i zwalniać je przez `jsSetActiveView` przy zmianie widoku (S8, S9).
8. **O8 — widoki analityczne.** `jsLoadApiariesDetails` (R2) pobiera wszystkie dzieci. Dla Wydajności wystarczą agregacje (`count`/`sum`) albo strona na widok; dla Todo — dzieci tylko pasieczysk widocznych w okresie. Jeśli zostaje pełne pobranie, wpisać jawny wyjątek od progu w raporcie (S7).
9. **O9 — kolejność bez przepisywania całej listy.** Zapisywać tylko elementy, których `order` rzeczywiście się zmienił (przy przeciągnięciu to zwykle 1–3 dokumenty, nie 200). Opcjonalnie klucze porządkowe alfabetyczne (LexoRank) = 1 zapis na przeciągnięcie, ale wymaga migracji `order: Int -> String` i zmian dekoderów — proponowane jako osobna decyzja.
10. **O10 — historia w dokumencie.** Bufor w dokumencie (limit `maxUlikHistoryLimit`) jest jedynym konsumentem; podkolekcja W4 nie ma odbiorcy. Decyzja 9: zapisy do podkolekcji znikają, bufor w dokumencie zostaje.
11. **O11 — spójność liczników.** Dodać test E2E: 50 × create/delete/move → licznik == `getCountFromServer`; `recompute` naprawia celowo zepsuty licznik; reguła nie może modyfikować `hiveCount` zapisem z pominięciem transakcji (walidacja `summaryVersion`).

### Oczekiwane rezultaty (profil P1, 200 ulików)

| Miara | Baseline (legacy + reguły z `get()`) | Obecny WIP | Po optymalizacji |
|---|---|---|---|
| Wejście w listę (50) | 401 odczytów | 101 | 50 |
| Doładowanie 4 stron | 401 | 1 000 | 200 |
| Notatki, 3 strony po 50 | 361 | 303 | 150 |
| Odczyty listy pasieczysk | 1 + dzieci legacy | 1 | 1 |
| Reorder 200 pozycji | 200 zapisów | 200 | 1–3 |
| Aktywne listenery po 20 nawigacjach | 7+ | 7+ | 1 |

## Rozstrzygnięte pytania grill me (2026-12-09)

- **P1 — definicja progu odczytów → narzut < 10 (A).** Strona 50 dokumentów to 50 oczekiwanych odczytów; progiem jest narzut poza stroną. Zapisane jako decyzja 8 i zaktualizowane w `spec.md`.
- **P2 — historia ulików → usunąć zapisy do podkolekcji (A).** Bufor w dokumencie zostaje jedynym źródłem. Zapisane jako decyzja 9; wymaga usunięcia `persistHistory` i korekty spec (zrobione).
- **P3 — paginacja → kursor `startAfter` (A).** Rosnący `limit` odrzucony. Zapisane jako decyzja 10 i scenariusze w `spec.md`.

Otwarte pytania blokujące: brak.

## Weryfikacja grill me (2026-12-10)

- **Zakres:** ponowna analiza `frontend/src/index.js`, `firestore.rules` i `firestore.indexes.json` pod kątem zapytań wymagających optymalizacji.
- **Klasyfikacja:** ustalenia są AI-resolvable (fakty z kodu), nie wprowadzają nowej decyzji produktowej. Zapisane jako osobne specyfikacje Q1–Q10 i inwentarz w tym pliku.
- **Pokryte obszary:** model danych i Firestore (Q1–Q10), wydajność i koszt odczytów/zapisów (Q1–Q8), uprawnienia (brak zmian w regułach poza zakresem Q5), offline/PWA (bez zmian), testy (mapowanie Q → scenariusze S1–S10).
- **Wyjątki:** zapytania jednostkowe (`getDoc`), katalog profili publicznych z `limit(100)` i jednorazowe skanowanie przy usuwaniu konta pozostają poza zakresem.
- **Otwarte pytania blokujące:** brak.

## Uwagi implementacyjne

- **Baseline:** uruchomić obecną aplikację na wygenerowanych danych i zapisać metryki przed zmianami. Nie optymalizować bez liczb. Raport umieścić w katalogu zmiany (np. `measurements/baseline.md`) lub `docs/performance/`.
- **Zapytania list:** `query(collection(db, 'hives'), where('apiaryId', '==', id), orderBy('order'), limit(pageSize))`; kolejna strona przez `startAfter(lastDoc)`. Dla pasieczysk: `where('adminId', '==', uid)` + ewentualnie `orderBy('order')`.
- **Liczniki:** transakcja `runTransaction` obejmująca `set`/`delete` dokumentu dziecka i `update` licznika na pasieczysku. Przy błędzie transakcji licznik nie może się rozjechać. Recompute: policzyć dokumenty zapytaniem z `limit`/agregacją lub paginacją i zapisać wynik.
- **Reguły:** wzorzec `request.resource.data.adminId == request.auth.uid && request.resource.data.apiaryId == apiaryId` przy tworzeniu; przy aktualizacji zablokować zmianę `apiaryId`/`adminId`. Uwaga: reguły nie mogą „policzyć” licznika — to robi klient w transakcji.
- **Indeksy:** po dodaniu indeksów uruchomić `firebase deploy --only firestore:indexes` na docelowym projekcie; emulator nie wymaga wdrożenia, ale testy powinny sprawdzać konfigurację.
- **Listenery:** centralny rejestr subskrypcji w JS (mapa `queryKey -> unsubscribe`), czyszczenie przy `authStateChanged` na wylogowaniu i przy zmianie widoku. Unikać wielokrotnego `onSnapshot` w funkcjach renderujących.
- **Dekodery:** używać `Decode.oneOf` lub `Decode.map` z wartościami domyślnymi; nie failować całej listy przy jednym brakującym polu. Dodać testy starych dokumentów.
- **Generator:** użyć `seedrandom` lub własnego LCG, aby wyniki były powtarzalne bez dodatkowej zależności. Idempotencja przez deterministyczne identyfikatory (np. `u-01-apiary-01-hive-001`). Sprawdzać `FIRESTORE_EMULATOR_HOST` i `GCLOUD_PROJECT`/`projectId`; przerwać, jeśli nie wskazuje emulatora.
- **Profile:** dokładnie 10 użytkowników × 200 ulików + 3 serie oraz 30 × 100 uli. Nie „około” — testy powinny asertować liczby.
- **Metryki:** FCP z Performance API (`performance.getEntriesByName('first-contentful-paint')`), czas renderowania listy mierzyć wokół akcji/portu, liczbę odczytów z logów emulatora lub instrumentacji `getDocs`/`onSnapshot`. Udokumentować metodę.
- **Make:** `load_test` powinien uruchomić `firebase emulators:exec` z seedem i skryptem pomiarowym; nie dodawać go do `test_all`, aby nie wydłużać zwykłego zestawu.
- **Ryzyka:** denormalizacja może się rozjechać przy ręcznych zmianach w konsoli; dodać recompute i testy spójności. Emulator nie mierzy realnej latencji sieci — traktować wyniki jako porównawcze, nie absolutne.
- **Testy:** `make elm_test` (dekodery), `make rules_test` (reguły), `make e2e_test` (seed), `make load_test` (wydajność). Nie uruchamiać runnerów bezpośrednio.
