# Grill me — quick-notes-accumulate

## Decyzje (potwierdzone)

1. Szybkie akcje mają dopisywać blok do aktualnego szkicu, a zapis notatki następuje dopiero po użyciu przycisku „Zapisz Notatkę”. Zachowanie zapisane w `proposal.md` i scenariuszach specyfikacji.
2. Mapowanie tagów: odkłady, zsyaniec i ścinanie mateczników → `matka`; miodobranie → `przeglad`; pogoda → `pogoda` (alias `weather`). Decyzję potwierdził właściciel w odpowiedzi na pytanie o tagi.
3. „Pobrano pyłek” zachowuje dedykowany zapis rekordu zbioru; nie jest zwykłą akcją notatkową. Źródło: `frontend/src/Update/Pollen.elm` (`QuickPollenCollection` wywołuje `saveCollection`, które zapisuje rekord zbioru z tagiem `pylek`).

## Fakty zweryfikowane

- Format bloku szybkiej akcji zawiera `[BeeLog akcja ula]`, `[AKCJA]`, `[DATA]`, opcjonalnie `[RAMEK]` i `[AUTOR]`; parser zbiorów miodu wymaga markerów `[BeeLog akcja ula]` i `[AKCJA] Miodobranie` — `frontend/src/Update/HiveActions.elm`, `frontend/src/Harvest/Collection.elm`, `frontend/src/js/notes.mjs`.
- Zapis notatki przekazuje `draftNoteTags` do portu Firestore i czyści szkic po zleceniu zapisu — `frontend/src/Update/Notes.elm`.
- Pogoda już aktualizuje pojedynczy wiersz szkicu oraz obsługuje błędy nieblokująco — `frontend/src/Update/Weather.elm`, `frontend/src/Weather.elm`.

## Obszary przeglądu

- Zachowanie i UX: rozstrzygnięte powyższymi decyzjami; szybkie akcje zostają widoczne w sekcji „Szybka notatka”, pogoda jest w tej sekcji.
- Model danych i Firestore: bez zmiany schematu ani kolekcji; istniejący zapis notatki przenosi tekst i listę tagów.
- Uprawnienia i bezpieczeństwo: bez zmiany; używane są istniejące uprawnienia zapisu notatek.
- Przypadki brzegowe: akcja zachowuje wcześniejszy tekst; tagi się deduplikują; pogoda aktualizuje istniejącą linię; błąd pogody nie usuwa szkicu; zapis czyści szkic.
- Offline, PWA, urządzenia mobilne i tryb ciemny: bez zmian w mechanizmach. Kontrolka pogody zachowuje istniejące zachowanie hintów i błędów.
- Wydajność i koszt: brak dodatkowych odczytów lub zapisów Firestore; szybkie akcje nie zapisują notatki.
- Testy: dodane testy Elm dla akumulacji tekstu i deduplikacji tagów; `make elm_test` i `make test_openspec` wymagane.

## Otwarte pytania

Brak. Nie ma otwartych pytań blokujących.
