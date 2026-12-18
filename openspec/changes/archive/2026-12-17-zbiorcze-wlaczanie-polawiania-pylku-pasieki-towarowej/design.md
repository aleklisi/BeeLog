# Projekt techniczny: Zbiorcze włączanie poławiania pyłku w pasiece towarowej

Zmiana jest deltą do `polawianie-pylku-ule-towarowe` i `wlaczanie-polawiania-pylku-pasieki-towarowej`. Nie zmienia modelu danych poza wykorzystaniem istniejących pól; dodaje zbiorczy przepływ zapisu, potwierdzenie i nowy port JS.

## Architektura i model danych

### 1. Stan modala edycji pasieki (`Model`, `Msg`, `Update/Apiary.elm`)
- **Nowe pola modelu:**
  - `editApiaryBulkPollenTrapInput : String` — szkic selektora zbiorczego (`""`, `"powałkowy"`, `"dennicowy"`, `"brak"`), domyślnie `""` przy każdym otwarciu modala.
  - `bulkPollenTrapConfirm : Maybe { apiaryId : String, trap : String, hiveCount : Int }` — otwarty dialog potwierdzenia (przechowuje typ i liczbę uli, żeby treść nie zależała od późniejszych zmian szkicu).
- **Nowe wiadomości** (`Types/Core.elm`):
  - `UpdateEditApiaryBulkPollenTrapInput String`
  - `OpenBulkPollenTrapConfirm`
  - `CloseBulkPollenTrapConfirm`
  - `SubmitBulkPollenTrap`
- **Otwarcie/zamknięcie modala:** `OpenEditApiaryModal` ustawia `editApiaryBulkPollenTrapInput = ""` i `bulkPollenTrapConfirm = Nothing`; `CloseEditApiaryModal` czyści oba pola razem z dotychczasowym szkicem poławiania.
- **Normalizacja typu:** dopuszczalne wartości to `"powałkowy"` i `"dennicowy"`; każda inna (w tym `"brak"` i pusta) jest normalizowana do `"brak"` w jednym miejscu (`Pollen.Bulk.normalizeTrap`).

### 2. Czysta logika zbiorcza (`Pollen/Bulk.elm`)
Nowy moduł z funkcjami testowalnymi bez TEA:
- `normalizeTrap : String -> String` — `"powałkowy"`/`"dennicowy"` bez zmian, reszta → `"brak"`.
- `applyTrap : String -> String -> List Hive -> List Hive` — `applyTrap currentDate trap hives`:
  - `"brak"`: każdy ul dostaje `pollenTrap = "brak"`, `pollenTrapSince = ""`, `lastPollenCollectionDate = ""`.
  - typ: jeśli `hive.pollenTrap == trap` — ul bez zmian; w przeciwnym razie `pollenTrap = trap`, `pollenTrapSince = currentDate`, `lastPollenCollectionDate = ""`.
  - Funkcja działa wyłącznie na przekazanej liście (w praktyce ule wybranej pasieki), więc nie dotyka innych pasiek.
- `apiaryEnabledAfterApply : String -> Bool` — `trap /= "brak"` (używane do synchronizacji `pollenTrappingEnabled` i checkboxa w szkicu).

### 3. UI — modal edycji pasieki (`Views/Modals.elm`, `showEditApiaryModal`)
Sekcja renderowana tylko gdy `apiary.apiaryType /= "trutowisko"`, pod dotychczasowym tickiem i polami interwałów:
- Etykieta PL **„Poławiacz pyłku dla całej pasieki”** / EN **„Pollen trap for the whole apiary”**.
- `select` (`data-testid="apiary-bulk-pollen-trap-select"`, `min-height`/obszar dotyku `>= 44 px`, `dark:`, widoczny fokus):
  - `""` — „Wybierz…” / „Select…”
  - `"powałkowy"` — „Powałkowy” / „Top trap”
  - `"dennicowy"` — „Dennicowy” / „Bottom trap”
  - `"brak"` — „Brak (wyłącz na całej pasiece)” / „None (disable for the whole apiary)”
