# Projekt techniczny: Włączanie poławiania pyłku w pasiece towarowej

Zmiana jest bramką (opt-in) per pasieka towarowa nałożoną na funkcjonalność z `openspec/changes/polawianie-pylku-ule-towarowe/`. Przy archiwizacji jej wymagania scalają się z główną specyfikacją `polawianie-pylku-ule-towarowe` (w szczególności: „podwidok zawsze widoczny” → widoczny tylko przy `pollenTrappingEnabled`; „pola interwałów w edycji pasieki” → tylko przy włączonym ticku; warunki widoczności szybkiej akcji i alertu dostają dodatkowy warunek pasieki).

## Architektura i model danych

### 1. Pole pasieki (`Apiary`)
- **`Apiary.pollenTrappingEnabled : Bool`** (`frontend/src/Types/Core.elm`), obok `pollenBottomTrapIntervalDays` / `pollenTopTrapIntervalDays` z `polawianie-pylku-ule-towarowe`.
- **Dekoder** (`frontend/src/Types/Decoders.elm`): tolerancyjny, jak pola interwałów — brak pola lub błąd dekodowania → `False`. Brak migracji Firestore; istniejące dokumenty bez pola działają jak wyłączone.
- **JS** (`frontend/src/js/apiaries.mjs`): mapowanie dokumentu pasieki `pollenTrappingEnabled: data.pollenTrappingEnabled === true`; tworzenie pasieki nie zapisuje pola (albo zapisuje `false`) — dekoder i tak daje `False`.
- **Port i edycja** (`frontend/src/Ports.elm` → `jsUpdateApiary`, `frontend/src/Update/Apiary.elm`): pole dołączane do payloadu zapisu edycji pasieki; szkic formularza trzyma `editApiaryPollenTrappingEnabled : Bool` inicjalizowany z dokumentu pasieki przy otwarciu modala (analogicznie do `editApiaryVarroaMethodInput`), z wiadomością `UpdateEditApiaryPollenTrappingEnabled Bool`.
- Brak nowych kolekcji; `firestore.rules` bez zmian w tej zmianie (zapis pola podlega dotychczasowym regułom dokumentu pasieki). Koordynacja: `apiary-sharing-between-users` projektuje dla edytora listę `hasOnly([...])` pól dokumentu pasieki — przy jego implementacji należy dopisać do niej `pollenTrappingEnabled` (oraz interwały z `polawianie-pylku-ule-towarowe`) albo jawnie objąć te pola regułą owner-only; zadanie w `tasks.md`, nieblokujące dla obecnego modelu właścicielskiego.

### 2. Modal edycji pasieki towarowej (`Views/Modals.elm`, `showEditApiaryModal`)
- Sekcja poławiacza renderowana tylko gdy `apiary.apiaryType /= "trutowisko"` (ten sam warunek co metoda warrozy i interwały).
- Checkbox: etykieta PL „Włącz poławianie pyłku” / EN „Enable pollen trapping” (`I18n/*` modala edycji pasieki), `data-testid="apiary-pollen-trapping-toggle"`, obszar dotyku `>= 44 px`, widoczny fokus klawiatury, wsparcie trybu jasnego i ciemnego (`dark:`) — wzór: checkboxy funkcji w zakładce „Ustawienia” karty ula towarowego.
- Pola interwałów (`data-testid="apiary-pollen-bottom-interval"` / `"apiary-pollen-top-interval"` z `polawianie-pylku-ule-towarowe`) renderowane **tylko gdy `model.editApiaryPollenTrappingEnabled == True`** (stan szkicu, nie zapisanej wartości), więc zaznaczenie ticka od razu pokazuje pola, a odznaczenie je chowa — jeszcze przed zapisem.
- Zapis przy wyłączonym ticku: wysyłane są zachowane szkicowe wartości interwałów (nie resetowane do domyślnych `2`/`7`) oraz `pollenTrappingEnabled = False`; walidacja interwałów (`>= 1`) obowiązuje tylko przy włączonym ticku.

