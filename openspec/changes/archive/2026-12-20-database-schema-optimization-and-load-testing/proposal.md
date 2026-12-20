# Proposal

## Why
Wraz ze wzrostem liczby pasieczysk, uli towarowych, ulików weselnych oraz serii hodowli matek schemat Cloud Firestore i sposób pobierania danych w BeeLog muszą zapewniać krótki czas ładowania widoków oraz niskie zużycie odczytów i zapisów. Obecny model wczytuje wszystkie ule pasieczyska przy każdym odświeżeniu listy i używa `get()` w regułach, co nie skaluje się do setek uli i tysięcy dokumentów. Potrzebny jest też powtarzalny zestaw testów wydajnościowych na realistycznych wolumenach.

## What Changes
- Podział zmiany na dwie fazy: **(1) pomiar bazowy** obecnego zachowania, **(2) optymalizacja** schematu i warstwy zapytań.
- Zachowanie wielokorzeniowego schematu (osobne kolekcje najwyższego poziomu), ale rozdzielenie danych podsumowania od szczegółów i historii.
- Denormalizacja pól właściciela/dostępu na dokumenty dzieci, aby ograniczyć `get()` w regułach.
- Paginacja lub wirtualizacja list powyżej 100 elementów; brak pobierania wszystkich uli/notatek naraz.
- Ograniczenie liczby i czasu życia listenerów czasu rzeczywistego.
- Dodanie indeksów złożonych i collection group.
- Transakcyjne liczniki `hiveCount`/`ulikCount` z możliwością przeliczenia.
- Zachowanie kompatybilności dekoderów i skrypt migracyjny, jeśli schemat ulegnie zmianie.
- Deterministyczny generator danych i scenariusze obciążeniowe dla dwóch profili: 10 użytkowników × 200 ulików Mini Plus + 3 serie oraz 30 użytkowników × 100 uli towarowych.
- Cel `make load_test` oraz dokumentacja pomiarów i progów.
- Zachowanie spójności z architekturą BeeLog (Elm MVU, Vite, Cloud Firestore, `dark:`, testy `make test_openspec`, `make elm_test`, `make e2e_test`, `make rules_test`).

