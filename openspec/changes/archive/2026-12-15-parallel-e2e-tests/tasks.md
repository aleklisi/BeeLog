# Tasks

## 0. Przegląd OpenSpec (Grill me)
- [x] 0.1 Przeprowadzić przegląd `openspec/templates/grill-me.md`, rozstrzygnąć decyzje dotyczące liczby workerów, `fullyParallel`, trybu serwera (`dev` vs `preview`) oraz shardingu w CI i zdjąć `#TO_REVIEW` ze `spec.md`.

## 1. Audyt i pomiar bazowy
- [ ] 1.1 Zmierzyć czas bazowy wykonania pełnej suity `make e2e_test` przy `workers: 1` (lokalnie oraz z logów CI).
- [ ] 1.2 Przeprowadzić audyt wszystkich 36 plików w `e2e/` pod kątem zmiennych współdzielonych między testami, założeń kolejności oraz niezmokowanych żądań zewnętrznych.
- [ ] 1.3 Usunąć ewentualne ukryte zależności między testami wykryte podczas audytu.

## 2. Konfiguracja równoległości
- [ ] 2.1 Zaktualizować `playwright.config.js` zgodnie z zatwierdzonymi decyzjami (`workers`, `fullyParallel`, ewentualnie `webServer` / `retries`).
- [ ] 2.2 Zaktualizować `.github/workflows/e2e.yml` (oraz opcjonalnie `Makefile` / `README.md` / `e2e/README.md`), jeśli decyzje tego wymagają.

## 3. Weryfikacja stabilności i benchmark
- [ ] 3.1 Uruchomić suity w trybie równoległym wielokrotnie (stress test / `--repeat-each`), aby potwierdzić brak flakiness.
- [ ] 3.2 Zmierzyć czas wykonania po zmianie i zapisać porównanie przed/po w dokumentacji zmiany.
- [ ] 3.3 Uruchomić pełną bramkę `make all_test` i doprowadzić do zielonego stanu.
