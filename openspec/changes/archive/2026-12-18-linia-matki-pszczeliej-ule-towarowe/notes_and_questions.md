# Notes and questions

## Przegląd Grill me (rozpoczęty 2026-12-18)

### Status
- **ZAKOŃCZONE** — implementacja, testy Elm/E2E i walidacja OpenSpec (`make test_openspec` strict) przechodzą; `#TO_REVIEW` nie jest obecny w `spec.md`.

### Zweryfikowane fakty z repozytorium (AI-resolvable)
1. **`breedLines` już istnieje:** `UserSettings.breedLines` i `model.breedLines` w `frontend/src/Types/Core.elm`, wczytywane przez `UserSettingsReceived`, używane w modalu ulików weselnych (`UpdateModalBreedLine`, `I18n.Settings.breedLines` = „Rasy i linie matek pszczelich”). Źródło: `frontend/src/Types/Core.elm:46`, `:275`, `frontend/src/Views/Modals.elm:602-604`.
2. **`Types.Hive.Queen`:** pola `hasOpalit`, `color`, `number`; brak pola linii matki. Źródło: `frontend/src/Types/Hive.elm:4-8`.
3. **Tworzenie uła towarowego:** modal `showNewHiveModal` w `frontend/src/Views/Modals.elm:380`, zapis `SubmitCreateHive` → `jsCreateHive` w `frontend/src/Update/Hive.elm:85-110`; ładunek nie zawiera danych matki.
4. **Edycja pól uła:** `UpdateHiveField` w `frontend/src/Update/Hive.elm:112` z case'ami m.in. `queen.hasOpalit`, `queen.color`, `queen.number`.
5. **Karta uła towarowego:** `hiveCardView` w `frontend/src/Views/PasieczyskoTowarowe.elm:350`, wyświetla opalitek matki w linii 440.
6. **I18n:** `breedLines` w `I18n.Settings` (PL/EN); `CommercialHives.elm` obsługuje widok pasieczyska towarowego.

### Niejednoznaczności, założenia i ryzyka
- **Niejednoznaczność 1 (rozstrzygnięta):** pole `queen.breedLine` jest przyjmowane przez istniejące ścieżki zapisu; `jsCreateHive` w `frontend/src/Ports.elm` i `frontend/src/js/hives.mjs` obejmuje `queen.breedLine`, a `UpdateHiveField "queen.breedLine"` obsługuje edycję. Nie wymagano nowych portów ani zmian w regułach.
- **Niejednoznaczność 2 (rozstrzygnięta):** selektor istnieje w modalu tworzenia uła, a edycja istniejącego uła odbywa się przez `UpdateHiveField` w zakładce „Matka” karty ula (`hive-queen-breed-line`).
- **Założenie robocze:** lista `breedLines` współdzolona z ulikami weselnymi; nie tworzona osobna lista dla pasieczysk towarowych.
- **Ryzyko 1:** zmiana `Types.Hive.Queen` wymaga aktualizacji wszystkich konstrukcji `Queen` — komplikator Elm wskaże miejsca przy kompilacji.
- **Ryzyko 2 (rozwiązane):** port `jsCreateHive` i ładunek JS zostały zaktualizowane o `queen.breedLine`; brak nowych portów, kolekcji ani reguł.
- **Ryzyko 3 (rozwiązane):** dodano testy Elm (`HiveBreedLineTest.elm`) i E2E (`hive-breed-line.spec.js`); `make elm_test` 575/575, `make test_openspec` 81/81, specyficzne testy E2E 3/3.