## Decisions
1. **Dwie fazy.** Faza 1 mierzy stan obecny (czasy, liczbę odczytów/zapisów, rozmiary dokumentów) i zapisuje wyniki jako baseline. Faza 2 wprowadza optymalizacje i porównuje wyniki z baseline. Nie optymalizujemy „na wyczucie” bez pomiaru.
2. **Schemat pozostaje wielokorzeniowy.** Nie przenosimy wszystkiego do podkolekcji pasieczyska; utrzymujemy kolekcje `pasieczyska`, `hives` oraz kolekcje hodowli matek, aby nie przepisywać całej aplikacji. Zmieniamy zawartość dokumentów i sposób zapytań.
3. **Rozdział podsumowania i szczegółów.** Dokument pasieczyska przechowuje pola podsumowania: `name`, `apiaryType`, `adminId`, `order`, `hiveCount`, `ulikCount`, `updatedAt`. Dokumenty uli/ulików przechowują pola potrzebne do listy (nazwa, typ, stan, kolejność, podstawowe parametry). Notatki pozostają w podkolekcji, a historia ulików ma bufor ostatnich 20–40 wpisów oraz pełną historię w podkolekcji; dokładną wielkość bufora wybieramy po baseline na podstawie rozmiaru dokumentu i wzorca odczytów.
4. **Denormalizacja dostępu.** Na dokumentach dzieci zapisujemy `adminId`/`ownerUid` oraz `apiaryId`, aby reguły mogły sprawdzać dostęp bez `get()` po dokumencie pasieczyska. Pola są walidowane przy zapisie (muszą być zgodne z pasieczyskiem) i aktualizowane, jeśli właściciel się zmieni. Reguły nadal weryfikują spójność, ale unikają kosztownych odczytów tam, gdzie to możliwe.
5. **Paginacja i wirtualizacja.** Listy powyżej 100 elementów korzystają z `limit` + `startAfter` (kursor) lub wirtualizacji renderowania. Nie pobieramy wszystkich uli ani notatek jednego pasieczyska przy wejściu w widok. Domyślny rozmiar strony to 50–100 elementów, konfigurowalny.
6. **Listenery czasu rzeczywistego.** `onSnapshot` jest aktywny tylko dla aktualnie widocznego widoku i tylko dla potrzebnego zakresu danych. Przy zmianie widoku, wylogowaniu i usunięciu konta listenery są odsubskrybowane. Aplikacja nie tworzy zduplikowanych listenerów dla tego samego zapytania.
7. **Indeksy.** Dodajemy indeksy złożone: `apiaryId ASC + order ASC` dla uli, `userId ASC + status ASC` dla kolekcji hodowlanych (pole właściciela w tych kolekcjach to obecnie `userId`; równoważne `ownerUid` w nowszych modelach) oraz collection group `email ASC` dla współpracowników (zgodnie ze zmianą udostępniania). Indeksy są wersjonowane w `firestore.indexes.json`.
8. **Liczniki.** `hiveCount` i `ulikCount` są aktualizowane transakcyjnie przy tworzeniu/usuwaniu elementów. Przewidujemy funkcję przeliczenia (recompute) naprawiającą rozbieżności oraz okresową weryfikację w testach. Liczniki służą do szybkiego renderowania listy pasieczysk bez pobierania dzieci.
9. **Kompatybilność.** Dekodery Elm pozostają wstecznie kompatybilne: brakujące pola otrzymują bezpieczne wartości domyślne, a stare dokumenty nadal się renderują. Jeśli schemat wymaga migracji, dostarczamy skrypt migracyjny z trybem `--dry-run`; w tej zmianie nie uruchamiamy go na produkcji.
10. **Generator danych.** `scripts/load-test/` zawiera deterministyczny generator (stały seed, idempotentne zasiewanie) działający wyłącznie na emulatorze Firebase. Generator odmawia pracy, jeśli wykryje projekt produkcyjny.
11. **Profile obciążeniowe.** Dokładnie dwa profile: (a) 10 użytkowników × 200 ulików Mini Plus + 3 serie hodowli matek na użytkownika (2 000 ulików, 30 serii), (b) 30 użytkowników × 100 uli towarowych (3 000 uli). Dane zawierają realistyczne notatki, historię i pola podsumowania.
12. **Metryki i progi.** Mierzymy First Contentful Paint (FCP), czas renderowania listy, czas przełączania widoków, opóźnienie zapisu oraz liczbę odczytów/zapisów Firestore raportowaną przez emulator. Progi porównawcze: FCP < 2,5 s, render listy < 2 s, mniej niż 50 odczytów na jedno wejście w listę, brak pełnego skanowania kolekcji. Środowiskiem jest Chromium z 4× CPU slowdown i ograniczeniem 4G; parametry zapisujemy w raporcie. Przekroczenie progu jest błędem testu lub wymaga udokumentowanego wyjątku.
13. **Brak migracji produkcji.** Zmiana nie modyfikuje danych produkcyjnych. Wdrożenie optymalizacji wymaga osobnego planu i zgody; skrypt migracyjny jest tylko artefaktem.
14. **Ryzyka.** Głównym ryzykiem jest niespójność danych denormalizowanych oraz różnica między emulatorem a produkcją (wydajność, indeksy, limity). Mitygacja: walidacja przy zapisie, testy spójności i porównania wyłącznie w tym samym emulatorowym środowisku; staging i pomiary produkcyjne pozostają poza zakresem.
15. **Testy.** Testy jednostkowe dekoderów i logiki liczników, testy reguł dla nowych pól dostępu oraz testy E2E na danych z generatora.
16. **Budżet odczytów liczy narzut, nie stronę.** Próg odnosi się do odczytów spoza dokumentów strony (agregacje, `get()` w regułach, liczniki) i wynosi < 10 na wejście w listę listPage. Strona 50 dokumentów to 50 oczekiwanych odczytów, więc próg „< 50 łącznie” byłby nieosiągalny po usunięciu `get()` z reguł. Źródło: inwentarz zapytań i analiza kosztu reguł w `notes_and_questions.md`.
17. **Pełna historia ulików nie jest zapisywana w podkolekcji.** Historia zostaje wyłącznie jako ograniczony bufor w dokumencie (limit `maxUlikHistoryLimit`, domyślnie 40). Podkolekcja `hives/{id}/history` nie ma konsumenta w kodzie, a jej zapisy kosztują 1 zapis na wpis. Zmiana usuwa te zapisy i koryguje wymaganie w spec.
18. **Paginacja kursorem `startAfter`.** Pierwsza strona jest listenerem `onSnapshot` z `limit(pageSize)`, kolejne strony są pobierane jednorazowym `getDocs(startAfter(lastDoc))` i doklejane do modelu. Rosnący `limit(50 × page)` jest odrzucony, bo ponownie pobiera cały prefiks (200 ulików = 500 odczytów).
19. **Zakres zapytań jest zweryfikowany i podzielony na Q1–Q10.** Optymalizujemy wyłącznie zapytania z inwentarza w `design.md`, opisane w osobnych specyfikacjach `q1-apiary-list-query` … `q10-queen-rearing-legacy-migration`: listę pasieczysk (Q1), widoki analityczne (Q2), paginację uli/ulików i notatek (Q3, Q5), liczniki `hasMore` (Q4, Q6), zapisy kolejności (Q7), historię ulików (Q8), listenery hodowli matek (Q9) i migrację legacy (Q10). Zapytania jednostkowe i już ograniczone (`getDoc` po ID, katalog profili publicznych z `limit(100)`) oraz jednorazowe skanowanie przy usuwaniu konta pozostają poza zakresem. Źródło: analiza `frontend/src/index.js` i `firestore.rules` z 2026-12-10; brak nowych decyzji produktowych.