- Przycisk `data-testid="apiary-bulk-pollen-trap-apply"` **„Zastosuj do wszystkich uli”** / **„Apply to all hives”**; `disabled` gdy `editApiaryBulkPollenTrapInput == ""` albo `apiary.hiveCount <= 0`. Przy `hiveCount == 0` widoczny komunikat pomocniczy („Pasieka nie ma jeszcze uli.” / „This apiary has no hives yet.”).
- Kliknięcie przycisku wysyła `OpenBulkPollenTrapConfirm`; modal edycji pozostaje otwarty pod dialogiem.
- Dialog potwierdzenia (`Ui.modalView`, `role="dialog"`, `aria-modal="true"`, `data-testid="apiary-bulk-pollen-trap-confirm-dialog"`):
  - Tytuł: „Zastosuj poławiacz do wszystkich uli” / „Apply the pollen trap to all hives”.
  - Treść zawiera nazwę pasieki, wybrany poławiacz i `hiveCount`; dla typu informuje, że ule z już ustawionym tym samym poławiaczem zachowają daty, a notatki pobrań pozostaną bez zmian. Dla „Brak” informuje, że poławiacz zostanie usunięty ze wszystkich uli i poławianie w pasiece zostanie wyłączone.
  - Przyciski: „Anuluj” (`data-testid="apiary-bulk-pollen-trap-cancel"`) i „Zastosuj” / „Wyłącz poławiacz” (`data-testid="apiary-bulk-pollen-trap-confirm"`). Dla „Brak” przycisk potwierdzający używa roli destrukcyjnej (`Ui.Destructive`).
  - Escape, kliknięcie „Anuluj” i zamknięcie czyszczą `bulkPollenTrapConfirm` bez zapisu; fokus wraca do przycisku „Zastosuj do wszystkich uli” (wzorzec istniejących modali, np. usuwania pasieki).
- Po potwierdzeniu `SubmitBulkPollenTrap`:
  1. Odczytuje `apiaryId` i `trap` z `bulkPollenTrapConfirm` (nie z bieżącego szkicu, żeby zmiana selektora pod dialogiem nie zmieniła operacji).
  2. `Pollen.Bulk.applyTrap model.currentDate trap` na `model.hives` przefiltrowanych po `apiaryId`.
  3. W `model.apiaries` ustawia dla tej pasieki `pollenTrappingEnabled = Pollen.Bulk.apiaryEnabledAfterApply trap`.
  4. Ustawia `editApiaryPollenTrappingEnabled` na tę samą wartość, żeby późniejszy „Zapisz” nie cofnął bramki; czyści `bulkPollenTrapConfirm`, zostawia `editApiaryBulkPollenTrapInput` (np. `"brak"`) do wglądu.
  5. Wywołuje `refreshTodo`, czyści `performanceCacheKey` i wysyła port `jsApplyApiaryPollenTrap { apiaryId, trap, date = model.currentDate }`.

### 4. Port i zapis zbiorczy (`Ports.elm`, `frontend/src/js/apiaries.mjs`, `src/firebase.js`)
- **Port** (`Ports.elm`):
  `port jsApplyApiaryPollenTrap : { apiaryId : String, trap : String, date : String } -> Cmd msg`
- **Eksport SDK:** dodać `writeBatch` do importu/eksportu w `src/firebase.js` (obok `getDocs`, `where`, `collection`, `doc`).
- **Handler w `frontend/src/js/apiaries.mjs`:**
  1. Normalizuje `trap` (`"powałkowy"`/`"dennicowy"`, inaczej `"brak"`).
  2. **Tryb E2E (`window.__E2E__`):** aktualizuje `state.apiaries` (`pollenTrappingEnabled`) i `state.hives[apiaryId]` według tych samych reguł co produkcja (`pollenTrap`, `pollenTrapSince`, `lastPollenCollectionDate`), zapisuje `saveE2EState(state)`, wysyła `apiariesReceived` i `hivesReceived` (jak `jsUpdateHiveFull`).
  3. **Produkcja:** `getDocs(query(collection(db, "hives"), where("apiaryId", "==", apiaryId)))`; `trackReads(docs.length)`.
     - Dokumenty dzielone na paczki po maksymalnie 500 operacji (`writeBatch`); w pierwszej paczce (albo osobnym `updateDoc`) aktualizowany jest dokument pasieki `pasieczyska/{apiaryId}` z `pollenTrappingEnabled = trap !== "brak"`.
     - Dla każdego ula: te same reguły co `Pollen.Bulk.applyTrap` (bez zmiany pól przy tym samym typie; dla „Brak” czyszczenie trzech pól).
     - `trackWrite` dla liczby zapisanych dokumentów; każda paczka `await batch.commit()`.
  4. Błąd: `app.ports.operationError.send(error.message)`; przerwanie dalszych paczek (częściowy zapis jest raportowany jako błąd, zgodnie ze specyfikacją).
