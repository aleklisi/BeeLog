# Design: Spójność danych między widokami

## Context
Zobacz `proposal.md` — Why. Aplikacja to PWA w Elm MVU z Cloud Firestore. Widoki czytają dane z `Model` (`apiaries`, `hives`, `uliki`, `notes`, `notesByHive`), a zapisy przechodzą przez porty `jsUpdateHive`, `jsUpdateUlik`, `jsSaveNote`, `jsDeleteNote`, `jsMoveUlik`, operacje kolejności i tworzenia/usuwania. Część mutacji aktualizuje tylko bieżący wycinek modelu (np. `UpdateUlikField` zmienia `model.uliki`, ale nie `model.apiaries`), a widoki szczegółów nie subskrybują rekordu, którego dotyczą. Listener listy jest zwalniany przy wyjściu z widoku, więc powrót może renderować cache zanim przyjdzie nowy snapshot. `apiaries` jest aktualizowane przez `onSnapshot`, ale model może pokazywać stare liczniki do czasu snapshotu. Widok Performance liczy metryki z modelu i cache'uje je po fingerprintcie, więc wymaga poprawnego przeliczania po zmianie danych, ale bez nowych odczytów.

Istniejąca zmiana `database-schema-optimization-and-load-testing` ustala, że listenery `onSnapshot` działają tylko dla aktywnego widoku, nie ma duplikatów subskrypcji, a listy są paginowane. Nowa zdolność musi to zachować.

## Goals / Non-Goals

**Goals:**
- Jeden kanoniczny model danych pasiek i jedna ścieżka aktualizacji dla wszystkich mutacji.
- Natychmiastowa, spójna aktualizacja list, szczegółów, kart pasiek, To-Do i Performance.
- Reakcja na snapshoty Firestore w otwartym widoku i świeże dane przy wejściu w widok.
- Wycofanie nieudanego zapisu bez trwałego rozjazdu widoków.
- Zachowanie limitu listenerów i braku nowych odczytów w Performance.
- Testy jednostkowe Elm oraz E2E dla przejść bez przeładowania strony.

**Non-Goals:**
- Zmiana schematu Firestore, reguł bezpieczeństwa, indeksów i Cloud Functions.
- Globalne listenery wszystkich kolekcji i synchronizacja w tle nieotwartych widoków.
- Moduły hodowli matek, ustawień użytkownika i profili publicznych.
- Przepisanie widoków na inny framework lub rezygnacja z Elm MVU.
- Automatyczne rozwiązywanie konfliktów wielu jednoczesnych edycji tego samego pola (poza ostatnim snapshotem).

## Decisions

1. **`apiaries` jako kanoniczny cache danych pasiek.** Każdy `Apiary` przechowuje swoje `hives` i `uliki`; `model.hives`, `model.uliki` i `model.notes` są projekcjami bieżącego widoku. Mutacja aktualizuje najpierw kanoniczny wpis w `apiaries`, a potem projekcję. Dzięki temu powrót do listy nie zależy od tego, czy listener zdążył odpowiedzieć. Alternatywa — osobne `hivesByApiary`/`ulikiByApiary` — została odrzucona, bo duplikowałaby dane już trzymane w `Apiary`.

2. **Wspólna funkcja propagacji.** Wprowadzamy czyste funkcje (np. w `Types/Helpers.elm` lub nowym module `Types/DataSync.elm`):
   - `upsertHiveInApiary`, `upsertUlikInApiary`, `removeHiveFromApiary`, `removeUlikFromApiary`;
   - `applyUlikDelta` / `applyHiveDelta` aktualizujące `hiveCount`, `ulikCount`, `ulikStateCounts`, `frameTypeCounts` na podstawie różnicy przed/po;
   - `syncProjectionForView` ustawiające `model.hives`/`model.uliki` z właściwego pasieczyska;
   - `refreshDerivedViews` wywołujące `refreshTodo` i unieważniające cache pochodne.
   Każda mutacja i każdy port `*Decoded` przechodzi przez tę samą ścieżkę. Alternatywa — doraźne `List.map` w każdym handlerze — została odrzucona jako źródło obecnych rozjazdów.

3. **Liczniki: delta lokalna, snapshot jako prawda.** Przy zmianie istniejącego elementu Elm odejmuje starą wartość od liczników pasieczyska i dodaje nową (stan ulika, typ ramki), a przy create/delete/move odpowiednio zwiększa/zmniejsza `hiveCount`/`ulikCount` i przenosi wpisy między pasieczyskami. Snapshot `pasieczyska` z Firestore nadpisuje liczniki wartościami serwerowymi. Nie przeliczamy liczników z długości aktualnie wczytanej strony, bo listy są paginowane i strona nie reprezentuje całego pasieczyska. Logika delt w Elm musi przejść te same przypadki testowe co `frontend/src/firestore/apiaryCounters.mjs`.

4. **Nawigacja bez starej projekcji.** Przy wejściu w `HiveListView`/`UlikListView`:
   - jeśli pasieczysko ma już dane w `apiaries`, ustawiamy projekcję z cache i uruchamiamy listener w tle;
   - jeśli dane nie są potwierdzone, czyścimy projekcję i pokazujemy stan ładowania, zamiast listy z poprzedniego pasieczyska;
   - przy powrocie z karty szczegółów projekcja jest już zaktualizowana przez mutację.
   Zapobiega to pokazywaniu uli z poprzednio otwartego pasieczyska, co jest dziś możliwe, bo `applyNavigation` nie czyści `model.hives` przy zmianie `apiaryId`.

