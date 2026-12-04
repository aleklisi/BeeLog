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

## Pytania otwarte (nierozstrzygnięte)

1. **Podkolekcja czy ograniczony bufor dla historii ulików?** Decyzja zależy od typowego wolumenu. Rekomendacja: bufor ostatnich 20–40 wpisów w dokumencie + pełna historia w podkolekcji, ale ostateczny wybór po pomiarze fazy 1.
2. **Czy notatki przenosimy do podkolekcji `hives/{id}/notes`?** Obecnie są w podkolekcji; trzeba potwierdzić, czy zostają, czy część trafia do dokumentu ula jako ostatnie N.
3. **Czy `hiveCount`/`ulikCount` mają być widoczne w UI?** Mogą być używane wewnętrznie do szybkiego renderowania; decyzja o prezentacji należy do UI.
4. **Jaki dokładnie sprzęt i przeglądarka definiują „klasę średnią”?** Progi są robocze; należy udokumentować referencyjne środowisko (np. Chromium, 4× CPU slowdown, 4G). Bez tego wyniki nie są porównywalne.
5. **Czy mierzyć również koszt w $ na podstawie cennika Firestore?** Na razie raportujemy odczyty/zapisy; przelicznik kosztu można dodać później.
6. **Czy denormalizować `adminId` także na kolekcjach hodowli matek?** One mają `userId`; pozostawiamy `userId` jako właściciela i nie mieszamy z pasieczyskiem. Do potwierdzenia, jeśli współpraca ma objąć hodowlę matek.
7. **Czy potrzebny jest staging do pomiarów?** Emulator nie odzwierciedla w pełni produkcji; rekomendacja: osobny projekt staging z próbką danych, ale to decyzja operacyjna poza zakresem.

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