### 3. Bramka widoczności (jedno źródło prawdy)
Czysta funkcja pomocnicza, np. `Pollen.Alert.pollenEnabled : Apiary -> Bool` (albo `Apiary -> Hive -> Bool` z wyszukiwaniem pasieki po `hive.apiaryId` w `model.apiaries` dla miejsc, które znają tylko ul — przede wszystkim `Hive.DetailTabs`, który otrzymuje `Model`).__Warunek jest koniunkcją z dotychczasowymi warunkami per-ul z `polawianie-pylku-ule-towarowe`; wyłączona pasieka ukrywa powierzchnię niezależnie od `pollenTrap`.

- **`frontend/src/Hive/DetailTabs.elm`** — `availableHiveDetailTabs`: `PollenTab` tylko gdy pasieka ula ma `pollenTrappingEnabled` **oraz** `pollenTrap /= "brak"` (dotychczasowy warunek). Fallback już istnieje: `effectiveHiveDetailTab` zwraca `StateTab`, gdy wybrana zakładka nie jest dostępna — brak dodatkowej logiki.
- **`frontend/src/Views/PasieczyskoTowarowe.elm`** — przycisk podwidoku „Poławianie pyłku” (`CHSubViewPollen`) renderowany tylko przy włączonym ticku; efektywny podwidok: gdy `pollenTrappingEnabled == False`, `CHSubViewPollen` jest traktowany jak `CHSubViewHives` (brak osobnego stanu błędu, spójnie z fallbackiem zakładek karty ula).
- **`frontend/src/Views/HiveDetail.elm`** — szybka akcja „Pobrano pyłek” tylko gdy pasieka włączona **i** `pollenTrap /= "brak"`; selektor „Poławiacz pyłku” (`hive-pollen-trap-select`) w zakładce „Ustawienia” renderowany tylko przy włączonej pasiece (wartość `hive.pollenTrap` na dokumencie ula bez zmian).
- **Alert i To-Do** — `Pollen.Alert.isOverdue` zwraca `False`, gdy pasieka ma wyłączony tick, niezależnie od zaległości; konsumenci (karta ula w `PasieczyskoTowarowe` `commercial-hive-pollen-alert` oraz reguła w `Todo/HiveRules.elm`) nie wymagają zmian poza bramką w funkcji wspólnej.
- **Ładowanie danych** — wyzwalacze pobrań zbiorów pyłku (`PollenLoadCollections`/`jsLoadPollenCollections`, zapytanie `pollenCollection == true`) wywoływane tylko dla pasiek z włączonym tickiem; przy wyłączonej pasiece nie powstaje koszt odczytów notatek pyłkowych.

### 4. Dane i tagi — bez zmian
- Notatki pobrań (`hives/{hiveId}/notes`, marker `[BeeLog pylek v1]`, `pollenCollection == true`), pola ula (`pollenTrap`, `pollenTrapSince`, `lastPollenCollectionDate`) i interwały pasieki nie są modyfikowane przez wyłączenie ani włączenie ticka.
- `frontend/src/Notes/Tags.elm`: tag `pylek` bez zmian — dostępny w selektorze i filtrze, chipy na istniejących notatkach renderowane niezależnie od ticka pasieki. Główna lista „Notatki” w karcie ula bez zmian (wpisy pyłkowe nadal widoczne jako zwykłe notatki).

### 5. Testy
- **Elm** (`frontend/tests/`): dekoder `pollenTrappingEnabled` (brak pola → `False`, `true` → `True`); `availableHiveDetailTabs`/`effectiveHiveDetailTab` (wyłączona pasieka → brak `PollenTab`, fallback `StateTab`); `Pollen.Alert.isOverdue` przy wyłączonej pasiece.
- **E2E** (`make e2e_test`, `e2e/views/commercial/`): helpery fabryk pasieki dostają `pollenTrappingEnabled: false` domyślnie, a scenariusze `polawianie-pylku-ule-towarowe` ustawiają `true`; nowy scenariusz: tick w modalu edycji (widoczność pól interwałów przy on/off, zapis), ukrycie podwidoku/zakładki/szybkiej akcji/selektora/alertu/To-Do przy off oraz przywrócenie przy on, brak ticka dla trutowiska i w modalu tworzenia. Zaktualizować `e2e/README.md` (macierz pokrycia).
- Bramki: `make elm_test`, `make e2e_test`, `make test_openspec`, docelowo `make test_all`.