5. **Szczegóły jako projekcja tego samego rekordu.** `HiveDetailView`/`UlikDetailView` renderują rekord z `model.hives`/`model.uliki`, ale przy wejściu szukają go także w `apiaries`. Jeśli rekord nie jest dostępny, widok pokazuje ładowanie; jeśli jest, pokazuje go natychmiast i uruchamia listener notatek (i rekordu, jeśli potrzebny). Dzięki temu deep link po zmianie danych nie pokazuje starej kopii.

6. **Optimistic update i rollback przez identyfikator zapisu.** Porty zapisów otrzymują `requestId` (generowany w Elm). Elm zapisuje w `Model` wpis `pendingWrites` z poprzednim i nowym stanem encji oraz informacją o pasieczysku źródłowym/docelowym. JS po sukcesie wysyła `writeSucceeded requestId`, a po błędzie `writeFailed { requestId, message }`. Elm:
   - przy sukcesie usuwa wpis i zostawia stan (snapshot może go potwierdzić),
   - przy błędzie przywraca poprzedni stan encji, cofa delty liczników i przelicza widoki pochodne,
   - jeśli poprzedni stan jest niedostępny (np. błąd przed odczytem transakcji), czyści projekcję i wymusza resync aktywnego widoku.
   Alternatywa — rollback po samym komunikacie błędu — została odrzucona, bo nie identyfikuje encji i psułby równoległe zmiany.

7. **Listenery i koszt.** Wykorzystujemy istniejący rejestr `activeSubscriptions` i klucze `apiaries`, `hives:<apiaryId>`, `uliki:<apiaryId>`, `notes:<hiveId>`. Nie dodajemy listenera globalnego. `setActiveViewKeys` zwalnia to, czego widok nie potrzebuje. Snapshot listy jest autorytatywny dla swojego zakresu; optymistyczne wpisy są zastępowane lub usuwane po potwierdzeniu. Performance pozostaje liczony wyłącznie z modelu i fingerprintu, więc zmiana danych unieważnia cache bez odczytu Firestore.

8. **Parytet E2E.** Funkcje zapisu w trybie `window.__E2E__` aktualizują `state.apiaries`, `state.hives`, `state.uliki` i `state.notes`, a następnie wysyłają wszystkie porty potrzebne do propagacji: `apiariesReceived` oraz właściwy `hivesReceived`/`ulikiReceived`/`notesReceived`. Dzięki temu test powrotu do pasieczyska sprawdza realną ścieżkę modelu, a nie przypadkowy cache. Testy E2E nie mogą opierać się na `page.reload()` jako sposobie synchronizacji.

9. **Testy.** Logika czysta (delty, upsert/remove, projekcje, rollback) w `frontend/tests/` przez `make elm_test`; przejścia użytkownika w `e2e/cross-view-data-sync.spec.js` przez `make e2e_test`; walidacja specyfikacji przez `make test_openspec`. Scenariusze E2E: zmiana stanu ulika → powrót do trutowiska; edycja ula → powrót do listy; dodanie notatki → To-Do/lista; usunięcie/przeniesienie; błąd zapisu (symulowany portem); brak przeładowania strony (licznik `load`).

## Risks / Trade-offs

- **Duplikacja logiki liczników Elm/JS** → Te same przypadki testowe w `frontend/tests/` i testach `apiaryCounters.mjs`; snapshot serwerowy jest nadrzędny, więc rozbieżność jest krótkotrwała i korygowana.
- **Wyścig optimistic update ze snapshotem** → `requestId` i pending writes; snapshot zastępuje stan tylko dla swojego zakresu, a rollback dotyczy wyłącznie konkretnego zapisu.
- **Paginacja i niepełne listy** → Nie przeliczamy liczników z długości strony; używamy delt i liczników serwerowych. Nowy element poza pierwszą stroną jest widoczny przez licznik, a nie przez dopisanie do niepełnej listy.
- **Brak danych potwierdzonych przy wejściu** → Stan ładowania zamiast starej listy; może wydłużyć pierwszy render nowego pasieczyska, ale eliminuje mylące dane.
- **Koszt listenerów** → Jedna subskrypcja na zapytanie, zwalnianie przy wyjściu; brak globalnych listenerów. Ryzyko regresji względem optymalizacji Firestore ograniczone testem duplikatów.
- **Offline/PWA** → Zapis optymistyczny działa lokalnie; po odzyskaniu połączenia snapshot potwierdza lub rollback koryguje stan. Bez zmian w kolejkowaniu Firestore.
- **Testy E2E tylko na mocku** → Testy jednostkowe pokrywają delty i rollback; istniejące `make rules_test` pozostaje bez zmian, bo schemat się nie zmienia.

## Migration Plan
Bez migracji danych. Wdrożenie jest stopniowe: najpierw funkcje propagacji i adaptery portów, potem podłączenie widoków, na końcu testy E2E. Rollback = wycofanie kodu; model i Firestore pozostają kompatybilne, bo nie zmieniają się schemat ani reguły.
