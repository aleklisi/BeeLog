# Grill me — notatki z przeglądu

## Wynik

Przejrzano wymagania zmiany oraz rzeczywisty przepływ w `frontend/src/Main.elm` i `frontend/src/index.js`, istniejący test E2E, `README.md`, `AGENTS.md` przekazane w kontekście i zależności w kolejce implementacji. Decyzje produktowe są już potwierdzone w `proposal.md` (2026-12-11); ta sesja nie zmienia ich ani zakresu, więc nie wymaga dodatkowego pytania do właściciela.

## Obszary przeglądu

- **Zachowanie i przepływy:** potwierdzono przypadki powrotu z widoku szczegółów, listy i widoków pochodnych; istniejący E2E ma jedynie kontrolę braku przeładowania i nie pokrywa jeszcze synchronizacji danych.
- **Model i Firestore:** kod ma zagnieżdżone `Apiary.hives`/`Apiary.uliki` oraz projekcje `Model.hives`/`Model.uliki`; snapshoty przechodzą przez `syncApiaryContents`, ale lokalne zmiany nie zawsze aktualizują projekcję kanoniczną. Bez zmian schematu.
- **Uprawnienia i bezpieczeństwo:** brak zmian uprawnień, reguł i kształtu dokumentów; poza zakresem.
- **Błędy i przypadki brzegowe:** porty zapisu zgłaszają `operationError`, lecz nie ma jednolitego rollbacku optimistic write. Zakres zaakceptowany w proposal pozwala na przywrócenie potwierdzonego stanu lub resync; identyfikacja per-request wymaga weryfikacji względem aktualnego modelu przed implementacją.
- **Offline/PWA/mobilne/ciemny motyw:** zmiana synchronizacji modelu nie dodaje interfejsu; zachowanie offline pozostaje ograniczone do istniejącego cache Firestore i zaakceptowanej korekty snapshotem.
- **Wydajność i koszt:** utrzymujemy istniejący rejestr subskrypcji aktywnego widoku; nie dodajemy globalnych listenerów ani odczytów dla Performance.
- **Testy i kryteria akceptacji:** wymagane są testy Elm i E2E uruchamiane przez `make`; `make test_openspec` weryfikuje artefakty.

## Pytania i decyzje

- Brak otwartych pytań blokujących. Zachowano potwierdzone decyzje 1–7 z `proposal.md`; zmiany implementacyjne muszą respektować ich zakres i limity listenerów.

## Uwagi AI-resolvable

- `syncApiaryContents` w `Main.elm` synchronizuje tylko pasiekę przypisaną do aktywnego widoku, co nie wystarcza do aktualizacji wszystkich projekcji po snapshotach i mutacjach.
- `applyNavigation` nie resetuje list uli/ulików dla innej pasieki, więc stara projekcja może pozostać widoczna.
- E2E `e2e/cross-view-data-sync.spec.js` obejmuje powrót ze zmiany stanu ulika bez przeładowania oraz utworzenie ula po przekroczeniu granicy paginacji.
- Podczas zgłoszonej poprawki wykryto przypadek granicy paginacji: po udanym utworzeniu ula jego `order` mógł wypaść poza aktywnym limitem query. Zwiększenie okna do strony zawierającej nowy ul i ponowne podpięcie listenera zamyka tę lukę w już istniejącym wymaganiu natychmiastowej widoczności; zakres produktu się nie zmienia.