- **Brak nowych indeksów:** zapytanie `hives where apiaryId ==` korzysta z automatycznego indeksu pojedynczego pola. Brak zmian w `firestore.rules` (owner-only dla pasieki i uli już obowiązuje; `hives` update wymaga `ownsApiary` dla `resource` i `request.resource`).
- **Koordynacja z `apiary-sharing-between-users`:** gdy sharing zostanie wdrożony, edytor musi mieć prawo do zbiorczego zapisu uli i dokumentu pasieki. Przy implementacji sharingu należy dopisać `pollenTrap`, `pollenTrapSince`, `lastPollenCollectionDate` i `pollenTrappingEnabled` do listy `hasOnly` edytora albo objąć je regułą owner-only. Zadanie nieblokujące dla obecnego modelu właścicielskiego.

### 5. Paginacja, offline i wydajność
- **Paginacja:** zapis nie korzysta z `model.hives` ani z aktualnej strony listy — zapytanie Firestore obejmuje wszystkie ule pasieki. Lokalny model aktualizuje tylko wczytane ule; pozostałe zaktualizuje snapshot lub kolejne wczytanie strony.
- **Koszt:** operacja to `N` odczytów (jedno zapytanie po ulach) i `N + 1` zapisów (ule + dokument pasieki). Liczba `N` jest pokazana w dialogu potwierdzenia, więc użytkownik zna rozmiar operacji. Brak dodatkowych odczytów notatek pyłkowych.
- **Offline/PWA:** `writeBatch.commit()` działa w kolejce offline Firestore; UI aktualizuje się optymistycznie, a po synchronizacji snapshot potwierdza stan. Konfliktów nie ma, bo operacja nadpisuje tylko pola poławiacza.
- **Idempotencja:** ponowne zastosowanie tego samego typu nie zmienia dat uli, więc nie resetuje alertów `(!)` bez potrzeby.

### 6. Alerty, To-Do i widoki
- `Pollen.Alert.isOverdue` i `Pollen.Alert.enabledForHive` pozostają bez zmian: po zastosowaniu typu `pollenTrappingEnabled = true` i `pollenTrap /= "brak"`, więc alerty liczą się od nowego `pollenTrapSince`; po „Brak” bramka i poławiacz są wyłączone, więc alerty i wpisy To-Do znikają.
- `refreshTodo` po operacji przelicza reguły; karty uli w `Views/PasieczyskoTowarowe.elm` i selektor `hive-pollen-trap-select` w `Views/HiveDetail.elm` czytają zaktualizowany `model.hives`.
- Po ponownym otwarciu modala checkbox `apiary-pollen-trapping-toggle` i interwały pochodzą z dokumentu pasieki; selektor zbiorczy jest znowu pusty (świadomie, aby uniknąć przypadkowego ponownego zastosowania).

### 7. Testy
- **Elm** (`frontend/tests/PollenTest.elm` lub nowy `PollenBulkTest.elm`):
  - `Pollen.Bulk.normalizeTrap` (dopuszczalne typy, `"brak"`, pusta wartość, nieznany typ).
  - `Pollen.Bulk.applyTrap`: nowy typ ustawia datę i czyści `lastPollenCollectionDate`; ten sam typ zachowuje oba pola; `"brak"` czyści trzy pola; ule innej pasieki nie są przekazywane i pozostają bez zmian.
  - `Pollen.Bulk.apiaryEnabledAfterApply`.
- **E2E** (`make e2e_test`, `e2e/views/commercial/pollen.spec.js`):
  - Otwarcie edycji pasieki towarowej: pusty selektor, nieaktywny przycisk, helper przy `hiveCount = 0`, brak sekcji w trutowisku i przy tworzeniu.
  - Wybór „Dennicowy” → dialog z liczbą uli → potwierdzenie → wszystkie ule w stanie E2E mają `pollenTrap = "dennicowy"`, zmienione daty i `pollenTrappingEnabled = true`; ule z tym samym typem zachowują daty.
  - „Brak” → potwierdzenie → wszystkie ule wyczyszczone, `pollenTrappingEnabled = false`, powierzchnie poławiania ukryte.
  - Anulowanie i Escape nie zmieniają stanu.
  - Ule spoza pierwszej strony paginacji też są aktualizowane (stan E2E z liczbą uli większą niż rozmiar strony).
  - Synchronizacja checkboxa w modalu po zastosowaniu (późniejszy „Zapisz” nie cofa bramki).
  - Aktualizacja macierzy pokrycia w `e2e/README.md`.
- **Bramki:** `make elm_test`, `make e2e_test`, `make test_openspec`, docelowo `make test_all`.

### 8. Dokumentacja i kolejka
- `README.md`: pozycja w sekcji „Planowane” z linkiem do tej zmiany (do czasu implementacji); po implementacji przenieść opis do sekcji funkcji poławiania.
- `CHANGELOG.md`: wpis po zakończeniu zadania.
- `SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md`: dodać zmianę do kolejki, zależności i rekomendowanej kolejności (lokalny plik gitignored).
