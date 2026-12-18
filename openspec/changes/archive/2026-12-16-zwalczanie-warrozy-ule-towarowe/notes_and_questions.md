# Notes and questions

## Przegląd Grill me (rozpoczęty 2026-12-15)

### Status
- **GOTOWE PO GRILL ME** — wszystkie pytania blokujące zostały rozstrzygnięte (2026-12-15), wymagania i scenariusze są spójne w `proposal.md`, `design.md` i `spec.md`, a znacznik `#TO_REVIEW` został zdjęty ze `spec.md`.

### Zweryfikowane fakty z repozytorium (AI-resolvable)
1. **Pasek zakładek karty ula towarowego:** `frontend/src/Hive/DetailTabs.elm` definiuje `availableHiveDetailTabs` w kolejności: `StateTab`, `QueenTab`, `WorkFrameTab` (warunkowa), `VarroaTab` (warunkowa: `model.enableVarroaMonitoring && hive.varroaMonitoringEnabled`), `EvaluationTab` (warunkowa), `PollenTab` (warunkowa), `SettingsTab`.
2. **Predefiniowany tag `leczenie`:** `frontend/src/Notes/Tags.elm` zawiera już tag `"leczenie"` (PL: `Leczenie`, EN: `Treatment`, kolor niebieski). Nie trzeba dodawać nowego taga.
3. **Zakładki specjalne i notatki:** `frontend/src/js/notes.mjs` mapuje zakładki specjalne przez `specialNotesFieldByKind` (`work-frame` -> `workFrameCut`, `varroa` -> `varroaMeasurement`, `evaluation` -> `breedingEvaluation`) do zapytania `where(field, "==", true)` na `hives/{hiveId}/notes`.
4. **Powiązana zmiana `skutecznosc-leczenia-warrozy`:** `openspec/changes/skutecznosc-leczenia-warrozy/proposal.md` jest obecnie zablokowana w oczekiwaniu na tę specyfikację; wymaga odczytu zabiegów jednodniowych (pojedyncza data) oraz okresowych (data od–do).
5. **Uprawnienia Firestore:** `hives/{hiveId}/notes` nie wymaga zmian w `firestore.rules` ani nowych indeksów przy zapisie zabiegów jako notatek ula.

### Niejednoznaczności, założenia i ryzyka
- **Niejednoznaczność 1 (Widoczność i pozycja zakładki):** Nie określono, czy „Zwalczanie Warrozy” ma być widoczne w każdym ulu towarowym zawsze, czy warunkowo (np. powiązane z flagą monitorowania warrozy lub osobnym przełącznikiem).
- **Niejednoznaczność 2 (Historia notatek w zakładce i format zapisu):** Nie określono, czy pod formularzem „Zabieg” ma wyświetlać się odfiltrowana lista notatek leczenia (jak w innych zakładkach specjalnych) oraz czy notatka ma zawierać ustrukturyzowany marker/pole pomocnicze ułatwiające późniejszy odczyt przez `skutecznosc-leczenia-warrozy`.
- **Niejednoznaczność 3 (Walidacja dat i ilości):** Dla zabiegów okresowych (`c`, `d`) doprecyzowania wymaga, czy `data do` musi być `>= data od`, czy dopuszczalne są daty z przyszłości (np. planowane zdjęcie pasków za 6 tygodni) oraz czy ilość środka (`g` / `ml`) musi być ściśle `> 0`.
- **Założenie robocze:** Zapis zabiegu używa istniejącego taga `"leczenie"`, nie wymaga nowej kolekcji Firestore, a edycja/usuwanie zapisanych wpisów odbywa się przez standardowe akcje na karcie notatki.
- **Ryzyko:** Jeśli format notatki będzie wyłącznie wolnym tekstem bez stałego markera/pól strukturalnych, późniejsza integracja ze `skutecznosc-leczenia-warrozy` będzie krucha lub będzie wymagała migracji.

### Decyzje (potwierdzone)
1. **Widoczność i pozycja zakładki „Zwalczanie Warrozy” (1A):** Zakładka jest widoczna **zawsze** w każdym ulu towarowym (bez flag w Ustawieniach), na pozycji po „Monitorowanie warrozy”* i przed „Oceną”* / „Poławianiem pyłku”* / „Ustawieniami”.
2. **Lista historii w zakładce i format strukturalny notatki (2A):** Pod formularzem wyświetlana jest odfiltrowana lista notatek leczenia (`varroaTreatment == true` + fallback), a notatka zawiera stały marker `[BeeLog leczenie v1]` oraz tag `leczenie`.
3. **Walidacja dat i ilości środka (3A):** Wymagane poprawne daty (`YYYY-MM-DD`, dla `c` i `d` `data do >= data od`), dopuszczalne daty przyszłe (np. planowane zdjęcie pasków), ilość środka (`g` / `ml`) ściśle `> 0` z obsługą separatora `.` i `,`.
4. **Wyjęcie pasków i alert To-Do (4A):** Przycisk jednego kliknięcia „Odnotuj wyjęcie pasków” na karcie zabiegu zapisuje `stripsRemoved: true` i `stripsRemovedDate: currentDate` bezpośrednio na dokumencie notatki; gdy `currentDate > dataDo` i paski nie są wyjęte, `Todo.HiveRules` generuje krytyczny alert `(!)` w To-Do i na karcie ula.

### Otwarte pytania
*(Brak otwartych pytań — wszystkie kwestie zostały rozstrzygnięte w przeglądzie Grill me.)*

### Zakres obszarów z checklisty Grill me (ocena wstępna)
- **Zachowanie produktu i przepływ użytkownika:** opisane wstępnie w `spec.md`; wymaga rozstrzygnięcia pytań 1–3.
- **Model danych oraz Cloud Firestore:** notatki w `hives/{hiveId}/notes` z tagiem `leczenie`; bez nowych kolekcji i reguł.
- **Uprawnienia i bezpieczeństwo:** dziedziczone z istniejących reguł dla `hives/{hiveId}/notes`.
- **Przypadki brzegowe i stany błędów:** walidacja pustych pól, dat i liczb ujemnych/nieliczbowych do potwierdzenia w pytaniu 3.
- **Offline, PWA, urządzenia mobilne i tryb ciemny (`dark:`):** formularz i zakładka korzystają ze standardowych klas responsywnych i `dark:` z `Views/HiveDetail.elm`.
- **Wydajność oraz koszt odczytów i zapisów:** 1 zapis dokumentu notatki na zabieg; brak dodatkowych kolekcji.
- **Testy i kryteria akceptacji:** wymagane testy Elm (`make elm_test`) i E2E (`make e2e_test`).
