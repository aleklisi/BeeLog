# Proposal

## Why

Obecna analiza skuteczności unasienniania w module `Performance` opiera się wyłącznie na aktualnym stanie ulika weselnego (mated/UNc vs inne stany) i nie uwzględnia daty, kiedy matka została faktycznie podłożona do ulika. To uniemożliwia precyzyjne obliczanie wskaźników skuteczności unasienniania w zależności od czasu upływającego od momentu podłożenia matki, co jest kluczowe dla oceny jakości pasiek weselnych i linii matek.

## What Changes

- Dodanie pola `queenIntroducedAt` (data podłożenia matki) do typu `UlikWeselny` i `UlikQueen`
- Rozszerzenie metryk w `Performance.elm` o nowe wskaźniki skuteczności unasienniania uwzględniające datę podłożenia:
  - Skuteczność unasienniania w przedziałach czasowych od podłożenia (np. do 7 dni, 7-14 dni, 14-21 dni, 21-30 dni, powyżej 30 dni)
  - Średni czas od podłożenia do unasiennienia
  - Rozkład unasiennień w czasie
- Aktualizacja widoku wydajności (PerformanceView) o nowe wykresy/tabele z rozkładem czasu unasienniania
- Aktualizacja eksportu CSV o nowe kolumny z metrykami czasu podłożenia
- Migracja danych: dla istniejących ulików bez ustawionej daty podłożenia, użycie `expectedHatchDate` lub daty przejścia w stan `Matka wygryziona (N)` jako przybliżenia

## Capabilities

### Modified Capabilities

- `mating-apiaries`: rozszerzenie modelu danych ulika weselnego o datę podłożenia matki oraz dodanie nowych metryk skuteczności unasienniania opartej na czasie
- `queen-rearing`: (opcjonalnie) jeśli podłożenie matki ma być powiązane z serią hodowlaną, możliwa integracja z danymi z queen-rearing

## Impact

- Affected specs: `mating-apiaries`, `queen-rearing` (jeśli dotyczy integracji)
- Affected code: `frontend/src/Types/Core.elm` (UlikWeselny, UlikQueen), `frontend/src/Types/Decoders.elm`, `frontend/src/Types/Helpers.elm`, `frontend/src/Performance.elm` (nowe metryki, logika filtrowania po dacie podłożenia), `frontend/src/Views/Performance.elm` (nowe widoki), `frontend/src/Views/UlikDetail.elm` (pole daty podłożenia), `frontend/src/Main.elm` (handler aktualizacji daty podłożenia), testy `make elm_test` i `make e2e_test`
- Affected data: zapisane w Firestore wartości ulików weselnych - nowa kolumna `queenIntroducedAt`; brak migracji wymaganej poza rozpoznaniem nowego pola (domyślnie puste)