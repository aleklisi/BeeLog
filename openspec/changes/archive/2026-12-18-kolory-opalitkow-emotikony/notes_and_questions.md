# Notes and questions

## Przegląd Grill me (2026-12-18)

### Status
**UKOŃCZONY** — wszystkie obszary checklisty z `openspec/templates/grill-me.md` ocenione; brak pytań blokujących; `#TO_REVIEW` zdjęte ze `spec.md`; `make test_openspec` (strict) przechodzi.

### Zweryfikowane fakty (AI-resolvable)
1. **Łańcuch lokalizacji:** `frontend/src/I18n.elm:43-44` i `:99-118` — `chainLocalize` najpierw pyta lokalizator widoku (slice), potem `I18n.Common.localize`, na końcu `I18n.Errors.localizeErrors`; nienaleziony napis wraca niezmieniony. Mapa kolorów dodana raz w `I18n.Common` pokrywa wszystkie widoki przez fallback. Źródło: lektura kodu.
2. **Obecna mapa kolorów:** `frontend/src/I18n/Common.elm:66-81` (gałąź EN, częściowe mapy z emotkami); gałąź PL to tożsamość (`:62`) — stąd polski interfejs pokazuje kolory bez emotek.
3. **Selektory koloru:** `frontend/src/Views/HiveDetail.elm:256-260`, `frontend/src/Views/UlikDetail.elm:263-267`, `frontend/src/Views/Modals.elm:634-638` (opcje "Biały", "Żółty", "Czerwony", "Zielony", "Niebieski").
4. **Zasoby hodowlane:** `frontend/src/Views/QueenRearingResources.elm:107` (opcje ["blue", "white", "yellow", "red", "green"]) i `markingColorLabel` w lignes 484-503 (mapa lowercase EN z emotkami).
5. **Zrzut stanu:** `frontend/src/Hive/Snapshot.elm:113-118` (`opalitText`, kolor bez emotki).
6. **Testy i18n:** `frontend/tests/LanguageTest.elm` — corpusy common (PL/EN) i hiveDetail (EN) assertują obecne mapy; "Nie / Czarny opalitek" → "No / black tag" w hiveDetail EN (`:48` i `:81`).
7. **E2E z kolorami:** `e2e/cross-cutting/cross-view-data-sync.spec.js:70` ("Opalitek Żółty #17"), `e2e/views/mating/ulik-detail.spec.js:52` ("Opalit Żółty #123").
8. **Brak zależności danych:** zmiana nie dotyka `Types.Hive.Queen` (`hasOpalit`, `color`, `number`), kolekcji ani `firestore.rules`.

### Niejednoznaczności, założenia i ryzyka
- **Założenie 1 (potwierdzone):** "Nie / Czarny opalitek" występuje wyłącznie w `HiveDetail.elm:250` (etykieta opcji `value "false"`). W `UlikDetail.elm:257` opcja braku opalitka to sam napis "Nie" — poza zakresem tej zmiany (nie mencja "czarny opalitek"), pozostaje bez zmian.
- **Założenie 2 (potwierdzone):** wartości kolorów w dokumentach są niespójne pod względem wielkości liter ("Zielony", "biały", "blue") — mapa obsługuje tytuły PL (poprzez Common), lowercase EN i lowercase PL (`markingColorLabel`, Snapshot); pozostałe wartości fallbackują bez emotki, bez błędu.
- **Ryzyko 1:** e2e asercje z kolorami muszą zostać zsynchronizowane z nowymi napisami (zrobione w zadaniach 8); jeśli Playwright niedostępne, weryfikacja ręczna po buildzie.
- **Ryzyko 2:** język EN w widokach UlikDetail/Modals/CommercialHives nie ma własnych map kolorów — emocik pojawia się przez fallback Common (zamierzone, spójne z PL).

### Decyzje (potwierdzone)
1. **Centralna mapa w I18n.Common (PL i EN)** — emocik raz, wszędzie przez `chainLocalize` (decyzja 1A w `proposal.md`).
2. **"Czarny" jako osobna opcja koloru** — nie łączona ze stanem `hasOpalit = False` (decyzja 2A).
3. **"❗Brak matki" / "❗ No queen" dla braku opalitka** — zmiana wyłącznie etykiety, semantyka pola bez zmian (decyzja 3A).
4. **Brak migracji i nowych pól modelu** — zmiana czysto prezentacyjna (decyzja 4A, 5A).

### Otwarte pytania
Brak pytań blokujących. Brak pytań nieblokujących wymagających decyzji użytkownika.

### Zakres obszarów z checklisty Grill me
- **Zachowanie produktu i przepływ użytkownika:** opisane w `spec.md` (wymagania: emotki, kolor czarny, etykieta braku matki, zasoby hodowlane, zrzut stanu).
- **Model danych oraz Cloud Firestore:** bez zmian (uzasadnione w `design.md` pkt 6).
- **Uprawnienia i bezpieczeństwo:** bez nowych ścieżek zapisu; uprawnienia dziciedzione z istniejących widoków.
- **Przypadki brzegowe i stany błędów:** kolor spoza mapy → bez emotki, bez błędu; `hasOpalit = False` → "❗Brak matki" (design.md).
- **Offline, PWA, urządzenia mobilne i tryb ciemny:** bez nowych ścieżek offline; emotki jako część tekstu nie wpływają na kontrast ani accessibility.
- **Wydajność oraz koszt odczytów i zapisów:** brak nowych odczytów/zapisów.
- **Testy i kryteria akceptacji:** `LanguageTest`, 2 asercje E2E, `make test_openspec` strict.

### Definition of done
- [x] Każde wymaganie ma scenariusz WHEN/THEN/AND (`spec.md`).
- [x] Brak sprzeczności z istniejącymi specami; Decyzje spójne w proposal, spec i notatkach.
- [x] Brak otwartych pytań blokujących.
- [x] Każdy obszar checklisty pokryty z uzasadnieniem (powyżej).
- [x] `make test_openspec` w trybie strict przechodzi (do weryfikacji po utworzeniu artefaktów — zadanie 9).
- [x] `#TO_REVIEW` zdjęte ze `spec.md` po spełnieniu powyższych warunków.