### Decyzje (potwierdzone)
1. **Źródło linii (1A):** istniejące ustawienie `breedLines`, współdzolone z ulikami weselnymi.
2. **Własna wartość (2A):** opcja „Własna linia” z polem tekstowym; pusta własna linia blokuje zapis.
3. **Pole danych (3A):** `queen.breedLine : String`, brak w danych → `""`, bez migracji.
4. **Miejsce w UI (4A):** selektor w modalu tworzenia uła towarowego; wyświetlanie w karcie uła; edycja przez `UpdateHiveField`.
5. **Zapisy (5A):** istniejące ścieżki `jsCreateHive` i `jsUpdateHive`/`UpdateHiveField`; bez nowych portów/ kolekcji/reguł.
6. **i18n (6A):** nowe etykiety PL/EN.
7. **Stan wdrożenia (7A):** decyzje 1–6 zostały zaimplementowane i zweryfikowane testami Elm/E2E; brak pytań blokujących.

### Otwarte pytania
- Brak otwartych pytań. Pytanie o port `jsCreateHive` zostało rozstrzygnięte: port i ładunek JS (`frontend/src/Ports.elm`, `frontend/src/js/hives.mjs`) przyjmują `queen.breedLine`; właściciel: implementacja; wpływ: zrealizowany bez nowych portów; status: zamknięte.

### Zakres obszarów z checklisty Grill me (ocena wstępna)
- **Zachowanie produktu i przepływ użytkownika:** opisane w `spec.md`; selektor, własna linia, walidacja, wyświetlanie, edycja. Decyzje 1–7.
- **Model danych oraz Cloud Firestore:** nowe pole `queen.breedLine` w dokumencie uła; brak nowych kolekcji/indeksów/migracji; dekodowanie brakującego pola do `""`.
- **Uprawnienia i bezpieczeństwo:** dziedziczone z istniejących ścieżek zapisu uła; nowych uprawnień nie dodaje się.
- **Przypadki brzegowe i stany błędów:** pusta lista `breedLines`, pusta własna linia, brak pola w starym dokumencie, tryb ciemny. Opisane w `design.md` i `spec.md`.
- **Offline, PWA, urządzenia mobilne i tryb ciemny (`dark:`):** brak nowych ścieżek offline; 스타 zgodne z istniejącymi komponentami; cel aktywnego obszaru ≥ 44 px.
- **Wydajność oraz koszt odczytów i zapisów:** brak nowych odczytów (`model.breedLines` już w modelu); zapis tylko przez istniejące ścieżki przy tworzeniu/edycji.
- **Testy i kryteria akceptacji:** testy Elm/E2E w `tasks.md` i `spec.md` (Requirement: Testy akceptacyjne).

### Definition of done
- [x] Każde wymaganie ma scenariusz WHEN/THEN/AND (spełnione w `spec.md`).
- [x] Brak sprzeczności z istniejącymi specami (`polawianie-pylku-ule-towarowe`, zaimplementowane zakładki ustawień).
- [x] Pytania rozstrzygnięte lub oznaczone jako nieblokujące (brak blokujących).
- [x] Obszary checklisty pokryte z uzasadnieniem (powyżej).
- [x] `make test_openspec` w trybie strict przechodzi (81/81).
- [x] `#TO_REVIEW` zdjęte ze `spec.md` (nie występuje w pliku).

### Wynik implementacji
- `Types.Hive.Queen.breedLine : String`; dekodowanie brakującego pola do `""`; nowy `Hive/NewHiveValidation.elm` z `resolveBreedLine` i `validateNewHive`.
- Selektor „Własna linia” + pole tekstowe w modalu tworzenia; `SubmitCreateHive` wysyła `queen.breedLine`; `UpdateHiveField "queen.breedLine"` obsługuje edycję.
- Karta ula w `PasieczyskoTowarowe.elm` pokazuje „Linia: …” tylko gdy wartość nie jest pusta; i18n PL/EN w `I18n.Modals`, `I18n.HiveDetail`, `I18n.CommercialHives`.
- Testy Elm 552/552; E2E `hive-breed-line.spec.js` 3/3 (tworzenie z listy, własna linia + blokada pustej, edycja); `make test_openspec` 81/81.