## Capabilities

### New Capabilities

- `database-schema-optimization`: cross-cutting Firestore schema, counters, indexes, baseline and load-testing requirements.
- `database-schema-optimization/q1-apiary-list-query`: apiary list without child reads or read-path writes.
- `database-schema-optimization/q2-analysis-views-query`: bounded reads for Todo and Performance views.
- `database-schema-optimization/q3-hive-list-pagination`: cursor pagination for hive and ulik lists.
- `database-schema-optimization/q4-hive-list-has-more`: `hasMore` from counters or page size.
- `database-schema-optimization/q5-notes-pagination`: deterministic cursor pagination for notes.
- `database-schema-optimization/q6-notes-has-more`: notes `hasMore` from page size.
- `database-schema-optimization/q7-order-persistence`: writes only for changed order positions.
- `database-schema-optimization/q8-ulik-history-storage`: history only in the bounded document buffer.
- `database-schema-optimization/q9-queen-rearing-listeners`: queen-rearing listeners registered and released per view.
- `database-schema-optimization/q10-queen-rearing-legacy-migration`: legacy migration outside the view path.

### Modified Capabilities

None.

## Impact
- Affected specs: `database-schema-optimization` (cross-cutting) and `database-schema-optimization/q1-…` … `q10-…` (one capability per query).
- Affected code: `frontend/src/index.js` (zapytania, paginacja, listenery, liczniki), `frontend/src/Main.elm` i `frontend/src/Types/` (dekodery, model podsumowań), `src/firebase.js`, `firestore.rules`, `firestore.indexes.json`, `scripts/load-test/`, `scripts/firestore-rules-test.mjs`, `Makefile`, dokumentacja schematu i wydajności, testy `make test_openspec`, `make elm_test`, `make e2e_test`, `make rules_test`, `make load_test`.
- Poza zakresem: migracja danych produkcyjnych, zmiana dostawcy bazy, Cloud Functions, cache poza Firestore, przepisanie całej architektury na model zagnieżdżony.

## Pytania i odpowiedzi

1. Historię ulików przechowujemy jako ograniczony bufor ostatnich 20–40 wpisów oraz pełną historię w podkolekcji; dokładną wielkość bufora wybieramy po baseline na podstawie rozmiaru dokumentu i wzorca odczytów. **Zaktualizowane decyzją 17:** pełna historia w podkolekcji nie jest zapisywana, zostaje wyłącznie bufor w dokumencie.
2. Notatki pozostają w istniejącej podkolekcji; nie dublujemy ich w dokumencie ula.
3. `hiveCount`/`ulikCount` pozostają licznikami wewnętrznymi i nie dodają nowej prezentacji w UI.
4. Środowisko porównawcze to Chromium z 4× CPU slowdown i ograniczeniem 4G; dokładną konfigurację zapisujemy w raporcie.
5. Raportujemy odczyty i zapisy, nie koszt w dolarach, ponieważ koszt zależy od cennika i środowiska wdrożeniowego.
6. Kolekcje hodowli matek zachowują `userId`; nie dodajemy im `adminId` ani relacji do pasieczyska.
7. Pomiary tej zmiany działają wyłącznie na emulatorze; staging i próbki produkcyjne pozostają poza zakresem.
